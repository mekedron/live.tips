/// stripeConnect / stripeDisconnect — where a cloud account hands us custody
/// of its Stripe restricted key, and takes it back.
///
/// The trust-model line this file draws (README.md states it in full): for a
/// cloud account, live.tips is now IN the Stripe path. The key never reaches
/// any device again — it is validated, probed, sealed with KMS
/// (stripe-crypto.ts) and stored server-only; the app reads its live feed
/// through stripeProxy. A webhook is an extra, registered only when the key
/// allows it. The local no-account mode does not pass through here and keeps
/// its key on-device.

import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { defineString } from "firebase-functions/params";
import { requireFreshSession } from "./devices";
import { dataObject, requireUid } from "./jars";
import { kmsKeyWrapper } from "./kms";
import {
  StripeApi,
  StripeApiError,
  StripeNetworkError,
  STRIPE_API_VERSION,
  paymentLinkVisible,
  runKeyProbes,
  validateRestrictedKey,
  webhookUrlFor,
  type PermissionCheck,
} from "./stripe-api";
import { openSecret, type KeyWrapper } from "./stripe-crypto";
import {
  clearConnectionTraces,
  commitSealedKey,
  lookupConnection,
  removeReplacedEndpoint,
  sealVerified,
  tearDownConnection,
  tryDeleteEndpoint,
  updateAppError,
} from "./stripe-custody";
import { TIP_EVENT_TYPES } from "./stripe-events";
import {
  STRIPE_CONNECTS_PER_UID_PER_HOUR,
  isDeviceHeld,
  isValidBandId,
  isValidPaymentLinkId,
  stripeConnectionRef,
  type StripeConnectionDoc,
} from "./stripe-store";
import { bumpQuota, db } from "./store";
import { isAnonymousProvider } from "./linkcodes";

import type { Firestore } from "firebase-admin/firestore";

/**
 * Where the artist's Stripe account will POST events: the Hosting rewrite in
 * front of the stripeWebhook function. A string param so emulators/staging
 * can point endpoints somewhere reachable.
 */
export const STRIPE_WEBHOOK_BASE = defineString("STRIPE_WEBHOOK_BASE", {
  default: "https://tip.live.tips/stripe/webhook",
});

// The probes themselves (KEY_PROBES / runKeyProbes / PermissionCheck) live
// in stripe-api.ts so the pure tests can pin the exact set without loading
// this module's Firestore/KMS graph.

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

/** The KMS wrapper, or a clean 'internal' if no key resource is configured.
 * Says nothing about KMS being UP — sealVerified is what finds that out. */
function requireWrapper(): KeyWrapper {
  try {
    return kmsKeyWrapper();
  } catch (e) {
    console.error("stripeConnect: no KMS key configured", e);
    throw new HttpsError("internal", "server misconfigured");
  }
}

// ---------------------------------------------------------------------------
// stripeConnect

/**
 * {bandId, key, paymentLinkId?, retirePreviousLink?} → sealed, or refused with
 * nothing kept. In this order, and the order is the point:
 *
 *  1. probe the key (read-only),
 *  2. seal it and prove it opens,
 *  3. commit,
 *  4. only then touch the artist's Stripe account, all of it best effort.
 *
 * So a KMS outage is found while there is nothing to undo anywhere, and no
 * failure on Stripe's side can cost the artist a connection that works.
 */
export async function stripeConnectHandler(
  request: CallableRequest,
): Promise<{ ok: true; livemode: boolean; webhook: boolean; checks: PermissionCheck[] }> {
  // Guests are cloud accounts too: their key sat in Firestore like anyone
  // else's, and turning them away here would leave it there. What a guest
  // must not leave behind is a live endpoint on a Stripe account nobody could
  // ever come back to clean up (issue #18), so step 4 skips it for them. The
  // relay-transport identity is anonymous as well, and is stopped by owning
  // no band (stripe-custody.ts).
  const uid = requireUid(request);
  const guest = isAnonymousProvider(request.auth?.token?.firebase?.sign_in_provider);
  const data = dataObject(request);
  const bandId = requireBandId(data);

  const verdict = validateRestrictedKey(data["key"]);
  if (!verdict.ok) throw new HttpsError("invalid-argument", verdict.error);

  let paymentLinkId: string | null = null;
  if (data["paymentLinkId"] !== undefined) {
    if (!isValidPaymentLinkId(data["paymentLinkId"])) {
      throw new HttpsError("invalid-argument", "paymentLinkId must be a plink_… id");
    }
    paymentLinkId = data["paymentLinkId"];
  }

  const firestore = db();
  const now = Date.now();
  // Revocation watermark, callable-side like devices.ts: a stolen (revoked)
  // session must not hand us a key or re-point a webhook.
  await requireFreshSession(firestore, uid, request);
  const allowed = await bumpQuota(
    firestore, `stripe-connect-${uid}`, Math.floor(now / 3_600_000), STRIPE_CONNECTS_PER_UID_PER_HOUR, 2 * 3_600_000,
  );
  if (!allowed) throw new HttpsError("resource-exhausted", "too many connection attempts, try later");

  const existing = await lookupConnection(uid, bandId);
  if (isDeviceHeld(existing?.doc)) throw updateAppError();

  const wrapper = requireWrapper();
  const api = new StripeApi(verdict.key);

  let checks: PermissionCheck[];
  try {
    checks = await runKeyProbes(api);
  } catch (e) {
    throw stripeToHttpsError(e);
  }
  if (!checks.every((c) => c.ok)) {
    throw new HttpsError("failed-precondition", "the key is missing permissions", { checks });
  }

  if (existing && paymentLinkId === null && existing.doc.paymentLinkId !== null) {
    // Same account, fresh key: keep tracking the jar it already had. But a
    // reconnect can bring a DIFFERENT account's key, and carrying the old
    // account's link onto it would leave the webhook filtering every one of
    // the new account's checkout events out (stripe-events.ts) — the fan
    // paid, the tip evaporates, and nothing anywhere says why. So the link
    // survives only if the incoming key can see it; on Stripe's 404 the
    // field stays null and a jar gets created fresh, like a first connect.
    try {
      if (await paymentLinkVisible(api, existing.doc.paymentLinkId)) {
        paymentLinkId = existing.doc.paymentLinkId;
      }
    } catch (e) {
      throw stripeToHttpsError(e);
    }
  }

  let connectionId: string | null;
  try {
    // Sealed OUTSIDE the transaction on purpose: a transaction body may be
    // retried, and KMS calls inside one would be paid for on every attempt.
    const sealed = await sealVerified(verdict.key, wrapper);
    connectionId = await commitSealedKey(firestore, {
      uid, bandId, key: verdict.key, sealed, livemode: verdict.livemode, paymentLinkId, existing,
    });
  } catch (e) {
    if (e instanceof HttpsError) throw e;
    console.error("stripeConnect: seal/store failed", e instanceof Error ? e.message : "");
    throw new HttpsError("internal", "could not store the connection, nothing was kept");
  }

  if (existing) {
    await removeReplacedEndpoint(existing.doc, api, "stripeConnect");
    if (data["retirePreviousLink"] === true && existing.doc.paymentLinkId !== paymentLinkId) {
      await retireLink(existing.doc, wrapper);
    }
  }

  const webhook = !guest && connectionId !== null && (await tryRegisterWebhook(firestore, api, connectionId, wrapper));
  return { ok: true, livemode: verdict.livemode, webhook, checks };
}

