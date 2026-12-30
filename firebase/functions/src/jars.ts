/// Device-facing jar lifecycle, as callables. Auth model ported from the
/// worker: the jar secret (sha256 at rest, timing-safe compare) remains the
/// root credential; a Firebase uid becomes a convenience principal once the
/// app claims the jar with it. All handlers require a signed-in caller
/// (anonymous auth counts — it is the app's transport identity).

import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { ipQuotaKey, newJarId, newSecret, sha256Hex, verifySecret } from "./auth";
import { transactOnBusy, unchanged } from "./busy";
import { DIRECT_HOPS, clientIp } from "./client-ip";
import { requireFreshSession } from "./devices";
import { IP_HASH_SALT } from "./params";
import {
  CREATES_PER_IP_PER_HOUR,
  CREATES_PER_UID_PER_DAY,
  DAY_MS,
  MAX_READER_UIDS,
  REQUESTS_PER_UID_PER_HOUR,
  accountDeletionRef,
  bumpQuota,
  db,
  expiryTimestamp,
  jarAuthRef,
  jarRef,
  type JarDoc,
} from "./store";
import { liveCurrentRef, liveSessionId, requestsOfSet, type RequestsOfSet } from "./tip-destination";
import { isValidBandId, runTransactionWithRetry } from "./stripe-store";
import { readMove } from "./waiting-tips";
import { isValidJarId, validateProfile, validateRequestsConfig, validateRequestsQueue, validateRequestsStatuses, validateStripeLinkCurrency, validateSuggestedAmounts } from "./validate";

import type { Firestore, Transaction } from "firebase-admin/firestore";
import type { JarProfile, RequestsLive, StripeLinkCurrency, SuggestedAmounts } from "./types";

export const TIP_URL_BASE = "https://tip.live.tips/t/";

export function requireUid(request: CallableRequest): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "sign-in required");
  return uid;
}

export function dataObject(request: CallableRequest): Record<string, unknown> {
  const data: unknown = request.data;
  if (typeof data !== "object" || data === null || Array.isArray(data)) {
    throw new HttpsError("invalid-argument", "payload must be an object");
  }
  return data as Record<string, unknown>;
}

function requireJarId(data: Record<string, unknown>): string {
  const jarId = data["jarId"];
  // Malformed ids get the same answer as missing jars (anti-enumeration).
  if (typeof jarId !== "string" || !isValidJarId(jarId)) {
    throw new HttpsError("not-found", "not found");
  }
  return jarId;
}

/**
 * Owner-or-secret authorization for update/delete/seen: the caller either
 * owns the jar (ownerUid) or presents the jar secret. Returns the jar doc and
 * whether a valid jar secret was presented.
 *
 * `viaSecret` is what the callers gate the revocation watermark on. The jar
 * secret is the root credential and stands on its own — a caller holding it
 * need not be a fresh session. But the owner-uid path rides only the Firebase
 * session, and onCall accepts a still-valid ID token for up to ~1h after the
 * kill switch fired; so an owner-only caller must clear requireFreshSession
 * before it may mutate the jar (updateJarProfile could swap the payout
 * methods to a thief's). Computed independently of the ownerUid short-circuit
 * so an owner who ALSO presents the secret is credited the secret.
 */
async function authorizeJar(
  jarId: string,
  uid: string,
  secret: unknown,
): Promise<{ jar: JarDoc; viaSecret: boolean }> {
  const firestore = db();
  const [jarSnap, authSnap] = await firestore.getAll(jarRef(firestore, jarId), jarAuthRef(firestore, jarId));
  const jar = jarSnap?.data() as JarDoc | undefined;
  const secretHash = authSnap?.get("secretHash") as string | undefined;
  if (!jar || !secretHash) throw new HttpsError("not-found", "not found");
  const viaSecret = secret !== undefined && verifySecret(secret, secretHash);
  if (jar.ownerUid === uid) return { jar, viaSecret };
  if (viaSecret) return { jar, viaSecret };
  throw new HttpsError("permission-denied", "unauthorized");
}

/**
 * The artist's own amounts, sent BESIDE the profile. Absent leaves what the
 * page has: an app from before this setting re-sends the profile regularly and
 * must not take the amounts away. null goes back to the usual ones.
 */
