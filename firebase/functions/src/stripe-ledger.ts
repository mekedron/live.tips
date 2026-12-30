/// One Stripe tip is stored once — for a band whose key lives on the artist's
/// devices. Every such tip goes through storeStripeTip(), whoever brings it:
/// the webhook, the leading device's poll, or a catch-up of past weeks.
///
/// THE LEDGER. users/{uid}/bands/{bandId}/stripeLedger/{stripe object id} says
/// where the tip was stored. The tip and its entry are written in one
/// transaction, and a tip with an entry is skipped. Entries never expire: a
/// catch-up can bring a tip back after years. They hold no fan data. An entry
/// also says when the tip was paid: the tip only says when its checkout opened.
///
/// NOTHING IS OVERWRITTEN. A tip that already sits at its destination without
/// an entry is kept as it is and only gets the entry. That is what protects
/// live tips while the band's older tips are still being entered (buildLedger).
///
/// WHERE A TIP GOES is decided by when it was PAID, not by when it arrived: the
/// set of the band that ran at that moment, ended or not, and otherwise the
/// band's archive (relayTips).
///
/// AN ENDED SET is a document with a `tips` list, and that list is all the app
/// reads of it (LiveSession.toJson, firestore_repository.dart). A tip that is
/// added later has to go into the list as well, or it would be stored and
/// invisible. The app stops listening a moment before it writes the list, so a
/// tip stored in between is missing there too: whenever a stored tip comes by
/// again, the list is checked and completed. A tip that was paid after the end
/// does not belong there and goes back to the archive (giveBack).
///
/// A TAP carries no band, and Stripe reports it to every band on the same
/// Stripe account (`accountTag`). chooseTapBand() names one of them, the same
/// one for every delivery. The ledgers of ALL the artist's bands are checked: a
/// band that was disconnected since still has the taps it was given.

import { randomUUID } from "node:crypto";
import {
  FieldPath,
  FieldValue,
  type DocumentReference,
  type DocumentSnapshot,
  type Firestore,
  type Transaction,
} from "firebase-admin/firestore";
import { recordTipNotification } from "./notifications";
import { monthsBefore, RETENTION_MONTHS } from "./retention";
import type { MappedTip } from "./stripe-events";
import {
  bandRef,
  isDeviceHeld,
  runTransactionWithRetry,
  stripeConnectionRef,
  type LedgerCursor,
  type StripeConnectionDoc,
} from "./stripe-store";
import {
  bumpJarRequestsForBand,
  liveCurrentRef,
  liveSessionId,
  relayTipRef,
  SESSION_LEASE_STALE_MS,
  sessionTipRef,
  stillPlays,
  stripeTipWire,
  unassigned,
} from "./tip-destination";

type Data = Record<string, unknown>;

/** Raise it when a release may have stored tips past the ledger, for example
 * after this code was reverted and comes back: every ledger is then built
 * again. Building twice does no harm. */
export const LEDGER_VERSION = 1;

/** A tip older than this makes no push and no bell entry. */
export const FRESH_MS = 10 * 60_000;

/** `startedAt` comes from the device's clock and the time of payment from
 * Stripe's. A tip paid this shortly before a set began belongs to it, unless
 * another set was still running (tip_source.dart allows the same minute). */
export const START_SLACK_MS = 60_000;

/** The same for the set that is running now. A clock that is minutes fast must
 * not keep tonight's first tips off the stage. */
export const RUNNING_START_SLACK_MS = 5 * 60_000;

/** How long after the end of a set its final document may still be on its way.
 * Until it is there, nobody can tell whether it will contain the tip. */
export const SETTLING_MS = 10 * 60_000;

/** How many of a band's sets before the payment are looked at. */
const SETS_LOOKED_AT = 10;

export function ledgerRef(firestore: Firestore, uid: string, bandId: string, tipId: string): DocumentReference {
  return bandRef(firestore, uid, bandId).collection("stripeLedger").doc(tipId);
}

export function sessionRef(firestore: Firestore, uid: string, bandId: string, sessionId: string): DocumentReference {
  return bandRef(firestore, uid, bandId).collection("sessions").doc(sessionId);
}

export function isLedgerBuilt(doc: StripeConnectionDoc): boolean {
  return typeof doc.ledgerBuiltAtMs === "number" && doc.ledgerVersion === LEDGER_VERSION;
}

export const num = (value: unknown): number | null => (typeof value === "number" && Number.isFinite(value) ? value : null);

const isEnded = (session: DocumentSnapshot): boolean => num(session.get("endedAt")) !== null;

// ---------------------------------------------------------------------------
// Which set ran when

