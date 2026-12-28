/// The stripeProxy allowlist — the pure logic (no Firestore, no network, so
/// all of it is unit-testable). Ten named operations, each the server-side
/// twin of a method in the app's StripeRequests
/// (app/lib/data/stripe/stripe_requests.dart), each validating its own
/// inputs; an unknown operation, an unknown field, or a malformed id is
/// rejected here, before the handler ever unseals a key. Nothing here can be
/// bent into "forward this path".
///
/// listEvents is the live feed: a running set polls it, because most keys may
/// not register a webhook. It is as narrow as the feed needs — the event types
/// are fixed on the server, and every payload goes through the same sanitizers
/// as the two lists below.
///
/// listTips and listTaps are the RECONCILIATION pair, and they exist because
/// the webhook is a delivery mechanism, not a guarantee: Stripe can be late,
/// our function can be down, an artist can disable the endpoint in their
/// dashboard. Together they answer "what did this account actually take in
/// since T" over both tip paths — QR checkouts (listTips) and in-person taps
/// (listTaps) — so a missed push degrades to "shown a minute late" instead of
/// "money the artist never sees in the app". A tap is the one that MUST be
/// covered here: unlike a QR tip it appears in no other list, so without
/// listTaps a dropped webhook loses it from History permanently.

import { isCardPresentCharge } from "./stripe-events";
import { isValidPaymentLinkId } from "./stripe-store";
import { scrubText, type Result } from "./validate";

export type ProxyRequest =
  | { op: "checkKey" }
  | { op: "createTipJar"; currency: string; displayName: string; thankYouMessage: string }
  | { op: "updateTipJarDetails"; productId: string; paymentLinkId: string; displayName: string; thankYouMessage: string }
  | { op: "deactivatePaymentLink"; paymentLinkId: string }
  | { op: "createSongLink"; songId: string; title: string; priceMinor: number; currency: string }
  | { op: "updateSongLink"; productId: string; title: string }
  | { op: "deactivateSongLink"; paymentLinkId: string }
  | { op: "listEvents"; endingBefore: string | null; startingAfter: string | null; createdGte: number | null; limit: number }
  | { op: "listTips"; startingAfter: string | null; createdAfterMs: number | null; limit: number }
  | { op: "listTaps"; startingAfter: string | null; createdAfterMs: number | null; limit: number };

export const PROXY_OPS = [
  "checkKey",
  "createTipJar",
  "updateTipJarDetails",
  "deactivatePaymentLink",
  "createSongLink",
  "updateSongLink",
  "deactivateSongLink",
  "listEvents",
  "listTips",
  "listTaps",
] as const;

const err = (error: string): { ok: false; status: number; error: string } => ({ ok: false, status: 422, error });

const PRODUCT_ID = /^prod_[A-Za-z0-9]{1,64}$/;
const SESSION_ID = /^cs_[A-Za-z0-9_]{1,128}$/;
const EVENT_ID = /^evt_[A-Za-z0-9_]{1,128}$/;
const CHARGE_ID = /^ch_[A-Za-z0-9_]{1,128}$/;

/** The shared contract of the two reconciliation lists: an optional cursor
 * (whose id shape differs per list), an optional "only since T" window, and a
 * bounded page size. */
function listParams(
  params: Record<string, unknown>,
  cursorShape: RegExp,
  cursorHint: string,
): Result<{ startingAfter: string | null; createdAfterMs: number | null; limit: number }> {
  const stray = unknownKeys(params, ["startingAfter", "createdAfterMs", "limit"]);
  if (stray !== null) return err(`unknown field "${stray}" in params`);

  let startingAfter: string | null = null;
  if (params["startingAfter"] !== undefined && params["startingAfter"] !== null) {
    if (typeof params["startingAfter"] !== "string" || !cursorShape.test(params["startingAfter"])) {
      return err(`startingAfter must be a ${cursorHint} id`);
    }
    startingAfter = params["startingAfter"];
  }

  // A window, not a cursor: "everything this account took since the set
  // started". Stripe filters on whole seconds, so the handler floors it.
  let createdAfterMs: number | null = null;
  if (params["createdAfterMs"] !== undefined && params["createdAfterMs"] !== null) {
    const raw = params["createdAfterMs"];
    if (typeof raw !== "number" || !Number.isSafeInteger(raw) || raw <= 0) {
      return err("createdAfterMs must be a positive integer of milliseconds");
    }
    createdAfterMs = raw;
  }

  const limit = limitParam(params["limit"], 25);
  if (!limit.ok) return limit;
  return { ok: true, value: { startingAfter, createdAfterMs, limit: limit.value } };
}