function suggestedAmountsPatch(
  data: Record<string, unknown>,
): { suggestedAmounts?: SuggestedAmounts | null } {
  const raw = data["suggestedAmounts"];
  if (raw === undefined) return {};
  if (raw === null) return { suggestedAmounts: null };
  const amounts = validateSuggestedAmounts(raw);
  if (!amounts.ok) throw new HttpsError("invalid-argument", amounts.error);
  return { suggestedAmounts: amounts.value };
}

/**
 * What the card link of [profile] takes, also sent beside the profile. It is
 * kept with the address it is about: an old app that puts another link on the
 * page sends no currency, and the kept one stops counting by itself.
 */
function stripeLinkPatch(
  data: Record<string, unknown>,
  profile: JarProfile,
): { stripeLink?: StripeLinkCurrency } {
  const raw = data["stripeLinkCurrency"];
  const url = profile.methods.stripeUrl;
  if (raw === undefined || url === undefined) return {};
  const currency = validateStripeLinkCurrency(raw);
  if (!currency.ok) throw new HttpsError("invalid-argument", currency.error);
  return { stripeLink: { url, currency: currency.value } };
}

// ---------------------------------------------------------------------------

export async function createJarHandler(
  request: CallableRequest,
): Promise<{ jarId: string; secret: string; tipUrl: string }> {
  const uid = requireUid(request);
  const data = dataObject(request);

  const profileRaw = data["profile"];
  if (typeof profileRaw !== "object" || profileRaw === null || Array.isArray(profileRaw)) {
    throw new HttpsError("invalid-argument", "profile must be an object");
  }
  const profile = validateProfile(profileRaw as Record<string, unknown>);
  if (!profile.ok) throw new HttpsError("invalid-argument", profile.error);
  const beside = { ...suggestedAmountsPatch(data), ...stripeLinkPatch(data, profile.value) };
  const owned = data["owned"] === true;

  // Fails closed on a missing salt: the quota key is a salted hash of the
  // IP, and an unsalted one would be the IP itself in all but name. No
  // default salt, no jar.
  const salt = IP_HASH_SALT.value();
  if (!salt) throw new HttpsError("internal", "server misconfigured");

  const firestore = db();
  // A token outlives its account by up to an hour, and nobody would come back
  // for a guest's page made in that time.
  if ((await accountDeletionRef(firestore, uid).get()).exists) {
    throw new HttpsError("failed-precondition", "this account was deleted");
  }
  // A page of the account needs a session that may use the account. A page that
  // belongs to nobody needs only a uid.
  if (owned) await requireFreshSession(firestore, uid, request);
  const now = Date.now();
  // NOT rawRequest.ip: the platform-appended header entry is the only
  // address a caller cannot write (see client-ip.ts).
  const ip = clientIp(request.rawRequest, DIRECT_HOPS);

  const uidAllowed = await bumpQuota(
    firestore, `create-uid-${uid}`, Math.floor(now / DAY_MS), CREATES_PER_UID_PER_DAY, 2 * DAY_MS,
  );
  const ipAllowed = uidAllowed && await bumpQuota(
    firestore, ipQuotaKey(ip, salt, "create"), Math.floor(now / 3_600_000), CREATES_PER_IP_PER_HOUR, 2 * 3_600_000,
  );
  if (!uidAllowed || !ipAllowed) {
    throw new HttpsError("resource-exhausted", "creation limit reached, try later");
  }

  const jarId = newJarId();
  const secret = newSecret();

  const jar: JarDoc = {
    profile: profile.value,
    ...beside,
    // ownerUid stays null unless the app explicitly claims ownership; a
    // reader uid alone must not pin the jar to an account's lifetime.
    ownerUid: owned ? uid : null,
    readerUids: [uid],
    createdAtMs: now,
    lastSeenDay: Math.floor(now / DAY_MS),
    tipsDay: 0,
    tipsToday: 0,
    tipsTotal: 0,
    expiresAt: expiryTimestamp(now),
  };

  const batch = firestore.batch();
  // create(), not set(): a jarId collision (2^-128) must fail, not merge.
  batch.create(jarRef(firestore, jarId), jar);
  batch.create(jarAuthRef(firestore, jarId), { secretHash: sha256Hex(secret) });
  await batch.commit();

  return { jarId, secret, tipUrl: `${TIP_URL_BASE}${jarId}` };
}

