/// Card tips without the Stripe key: the server's half of a connection whose
/// key lives on the artist's devices. The app talks to Stripe; the server hands
/// out a webhook address, keeps the signing secret (sealed, stripe-crypto.ts)
/// and stores the tips.
///
///   stripeHookReserve    an address for this band's next webhook endpoint
///   stripeHookActivate   the endpoint is registered: switch the band to it
///   stripeLinksSync      a new tip page or song link, before a fan sees it
///   stripeCatchUp        tips the device read from Stripe itself
///   stripeWebhookAddress what the artist has to look for at Stripe
///
/// None of them takes a key, and an unknown field is refused, so that a key
/// sent by mistake fails loudly instead of travelling unnoticed.
///
/// Every refusal carries `details.reason` for the app: guest, no-band,
/// not-connected, reservation-gone, replaced, song-link-cap, and in the
/// emulator live-webhook-base.

import { FieldValue, Timestamp, type Firestore } from "firebase-admin/firestore";
import { defineString } from "firebase-functions/params";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { newJarId } from "./auth";
import { requireFreshSession } from "./devices";
import { dataObject, requireUid } from "./jars";
import { kmsKeyWrapper } from "./kms";
import { isAnonymousProvider } from "./linkcodes";
import { bumpQuota, db } from "./store";
import { sealVerified, type Envelope } from "./stripe-crypto";
import { lookupConnection, type ConnectionLookup } from "./stripe-disconnect";
import {
  mapCatchUpTip,
  parseActivate,
  parseBandOnly,
  parseCatchUp,
  parseLinksSync,
  type ActivateInput,
  type Parsed,
} from "./stripe-hook-input";
import { buildLedger, isLedgerBuilt, storeStripeTip, type StoreResult } from "./stripe-ledger";
import {
  MAX_PAST_PAYMENT_LINKS,
  MAX_REQUEST_LINKS,
  PENDING_CONNECTION_TTL_MS,
  STRIPE_CATCH_UPS_PER_UID_PER_HOUR,
  STRIPE_HOOKS_PER_UID_PER_HOUR,
  STRIPE_LINK_SYNCS_PER_UID_PER_HOUR,
  bandRef,
  bandSecretsRef,
  isDeviceHeld,
  runTransactionWithRetry,
  stripeConnectionRef,
  stripePointerRef,
  type RequestLinkEntry,
  type StripeConnectionDoc,
  type StripeConnectionStatus,
  type StripePointerDoc,
} from "./stripe-store";

/**
 * Where the artist's Stripe account will POST events: the Hosting rewrite in
 * front of the stripeWebhook function. A string param so emulators/staging
 * can point endpoints somewhere reachable.
 */
export const STRIPE_WEBHOOK_BASE = defineString("STRIPE_WEBHOOK_BASE", {
  default: "https://tip.live.tips/stripe/webhook",
});

/** Where one connection's events land: base + the 128-bit connectionId. */
export function webhookUrlFor(base: string, connectionId: string): string {
  return `${base.replace(/\/+$/, "")}/${connectionId}`;
}

/** How long one call works on the ledger before it answers. */
const LEDGER_BUDGET_MS = 20_000;

function valueOf<T>(parsed: Parsed<T>): T {
  if (!parsed.ok) throw new HttpsError("invalid-argument", parsed.error);
  return parsed.value;
}

const refuse = (code: "failed-precondition" | "aborted", reason: string, message: string): HttpsError =>
  new HttpsError(code, message, { reason });

/** Signed in, not a guest, not revoked, and within [quota] calls an hour. A
 * guest gets no webhook: nobody could come back to remove it at Stripe. */
async function admit(request: CallableRequest, firestore: Firestore, bucket: string, quota: number): Promise<string> {
  const uid = requireUid(request);
  if (isAnonymousProvider(request.auth?.token?.firebase?.sign_in_provider)) {
    throw refuse("failed-precondition", "guest", "a guest has no webhook; link a permanent sign-in method first");
  }
  await requireFreshSession(firestore, uid, request);
  const hour = 3_600_000;
  if (!(await bumpQuota(firestore, `${bucket}-${uid}`, Math.floor(Date.now() / hour), quota, 2 * hour))) {
    throw new HttpsError("resource-exhausted", "too many requests, try later");
  }
  return uid;
}

