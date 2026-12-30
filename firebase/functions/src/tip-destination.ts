/// Where a cloud account's fan tip lands (#71) — the ONE destination router
/// shared by the relay POST (tip.ts) and the Stripe webhook
/// (stripe-webhook.ts), so both money paths can never disagree about what
/// "a set is running" means.
///
/// A routed tip is written straight into the account's own collections:
///
///   * a set is running for the tip's band →
///       users/{uid}/bands/{bandId}/sessions/{sessionId}/tips/{tipId}
///     — the same subcollection every device already ingests from, in the
///     exact wire shape the leader's own _publish writes
///     (app/lib/state/cloud_session_coordinator.dart);
///   * otherwise →
///       users/{uid}/bands/{bandId}/relayTips/{tipId}
///     — the band's durable archive, the shape appendRelayHistory writes
///     (app/lib/data/repository/firestore_repository.dart). This is the
///     durability win: a tip that arrives while every device of the artist
///     is offline waits in History at the next launch instead of being
///     swept unseen.
///
/// Neither destination has a cap or a TTL. The old queues (pendingTips,
/// stripeTips) were consume-once relays whose 60-doc cap and 1-hour sweep
/// were a privacy promise for an UNAUTHENTICATED jar surface; these
/// collections are the artist's own tip history inside their own account,
/// which the app has archived without bound since the cloud mirrors landed.
/// Arrival is still bounded upstream — the per-jar rate transaction for
/// relay tips, the per-uid flood valve for Stripe tips.

import type { DocumentReference, Firestore, Transaction } from "firebase-admin/firestore";
import { transactOnBusy, unchanged } from "./busy";
import type { StripeTipData } from "./stripe-events";
import type { RequestsLive } from "./types";
import { isValidJarId, MAX_QUEUE_ENTRY_COUNT, MAX_QUEUE_ENTRY_TOTAL, SONG_ID } from "./validate";

/**
 * How long past its lease a leader may stay silent before the session stops
 * counting as running — the server-side twin of the app's ONE definition of
 * liveness, CloudSessionCoordinator.staleMs / leaseAlive
 * (app/lib/state/cloud_session_coordinator.dart). `active: true` alone is a
 * lie a crashed tab leaves behind (only a clean stop clears it); the lease
 * is what actually decays. Change one, change both.
 */
export const SESSION_LEASE_STALE_MS = 2 * 60_000;

/** How long one lease lasts, the twin of CloudSessionCoordinator.leaseMs. */
export const SESSION_LEASE_MS = 45_000;

/**
 * A lease renewed this long after the end of a set means that another device
 * went on playing it. Less can be two device clocks that differ by seconds, or
 * a renewal that was under way at Stop. Longer would let a playing set be ended.
 */
export const PLAYED_ON_MS = 30_000;

/** users/{uid}/live/current — written by the app's claim transaction. */
export function liveCurrentRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("live").doc("current");
}

export function sessionTipRef(
  firestore: Firestore,
  uid: string,
  bandId: string,
  sessionId: string,
  tipId: string,
): DocumentReference {
  return firestore
    .collection("users").doc(uid)
    .collection("bands").doc(bandId)
    .collection("sessions").doc(sessionId)
    .collection("tips").doc(tipId);
}

export function relayTipRef(
  firestore: Firestore,
  uid: string,
  bandId: string,
  tipId: string,
): DocumentReference {
  return firestore
    .collection("users").doc(uid)
    .collection("bands").doc(bandId)
    .collection("relayTips").doc(tipId);
}

/**
 * The mark "no set yet": when a tip was paid that the SERVER put into the
 * band's archive because no set was running as far as it knew. settleSet
 * (set-settle.ts) moves a marked tip into the set that covers this moment. The
 * copies the app keeps in the archive carry no mark, and neither does a tip in
 * a set. The app ignores the field.
 */
export const UNASSIGNED = "unassignedAtMs";

export function unassigned(wire: Record<string, unknown>, paidAtMs: number): Record<string, unknown> {
  return { ...wire, [UNASSIGNED]: paidAtMs };
}

