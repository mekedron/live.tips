/// Firestore data model + the shared invariants ported from the worker's
/// Durable Objects. One doc per jar (~1 KB of profile plus counters), a hashed
/// secret in a private subcollection, and — only while the artist's screen is
/// away — the handful of tips that have not reached it yet. Keeps NO tip
/// history: a pending tip is deleted when the app reads it, moved when the jar
/// moves into an account whose artist accepted that (waiting-tips.ts), and
/// swept unseen after PENDING_TTL_MS otherwise.

import { getApps, initializeApp } from "firebase-admin/app";
import {
  DocumentReference,
  Firestore,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { sha256Hex } from "./auth";
import { replaceUnchanged, transactOnBusy } from "./busy";
import type { LinkCodeStatus } from "./linkcodes";
import type { KeptMethods } from "./sign-in-methods";
import type { JarProfile, RequestsConfig, RequestsLive, StripeLinkCurrency, SuggestedAmounts, TipRequest } from "./types";

export const DAY_MS = 86_400_000;
export const EXPIRE_DAYS = 90;
export const TIPS_PER_MINUTE = 6;
export const TIPS_PER_HOUR = 60;
export const DEDUPE_WINDOW_MS = 60_000;

/**
 * How long an undelivered tip waits for the artist's screen before it is
 * deleted unseen. The artist's device goes away for entirely ordinary
 * reasons — the phone locks, they tab over to MobilePay to check a payment,
 * they walk behind a wall — and a fan who has already paid must not lose their
 * message to any of that. Long enough to cover a set break; short enough that
 * the relay never becomes a tip history.
 */
export const PENDING_TTL_MS = 60 * 60_000;

/**
 * Hard cap on the queue. TIPS_PER_HOUR already bounds what can arrive inside
 * one TTL window, so this only bites if that quota is ever raised.
 */
export const MAX_PENDING = TIPS_PER_HOUR;

/** Jar-creation quota: max 20/hour per (salted) IP hash. */
export const CREATES_PER_IP_PER_HOUR = 20;
/** And 20/day per signed-in uid (incl. anonymous transport uids). */
export const CREATES_PER_UID_PER_DAY = 20;

/**
 * Per-IP tip burst guard. The worker enforced 12/min at the edge (a beta
 * rate-limit binding); here the same job is an hourly Firestore bucket. The
 * real per-jar quotas (6/min, 60/h) live in the private/rate transaction.
 */
export const TIPS_PER_IP_PER_HOUR = 120;

/** How many readers one jar can have (artist's own devices). */
export const MAX_READER_UIDS = 5;

/** QR link-code redemptions per (salted) IP hash per hour: a scan is a
 * once-per-new-device act, so a generous human budget is still tiny. */
export const LINK_REDEEMS_PER_IP_PER_HOUR = 30;

/** setJarRequests calls per uid per hour. Roomy on purpose: the app pushes
 * the live queue after every accepted request during a show, so this only
 * stops a runaway client, never a gig. */
export const REQUESTS_PER_UID_PER_HOUR = 720;

/** collectLinkToken calls per (salted) IP hash per hour. Deliberately roomy:
 * the joining device POLLS collect until the owner confirms (2 min windows,
 * ~1 poll/s worst case), so this only stops abuse, never a handshake. */
export const LINK_COLLECTS_PER_IP_PER_HOUR = 600;

/** accountExists calls per (salted) IP hash per hour. A device asks about each
 * of its accounts once an hour, and a venue has many devices on one address. */
export const ACCOUNT_CHECKS_PER_IP_PER_HOUR = 600;

let cached: Firestore | null = null;

/// The Admin SDK is initialized HERE, at module load, and unconditionally —
/// `getApps()` proved not to be a reliable guard in the deployed runtime
/// (every Firestore call came back `app/no-app`, which took the whole relay
/// down: no jar could be created, no tip delivered). Initializing eagerly and
/// tolerating the duplicate-app error is the only form that cannot fail.
try {
  initializeApp();
} catch (_) {
  // Already initialized (warm instance, or a second module copy) — fine.
}

export function db(): Firestore {
  if (cached === null) {
    if (getApps().length === 0) initializeApp();
    cached = getFirestore();
  }
  return cached;
}

// ---------------------------------------------------------------------------
// Document shapes

export interface JarDoc {
  profile: JarProfile;
  /** Set only when the app claimed the jar with {owned: true}. */
  ownerUid: string | null;
  /**
   * The band under the OWNER's account this jar belongs to — the second half
   * of the tip route (#71): a jar with `ownerUid != null && bandId != null`
   * gets its fan tips written straight into
   * users/{ownerUid}/bands/{bandId}/… (tip-destination.ts) instead of the
   * pendingTips queue. Written only by claimJarHandler alongside an
   * {owned: true} claim, cleared (null) when ownership moves to a uid that
   * did not name a band — a stale bandId would route money into the OLD
   * owner's subtree. Absent on jars claimed before #71 (they keep the queue
   * until their next claim backfills the route) and on local jars forever
   * (the app's transport uid never claims ownership; a guest account does).
   */
  bandId?: string | null;
  /** When the page went from one account to another; absent when it never did.
   * Tips that waited on it before that are not the new account's. */
  ownerSinceMs?: number;
  readerUids: string[];
  createdAtMs: number;
  lastSeenDay: number;
  /** The UTC day tipsToday counts for; a stale tipsDay means tipsToday is 0. */
  tipsDay: number;
  tipsToday: number;
  tipsTotal: number;
  /** 90 days after the ARTIST was last seen (jarSeen / profile update /
   * secret rotation — never a fan tip); expireJars deletes unowned jars
   * past it. */
  expiresAt: Timestamp;
  /** The artist's own buttons. Written by createJar and updateJarProfile, and
   * only when the app names them; null or absent means the usual amounts. */
  suggestedAmounts?: SuggestedAmounts | null;
  /** Written with the profile when the app names the currency. Absent on pages
   * that only older apps have saved: their card button shows no amount. */
  stripeLink?: StripeLinkCurrency;
  /**
   * Song requests (#64), both DELIBERATE SIBLINGS of `profile`: the profile
   * is wholesale-replaced by createJar/updateJarProfile and the app's daily
   * re-push, so a song library nested inside it would die within 24 hours.
   * Written only by setJarRequests; absent until a profile carries config.
   */
  requestsConfig?: RequestsConfig;
  requestsLive?: RequestsLive;
}

export interface RateDoc {
  minute: number;
  minuteCount: number;
  hour: number;
  hourCount: number;
  /** `id` is the request that wrote the entry, `sig` its tip: empty for a
   * duplicate. */
  recentSigs: { sig: string; tsMs: number; id?: string }[];
}

export interface PendingTipDoc {
  tsMs: number;
  method: string;
  amountMinor: number;
  /** The currency the fan actually paid in — EUR for a Box, GBP for Monzo. */
  currency: string;
  name: string;
  message: string;
  /** Set together on song-request tips; the title is the server's own config
   * lookup, never fan input. */
  songId?: string;
  songTitle?: string;
  expiresAt: Timestamp;
}

/**
 * users/{uid}/devices/{deviceId} — one doc per app install. Created and
 * updated by the APP writing Firestore directly (name, platform, model?,
 * createdAtMs, lastSeenAtMs), EXCEPT `revoked`/`revokedAtMs`: the rules pin
 * those client-side (create must say revoked:false, update may never change
 * either), so only the callables can flip them. The revoke pair sets the flag.
 * Two callables clear it: confirmLinkCode, when the artist lets this device in
 * on one that is still signed in (#36), and readmitDevice, after a new sign-in
 * with Google or Apple on this device.
 */
export interface DeviceDoc {
  name: string;
  platform: string;
  model?: string;
  createdAtMs: number;
  lastSeenAtMs: number;
  revoked: boolean;
  revokedAtMs?: number;
}

/**
 * users/{uid}/private/security — function-written revocation watermark.
 * Rules deny every client write and gate the whole users/** subtree on
 * `auth_time * 1000 >= sessionsValidAfterMs`, so ID tokens minted before a
 * revokeAllOtherDevices call lose Firestore access immediately (not after
 * their remaining ≤1h of cryptographic validity).
 */
export interface SecurityDoc {
  sessionsValidAfterMs: number;
  /**
   * Written together with sessionsValidAfterMs and equal to it. The tokens made
   * since then carry seenValidAfterMs (mintToken in devices.ts).
   */
  seenRequiredAfterMs?: number;
  /**
   * The Google and Apple accounts that open the account (sign-in-methods.ts).
   * Missing until the artist has chosen them in "Sign out everywhere else":
   * then every linked one does.
   */
  signInMethods?: KeptMethods;
}

/**
 * linkCodes/{codeId} — QR add-device handshake state. TOP-LEVEL on purpose:
 * the redeeming device is unauthenticated and callables must reach the doc
 * without a uid in the path. Only the owning uid may READ one (rules); every
 * write is function-mediated; the redeeming device never reads the doc at
 * all — it learns via callable returns. See linkcodes.ts for the lifecycle.
 */
export interface LinkCodeDoc {
  uid: string;
  status: LinkCodeStatus;
  createdAtMs: number;
  /** createdAtMs + 2 min; the hourly sweep (or a TTL policy) deletes past it. */
  expiresAt: Timestamp;
  /** Redeems + bad-nonce collects; ≥5 force-expires the code. */
  attempts: number;
  /** Set at redeem: what device A's confirm screen shows. */
  requester?: { name: string; platform: string };
  /**
   * Set at redeem: the deviceId B calls itself. The confirm clears `revoked`
   * on users/{uid}/devices/{requesterDeviceId}, which re-admits a device the
   * account revoked (#36). Unverified by construction (redeem is
   * unauthenticated), which is safe: it can only ever name a doc under the
   * owner's own uid, and only the owner's confirm acts on it.
   */
  requesterDeviceId?: string;
  /** sha256 of the redeem nonce; the nonce itself is never at rest. */
  redeemNonceHash?: string;
  /**
   * Stamped at confirm. collectLinkToken refuses to mint when this predates
   * the owner's sessionsValidAfterMs watermark (a missing value fails closed
   * once a watermark exists): a code confirmed by a since-revoked session
   * must not outlive revokeAllOtherDevices.
   */
  confirmedAtMs?: number;
}

/**
 * accountDeletions/{uid} — the ledger of an account deletion in flight
 * (account.ts). TOP-LEVEL on purpose: a deletion's whole point is that
 * users/{uid} and the Auth user stop existing, so the record of what has
 * already been erased cannot live under either. Server-only; the account
 * that asked is being deleted and has nothing to read here.
 */
export interface AccountDeletionDoc {
  uid: string;
  requestedAtMs: number;
  /** Stages already finished, so a resume never redoes a Stripe round-trip. */
  done: string[];
  attempts: number;
  lastErrorAtMs?: number;
  lastError?: string;
  /**
   * Webhook endpoints on the artist's OWN Stripe account that we could not
   * remove (they revoked the key first, Stripe was down). Named, never
   * silently dropped: the app tells the artist to delete them by hand.
   */
  strandedEndpoints?: string[];
}

/**
 * What becomes of the ledger when the deletion is done: for a few hours it
 * keeps late writes out (firestore.rules, createJar), and then has whatever
 * still arrived erased (account.ts). Only the uid and the time. It has no
 * requestedAtMs, so the sweep does not take it for an unfinished deletion.
 */
export interface AccountDeletedDoc {
  uid: string;
  completedAtMs: number;
}

export function jarRef(firestore: Firestore, jarId: string): DocumentReference {
  return firestore.collection("jars").doc(jarId);
}

export function accountDeletionRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("accountDeletions").doc(uid);
}