async function requireActive(uid: string, bandId: string): Promise<ConnectionLookup> {
  const connection = await lookupConnection(uid, bandId);
  if (connection === null || !isDeviceHeld(connection.doc)) {
    throw refuse("failed-precondition", "not-connected", "this band has no webhook connection");
  }
  return connection;
}

// ---------------------------------------------------------------------------
// stripeHookReserve

export interface ReserveAnswer {
  /** Names the reservation in stripeHookActivate. Valid for 15 minutes. */
  connectionId: string;
  /** Where Stripe has to report to. */
  url: string;
  /** The band's connection now, whichever kind; goes back into the activation. */
  replaces: string | null;
  /** The same connection, when it is a webhook one. An app that lost the answer
   * to its activation finds its own connection here, and what to clean up. */
  active: { connectionId: string; endpointId: string | null; replacedEndpointId: string | null } | null;
}

export async function stripeHookReserveHandler(request: CallableRequest): Promise<ReserveAnswer> {
  const firestore = db();
  const uid = await admit(request, firestore, "stripe-hooks", STRIPE_HOOKS_PER_UID_PER_HOUR);
  const { bandId } = valueOf(parseBandOnly(dataObject(request)));
  if (!(await bandRef(firestore, uid, bandId).get()).exists) throw noBand();
  const webhookBase = reachableWebhookBase();

  const existing = await lookupConnection(uid, bandId);
  const connectionId = newJarId();
  const now = Date.now();
  const doc: StripeConnectionDoc = {
    uid,
    bandId,
    state: "pending",
    livemode: false,
    // null, not absent: the webhook answers 404 to a connection without a
    // secret, and Stripe tries again after the activation.
    webhookEndpointId: null,
    webhookSecret: null,
    paymentLinkId: null,
    createdAtMs: now,
    pendingExpiresAt: Timestamp.fromMillis(now + PENDING_CONNECTION_TTL_MS),
  };
  await stripeConnectionRef(firestore, connectionId).create(doc);
  return {
    connectionId,
    url: webhookUrlFor(webhookBase, connectionId),
    replaces: existing?.connectionId ?? null,
    active: existing !== null && isDeviceHeld(existing.doc)
      ? {
        connectionId: existing.connectionId,
        endpointId: existing.doc.webhookEndpointId,
        replacedEndpointId: existing.doc.replacedEndpointId ?? null,
      }
      : null,
  };
}

/** Where Stripe has to report to. Never production from the emulator: the live
 * server does not know a connection made here, and answers 404 to each of its
 * events. `.env` holds the live address, so a missing override ends up here. */
function reachableWebhookBase(): string {
  const base = STRIPE_WEBHOOK_BASE.value();
  if (process.env["FUNCTIONS_EMULATOR"] === "true" && new URL(base).hostname === "tip.live.tips") {
    const message = "the emulator does not hand out the live webhook address: set STRIPE_WEBHOOK_BASE in firebase/functions/.env.local (README, Emulators)";
    // The app shows a text of its own, so the reason has to be in this log.
    console.error(`stripeHookReserve: ${message}`);
    throw refuse("failed-precondition", "live-webhook-base", message);
  }
  return base;
}

const noBand = () => refuse("failed-precondition", "no-band", "no such band in this account");

// ---------------------------------------------------------------------------
// stripeWebhookAddress

/**
 * {bandId} → the webhook the band has at Stripe, or null. Changes nothing. An
 * app asks before it leaves: afterwards nobody knows the webhook any more. The
 * address is what Stripe's own list shows, the id is what its API takes.
 *
 * A function of its own and not a flag on stripeDisconnect: a server that does
 * not know the flag would disconnect.
 */
export async function stripeWebhookAddressHandler(
  request: CallableRequest,
): Promise<{ webhook: { endpointId: string; url: string } | null }> {
  const uid = requireUid(request);
  const { bandId } = valueOf(parseBandOnly(dataObject(request)));
  await requireFreshSession(db(), uid, request);
  const existing = await lookupConnection(uid, bandId);
  const endpointId = existing?.doc.webhookEndpointId ?? null;
  if (existing === null || endpointId === null) return { webhook: null };
  return { webhook: { endpointId, url: webhookUrlFor(STRIPE_WEBHOOK_BASE.value(), existing.connectionId) } };
}

