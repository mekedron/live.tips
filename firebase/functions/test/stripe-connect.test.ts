/// The reconnect carry-over of stripeConnect, driven through the real handler
/// over an in-memory Firestore stand-in and a two-account fake Stripe.
///
/// The failure this pins down (issue #8): an artist reconnects a band with a
/// key from a DIFFERENT Stripe account, and the connection silently keeps the
/// old account's paymentLinkId. Every checkout.session.* event from the new
/// account then fails the payment_link filter (stripe-events.ts), the webhook
/// answers 200 and forgets, and QR tips evaporate until a new jar happens to
/// be created. The fix carries the link over only when the incoming key can
/// actually see it — Stripe 404s a link on any other account.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { openSecret, sealSecret } from "../src/stripe-crypto";
import type { StripeConnectionDoc } from "../src/stripe-store";
import { docs, resetDocs } from "./fake-firestore";

// ---------------------------------------------------------------------------
// Module mocks, collect-token.test.ts style: ./store's Admin SDK, KMS and the
// session watermark are replaced by in-memory stand-ins. Values the handler
// under test never touches are absent on purpose (a call would fail loudly).

vi.mock("../src/store", async () => {
  const { fakeDb } = await import("./fake-firestore");
  return { db: () => fakeDb, bumpQuota: async () => true };
});

vi.mock("../src/devices", () => ({
  requireFreshSession: async () => {},
}));

/** A KeyWrapper whose "KMS" is the identity function — the envelope logic
 * around it is real (stripe-crypto.test.ts covers it), only the wrap is not.
 * `beforeWrap` is where a test stands in for KMS: down, or slow enough to hold
 * two connects inside the lookup→commit gap at once (the race of #19(c)). */
const { testWrapper, kms } = vi.hoisted(() => {
  const kms: { beforeWrap: (() => Promise<void>) | null } = { beforeWrap: null };
  return {
    kms,
    testWrapper: {
      kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
      wrap: async (dek: Buffer) => {
        const copy = Buffer.from(dek);
        await kms.beforeWrap?.();
        return copy;
      },
      unwrap: async (wrapped: Buffer) => Buffer.from(wrapped),
    },
  };
});

vi.mock("../src/kms", () => ({
  kmsKeyWrapper: () => testWrapper,
}));

vi.mock("firebase-functions/params", () => ({
  defineString: (_name: string, opts?: { default?: string }) => ({ value: () => opts?.default ?? "" }),
  defineSecret: (_name: string) => ({ value: () => "" }), // params.ts, unused here
}));

import { stripeConnectHandler } from "../src/stripe-connect";

// ---------------------------------------------------------------------------
// The fake Stripe: TWO accounts behind one fetch, told apart by the bearer
// key. OLD_LINK lives on account A — account B's answer to it is the same
// 404 the real Stripe gives for a link on any other account.

