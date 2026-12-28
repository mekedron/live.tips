/// settleSet — every tip into the set that ran when it was paid.
///
/// The server chooses a tip's place when the tip arrives, from what it knows of
/// the set at that moment (tip-destination.ts). A device that was offline knows
/// better: its set had started, was still running, or had been stopped. When it
/// is back, the app calls this with the set, whose document holds the real
/// start and end, and the tips that were placed wrongly move:
///
///   adopt      a tip in the archive with the mark "no set yet", paid during
///              the set: into the set
///   complete   a tip in an ended set that the set's own list lacks, paid
///              before the end: into the list, which is all the app reads
///   give back  the same, but paid after the end: out of the set and into the
///              archive with the mark, where the next set can adopt it
///
/// ONE HOME PER TIP. Each tip moves in one transaction that first checks that
/// the tip still is where it was found. So two calls cannot both take a tip, a
/// failure leaves it where it was, and a second call changes nothing.
///
/// A set WITHOUT AN END adopts only while live/current names it as running. An
/// abandoned one would collect every tip that is paid from then on.
///
/// AN END CAN BE WRONG: a device that was offline stopped the set and another
/// one plays on. While that one keeps its lease, the set counts as running and
/// nothing is taken out of it (stillPlays).
///
/// Every refusal carries `details.reason` for the app: no-band, no-set,
/// account-deleted. None of them is `not-found`, which is what the app hears
/// when this function is not deployed.

import {
  FieldValue,
  type DocumentReference,
  type DocumentSnapshot,
  type Firestore,
  type Transaction,
} from "firebase-admin/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { requireFreshSession } from "./devices";
import { dataObject, requireUid } from "./jars";
import { accountDeletionRef, bumpQuota, db } from "./store";
import { giveBack, isStripeTipId, lateTipUpdate, ledgerRef, num, sessionRef } from "./stripe-ledger";
import { bandRef, isValidBandId, processedEventRef, runTransactionWithRetry } from "./stripe-store";
import {
  liveCurrentRef,
  liveSessionId,
  playedOn,
  relayTipRef,
  sessionTipRef,
  stillPlays,
  UNASSIGNED,
} from "./tip-destination";

type Data = Record<string, unknown>;

/** How many tips one call moves. */
export const TIPS_PER_CALL = 300;

/** A device clock this close to ours is right: the call itself takes time. */
export const CLOCK_TOLERANCE_MS = 5_000;

/** Calls per uid per hour. A device that retries does so every 30 s. */
export const SETTLES_PER_UID_PER_HOUR = 600;

export interface SettleAnswer {
  ok: true;
  /** True: there were more tips than one call moves. Call again. */
  more: boolean;
}

/** Signed in and not revoked. A guest may call: guests take tips, too. */
export async function settleSetHandler(request: CallableRequest): Promise<SettleAnswer> {
  const uid = requireUid(request);
  const { bandId, sessionId, deviceNowMs } = dataObject(request);
  if (!isValidBandId(bandId)) throw new HttpsError("invalid-argument", "bandId is required");
  if (typeof sessionId !== "string" || !/^[A-Za-z0-9_-]{1,64}$/.test(sessionId)) {
    throw new HttpsError("invalid-argument", "sessionId is required");
  }
  if (typeof deviceNowMs !== "number" || !Number.isSafeInteger(deviceNowMs) || deviceNowMs <= 0) {
    throw new HttpsError("invalid-argument", "deviceNowMs is required");
  }
  const nowMs = Date.now();
  const firestore = db();
  await requireFreshSession(firestore, uid, request);
  const hour = 3_600_000;
  if (!(await bumpQuota(firestore, `settle-${uid}`, Math.floor(nowMs / hour), SETTLES_PER_UID_PER_HOUR, 2 * hour))) {
    throw new HttpsError("resource-exhausted", "too many requests, try later");
  }
  if ((await accountDeletionRef(firestore, uid).get()).exists) throw refuse("account-deleted", "this account was deleted");
  if (!(await bandRef(firestore, uid, bandId).get()).exists) throw refuse("no-band", "no such band in this account");

  const behind = nowMs - deviceNowMs;
  const set: SetRef = {
    firestore, uid, bandId, sessionId, nowMs, clockMs: Math.abs(behind) < CLOCK_TOLERANCE_MS ? 0 : behind,
  };
  try {
    return { ok: true, more: await settle(set) };
  } catch (e) {
    if (e instanceof HttpsError) throw e;
    // What has moved stays moved, and the next call goes on from there.
    console.error("settleSet: stopped", e instanceof Error ? e.message : "");
    throw new HttpsError("unavailable", "not finished, try again");
  }
}

