/// Finding a band's Stripe connection, and taking it away. All of it happens on
/// our side: the server has no key and calls Stripe for nothing. What stays on
/// the artist's Stripe account is the app's to remove, or to name.
///
/// Log hygiene: no uid, no band id.

import { FieldValue, type DocumentSnapshot, type Firestore } from "firebase-admin/firestore";
import type { Change, FirestoreEvent } from "firebase-functions/v2/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { requireFreshSession } from "./devices";
import { dataObject, requireUid } from "./jars";
import {
  bandRef,
  bandSecretsRef,
  isDeviceHeld,
  isValidBandId,
  stripeConnectionRef,
  stripePointerRef,
  type StripeConnectionDoc,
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

// ---------------------------------------------------------------------------
// stripeDisconnect

/** Null when the caller names no connection: an older app, a band that has not
 * moved, whose id no device knows, or a device that knows of no connection. */
function optionalConnectionId(data: Record<string, unknown>): string | null {
  const connectionId = data["connectionId"] ?? null;
  if (connectionId !== null && (typeof connectionId !== "string" || !isValidJarId(connectionId))) {
    throw new HttpsError("invalid-argument", "connectionId is not a connection id");
  }
  return connectionId;
}

/**
 * {bandId, connectionId?} → the band has no connection any more, whichever kind
 * it was. `strandedEndpoints` names the webhook endpoint that is still
 * registered at Stripe; an app that removed it itself ignores that. Older apps
 * also send `deactivateLink`, which needs a key and does nothing here.
 *
 * `connectionId` is the connection the artist disconnects. When the band has
 * another one by now, nothing is touched: `aborted`, reason `replaced`.
 */
export async function stripeDisconnectHandler(
  request: CallableRequest,
): Promise<{ ok: true; strandedEndpoints: string[] }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const { bandId } = data;
  if (!isValidBandId(bandId)) throw new HttpsError("invalid-argument", "bandId is required");
  const connectionId = optionalConnectionId(data);

  const firestore = db();
  // A revoked session must not tear down a connection the real owner still
  // relies on.
  await requireFreshSession(firestore, uid, request);
  const existing = await lookupConnection(uid, bandId);
  if (connectionId !== null && existing !== null && existing.connectionId !== connectionId) {
    throw new HttpsError("aborted", "this band was connected somewhere else just now", { reason: "replaced" });
  }
  if (existing !== null) await stripeConnectionRef(firestore, existing.connectionId).delete();
  // The traces go last — a dangling pointer reads as not connected, so the
  // order can only ever fail safe — and they go even when nothing was
  // connected: a previous disconnect may have half-finished. A connection made
  // since the lookup above is not ours to remove, and keeps its traces.
  await clearConnectionTraces(firestore, uid, bandId);
  const endpoint = existing?.doc.webhookEndpointId ?? null;
  return { ok: true, strandedEndpoints: endpoint === null ? [] : [endpoint] };
}

// ---------------------------------------------------------------------------
// The trigger

type SecretsEvent = FirestoreEvent<Change<DocumentSnapshot> | undefined, { uid: string; bandId: string; docId: string }>;

/**
 * users/{uid}/bands/{bandId}/secrets/{docId}, on every write. The oldest app
 * builds do not call stripeDisconnect: they only leave a tombstone here. For a
 * band that has not moved to the artist's devices that is a disconnect, and its
 * connection goes, webhook and stored key included.
 *
 * Acts on the doc as it is NOW, never on the event's copy: events arrive late,
 * twice and out of order, and this one is deployed with retry.
 *
 * Left alone:
 *  - a moved band. stripeDisconnect, bandDeleted and deleteAccount remove its
 *    connection, nothing else does;
 *  - a doc that also holds a stripeKey: the band was connected again after the
 *    tombstone. scripts/delete-stored-keys.mjs removes both together;
 *  - a doc that is gone: bandDeleted takes the connection of a deleted band.
 */
export async function bandSecretsWrittenHandler(event: SecretsEvent): Promise<void> {
  const { uid, bandId, docId } = event.params;
  if (docId !== "v1" || !isValidBandId(bandId)) return;
  const firestore = db();
  const data = (await bandSecretsRef(firestore, uid, bandId).get()).data();
  if (typeof data?.["stripeKeyDeletedAtMs"] !== "number" || "stripeKey" in data) return;
  const existing = await lookupConnection(uid, bandId);
  if (existing === null || isDeviceHeld(existing.doc)) return;
  await stripeConnectionRef(firestore, existing.connectionId).delete();
  await clearConnectionTraces(firestore, uid, bandId);
}
