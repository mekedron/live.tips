/// Device management + QR add-device linking, as callables.
///
/// Two revocation layers, honestly separated:
///  - revokeDevice flips users/{uid}/devices/{id}.revoked — a COOPERATIVE
///    signal only. The target app observes its own doc, or asks accountExists
///    when it cannot, removes the account's Stripe keys and signs out; a
///    hostile client can simply ignore it. It exists for the common case
///    ("my old phone is in a drawer"), not the hostile one. Two things clear
///    the flag: the confirm tap of "Add device", and readmitDevice after a new
///    sign-in with Google or Apple.
///  - revokeAllOtherDevices is the real kill switch: it stamps the
///    sessionsValidAfterMs watermark (rules cut every pre-watermark ID token
///    off users/** immediately), expires the uid's open QR grants (a
///    confirmed link code would otherwise mint a fresh POST-watermark token
///    through the unauthenticated collect handler), AND revokes refresh
///    tokens server-side, so stolen sessions die within the ID-token hour and
///    cannot renew. The caller's own session dies with the rest — so the
///    handler mints it a fresh custom token AFTER the revoke and hands it
///    back, and the client signs straight back in with it. That is the whole
///    re-entry: no provider round-trip at the one moment the account's
///    credentials are down (#34).
///
/// ONE QR flow lives here — ADD A DEVICE (linkCodes, linkcodes.ts): the
/// SIGNED-IN device shows the QR, the NEW device scans it, the signed-in
/// device confirms. pending→claimed→confirmed→used. The venue tablet takes
/// the same route (it scans the artist's QR); there is no separate
/// unsigned-device ceremony.
///
/// The QR carries only the code and the token is only collectable by the
/// device holding a nonce that never appeared in the QR — see linkcodes.ts for
/// why a photographed QR is useless.

import { getAuth, type DecodedIdToken, type UserInfo, type UserRecord } from "firebase-admin/auth";
import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { ipQuotaKey, sha256Hex, verifySecret } from "./auth";
import { DIRECT_HOPS, clientIp } from "./client-ip";
import { dataObject, requireUid } from "./jars";
import {
  isAnonymousProvider,
  isGoogleOrApple,
  isValidLinkCode,
  linkCodeExpiryMs,
  MAX_LIVE_LINK_CODES,
  newLinkCode,
  newLinkNonce,
  REQUESTER_NAME_MAX,
  REQUESTER_PLATFORM_MAX,
  requesterField,
  decideCollect,
  decideConfirm,
  decideRedeem,
  type LinkCodeSnapshot,
  type LinkCodeStatus,
} from "./linkcodes";
import { IP_HASH_SALT } from "./params";
import {
  idInToken,
  keptMethods,
  keptSince,
  kindOf,
  linkedMethods,
  methodHolds,
  opens,
  providerOf,
  refusal,
  requireChoice,
  requireKind,
  requireMethodId,
  type KeptMethods,
  type LinkedMethod,
  type Method,
  type MethodKind,
} from "./sign-in-methods";
import {
  bumpQuota,
  db,
  devicesCol,
  deviceRef,
  LINK_COLLECTS_PER_IP_PER_HOUR,
  LINK_REDEEMS_PER_IP_PER_HOUR,
  linkCodeRef,
  securityRef,
  type LinkCodeDoc,
  type SecurityDoc,
} from "./store";
import { isValidDeviceId } from "./validate";

import type {
  DocumentReference,
  DocumentSnapshot,
  Firestore,
  Transaction,
  WithFieldValue,
} from "firebase-admin/firestore";

// ---------------------------------------------------------------------------
// Tokens

/**
 * Every custom token of the server is made here. `seenValidAfterMs` in it is the
 * account's sessionsValidAfterMs as the caller read it, 0 when there is none, so
 * a token tells which "Sign out everywhere else" it came after. The field stays
 * in the session when Firebase refreshes it.
 */
export function mintToken(uid: string, seenValidAfterMs: number, extra: object = {}): Promise<string> {
  return getAuth().createCustomToken(uid, { ...extra, seenValidAfterMs });
}

// ---------------------------------------------------------------------------
// Shared guards

/**
 * Auth + a permanent sign-in method. Anonymous callers are rejected with
 * 'failed-precondition': an anonymous account minted onto a second device
 * (or with all sessions revoked) has no credential to ever sign in with
 * again, so these operations would be a data-loss footgun for them.
 * Exported: the cloud-Stripe custody surface is for signed-in cloud accounts
 * only — a guest uid that sealed a key there could never come back to
 * disconnect it.
 */
export function requireNonAnonymousUid(request: CallableRequest): string {
  const uid = requireUid(request);
  const provider = request.auth?.token.firebase?.sign_in_provider;
  if (isAnonymousProvider(provider)) {
    throw new HttpsError("failed-precondition", "link a permanent sign-in method first");
  }
  return uid;
}

/** The providers of a sign-in at Firebase itself. Such a session has no token of ours. */
const DIRECT_PROVIDERS: readonly unknown[] = ["google.com", "apple.com", "anonymous"];

/**
 * Whether a session may use the account, by the account's private/security and
 * the session's ID token. The twin of sessionHolds() in firestore.rules: both
 * have to give the same answer.
 *
 *  - Without a sessionsValidAfterMs every session holds.
 *  - auth_time must not be older than it.
 *  - seenValidAfterMs (see mintToken) must not be older either. A session without
 *    it holds when it comes straight from Google, Apple or a guest's sign-in, or
 *    when seenRequiredAfterMs is not equal to sessionsValidAfterMs: then the
 *    account has tokens that were made without the field.
 */