function limitParam(raw: unknown, fallback: number): Result<number> {
  if (raw === undefined) return { ok: true, value: fallback };
  if (typeof raw !== "number" || !Number.isSafeInteger(raw) || raw < 1 || raw > 100) {
    return err("limit must be an integer between 1 and 100");
  }
  return { ok: true, value: raw };
}

/** Where the NEXT page starts: the id of the last RAW item Stripe returned.
 * Sanitization may drop every item of a page (a busy QR night is a page of
 * card-NOT-present charges, all filtered), so the client cannot derive this
 * cursor from the sanitized list — with `hasMore: true` and no cursor the
 * reconciliation loop would stall on a page it can never advance past. The
 * id alone is safe to return: it is an object on the caller's own Stripe
 * account, fetched with the caller's own key, and carries no PII. */
export function nextPageCursor(data: unknown): string | null {
  if (!Array.isArray(data) || data.length === 0) return null;
  const last: unknown = data[data.length - 1];
  if (typeof last !== "object" || last === null || Array.isArray(last)) return null;
  const id = (last as Record<string, unknown>)["id"];
  return typeof id === "string" && (SESSION_ID.test(id) || CHARGE_ID.test(id)) ? id : null;
}

const DISPLAY_NAME_MAX = 50;
const THANK_YOU_MAX = 200;

/** Song titles as shown on the Stripe checkout AND on stage with the tip. */
const SONG_TITLE_MAX = 60;

/** Song ids as the app mints them — the map key's value half; tight enough
 * to be a safe metadata value and Firestore field content. */
const SONG_ID = /^[A-Za-z0-9_-]{1,32}$/;

/**
 * A song's fixed price in MINOR units. The ceiling (1,000,000.00 of any
 * currency) is far beyond any real request price; it exists so a typo cannot
 * mint a link no fan could ever pay, and stays a safe integer times 50 votes.
 */
const PRICE_MINOR_MAX = 100_000_000;

/** Scrub + cap, rejecting like the tip form does (a name that does not fit
 * should say so, not be silently shortened on a screen the artist prints). */
function textParam(
  raw: unknown,
  field: string,
  maxCodePoints: number,
  required: boolean,
): Result<string> {
  if (raw === undefined || raw === null) {
    return required ? err(`${field} is required`) : { ok: true, value: "" };
  }
  if (typeof raw !== "string") return err(`${field} must be a string`);
  if (raw.length > maxCodePoints * 8) return err(`${field} is too long`);
  const clean = scrubText(raw);
  if (required && clean.length === 0) return err(`${field} is required`);
  if ([...clean].length > maxCodePoints) return err(`${field} is too long (max ${maxCodePoints} characters)`);
  return { ok: true, value: clean };
}

function unknownKeys(params: Record<string, unknown>, allowed: readonly string[]): string | null {
  for (const key of Object.keys(params)) {
    if (!allowed.includes(key)) return key;
  }
  return null;
}

/** op + params → a typed request, or a rejection. Every operation's whole
 * input contract lives here so the tests can pin it without Firestore. */