// ---------------------------------------------------------------------------
// stripeHookActivate

export interface ActivateAnswer {
  ok: true;
  connectionId: string;
  /** The endpoint of the connection this one replaced; the app deletes it. */
  replacedEndpointId: string | null;
  /** False: the band's older tips are not all entered yet. The next
   * stripeCatchUp call goes on with it. */
  ledgerBuilt: boolean;
}

export async function stripeHookActivateHandler(request: CallableRequest): Promise<ActivateAnswer> {
  const firestore = db();
  const uid = await admit(request, firestore, "stripe-hooks", STRIPE_HOOKS_PER_UID_PER_HOUR);
  const input = valueOf(parseActivate(dataObject(request)));

  let sealed: Envelope;
  try {
    // Outside the transaction, whose body may run more than once.
    sealed = await sealVerified(input.signingSecret, kmsKeyWrapper());
  } catch (e) {
    console.error("stripeHookActivate: could not seal the signing secret", e instanceof Error ? e.message : "");
    throw new HttpsError("internal", "could not store the connection, nothing was kept");
  }
  const { replacedEndpointId } = await commitActivation(firestore, uid, input, sealed);
  const ledgerBuilt = await tryBuildLedger(firestore, input.connectionId);
  return { ok: true, connectionId: input.connectionId, replacedEndpointId, ledgerBuilt };
}

/** The band is connected whatever happens here, so a failure is no failure of
 * the activation: the next catch-up tries again. */
async function tryBuildLedger(firestore: Firestore, connectionId: string): Promise<boolean> {
  try {
    return await buildLedger(firestore, connectionId, Date.now() + LEDGER_BUDGET_MS);
  } catch (e) {
    console.error("stripe ledger: stopped, the next call goes on", e instanceof Error ? e.message : "");
    return false;
  }
}

/**
 * The switch, all or nothing: the reserved connection becomes the band's, the
 * previous one is deleted (its sealed key with it), and the band says so.
 * Repeating a call that succeeded changes nothing and gives the same answer.
 */