/**
 * Claim a jar with its secret: always joins readerUids; with {owned: true}
 * also asserts ownership, and may carry `bandId` — the second half of the tip
 * route (#71, see JarDoc.bandId). The route semantics, exactly:
 *
 *  * owned + bandId      → ownerUid = uid, bandId stored: the route is
 *                          (re)established and fan tips go server-direct.
 *  * owned, no bandId    → ownerUid = uid; an existing bandId survives ONLY
 *                          if the jar already belonged to this same uid
 *                          (a pre-#71 app re-claiming its own jar must not
 *                          tear the route down). Ownership moving to a
 *                          DIFFERENT uid clears it — the old bandId names a
 *                          band under the OLD owner's account, and keeping
 *                          it would route money across accounts.
 *  * not owned           → reader join only; ownerUid and bandId untouched,
 *                          whoever owns the jar keeps their route.
 *  * bandId without owned → invalid-argument: a bandId is only meaningful
 *                          under the uid that owns the jar, and storing a
 *                          non-owner's band next to someone else's ownerUid
 *                          would BE the cross-account route above.
 *
 * The secret alone makes a reader. Ownership puts the page under the account, so
 * it needs a session that may use the account, too.
 */
export async function claimJarHandler(request: CallableRequest): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);
  const owned = data["owned"] === true;

  const bandIdRaw = data["bandId"];
  if (bandIdRaw !== undefined) {
    if (!isValidBandId(bandIdRaw)) throw new HttpsError("invalid-argument", "invalid bandId");
    if (!owned) throw new HttpsError("invalid-argument", "bandId requires owned");
  }
  const bandId = bandIdRaw as string | undefined;

  const firestore = db();
  const authSnap = await jarAuthRef(firestore, jarId).get();
  const secretHash = authSnap.get("secretHash") as string | undefined;
  if (!secretHash) throw new HttpsError("not-found", "not found");
  if (!verifySecret(data["secret"], secretHash)) {
    throw new HttpsError("unauthenticated", "unauthorized");
  }
  if (owned) await requireFreshSession(firestore, uid, request);

  // A fan's tip and other devices of the artist want the same page.
  await runTransactionWithRetry(firestore, async (tx) => {
    const ref = jarRef(firestore, jarId);
    const snap = await tx.get(ref);
    const jar = snap.data() as JarDoc | undefined;
    if (!jar) throw new HttpsError("not-found", "not found");
    const readers = jar.readerUids.includes(uid) ? jar.readerUids : [...jar.readerUids, uid];
    if (readers.length > MAX_READER_UIDS) {
      throw new HttpsError("resource-exhausted", "too many devices linked to this jar");
    }
    const now = Date.now();
    const takenOver = owned && jar.ownerUid != null && jar.ownerUid !== uid;
    const ownerSinceMs = takenOver ? now : jar.ownerSinceMs;
    const route = bandId ?? (jar.ownerUid === uid ? jar.bandId : null);
    // The tips that wait for a device come along into the account.
    const move = owned && route != null
      ? await readMove(tx, firestore, ref, { uid, bandId: route, sinceMs: ownerSinceMs ?? 0 }, now)
      : null;
    tx.update(ref, {
      readerUids: readers,
      ...(owned ? { ownerUid: uid } : {}),
      ...(takenOver ? { ownerSinceMs: now } : {}),
      ...(bandId !== undefined
        ? { bandId }
        // null, not delete(): the route test is `!= null` either way, and a
        // tombstoned field reads the same as a never-written one everywhere.
        : owned && jar.ownerUid !== uid && jar.bandId != null
          ? { bandId: null }
          : {}),
    });
    move?.();
  });

  return { ok: true };
}

