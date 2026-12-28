/// Who may use a stored key, driven through the real handlers. Guests are cloud
/// accounts and may: their connection serves them like anyone else's. Nobody
/// without a session gets anywhere.
///
/// ./devices is NOT mocked here — the real
/// guard (and the real requireFreshSession, over a never-revoked security
/// doc) is exactly what is under test.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { sealSecret } from "../src/stripe-crypto";
import type { StripeConnectionDoc } from "../src/stripe-store";
import { docs, resetDocs } from "./fake-firestore";

// ---------------------------------------------------------------------------
// Module mocks: ./store's Admin SDK and KMS are
// in-memory stand-ins. ./devices stays real (see the header).

vi.mock("../src/store", async () => {
  const { fakeDb } = await import("./fake-firestore");
  return {
    db: () => fakeDb,
    bumpQuota: async () => true,
    // requireFreshSession (real here) consults the security doc; an absent
    // watermark means "never revoked" and the callable proceeds.
    securityRef: () => ({ get: async () => ({ get: () => undefined }) }),
  };
});

/** Identity "KMS": the envelope around it is real, only the wrap is not. */
const { testWrapper } = vi.hoisted(() => ({
  testWrapper: {
    kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
    wrap: async (dek: Buffer) => Buffer.from(dek),
    unwrap: async (wrapped: Buffer) => Buffer.from(wrapped),
  },
}));

vi.mock("../src/kms", () => ({
  kmsKeyWrapper: () => testWrapper,
}));

vi.mock("firebase-functions/params", () => ({
  defineString: (_name: string, opts?: { default?: string }) => ({ value: () => opts?.default ?? "" }),
  defineSecret: (_name: string) => ({ value: () => "" }), // params.ts, unused here
}));

import { stripeConnectHandler, stripeDisconnectHandler } from "../src/stripe-connect";
import { stripeProxyHandler } from "../src/stripe-proxy";

// ---------------------------------------------------------------------------
// A fake Stripe that grants everything — auth is what is under test, so no
// call may fail for Stripe reasons. Requests are recorded to prove the guard
// fired BEFORE anything reached the artist's account.

/** Every request the handlers made, as "METHOD path". */
let stripeRequests: string[] = [];

function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status });
}

const fakeStripeFetch = (async (url: RequestInfo | URL, init?: RequestInit) => {
  const method = init?.method ?? "GET";
  const path = String(url).replace("https://api.stripe.com/v1/", "").split("?")[0]!;
  stripeRequests.push(`${method} ${path}`);
  // The five key probes are plain list GETs; grant them all.
  if (method === "GET") return json(200, { object: "list", data: [] });
  if (method === "DELETE") return json(200, { deleted: true });
  return json(400, { error: { message: `unexpected ${method} ${path}` } });
}) as typeof fetch;

// ---------------------------------------------------------------------------

const UID = "uid_caller";
const BAND = "acc_m3k9zq1a2b3c";
const CONN = "c".repeat(22); // valid jarId shape (lowercase base36)