async function commitActivation(
  firestore: Firestore,
  uid: string,
  input: ActivateInput,
  sealed: Envelope,
): Promise<{ replacedEndpointId: string | null }> {
  const { bandId, connectionId } = input;
  const ref = stripeConnectionRef(firestore, connectionId);
  const pointerRef = stripePointerRef(firestore, uid);
  const band = bandRef(firestore, uid, bandId);
  const secrets = bandSecretsRef(firestore, uid, bandId);

  return runTransactionWithRetry(firestore, async (tx) => {
    const reserved = (await tx.get(ref)).data() as StripeConnectionDoc | undefined;
    const pointer = (await tx.get(pointerRef)).data() as StripePointerDoc | undefined;
    const bandExists = (await tx.get(band)).exists;
    const secretsDoc = (await tx.get(secrets)).data();
    const connections = new Map<string, { id: string; doc: StripeConnectionDoc }>();
    for (const [ofBand, id] of Object.entries(pointer?.connections ?? {})) {
      const doc = (await tx.get(stripeConnectionRef(firestore, id))).data() as StripeConnectionDoc | undefined;
      // Read like lookupConnection does: a pointer to nothing is no connection.
      if (doc !== undefined && doc.uid === uid && doc.bandId === ofBand) connections.set(ofBand, { id, doc });
    }

    const now = Date.now();
    const gone = reserved === undefined || reserved.uid !== uid || reserved.bandId !== bandId;
    if (!gone && isDeviceHeld(reserved) && reserved.webhookEndpointId === input.endpointId) {
      return { replacedEndpointId: reserved.replacedEndpointId ?? null };
    }
    if (gone || reserved.state !== "pending" || (reserved.pendingExpiresAt?.toMillis() ?? 0) <= now) {
      throw refuse("failed-precondition", "reservation-gone", "this address is no longer reserved, start again");
    }
    if (!bandExists) throw noBand();
    const previous = connections.get(bandId) ?? null;
    if ((previous?.id ?? null) !== input.replaces) {
      throw refuse("aborted", "replaced", "this band was connected somewhere else just now — try again");
    }

    // The same tip link means the same Stripe account. Then its links go on
    // counting: the band document no longer lists the songs that were removed.
    const kept = previous !== null && previous.doc.paymentLinkId === input.paymentLinkId ? previous.doc : null;
    // The ledger belongs to the band, so it stays valid across connections.
    const ledger = previous !== null && isDeviceHeld(previous.doc) ? previous.doc : null;
    const { tag, retag } = accountTagFor(bandId, input, kept, connections);
    const replacedEndpointId = previous?.doc.webhookEndpointId ?? null;

    const doc: StripeConnectionDoc = {
      uid,
      bandId,
      state: "active",
      livemode: input.livemode,
      webhookEndpointId: input.endpointId,
      webhookSecret: sealed,
      paymentLinkId: input.paymentLinkId,
      requestLinks: mergeLinks(input.requestLinks, kept?.requestLinks ?? {}),
      pastPaymentLinkIds: kept?.pastPaymentLinkIds ?? [],
      // "The band that connected first" must not change with a repair.
      createdAtMs: kept?.createdAtMs ?? now,
      replacedEndpointId,
      accountTag: tag,
      ...(ledger?.ledgerBuiltAtMs !== undefined ? { ledgerBuiltAtMs: ledger.ledgerBuiltAtMs } : {}),
      ...(ledger?.ledgerVersion !== undefined ? { ledgerVersion: ledger.ledgerVersion } : {}),
      ...(ledger?.ledgerCursor !== undefined ? { ledgerCursor: ledger.ledgerCursor } : {}),
    };
    const status: StripeConnectionStatus = {
      livemode: input.livemode,
      keyHint: input.keyHint,
      connectedAtMs: now,
      custody: "device",
      connectionId,
      endpointId: input.endpointId,
    };
    tx.set(ref, doc);
    tx.set(pointerRef, { connections: { [bandId]: connectionId } }, { merge: true });
    if (previous !== null) tx.delete(stripeConnectionRef(firestore, previous.id));
    for (const id of retag) tx.update(stripeConnectionRef(firestore, id), { accountTag: tag });
    // update() replaces the whole status; a merge would keep the verifiedAtMs
    // of the connection before.
    tx.update(band, { stripeConnection: status, updatedAtMs: now });
    // A tombstone left here would make bandSecretsWritten of an earlier release
    // take this connection down, after a revert, at the next write to the doc.
    if (secretsDoc?.["stripeKeyDeletedAtMs"] !== undefined) {
      tx.set(secrets, { stripeKeyDeletedAtMs: FieldValue.delete(), updatedAtMs: now }, { merge: true });
    }
    return { replacedEndpointId };
  });
}

/** One tag for this band and every band the app's key can see. Tags that turn
 * out to mean the same Stripe account become one. */
function accountTagFor(
  bandId: string,
  input: ActivateInput,
  kept: StripeConnectionDoc | null,
  connections: Map<string, { id: string; doc: StripeConnectionDoc }>,
): { tag: string; retag: string[] } {
  const others = [...connections].filter(([other]) => other !== bandId).map(([other, c]) => ({ other, ...c }));
  const named = others.filter((c) => input.sharesAccountWith.includes(c.other));
  const tags = new Set(named.map((c) => c.doc.accountTag).filter((tag) => tag !== undefined));
  if (kept !== null && kept.paymentLinkId !== null && kept.accountTag !== undefined) tags.add(kept.accountTag);
  const tag = [...tags][0] ?? newJarId();
  const retag = others
    .filter((c) => c.doc.accountTag !== tag && (named.includes(c) || tags.has(c.doc.accountTag ?? "")))
    .map((c) => c.id);
  return { tag, retag };
}

/** The band's current links first, then the earlier ones while there is room:
 * the document is read on every delivery and must not grow without bound. */