function sessionHolds(security: DocumentSnapshot, token: DecodedIdToken | undefined): boolean {
  const watermark = security.get("sessionsValidAfterMs") as number | undefined;
  if (watermark === undefined) return true; // never revoked — no penalty
  const authTime = token?.auth_time; // seconds
  if (typeof authTime !== "number" || authTime * 1000 < watermark) return false;
  const seen = token?.["seenValidAfterMs"] as unknown;
  if (seen !== undefined) return typeof seen === "number" && seen >= watermark;
  return DIRECT_PROVIDERS.includes(token?.firebase?.sign_in_provider)
    || security.get("seenRequiredAfterMs") !== watermark;
}

/** Refuses a session that may not use the account whose private/security is [security]. */
function requireSession(security: DocumentSnapshot, token: DecodedIdToken | undefined): void {
  if (!sessionHolds(security, token)) {
    throw new HttpsError("unauthenticated", "session revoked — sign in again");
  }
  if (!methodHolds(security, token)) throw refusal("method-off");
}

/**
 * The callable-side twin of the rules' notRevoked(): a session that does not
 * hold against the account's watermark, or that signed in with a method the
 * account does not take, may not drive the device surface either —
 * otherwise a stolen (revoked) session could confirm its
 * own link code and mint a fresh custom token, outliving the revocation.
 * Exported: the cloud-Stripe callables enforce the same watermark (a revoked
 * session must not read tip history or re-point a webhook).
 *
 * Returns the watermark it read, 0 when there is none, for mintToken.
 */
export async function requireFreshSession(
  firestore: Firestore,
  uid: string,
  request: CallableRequest,
): Promise<number> {
  const snap = await securityRef(firestore, uid).get();
  requireSession(snap, request.auth?.token);
  return (snap.get("sessionsValidAfterMs") as number | undefined) ?? 0;
}

function requireLinkCode(data: Record<string, unknown>): string {
  const code = data["code"];
  // Malformed codes answer exactly like missing ones (anti-enumeration).
  if (typeof code !== "string" || !isValidLinkCode(code)) {
    throw new HttpsError("not-found", "not found");
  }
  return code;
}

/** Salted per-IP quota, failing closed on a missing salt like createJar. */
export async function bumpIpQuota(
  firestore: Firestore,
  request: CallableRequest,
  scope: string,
  limit: number,
): Promise<void> {
  const salt = IP_HASH_SALT.value();
  if (!salt) throw new HttpsError("internal", "server misconfigured");
  // NOT rawRequest.ip: the platform-appended header entry is the only
  // address a caller cannot write (see client-ip.ts).
  const ip = clientIp(request.rawRequest, DIRECT_HOPS);
  const now = Date.now();
  const allowed = await bumpQuota(
    firestore, ipQuotaKey(ip, salt, scope), Math.floor(now / 3_600_000), limit, 2 * 3_600_000,
  );
  if (!allowed) throw new HttpsError("resource-exhausted", "too many attempts, try later");
}

function snapshotOf(snap: DocumentSnapshot): LinkCodeSnapshot {
  const doc = snap.data() as LinkCodeDoc;
  return {
    status: doc.status as LinkCodeStatus,
    expiresAtMs: doc.expiresAt.toMillis(),
    attempts: doc.attempts ?? 0,
  };
}

/** Apply a rejection's side effects (expire / burn an attempt) inside the tx. */
function applyRejection(
  tx: Transaction,
  ref: DocumentReference,
  state: { attempts: number },
  decision: { expire: boolean; countAttempt: boolean },
): void {
  const update: Record<string, unknown> = {};
  if (decision.countAttempt) update["attempts"] = state.attempts + 1;
  if (decision.expire) update["status"] = "expired";
  if (Object.keys(update).length > 0) tx.update(ref, update);
}

// ---------------------------------------------------------------------------
// The QR handshake

/**
 * Step 1, on the signed-in device (A). Mints a 128-bit code, caps an account
 * at 3 open codes, TTL 2 min. No nonce exists yet — it is minted at redeem
 * time and belongs to the redeeming device alone.
 * Returns {code, expiresAtMs}; A renders the code as a QR and listens on
 * linkCodes/{code} (owner read is allowed by rules) to show the requester.
 */
export async function createLinkCodeHandler(
  request: CallableRequest,
): Promise<{ code: string; expiresAtMs: number }> {
  const uid = requireNonAnonymousUid(request);
  const firestore = db();
  await requireFreshSession(firestore, uid, request);

  const now = Date.now();
  // Cap open codes. Composite index (uid ASC, expiresAt ASC) in
  // firestore.indexes.json; status is filtered here (in-memory) to keep the
  // index two fields wide.
  const live = await firestore
    .collection("linkCodes")
    .where("uid", "==", uid)
    .where("expiresAt", ">", Timestamp.fromMillis(now))
    .get();
  const open = live.docs.filter((d) => {
    const status = d.get("status") as LinkCodeStatus;
    return status === "pending" || status === "claimed";
  }).length;
  if (open >= MAX_LIVE_LINK_CODES) {
    throw new HttpsError("resource-exhausted", "too many open link codes, wait a minute");
  }

  const code = newLinkCode();
  const expiresAtMs = linkCodeExpiryMs(now);
  const doc: LinkCodeDoc = {
    uid,
    status: "pending",
    createdAtMs: now,
    expiresAt: Timestamp.fromMillis(expiresAtMs),
    attempts: 0,
  };
  // create(), not set(): a codeId collision (2^-128) must fail, not merge.
  await linkCodeRef(firestore, code).create(doc);
  return { code, expiresAtMs };
}