const refuse = (reason: string, message: string) => new HttpsError("failed-precondition", message, { reason });

interface SetRef {
  firestore: Firestore;
  uid: string;
  bandId: string;
  sessionId: string;
  nowMs: number;
  /** Added to a time of the device's clock, it gives ours. */
  clockMs: number;
}

/** When the set ran, by our clock. */
interface Window {
  startMs: number;
  /** Null while it has no end, or still plays in spite of it. */
  endMs: number | null;
}

function windowOf(set: SetRef, doc: DocumentSnapshot, live: Data | undefined): Window | null {
  const startedAt = num(doc.get("startedAt"));
  const endedAt = num(doc.get("endedAt"));
  if (startedAt === null) return null;
  const ended = endedAt !== null && !stillPlays(live, set.bandId, set.sessionId, endedAt, set.nowMs);
  return { startMs: startedAt + set.clockMs, endMs: ended ? endedAt + set.clockMs : null };
}

/** Returns whether tips are left for another call. */
async function settle(set: SetRef): Promise<boolean> {
  const { firestore, uid, bandId, sessionId } = set;
  const setRef = sessionRef(firestore, uid, bandId, sessionId);
  const live = (await liveCurrentRef(firestore, uid).get()).data();
  const window = windowOf(set, await setRef.get(), live);
  if (window === null) throw refuse("no-set", "no such set in this band");
  if (window.endMs !== null) await endOnServer(set, setRef);

  let marked = bandRef(firestore, uid, bandId).collection("relayTips").where(UNASSIGNED, ">=", window.startMs);
  if (window.endMs !== null) marked = marked.where(UNASSIGNED, "<=", window.endMs);
  const waiting = await marked.orderBy(UNASSIGNED).limit(TIPS_PER_CALL + 1).get();
  for (const tip of waiting.docs.slice(0, TIPS_PER_CALL)) {
    // Not running, or not any more: it adopts nothing, whatever is waiting.
    if (!(await adopt(set, setRef, tip.id))) return false;
  }
  if (waiting.size > TIPS_PER_CALL) return true;
  if (window.endMs === null) return false;

  const room = TIPS_PER_CALL - waiting.size;
  const listed = listedIds(await setRef.get());
  const missing = (await setRef.collection("tips").get()).docs.filter((tip) => !listed.has(tip.id));
  for (const tip of missing.slice(0, room)) await completeOrGiveBack(set, setRef, tip.id);
  return missing.length > room;
}

function listedIds(setDoc: DocumentSnapshot): Set<unknown> {
  const tips: unknown = setDoc.get("tips");
  return new Set(Array.isArray(tips) ? (tips as (Data | null)[]).map((tip) => tip?.["id"]) : []);
}

/** The stop that never reached live/current. Another set there is left alone,
 * and so is this one when a device played on after that end. */
async function endOnServer(set: SetRef, setRef: DocumentReference): Promise<void> {
  const liveRef = liveCurrentRef(set.firestore, set.uid);
  await runTransactionWithRetry(set.firestore, async (tx) => {
    const endedAt = num((await tx.get(setRef)).get("endedAt"));
    const live = (await tx.get(liveRef)).data();
    if (endedAt === null || live?.["active"] !== true) return;
    if (live["bandId"] !== set.bandId || live["sessionId"] !== set.sessionId) return;
    if (playedOn(live, endedAt)) return;
    // The device's time, as the app itself writes it.
    tx.update(liveRef, { active: false, endedAtMs: endedAt });
  });
}

