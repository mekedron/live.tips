/// bandSecretsWritten: the migration of plaintext keys, and the guard against
/// tabs still running a build that writes them. What must hold: the plaintext
/// goes only once a sealed copy provably opens; every retry, duplicate and
/// late event converges; and Stripe is never called to migrate a key.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { openSecret, sealSecret } from "../src/stripe-crypto";
import type { StripeConnectionDoc } from "../src/stripe-store";
import { docs, resetDocs } from "./fake-firestore";

const { testWrapper, kms } = vi.hoisted(() => {
  const kms: { wrap: "ok" | "down"; unwrap: "ok" | "denied"; duringWrap: (() => void) | null } =
    { wrap: "ok", unwrap: "ok", duringWrap: null };
  return {
    kms,
    testWrapper: {
      kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
      wrap: async (dek: Buffer) => {
        if (kms.wrap === "down") throw new Error("KMS unavailable");
        kms.duringWrap?.();
        return Buffer.from(dek);
      },
      unwrap: async (wrapped: Buffer) => {
        if (kms.unwrap === "denied") throw new Error("PERMISSION_DENIED");
        return Buffer.from(wrapped);
      },
    },
  };
});
vi.mock("../src/kms", () => ({ kmsKeyWrapper: () => testWrapper }));
vi.mock("../src/store", async () => {
  const { fakeDb } = await import("./fake-firestore");
  return { db: () => fakeDb };
});

import { bandSecretsWrittenHandler, clearConnectionTraces } from "../src/stripe-custody";