/**
 * Step 2, on the NEW device (B) — unauthenticated, therefore IP-rate-limited
 * (salted hash) and attempt-capped per code. pending → claimed; mints the
 * redeem nonce, stores only its sha256, and returns the nonce to B. B then
 * polls collectLinkToken until A confirms.
 */
export async function redeemLinkCodeHandler(
  request: CallableRequest,
): Promise<{ nonce: string }> {
  const data = dataObject(request);
  const code = requireLinkCode(data);
  const name = requesterField(data["deviceName"], REQUESTER_NAME_MAX);
  const platform = requesterField(data["devicePlatform"], REQUESTER_PLATFORM_MAX);
  if (name === null) throw new HttpsError("invalid-argument", "deviceName is required");
  if (platform === null) throw new HttpsError("invalid-argument", "devicePlatform is required");
  // B names ITSELF, so a confirm can re-admit a device this account once
  // revoked (#36). Unauthenticated and therefore unverified — which is fine:
  // it is only ever used to clear the revoked flag on a doc under the OWNER's
  // uid, and only when the owner taps confirm on the requester it is shown.
  // Optional, so a client that predates this simply has nothing to re-admit.
  const claimedDeviceId = data["deviceId"];
  const deviceId =
    typeof claimedDeviceId === "string" && isValidDeviceId(claimedDeviceId)
      ? claimedDeviceId
      : null;

  const firestore = db();
  await bumpIpQuota(firestore, request, "link-redeem", LINK_REDEEMS_PER_IP_PER_HOUR);

  // Minted outside the transaction so retries commit one consistent hash.
  const nonce = newLinkNonce();
  const outcome = await firestore.runTransaction(async (tx) => {
    const ref = linkCodeRef(firestore, code);
    const snap = await tx.get(ref);
    if (!snap.exists) return { failed: "not-found" as const };
    const state = snapshotOf(snap);
    const decision = decideRedeem(state, Date.now());
    if (!decision.ok) {
      applyRejection(tx, ref, state, decision);
      return { failed: "precondition" as const, message: decision.message };
    }
    tx.update(ref, {
      status: "claimed" satisfies LinkCodeStatus,
      attempts: state.attempts + 1,
      requester: { name, platform },
      ...(deviceId !== null ? { requesterDeviceId: deviceId } : {}),
      redeemNonceHash: sha256Hex(nonce),
    });
    return { failed: false as const };
  });

  if (outcome.failed === "not-found") throw new HttpsError("not-found", "not found");
  if (outcome.failed === "precondition") throw new HttpsError("failed-precondition", outcome.message);
  return { nonce };
}

/**
 * Step 3, back on the signed-in device (A): the anti-phishing gate. Only the
 * code's owning uid may confirm, and only a claimed, unexpired code. Until
 * this tap, a scanned/photographed QR is parked — collect returns pending.
 *
 * This tap ALSO clears `revoked` (#36). The app cannot: the flag is
 * function-owned, the rules refuse a client write (delete + recreate would
 * launder it), and registerThisDevice takes the update path on a doc that
 * already exists. The re-admission needs a trust anchor, and here it is a
 * device the artist is holding, still signed in, deliberately confirming THIS
 * device — named on the confirm screen — back in. The other anchor is a new
 * sign-in with Google or Apple, see readmitDeviceHandler. A venue tablet has no
 * such sign-in, so this tap is its only way back.
 */
export async function confirmLinkCodeHandler(
  request: CallableRequest,
): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const code = requireLinkCode(data);
  const firestore = db();
  await requireFreshSession(firestore, uid, request);

  const outcome = await firestore.runTransaction(async (tx) => {
    const ref = linkCodeRef(firestore, code);
    const snap = await tx.get(ref);
    if (!snap.exists) return { failed: "not-found" as const };
    if ((snap.get("uid") as string) !== uid) return { failed: "denied" as const };
    const state = snapshotOf(snap);
    const decision = decideConfirm(state, Date.now());
    if (!decision.ok) {
      applyRejection(tx, ref, state, decision);
      return { failed: "precondition" as const, message: decision.message };
    }
    // The re-admission, read BEFORE any write (transactions demand it). Only
    // a doc that exists and is actually revoked is touched — a first-time
    // device has nothing to clear, and the confirm must not create rows.
    const requesterDeviceId = snap.get("requesterDeviceId") as string | undefined;
    let readmit: DocumentReference | null = null;
    if (typeof requesterDeviceId === "string" && isValidDeviceId(requesterDeviceId)) {
      const ownRef = deviceRef(firestore, uid, requesterDeviceId);
      const own = await tx.get(ownRef);
      if (own.exists && own.get("revoked") === true) readmit = ownRef;
    }
    // confirmedAtMs is what collectLinkToken measures against the owner's
    // revocation watermark — a code confirmed before a revokeAllOtherDevices
    // call must never mint after it.
    tx.update(ref, { status: "confirmed" satisfies LinkCodeStatus, confirmedAtMs: Date.now() });
    // The tombstone stops being one: the device comes back, and the guard that
    // signs it straight back out (device_session_guard.dart) has nothing to
    // act on when it arrives with the token this ceremony is about to mint.
    if (readmit !== null) {
      tx.update(readmit, { revoked: false, revokedAtMs: FieldValue.delete() });
    }
    return { failed: false as const };
  });

  if (outcome.failed === "not-found") throw new HttpsError("not-found", "not found");
  if (outcome.failed === "denied") throw new HttpsError("permission-denied", "unauthorized");
  if (outcome.failed === "precondition") throw new HttpsError("failed-precondition", outcome.message);
  return { ok: true };
}