export async function updateJarProfileHandler(request: CallableRequest): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);

  const profileRaw = data["profile"];
  if (typeof profileRaw !== "object" || profileRaw === null || Array.isArray(profileRaw)) {
    throw new HttpsError("invalid-argument", "profile must be an object");
  }
  const profile = validateProfile(profileRaw as Record<string, unknown>);
  if (!profile.ok) throw new HttpsError("invalid-argument", profile.error);
  const beside = { ...suggestedAmountsPatch(data), ...stripeLinkPatch(data, profile.value) };

  const { viaSecret } = await authorizeJar(jarId, uid, data["secret"]);
  // Owner-uid path rides only the Firebase session, which onCall accepts for
  // ~1h past the kill switch. Gate it on the revocation watermark so a revoked
  // session cannot swap the payout methods to a thief's. A secret-bearing
  // caller holds the root credential and is exempt.
  if (!viaSecret) await requireFreshSession(db(), uid, request);
  const now = Date.now();
  await jarRef(db(), jarId).update({
    profile: profile.value,
    ...beside,
    lastSeenDay: Math.floor(now / DAY_MS),
    expiresAt: expiryTimestamp(now),
  });
  return { ok: true };
}

/**
 * How long one "open" lasts. Requests need a live publisher: the deadline is
 * long enough to survive a whole show without a re-open, and short enough
 * that a jar whose app died stops selling requests by the next day. Every
 * queue push while open re-arms it (a publishing leader is proof of life).
 */
export const REQUESTS_OPEN_MS = 12 * 3_600_000;

/**
 * Song requests (#64): publish the library/config, flip the open window, and
 * push live queue state — wholesale (`queue`, the local-jar leader's mirror)
 * or verdicts-only (`statuses`, the routed-jar leader's half now that totals
 * are server-computed, #71 Phase 3) — any subset per call, except queue and
 * statuses together. All writes are field-targeted
 * (dot paths), never a doc set: `open` alone must not clobber the queue, a
 * config push must not touch requestsLive, and NOTHING here touches profile,
 * lastSeenDay or expiresAt — keep-alive belongs to jarSeen and the daily
 * profile re-push, and a request flow that stamped it would keep abandoned
 * jars alive.
 *
 * `resetBy` names the set that `queue` belongs to. The page of an account then
 * takes only the verdicts from it: a device can lack tips, or have heard of one
 * before the server. The numbers are the server's own. When the page belongs to
 * another set so far, that one's songs go, and this set's are counted from its
 * stored tips. The same happens when `queue` has more requests for a song than
 * the page: a fan paid through a page that the band has no more. In a
 * transaction on the version of the page that was read, so that no tip and no
 * second copy of the call falls between the look at the jar and the write.
 *
 * `closeOf` names the set that a late close is for. It is ignored when a newer
 * set has reset the page: that one may just have opened. The name of an older
 * set says nothing, because a set that takes requests only later on leaves it
 * there. A close without `closeOf` always closes: a page without an account
 * knows no names of sets, and older apps send none at Stop.
 */
export async function setJarRequestsHandler(request: CallableRequest): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);

  const configRaw = data["config"];
  const openRaw = data["open"];
  const queueRaw = data["queue"];
  const statusesRaw = data["statuses"];
  if (configRaw === undefined && openRaw === undefined && queueRaw === undefined && statusesRaw === undefined) {
    throw new HttpsError("invalid-argument", "one of config, open, queue or statuses is required");
  }
  if (openRaw !== undefined && typeof openRaw !== "boolean") {
    throw new HttpsError("invalid-argument", "open must be a boolean");
  }

  if (data["resetBy"] !== undefined && (queueRaw === undefined || !isValidSetId(data["resetBy"]))) {
    throw new HttpsError("invalid-argument", "resetBy must be a set id and needs a queue");
  }

  if (data["closeOf"] !== undefined) {
    const closesOnly = openRaw === false && configRaw === undefined && queueRaw === undefined && statusesRaw === undefined;
    if (!closesOnly || !isValidSetId(data["closeOf"])) {
      throw new HttpsError("invalid-argument", "closeOf must be a set id and goes with open: false alone");
    }
  }

  const { viaSecret } = await authorizeJar(jarId, uid, data["secret"]);
  // Same watermark gate as updateJarProfile: a revoked owner-uid session must
  // not keep publishing (or re-pricing) the request catalogue. Secret-bearing
  // callers hold the root credential and are exempt.
  if (!viaSecret) await requireFreshSession(db(), uid, request);

  const now = Date.now();
  // Per-uid, not per-jar: the quota is about a runaway client, and a client
  // publishes for every jar it holds with the same loop.
  const allowed = await bumpQuota(
    db(), `jar-requests-${uid}`, Math.floor(now / 3_600_000), REQUESTS_PER_UID_PER_HOUR, 2 * 3_600_000,
  );
  if (!allowed) throw new HttpsError("resource-exhausted", "too many request updates, try later");

  const ref = jarRef(db(), jarId);
  await transactOnBusy(db(), async (tx) => {
    const snap = await ref.get();
    if (!snap.exists) throw new HttpsError("not-found", "not found");
    const jar = snap.data() as JarDoc;
    const stored = await storedRequests(tx, data, jar, now);
    if (stored === "over") return;
    const update = requestsUpdate(data, jar, now, stored);
    // Statuses against a jar that never armed a window is the one path that
    // produces nothing to write — and Firestore refuses an empty update().
    if (Object.keys(update).length > 0) tx.update(ref, update, unchanged(snap));
  });
  return { ok: true };
}

