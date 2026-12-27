/// Firestore layout for cloud Stripe connections. Three places, and the rules
/// pin each one:
///
///   stripeConnections/{connectionId}        server-only, ALWAYS. Holds the
///                                            envelope-encrypted restricted
///                                            key + webhook signing secret
///                                            (see stripe-crypto.ts). The
///                                            connectionId is 128-bit random
///                                            and doubles as the webhook
///                                            URL's routing token. The doc
///                                            of a band whose key lives on
///                                            the artist's devices holds no
///                                            key (`state`, below).
///   users/{uid}/private/stripe               server-only pointer:
///                                            { connections: {bandId: id} } —
///                                            how the callables find a band's
///                                            connection without a query.
///   processedEvents/{objectId}               server-only dedupe tombstones,
///                                            keyed by the Stripe OBJECT id:
///                                            where a tip lands moves with
///                                            the live set (#71), so this is
///                                            the record that answers a
///                                            Stripe redelivery (see
///                                            stripe-webhook.ts).
///   users/{uid}/bands/{bandId}/stripeLedger/{objectId}
///                                            the same record for a band
///                                            whose key lives on the
///                                            artist's devices: where the
///                                            tip was stored. No expiry, no
///                                            fan data (stripe-ledger.ts).
///
/// Mapped tips themselves land in the account's own collections through the
/// shared destination router (tip-destination.ts). The old
/// users/{uid}/bands/{bandId}/stripeTips consume-once queue is dead since
/// #71 — nothing writes it; the sweep (sweeps.ts) stays only until docs
/// written before the cutover age out.

import type { DocumentReference, Firestore, Timestamp, Transaction } from "firebase-admin/firestore";
import type { Envelope } from "./stripe-crypto";

// ---------------------------------------------------------------------------
// Quotas and caps

/**
 * Webhook tip writes per uid per hour, across all of the account's bands.
 * The signature is the authentication; this is the flood valve behind it —
 * a compromised artist account (or a malicious artist self-flooding their
 * own real Stripe account with micro-payments) must not be able to write
 * unbounded Firestore. 600/h is ten tips a minute sustained, several times
 * the busiest real set; over it the webhook answers 429 so Stripe RETRIES
 * later — a legitimate burst is delayed into the next bucket, never lost.
 */
export const STRIPE_TIPS_PER_UID_PER_HOUR = 600;

/** stripeProxy calls per uid per hour — History paging plus settings churn
 * is dozens; hundreds is a script. */
export const STRIPE_PROXY_PER_UID_PER_HOUR = 300;

/**
 * listEvents calls per uid per hour, in a bucket of their own so a live set
 * can never starve History or settings. The app polls every 4 s by default
 * and every 2 s at its fastest (1800/h); double that leaves room for paging
 * after a reconnect.
 */
export const STRIPE_EVENTS_PER_UID_PER_HOUR = 3600;

/** stripeConnect attempts per uid per hour: connecting is a once-per-band
 * act, and each attempt costs Stripe probes + KMS + webhook churn. */
export const STRIPE_CONNECTS_PER_UID_PER_HOUR = 10;

/** stripeHookReserve + stripeHookActivate calls per uid per hour. Reserving is
 * also how the app asks which connection is active before it cleans up. */
export const STRIPE_HOOKS_PER_UID_PER_HOUR = 60;

/** stripeLinksSync calls per uid per hour: one per tip page or song link. */
export const STRIPE_LINK_SYNCS_PER_UID_PER_HOUR = 300;

/** stripeCatchUp calls per uid per hour, each with up to
 * [MAX_CATCH_UP_TIPS] tips. Apart from the live quota above, so that reading
 * years of history cannot hold up tonight's webhook. */
export const STRIPE_CATCH_UPS_PER_UID_PER_HOUR = 600;
export const MAX_CATCH_UP_TIPS = 100;

/** How long a reserved webhook address waits for its activation. */
export const PENDING_CONNECTION_TTL_MS = 15 * 60_000;