/**
 * Step 4, on the new device (B) — unauthenticated. B polls this with
 * {code, nonce}: while the code is claimed-but-unconfirmed it answers
 * {pending: true}; once confirmed, a custom token for the owning uid is
 * minted and THEN the code flips confirmed → used. Wrong nonces burn
 * attempts.
 *
 * Mint-before-burn, deliberately: flipping to 'used' inside the validating
 * transaction burnt the code BEFORE createCustomToken ran, so a failed mint
 * (IAM misconfiguration, a transient Auth outage) consumed the code anyway —
 * "Try again" needed a whole fresh QR, and the phone watching the doc saw
 * 'used' and reported a sign-in that never happened. Single use still holds:
 * the burn transaction re-validates, so of two racing collectors exactly one
 * flips confirmed → used and returns its token; the loser's minted token is
 * discarded unreturned (never disclosed to anyone, so inert).
 */
export async function collectLinkTokenHandler(
  request: CallableRequest,
): Promise<{ token?: string; pending?: true }> {
  const data = dataObject(request);
  const code = requireLinkCode(data);
  const nonce = data["nonce"];

  const firestore = db();
  await bumpIpQuota(firestore, request, "link-collect", LINK_COLLECTS_PER_IP_PER_HOUR);

  /** The validating read, shared by both phases; [consume] adds the burn. */
  const attempt = (consume: boolean) =>
    firestore.runTransaction(async (tx) => {
      const ref = linkCodeRef(firestore, code);
      const snap = await tx.get(ref);
      if (!snap.exists) return { failed: "not-found" as const };
      const state = snapshotOf(snap);
      const storedHash = snap.get("redeemNonceHash") as string | undefined;
      const nonceMatches = typeof storedHash === "string" && verifySecret(nonce, storedHash);
      const decision = decideCollect(state, Date.now(), nonceMatches);
      if (!decision.ok) {
        applyRejection(tx, ref, state, decision);
        return { failed: "precondition" as const, message: decision.message };
      }
      if (decision.pending) return { failed: false as const, pending: true as const };
      const uid = snap.get("uid") as string;
      // The kill switch must hold HERE too: a code confirmed BEFORE the
      // owner's sessionsValidAfterMs watermark was pre-positioned by a session
      // the revocation has since killed, and minting for it would hand that
      // session a fresh post-watermark token. revokeAllOtherDevices sweeps
      // such codes to 'expired'; this gate closes the race with a confirm
      // that lands after the sweep ran. A confirmed code with no
      // confirmedAtMs fails closed once a watermark exists.
      const security = await tx.get(securityRef(firestore, uid));
      const watermark = security.get("sessionsValidAfterMs") as number | undefined;
      if (watermark !== undefined) {
        const confirmedAtMs = snap.get("confirmedAtMs") as number | undefined;
        if (typeof confirmedAtMs !== "number" || confirmedAtMs < watermark) {
          tx.update(ref, { status: "expired" satisfies LinkCodeStatus });
          return { failed: "precondition" as const, message: "code expired" };
        }
      }
      if (consume) tx.update(ref, { status: "used" satisfies LinkCodeStatus });
      return { failed: false as const, uid, validAfterMs: watermark ?? 0 };
    });

  // Phase 1: validate without consuming — wrong nonces still burn attempts.
  const outcome = await attempt(false);
  if (outcome.failed === "not-found") throw new HttpsError("not-found", "not found");
  if (outcome.failed === "precondition") throw new HttpsError("failed-precondition", outcome.message);
  if ("pending" in outcome) return { pending: true };

  // Phase 2: mint. A throw here leaves the code 'confirmed' and retryable.
  const token = await mintToken(outcome.uid, outcome.validAfterMs);

  // Phase 3: burn, re-validated — only the winner returns its token, and
  // 'used' on the doc now MEANS a token was actually handed over.
  const burned = await attempt(true);
  if (burned.failed === "not-found") throw new HttpsError("not-found", "not found");
  if (burned.failed === "precondition") throw new HttpsError("failed-precondition", burned.message);
  if ("pending" in burned) {
    // Cannot regress confirmed → claimed mid-flight; refuse rather than leak.
    throw new HttpsError("failed-precondition", "code is not collectable");
  }
  return { token };
}

// ---------------------------------------------------------------------------
// Revocation

function requireDeviceId(value: unknown): string {
  if (typeof value !== "string" || !isValidDeviceId(value)) {
    throw new HttpsError("invalid-argument", "deviceId is required");
  }
  return value;
}

/**
 * What marks a device as revoked. It is not pushed to either: the trigger
 * filters on `revoked` anyway (notifications.ts), and dropping the token stops
 * a dead credential from lingering on the doc.
 */
function revocation(atMs: number) {
  return {
    revoked: true,
    revokedAtMs: atMs,
    fcmToken: FieldValue.delete(),
    fcmTokenAtMs: FieldValue.delete(),
  };
}