/** What a set's id looks like (`ses_<base36>`), as loose as a band's. */
const isValidSetId = isValidBandId;

/** When a set began, in ms, as its id says. NaN when the id does not say it. */
const setStart = (id: unknown): number =>
  typeof id === "string" && /^ses_[0-9a-z]+$/.test(id) ? parseInt(id.slice(4), 36) : NaN;

type Songs = RequestsLive["songs"];

function queueOf(data: Record<string, unknown>): Songs | undefined {
  const raw = data["queue"];
  if (raw === undefined) return undefined;
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) {
    throw new HttpsError("invalid-argument", "queue must be an object");
  }
  const queue = validateRequestsQueue(raw as Record<string, unknown>);
  if (!queue.ok) throw new HttpsError("invalid-argument", queue.error);
  return queue.value;
}

/**
 * The stored requests of the set that the message names, when the page needs
 * them: it belongs to another set so far, or the app has heard of more requests
 * than the page counts. Null when it does not, or when the server does not have
 * the tips of this page. "over" when the message is from a set that does not run
 * any more, while the page's own does.
 */
async function storedRequests(
  tx: Transaction,
  data: Record<string, unknown>,
  jar: JarDoc,
  now: number,
): Promise<RequestsOfSet | "over" | null> {
  const queue = queueOf(data);
  const set = data["resetBy"] as string | undefined;
  const { ownerUid, bandId, requestsLive: live } = jar;
  if (queue === undefined || set === undefined || ownerUid == null || bandId == null) return null;
  if (live?.resetBy === set) {
    const lacks = Object.entries(queue).some(([id, song]) => song.c > (live.songs?.[id]?.c ?? 0));
    if (!lacks) return null;
  } else if (live?.resetBy !== undefined) {
    const current = (await tx.get(liveCurrentRef(db(), ownerUid))).data();
    if (liveSessionId(current, bandId, now) === live.resetBy) return "over";
  }
  return requestsOfSet(db(), ownerUid, bandId, set);
}

/**
 * The songs of one set: what the page has counted, with the requests in
 * [stored] that it lacks, and the artist's verdicts from [queue]. Never fewer
 * than before: the page also counts tips that are not in the set yet
 * (set-settle.ts). `cards` are the card tips of the songs that were taken from
 * [stored]. Those of the others are still to come, one by one.
 */
function songsOfSet(counted: Songs, stored: RequestsOfSet | null, queue: Songs): { songs: Songs; cards: string[] } {
  const songs = { ...counted };
  const taken: string[] = [];
  for (const [id, { t, c, cards }] of Object.entries(stored?.songs ?? {})) {
    const before = songs[id];
    if (c <= (before?.c ?? 0)) continue;
    songs[id] = { t: Math.max(t, before?.t ?? 0), c, s: before?.s ?? "q" };
    taken.push(...cards);
  }
  for (const [id, { s }] of Object.entries(queue)) {
    if (songs[id] !== undefined) songs[id] = { ...songs[id], s };
  }
  return { songs, cards: taken };
}