export function userRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("users").doc(uid);
}

export function bandsCol(firestore: Firestore, uid: string) {
  return firestore.collection("users").doc(uid).collection("bands");
}

export function linkCodeRef(firestore: Firestore, codeId: string): DocumentReference {
  return firestore.collection("linkCodes").doc(codeId);
}

export function deviceRef(firestore: Firestore, uid: string, deviceId: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("devices").doc(deviceId);
}

export function devicesCol(firestore: Firestore, uid: string) {
  return firestore.collection("users").doc(uid).collection("devices");
}

export function securityRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("private").doc("security");
}

export function jarAuthRef(firestore: Firestore, jarId: string): DocumentReference {
  return jarRef(firestore, jarId).collection("private").doc("auth");
}

export function jarRateRef(firestore: Firestore, jarId: string): DocumentReference {
  return jarRef(firestore, jarId).collection("private").doc("rate");
}

export function expiryTimestamp(nowMs: number): Timestamp {
  return Timestamp.fromMillis(nowMs + EXPIRE_DAYS * DAY_MS);
}

/**
 * An unowned jar past its expiry is gone even if the daily sweep has not
 * reached it yet — anti-enumeration demands the URL dies on schedule, not on
 * the sweeper's clock. Account-owned jars live with the account.
 */
export function jarIsLive(doc: JarDoc | undefined, nowMs: number): doc is JarDoc {
  if (!doc) return false;
  if (doc.ownerUid === null && doc.expiresAt.toMillis() <= nowMs) return false;
  return true;
}