/**
 * The sessionId of a set that is running for THIS band, or null. Pure — the
 * whole routing decision in one testable place. Everything on the doc is
 * treated as app-written but type-checked anyway (a malformed doc routes to
 * the archive, never throws a tip away):
 *
 *  * `active === true` — a cleanly stopped session must not capture tips
 *    into a finished set's page;
 *  * the lease is alive per [SESSION_LEASE_STALE_MS] — the app's own
 *    leaseAlive, so a crashed leader's session keeps receiving tips through
 *    the whole takeover window and an abandoned one decays on schedule;
 *  * `bandId` matches — a live set for ANOTHER band of the same account
 *    does not capture this jar's tips.
 */
export function liveSessionId(
  live: Record<string, unknown> | undefined,
  bandId: string,
  nowMs: number,
): string | null {
  if (live === undefined) return null;
  if (live["active"] !== true) return null;
  if (live["bandId"] !== bandId) return null;
  const sessionId = live["sessionId"];
  if (typeof sessionId !== "string" || sessionId.length === 0) return null;
  const leaseUntil = live["leaderLeaseUntilMs"];
  if (typeof leaseUntil !== "number" || leaseUntil <= nowMs - SESSION_LEASE_STALE_MS) return null;
  return sessionId;
}

/** Whether the leader renewed its lease well after [endedAtMs], the end that
 * some device wrote into the set's document. Both are device times. The caller
 * has checked that live/current names that set. */
export function playedOn(live: Record<string, unknown> | undefined, endedAtMs: number): boolean {
  const leaseUntil = live?.["leaderLeaseUntilMs"];
  return typeof leaseUntil === "number" && leaseUntil - SESSION_LEASE_MS > endedAtMs + PLAYED_ON_MS;
}

/** The set has an end in its document and still plays: a device that was
 * offline stopped it, and another one leads it. Such an end does not count. */
export function stillPlays(
  live: Record<string, unknown> | undefined,
  bandId: string,
  sessionId: string,
  endedAtMs: number,
  nowMs: number,
): boolean {
  return liveSessionId(live, bandId, nowMs) === sessionId && playedOn(live, endedAtMs);
}

/**
 * Resolve where a routed tip for users/{uid}/bands/{bandId} lands right now:
 * one read of live/current, then [liveSessionId] decides. The write itself
 * stays with the caller — the relay POST set()s (fresh uuid ids cannot
 * collide), the webhook create()s inside its tombstone batch (the Stripe
 * object id is the idempotency key). With [tx] the read belongs to the
 * transaction that stores the tip, so a set cannot end in between.
 */
export async function routedTipRef(
  firestore: Firestore,
  uid: string,
  bandId: string,
  tipId: string,
  nowMs: number,
  tx?: Transaction,
): Promise<{ ref: DocumentReference; live: boolean }> {
  const current = liveCurrentRef(firestore, uid);
  const snap = await (tx ? tx.get(current) : current.get());
  const sessionId = liveSessionId(snap.data() as Record<string, unknown> | undefined, bandId, nowMs);
  return sessionId !== null
    ? { ref: sessionTipRef(firestore, uid, bandId, sessionId, tipId), live: true }
    : { ref: relayTipRef(firestore, uid, bandId, tipId), live: false };
}

// ---------------------------------------------------------------------------
// Wire shapes. Both destinations speak the app's Tip.toJson format
// (app/lib/domain/tip.dart) plus the `updatedAtMs` the app writes alongside —
// decoded by Tip.fromJson on every device, ordered by `createdAt`. The
// builders below REPLICATE that serializer, omit-when-default semantics
// included, so a server-written doc is byte-identical to what the leader
// would have published for the same tip. Any drift here is a wire break.

/** What the relay POST knows about an accepted tip (tip.ts). */
export interface RelayTipInput {
  /** `relay_<uuid>` — Tip.relayTip's id scheme; doubles as the doc id. */
  id: string;
  tsMs: number;
  /** Wire value, e.g. "revolut" — never "stripe" on this path. */
  method: string;
  amountMinor: number;
  /** The currency the fan actually paid in (methodCurrency), like the queue. */
  currency: string;
  /** Possibly empty — the tip form's cleaned strings. Empty means absent on
   * the wire: the app's channel decode maps '' to null, and Tip.toJson drops
   * null keys. */
  name: string;
  message: string;
  /** Set together on song-request tips (#64); absent keys otherwise. */
  songId?: string;
  songTitle?: string;
}

/**
 * A relay tip as Tip.relayTip(...).toJson() serializes it: livemode/viaService
 * true, `method` always written (relay methods are never the stripe default),
 * `verified: false` always written (fan-declared money is unverified — the
 * mark-verified flow stays app-owned, #68).
 */
