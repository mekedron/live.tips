/// What the four callables of stripe-hook.ts accept. Pure, so the tests can pin
/// the whole contract without Firestore.

import { fanText, MESSAGE_MAX_POINTS, NAME_MAX_POINTS, SONG_TITLE_MAX_POINTS, type MappedTip } from "./stripe-events";
import {
  isValidBandId,
  isValidPaymentLinkId,
  MAX_CATCH_UP_TIPS,
  MAX_REQUEST_LINKS,
  tipLinksOf,
  type RequestLinkEntry,
  type StripeConnectionDoc,
} from "./stripe-store";
import { isValidJarId, scrubText, SONG_ID } from "./validate";

export type Parsed<T> = { ok: true; value: T } | { ok: false; error: string };

type Data = Record<string, unknown>;

const err = (error: string): { ok: false; error: string } => ({ ok: false, error });

function isMap(value: unknown): value is Data {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** The band id, and nothing outside [allowed]. A refused field is named; its
 * value is not, because it may be a key. */
function parseBand(data: Data, allowed: readonly string[]): Parsed<string> {
  const stray = Object.keys(data).find((key) => key !== "bandId" && !allowed.includes(key));
  if (stray !== undefined) return err(`unknown field "${stray}"`);
  if (!isValidBandId(data["bandId"])) return err("bandId is required");
  return { ok: true, value: data["bandId"] };
}

export function parseBandOnly(data: Data): Parsed<{ bandId: string }> {
  const band = parseBand(data, []);
  return band.ok ? { ok: true, value: { bandId: band.value } } : band;
}

/** `{plink_…: {songId, title}}`; absent means none. */
function parseRequestLinks(raw: unknown): Parsed<Record<string, RequestLinkEntry>> {
  if (raw === undefined || raw === null) return { ok: true, value: {} };
  if (!isMap(raw)) return err("requestLinks must be an object");
  const entries = Object.entries(raw);
  if (entries.length > MAX_REQUEST_LINKS) return err(`requestLinks can hold ${MAX_REQUEST_LINKS} links`);
  const links: Record<string, RequestLinkEntry> = {};
  for (const [id, entry] of entries) {
    if (!isValidPaymentLinkId(id)) return err("requestLinks must be keyed by plink_… ids");
    const songId = isMap(entry) ? entry["songId"] : undefined;
    const title = isMap(entry) && typeof entry["title"] === "string" ? scrubText(entry["title"]) : "";
    if (typeof songId !== "string" || !SONG_ID.test(songId)) return err("requestLinks: songId is not valid");
    if (title === "" || [...title].length > SONG_TITLE_MAX_POINTS) return err("requestLinks: title is not valid");
    links[id] = { songId, title };
  }
  return { ok: true, value: links };
}

function parsePaymentLink(raw: unknown): Parsed<string | null> {
  if (raw === undefined || raw === null) return { ok: true, value: null };
  return isValidPaymentLinkId(raw) ? { ok: true, value: raw } : err("paymentLinkId must be a plink_… id or null");
}

export interface ActivateInput {
  bandId: string;
  connectionId: string;
  replaces: string | null;
  endpointId: string;
  signingSecret: string;
  livemode: boolean;
  keyHint: string;
  paymentLinkId: string | null;
  requestLinks: Record<string, RequestLinkEntry>;
  sharesAccountWith: string[];
}

export function parseActivate(data: Data): Parsed<ActivateInput> {
  const band = parseBand(data, [
    "connectionId", "replaces", "endpointId", "signingSecret", "livemode", "keyHint", "paymentLinkId", "requestLinks",
    "sharesAccountWith",
  ]);
  if (!band.ok) return band;
  const { connectionId, replaces, endpointId, signingSecret, livemode, keyHint } = data;
  if (typeof connectionId !== "string" || !isValidJarId(connectionId)) return err("connectionId is not valid");
  // Required even when it is null: leaving it out would mean "I did not look".
  if (replaces !== null && (typeof replaces !== "string" || !isValidJarId(replaces))) {
    return err("replaces must be the connection stripeHookReserve named, or null");
  }
  if (typeof endpointId !== "string" || !/^we_[A-Za-z0-9]{1,64}$/.test(endpointId)) return err("endpointId must be a we_… id");
  if (typeof signingSecret !== "string" || !/^whsec_[A-Za-z0-9+/=]{16,128}$/.test(signingSecret)) {
    return err("signingSecret must be a whsec_… secret");
  }
  if (typeof livemode !== "boolean") return err("livemode must be a boolean");
  // Prefix, dots and the last four characters, exactly. A whole key does not fit it.
  if (typeof keyHint !== "string" || !new RegExp(`^rk_${livemode ? "live" : "test"}_…[A-Za-z0-9]{4}$`).test(keyHint)) {
    return err("keyHint must look like rk_live_…wxyz and match livemode");
  }
  const paymentLinkId = parsePaymentLink(data["paymentLinkId"]);
  if (!paymentLinkId.ok) return paymentLinkId;
  const requestLinks = parseRequestLinks(data["requestLinks"]);
  if (!requestLinks.ok) return requestLinks;
  const shares = data["sharesAccountWith"] ?? [];
  if (!Array.isArray(shares) || shares.length > 100 || !shares.every(isValidBandId)) {
    return err("sharesAccountWith must be a list of band ids");
  }
  return {
    ok: true,
    value: {
      bandId: band.value, connectionId, replaces, endpointId, signingSecret, livemode, keyHint,
      paymentLinkId: paymentLinkId.value, requestLinks: requestLinks.value, sharesAccountWith: shares,
    },
  };
}

export interface LinksSyncInput {
  bandId: string;
  paymentLinkId: string | null;
  requestLinks: Record<string, RequestLinkEntry>;
}

export function parseLinksSync(data: Data): Parsed<LinksSyncInput> {
  const band = parseBand(data, ["paymentLinkId", "requestLinks"]);
  if (!band.ok) return band;
  const paymentLinkId = parsePaymentLink(data["paymentLinkId"]);
  if (!paymentLinkId.ok) return paymentLinkId;
  const requestLinks = parseRequestLinks(data["requestLinks"]);
  if (!requestLinks.ok) return requestLinks;
  return { ok: true, value: { bandId: band.value, paymentLinkId: paymentLinkId.value, requestLinks: requestLinks.value } };
}

/** One tip as the device read it from Stripe; checked by [mapCatchUpTip]. */
export type RawCatchUpTip = Data & { id: string };

const TIP_FIELDS = [
  "id", "paymentLinkId", "amountMinor", "currency", "createdAtMs", "paidAtMs", "name", "message", "livemode",
  "paymentIntentId",
];

export function parseCatchUp(data: Data): Parsed<{ bandId: string; tips: RawCatchUpTip[] }> {
  const band = parseBand(data, ["tips"]);
  if (!band.ok) return band;
  const { tips } = data;
  if (!Array.isArray(tips) || tips.length > MAX_CATCH_UP_TIPS) return err(`tips must be a list of at most ${MAX_CATCH_UP_TIPS}`);
  for (const tip of tips as unknown[]) {
    if (!isMap(tip)) return err("every tip must be an object");
    const stray = Object.keys(tip).find((key) => !TIP_FIELDS.includes(key));
    if (stray !== undefined) return err(`unknown field "${stray}" in a tip`);
    if (typeof tip["id"] !== "string" || !/^(cs|ch)_[A-Za-z0-9_]{1,128}$/.test(tip["id"])) {
      return err("every tip needs its cs_… or ch_… id");
    }
  }
  return { ok: true, value: { bandId: band.value, tips: tips as RawCatchUpTip[] } };
}

const positive = (value: unknown): number | null =>
  typeof value === "number" && Number.isSafeInteger(value) && value > 0 ? value : null;

/**
 * A caught-up tip in the same form the webhook maps an event to, and by the
 * same rule: a checkout counts only through one of the band's own links, a tap
 * (ch_…) has none. "ignored" is somebody else's payment. "invalid" is a value
 * no resend can repair; one such tip must not hold up the rest.
 */
export function mapCatchUpTip(raw: RawCatchUpTip, connection: StripeConnectionDoc): MappedTip | "ignored" | "invalid" {
  const inPerson = raw.id.startsWith("ch_");
  const link = raw["paymentLinkId"];
  let song: RequestLinkEntry | undefined;
  if (!inPerson) {
    if (typeof link !== "string") return "ignored";
    if (!tipLinksOf(connection).includes(link)) {
      song = connection.requestLinks?.[link];
      if (song === undefined) return "ignored";
    }
  }
  const amountMinor = positive(raw["amountMinor"]);
  const createdAtMs = positive(raw["createdAtMs"]);
  const paidAtMs = raw["paidAtMs"] === undefined || raw["paidAtMs"] === null ? createdAtMs : positive(raw["paidAtMs"]);
  const currency = raw["currency"];
  if (amountMinor === null || createdAtMs === null || paidAtMs === null) return "invalid";
  if (typeof currency !== "string" || !/^[a-z]{3}$/i.test(currency) || typeof raw["livemode"] !== "boolean") return "invalid";
  const intent = raw["paymentIntentId"];
  return {
    id: raw.id,
    paidAtMs,
    tip: {
      tsMs: createdAtMs,
      method: "stripe",
      amountMinor,
      currency: currency.toLowerCase(),
      name: inPerson ? "" : fanText(raw["name"], NAME_MAX_POINTS),
      message: inPerson ? "" : fanText(raw["message"], MESSAGE_MAX_POINTS),
      inPerson,
      livemode: raw["livemode"],
      paymentIntentId: typeof intent === "string" && /^pi_[A-Za-z0-9_]{1,128}$/.test(intent) ? intent : null,
      ...(song !== undefined ? { songId: song.songId, songTitle: fanText(song.title, SONG_TITLE_MAX_POINTS) } : {}),
    },
  };
}