// Invented keys, assembled rather than written out (see stripe-api.test.ts).
const rk = (tag: string) => `rk_live_51${tag}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const KEY = rk("First");
const KEY_2 = rk("Second");

const UID = "uid_artist";
const BAND = "acc_m3k9zq1a2b3c";
const BAND_PATH = `users/${UID}/bands/${BAND}`;
const SECRETS = `${BAND_PATH}/secrets/v1`;
const POINTER = `users/${UID}/private/stripe`;

const fetchSpy = vi.fn(async () => new Response(JSON.stringify({ deleted: true }), { status: 200 }));

const fire = (docId = "v1") =>
  bandSecretsWrittenHandler({ params: { uid: UID, bandId: BAND, docId } } as never);

const connectionPaths = () => [...docs.keys()].filter((p) => p.startsWith("stripeConnections/"));
const connection = () => docs.get(connectionPaths()[0]!) as unknown as StripeConnectionDoc;

beforeEach(() => {
  resetDocs();
  Object.assign(kms, { wrap: "ok", unwrap: "ok", duringWrap: null });
  fetchSpy.mockClear();
  vi.stubGlobal("fetch", fetchSpy);
  vi.spyOn(console, "log").mockImplementation(() => {});
  vi.spyOn(console, "error").mockImplementation(() => {});
  docs.set(BAND_PATH, {
    name: "The Midnight Foxes",
    tipJar: { paymentLinkId: "plink_1Jar" },
    bandSettings: { songRequests: { songs: [
      { id: "s1", title: "Renamed", stripe: { paymentLinkId: "plink_1Song", title: "Wonderwall" } },
      { id: "s2", title: "No link" },
    ] } },
  });
  docs.set(SECRETS, { stripeKey: KEY, relaySecret: "keep-me" });
});

describe("a plaintext key", () => {
  it("is sealed, removed, and recognizable afterwards — without calling Stripe", async () => {
    await fire();

    expect(await openSecret(connection().key, testWrapper)).toBe(KEY);
    expect(connection()).toMatchObject({
      uid: UID, bandId: BAND, livemode: true, webhookEndpointId: null, webhookSecret: null,
      paymentLinkId: "plink_1Jar", requestLinks: { plink_1Song: { songId: "s1", title: "Wonderwall" } },
    });
    expect(docs.get(POINTER)).toEqual({
      connections: { [BAND]: connectionPaths()[0]!.slice("stripeConnections/".length) },
    });
    expect(docs.get(SECRETS)).toEqual({ relaySecret: "keep-me", updatedAtMs: expect.any(Number) });
    expect(docs.get(BAND_PATH)!["stripeConnection"]).toEqual({
      livemode: true, keyHint: `rk_live_…${KEY.slice(-4)}`, connectedAtMs: expect.any(Number),
    });
    expect(JSON.stringify([...docs])).not.toContain(KEY);
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it("leaves no tombstone, so a tab mid-set on an old build keeps its own copy", async () => {
    await fire();
    expect(docs.get(SECRETS)).not.toHaveProperty("stripeKeyDeletedAtMs");
  });

  it("our own write and a duplicate delivery change nothing", async () => {
    await fire();
    const before = JSON.stringify([...docs]);
    await fire();
    await fire();
    expect(JSON.stringify([...docs])).toBe(before);
  });

  it.each([
    ["KMS is down", () => { kms.wrap = "down"; }],
    ["KMS seals but will not open", () => { kms.unwrap = "denied"; }],
  ])("stays where it is, and the event retries, when %s", async (_name, breakKms) => {
    breakKms();
    await expect(fire()).rejects.toThrow();
    expect(docs.get(SECRETS)!["stripeKey"]).toBe(KEY);
    expect(connectionPaths()).toEqual([]);

    Object.assign(kms, { wrap: "ok", unwrap: "ok" });
    await fire();
    expect(docs.get(SECRETS)).not.toHaveProperty("stripeKey");
    expect(connectionPaths()).toHaveLength(1);
  });

  it("changed while we were sealing: the newer key is not thrown away", async () => {
    kms.duringWrap = () => {
      kms.duringWrap = null;
      docs.set(SECRETS, { stripeKey: KEY_2 });
    };
    await fire();
    expect(docs.get(SECRETS)!["stripeKey"]).toBe(KEY_2);
    expect(connectionPaths()).toEqual([]);

    await fire(); // the newer write's own event
    expect(await openSecret(connection().key, testWrapper)).toBe(KEY_2);
  });

  it("written back by an old tab replaces the sealed one", async () => {
    await fire();
    docs.set(SECRETS, { ...docs.get(SECRETS), stripeKey: KEY_2 });
    await fire();
    expect(connectionPaths()).toHaveLength(1);
    expect(await openSecret(connection().key, testWrapper)).toBe(KEY_2);
    expect(docs.get(SECRETS)).not.toHaveProperty("stripeKey");
  });

  it("that is not a restricted key is neither sealed nor deleted", async () => {
    docs.set(SECRETS, { stripeKey: `sk_test_51${"X".repeat(24)}` });
    await fire();
    expect(connectionPaths()).toEqual([]);
    expect(docs.get(SECRETS)).toHaveProperty("stripeKey");
  });

  it("never appears in a log line", async () => {
    await fire();
    docs.set(SECRETS, { stripeKey: `sk_test_51${"X".repeat(24)}` });
    await fire();
    const logged = JSON.stringify([vi.mocked(console.log).mock.calls, vi.mocked(console.error).mock.calls]);
    for (const secret of [KEY, "sk_test", UID, BAND]) expect(logged).not.toContain(secret);
  });
});

describe("an old build's disconnect, and a deleted band", () => {
  it("a tombstone takes the sealed key with it", async () => {
    await fire();
    docs.set(SECRETS, { stripeKeyDeletedAtMs: 5 });
    await fire();
    expect(connectionPaths()).toEqual([]);
    expect(docs.get(BAND_PATH)).not.toHaveProperty("stripeConnection");
  });

  it("removing only the key leaves the tip link selling: the band still has its page", async () => {
    await fire();
    for (const secrets of [{ stripeKeyDeletedAtMs: 5 }, undefined]) {
      docs.set(SECRETS, { stripeKey: KEY });
      await fire();
      if (secrets) docs.set(SECRETS, secrets);
      else docs.delete(SECRETS);
      await fire();
      expect(connectionPaths()).toEqual([]);
    }
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it("replacing the key leaves the tip link selling", async () => {
    await fire();
    docs.set(SECRETS, { stripeKey: KEY_2 });
    await fire();
    expect(connectionPaths()).toHaveLength(1);
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it("late traces of an old connection do not strand the newer one", async () => {
    await fire();
    const before = JSON.stringify([...docs]);
    await clearConnectionTraces((await import("./fake-firestore")).fakeDb as never, UID, BAND, "o".repeat(24));
    expect(JSON.stringify([...docs])).toBe(before);
  });

  it("a tombstone event arriving after a reconnect does nothing", async () => {
    docs.set(SECRETS, { stripeKey: KEY_2, stripeKeyDeletedAtMs: 5 });
    await fire();
    await fire();
    expect(connectionPaths()).toHaveLength(1);
  });

  it("a deleted band leaves no sealed key, no endpoint, and no ghost band doc", async () => {
    await fire();
    const path = connectionPaths()[0]!;
    docs.set(path, {
      ...docs.get(path), webhookEndpointId: "we_1", webhookSecret: await sealSecret("whsec_1", testWrapper),
    });
    docs.delete(SECRETS);
    docs.delete(BAND_PATH);

    await fire();

    expect(connectionPaths()).toEqual([]);
    expect(docs.has(BAND_PATH)).toBe(false);
    expect(docs.has(SECRETS)).toBe(false);
    expect(fetchSpy).toHaveBeenCalledWith(
      "https://api.stripe.com/v1/webhook_endpoints/we_1", expect.objectContaining({ method: "DELETE" }),
    );
  });

  it("other docs under secrets/ are not ours to read", async () => {
    await fire("v2");
    expect(connectionPaths()).toEqual([]);
  });
});