export function relayTipWire(tip: RelayTipInput, updatedAtMs: number): Record<string, unknown> {
  return {
    id: tip.id,
    amountMinor: tip.amountMinor,
    currency: tip.currency,
    createdAt: tip.tsMs,
    ...(tip.name !== "" ? { name: tip.name } : {}),
    ...(tip.message !== "" ? { message: tip.message } : {}),
    livemode: true,
    viaService: true,
    method: tip.method,
    verified: false,
    ...(tip.songId !== undefined && tip.songTitle !== undefined
      ? { songId: tip.songId, songTitle: tip.songTitle }
      : {}),
    updatedAtMs,
  };
}

/**
 * A Stripe tip as the app's own Tip.fromCheckoutSession /
 * Tip.fromCardPresentCharge would round-trip through toJson(): `method` and
 * `verified` are OMITTED (stripe and true are Tip's defaults — Stripe money
 * arrives verified), `inPerson` written only when true, `paymentIntentId`
 * when known. `id` is the Stripe object id (cs_… / ch_…) and must equal the
 * doc id.
 */
export function stripeTipWire(id: string, tip: StripeTipData, updatedAtMs: number): Record<string, unknown> {
  return {
    id,
    amountMinor: tip.amountMinor,
    currency: tip.currency,
    createdAt: tip.tsMs,
    ...(tip.name !== "" ? { name: tip.name } : {}),
    ...(tip.message !== "" ? { message: tip.message } : {}),
    livemode: tip.livemode,
    viaService: true,
    ...(tip.paymentIntentId !== null ? { paymentIntentId: tip.paymentIntentId } : {}),
    ...(tip.inPerson ? { inPerson: true } : {}),
    ...(tip.songId !== undefined ? { songId: tip.songId } : {}),
    ...(tip.songTitle !== undefined && tip.songTitle !== "" ? { songTitle: tip.songTitle } : {}),
    updatedAtMs,
  };
}

// ---------------------------------------------------------------------------
// Server-computed request aggregates (#71 Phase 3). On a routed jar the
// fan-page queue (requestsLive.songs on the jar doc) is no longer a
// leader-published mirror of the session — every accepted request tip bumps
// its own entry at write time, so /queue keeps counting with nobody leading.
// The app's leader keeps owning ONLY the verdicts (played/skipped), published
// through setJarRequests. When a set names itself there, its songs are counted
// from its stored tips (requestsOfSet), whatever the device has heard of them.
//
// EACH TIP COUNTS ONCE. A fan-page tip is stored and counted in one
// transaction (tip.ts). A card tip is stored first and counted right after, so
// that a display aggregate cannot hold up the money. `counted` names the card
// tips that the songs have already: from a list made in between, or from a first
// attempt whose answer got lost.

/** How many card tips `counted` names at most, about 35 KB. Each set starts it
 * again; this is for a page where no set names itself. */
const MAX_COUNTED = 500;

/** The card tips that the songs have after [added] came to them. The newest
 * stay, because only those can still come a second time. */
export const countedWith = (before: string[] | undefined, added: string[]): string[] =>
  [...new Set([...(before ?? []), ...added])].slice(-MAX_COUNTED);

/**
 * The dot-path update that folds one accepted request tip into
 * requestsLive.songs — pure, so the relay POST's transaction (tip.ts) and the
 * webhook's (bumpJarRequestsForBand below) cannot disagree. Null when there
 * is nothing to bump into: a jar whose window was never armed has no
 * requestsLive, and writing a partial one would hand the readers a doc with
 * no openUntilMs. The songId is re-checked against [SONG_ID] because it
 * becomes a field PATH — tip.ts validates it anyway, but the webhook's copy
 * comes from a connection doc written months earlier.
 *
 * Totals clamp at the published wire bounds (validate.ts) instead of
 * refusing: the tip itself is already accepted, only the display aggregate
 * saturates. An existing verdict survives the bump; a first request queues.
 *
 * [cardTipId] is given for a tip that was stored before this: null, too, when
 * the songs have it already.
 */
