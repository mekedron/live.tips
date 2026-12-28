/// Stripe keys in our custody: finding a band's connection, taking it down, and
/// the one door through which a key still gets in — the Firestore trigger
/// below, for a key found in plaintext in the account's own subtree. That key is
/// on the server already; sealing it adds none. stripeConnect refuses new ones.
///
/// The trigger is the migration AND the guard after it. The app used to sync
/// the key through users/{uid}/bands/{bandId}/secrets/v1.stripeKey in the
/// clear. Any write to that doc now makes the server look: a plaintext key is
/// sealed, checked, and only then removed. So existing accounts are migrated by
/// touching their doc, and a browser tab still running an old build cannot
/// leave a readable key behind for longer than the trigger takes to run.
///
/// Migration calls Stripe for nothing. Opening the envelope and getting the
/// same key back proves everything sealing could have broken; whether Stripe
/// still likes the key is the same question it was before.
///
/// Log hygiene: no key, no uid, no band id.

import { FieldValue, type Firestore } from "firebase-admin/firestore";
import { HttpsError } from "firebase-functions/v2/https";
import type { DocumentSnapshot } from "firebase-admin/firestore";
import type { Change, FirestoreEvent } from "firebase-functions/v2/firestore";
import { newJarId } from "./auth";
import { kmsKeyWrapper } from "./kms";
import { StripeApi, StripeApiError, validateRestrictedKey } from "./stripe-api";
import { openSecret, sealSecret, type Envelope, type KeyWrapper } from "./stripe-crypto";
import {
  bandRef,
  bandSecretsRef,
  isValidBandId,
  isDeviceHeld,
  isValidPaymentLinkId,
  keyHint,
  stripeConnectionRef,
  stripePointerRef,
  type RequestLinkEntry,
  type StripeConnectionDoc,
  type StripeConnectionStatus,
  type StripePointerDoc,
} from "./stripe-store";
import { db } from "./store";
import { isValidJarId } from "./validate";

export interface ConnectionLookup {
  connectionId: string;
  doc: StripeConnectionDoc;
}

/** A band's connection, via the pointer doc. */
export async function lookupConnection(uid: string, bandId: string): Promise<ConnectionLookup | null> {
  const firestore = db();
  const pointer = (await stripePointerRef(firestore, uid).get()).data() as StripePointerDoc | undefined;
  const connectionId = pointer?.connections?.[bandId];
  if (typeof connectionId !== "string" || !isValidJarId(connectionId)) return null;
  const snap = await stripeConnectionRef(firestore, connectionId).get();
  const doc = snap.data() as StripeConnectionDoc | undefined;
  // A dangling pointer (doc swept, partial delete) reads as not connected.
  if (!doc || doc.uid !== uid || doc.bandId !== bandId) return null;
  return { connectionId, doc };
}

/** Seals, then opens what it sealed. The plaintext copy is deleted on the
 * strength of this, so a KMS that wraps but will not unwrap (an IAM grant with
 * only half the role) has to fail here, while the key still exists. */
export async function sealVerified(secret: string, wrapper: KeyWrapper): Promise<Envelope> {
  const envelope = await sealSecret(secret, wrapper);
  if ((await openSecret(envelope, wrapper)) !== secret) {
    throw new Error("sealed secret did not open to the same value");
  }
  return envelope;
}

/** What an app that still expects the key on the server is told. */
export function updateAppError(): HttpsError {
  return new HttpsError(
    "failed-precondition",
    "Update the app: this Stripe key now lives on your devices",
    { reason: "update-app" },
  );
}

/** The band's own record of its song-request links (#64), whoever minted
 * them, in the shape the webhook attributes by. */
function requestLinksOf(band: Record<string, unknown>): Record<string, RequestLinkEntry> {
  const settings = band["bandSettings"] as { songRequests?: { songs?: unknown } } | undefined;
  const songs = settings?.songRequests?.songs;
  const links: Record<string, RequestLinkEntry> = {};
  if (!Array.isArray(songs)) return links;
  for (const song of songs as ({ id?: unknown; stripe?: { paymentLinkId?: unknown; title?: unknown } } | null)[]) {
    const link = song?.stripe?.paymentLinkId;
    const title = song?.stripe?.title;
    if (typeof song?.id !== "string" || typeof title !== "string" || !isValidPaymentLinkId(link)) continue;
    links[link] = { songId: song.id, title };
  }
  return links;
}

