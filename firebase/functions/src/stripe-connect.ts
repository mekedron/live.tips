/// stripeConnect / stripeDisconnect. A cloud account can no longer hand us a
/// Stripe key: stripeConnect refuses every one. stripeDisconnect removes a
/// connection of either kind, the ones with a sealed key from before included.

import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { defineString } from "firebase-functions/params";
import { requireFreshSession } from "./devices";
import { dataObject, requireUid } from "./jars";
import { StripeApiError, StripeNetworkError } from "./stripe-api";
import { clearConnectionTraces, lookupConnection, tearDownConnection } from "./stripe-custody";
import { isValidBandId } from "./stripe-store";
import { db } from "./store";
import { isValidJarId } from "./validate";

/**
 * Where the artist's Stripe account will POST events: the Hosting rewrite in
 * front of the stripeWebhook function. A string param so emulators/staging
 * can point endpoints somewhere reachable.
 */
export const STRIPE_WEBHOOK_BASE = defineString("STRIPE_WEBHOOK_BASE", {
  default: "https://tip.live.tips/stripe/webhook",
});

// ---------------------------------------------------------------------------
// Shared plumbing

/** Stripe/network failures → callable errors, with no secrets in transit. */
export function stripeToHttpsError(e: unknown): HttpsError {
  if (e instanceof StripeApiError) {
    const details = { stripeStatus: e.status, stripeCode: e.code ?? null, stripeType: e.type ?? null, stripeParam: e.param ?? null };
    if (e.isAuthError) {
      return new HttpsError("failed-precondition", "Stripe rejected the stored key — reconnect with a fresh restricted key", details);
    }
    if (e.isPermissionError) return new HttpsError("permission-denied", e.message, details);
    if (e.status === 429) return new HttpsError("resource-exhausted", "Stripe is rate-limiting requests", details);
    if (e.status >= 500) return new HttpsError("unavailable", "Stripe is unavailable, try again", details);
    return new HttpsError("invalid-argument", e.message, details);
  }
  if (e instanceof StripeNetworkError) {
    return new HttpsError("unavailable", "could not reach Stripe, try again");
  }
  if (e instanceof HttpsError) return e;
  console.error("stripe surface: unexpected error", e);
  return new HttpsError("internal", "internal error");
}

function requireBandId(data: Record<string, unknown>): string {
  const bandId = data["bandId"];
  if (!isValidBandId(bandId)) throw new HttpsError("invalid-argument", "bandId is required");
  return bandId;
}

/** Null when the caller names no connection: an older app, a key the server
 * holds, whose id no device knows, or a device that knows of no connection. */
function optionalConnectionId(data: Record<string, unknown>): string | null {
  const connectionId = data["connectionId"] ?? null;
  if (connectionId !== null && (typeof connectionId !== "string" || !isValidJarId(connectionId))) {
    throw new HttpsError("invalid-argument", "connectionId is not a connection id");
  }
  return connectionId;
}

// ---------------------------------------------------------------------------
// stripeConnect

/**
 * Refused, whatever it carries. Only an older app calls this: a current one
 * keeps the key on the artist's device (stripe-hook.ts). The request may hold a
 * key, so nothing of it is read, logged or stored. The message is what the
 * older app shows.
 */
export async function stripeConnectHandler(request: CallableRequest): Promise<never> {
  requireUid(request);
  throw new HttpsError("failed-precondition", "This version of live.tips is too old to connect Stripe. Reload the page and try again.", { reason: "update-app" });
}

// ---------------------------------------------------------------------------
// stripeDisconnect

/**
 * {bandId, connectionId?, deactivateLink?} → both kinds of connection go. The
 * server can clean up at Stripe only while it holds the key. `strandedEndpoints`
 * names a webhook endpoint it did not remove; an app that removed it itself
 * ignores that.
 *
 * `connectionId` is the connection the artist disconnects. When the band has
 * another one by now, nothing is touched: `aborted`, reason `replaced`.
 */
export async function stripeDisconnectHandler(
  request: CallableRequest,
): Promise<{ ok: true; strandedEndpoints: string[] }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const bandId = requireBandId(data);
  const connectionId = optionalConnectionId(data);
  const deactivateLink = data["deactivateLink"] === true;

  const firestore = db();
  // Same watermark as connect: a revoked session must not tear down (or
  // deactivate the link of) a connection the real owner still relies on.
  await requireFreshSession(firestore, uid, request);
  const existing = await lookupConnection(uid, bandId);
  if (connectionId !== null && existing !== null && existing.connectionId !== connectionId) {
    throw new HttpsError("aborted", "this band was connected somewhere else just now", { reason: "replaced" });
  }
  const strandedEndpoints: string[] = [];
  if (existing !== null) {
    const removed = await tearDownConnection(firestore, existing.connectionId, existing.doc, { deactivateLink });
    if (!removed && existing.doc.webhookEndpointId !== null) strandedEndpoints.push(existing.doc.webhookEndpointId);
  }
  // The traces go last — a dangling pointer reads as not connected, so the
  // order can only ever fail safe — and they go even when nothing was
  // connected: a previous disconnect may have half-finished. A connection made
  // since the lookup above is not ours to remove, and keeps its traces.
  await clearConnectionTraces(firestore, uid, bandId);
  return { ok: true, strandedEndpoints };
}