export function requestBumpFields(
  live: RequestsLive | undefined,
  songId: string,
  amountMinor: number,
  nowMs: number,
  cardTipId?: string,
): Record<string, unknown> | null {
  if (live === undefined || !SONG_ID.test(songId)) return null;
  if (cardTipId !== undefined && live.counted?.includes(cardTipId)) return null;
  const prev = live.songs?.[songId];
  return {
    [`requestsLive.songs.${songId}.t`]: Math.min((prev?.t ?? 0) + amountMinor, MAX_QUEUE_ENTRY_TOTAL),
    [`requestsLive.songs.${songId}.c`]: Math.min((prev?.c ?? 0) + 1, MAX_QUEUE_ENTRY_COUNT),
    [`requestsLive.songs.${songId}.s`]: prev?.s ?? "q",
    ...(cardTipId !== undefined ? { "requestsLive.counted": countedWith(live.counted, [cardTipId]) } : {}),
    "requestsLive.updatedAtMs": nowMs,
  };
}

/** What fans asked for in one set, by its stored tips. */
export interface RequestsOfSet {
  songs: Record<string, { t: number; c: number }>;
  /** The card tips among them. */
  cardTips: string[];
}

/**
 * Counts the requests of a set from its stored tips. To be read after the page,
 * and written only when the page is still the same: every tip of a fan changes
 * it, so one that arrives meanwhile makes the count start again. It locks
 * nothing, because a fan's tip must not wait for it. One read per request tip
 * of the set.
 */
export async function requestsOfSet(
  firestore: Firestore,
  uid: string,
  bandId: string,
  sessionId: string,
): Promise<RequestsOfSet> {
  const tips = firestore
    .collection("users").doc(uid)
    .collection("bands").doc(bandId)
    .collection("sessions").doc(sessionId)
    .collection("tips");
  // Every text: a plain tip has no songId.
  const found = await tips.where("songId", ">=", "").get();
  const songs: RequestsOfSet["songs"] = {};
  const cardTips: string[] = [];
  for (const doc of found.docs) {
    const { songId, amountMinor } = doc.data();
    if (typeof songId !== "string" || !SONG_ID.test(songId) || typeof amountMinor !== "number") continue;
    const { t, c } = songs[songId] ?? { t: 0, c: 0 };
    songs[songId] = { t: Math.min(t + amountMinor, MAX_QUEUE_ENTRY_TOTAL), c: Math.min(c + 1, MAX_QUEUE_ENTRY_COUNT) };
    if (!doc.id.startsWith("relay_")) cardTips.push(doc.id);
  }
  return { songs, cardTips };
}

/** The route half the connection doc lacks: users/{uid}/bands/{bandId}'s
 * relayJar blob names the jar (same reverse map account deletion walks,
 * account.ts). */
interface JarRouteDoc {
  ownerUid?: string | null;
  bandId?: string | null;
  requestsLive?: RequestsLive;
}

/**
 * The Stripe twin of the relay POST's in-transaction bump: a paid
 * song-request link is a request tip too, and without this the fan page
 * would silently stop counting Stripe requests the day the leader stopped
 * publishing totals. Called AFTER the webhook's tip batch commits — the
 * batch is the exactly-once arbiter (a redelivery that loses the create()
 * race never gets here), so the bump is at-most-once per Stripe object. The
 * page can have the tip already (requestBumpFields).
 *
 * Best-effort by contract: the caller must not fail the webhook over a
 * display aggregate. Every hop distrusts its input — the band blob may name
 * a jar that expired or was re-claimed, so the bump only lands when the
 * jar's own route points straight back at this uid + band.
 */
export async function bumpJarRequestsForBand(
  firestore: Firestore,
  uid: string,
  bandId: string,
  songId: string,
  amountMinor: number,
  nowMs: number,
  tipId: string,
): Promise<void> {
  const band = await firestore
    .collection("users").doc(uid)
    .collection("bands").doc(bandId)
    .get();
  const jarId = (band.get("relayJar") as { jarId?: unknown } | undefined)?.jarId;
  if (typeof jarId !== "string" || !isValidJarId(jarId)) return;
  const ref = firestore.collection("jars").doc(jarId);
  await transactOnBusy(firestore, async (tx) => {
    const snap = await ref.get();
    const jar = snap.data() as JarRouteDoc | undefined;
    if (jar === undefined || jar.ownerUid !== uid || jar.bandId !== bandId) return;
    const bump = requestBumpFields(jar.requestsLive, songId, amountMinor, nowMs, tipId);
    if (bump !== null) tx.update(ref, bump, unchanged(snap));
  });
}
