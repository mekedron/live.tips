/// Taking away the connection of a band that has not moved: stripeDisconnect,
/// and the tombstone that the oldest app builds leave instead
/// (bandSecretsWritten). What must hold: the document goes with whatever key is
/// in it, nobody calls Stripe, a key that is still readable is neither used nor
/// touched, and a late event costs nobody a connection. Moved bands are in
/// stripe-hook.test.ts.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

vi.mock("../src/store", async (original) => {
  const { fakeDb } = await import("./fake-firestore");
  return { ...(await original<object>()), db: () => fakeDb };
});

import { bandSecretsWrittenHandler, clearConnectionTraces, stripeDisconnectHandler } from "../src/stripe-disconnect";

const UID = "uid_artist";
const BAND = "acc_m3k9zq1a2b3c";
const BAND_PATH = `users/${UID}/bands/${BAND}`;
const SECRETS = `${BAND_PATH}/secrets/v1`;
const POINTER = `users/${UID}/private/stripe`;
const CONNECTION = `stripeConnections/${"c".repeat(24)}`;

const fetchSpy = vi.fn();
const fire = (docId = "v1") => bandSecretsWrittenHandler({ params: { uid: UID, bandId: BAND, docId } } as never);
const disconnect = (provider = "google.com", authTimeMs = Date.now(), data: object = { bandId: BAND }) => stripeDisconnectHandler({
  auth: { uid: UID, token: { auth_time: authTimeMs / 1000, firebase: { sign_in_provider: provider } } }, data,
} as never);
const all = () => JSON.stringify([...docs]);

beforeEach(() => {
  resetDocs();
  fetchSpy.mockClear();
  vi.stubGlobal("fetch", fetchSpy);
  docs.set(BAND_PATH, { name: "The Midnight Foxes", stripeConnection: { livemode: true, keyHint: "rk_live_…0123", connectedAtMs: 1 } });
  docs.set(SECRETS, { relaySecret: "keep-me" });
  docs.set(POINTER, { connections: { [BAND]: CONNECTION.split("/")[1]!, other: "x".repeat(24) } });
  docs.set(CONNECTION, {
    uid: UID, bandId: BAND, key: { v: 1 }, livemode: true, webhookEndpointId: "we_1", webhookSecret: { v: 1 },
    paymentLinkId: "plink_1", createdAtMs: 1,
  });
});

function expectDisconnected() {
  expect(docs.has(CONNECTION)).toBe(false);
  expect(docs.get(POINTER)).toEqual({ connections: { other: "x".repeat(24) } });
  expect(docs.get(BAND_PATH)).not.toHaveProperty("stripeConnection");
  expect(fetchSpy).not.toHaveBeenCalled();
}

describe("stripeDisconnect", () => {
  it.each(["google.com", "anonymous"])("removes the stored key and names the endpoint that stays (%s)", async (provider) => {
    expect(await disconnect(provider)).toEqual({ ok: true, strandedEndpoints: ["we_1"] });
    expectDisconnected();
    expect(docs.get(SECRETS)).toEqual({ relaySecret: "keep-me", stripeKeyDeletedAtMs: expect.any(Number), updatedAtMs: expect.any(Number) });
    // Its own tombstone fires the trigger, and a second call finds nothing.
    const before = all();
    await fire();
    expect(all()).toBe(before);
    expect(await disconnect(provider)).toEqual({ ok: true, strandedEndpoints: [] });
  });

  it("names nothing when there was no webhook, and accepts what an older app sends", async () => {
    docs.set(CONNECTION, { ...docs.get(CONNECTION), webhookEndpointId: null, webhookSecret: null });
    expect(await disconnect("google.com", Date.now(), { bandId: BAND, deactivateLink: true })).toEqual({ ok: true, strandedEndpoints: [] });
    expectDisconnected();
  });

  it("refuses a revoked session, a missing band id and nobody at all", async () => {
    docs.set(`users/${UID}/private/security`, { sessionsValidAfterMs: Date.now() });
    const before = all();
    await expect(disconnect("google.com", Date.now() - 60_000)).rejects.toMatchObject({ code: "unauthenticated" });
    await expect(disconnect("google.com", Date.now(), {})).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(stripeDisconnectHandler({ data: { bandId: BAND } } as never)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(all()).toBe(before);
  });
});

describe("bandSecretsWritten", () => {
  it("a tombstone from an old build is a disconnect", async () => {
    docs.set(SECRETS, { relaySecret: "keep-me", stripeKeyDeletedAtMs: 5 });
    await fire();
    expectDisconnected();
    const before = all();
    await fire();
    expect(all()).toBe(before);
  });

  it.each([
    ["any other write", { relaySecret: "new" }],
    ["a readable key", { stripeKey: "leftover" }],
    ["a value that is no key", { stripeKey: { odd: true } }],
    ["a readable key beside an older tombstone", { stripeKey: "leftover", stripeKeyDeletedAtMs: 5 }],
    ["a doc that is gone: bandDeleted handles a deleted band", undefined],
  ])("leaves everything as it is after %s", async (_name, secrets) => {
    if (secrets === undefined) docs.delete(SECRETS);
    else docs.set(SECRETS, secrets);
    const before = all();
    await fire();
    expect(all()).toBe(before);
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it("other docs under secrets/ are not ours to read", async () => {
    docs.set(`${BAND_PATH}/secrets/v2`, { stripeKeyDeletedAtMs: 5 });
    const before = all();
    await fire("v2");
    expect(all()).toBe(before);
  });

  it("late traces of an old connection do not strand the newer one", async () => {
    const before = all();
    await clearConnectionTraces(fakeDb as never, UID, BAND);
    expect(all()).toBe(before);
  });
});