/**
 * How long revokeAllOtherDevices waits for any one answer. In the worst case it
 * waits twelve times in a row and a second more, which is well below the
 * function's own limit (60 s) and the app's (70 s, callables.dart).
 */
const STEP_PATIENCE_MS = 3000;

/** [work], or an error when it takes too long. It is not cancelled. */
async function inTime<T>(work: Promise<T>): Promise<T> {
  let timer: NodeJS.Timeout | undefined;
  const late = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(new Error("took too long")), STEP_PATIENCE_MS);
  });
  try {
    return await Promise.race([work, late]);
  } finally {
    clearTimeout(timer);
  }
}

function logUnfinished(step: string, e: unknown): void {
  const { code, message } = e as { code?: unknown; message?: unknown };
  console.error(`revokeAllOtherDevices: ${step} not finished`, code ?? message);
}

/** Every device of the account but [currentDeviceId] that is not revoked yet. */
async function otherDevices(
  firestore: Firestore, uid: string, currentDeviceId: string,
): Promise<DocumentReference[]> {
  const devices = await devicesCol(firestore, uid).get();
  return devices.docs
    .filter((doc) => doc.id !== currentDeviceId && doc.get("revoked") !== true)
    .map((doc) => doc.ref);
}

/**
 * Cooperative single-device revocation: flips the flag the target device
 * watches and signs itself out on. It does NOT invalidate any Firebase
 * session — a hostile or offline client keeps its access until
 * revokeAllOtherDevices. Anonymous accounts may use it (they only ever have
 * the one device; revoking a stray doc is harmless).
 */
export async function revokeDeviceHandler(
  request: CallableRequest,
): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const deviceId = requireDeviceId(data["deviceId"]);
  const firestore = db();
  await requireFreshSession(firestore, uid, request);

  try {
    await deviceRef(firestore, uid, deviceId).update(revocation(Date.now()));
  } catch {
    throw new HttpsError("not-found", "not found");
  }
  return { ok: true };
}

/**
 * When the artist last signed in with Google or Apple for this session, in
 * seconds, or null when the session does not come from such a sign-in.
 *
 * The web app's session comes from a custom token, so Firebase names no provider
 * there. mintSessionToken notes provider and time in the token instead, and only
 * the server can put them there. That note counts then, not `auth_time`.
 */
function providerSignInAtS(token: DecodedIdToken): number | null {
  const provider = token.firebase?.sign_in_provider;
  let at: unknown;
  if (isGoogleOrApple(provider)) at = token.auth_time;
  else if (provider === "custom" && isGoogleOrApple(token["signedInWith"])) at = token["signedInAtS"];
  return typeof at === "number" ? at : null;
}

/**
 * "May this device stay?", asked by a device that finds itself marked as
 * revoked. Yes clears the mark, and needs a sign-in with Google or Apple that is
 * newer than every sign-out: the one of this device, and the last
 * revokeAllOtherDevices. That one leaves the time of an older mark alone, so the
 * mark by itself does not tell.
 *
 * The times compare like in the rules, whole seconds against milliseconds: a
 * sign-in in the same second as the sign-out counts as older.
 *
 * Everything is read in the transaction, so that a sign-out at the same moment
 * is either seen here or marks the device after this. A mark that lands late is
 * no harm: the device asks again.
 */
export async function readmitDeviceHandler(
  request: CallableRequest,
): Promise<{ signedOut: boolean }> {
  const uid = requireUid(request);
  const deviceId = requireDeviceId(dataObject(request)["deviceId"]);
  const token = request.auth!.token;
  const signedInAtS = providerSignInAtS(token);
  const firestore = db();

  return firestore.runTransaction(async (tx) => {
    const ref = deviceRef(firestore, uid, deviceId);
    const [device, security] = await tx.getAll(ref, securityRef(firestore, uid));
    const validAfterMs = (security!.get("sessionsValidAfterMs") as number | undefined) ?? 0;
    // A session that was ended stays out, marked or not: "Add device" may have
    // cleared the mark for the next session, and this one cannot read anything.
    if (
      typeof token.auth_time !== "number"
      || !sessionHolds(security!, token)
      || !methodHolds(security!, token)
    ) {
      return { signedOut: true };
    }
    if (device!.get("revoked") !== true) return { signedOut: false };
    const revokedAtMs = device!.get("revokedAtMs") as unknown;
    if (
      signedInAtS === null
      || typeof revokedAtMs !== "number"
      || signedInAtS * 1000 < Math.max(revokedAtMs, validAfterMs)
    ) {
      return { signedOut: true };
    }
    tx.update(ref, { revoked: false, revokedAtMs: FieldValue.delete() });
    return { signedOut: false };
  });
}

/** What revokeAllOtherDevices does with the artist's choice. */
interface SettledMethods {
  /** The new list, from the time of the sign-out. Undefined leaves it as it is. */
  list?: (nowMs: number) => KeptMethods | FieldValue;
  /** Everything else that is linked, whatever its kind. */
  remove: UserInfo[];
  /** The emails of what is kept, the first choice first. */
  emails: string[];
  user: UserRecord;
}

/** Everything linked to [user] that is not in [keep]: a password or a phone, too. */
const notKept = (user: UserRecord, keep: Method[]): UserInfo[] =>
  user.providerData.filter((info) => {
    const kind = kindOf(info.providerId);
    return !keep.some((k) => k.kind === kind && k.id === info.uid);
  });