export interface SetWindow {
  sessionId: string;
  startMs: number;
  /** Infinity while it runs. */
  endMs: number;
  running: boolean;
  /** Ended moments ago, and its final document has not arrived. */
  settling: boolean;
}

/** The set that ran at [paidAtMs]: one that contains the moment, or else the
 * first one that began within the slack after it. Pure. */
export function setAt(sets: SetWindow[], paidAtMs: number): { set: SetWindow; exact: boolean } | null {
  const exact = sets.filter((s) => s.startMs <= paidAtMs && paidAtMs <= s.endMs).sort((a, b) => b.startMs - a.startMs)[0];
  if (exact !== undefined) return { set: exact, exact: true };
  const slack = (s: SetWindow) => (s.running ? RUNNING_START_SLACK_MS : START_SLACK_MS);
  const near = sets
    .filter((s) => s.startMs > paidAtMs && s.startMs - slack(s) <= paidAtMs)
    .sort((a, b) => a.startMs - b.startMs)[0];
  return near === undefined ? null : { set: near, exact: false };
}

/**
 * The band's last sets that began before [paidAtMs], with the end each one
 * really had. A set without `endedAt` was never finished by the app:
 *
 *  - the account's running set has no end yet;
 *  - one that live/current still names ended when live/current says so, or, if
 *    its leader fell silent, when its lease ran out;
 *  - any other one is known to have run until its last tip and no longer. It
 *    must not collect everything that is paid from then on.
 */
async function setsBefore(
  tx: Transaction,
  firestore: Firestore,
  uid: string,
  bandId: string,
  paidAtMs: number,
  live: Data | undefined,
  nowMs: number,
): Promise<SetWindow[]> {
  const sessions = bandRef(firestore, uid, bandId).collection("sessions");
  const page = await tx.get(
    sessions.where("startedAt", "<=", paidAtMs + RUNNING_START_SLACK_MS).orderBy("startedAt", "desc").limit(SETS_LOOKED_AT),
  );
  const runningId = liveSessionId(live, bandId, nowMs);
  const sets: SetWindow[] = [];
  for (const doc of page.docs) {
    const startMs = doc.get("startedAt") as number;
    const endedAt = num(doc.get("endedAt"));
    const window = { sessionId: doc.id, startMs, running: false, settling: false };
    if (endedAt !== null) {
      sets.push({ ...window, endMs: endedAt });
    } else if (doc.id === runningId) {
      sets.push({ ...window, endMs: Infinity, running: true });
    } else if (live?.["bandId"] === bandId && live["sessionId"] === doc.id) {
      const stopped = live["active"] === true ? null : num(live["endedAtMs"]);
      const endMs = stopped ?? (num(live["leaderLeaseUntilMs"]) ?? startMs) + SESSION_LEASE_STALE_MS;
      sets.push({ ...window, endMs, settling: stopped !== null && nowMs - stopped < SETTLING_MS });
    } else {
      const last = await tx.get(doc.ref.collection("tips").orderBy("createdAt", "desc").limit(1));
      sets.push({ ...window, endMs: num(last.docs[0]?.get("createdAt")) ?? startMs });
    }
  }
  // The app writes live/current first and the set's own document just after.
  const startedAtMs = num(live?.["startedAtMs"]);
  if (runningId !== null && startedAtMs !== null && startedAtMs - RUNNING_START_SLACK_MS <= paidAtMs
    && !sets.some((s) => s.sessionId === runningId)) {
    sets.push({ sessionId: runningId, startMs: startedAtMs, endMs: Infinity, running: true, settling: false });
  }
  return sets;
}

// ---------------------------------------------------------------------------
// Which band a tap belongs to

export interface TapCandidate {
  bandId: string;
  connectedAtMs: number;
  sets: SetWindow[];
}

/**
 * The bands of one Stripe account → the one a tap belongs to. Pure.
 *
 *  1. the band that was playing when the tap was paid;
 *  2. otherwise the band whose set had ended last BEFORE the tap;
 *  3. if none had ever played: the band that connected first.
 */
export function chooseTapBand(candidates: TapCandidate[], paidAtMs: number): string {
  const playing = candidates
    .map((c) => ({ c, hit: setAt(c.sets, paidAtMs) }))
    .filter((p) => p.hit !== null)
    .sort((a, b) => Number(b.hit!.exact) - Number(a.hit!.exact) || b.hit!.set.startMs - a.hit!.set.startMs)[0];
  if (playing !== undefined) return playing.c.bandId;

  const lastEnd = (c: TapCandidate) => Math.max(-1, ...c.sets.map((s) => s.endMs).filter((end) => end <= paidAtMs));
  return [...candidates].sort((a, b) =>
    lastEnd(b) - lastEnd(a) || a.connectedAtMs - b.connectedAtMs || (a.bandId < b.bandId ? -1 : 1))[0]!.bandId;
}