/** The replaced jar's link stops selling. With the OLD key: it may live on an
 * account the new one cannot touch. */
async function retireLink(old: StripeConnectionDoc, wrapper: KeyWrapper): Promise<void> {
  if (old.paymentLinkId === null || old.key === undefined) return;
  try {
    const api = new StripeApi(await openSecret(old.key, wrapper));
    await api.post(`payment_links/${old.paymentLinkId}`, { active: "false" });
  } catch {
    console.warn("stripeConnect: could not deactivate the previous payment link");
  }
}

/**
 * The extra: if the key happens to be allowed to manage webhook endpoints,
 * Stripe also pushes tips, which covers the time between sets. Most keys are
 * not (the app's form does not ask), and that is a fine answer.
 *
 * The endpoint's signing secret is returned exactly once, here. An endpoint we
 * then fail to record is taken off the artist's account again.
 */
async function tryRegisterWebhook(
  firestore: Firestore, api: StripeApi, connectionId: string, wrapper: KeyWrapper,
): Promise<boolean> {
  let endpointId: unknown;
  try {
    const params: Record<string, string> = {
      url: webhookUrlFor(STRIPE_WEBHOOK_BASE.value(), connectionId),
      // Pinned so event payloads keep the shapes stripe-events.ts parses,
      // whatever the account's default version does.
      api_version: STRIPE_API_VERSION,
      description: "live.tips — live tip feed (delete by disconnecting Stripe in the app)",
      "metadata[managed_by]": "live.tips",
    };
    TIP_EVENT_TYPES.forEach((type, i) => {
      params[`enabled_events[${i}]`] = type;
    });
    const endpoint = await api.post("webhook_endpoints", params);
    endpointId = endpoint["id"];
    const secret = endpoint["secret"];
    if (typeof endpointId !== "string" || typeof secret !== "string" || secret.length === 0) {
      throw new Error("unusable webhook endpoint");
    }
    // update(), not set(): a connection replaced meanwhile must not come back.
    await stripeConnectionRef(firestore, connectionId).update({
      webhookEndpointId: endpointId,
      webhookSecret: await sealVerified(secret, wrapper),
    });
    return true;
  } catch (e) {
    if (typeof endpointId === "string") await tryDeleteEndpoint(api, endpointId, "stripeConnect(rollback)");
    if (!(e instanceof StripeApiError && e.isPermissionError)) {
      console.warn("stripeConnect: no webhook, the app polls instead", e instanceof Error ? e.message : "");
    }
    return false;
  }
}

// ---------------------------------------------------------------------------
// stripeDisconnect

/**
 * {bandId, deactivateLink?} → both kinds of connection go. The server can clean
 * up at Stripe only while it holds the key. `strandedEndpoints` names a webhook
 * endpoint it did not remove; an app that removed it itself ignores that.
 */
export async function stripeDisconnectHandler(
  request: CallableRequest,
): Promise<{ ok: true; strandedEndpoints: string[] }> {
  const uid = requireUid(request);
  const data = dataObject(request);
  const bandId = requireBandId(data);
  const deactivateLink = data["deactivateLink"] === true;

  const firestore = db();
  // Same watermark as connect: a revoked session must not tear down (or
  // deactivate the link of) a connection the real owner still relies on.
  await requireFreshSession(firestore, uid, request);
  const existing = await lookupConnection(uid, bandId);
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