// Invented key, assembled rather than written out (see stripe-api.test.ts).
const rk = (tag: string) => `rk_test_51${tag}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const KEY = rk("Guard");

/** A callable request with the given provider — only what the handlers read. */
function caller(provider: string, data: Record<string, unknown>): never {
  return {
    auth: {
      uid: UID,
      token: {
        auth_time: Math.floor(Date.now() / 1000),
        firebase: { sign_in_provider: provider },
      },
    },
    data,
  } as never;
}

const anonymous = (data: Record<string, unknown>) => caller("anonymous", data);
const signedIn = (data: Record<string, unknown>) => caller("password", data);

async function seedConnection() {
  const doc: StripeConnectionDoc = {
    uid: UID,
    bandId: BAND,
    key: await sealSecret(KEY, testWrapper),
    livemode: false,
    webhookEndpointId: "we_seeded",
    webhookSecret: await sealSecret("whsec_seeded", testWrapper),
    paymentLinkId: null,
    createdAtMs: Date.now() - 60_000,
  };
  docs.set(`stripeConnections/${CONN}`, doc as unknown as Record<string, unknown>);
  docs.set(`users/${UID}/private/stripe`, { connections: { [BAND]: CONN } });
}

beforeEach(() => {
  resetDocs();
  docs.set(`users/${UID}/bands/${BAND}`, { name: "The Midnight Foxes" });
  stripeRequests = [];
  vi.stubGlobal("fetch", fakeStripeFetch);
});

afterEach(() => {
  vi.unstubAllGlobals();
});

describe("a guest's stored key keeps working", () => {
  it("stripeProxy and stripeDisconnect serve the guest's own connection", async () => {
    await seedConnection();
    expect((await stripeProxyHandler(anonymous({ bandId: BAND, op: "checkKey" })))["allOk"]).toBe(true);
    await stripeDisconnectHandler(anonymous({ bandId: BAND }));
    expect(docs.has(`stripeConnections/${CONN}`)).toBe(false);
  });

  it("nobody at all is refused before Stripe hears of it", async () => {
    const unsigned = { data: { bandId: BAND, key: KEY, op: "checkKey" } } as never;
    for (const handler of [stripeConnectHandler, stripeProxyHandler, stripeDisconnectHandler]) {
      await expect(handler(unsigned)).rejects.toMatchObject({ code: "unauthenticated" });
    }
    expect(stripeRequests).toEqual([]);
  });
});

describe("listEvents: the live feed through the proxy", () => {
  it("asks Stripe for the fixed event types and strips the payer", async () => {
    await seedConnection();
    let asked = "";
    vi.stubGlobal("fetch", (async (url: RequestInfo | URL) => {
      asked = decodeURIComponent(String(url));
      return json(200, {
        has_more: false,
        data: [
          { id: "evt_2", type: "charge.succeeded", created: 20, data: { object: {
            id: "ch_online", status: "succeeded", paid: true, payment_method_details: { type: "card" },
            billing_details: { name: "Private Person", email: "private@example.com" },
          } } },
          { id: "evt_1", type: "checkout.session.completed", created: 10, data: { object: {
            id: "cs_test_1", payment_status: "paid", amount_total: 500, currency: "eur", created: 9,
            payment_link: "plink_1", customer_details: { name: "Ann", email: "private@example.com" },
          } } },
        ],
      });
    }) as typeof fetch);

    const result = await stripeProxyHandler(signedIn({
      bandId: BAND, op: "listEvents", params: { endingBefore: "evt_0", limit: 100 },
    }));

    expect(asked).toContain("types[]=checkout.session.completed");
    expect(asked).toContain("types[]=charge.succeeded");
    expect(asked).toContain("ending_before=evt_0");
    // The newest event keeps its place — it is the poller's next cursor —
    // but says nothing about a payment that is not a tip.
    expect(result["events"]).toMatchObject([
      { id: "evt_2", object: {} },
      { id: "evt_1", object: { id: "cs_test_1", amount_total: 500, payment_link: "plink_1" } },
    ]);
    expect(JSON.stringify(result)).not.toMatch(/private@example|Private Person/);
  });

  it("pages back through a window of time", async () => {
    await seedConnection();
    let asked = "";
    vi.stubGlobal("fetch", (async (url: RequestInfo | URL) => {
      asked = decodeURIComponent(String(url));
      return json(200, { has_more: false, data: [] });
    }) as typeof fetch);

    await stripeProxyHandler(signedIn({
      bandId: BAND, op: "listEvents", params: { startingAfter: "evt_9", createdGte: 1_700_000_000, limit: 100 },
    }));

    expect(asked).toContain("starting_after=evt_9");
    expect(asked).toContain("created[gte]=1700000000");
  });
});

describe("createTipJar: a new tip link through the proxy", () => {
  it.each([true, false])("says the mode Stripe made it in (live: %s)", async (livemode) => {
    await seedConnection();
    vi.stubGlobal("fetch", (async (url: RequestInfo | URL) => {
      const resource = String(url).replace("https://api.stripe.com/v1/", "");
      return json(200, { id: `${resource}_1`, url: "https://buy.stripe.com/x", livemode });
    }) as typeof fetch);

    const jar = await stripeProxyHandler(signedIn({
      bandId: BAND, op: "createTipJar",
      params: { currency: "eur", displayName: "The Midnight Foxes", thankYouMessage: "Thanks" },
    }));

    expect(jar).toMatchObject({ paymentLinkId: "payment_links_1", livemode });
  });
});

describe("a signed-in cloud account still passes every handler", () => {
  it("stripeProxy answers a checkKey probe", async () => {
    await seedConnection();

    const result = await stripeProxyHandler(signedIn({ bandId: BAND, op: "checkKey" }));

    expect(result["allOk"]).toBe(true);
  });

  it("stripeDisconnect removes the connection", async () => {
    await seedConnection();

    const result = await stripeDisconnectHandler(signedIn({ bandId: BAND }));

    expect(result).toEqual({ ok: true, strandedEndpoints: [] });
    expect(docs.has(`stripeConnections/${CONN}`)).toBe(false);
  });
});