/** Every band that shares this connection's Stripe account, itself included. */
async function bandsOnAccount(
  tx: Transaction,
  firestore: Firestore,
  connection: StripeConnectionDoc,
): Promise<{ bandId: string; connectedAtMs: number }[]> {
  const own = { bandId: connection.bandId, connectedAtMs: connection.createdAtMs };
  if (connection.accountTag === undefined) return [own];
  const tagged = await tx.get(
    firestore.collection("stripeConnections")
      .where("uid", "==", connection.uid)
      .where("accountTag", "==", connection.accountTag),
  );
  const others = tagged.docs
    .map((doc) => doc.data() as StripeConnectionDoc)
    .filter((doc) => doc.bandId !== connection.bandId && doc.state !== "pending")
    .map((doc) => ({ bandId: doc.bandId, connectedAtMs: doc.createdAtMs }));
  return [own, ...others];
}

/** Every band of the artist, connected or not. Read outside the transaction:
 * it would lock the band documents, and only their names matter. */
async function allBandIds(firestore: Firestore, uid: string): Promise<string[]> {
  return (await firestore.collection("users").doc(uid).collection("bands").listDocuments()).map((ref) => ref.id);
}

// ---------------------------------------------------------------------------
// Storing

/** The update that puts a late tip into an ended set's own list. The app adds
 * the total up from that list; only the count of filled jars is stored beside
 * it, and is brought forward the way LiveSession.applyRollovers does. With a
 * second currency in the set that needs exchange rates, and is left alone. */
export function lateTipUpdate(session: Data, wire: Data, nowMs: number): Data | null {
  const tips = Array.isArray(session["tips"]) ? (session["tips"] as Data[]) : [];
  if (tips.some((tip) => tip?.["id"] === wire["id"])) return null;
  const { updatedAtMs: _, ...entry } = wire;
  const all = [...tips, entry];
  const update: Data = { tips: all, updatedAtMs: nowMs };

  const currency = String(session["currency"] ?? "").toLowerCase();
  const capacity = num(session["capacityMinor"]) ?? num(session["goalMinor"]) ?? 0;
  if (capacity > 0 && all.every((tip) => String(tip?.["currency"] ?? "").toLowerCase() === currency)) {
    const total = all.reduce((sum, tip) => sum + (num(tip["amountMinor"]) ?? 0), 0);
    const banked = num(session["bankedMinor"]) ?? 0;
    const filled = Math.floor((total - banked) / capacity);
    if (filled > 0) {
      update["bankedMinor"] = banked + filled * capacity;
      update["bankedJars"] = (num(session["bankedJars"]) ?? 0) + filled;
    }
  }
  return update;
}

/**
 * Set → archive, for a tip paid after the set had ended: the only move that
 * takes a tip out of a set. All of it is in the caller's transaction, which has
 * checked that the tip is not in the set's list. In the archive it carries the
 * mark, so that the next set can adopt it (set-settle.ts).
 */
export function giveBack(
  tx: Transaction,
  firestore: Firestore,
  { uid, bandId, sessionId, tipId }: { uid: string; bandId: string; sessionId: string; tipId: string },
  tip: Data,
  paidAtMs: number,
  nowMs: number,
): void {
  // set(): a device may have put its own copy there, without the mark.
  tx.set(relayTipRef(firestore, uid, bandId, tipId), unassigned({ ...tip, id: tipId, updatedAtMs: nowMs }, paidAtMs));
  tx.delete(sessionTipRef(firestore, uid, bandId, sessionId, tipId));
  if (isStripeTipId(tipId)) {
    tx.set(ledgerRef(firestore, uid, bandId, tipId), { place: "archive", paidAtMs, storedAtMs: nowMs });
  }
}

/**
 *  stored     written now
 *  duplicate  it was stored before
 *  waiting    not written, send it again later: its set is just ending, or it
 *             is a past tip and the ledger is not complete yet
 *  gone       the connection does not exist any more
 */
export type StoreResult = "stored" | "duplicate" | "waiting" | "gone";

type Outcome =
  | { result: Exclude<StoreResult, "stored"> }
  | { result: "stored"; uid: string; bandId: string; running: boolean };

/**
 * [liveOnly] is the catch-up before the ledger is complete: only a tip of the
 * set running now is stored. The webhook never waits for the ledger.
 */