/** Archive → set. False when the set has no end and does not run either. */
async function adopt(set: SetRef, setRef: DocumentReference, tipId: string): Promise<boolean> {
  const { firestore, uid, bandId, sessionId, nowMs } = set;
  const archived = relayTipRef(firestore, uid, bandId, tipId);
  const inSet = sessionTipRef(firestore, uid, bandId, sessionId, tipId);
  return runTransactionWithRetry(firestore, async (tx) => {
    const setDoc = await tx.get(setRef);
    const live = (await tx.get(liveCurrentRef(firestore, uid))).data();
    const window = windowOf(set, setDoc, live);
    if (window === null) return false;
    if (window.endMs === null && liveSessionId(live, bandId, nowMs) !== sessionId) return false;
    const source = await tx.get(archived);
    const paidAtMs = num(source.get(UNASSIGNED));
    if (paidAtMs === null || paidAtMs < window.startMs || paidAtMs > (window.endMs ?? Infinity)) return true;

    const { [UNASSIGNED]: _, ...tip } = source.data()!;
    const copy = await tx.get(inSet);
    const wire: Data = copy.data() ?? { ...tip, id: tipId, updatedAtMs: nowMs };
    const late = window.endMs === null ? null : lateTipUpdate(setDoc.data()!, wire, nowMs);

    if (!copy.exists) tx.create(inSet, wire);
    if (late !== null) tx.update(setRef, late);
    tx.update(archived, { [UNASSIGNED]: FieldValue.delete() });
    if (isStripeTipId(tipId)) {
      tx.set(ledgerRef(firestore, uid, bandId, tipId), { place: "session", sessionId, paidAtMs, storedAtMs: nowMs });
    }
    return true;
  });
}

/**
 * A tip that an ended set holds and does not list. Paid before the end: into
 * the list. Paid after it: back to the archive.
 */
async function completeOrGiveBack(set: SetRef, setRef: DocumentReference, tipId: string): Promise<void> {
  const { firestore, uid, bandId, sessionId, nowMs } = set;
  const inSet = sessionTipRef(firestore, uid, bandId, sessionId, tipId);
  await runTransactionWithRetry(firestore, async (tx) => {
    const setDoc = await tx.get(setRef);
    const live = (await tx.get(liveCurrentRef(firestore, uid))).data();
    const endMs = windowOf(set, setDoc, live)?.endMs ?? null;
    const tip = (await tx.get(inSet)).data();
    if (endMs === null || tip === undefined || listedIds(setDoc).has(tipId)) return;
    const paidAtMs = await paidAt(tx, set, tipId, tip);
    if (paidAtMs === null) return;
    if (paidAtMs > endMs) {
      giveBack(tx, firestore, { uid, bandId, sessionId, tipId }, tip, paidAtMs, nowMs);
      return;
    }
    const late = lateTipUpdate(setDoc.data()!, { ...tip, id: tipId }, nowMs);
    if (late !== null) tx.update(setRef, late);
  });
}

/** A fan-page tip is paid when it is sent. A card tip carries the time its
 * checkout was opened, which can be before Stop when the payment was after it,
 * so the server's own record of the payment comes first. */
async function paidAt(tx: Transaction, set: SetRef, tipId: string, tip: Data): Promise<number | null> {
  if (isStripeTipId(tipId)) {
    const entry = await tx.get(ledgerRef(set.firestore, set.uid, set.bandId, tipId));
    const event = await tx.get(processedEventRef(set.firestore, tipId));
    const known = num(entry.get("paidAtMs")) ?? num(event.get("paidAtMs"));
    if (known !== null) return known;
  }
  return num(tip["createdAt"]);
}