/**
 * Whether the account may delete this jar: it owns it, or nobody does and it
 * proved the jar's secret (createJar and claimJar are the only writers of
 * readerUids). A jarId alone proves nothing: it is printed in the QR code.
 */
export function holdsJar(jar: JarDoc, uid: string): boolean {
  return jar.ownerUid != null ? jar.ownerUid === uid : (jar.readerUids ?? []).includes(uid);
}

/**
 * Whether this jar's tips go into an account's permanent history instead of
 * the one-hour queue: the route test of tip.ts, and what the fan page has to
 * tell the fan before anything is typed. Both halves, or it is the queue.
 */
export function isRouted(doc: Pick<JarDoc, "ownerUid" | "bandId">): boolean {
  return doc.ownerUid != null && doc.bandId != null;
}

// ---------------------------------------------------------------------------
// Dedupe signature

/**
 * Identical repeats inside the window are accepted but not relayed — the
 * sender learns nothing, the stage stays clean. The signature is HASHED
 * before it touches storage so fan name/message text is never written at
 * rest via this path (the whole point of the relay). `\u0000` separates the
 * fields so `|` inside a name/message can't forge a collision. The songId
 * rides last (empty for plain tips): two same-priced anonymous requests for
 * DIFFERENT songs inside the window are distinct paid requests, and
 * collapsing them would silently drop one from the queue.
 */