/**
 * How long a processed-event tombstone (processedEvents/{objectId}) outlives
 * its tip. Stripe delivers at-least-once and retries for up to 3 days, so an
 * event already answered 200 can arrive again long after the tip was
 * collected and its doc deleted; 4 days keeps the dedupe alive comfortably
 * past the whole retry window before the sweep reclaims the tombstone.
 */
export const STRIPE_PROCESSED_TTL_MS = 4 * 24 * 3_600_000;

/**
 * How many song-request links one connection may accumulate — a LIFETIME cap,
 * because deactivated links stay in the map (see StripeConnectionDoc.
 * requestLinks). 200 is a generous set list several times over; past it the
 * createSongLink op refuses rather than let the connection doc grow without
 * bound (it is read on every webhook delivery).
 */
export const MAX_REQUEST_LINKS = 200;

/** How many earlier tip page links a connection remembers, newest first. */
export const MAX_PAST_PAYMENT_LINKS = 50;

// ---------------------------------------------------------------------------
// Ids

/** Band ids as the app mints them (`acc_<base36><base36>`) — kept loose
 * enough for future shapes, tight enough to be a safe doc id and quota key. */
export function isValidBandId(id: unknown): id is string {
  return typeof id === "string" && /^[A-Za-z0-9_-]{1,64}$/.test(id);
}

/** Payment link ids, `plink_…`. */
export function isValidPaymentLinkId(id: unknown): id is string {
  return typeof id === "string" && /^plink_[A-Za-z0-9]{1,64}$/.test(id);
}

// ---------------------------------------------------------------------------
// Document shapes

/**
 * stripeConnections/{connectionId}. A Firestore dump of this document is
 * worthless by design: both secrets are envelopes whose DEKs only Cloud KMS
 * can unwrap, and only the functions' service account may ask it to.
 */
export interface StripeConnectionDoc {
  uid: string;
  bandId: string;
  /**
   * Set when the band's key lives on the artist's devices: "pending" from
   * stripeHookReserve until stripeHookActivate, "active" after it. Absent on a
   * connection made by stripeConnect, whose key is sealed here.
   */
  state?: "pending" | "active";
  /** rk_live_… / rk_test_…, sealed. Only on a connection without `state`. */
  key?: Envelope;
  livemode: boolean;
  /**
   * The endpoint registered on the ARTIST'S account, and its whsec, sealed.
   * Both null when there is no webhook, which is the normal case: the key the
   * app's form creates may not manage endpoints, guests never get one, and a
   * migrated key gets nothing registered behind the artist's back. Such a
   * connection is fed by the app's poll through stripeProxy listEvents.
   */
  webhookEndpointId: string | null;
  webhookSecret: Envelope | null;
  /**
   * The tip-jar payment link whose checkout events are tips. Null until a
   * jar exists; stamped by the createTipJar proxy op (or provided to
   * stripeConnect for a pre-existing jar). Checkout events for any OTHER
   * link — the artist's unrelated business — are ignored, never stored.
   */
  paymentLinkId: string | null;
  /**
   * Song-request payment links, keyed by plink_… id — the webhook's OTHER
   * recognizer: a checkout event for a key in this map is a request tip for
   * that song (stripe-events.ts). Entries are written by the createSongLink
   * proxy op and NEVER removed, only capped (MAX_REQUEST_LINKS): a
   * deactivated link can still settle async payments started before it went
   * dark, and dropping the entry would strand those paid requests as
   * not-ours — same reasoning that keeps paymentLinkId after
   * deactivatePaymentLink.
   */
  requestLinks?: Record<string, RequestLinkEntry>;
  /** Earlier tip page links. They stay recognised for the same reason as
   * requestLinks: a payment through one may still settle or be caught up. */
  pastPaymentLinkIds?: string[];
  createdAtMs: number;
  /** Pending docs only; the sweep removes them after it. */
  pendingExpiresAt?: Timestamp;
  /** The endpoint this connection replaced. Repeated to an app that lost the
   * answer to its activation, so that it can still remove it at Stripe. */
  replacedEndpointId?: string | null;
  /** The account's bands with the same tag share one Stripe account. */
  accountTag?: string;
  /** The first delivery that carried a valid signature. */
  verifiedAtMs?: number;
  /** The ledger holds the band's older tips (stripe-ledger.ts). Counts only
   * together with the current LEDGER_VERSION. */
  ledgerBuiltAtMs?: number;
  ledgerVersion?: number;
  /** Where an unfinished ledger run continues. */
  ledgerCursor?: LedgerCursor;
}