/**
 * Compares what the artist keeps with what is linked at Firebase now, before
 * anything is written. Each kept account has to be linked as the artist saw it.
 * Anything else goes, also what the artist did not see.
 *
 * One has to be kept: a sign-out that leaves no way in would lose the account
 * together with this answer. Only a guest keeps none. An account with a list or
 * an email had a way in, and gets one first.
 */
async function settleMethods(
  firestore: Firestore,
  uid: string,
  token: DecodedIdToken,
  keep: Method[],
): Promise<SettledMethods> {
  let user: UserRecord;
  try {
    user = await inTime(getAuth().getUser(uid));
  } catch (e) {
    logUnfinished("linked accounts", e);
    throw new HttpsError("unavailable", "not known right now");
  }
  const linked = linkedMethods(user);
  const kept = linked.filter((m) => keep.some((k) => k.kind === m.kind && k.id === m.id));
  if (kept.length !== keep.length) throw refusal("methods-changed");
  const remove = notKept(user, keep);
  if (kept.length === 0) {
    const security = await securityRef(firestore, uid).get();
    if (linked.length > 0 || user.email || keptMethods(security) !== undefined) {
      throw refusal("no-method-left");
    }
    return { remove, emails: [], user };
  }

  const inToken = kept.map((m) => ({ ...m, seen: idInToken(token, m.kind) }));
  if (inToken.some((m) => m.seen !== undefined && m.seen !== m.id)) throw refusal("methods-changed");
  // An id that no token carries could never pass the check: a list with it would
  // shut the artist out, and so would an older list.
  const unseen = inToken.filter((m) => m.seen === undefined);
  for (const { kind } of unseen) console.warn(`revokeAllOtherDevices: no list, a token has no id for ${kind}`);

  const emails = kept.sort((a, b) => b.kind.localeCompare(a.kind)).flatMap((m) => m.email ?? []);
  return {
    list: (nowMs) => unseen.length > 0
      ? FieldValue.delete()
      : Object.fromEntries(kept.map((m) => [m.kind, keptSince(m.id, nowMs)])),
    remove,
    emails,
    user,
  };
}

/**
 * The real kill switch, in five moves:
 *  1. sessionsValidAfterMs = now — rules instantly shut every pre-now ID
 *     token out of users/** (and this surface, via requireFreshSession);
 *  2. every live QR grant dies: the link codes this uid owns flip to
 *     'expired'. The watermark alone cannot reach them — collectLinkToken is
 *     unauthenticated and mints POST-watermark tokens, so a code the stolen
 *     session already confirmed would otherwise walk straight through the
 *     revocation;
 *  3. every device doc except currentDeviceId gets revoked:true, in the same
 *     write as 1 when it can be. Those devices may no longer read it, so they
 *     ask accountExists, and on this mark they remove the account's Stripe
 *     keys;
 *  4. admin revokeRefreshTokens(uid) — stolen sessions cannot renew, so they
 *     die for good when their current ID token expires (≤1h);
 *  5. a custom token for the CALLER, minted LAST (and never inside the second
 *     the watermark was stamped in — see below) — the one credential in the
 *     world that postdates this revocation, handed to the one client we
 *     authenticated on the way in.
 *
 * The caller is caught by 1 and 4 like everyone else — that is what makes the
 * switch real — so move 5 is how it comes back: signInWithCustomToken, same
 * uid, auth_time of NOW and the watermark stamped in move 1 inside, which is
 * exactly what sessionHolds demands. The order is the point: nothing is minted
 * before the revoke, so nothing survives it (#34). And nothing in between may stop it. From the
 * watermark on the caller cannot even ask again, and a guest has no other way
 * back. So a step that fails or hangs is left behind, `unfinished` says so, and
 * the caller pulls the switch once more with its new session. The client used to re-run an INTERACTIVE Apple/Google
 * sign-in here, at the one moment the account's credentials were down — and
 * signed the artist out when that round-trip did not come back.
 *
 * With `methods`, the artist's answer about each linked Google and Apple
 * account, move 1 also writes the list of the kept ones (sign-in-methods.ts), and
 * before move 5 everything else that is linked is removed, whatever its kind, the
 * account gets the email of a kept one, and after either the sessions are ended
 * once more, so that the new session is the only one. `removed` names what went.
 * Without `methods`, from an installed app, the list and the linked accounts stay
 * as they are.
 *
 * ANY signed-in account may call it, guests included: a server-minted token
 * needs no provider to redeem, which was the only reason anonymous callers
 * were ever turned away. requireFreshSession still guards the door, and the
 * token is only ever for request.auth.uid — the caller can revoke nobody's
 * sessions but its own, and gains nothing it could not already mint through
 * mintSessionToken (session-token.ts).
 */