/** The fields one setJarRequests call changes on [jar]. */
function requestsUpdate(
  data: Record<string, unknown>,
  jar: JarDoc,
  now: number,
  stored: RequestsOfSet | null,
): Record<string, unknown> {
  const configRaw = data["config"];
  const openRaw = data["open"];
  const resetBy = data["resetBy"];
  const statusesRaw = data["statuses"];

  const update: Record<string, unknown> = {};

  // Not true with a time that cannot be read, so the page closes then.
  if (setStart(jar.requestsLive?.resetBy) > setStart(data["closeOf"])) return update;

  if (configRaw !== undefined) {
    if (typeof configRaw !== "object" || configRaw === null || Array.isArray(configRaw)) {
      throw new HttpsError("invalid-argument", "config must be an object");
    }
    // Prices are bounds-checked against the JAR's currency — requests are
    // always denominated in it.
    const config = validateRequestsConfig(configRaw as Record<string, unknown>, jar.profile.currency);
    if (!config.ok) throw new HttpsError("invalid-argument", config.error);
    update["requestsConfig"] = config.value;
  }

  const queue = queueOf(data);
  if (queue !== undefined) {
    if (statusesRaw !== undefined) {
      throw new HttpsError("invalid-argument", "queue and statuses are mutually exclusive");
    }
    const live = jar.requestsLive;
    // Named before: the page counts this set by itself since.
    const same = resetBy !== undefined && live?.resetBy === resetBy;
    const ofSet = same || stored !== null ? songsOfSet(same ? live?.songs ?? {} : {}, stored, queue) : null;
    update["requestsLive.songs"] = ofSet?.songs ?? queue;
    if (resetBy !== undefined) update["requestsLive.resetBy"] = resetBy;
    if (ofSet !== null && stored !== null) {
      update["requestsLive.counted"] = [...new Set([...(same ? live?.counted ?? [] : []), ...ofSet.cards])];
      if (!same) update["requestsLive.bumped"] = [];
    }
    update["requestsLive.currency"] = jar.profile.currency;
    update["requestsLive.updatedAtMs"] = now;
    // A queue push while open (or opened by this very call) re-arms the
    // deadline: a publishing leader is alive, so the window should not lapse
    // mid-show.
    if ((live?.openUntilMs ?? 0) > now || openRaw === true) {
      update["requestsLive.openUntilMs"] = now + REQUESTS_OPEN_MS;
    } else if (live?.openUntilMs === undefined) {
      update["requestsLive.openUntilMs"] = 0;
    }
  }

  if (statusesRaw !== undefined) {
    // The routed-jar leader's half of the queue (#71 Phase 3): totals are
    // server-computed at tip-accept time, the app publishes ONLY its
    // played/skipped verdicts — field-targeted `s` writes that can never
    // clobber a concurrently bumped t/c. Ids the map doesn't hold yet are
    // skipped, not upserted: a verdict without a request means nothing to
    // the fan page, and the full map is resent on every publish, so a
    // race-skipped one lands next time. Mutually exclusive with `queue` —
    // a wholesale set and a dot path under it cannot share one update().
    if (typeof statusesRaw !== "object" || statusesRaw === null || Array.isArray(statusesRaw)) {
      throw new HttpsError("invalid-argument", "statuses must be an object");
    }
    const statuses = validateRequestsStatuses(statusesRaw as Record<string, unknown>);
    if (!statuses.ok) throw new HttpsError("invalid-argument", statuses.error);
    // No requestsLive, no verdicts: dot paths under a doc field that does not
    // exist would mint a PARTIAL requestsLive — updatedAtMs with no
    // openUntilMs — which the /queue reader takes for an open window (the
    // 2026-07-14 partial-shape family). Arming the window is the open flow's
    // job; verdicts for a window that never existed mean nothing anyway.
    if (jar.requestsLive !== undefined) {
      const existing = jar.requestsLive.songs ?? {};
      for (const [id, s] of Object.entries(statuses.value)) {
        if (existing[id] !== undefined) update[`requestsLive.songs.${id}.s`] = s;
      }
      update["requestsLive.updatedAtMs"] = now;
      // Same proof-of-life re-arm as a queue push: verdicts flow only while
      // an artist is actually running the show.
      if ((jar.requestsLive.openUntilMs ?? 0) > now || openRaw === true) {
        update["requestsLive.openUntilMs"] = now + REQUESTS_OPEN_MS;
      }
    }
  }

  if (openRaw !== undefined) {
    // After the queue block on purpose: an explicit open:false in the same
    // call wins over the queue's re-arm.
    update["requestsLive.openUntilMs"] = openRaw ? now + REQUESTS_OPEN_MS : 0;
    update["requestsLive.updatedAtMs"] = now;
    // Go-live arms `open` before the leader has published any queue; without
    // this a fresh doc holds requestsLive with no `songs` and the page/queue
    // readers would meet an undefined map.
    if (openRaw === true && queue === undefined && jar.requestsLive?.songs === undefined) {
      update["requestsLive.songs"] = {};
      update["requestsLive.currency"] = jar.profile.currency;
    }
  }

  return update;
}

