/// The tips that wait on a page without an account (`pendingTips`) go into the
/// account that the page moves into. After the move no device listens to the
/// queue any more, and the sweep would delete them unseen.
///
/// The move is part of the claim's transaction (claimJar, jars.ts), so the page
/// and its tips change hands together or not at all. It runs on every claim of
/// the owner, not only the first: an empty queue costs one query.
///
/// ONCE. A tip keeps the id that the app gives it, `relay_<id in the queue>`
/// (Tip.relayTip), so a set or a history that a device uploads names the same
/// tip. One that the account has already is only taken off the queue.
///
/// ONLY WITH THE TERMS that say so. For an artist who has not accepted them the
/// tips stay in the queue, and the first claim after that takes what is left.
///
/// Nobody is notified: the money came a while ago.

import type { DocumentReference, Firestore, Transaction } from "firebase-admin/firestore";
import type { PendingTipDoc } from "./store";
import {
  liveCurrentRef,
  liveSessionId,
  relayTipRef,
  relayTipWire,
  sessionTipRef,
  unassigned,
} from "./tip-destination";

/** The page's queue. */
export const waitingTips = (jar: DocumentReference) => jar.collection("pendingTips");

/**
 * The first terms that say waiting tips move into the account. It stays when
 * the app's kTermsVersion goes up: whoever accepts later terms accepts this, too.
 */
export const MOVE_TERMS_VERSION = "2026-12-30";

/** What the app notes on the account when the artist accepts (termsAcceptance). */
function acceptsMove(account: Record<string, unknown> | undefined): boolean {
  const version = (account?.["termsAcceptance"] as { version?: unknown } | undefined)?.version;
  return typeof version === "string" && version >= MOVE_TERMS_VERSION;
}

interface Home {
  uid: string;
  bandId: string;
  /** Tips from before this were paid while the page was another account's. */
  sinceMs: number;
}

/**
 * Reads what waits on [jar] and where it belongs. A transaction reads before it
 * writes, so the writes are what comes back.
 */
export async function readMove(
  tx: Transaction,
  firestore: Firestore,
  jar: DocumentReference,
  { uid, bandId, sinceMs }: Home,
  nowMs: number,
): Promise<() => void> {
  const waiting = (await tx.get(waitingTips(jar).orderBy("tsMs"))).docs.filter(
    (doc) => (doc.data() as PendingTipDoc).tsMs >= sinceMs,
  );
  if (waiting.length === 0) return () => {};
  const account = await tx.get(firestore.collection("users").doc(uid));
  if (!acceptsMove(account.data())) return () => {};

  const live = (await tx.get(liveCurrentRef(firestore, uid))).data() as Record<string, unknown> | undefined;
  const set = liveSessionId(live, bandId, nowMs);
  const setStartMs = live?.["startedAtMs"];
  const moves = waiting.map((doc) => {
    const tip = doc.data() as PendingTipDoc;
    const id = `relay_${doc.id}`;
    const archive = relayTipRef(firestore, uid, bandId, id);
    // A set takes in what was paid since its start. For any other tip the mark
    // says when it was paid, and settleSet finds its set by that.
    const inSet = set !== null && typeof setStartMs === "number" && tip.tsMs >= setStartMs
      ? sessionTipRef(firestore, uid, bandId, set, id)
      : null;
    const wire = relayTipWire({ ...tip, id }, nowMs);
    return { from: doc.ref, archive, to: inSet ?? archive, wire: inSet !== null ? wire : unassigned(wire, tip.tsMs) };
  });
  const there = await tx.getAll(...moves.flatMap(({ archive, to }) => [archive, to]));

  return () => {
    moves.forEach(({ from, to, wire }, i) => {
      if (!there[2 * i]!.exists && !there[2 * i + 1]!.exists) tx.create(to, wire);
      tx.delete(from);
    });
  };
}