export async function revokeAllOtherDevicesHandler(
  request: CallableRequest,
): Promise<{
  ok: true;
  revokedCount: number;
  token: string;
  unfinished: boolean;
  /** What was linked and not kept. `other` is a password, a phone or the like. */
  removed: { kind: MethodKind | "other"; email?: string }[];
}> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const currentDeviceId = requireDeviceId(data["currentDeviceId"]);
  const choice = requireChoice(data["methods"]);
  const firestore = db();
  await requireFreshSession(firestore, uid, request);
  const methods = choice && await settleMethods(firestore, uid, request.auth!.token, choice.keep);

  // Moves 1 and 3 in one write, so that a device whose session just ended
  // finds itself marked when it asks why (account-exists.ts). When the devices
  // cannot be listed or marked, or that takes too long, the watermark is
  // written alone: the old sessions wait for nothing. The devices get another
  // try below.
  let others: DocumentReference[] = [];
  try {
    others = await inTime(otherDevices(firestore, uid, currentDeviceId));
  } catch (e) {
    logUnfinished("first list of devices", e);
  }
  // One time for both writes: a commit that took too long may still land after
  // the second one, and must not set the watermark back.
  const now = Date.now();
  // seenRequiredAfterMs says that the tokens made from here on carry this time.
  const watermark: WithFieldValue<SecurityDoc> = {
    sessionsValidAfterMs: now,
    seenRequiredAfterMs: now,
    ...(methods?.list && { signInMethods: methods.list(now) }),
  };
  // Named, not merged: a merge would leave a removed method in the map.
  const fields = { mergeFields: Object.keys(watermark) };
  /**
   * The watermark, with the marks of [first] devices. With the artist's choice
   * the session is asked again in the same transaction: of two devices that
   * choose at the same moment, the second one is signed out and changes nothing.
   */
  const cut = async (first: DocumentReference[]): Promise<void> => {
    const ref = securityRef(firestore, uid);
    if (methods === undefined) {
      const batch = firestore.batch();
      batch.set(ref, watermark, fields);
      for (const device of first) batch.update(device, revocation(now));
      await inTime(batch.commit());
      return;
    }
    await inTime(firestore.runTransaction(async (tx) => {
      const security = await tx.get(ref);
      // An earlier try that took too long has landed.
      if (security.get("sessionsValidAfterMs") === now) return;
      requireSession(security, request.auth!.token);
      tx.set(ref, watermark, fields);
      for (const device of first) tx.update(device, revocation(now));
    }));
  };
  let revokedCount = 0;
  let unfinished = false;
  /** Runs [work], which may fail: the caller's way back in must still come. */
  const step = async (name: string, work: () => Promise<void>) => {
    try {
      await work();
    } catch (e) {
      // Another device was faster: this session is signed out.
      if (e instanceof HttpsError) throw e;
      unfinished = true;
      logUnfinished(name, e);
    }
  };
  try {
    // One write holds 500 documents. Nobody has that many devices, and the loop
    // below takes the rest.
    const first = others.slice(0, 400);
    await cut(first);
    revokedCount = first.length;
  } catch (e) {
    if (e instanceof HttpsError) throw e;
    logUnfinished("first marks", e);
    // Not the end of the function either: the write above may have landed, or
    // may still land.
    await step("watermark", async () => {
      if (methods === undefined) await inTime(securityRef(firestore, uid).set(watermark, fields));
      else await cut([]);
    });
  }

  await Promise.all([
    // Move 2: the grant sweep. It rides the same (uid ASC, expiresAt ASC)
    // composite index as createLinkCode, status filtered in-memory. A 'used'
    // code keeps its history: it already handed its token over. That token carries
    // the watermark of its time, and sessionHolds compares it.
    step("link codes", async () => {
      const ownedCodes = await inTime(firestore
        .collection("linkCodes")
        .where("uid", "==", uid)
        .where("expiresAt", ">", Timestamp.fromMillis(now))
        .get());
      const grants = firestore.batch();
      for (const doc of ownedCodes.docs) {
        const status = doc.get("status") as LinkCodeStatus;
        if (status === "pending" || status === "claimed" || status === "confirmed") {
          grants.update(doc.ref, { status: "expired" satisfies LinkCodeStatus });
        }
      }
      await inTime(grants.commit());
    }),
    // Move 3 again, for a device that signed in between the list and the
    // watermark, and for all of them when the write above failed.
    step("marks", async () => {
      const rest = await inTime(otherDevices(firestore, uid, currentDeviceId));
      const batches = [];
      for (let i = 0; i < rest.length; i += 400) {
        const batch = firestore.batch();
        for (const ref of rest.slice(i, i + 400)) batch.update(ref, revocation(now));
        batches.push(batch.commit());
      }
      await inTime(Promise.all(batches));
      revokedCount += rest.length;
    }),
    // Move 4. Landing late it does not touch the caller's new session: the time
    // it writes is the time of this call.
    step("refresh tokens", () => inTime(getAuth().revokeRefreshTokens(uid))),
  ]);
  /** The last time the sessions were ended. */
  let endedAtMs = now;
  // Before the token is made, so that nothing here can end the caller's new
  // session.
  if (choice !== undefined && methods !== undefined) {
    const { remove, emails } = methods;
    let user = methods.user;
    if (remove.length > 0) {
      await step("unlinking", async () => {
        user = await inTime(getAuth().updateUser(uid, { providersToUnlink: remove.map((info) => info.providerId) }));
      });
    }
    // The account's email is always one of a kept account. Firebase may have taken
    // it away together with a password.
    const current = user.email?.toLowerCase();
    const email = emails.some((e) => e.toLowerCase() === current) ? undefined : emails[0];
    if (email !== undefined) {
      await step("email", async () => {
        try {
          // Google or Apple have verified it.
          await inTime(getAuth().updateUser(uid, { email, emailVerified: true }));
        } catch (e) {
          // Trying again cannot help. The list still keeps the other one out.
          if ((e as { code?: unknown }).code !== "auth/email-already-exists") throw e;
          console.warn("revokeAllOtherDevices: the email belongs to another account");
        }
      });
    }
    if (remove.length > 0 || email !== undefined) {
      await step("refresh tokens again", () => inTime(getAuth().revokeRefreshTokens(uid)));
      endedAtMs = Date.now();
    }
    await step("last look", async () => {
      if (notKept(await inTime(getAuth().getUser(uid)), choice.keep).length > 0) {
        throw new Error("something that was not kept is linked");
      }
    });
  }

  // auth_time has SECOND resolution, and notRevoked() (rules) and
  // requireFreshSession (here) both compare auth_time * 1000 against a
  // watermark stamped in MILLISECONDS. A session minted in the same second as
  // the stamp therefore reads as older than it — and auth_time never moves, so
  // that session would be locked out of users/** for its whole life. That is
  // the very session we are about to hand the caller. So: do not mint until
  // the second of the last sign-out has run out: Firebase compares the same way
  // with the time of revokeRefreshTokens. Whenever the client redeems
  // the token after that, its auth_time clears the mark. Costs up to a second,
  // on a deliberate, once-in-a-while action.
  const nextSecond = Math.floor(endedAtMs / 1000) * 1000 + 1000;
  const wait = nextSecond - Date.now();
  if (wait > 0) await new Promise((resolve) => setTimeout(resolve, wait));

  // Move 5, and only now that every credential this account had is dead: the
  // caller's way back in. Redeeming it is a plain API call on the client's own
  // origin — no provider page, no redirect, nothing to cancel.
  const mint = () => inTime(mintToken(uid, now));
  const token = await mint().catch((e) => {
    logUnfinished("first token", e);
    return mint();
  });
  const removed = (methods?.remove ?? []).map((info) => ({
    kind: kindOf(info.providerId) ?? "other" as const,
    ...(info.email && { email: info.email }),
  }));
  return { ok: true, revokedCount, token, unfinished, removed };
}