/**
 * The jar and everything under it — the doc, private/{auth,rate}, any pending
 * tips — in one move; nothing under a deleted jar may survive it, and the
 * public tip page dies with the doc. Exported: deleting an account walks its
 * bands' jars through this same door (account.ts), where there is no jar
 * secret to present and the caller is the server itself.
 */
export async function purgeJar(firestore: Firestore, jarId: string): Promise<void> {
  await firestore.recursiveDelete(jarRef(firestore, jarId));
}

export async function deleteJarHandler(request: CallableRequest): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);
  const { viaSecret } = await authorizeJar(jarId, uid, data["secret"]);
  // Same watermark gate as updateJarProfile: a revoked owner-uid session must
  // not be able to delete (deface) the artist's tip pages. Secret-bearing
  // callers are exempt.
  if (!viaSecret) await requireFreshSession(db(), uid, request);
  await purgeJar(db(), jarId);
  return { ok: true };
}

export async function rotateJarSecretHandler(request: CallableRequest): Promise<{ secret: string }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);

  // Rotation always requires the outgoing secret — owning uid is not enough,
  // matching the worker (the secret is the root credential).
  const firestore = db();
  const authSnap = await jarAuthRef(firestore, jarId).get();
  const secretHash = authSnap.get("secretHash") as string | undefined;
  if (!secretHash) throw new HttpsError("not-found", "not found");
  if (!verifySecret(data["secret"], secretHash)) {
    throw new HttpsError("unauthenticated", "unauthorized");
  }

  const secret = newSecret();
  const now = Date.now();
  const batch = firestore.batch();
  batch.update(jarAuthRef(firestore, jarId), { secretHash: sha256Hex(secret) });
  // Rotation revokes every other device's read access, like the worker's
  // rotate closed every socket: only the rotating caller stays linked.
  batch.update(jarRef(firestore, jarId), {
    readerUids: [uid],
    lastSeenDay: Math.floor(now / DAY_MS),
    expiresAt: expiryTimestamp(now),
  });
  await batch.commit();
  return { secret };
}

export async function jarSeenHandler(request: CallableRequest): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const jarId = requireJarId(data);
  const { jar, viaSecret } = await authorizeJar(jarId, uid, data["secret"]);
  // The lowest-value of the three (it only bumps the keep-alive clock), but
  // gated for the same reason and at trivial cost: jarSeen is the daily
  // re-push, not a hot path, and already reads two jar docs — one more read of
  // the watermark is proportionate, and a revoked session should not be able
  // to keep an abandoned jar alive. Secret-bearing callers are exempt.
  if (!viaSecret) await requireFreshSession(db(), uid, request);

  const now = Date.now();
  const today = Math.floor(now / DAY_MS);
  await jarRef(db(), jarId).update({
    lastSeenDay: today,
    expiresAt: expiryTimestamp(now),
    // A new day zeroes the daily counter; the next tip restarts it.
    ...(jar.tipsDay !== today ? { tipsDay: today, tipsToday: 0 } : {}),
  });
  return { ok: true };
}