export async function storeStripeTip(
  firestore: Firestore,
  connectionId: string,
  mapped: MappedTip,
  nowMs: number,
  { liveOnly = false } = {},
): Promise<StoreResult> {
  const { id, tip } = mapped;
  const paidAtMs = Math.min(mapped.paidAtMs, nowMs);
  const fresh = nowMs - paidAtMs < FRESH_MS;

  // Names and messages leave the history after 24 months (retention.ts), so
  // they do not enter it later either.
  const expired = tip.tsMs < monthsBefore(nowMs, RETENTION_MONTHS);
  const newWire = stripeTipWire(id, expired ? { ...tip, name: "", message: "" } : tip, nowMs);

  // An answer of Firestore can get lost after it stored the tip. The repeat finds
  // the entry of this very call then, and has the same result as the attempt
  // that wrote it.
  const callId = randomUUID();
  let written: Outcome = { result: "duplicate" };
  const outcome = await runTransactionWithRetry(firestore, async (tx): Promise<Outcome> => {
    const connection = (await tx.get(stripeConnectionRef(firestore, connectionId))).data() as
      | StripeConnectionDoc
      | undefined;
    if (connection === undefined || !isDeviceHeld(connection)) return { result: "gone" };
    const { uid } = connection;

    const bands = tip.inPerson
      ? await bandsOnAccount(tx, firestore, connection)
      : [{ bandId: connection.bandId, connectedAtMs: connection.createdAtMs }];
    for (const bandId of tip.inPerson ? await allBandIds(firestore, uid) : [connection.bandId]) {
      const entry = await tx.get(ledgerRef(firestore, uid, bandId, id));
      if (!entry.exists) continue;
      const sessionId: unknown = entry.get("sessionId");
      if (typeof sessionId === "string") {
        const setDoc = await tx.get(sessionRef(firestore, uid, bandId, sessionId));
        const copy = (await tx.get(sessionTipRef(firestore, uid, bandId, sessionId, id))).data() as Data | undefined;
        const live = (await tx.get(liveCurrentRef(firestore, uid))).data();
        const endMs = num(setDoc.get("endedAt"));
        const missing = endMs === null ? null : lateTipUpdate(setDoc.data()!, copy ?? newWire, nowMs);
        if (endMs !== null && missing !== null) {
          const paid = num(entry.get("paidAtMs")) ?? paidAtMs;
          if (paid <= endMs) tx.update(setDoc.ref, missing);
          else if (!stillPlays(live, bandId, sessionId, endMs, nowMs)) {
            giveBack(tx, firestore, { uid, bandId, sessionId, tipId: id }, copy ?? newWire, paid, nowMs);
          }
        }
      }
      return entry.get("storedBy") === callId ? written : { result: "duplicate" };
    }

    const live = (await tx.get(liveCurrentRef(firestore, uid))).data();
    const candidates: TapCandidate[] = [];
    for (const band of bands) {
      candidates.push({ ...band, sets: await setsBefore(tx, firestore, uid, band.bandId, paidAtMs, live, nowMs) });
    }
    const bandId = chooseTapBand(candidates, paidAtMs);
    const set = setAt(candidates.find((c) => c.bandId === bandId)!.sets, paidAtMs)?.set ?? null;
    const running = set?.running === true;
    if (set?.settling === true || (liveOnly && !running)) return { result: "waiting" };

    const dest = set === null
      ? relayTipRef(firestore, uid, bandId, id)
      : sessionTipRef(firestore, uid, bandId, set.sessionId, id);
    const stored = await tx.get(dest);
    const setDoc = set === null ? null : await tx.get(sessionRef(firestore, uid, bandId, set.sessionId));
    const ended = setDoc !== null && isEnded(setDoc);
    const wire = (stored.data() as Data | undefined) ?? newWire;
    const late = ended ? lateTipUpdate(setDoc.data()!, wire, nowMs) : null;
    const known = stored.exists || (ended && late === null);

    if (!stored.exists) tx.create(dest, set === null ? unassigned(wire, paidAtMs) : wire);
    if (late !== null) tx.update(setDoc!.ref, late);
    tx.set(ledgerRef(firestore, uid, bandId, id), {
      ...(set === null ? { place: "archive" } : { place: "session", sessionId: set.sessionId }),
      paidAtMs,
      storedAtMs: nowMs,
      storedBy: callId,
    });
    written = known ? { result: "duplicate" } : { result: "stored", uid, bandId, running };
    if (known) return written;

    // The bell entry triggers the push (notifications.ts), so an old tip gets
    // neither.
    if (fresh) {
      recordTipNotification(firestore, uid, bandId, {
        tipId: id,
        amountMinor: tip.amountMinor,
        currency: tip.currency,
        name: tip.name,
        ...(tip.songId !== undefined ? { songId: tip.songId } : {}),
        ...(tip.songTitle !== undefined ? { songTitle: tip.songTitle } : {}),
      }, nowMs, tx);
    }
    return written;
  });

  // The request queue on the fan page counts tonight's requests. Best effort,
  // like every other writer of it (tip-destination.ts).
  if (outcome.result === "stored" && tip.songId !== undefined && (outcome.running || fresh)) {
    try {
      await bumpJarRequestsForBand(firestore, outcome.uid, outcome.bandId, tip.songId, tip.amountMinor, nowMs, id);
    } catch (e) {
      console.error("storeStripeTip: request bump failed", e instanceof Error ? e.message : "");
    }
  }
  return outcome.result;
}