export function dedupeSignature(tip: TipRequest): string {
  return sha256Hex(
    `${tip.method}\u0000${tip.amountMinor}\u0000${tip.name}\u0000${tip.message}\u0000${tip.songId ?? ""}`,
  );
}

// ---------------------------------------------------------------------------
// Generic bucketed quota over rateLimits/{key}

/**
 * Increment-and-check for the rateLimits collection. `bucket` is an hour
 * number for IP quotas and a day number for the per-uid creation quota; the
 * field keeps the model's `hourBucket` name either way. Returns false when
 * the caller is over `limit` for the current bucket. Docs carry an expiresAt
 * so the hourly sweep (or a Firestore TTL policy) clears them.
 */
export async function bumpQuota(
  firestore: Firestore,
  key: string,
  bucket: number,
  limit: number,
  ttlMs: number,
): Promise<boolean> {
  const ref = firestore.collection("rateLimits").doc(key);
  return transactOnBusy(firestore, async (tx) => {
    const snap = await ref.get();
    const data = snap.data() as { hourBucket?: number; count?: number } | undefined;
    const count = data && data.hourBucket === bucket ? (data.count ?? 0) : 0;
    if (count >= limit) return false;
    replaceUnchanged(tx, snap, {
      hourBucket: bucket,
      count: count + 1,
      expiresAt: Timestamp.fromMillis(Date.now() + ttlMs),
    });
    return true;
  });
}