export interface SealedKeyCommit {
  uid: string;
  bandId: string;
  /** The key itself — used for the status hint and the plaintext check. */
  key: string;
  sealed: Envelope;
  livemode: boolean;
  /** undefined: take the tip jar's link from the band doc. */
  paymentLinkId?: string | null;
  /** The connection this one replaces, as the caller last saw it. */
  existing: ConnectionLookup | null;
  /** Commit only while secrets/v1 still holds exactly [key] in plaintext. */
  onlyIfPlaintext?: boolean;
}

/**
 * The commit: sealed doc in, pointer moved, plaintext gone, status on the band
 * doc — all or nothing, so there is no moment at which a device can see neither
 * a key nor a connection.
 *
 * Transactional over the pointer because `existing` was read before the KMS
 * and Stripe round-trips. Two connects for one band would otherwise both
 * write a connection doc and let the last pointer merge win, orphaning the
 * loser's sealed key where lookupConnection can never find it. The loser
 * aborts instead.
 *
 * Returns the new connection id, or null when onlyIfPlaintext no longer holds
 * (the doc moved on; the write that moved it has its own trigger run) or the
 * band's key moved to the artist's devices meanwhile.
 */
export async function commitSealedKey(firestore: Firestore, commit: SealedKeyCommit): Promise<string | null> {
  const { uid, bandId, key, existing } = commit;
  const connectionId = newJarId();
  const pointerRef = stripePointerRef(firestore, uid);
  const band = bandRef(firestore, uid, bandId);
  const secrets = bandSecretsRef(firestore, uid, bandId);
  return firestore.runTransaction(async (tx) => {
    const pointer = (await tx.get(pointerRef)).data() as StripePointerDoc | undefined;
    const bandDoc = (await tx.get(band)).data();
    const secretsDoc = (await tx.get(secrets)).data();

    if (commit.onlyIfPlaintext) {
      const current = secretsDoc?.["stripeKey"];
      if (typeof current !== "string" || current.trim() !== key) return null;
    }
    // The pointer may name a connection whose doc is already gone; that reads
    // as "not connected" to the caller, so compare against what is really there.
    const pointed = pointer?.connections?.[bandId] ?? null;
    const pointedDoc = pointed === null
      ? undefined
      : (await tx.get(stripeConnectionRef(firestore, pointed))).data() as StripeConnectionDoc | undefined;
    if (isDeviceHeld(pointedDoc)) {
      if (commit.onlyIfPlaintext) return null;
      throw updateAppError();
    }
    const dangling = pointed !== null && existing === null && pointedDoc === undefined;
    if (!dangling && pointed !== (existing?.connectionId ?? null)) {
      throw new HttpsError("aborted", "this band was connected somewhere else just now — try again");
    }
    // Owning a band is what tells an account (guests included) from the
    // anonymous relay-transport identity — and a connection for a band that
    // does not exist could never be disconnected from anywhere.
    if (bandDoc === undefined) {
      throw new HttpsError("failed-precondition", "no such band in this account", { reason: "no-band" });
    }

    const now = Date.now();
    const jarLink = (bandDoc["tipJar"] as { paymentLinkId?: unknown } | undefined)?.paymentLinkId;
    const doc: StripeConnectionDoc = {
      uid,
      bandId,
      key: commit.sealed,
      livemode: commit.livemode,
      webhookEndpointId: null,
      webhookSecret: null,
      paymentLinkId: commit.paymentLinkId !== undefined
        ? commit.paymentLinkId
        : isValidPaymentLinkId(jarLink) ? jarLink : null,
      requestLinks: requestLinksOf(bandDoc),
      createdAtMs: now,
    };
    const status: StripeConnectionStatus = {
      livemode: commit.livemode,
      keyHint: keyHint(key),
      connectedAtMs: now,
    };
    tx.create(stripeConnectionRef(firestore, connectionId), doc);
    tx.set(pointerRef, { connections: { [bandId]: connectionId } }, { merge: true });
    if (existing) tx.delete(stripeConnectionRef(firestore, existing.connectionId));
    tx.set(band, { stripeConnection: status, updatedAtMs: now }, { merge: true });
    // The tombstone goes too: any tombstone the trigger finds from here on is
    // a disconnect made AFTER this connect. And the doc always exists from
    // here on, so deleting the band always fires the trigger.
    tx.set(secrets, {
      stripeKey: FieldValue.delete(),
      stripeKeyDeletedAtMs: FieldValue.delete(),
      updatedAtMs: now,
    }, { merge: true });
    return connectionId;
  });
}