// ---------------------------------------------------------------------------
// The tips from before

const SESSIONS_PER_PAGE = 20;
const TIPS_PER_PAGE = 300;

/** A Stripe tip as it sits in a set or the archive; relay tips are not. */
export function isStripeTipId(id: unknown): id is string {
  return typeof id === "string" && /^(cs|ch)_[A-Za-z0-9_]{1,252}$/.test(id);
}

/** Adds the missing entries. An existing one stays: it says where the tip was
 * really stored. */
async function enter(firestore: Firestore, uid: string, bandId: string, tipIds: Set<string>, place: Data): Promise<void> {
  const writer = firestore.bulkWriter();
  const writes = [...tipIds].map((id) =>
    writer.create(ledgerRef(firestore, uid, bandId, id), { ...place, storedAtMs: Date.now() }).catch(
      (e: { code?: number }) => { if (e.code !== 6 /* ALREADY_EXISTS */) throw e; },
    ));
  // close() first: it flushes, and the promises above settle only then.
  await Promise.all([writer.close(), ...writes]);
}

async function tipsOfSet(session: DocumentSnapshot): Promise<Set<string>> {
  const ids = new Set<string>();
  // For a set uploaded from a local profile the list is the only copy.
  const listed: unknown = session.get("tips");
  if (Array.isArray(listed)) for (const tip of listed as (Data | null)[]) if (isStripeTipId(tip?.["id"])) ids.add(tip["id"]);
  for (const doc of (await session.ref.collection("tips").get()).docs) if (isStripeTipId(doc.id)) ids.add(doc.id);
  return ids;
}

/**
 * Enters every Stripe tip the band already has into its ledger: the sets
 * first, then the archive. Works in pages, saves its place after each one and
 * stops at [deadlineMs]; the next activation or catch-up continues there.
 * Returns whether the ledger is complete.
 */
export async function buildLedger(firestore: Firestore, connectionId: string, deadlineMs: number): Promise<boolean> {
  const ref = stripeConnectionRef(firestore, connectionId);
  const doc = (await ref.get()).data() as StripeConnectionDoc | undefined;
  if (doc === undefined || !isDeviceHeld(doc)) return false;
  if (isLedgerBuilt(doc)) return true;
  const { uid, bandId } = doc;
  const band = bandRef(firestore, uid, bandId);
  let cursor: LedgerCursor = doc.ledgerCursor ?? { collection: "sessions", after: "" };

  try {
    for (;;) {
      if (Date.now() >= deadlineMs) return false;
      const size = cursor.collection === "sessions" ? SESSIONS_PER_PAGE : TIPS_PER_PAGE;
      let query = band.collection(cursor.collection).orderBy(FieldPath.documentId()).limit(size);
      if (cursor.after !== "") query = query.startAfter(band.collection(cursor.collection).doc(cursor.after));
      const page = await query.get();

      if (cursor.collection === "sessions") {
        for (const session of page.docs) {
          await enter(firestore, uid, bandId, await tipsOfSet(session), { place: "session", sessionId: session.id });
        }
      } else {
        await enter(firestore, uid, bandId, new Set(page.docs.map((d) => d.id).filter(isStripeTipId)), { place: "archive" });
      }

      if (page.size === size) cursor = { ...cursor, after: page.docs[page.size - 1]!.id };
      else if (cursor.collection === "sessions") cursor = { collection: "relayTips", after: "" };
      else break;
      await ref.update({ ledgerCursor: cursor });
    }
    await ref.update({
      ledgerBuiltAtMs: Date.now(),
      ledgerVersion: LEDGER_VERSION,
      ledgerCursor: FieldValue.delete(),
    });
    return true;
  } catch (e) {
    // The connection was replaced or removed while we worked. The new one
    // carries the position on, or starts over.
    if ((e as { code?: number }).code === 5 /* NOT_FOUND */) return false;
    throw e;
  }
}