export interface LedgerCursor {
  collection: "sessions" | "relayTips";
  /** The last doc id that is done; "" before the first. */
  after: string;
}

/** The band's key lives on the artist's devices and its webhook is running:
 * the server can do nothing at Stripe for it, and must not try. */
export function isDeviceHeld(doc: StripeConnectionDoc | undefined): boolean {
  return doc?.state === "active";
}

/** Every link whose payments are this band's plain tips. */
export function tipLinksOf(doc: StripeConnectionDoc): string[] {
  return [...(doc.paymentLinkId === null ? [] : [doc.paymentLinkId]), ...(doc.pastPaymentLinkIds ?? [])];
}

/** One song's request link: what the webhook needs to label the tip. */
export interface RequestLinkEntry {
  songId: string;
  title: string;
}

/** users/{uid}/private/stripe — the per-account pointer. */
export interface StripePointerDoc {
  connections?: Record<string, string>;
}

/**
 * What the band doc says about its sealed key (users/{uid}/bands/{bandId}.
 * stripeConnection) — the ONLY trace of custody a client can read, and it holds
 * no secret: the test/live prefix and last four characters the settings screen
 * shows anyway. It lives on the band doc, beside tipJar, so no device can see
 * the jar without also knowing how to reach Stripe for it.
 */
export interface StripeConnectionStatus {
  livemode: boolean;
  keyHint: string;
  connectedAtMs: number;
  /** Absent while the key is sealed here. With "device" come the fields below. */
  custody?: "device";
  connectionId?: string;
  endpointId?: string;
  /** Absent until Stripe has reached us once through this connection. */
  verifiedAtMs?: number;
}

/** `rk_live_…wxyz`. */
export function keyHint(key: string): string {
  return `${key.slice(0, 8)}…${key.slice(-4)}`;
}

export function bandRef(firestore: Firestore, uid: string, bandId: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("bands").doc(bandId);
}

/** The band's client-synced secrets. `stripeKey` here is the plaintext the
 * custody path exists to remove (stripe-custody.ts). */
export function bandSecretsRef(firestore: Firestore, uid: string, bandId: string): DocumentReference {
  return bandRef(firestore, uid, bandId).collection("secrets").doc("v1");
}

export function stripeConnectionRef(firestore: Firestore, connectionId: string): DocumentReference {
  return firestore.collection("stripeConnections").doc(connectionId);
}

/**
 * runTransaction, and once more when Firestore dropped the transaction while
 * the body ran ("Transaction is invalid or closed"), as it can when two of them
 * wait for the same documents. The SDK does not repeat that one by itself. The
 * dropped one may have been committed, so [body] has to be safe to repeat.
 */
export async function runTransactionWithRetry<T>(firestore: Firestore, body: (tx: Transaction) => Promise<T>): Promise<T> {
  try {
    return await firestore.runTransaction(body);
  } catch (e) {
    if (!(e instanceof Error) || !e.message.includes("Transaction is invalid or closed")) throw e;
    return firestore.runTransaction(body);
  }
}

export function stripePointerRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("private").doc("stripe");
}

/** processedEvents/{objectId} — the webhook's dedupe tombstone, keyed like
 * the tip doc by the Stripe OBJECT id (cs_…/ch_…) so the completed/
 * async_payment_succeeded pair stays collapsed even after delivery. */
export function processedEventRef(firestore: Firestore, objectId: string): DocumentReference {
  return firestore.collection("processedEvents").doc(objectId);
}