export function parseProxyRequest(op: unknown, paramsRaw: unknown): Result<ProxyRequest> {
  if (typeof op !== "string" || !(PROXY_OPS as readonly string[]).includes(op)) {
    return err("unknown operation");
  }
  if (paramsRaw !== undefined && (typeof paramsRaw !== "object" || paramsRaw === null || Array.isArray(paramsRaw))) {
    return err("params must be an object");
  }
  const params = (paramsRaw ?? {}) as Record<string, unknown>;

  switch (op as ProxyRequest["op"]) {
    case "checkKey": {
      const stray = unknownKeys(params, []);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      return { ok: true, value: { op: "checkKey" } };
    }

    case "createTipJar": {
      const stray = unknownKeys(params, ["currency", "displayName", "thankYouMessage"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      const currency = params["currency"];
      if (typeof currency !== "string" || !/^[a-z]{3}$/.test(currency.toLowerCase().trim())) {
        return err("currency must be a 3-letter code");
      }
      const displayName = textParam(params["displayName"], "displayName", DISPLAY_NAME_MAX, true);
      if (!displayName.ok) return displayName;
      const thankYou = textParam(params["thankYouMessage"], "thankYouMessage", THANK_YOU_MAX, true);
      if (!thankYou.ok) return thankYou;
      return {
        ok: true,
        value: {
          op: "createTipJar",
          currency: currency.toLowerCase().trim(),
          displayName: displayName.value,
          thankYouMessage: thankYou.value,
        },
      };
    }

    case "updateTipJarDetails": {
      const stray = unknownKeys(params, ["productId", "paymentLinkId", "displayName", "thankYouMessage"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      const productId = params["productId"];
      if (typeof productId !== "string" || !PRODUCT_ID.test(productId)) return err("productId must be a prod_… id");
      if (!isValidPaymentLinkId(params["paymentLinkId"])) return err("paymentLinkId must be a plink_… id");
      const displayName = textParam(params["displayName"], "displayName", DISPLAY_NAME_MAX, true);
      if (!displayName.ok) return displayName;
      const thankYou = textParam(params["thankYouMessage"], "thankYouMessage", THANK_YOU_MAX, true);
      if (!thankYou.ok) return thankYou;
      return {
        ok: true,
        value: {
          op: "updateTipJarDetails",
          productId,
          paymentLinkId: params["paymentLinkId"] as string,
          displayName: displayName.value,
          thankYouMessage: thankYou.value,
        },
      };
    }

    case "deactivatePaymentLink": {
      const stray = unknownKeys(params, ["paymentLinkId"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      if (!isValidPaymentLinkId(params["paymentLinkId"])) return err("paymentLinkId must be a plink_… id");
      return { ok: true, value: { op: "deactivatePaymentLink", paymentLinkId: params["paymentLinkId"] as string } };
    }

    case "createSongLink": {
      const stray = unknownKeys(params, ["songId", "title", "priceMinor", "currency"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      const songId = params["songId"];
      if (typeof songId !== "string" || !SONG_ID.test(songId)) {
        return err("songId must be 1-32 characters of A-Za-z0-9_-");
      }
      const title = textParam(params["title"], "title", SONG_TITLE_MAX, true);
      if (!title.ok) return title;
      const priceMinor = params["priceMinor"];
      if (
        typeof priceMinor !== "number" || !Number.isSafeInteger(priceMinor) ||
        priceMinor < 1 || priceMinor > PRICE_MINOR_MAX
      ) {
        return err(`priceMinor must be a positive integer of minor units (max ${PRICE_MINOR_MAX})`);
      }
      const currency = params["currency"];
      if (typeof currency !== "string" || !/^[a-z]{3}$/.test(currency.toLowerCase().trim())) {
        return err("currency must be a 3-letter code");
      }
      return {
        ok: true,
        value: {
          op: "createSongLink",
          songId,
          title: title.value,
          priceMinor,
          currency: currency.toLowerCase().trim(),
        },
      };
    }

    case "updateSongLink": {
      // Title only: a price change is deactivate + create on the app side,
      // because Stripe prices are immutable once a link points at them.
      const stray = unknownKeys(params, ["productId", "title"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      const productId = params["productId"];
      if (typeof productId !== "string" || !PRODUCT_ID.test(productId)) return err("productId must be a prod_… id");
      const title = textParam(params["title"], "title", SONG_TITLE_MAX, true);
      if (!title.ok) return title;
      return { ok: true, value: { op: "updateSongLink", productId, title: title.value } };
    }

    case "deactivateSongLink": {
      const stray = unknownKeys(params, ["paymentLinkId"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      if (!isValidPaymentLinkId(params["paymentLinkId"])) return err("paymentLinkId must be a plink_… id");
      return { ok: true, value: { op: "deactivateSongLink", paymentLinkId: params["paymentLinkId"] as string } };
    }

    case "listEvents": {
      const stray = unknownKeys(params, ["endingBefore", "startingAfter", "createdGte", "limit"]);
      if (stray !== null) return err(`unknown field "${stray}" in params`);
      const endingBefore = params["endingBefore"] ?? null;
      if (endingBefore !== null && (typeof endingBefore !== "string" || !EVENT_ID.test(endingBefore))) {
        return err("endingBefore must be an evt_… id");
      }
      const startingAfter = params["startingAfter"] ?? null;
      if (startingAfter !== null && (typeof startingAfter !== "string" || !EVENT_ID.test(startingAfter))) {
        return err("startingAfter must be an evt_… id");
      }
      // Whole seconds, Stripe's own unit — the poller already speaks it.
      const createdGte = params["createdGte"] ?? null;
      if (createdGte !== null && (typeof createdGte !== "number" || !Number.isSafeInteger(createdGte) || createdGte <= 0)) {
        return err("createdGte must be a positive integer of seconds");
      }
      const limit = limitParam(params["limit"], 100);
      if (!limit.ok) return limit;
      return { ok: true, value: { op: "listEvents", endingBefore, startingAfter, createdGte, limit: limit.value } };
    }

    case "listTips": {
      const list = listParams(params, SESSION_ID, "cs_…");
      if (!list.ok) return list;
      return { ok: true, value: { op: "listTips", ...list.value } };
    }

    case "listTaps": {
      const list = listParams(params, CHARGE_ID, "ch_…");
      if (!list.ok) return list;
      return { ok: true, value: { op: "listTaps", ...list.value } };
    }
  }
}

// ---------------------------------------------------------------------------
// listTips sanitization. The client gets exactly the fields its
// Tip.fromCheckoutSession reads, in Stripe's own shapes, and nothing else
// (no emails, no addresses, no payment-method detail Stripe may add later).

export function sanitizeCheckoutSession(item: unknown): Record<string, unknown> | null {
  if (typeof item !== "object" || item === null || Array.isArray(item)) return null;
  const session = item as Record<string, unknown>;
  if (typeof session["id"] !== "string") return null;
  // The app skips unpaid sessions; skipping them here keeps them off the
  // wire entirely.
  if (session["payment_status"] !== "paid") return null;

  const customFields: unknown[] = [];
  if (Array.isArray(session["custom_fields"])) {
    for (const field of session["custom_fields"]) {
      if (typeof field !== "object" || field === null) continue;
      const f = field as Record<string, unknown>;
      if (f["key"] !== "nickname" && f["key"] !== "message") continue;
      const text = f["text"];
      const value =
        typeof text === "object" && text !== null && typeof (text as Record<string, unknown>)["value"] === "string"
          ? (text as Record<string, unknown>)["value"]
          : null;
      customFields.push({ key: f["key"], text: { value } });
    }
  }

  const paymentIntent = session["payment_intent"];
  const paymentIntentId =
    typeof paymentIntent === "string"
      ? paymentIntent
      : typeof paymentIntent === "object" && paymentIntent !== null && typeof (paymentIntent as Record<string, unknown>)["id"] === "string"
        ? (paymentIntent as Record<string, unknown>)["id"]
        : null;

  // Expanded by the request; pare the link to its id + the managed_by flag
  // that Tip.viaService reads.
  const link = session["payment_link"];
  let paymentLink: unknown = null;
  if (typeof link === "string") {
    paymentLink = link;
  } else if (typeof link === "object" && link !== null) {
    const l = link as Record<string, unknown>;
    const metadata = typeof l["metadata"] === "object" && l["metadata"] !== null ? (l["metadata"] as Record<string, unknown>) : {};
    paymentLink = {
      id: typeof l["id"] === "string" ? l["id"] : null,
      metadata: { managed_by: typeof metadata["managed_by"] === "string" ? metadata["managed_by"] : null },
    };
  }

  return {
    id: session["id"],
    amount_total: typeof session["amount_total"] === "number" ? session["amount_total"] : 0,
    currency: typeof session["currency"] === "string" ? session["currency"] : null,
    created: typeof session["created"] === "number" ? session["created"] : 0,
    livemode: session["livemode"] === true,
    payment_status: "paid",
    payment_intent: paymentIntentId,
    payment_link: paymentLink,
    custom_fields: customFields,
    // Always null, key kept: app builds in the field parse this shape and put
    // the name on stage when the nickname is blank, and it is the payer's
    // legal name.
    customer_details: { name: null },
  };
}

/**
 * listEvents sanitization. EVERY event keeps its place, id and type, because
 * the poller's cursor is the newest raw id; dropping one would stall it. What
 * the event is about travels only when it is a tip-shaped payment, reduced by
 * the sanitizers of the two lists; otherwise `object` is empty, which the
 * app's own filter (tip_source.dart `_tipOf`) reads as "not a tip".
 */
export function sanitizeEvent(item: unknown): Record<string, unknown> | null {
  if (typeof item !== "object" || item === null || Array.isArray(item)) return null;
  const event = item as Record<string, unknown>;
  if (typeof event["id"] !== "string" || typeof event["type"] !== "string") return null;
  const data = event["data"];
  const object = typeof data === "object" && data !== null ? (data as Record<string, unknown>)["object"] : null;
  const sanitized = event["type"].startsWith("checkout.session.")
    ? sanitizeCheckoutSession(object)
    : sanitizeCardPresentCharge(object);
  return {
    id: event["id"],
    type: event["type"],
    created: typeof event["created"] === "number" ? event["created"] : 0,
    object: sanitized ?? {},
  };
}

/**
 * listTaps sanitization. A charge object carries far more of the payer than a
 * tip ever needs — above all `billing_details.name`, the CARDHOLDER read off
 * the chip. A tap is anonymous on stage (Tip.fromCardPresentCharge builds it
 * nameless on purpose), so that name must not travel: it is dropped here, on
 * the server, and never reaches a device. Same for receipt emails, the
 * outcome/risk block, and the card fingerprint.
 *
 * Non-tap charges (the card-NOT-present charge behind every QR checkout, and
 * whatever other business runs through this account) return null and stay off
 * the wire — the same filter the webhook applies, for the same reason.
 */
export function sanitizeCardPresentCharge(item: unknown): Record<string, unknown> | null {
  if (typeof item !== "object" || item === null || Array.isArray(item)) return null;
  const charge = item as Record<string, unknown>;
  if (typeof charge["id"] !== "string") return null;
  if (!isCardPresentCharge(charge)) return null;

  const intent = charge["payment_intent"];
  const paymentIntentId =
    typeof intent === "string"
      ? intent
      : typeof intent === "object" && intent !== null && typeof (intent as Record<string, unknown>)["id"] === "string"
        ? (intent as Record<string, unknown>)["id"]
        : null;

  return {
    id: charge["id"],
    amount: typeof charge["amount"] === "number" ? charge["amount"] : 0,
    currency: typeof charge["currency"] === "string" ? charge["currency"] : null,
    created: typeof charge["created"] === "number" ? charge["created"] : 0,
    livemode: charge["livemode"] === true,
    status: "succeeded",
    paid: true,
    payment_intent: paymentIntentId,
    // The discriminator the app re-checks, and nothing else from the block.
    payment_method_details: { type: "card_present" },
  };
}