/** Our side of a disconnect, after the connection doc is gone: the pointer,
 * the status, any plaintext, and the tombstone that makes tabs on an old build
 * drop their own copy. Nothing is created for a band that no longer exists,
 * nor a pointer doc for an account that no longer does.
 *
 * Another device may have connected the band again since the caller looked.
 * That connection stays, and so does everything that says so: without its
 * pointer it would go on working where nobody can see or remove it. The caller
 * deleted its own connection first, so one that still exists is a newer one. */
export async function clearConnectionTraces(
  firestore: Firestore,
  uid: string,
  bandId: string,
): Promise<void> {
  const band = bandRef(firestore, uid, bandId);
  const pointerRef = stripePointerRef(firestore, uid);
  await firestore.runTransaction(async (tx) => {
    const bandExists = (await tx.get(band)).exists;
    const pointer = (await tx.get(pointerRef)).data() as StripePointerDoc | undefined;
    const pointed = pointer?.connections?.[bandId];
    if (pointed !== undefined) {
      const doc = (await tx.get(stripeConnectionRef(firestore, pointed))).data() as StripeConnectionDoc | undefined;
      if (doc !== undefined && doc.uid === uid && doc.bandId === bandId) return;
    }
    const now = Date.now();
    if (pointed !== undefined) {
      tx.set(pointerRef, { connections: { [bandId]: FieldValue.delete() } }, { merge: true });
    }
    if (!bandExists) return;
    tx.set(band, { stripeConnection: FieldValue.delete(), updatedAtMs: now }, { merge: true });
    tx.set(bandSecretsRef(firestore, uid, bandId), {
      stripeKey: FieldValue.delete(),
      stripeKeyDeletedAtMs: now,
      updatedAtMs: now,
    }, { merge: true });
  });
}

/** Best-effort webhook-endpoint removal — cleanup in SOMEONE ELSE'S Stripe
 * dashboard must be attempted, but a revoked key must never block our own.
 * Returns whether the endpoint is actually gone: deleting an account has to
 * NAME the ones that are not (store.ts, AccountDeletionDoc.strandedEndpoints)
 * rather than let a live endpoint quietly outlive "delete everything". */
export async function tryDeleteEndpoint(api: StripeApi, endpointId: string, context: string): Promise<boolean> {
  try {
    await api.delete(`webhook_endpoints/${endpointId}`);
    return true;
  } catch (e) {
    const status = e instanceof StripeApiError ? e.status : "network";
    console.warn(`${context}: could not delete webhook endpoint (${status}); it may remain on the artist's account`);
    return false;
  }
}

/**
 * The teardown half of a disconnect, for whoever holds the connection: the
 * webhook endpoint (if there is one) comes off the ARTIST'S Stripe account,
 * the tip-jar payment link is optionally deactivated, and our sealed doc goes.
 *
 * Stripe-side cleanup is best effort THROUGHOUT — the artist may have revoked
 * the key in their dashboard already, and a dead key must never leave our
 * ciphertext lingering. A connection without a key has only our side: the app
 * cleans up at Stripe itself. Our side is cleaned up regardless. Returns false when
 * an endpoint survived on their account (the one residue we cannot fix from
 * here, and therefore the one we must report).
 *
 * Exported because deleting an account walks EVERY connection through exactly
 * this door (account.ts) — a second implementation of it is a second chance
 * to leave a live endpoint behind.
 */
export async function tearDownConnection(
  firestore: Firestore,
  connectionId: string,
  doc: StripeConnectionDoc,
  { deactivateLink = false, context = "stripeDisconnect" } = {},
): Promise<boolean> {
  let endpointRemoved = doc.webhookEndpointId === null;
  const link = deactivateLink ? doc.paymentLinkId : null;
  const { key } = doc;
  if (key !== undefined && (doc.webhookEndpointId !== null || link !== null)) {
    try {
      const api = new StripeApi(await openSecret(key, kmsKeyWrapper()));
      if (doc.webhookEndpointId !== null) {
        endpointRemoved = await tryDeleteEndpoint(api, doc.webhookEndpointId, context);
      }
      if (link !== null) {
        try {
          await api.post(`payment_links/${link}`, { active: "false" });
        } catch {
          console.warn(`${context}: could not deactivate the payment link (key revoked?)`);
        }
      }
    } catch (e) {
      console.warn(`${context}: could not open the stored key; cleaning up our side only`, e instanceof Error ? e.message : "");
    }
  }
  await stripeConnectionRef(firestore, connectionId).delete();
  return endpointRemoved;
}