// ---------------------------------------------------------------------------
// The list of sign-in methods

/** Refuses the kind the calling session itself signed in with: it would end with this call. */
function refuseOwnKind(token: DecodedIdToken, kind: MethodKind): void {
  if (kindOf(token.firebase?.sign_in_provider) === kind) throw refusal("own-session");
}

/** Refuses a Google or Apple account that already opens another account. */
async function refuseInUse(uid: string, kind: MethodKind, id: string): Promise<void> {
  let user: UserRecord;
  try {
    user = await getAuth().getUserByProviderUid(providerOf(kind), id);
  } catch (e) {
    if ((e as { code?: unknown }).code === "auth/user-not-found") return;
    throw new HttpsError("unavailable", "not known right now");
  }
  if (user.uid !== uid) throw refusal("in-use");
}

/**
 * Puts the Google or Apple account [id] on the account's list, before or after
 * the app links it. [id] comes from the artist's own sign-in there and is never
 * looked up here.
 *
 * Another one of the same kind goes off the list and is unlinked. An account
 * without a list gets none, and nothing is unlinked: `listed` says so.
 */
export async function keepSignInMethodHandler(
  request: CallableRequest,
): Promise<{ listed: boolean }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const kind = requireKind(data["kind"]);
  const id = requireMethodId(data["id"]);
  const token = request.auth!.token;
  const firestore = db();
  await requireFreshSession(firestore, uid, request);
  await refuseInUse(uid, kind, id);
  const others = async () => linkedMethods(await getAuth().getUser(uid))
    .filter((m) => m.kind === kind && m.id !== id);
  if ((await others()).length > 0) refuseOwnKind(token, kind);

  const listed = await firestore.runTransaction(async (tx) => {
    const ref = securityRef(firestore, uid);
    const security = await tx.get(ref);
    requireSession(security, token);
    if (keptMethods(security) === undefined) return false;
    tx.update(ref, { [`signInMethods.${kind}`]: keptSince(id, Date.now()) });
    return true;
  });
  if (listed && (await others()).length > 0) {
    await getAuth().updateUser(uid, { providersToUnlink: [providerOf(kind)] });
  }
  return { listed };
}

/**
 * Takes a Google or Apple account off the account's list and unlinks it. The last
 * one that opens the account stays, except `forReplacement`: then the app links
 * another one of the same kind right away. With `newId` that one is checked first.
 */
export async function removeSignInMethodHandler(
  request: CallableRequest,
): Promise<{ ok: true }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const kind = requireKind(data["kind"]);
  const forReplacement = data["forReplacement"] === true;
  const newId = data["newId"] === undefined ? undefined : requireMethodId(data["newId"]);
  const token = request.auth!.token;
  const firestore = db();
  await requireFreshSession(firestore, uid, request);
  refuseOwnKind(token, kind);
  if (newId !== undefined) await refuseInUse(uid, kind, newId);
  const linked = linkedMethods(await getAuth().getUser(uid));
  const own = linked.find((m) => m.kind === kind);

  await firestore.runTransaction(async (tx) => {
    const ref = securityRef(firestore, uid);
    const security = await tx.get(ref);
    requireSession(security, token);
    const kept = keptMethods(security);
    const isLast = own !== undefined
      && opens(own, kept)
      && !linked.some((m) => m.kind !== kind && opens(m, kept));
    if (isLast && !forReplacement) throw refusal("no-method-left");
    if (kept?.[kind] !== undefined) {
      tx.update(ref, { [`signInMethods.${kind}`]: FieldValue.delete() });
    }
  });
  if (own !== undefined) {
    await getAuth().updateUser(uid, { providersToUnlink: [providerOf(kind)] });
  }
  return { ok: true };
}