function mergeLinks(
  current: Record<string, RequestLinkEntry>,
  earlier: Record<string, RequestLinkEntry>,
): Record<string, RequestLinkEntry> {
  const merged = { ...current };
  for (const [id, entry] of Object.entries(earlier)) {
    if (Object.keys(merged).length >= MAX_REQUEST_LINKS) break;
    merged[id] ??= entry;
  }
  return merged;
}

// ---------------------------------------------------------------------------
// stripeLinksSync

/** Adds links, never removes one: a link that was switched off can still settle
 * a payment that began before. A replaced tip page link stays known as well. */
export async function stripeLinksSyncHandler(request: CallableRequest): Promise<{ ok: true }> {
  const firestore = db();
  const uid = await admit(request, firestore, "stripe-links", STRIPE_LINK_SYNCS_PER_UID_PER_HOUR);
  const { bandId, paymentLinkId, requestLinks } = valueOf(parseLinksSync(dataObject(request)));
  const { connectionId } = await requireActive(uid, bandId);
  const ref = stripeConnectionRef(firestore, connectionId);

  await firestore.runTransaction(async (tx) => {
    const doc = (await tx.get(ref)).data() as StripeConnectionDoc | undefined;
    if (doc === undefined) throw refuse("aborted", "replaced", "this band was connected somewhere else just now — try again");
    const links = { ...(doc.requestLinks ?? {}), ...requestLinks };
    if (Object.keys(links).length > MAX_REQUEST_LINKS) {
      throw refuse("failed-precondition", "song-link-cap", `a band can have ${MAX_REQUEST_LINKS} song links, removed ones included`);
    }
    const update: Partial<StripeConnectionDoc> = { requestLinks: links };
    if (paymentLinkId !== null && paymentLinkId !== doc.paymentLinkId) {
      const past = [doc.paymentLinkId, ...(doc.pastPaymentLinkIds ?? [])];
      update.paymentLinkId = paymentLinkId;
      update.pastPaymentLinkIds = past
        .filter((id): id is string => id !== null && id !== paymentLinkId)
        .slice(0, MAX_PAST_PAYMENT_LINKS);
    }
    tx.update(ref, update);
  });
  return { ok: true };
}

// ---------------------------------------------------------------------------
// stripeCatchUp

/**
 * What became of one tip:
 *  stored     saved now
 *  duplicate  it was there already
 *  ignored    not a tip of this band (paid through a link we do not know)
 *  invalid    an amount, currency or time that cannot be right; do not resend
 *  waiting    not saved yet: send it again in the next call
 */
export type CatchUpStatus = Exclude<StoreResult, "gone"> | "ignored" | "invalid";

export interface CatchUpAnswer {
  ok: true;
  ledgerBuilt: boolean;
  /** One for each tip, in the order they were sent. */
  results: { id: string; status: CatchUpStatus }[];
}

export async function stripeCatchUpHandler(request: CallableRequest): Promise<CatchUpAnswer> {
  const firestore = db();
  const uid = await admit(request, firestore, "stripe-catchup", STRIPE_CATCH_UPS_PER_UID_PER_HOUR);
  const { bandId, tips } = valueOf(parseCatchUp(dataObject(request)));
  const connection = await requireActive(uid, bandId);
  const { connectionId } = connection;

  const results = tips.map(({ id }) => ({ id, status: "waiting" as CatchUpStatus }));
  const store = async (liveOnly: boolean) => {
    for (const [i, raw] of tips.entries()) {
      if (results[i]!.status !== "waiting") continue;
      const mapped = mapCatchUpTip(raw, connection.doc);
      if (typeof mapped === "string") {
        results[i]!.status = mapped;
        continue;
      }
      const result = await storeStripeTip(firestore, connectionId, mapped, Date.now(), { liveOnly });
      if (result === "gone") {
        throw refuse("aborted", "replaced", "this band was connected somewhere else just now — try again");
      }
      results[i]!.status = result;
    }
  };

  let ledgerBuilt = isLedgerBuilt(connection.doc);
  if (!ledgerBuilt) {
    // The stage first, then the older tips, then what had to wait for them.
    await store(true);
    ledgerBuilt = await tryBuildLedger(firestore, connectionId);
  }
  if (ledgerBuilt) await store(false);
  return { ok: true, ledgerBuilt, results };
}