// Invented keys, assembled rather than written out (see stripe-api.test.ts).
const rk = (tag: string) => `rk_test_51${tag}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const KEY_A_OLD = rk("AccountAold");
const KEY_A_FRESH = rk("AccountAfresh");
const KEY_B = rk("AccountBnew");

const OLD_LINK = "plink_1OldTipJarLink";

/** Set true to make GET payment_links/{id} answer 500 — Stripe down. */
let linkLookupDown = false;
/** Every request the handler made, as "METHOD path". */
let stripeRequests: string[] = [];
/** What Stripe answers to POST webhook_endpoints: granted, or the 403 a key
 * from the app's own create-key form gets. */
let webhooksPermitted = true;

function barrier(size: number): () => Promise<void> {
  let arrived = 0;
  let release!: () => void;
  const open = new Promise<void>((resolve) => { release = resolve; });
  return async () => {
    if (++arrived === size) release();
    await open;
  };
}

function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status });
}

const fakeStripeFetch = (async (url: RequestInfo | URL, init?: RequestInit) => {
  const method = init?.method ?? "GET";
  const path = String(url).replace("https://api.stripe.com/v1/", "").split("?")[0]!;
  stripeRequests.push(`${method} ${path}`);
  const account = (init?.headers as Record<string, string>)["Authorization"] === `Bearer ${KEY_B}` ? "B" : "A";

  if (method === "GET" && path === `payment_links/${OLD_LINK}`) {
    if (linkLookupDown) return json(500, { error: { message: "server error", type: "api_error" } });
    if (account === "A") return json(200, { id: OLD_LINK, object: "payment_link", active: true });
    return json(404, {
      error: { message: `No such payment link: '${OLD_LINK}'`, code: "resource_missing", type: "invalid_request_error" },
    });
  }
  // The five key probes are plain list GETs; both accounts grant them all.
  if (method === "GET") return json(200, { object: "list", data: [] });
  if (method === "POST" && path === "webhook_endpoints") {
    if (!webhooksPermitted) {
      return json(403, { error: { message: "The provided key does not have the required permissions", type: "invalid_request_error" } });
    }
    return json(200, { id: `we_new_${account}`, object: "webhook_endpoint", secret: `whsec_new_${account}` });
  }
  if (method === "DELETE") return json(200, { deleted: true });
  return json(400, { error: { message: `unexpected ${method} ${path}` } });
}) as typeof fetch;

// ---------------------------------------------------------------------------

const UID = "uid_artist";
const AUTH = { uid: UID, token: { firebase: { sign_in_provider: "google.com" } } };
const BAND = "acc_m3k9zq1a2b3c";
const OLD_CONN = "c".repeat(22); // valid jarId shape (lowercase base36)

async function seedConnection() {
  const doc: StripeConnectionDoc = {
    uid: UID,
    bandId: BAND,
    key: await sealSecret(KEY_A_OLD, testWrapper),
    livemode: false,
    webhookEndpointId: "we_old_A",
    webhookSecret: await sealSecret("whsec_old_A", testWrapper),
    paymentLinkId: OLD_LINK,
    createdAtMs: Date.now() - 60_000,
  };
  docs.set(`stripeConnections/${OLD_CONN}`, doc as unknown as Record<string, unknown>);
  docs.set(`users/${UID}/private/stripe`, { connections: { [BAND]: OLD_CONN } });
}

const BAND_PATH = `users/${UID}/bands/${BAND}`;

function connectRequest(key: string): never {
  // CallableRequest is structurally typed; only what the handler reads.
  return { auth: AUTH, data: { bandId: BAND, key } } as never;
}

/** The connection the pointer names after the connect — the doc that will
 * answer for every future webhook event. */
function currentConnection(): StripeConnectionDoc {
  const pointer = docs.get(`users/${UID}/private/stripe`)!;
  const connectionId = (pointer["connections"] as Record<string, string>)[BAND]!;
  return docs.get(`stripeConnections/${connectionId}`) as unknown as StripeConnectionDoc;
}

beforeEach(() => {
  resetDocs();
  docs.set(BAND_PATH, { name: "The Midnight Foxes" });
  stripeRequests = [];
  linkLookupDown = false;
  webhooksPermitted = true;
  kms.beforeWrap = null;
  vi.stubGlobal("fetch", fakeStripeFetch);
});

afterEach(() => {
  vi.unstubAllGlobals();
});

describe("stripeConnect: the reconnect carry-over", () => {
  it("SAME account, fresh key: the jar's payment link is kept — no churn", async () => {
    await seedConnection();

    const result = await stripeConnectHandler(connectRequest(KEY_A_FRESH));

    expect(result.ok).toBe(true);
    const doc = currentConnection();
    expect(doc.paymentLinkId).toBe(OLD_LINK);
    // The replacement itself still happened: new endpoint, old doc gone.
    expect(doc.webhookEndpointId).toBe("we_new_A");
    expect(docs.has(`stripeConnections/${OLD_CONN}`)).toBe(false);
  });

  it("DIFFERENT account: the old link is NOT carried over — tips must not silently evaporate", async () => {
    await seedConnection();

    const result = await stripeConnectHandler(connectRequest(KEY_B));

    expect(result.ok).toBe(true);
    const doc = currentConnection();
    // Null forces jar re-creation, exactly like a first connect; the one
    // forbidden outcome is a stored plink the new key cannot see.
    expect(doc.paymentLinkId).toBeNull();
    // The webhook wiring is the NEW account's throughout: its endpoint, its
    // signing secret — nothing of account A's survives on the connection.
    expect(doc.webhookEndpointId).toBe("we_new_B");
    expect(docs.has(`stripeConnections/${OLD_CONN}`)).toBe(false);
  });

  it("an explicitly passed paymentLinkId still short-circuits the check (pre-existing jar)", async () => {
    await seedConnection();

    const request = { auth: AUTH, data: { bandId: BAND, key: KEY_A_FRESH, paymentLinkId: "plink_1HandedInLink" } } as never;
    const result = await stripeConnectHandler(request);

    expect(result.ok).toBe(true);
    expect(currentConnection().paymentLinkId).toBe("plink_1HandedInLink");
    // No lookup was needed: the caller vouched for this link with this key.
    expect(stripeRequests).not.toContain(`GET payment_links/${OLD_LINK}`);
  });

  it("Stripe trouble during the check fails the connect loudly — never a guess", async () => {
    await seedConnection();
    linkLookupDown = true;

    await expect(stripeConnectHandler(connectRequest(KEY_A_FRESH))).rejects.toThrow(/unavailable|Stripe/);

    // Nothing was replaced and nothing was registered: the old connection
    // still answers, and no endpoint was stranded on the artist's account.
    expect(docs.get(`users/${UID}/private/stripe`)!["connections"]).toEqual({ [BAND]: OLD_CONN });
    expect(docs.has(`stripeConnections/${OLD_CONN}`)).toBe(true);
    expect(stripeRequests).not.toContain("POST webhook_endpoints");
  });

  it("a first connect (nothing stored) starts with a null link, untouched by the guard", async () => {
    const result = await stripeConnectHandler(connectRequest(KEY_B));

    expect(result.ok).toBe(true);
    expect(currentConnection().paymentLinkId).toBeNull();
    expect(stripeRequests.filter((r) => r.startsWith("GET payment_links/"))).toEqual([]);
  });
});

// The mode of a connection is that of its key, for the app that asked and for
// every device that reads the band.
describe("stripeConnect: live and test mode", () => {
  // Assembled like the others: no literal in the shape of a real key.
  const live = ["rk", "live", KEY_B.slice("rk_test_".length)].join("_");

  it.each([[live, true], [KEY_B, false]])("a key's mode is stored and answered (%#)", async (key, livemode) => {
    const result = await stripeConnectHandler(connectRequest(key));

    expect(result.livemode).toBe(livemode);
    expect(currentConnection().livemode).toBe(livemode);
    expect(docs.get(BAND_PATH)!["stripeConnection"]).toMatchObject({ livemode });
  });
});

// ---------------------------------------------------------------------------
// Issue #19(c): the lookup→commit race. The lookup happens BEFORE the Stripe
// round-trips, so two connects for one band can both be holding the same
// `existing` when they reach the commit. Before the fix both wrote a connection
// doc and the pointer merge picked a winner at random — the loser's doc (a
// sealed key AND a live webhook endpoint on the artist's Stripe account) was
// orphaned forever: nothing follows anything but the pointer, and no sweep
// touches stripeConnections. The barrier below holds both calls inside exactly
// that gap.

/** Every connection doc currently stored — an orphan is one nobody points at. */
function connectionIds(): string[] {
  return [...docs.keys()]
    .filter((path) => path.startsWith("stripeConnections/"))
    .map((path) => path.slice("stripeConnections/".length));
}

describe("stripeConnect: two connects for one band cannot both commit", () => {
  it("a first connect racing itself leaves ONE connection and no orphan", async () => {
    kms.beforeWrap = barrier(2);

    const results = await Promise.allSettled([
      stripeConnectHandler(connectRequest(KEY_A_FRESH)),
      stripeConnectHandler(connectRequest(KEY_A_FRESH)),
    ]);

    // Only the winner ever touches the artist's Stripe account.
    expect(stripeRequests.filter((r) => r === "POST webhook_endpoints")).toHaveLength(1);
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
    const loser = results.find((r) => r.status === "rejected") as PromiseRejectedResult;
    expect(loser.reason).toMatchObject({ code: "aborted" });

    // The loser left nothing behind.
    expect(connectionIds()).toHaveLength(1);
    const pointer = docs.get(`users/${UID}/private/stripe`)!["connections"] as Record<string, string>;
    expect(pointer[BAND]).toBe(connectionIds()[0]);
  });

  it("a reconnect racing itself replaces exactly once", async () => {
    await seedConnection();
    kms.beforeWrap = barrier(2);

    const results = await Promise.allSettled([
      stripeConnectHandler(connectRequest(KEY_A_FRESH)),
      stripeConnectHandler(connectRequest(KEY_A_FRESH)),
    ]);

    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
    // The old connection is gone (the winner replaced it), the loser's is
    // never created — one band, one connection, whatever the interleaving.
    expect(connectionIds()).toHaveLength(1);
    expect(connectionIds()[0]).not.toBe(OLD_CONN);
    const doc = currentConnection();
    expect(doc.webhookEndpointId).toBe("we_new_A");
    expect(doc.paymentLinkId).toBe(OLD_LINK);
  });
});

// ---------------------------------------------------------------------------
// Custody without a webhook: the key the app's own form creates.

describe("stripeConnect: sealing comes first, the webhook is an extra", () => {
  it("accepts a key that may not manage webhooks, and says so", async () => {
    webhooksPermitted = false;

    const result = await stripeConnectHandler(connectRequest(KEY_A_FRESH));

    expect(result).toMatchObject({ ok: true, webhook: false });
    const doc = currentConnection();
    expect(doc.webhookEndpointId).toBeNull();
    expect(doc.webhookSecret).toBeNull();
    expect(await openSecret(doc.key, testWrapper)).toBe(KEY_A_FRESH);
  });

  it("a KMS outage is found before anything is stored or registered", async () => {
    await seedConnection();
    kms.beforeWrap = async () => { throw new Error("KMS unavailable"); };

    await expect(stripeConnectHandler(connectRequest(KEY_A_FRESH))).rejects.toMatchObject({ code: "internal" });

    expect(connectionIds()).toEqual([OLD_CONN]);
    expect(stripeRequests.filter((r) => !r.startsWith("GET "))).toEqual([]);
  });

  it("clears any plaintext and puts a secret-free status on the band doc", async () => {
    docs.set(`${BAND_PATH}/secrets/v1`, { stripeKey: KEY_A_OLD, stripeKeyDeletedAtMs: 5, relaySecret: "keep-me" });

    await stripeConnectHandler(connectRequest(KEY_A_FRESH));

    const secrets = docs.get(`${BAND_PATH}/secrets/v1`)!;
    expect(secrets).toEqual({ relaySecret: "keep-me", updatedAtMs: expect.any(Number) });
    const band = docs.get(BAND_PATH)!;
    expect(band).toMatchObject({
      name: "The Midnight Foxes",
      stripeConnection: { livemode: false, keyHint: `rk_test_…${KEY_A_FRESH.slice(-4)}` },
    });
    // No document anywhere holds the key, old or new.
    const dump = JSON.stringify([...docs]);
    expect(dump).not.toContain(KEY_A_OLD);
    expect(dump).not.toContain(KEY_A_FRESH);
  });

  it("retires the replaced jar's link only when asked, and never the one in use", async () => {
    await seedConnection();
    const data = { bandId: BAND, key: KEY_B, paymentLinkId: "plink_1New", retirePreviousLink: true };
    await stripeConnectHandler({ auth: AUTH, data } as never);
    expect(stripeRequests).toContain(`POST payment_links/${OLD_LINK}`);

    stripeRequests = [];
    await stripeConnectHandler({ auth: AUTH, data } as never);
    expect(stripeRequests).not.toContain("POST payment_links/plink_1New");
  });

  it("refuses a band the account does not have", async () => {
    docs.delete(BAND_PATH);
    await expect(stripeConnectHandler(connectRequest(KEY_A_FRESH))).rejects.toMatchObject({
      code: "failed-precondition", details: { reason: "no-band" },
    });
    expect(connectionIds()).toEqual([]);
  });
});
