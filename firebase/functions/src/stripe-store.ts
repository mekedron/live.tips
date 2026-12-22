/// Firestore layout for cloud Stripe connections. Three places, and the rules
/// pin each one:
///
///   stripeConnections/{connectionId}        server-only, ALWAYS. Holds the
///                                            envelope-encrypted restricted
///                                            key + webhook signing secret
///                                            (see stripe-crypto.ts). The
///                                            connectionId is 128-bit random
///                                            and doubles as the webhook
///                                            URL's routing token.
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
///
/// Mapped tips themselves land in the account's own collections through the
/// shared destination router (tip-destination.ts). The old
/// users/{uid}/bands/{bandId}/stripeTips consume-once queue is dead since
/// #71 — nothing writes it; the sweep (sweeps.ts) stays only until docs
/// written before the cutover age out.

import type { DocumentReference, Firestore } from "firebase-admin/firestore";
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
  /** rk_live_… / rk_test_…, sealed. */
  key: Envelope;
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
  createdAtMs: number;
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

export function stripePointerRef(firestore: Firestore, uid: string): DocumentReference {
  return firestore.collection("users").doc(uid).collection("private").doc("stripe");
}

/** processedEvents/{objectId} — the webhook's dedupe tombstone, keyed like
 * the tip doc by the Stripe OBJECT id (cs_…/ch_…) so the completed/
 * async_payment_succeeded pair stays collapsed even after delivery. */
export function processedEventRef(firestore: Firestore, objectId: string): DocumentReference {
  return firestore.collection("processedEvents").doc(objectId);
}