// ---------------------------------------------------------------------------
// The trigger

type SecretsEvent = FirestoreEvent<Change<DocumentSnapshot> | undefined, { uid: string; bandId: string; docId: string }>;

/**
 * users/{uid}/bands/{bandId}/secrets/{docId}, on every write. Acts on the doc
 * as it is NOW, never on the event's copy: events arrive late, twice and out
 * of order, and this one is deployed with retry. A throw is a retry, so only
 * things that can get better throw (KMS, Firestore, a lost race).
 *
 *  - a plaintext key → sealed and removed;
 *  - a tombstone, or no doc at all → an old build disconnected, or the band
 *    was deleted: the sealed key goes too. (An old build that disconnects
 *    retires the payment link itself, with its own copy of the key.)
 *
 * A band whose key moved to the artist's devices is left alone in both cases.
 * Its connection has no key to seal or replace, and it is removed by
 * stripeDisconnect, bandDeleted and deleteAccount only.
 *
 * A deleted band takes its tip link with it. bandDeleted (band-delete.ts) runs
 * for the same deletion in either order, and the key that can deactivate the
 * link is gone after whichever teardown comes first, so both do it.
 */
export async function bandSecretsWrittenHandler(event: SecretsEvent): Promise<void> {
  const { uid, bandId, docId } = event.params;
  if (docId !== "v1" || !isValidBandId(bandId)) return;
  const firestore = db();
  const snap = await bandSecretsRef(firestore, uid, bandId).get();
  const data = snap.data();
  const plaintext = data?.["stripeKey"];

  if (typeof plaintext === "string") {
    const verdict = validateRestrictedKey(plaintext);
    if (!verdict.ok) {
      // Not a key we may hold (an sk_test_ one, a mangled paste). Retrying
      // cannot change that, and deleting it would be deciding for the artist.
      console.error("bandSecretsWritten: a stored key is not a restricted key; left as it is");
      return;
    }
    if (!(await bandRef(firestore, uid, bandId).get()).exists) return;
    const existing = await lookupConnection(uid, bandId);
    if (isDeviceHeld(existing?.doc)) return;
    const committed = await commitSealedKey(firestore, {
      uid,
      bandId,
      key: verdict.key,
      sealed: await sealVerified(verdict.key, kmsKeyWrapper()),
      livemode: verdict.livemode,
      existing,
      onlyIfPlaintext: true,
    });
    if (committed === null) return;
    console.log("bandSecretsWritten: sealed a plaintext key");
    if (existing) await removeReplacedEndpoint(existing.doc, null, "bandSecretsWritten");
    return;
  }

  if (!snap.exists || typeof data?.["stripeKeyDeletedAtMs"] === "number") {
    const existing = await lookupConnection(uid, bandId);
    if (existing === null || isDeviceHeld(existing.doc)) return;
    const bandGone = !(await bandRef(firestore, uid, bandId).get()).exists;
    await tearDownConnection(firestore, existing.connectionId, existing.doc, {
      deactivateLink: bandGone,
      context: "bandSecretsWritten",
    });
    await clearConnectionTraces(firestore, uid, bandId);
  }
}

/** A replaced connection's endpoint is litter on the artist's account. The new
 * key usually manages the same account; the old one is the fallback. */
export async function removeReplacedEndpoint(
  old: StripeConnectionDoc,
  newApi: StripeApi | null,
  context: string,
): Promise<void> {
  if (old.webhookEndpointId === null) return;
  if (newApi !== null && (await tryDeleteEndpoint(newApi, old.webhookEndpointId, context))) return;
  if (old.key === undefined) return;
  try {
    const oldKey = await openSecret(old.key, kmsKeyWrapper());
    await tryDeleteEndpoint(new StripeApi(oldKey), old.webhookEndpointId, context);
  } catch {
    console.warn(`${context}: the old webhook endpoint could not be removed`);
  }
}
