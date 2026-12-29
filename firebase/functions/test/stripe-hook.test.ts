/// Card tips without a Stripe key on the server (stripe-hook.ts,
/// stripe-ledger.ts), through the real handlers: connect, webhook, catch-up,
/// and what the older functions do with such a band. The same journeys run
/// against real Firestore in test-emulator/.

import { createHmac } from "node:crypto";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

const { testWrapper, kms, quota } = vi.hoisted(() => {
  const kms: { down: boolean; duringWrap: (() => void) | null } = { down: false, duringWrap: null };
  return {
    kms,
    quota: { refuse: "" },
    testWrapper: {
      kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
      wrap: async (dek: Buffer) => {
        if (kms.down) throw new Error("KMS unavailable");
        kms.duringWrap?.();
        return Buffer.from(dek);
      },
      unwrap: async (wrapped: Buffer) => Buffer.from(wrapped),
    },
  };
});
vi.mock("../src/kms", () => ({ kmsKeyWrapper: () => testWrapper }));
vi.mock("../src/store", async (original) => {
  const { fakeDb } = await import("./fake-firestore");
  return {
    ...(await original<object>()),
    db: () => fakeDb,
    bumpQuota: async (_db: unknown, key: string) => quota.refuse === "" || !key.startsWith(quota.refuse),
  };
});

import { bandDeletedHandler } from "../src/band-delete";
import { sealSecret } from "../src/stripe-crypto";
import { bandSecretsWrittenHandler, stripeDisconnectHandler } from "../src/stripe-disconnect";
import {
  stripeCatchUpHandler,
  stripeHookActivateHandler,
  stripeHookReserveHandler,
  stripeLinksSyncHandler,
  stripeWebhookAddressHandler,
  webhookUrlFor,
} from "../src/stripe-hook";
import { chooseTapBand, lateTipUpdate, setAt, type SetWindow } from "../src/stripe-ledger";
import type { StripeConnectionDoc } from "../src/stripe-store";
import { stripeWebhookHandler } from "../src/stripe-webhook";
import { sweepPendingTipsHandler } from "../src/sweeps";

const MIN = 60_000;
const DAY = 24 * 60 * MIN;
// Assembled, never written whole: a literal in real key SHAPE trips secret
// scanners even when it is invented.
const KEY = `rk_test_51${"Stored"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const UID = "uid_artist";
const A = "band_a";
const B = "band_b";
const LINK = "plink_Tip1";
const SONG = "plink_Song1";
/** Whole seconds, because Stripe's times are. */
const NOW = Math.floor(Date.now() / 1000) * 1000;

const bandPath = (band: string) => `users/${UID}/bands/${band}`;
const call = (data: Record<string, unknown>, provider = "google.com") =>
  ({ auth: { uid: UID, token: { auth_time: NOW / 1000, firebase: { sign_in_provider: provider } } }, data }) as never;

const pointer = () => (docs.get(`users/${UID}/private/stripe`)?.["connections"] ?? {}) as Record<string, string>;
const connectionOf = (band: string) => docs.get(`stripeConnections/${pointer()[band]}`) as unknown as StripeConnectionDoc;
const statusOf = (band: string) => docs.get(bandPath(band))?.["stripeConnection"] as Record<string, unknown> | undefined;
const paths = (part: string) => [...docs.keys()].filter((p) => p.includes(part));
/** Every place a tip can be, across all bands. */
const placesOf = (id: string) =>
  [...docs.keys()].filter((p) => p.endsWith(`/tips/${id}`) || p.endsWith(`/relayTips/${id}`));

const secretOf = (n: number) => `whsec_${String(n).padStart(32, "0")}`;
let endpoints = 0;

function activation(band: string, reserved: { connectionId: string; replaces: string | null }, extra = {}) {
  endpoints++;
  return {
    bandId: band, connectionId: reserved.connectionId, replaces: reserved.replaces,
    endpointId: `we_${endpoints}`, signingSecret: secretOf(endpoints), livemode: false, keyHint: "rk_test_…0123",
    paymentLinkId: LINK, requestLinks: { [SONG]: { songId: "s1", title: "Hey" } }, sharesAccountWith: [],
    ...extra,
  };
}

/** Connects the band and returns the secret its webhook signs with. */
async function connect(band: string, extra = {}) {
  const reserved = await stripeHookReserveHandler(call({ bandId: band }));
  const input = activation(band, reserved, extra);
  const answer = await stripeHookActivateHandler(call(input));
  return { reserved, input, answer, connectionId: reserved.connectionId, secret: input.signingSecret };
}

async function deliver(connectionId: string, secret: string, event: object) {
  const body = JSON.stringify(event);
  const t = Math.floor(Date.now() / 1000);
  const signature = `t=${t},v1=${createHmac("sha256", secret).update(`${t}.${body}`).digest("hex")}`;
  const out = { status: 0, body: {} as Record<string, unknown> };
  const res = {
    status(code: number) { out.status = code; return res; },
    set: () => res,
    json(data: Record<string, unknown>) { out.body = data; return res; },
  };
  await stripeWebhookHandler({
    method: "POST", path: `/stripe/webhook/${connectionId}`, rawBody: Buffer.from(body), get: () => signature,
  } as never, res as never);
  return out;
}

const checkout = (id: string, paidAtMs: number, extra: Record<string, unknown> = {}) => ({
  id: `evt_${id}`, type: "checkout.session.completed", created: paidAtMs / 1000,
  data: { object: {
    id, created: paidAtMs / 1000 - 30, amount_total: 500, currency: "eur", livemode: false, payment_status: "paid",
    payment_link: LINK, payment_intent: "pi_1",
    custom_fields: [{ key: "nickname", text: { value: "Ann" } }, { key: "message", text: { value: "Hi" } }], ...extra,
  } },
});
const tap = (id: string, paidAtMs: number) => ({
  id: `evt_${id}`, type: "charge.succeeded", created: paidAtMs / 1000,
  data: { object: {
    id, created: paidAtMs / 1000, amount: 700, currency: "eur", livemode: false, status: "succeeded", paid: true,
    payment_method_details: { type: "card_present" },
  } },
});
const read = (id: string, paidAtMs: number, extra = {}) => ({
  id, amountMinor: 500, currency: "eur", createdAtMs: paidAtMs - 30_000, paidAtMs, livemode: false,
  ...(id.startsWith("cs_") ? { paymentLinkId: LINK, name: "Ann", message: "Hi" } : {}), ...extra,
});
const catchUp = async (band: string, tips: object[]) => stripeCatchUpHandler(call({ bandId: band, tips }));

function startSet(band: string, id: string, startMs: number) {
  docs.set(`users/${UID}/live/current`, {
    active: true, bandId: band, sessionId: id, startedAtMs: startMs, leaderLeaseUntilMs: Date.now() + 45_000,
  });
  docs.set(`${bandPath(band)}/sessions/${id}`, { id, startedAt: startMs, currency: "eur", goalMinor: 10_000, tips: [] });
}
function endedSet(band: string, id: string, startMs: number, endMs: number, tips: object[] = [], extra = {}) {
  docs.set(`${bandPath(band)}/sessions/${id}`, {
    id, startedAt: startMs, endedAt: endMs, currency: "eur", goalMinor: 10_000, bankedMinor: 0, bankedJars: 0, tips, ...extra,
  });
}
const listed = (band: string, set: string) =>
  (docs.get(`${bandPath(band)}/sessions/${set}`)!["tips"] as { id: string }[]).map((t) => t.id);

async function seedStoredKey(band: string, extra: Partial<StripeConnectionDoc> = {}) {
  const id = "0123456789abcdef0123456789abcdef";
  docs.set(`stripeConnections/${id}`, {
    uid: UID, bandId: band, key: await sealSecret(KEY, testWrapper), livemode: false, webhookEndpointId: null,
    webhookSecret: null, paymentLinkId: LINK, requestLinks: { plink_Old: { songId: "old", title: "Removed" } },
    createdAtMs: 1_000, ...extra,
  });
  docs.set(`users/${UID}/private/stripe`, { connections: { [band]: id } });
  docs.set(bandPath(band), { name: "A", stripeConnection: { livemode: false, keyHint: "rk_test_…0123", connectedAtMs: 1_000 } });
  return id;
}

const DROPPED = () => new Error("3 INVALID_ARGUMENT: Transaction is invalid or closed.");

const stripeCalls = vi.fn(async () => new Response("{}", { status: 200 }));

beforeEach(() => {
  resetDocs();
  Object.assign(kms, { down: false, duringWrap: null });
  quota.refuse = "";
  stripeCalls.mockClear();
  vi.stubGlobal("fetch", stripeCalls);
  vi.unstubAllEnvs();
  vi.stubEnv("STRIPE_WEBHOOK_BASE", "https://tip.live.tips/stripe/webhook");
  docs.set(bandPath(A), { name: "A" });
  docs.set(bandPath(B), { name: "B" });
});

describe("connecting", () => {
  it("reserves an address, activates it, and never calls Stripe", async () => {
    const { reserved, input, answer } = await connect(A);
    expect(reserved).toEqual({
      connectionId: expect.stringMatching(/^[a-z0-9]{26}$/),
      url: `https://tip.live.tips/stripe/webhook/${reserved.connectionId}`,
      replaces: null,
      active: null,
    });
    expect(answer).toEqual({ ok: true, connectionId: reserved.connectionId, replacedEndpointId: null, ledgerBuilt: true });
    const doc = connectionOf(A);
    expect(doc).toMatchObject({ state: "active", webhookEndpointId: input.endpointId, paymentLinkId: LINK });
    expect(doc).not.toHaveProperty("key");
    expect(doc).not.toHaveProperty("pendingExpiresAt");
    expect(JSON.stringify([...docs])).not.toContain(input.signingSecret);
    expect(statusOf(A)).toEqual({
      livemode: false, keyHint: "rk_test_…0123", connectedAtMs: expect.any(Number), custody: "device",
      connectionId: reserved.connectionId, endpointId: input.endpointId,
    });
    expect(stripeCalls).not.toHaveBeenCalled();
  });

  it("does not hand out the live address in the emulator, and names the file to change", async () => {
    vi.stubEnv("FUNCTIONS_EMULATOR", "true");
    const log = vi.spyOn(console, "error").mockImplementation(() => {});
    const before = structuredClone([...docs]);
    await expect(stripeHookReserveHandler(call({ bandId: A }))).rejects.toMatchObject({
      code: "failed-precondition",
      message: expect.stringContaining("STRIPE_WEBHOOK_BASE in firebase/functions/.env.local"),
      details: { reason: "live-webhook-base" },
    });
    expect(log).toHaveBeenCalledWith(expect.stringContaining("firebase/functions/.env.local"));
    expect([...docs]).toEqual(before);
    log.mockRestore();
  });

  it("hands out the address of a tunnel in the emulator", async () => {
    vi.stubEnv("FUNCTIONS_EMULATOR", "true");
    vi.stubEnv("STRIPE_WEBHOOK_BASE", "https://a.trycloudflare.com/stripe/webhook");
    const { connectionId, url } = await stripeHookReserveHandler(call({ bandId: A }));
    expect(url).toBe(`https://a.trycloudflare.com/stripe/webhook/${connectionId}`);
  });

  it("moves a band with a stored key: the key goes, the links stay, the tombstone goes", async () => {
    const old = await seedStoredKey(A, { webhookEndpointId: "we_old" });
    docs.set(`${bandPath(A)}/secrets/v1`, { stripeKeyDeletedAtMs: 5, relaySecret: "x" });
    const { reserved, answer } = await connect(A);
    expect(reserved).toMatchObject({ replaces: old, active: null });
    expect(answer.replacedEndpointId).toBe("we_old");
    expect(docs.has(`stripeConnections/${old}`)).toBe(false);
    expect(Object.keys(connectionOf(A).requestLinks!).sort()).toEqual(["plink_Old", SONG]);
    expect(connectionOf(A).createdAtMs).toBe(1_000);
    expect(docs.get(`${bandPath(A)}/secrets/v1`)).toEqual({ relaySecret: "x", updatedAtMs: expect.any(Number) });
    expect(JSON.stringify([...docs])).not.toContain("\"key\"");
  });

  it("does not take the links over when the tip link is another one", async () => {
    await seedStoredKey(A);
    await connect(A, { paymentLinkId: "plink_OtherAccount" });
    expect(Object.keys(connectionOf(A).requestLinks!)).toEqual([SONG]);
  });

  it("answers a repeated activation the same way and changes nothing (scenario 17)", async () => {
    await seedStoredKey(A, { webhookEndpointId: "we_old" });
    const { input, answer } = await connect(A);
    const before = structuredClone(docs.get(bandPath(A)));
    expect(await stripeHookActivateHandler(call(input))).toEqual(answer);
    expect(docs.get(bandPath(A))).toEqual(before);
    // The app was killed before it heard the answer: it finds its connection.
    const again = await stripeHookReserveHandler(call({ bandId: A }));
    expect(again.replaces).toBe(answer.connectionId);
    expect(again.active).toEqual({
      connectionId: answer.connectionId, endpointId: input.endpointId, replacedEndpointId: "we_old",
    });
  });

  it("lets one of two devices win and refuses the other (scenario 16)", async () => {
    const phone = await stripeHookReserveHandler(call({ bandId: A }));
    const tablet = await stripeHookReserveHandler(call({ bandId: A }));
    await stripeHookActivateHandler(call(activation(A, phone)));
    await expect(stripeHookActivateHandler(call(activation(A, tablet))))
      .rejects.toMatchObject({ code: "aborted", details: { reason: "replaced" } });
    expect(pointer()[A]).toBe(phone.connectionId);
  });

  it("refuses an expired, unknown or foreign reservation, and one for another band", async () => {
    const reserved = await stripeHookReserveHandler(call({ bandId: A }));
    const gone = { code: "failed-precondition", details: { reason: "reservation-gone" } };
    await expect(stripeHookActivateHandler(call(activation(B, reserved)))).rejects.toMatchObject(gone);
    await expect(stripeHookActivateHandler(call(activation(A, { ...reserved, connectionId: "f".repeat(32) }))))
      .rejects.toMatchObject(gone);
    const clock = vi.spyOn(Date, "now").mockReturnValue(Date.now() + 16 * MIN);
    await expect(stripeHookActivateHandler(call(activation(A, reserved)))).rejects.toMatchObject(gone);
    clock.mockRestore();
    expect(pointer()).toEqual({});
  });

  it("refuses the reservation of another artist, whose band may have the same id", async () => {
    const reserved = await stripeHookReserveHandler(call({ bandId: A }));
    docs.get(`stripeConnections/${reserved.connectionId}`)!["uid"] = "uid_other";
    await expect(stripeHookActivateHandler(call(activation(A, reserved))))
      .rejects.toMatchObject({ code: "failed-precondition", details: { reason: "reservation-gone" } });
    expect(docs.get(`stripeConnections/${reserved.connectionId}`)).toMatchObject({ uid: "uid_other", state: "pending" });
    expect(pointer()).toEqual({});
  });

  it("repeats an activation once when Firestore dropped the transaction, and only then", async () => {
    const reserved = await stripeHookReserveHandler(call({ bandId: A }));
    const input = activation(A, reserved);
    const run = vi.spyOn(fakeDb, "runTransaction");
    run.mockRejectedValueOnce(new Error("10 ABORTED: something else"));
    await expect(stripeHookActivateHandler(call(input))).rejects.toThrow("something else");
    expect(pointer()).toEqual({});
    run.mockRejectedValueOnce(DROPPED()).mockRejectedValueOnce(DROPPED());
    await expect(stripeHookActivateHandler(call(input))).rejects.toThrow("invalid or closed");
    run.mockRejectedValueOnce(DROPPED());
    expect(await stripeHookActivateHandler(call(input))).toMatchObject({ ok: true });
    run.mockRestore();
    expect(pointer()[A]).toBe(reserved.connectionId);
  });

  it("sweeps a reservation nobody used, and never an active connection", async () => {
    const { connectionId } = await connect(A);
    const unused = await stripeHookReserveHandler(call({ bandId: A }));
    await sweepPendingTipsHandler();
    expect(docs.has(`stripeConnections/${unused.connectionId}`)).toBe(true);
    const clock = vi.spyOn(Date, "now").mockReturnValue(Date.now() + 21 * MIN);
    await sweepPendingTipsHandler();
    clock.mockRestore();
    expect(paths("stripeConnections/")).toEqual([`stripeConnections/${connectionId}`]);
  });

  it("refuses guests, bands that do not exist, and a failing KMS keeps the old state", async () => {
    await expect(stripeHookReserveHandler(call({ bandId: A }, "anonymous")))
      .rejects.toMatchObject({ details: { reason: "guest" } });
    await expect(stripeHookReserveHandler(call({ bandId: "nope" }))).rejects.toMatchObject({ details: { reason: "no-band" } });
    const reserved = await stripeHookReserveHandler(call({ bandId: A }));
    kms.down = true;
    await expect(stripeHookActivateHandler(call(activation(A, reserved)))).rejects.toMatchObject({ code: "internal" });
    expect(pointer()).toEqual({});
  });

  it("refuses a key wherever it is put, without repeating it", async () => {
    const reserved = await stripeHookReserveHandler(call({ bandId: A }));
    for (const extra of [{ key: KEY }, { keyHint: KEY }, { signingSecret: KEY }, { livemode: true }]) {
      const error = await stripeHookActivateHandler(call(activation(A, reserved, extra))).catch((e: Error) => e);
      expect(error).toMatchObject({ code: "invalid-argument" });
      expect((error as Error).message).not.toContain(KEY);
    }
    await expect(stripeHookReserveHandler(call({ bandId: A, key: KEY }))).rejects.toMatchObject({ code: "invalid-argument" });
  });

  it("keeps a new connection when the previous one's status is still on the band", async () => {
    const first = await connect(A);
    await deliver(first.connectionId, first.secret, { type: "payment_link.updated", data: { object: {} } });
    expect(statusOf(A)).toHaveProperty("verifiedAtMs");
    await connect(A);
    expect(statusOf(A)).not.toHaveProperty("verifiedAtMs");
  });
});

describe("links", () => {
  it("adds and never removes; a replaced tip link still counts", async () => {
    const { connectionId, secret } = await connect(A);
    await stripeLinksSyncHandler(call({
      bandId: A, paymentLinkId: "plink_Tip2", requestLinks: { plink_Song2: { songId: "s2", title: "Two" } },
    }));
    expect(connectionOf(A)).toMatchObject({ paymentLinkId: "plink_Tip2", pastPaymentLinkIds: [LINK] });
    expect(Object.keys(connectionOf(A).requestLinks!)).toEqual([SONG, "plink_Song2"]);
    await deliver(connectionId, secret, checkout("cs_oldlink", NOW - MIN));
    await deliver(connectionId, secret, checkout("cs_song", NOW - MIN, { payment_link: "plink_Song2" }));
    expect(docs.get(`${bandPath(A)}/relayTips/cs_oldlink`)).toBeDefined();
    expect(docs.get(`${bandPath(A)}/relayTips/cs_song`)).toMatchObject({ songId: "s2", songTitle: "Two" });
  });

  it("takes a link again: nothing changes, and a new connection learns it", async () => {
    const report = () => stripeLinksSyncHandler(call({ bandId: A, paymentLinkId: "plink_Tip2" }));
    await connect(A);
    await report();
    const once = structuredClone(connectionOf(A));
    await report();
    expect(connectionOf(A)).toEqual(once);

    // The band still has the old link, and only that one goes along.
    const { connectionId, secret } = await connect(A);
    const pay = (id: string) =>
      deliver(connectionId, secret, checkout(id, NOW - MIN, { payment_link: "plink_Tip2" }));
    await pay("cs_before");
    expect(placesOf("cs_before")).toEqual([]);
    await report();
    await report();
    expect(connectionOf(A)).toMatchObject({ paymentLinkId: "plink_Tip2", pastPaymentLinkIds: [LINK] });
    await pay("cs_after");
    expect(placesOf("cs_after")).toHaveLength(1);
  });

  it("refuses more than 200 links and a band that is not connected", async () => {
    await expect(stripeLinksSyncHandler(call({ bandId: A }))).rejects.toMatchObject({ details: { reason: "not-connected" } });
    const many = Object.fromEntries(Array.from({ length: 200 }, (_, i) => [`plink_n${i}`, { songId: "s", title: "T" }]));
    await connect(A);
    await expect(stripeLinksSyncHandler(call({ bandId: A, requestLinks: many })))
      .rejects.toMatchObject({ details: { reason: "song-link-cap" } });
  });
});

describe("the webhook", () => {
  it("marks the connection as verified by a delivery that is not a tip", async () => {
    const { connectionId, secret } = await connect(A);
    expect((await deliver(connectionId, "whsec_wrong", { type: "payment_link.updated" })).status).toBe(400);
    expect(statusOf(A)).not.toHaveProperty("verifiedAtMs");
    const answer = await deliver(connectionId, secret, { type: "payment_link.updated", data: { object: { id: LINK } } });
    expect(answer).toEqual({ status: 200, body: { received: true, tip: false } });
    expect(statusOf(A)).toMatchObject({ custody: "device", verifiedAtMs: expect.any(Number) });
    expect(connectionOf(A).verifiedAtMs).toEqual(expect.any(Number));
  });

  it("answers 404 to a reservation, so that Stripe tries again", async () => {
    const { connectionId } = await stripeHookReserveHandler(call({ bandId: A }));
    expect((await deliver(connectionId, secretOf(1), checkout("cs_1", NOW))).status).toBe(404);
  });

  it("stores a tip with a bell entry, and one copy when it is replayed 5 days later (scenario 8)", async () => {
    startSet(A, "tonight", NOW - 30 * MIN);
    const { connectionId, secret } = await connect(A);
    const event = checkout("cs_1", NOW - MIN);
    expect(await deliver(connectionId, secret, event)).toEqual({ status: 200, body: { received: true } });
    expect(docs.get(`${bandPath(A)}/sessions/tonight/tips/cs_1`)).toMatchObject({ amountMinor: 500, name: "Ann" });
    expect(paths("/notifications/")).toHaveLength(1);

    endedSet(A, "tonight", NOW - 30 * MIN, NOW);
    docs.delete(`users/${UID}/live/current`);
    const clock = vi.spyOn(Date, "now").mockReturnValue(NOW + 5 * DAY);
    expect((await deliver(connectionId, secret, event)).body).toEqual({ received: true, duplicate: true });
    clock.mockRestore();
    expect(placesOf("cs_1")).toHaveLength(1);
    expect(paths("/notifications/")).toHaveLength(1);
  });

  it("answers 429 over the live quota, but not to a tip it already has", async () => {
    const { connectionId, secret } = await connect(A);
    await deliver(connectionId, secret, checkout("cs_1", NOW));
    quota.refuse = "stripe-tips";
    expect((await deliver(connectionId, secret, checkout("cs_1", NOW))).status).toBe(200);
    expect((await deliver(connectionId, secret, checkout("cs_2", NOW))).status).toBe(429);
  });

  it("stores one copy of a tip that both endpoints of a switch report (scenario 12)", async () => {
    const first = await connect(A);
    await deliver(first.connectionId, first.secret, checkout("cs_1", NOW));
    const second = await connect(A);
    expect((await deliver(second.connectionId, second.secret, checkout("cs_1", NOW))).body).toMatchObject({ duplicate: true });
    expect((await deliver(first.connectionId, first.secret, checkout("cs_2", NOW))).status).toBe(404);
    expect((await deliver(second.connectionId, second.secret, checkout("cs_2", NOW))).status).toBe(200);
    expect(placesOf("cs_1")).toHaveLength(1);
    expect(placesOf("cs_2")).toHaveLength(1);
  });

  it("stores the tip when Firestore dropped the first transaction", async () => {
    const { connectionId, secret } = await connect(A);
    for (const event of [{ type: "payment_link.updated", data: { object: {} } }, checkout("cs_1", NOW)]) {
      const run = vi.spyOn(fakeDb, "runTransaction").mockRejectedValueOnce(DROPPED());
      expect((await deliver(connectionId, secret, event)).status).toBe(200);
      run.mockRestore();
    }
    expect(statusOf(A)).toHaveProperty("verifiedAtMs");
    expect(placesOf("cs_1")).toHaveLength(1);
    expect(paths("/notifications/")).toHaveLength(1);
  });

  it("takes a tip from the first minutes of a set whose device clock is fast", async () => {
    const { connectionId, secret } = await connect(A);
    startSet(A, "tonight", NOW + 3 * MIN);
    await deliver(connectionId, secret, checkout("cs_1", NOW));
    await deliver(connectionId, secret, checkout("cs_before", NOW - 3 * MIN));
    expect(placesOf("cs_1")).toEqual([`${bandPath(A)}/sessions/tonight/tips/cs_1`]);
    expect(placesOf("cs_before")).toEqual([`${bandPath(A)}/relayTips/cs_before`]);
    // Also before the set's own document is there.
    docs.delete(`${bandPath(A)}/sessions/tonight`);
    await deliver(connectionId, secret, checkout("cs_2", NOW));
    expect(placesOf("cs_2")).toEqual([`${bandPath(A)}/sessions/tonight/tips/cs_2`]);
  });

  it("leaves a tip with the earlier set it was paid in", async () => {
    const { connectionId, secret } = await connect(A);
    endedSet(A, "first", NOW - 60 * MIN, NOW - 2 * MIN);
    startSet(A, "second", NOW - MIN);
    await deliver(connectionId, secret, checkout("cs_1", NOW - 3 * MIN));
    expect(listed(A, "first")).toEqual(["cs_1"]);
  });

  it("waits for a set that is just ending instead of hiding the tip in it", async () => {
    const { connectionId, secret } = await connect(A);
    startSet(A, "tonight", NOW - 30 * MIN);
    Object.assign(docs.get(`users/${UID}/live/current`)!, { active: false, endedAtMs: NOW });
    vi.useFakeTimers({ toFake: ["setTimeout"] });
    const pending = deliver(connectionId, secret, checkout("cs_last", NOW - MIN));
    await vi.advanceTimersByTimeAsync(1_000);
    expect(placesOf("cs_last")).toEqual([]);
    endedSet(A, "tonight", NOW - 30 * MIN, NOW);
    await vi.advanceTimersByTimeAsync(10_000);
    expect((await pending).status).toBe(200);
    expect(listed(A, "tonight")).toEqual(["cs_last"]);

    startSet(A, "next", NOW - 20 * MIN);
    Object.assign(docs.get(`users/${UID}/live/current`)!, { active: false, endedAtMs: NOW });
    const stuck = deliver(connectionId, secret, checkout("cs_stuck", NOW - MIN));
    await vi.advanceTimersByTimeAsync(20_000);
    vi.useRealTimers();
    expect((await stuck).status).toBe(503);
    expect(placesOf("cs_stuck")).toEqual([]);
  });
});

describe("the catch-up", () => {
  it("keeps one copy of a tip polled during a set and caught up after it (scenario 7)", async () => {
    await connect(A);
    startSet(A, "tonight", NOW - 30 * MIN);
    expect((await catchUp(A, [read("cs_1", NOW - MIN)])).results).toEqual([{ id: "cs_1", status: "stored" }]);
    // The app finalizes with the copy it showed on stage.
    endedSet(A, "tonight", NOW - 30 * MIN, NOW, [{ id: "cs_1", amountMinor: 500, currency: "eur" }]);
    docs.delete(`users/${UID}/live/current`);
    expect((await catchUp(A, [read("cs_1", NOW - MIN)])).results).toEqual([{ id: "cs_1", status: "duplicate" }]);
    expect(placesOf("cs_1")).toHaveLength(1);
    expect(listed(A, "tonight")).toEqual(["cs_1"]);
  });

  it("completes the list of a set that was finalized without a stored tip", async () => {
    for (const again of ["catch-up", "webhook"]) {
      const { connectionId, secret } = await connect(A);
      const id = `cs_${again.length}`;
      startSet(A, again, NOW - 30 * MIN);
      await deliver(connectionId, secret, checkout(id, NOW - MIN));
      // The app had stopped listening, so its list lacks the tip.
      endedSet(A, again, NOW - 30 * MIN, NOW, [{ id: "cs_seen", amountMinor: 9_800, currency: "eur" }]);
      docs.delete(`users/${UID}/live/current`);
      const send = async () => (again === "webhook"
        ? (await deliver(connectionId, secret, checkout(id, NOW - MIN))).body["duplicate"]
        : (await catchUp(A, [read(id, NOW - MIN)])).results[0]!.status === "duplicate");
      quota.refuse = "stripe-tips";
      expect(await send()).toBe(true);
      expect(await send()).toBe(true);
      quota.refuse = "";
      expect(listed(A, again)).toEqual(["cs_seen", id]);
      const set = docs.get(`${bandPath(A)}/sessions/${again}`)!;
      expect((set["tips"] as object[])[1]).toMatchObject({ amountMinor: 500, name: "Ann" });
      expect(set).toMatchObject({ bankedMinor: 10_000, bankedJars: 1 });
      expect(placesOf(id)).toHaveLength(1);
      docs.delete(`${bandPath(A)}/sessions/${again}`);
    }
    expect(paths("/notifications/")).toHaveLength(2);
  });

  it("puts a ten-day-old tip into the set of that day, or the archive, without a push (scenario 9)", async () => {
    endedSet(A, "old", NOW - 10 * DAY - 60 * MIN, NOW - 10 * DAY);
    startSet(A, "tonight", NOW - 30 * MIN);
    await connect(A);
    await catchUp(A, [read("cs_in", NOW - 10 * DAY - MIN), read("cs_out", NOW - 10 * DAY + 5 * MIN)]);
    expect(placesOf("cs_in")).toEqual([`${bandPath(A)}/sessions/old/tips/cs_in`]);
    expect(listed(A, "old")).toEqual(["cs_in"]);
    expect(placesOf("cs_out")).toEqual([`${bandPath(A)}/relayTips/cs_out`]);
    expect(listed(A, "tonight")).toEqual([]);
    expect(paths("/notifications/")).toEqual([]);
  });

  it("moves 40 days of polled history without doubling a tip (scenario 10)", async () => {
    // One set as the coordinator leaves it, one uploaded from a local profile
    // (its list is the only copy), and the archive.
    endedSet(A, "s1", NOW - 40 * DAY, NOW - 40 * DAY + 60 * MIN, [{ id: "cs_1" }]);
    docs.set(`${bandPath(A)}/sessions/s1/tips/cs_1`, { id: "cs_1", createdAt: NOW - 40 * DAY + MIN });
    endedSet(A, "s2", NOW - 20 * DAY, NOW - 20 * DAY + 60 * MIN, [{ id: "cs_2" }, { id: "relay_x" }]);
    docs.set(`${bandPath(A)}/relayTips/cs_3`, { id: "cs_3", createdAt: NOW - 5 * DAY });
    for (let i = 0; i < 45; i++) endedSet(A, `z${i}`, NOW - 30 * DAY, NOW - 30 * DAY, [{ id: `cs_z${i}` }]);
    const before = [...docs.keys()].filter((p) => /\/(tips|relayTips)\//.test(p));

    expect((await connect(A)).answer.ledgerBuilt).toBe(true);
    // 45 + 3 Stripe tips; the relay tip is not one.
    expect(paths("/stripeLedger/")).toHaveLength(48);
    // Stripe's time differs from ours: cs_3 now even falls into the set s2.
    const { results } = await catchUp(A, [
      read("cs_1", NOW - 40 * DAY + MIN), read("cs_2", NOW - 20 * DAY + MIN), read("cs_3", NOW - 20 * DAY + MIN),
    ]);
    expect(results.map((r) => r.status)).toEqual(["duplicate", "duplicate", "duplicate"]);
    expect([...docs.keys()].filter((p) => /\/(tips|relayTips)\//.test(p))).toEqual(before);
    expect(listed(A, "s2")).toEqual(["cs_2", "relay_x"]);
  });

  it("stores a 45-day-old tip once (scenario 11)", async () => {
    await connect(A);
    const tip = read("cs_45", NOW - 45 * DAY);
    expect((await catchUp(A, [tip, tip])).results.map((r) => r.status)).toEqual(["stored", "duplicate"]);
    expect((await catchUp(A, [tip])).results.map((r) => r.status)).toEqual(["duplicate"]);
    expect(placesOf("cs_45")).toHaveLength(1);
  });

  it("stores tonight's tips at once and holds past ones until the ledger is complete", async () => {
    startSet(A, "tonight", NOW - 30 * MIN);
    endedSet(A, "old", NOW - 9 * DAY, NOW - 9 * DAY + MIN, [{ id: "cs_known" }]);
    const { connectionId, secret } = await connect(A);
    const doc = docs.get(`stripeConnections/${connectionId}`)!;
    delete doc["ledgerBuiltAtMs"];
    for (const path of paths("/stripeLedger/")) docs.delete(path);

    // No time for the ledger: its deadline is over before it starts.
    let now = Date.now();
    const clock = vi.spyOn(Date, "now").mockImplementation(() => (now += 15_000));
    const first = await catchUp(A, [read("cs_known", NOW - 5 * DAY), read("cs_live", NOW - MIN)]);
    clock.mockRestore();
    expect(first).toEqual({
      ok: true, ledgerBuilt: false,
      results: [{ id: "cs_known", status: "waiting" }, { id: "cs_live", status: "stored" }],
    });
    expect((await deliver(connectionId, secret, checkout("cs_hook", NOW - MIN))).status).toBe(200);

    const second = await catchUp(A, [read("cs_known", NOW - 5 * DAY)]);
    expect(second).toMatchObject({ ledgerBuilt: true, results: [{ status: "duplicate" }] });
    expect(placesOf("cs_known")).toEqual([]);
  });

  it("carries the finished ledger over to the next connection", async () => {
    await connect(A);
    const built = connectionOf(A).ledgerBuiltAtMs;
    await connect(A);
    expect(connectionOf(A).ledgerBuiltAtMs).toBe(built);
  });

  it("counts a late tip in an ended set's list and filled jars", async () => {
    endedSet(A, "s", NOW - DAY, NOW - DAY + 60 * MIN, [{ id: "cs_0", amountMinor: 9_800, currency: "eur" }]);
    await connect(A);
    await catchUp(A, [read("cs_1", NOW - DAY + MIN)]);
    expect(docs.get(`${bandPath(A)}/sessions/s`)).toMatchObject({ bankedMinor: 10_000, bankedJars: 1 });
    expect(listed(A, "s")).toEqual(["cs_0", "cs_1"]);
  });

  it("ignores other payments, refuses to import old names, and marks broken values", async () => {
    await connect(A);
    const { results } = await catchUp(A, [
      read("cs_shop", NOW - DAY, { paymentLinkId: "plink_Shop" }),
      read("cs_nolink", NOW - DAY, { paymentLinkId: null }),
      read("cs_free", NOW - DAY, { amountMinor: 0 }),
      read("cs_ancient", NOW - 800 * DAY),
    ]);
    expect(results.map((r) => r.status)).toEqual(["ignored", "ignored", "invalid", "stored"]);
    const ancient = docs.get(`${bandPath(A)}/relayTips/cs_ancient`)!;
    expect(ancient).toMatchObject({ amountMinor: 500 });
    expect(ancient).not.toHaveProperty("name");
    expect(ancient).not.toHaveProperty("message");
    await expect(catchUp(A, [{ ...read("cs_1", NOW), apiKey: "x" }])).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(catchUp(A, Array.from({ length: 101 }, () => read("cs_1", NOW)))).rejects.toMatchObject({ code: "invalid-argument" });
  });

  it("has a limit of its own", async () => {
    await connect(A);
    quota.refuse = "stripe-tips";
    expect((await catchUp(A, [read("cs_1", NOW)])).results[0]!.status).toBe("stored");
    quota.refuse = "stripe-catchup";
    await expect(catchUp(A, [])).rejects.toMatchObject({ code: "resource-exhausted" });
  });
});

// Live mode cannot be tried before the release, so this is what stands in for
// it. The values are invented and have the shapes Stripe gives live objects.
describe("live mode", () => {
  const LIVE_LINK = `plink_1${"Live"}ABCDEFGHJKLMNPQRSTU`;
  const LIVE_SONG = `plink_1${"Song"}ABCDEFGHJKLMNPQRSTU`;
  const sessionId = (name: string) => `cs_live_a1${name.padEnd(56, "Q7x")}`;
  const activate = (band: string, extra = {}) => connect(band, {
    endpointId: `we_1${"Live"}ABCDEFGHJKLMNPQRSTU`, signingSecret: `whsec_${"Live".repeat(8)}`,
    livemode: true, keyHint: "rk_live_…0123",
    paymentLinkId: LIVE_LINK, requestLinks: { [LIVE_SONG]: { songId: "s1", title: "Hey" } }, ...extra,
  });

  it("a band with a stored key moves, and gets its tips by webhook and by catch-up", async () => {
    await seedStoredKey(A, { livemode: true, paymentLinkId: LIVE_LINK });
    const { answer, connectionId, secret } = await activate(A);
    expect(answer).toMatchObject({ ok: true, connectionId, ledgerBuilt: true });
    expect(connectionOf(A)).toMatchObject({ state: "active", livemode: true });
    expect(connectionOf(A)).not.toHaveProperty("key");
    expect(statusOf(A)).toMatchObject({ livemode: true, keyHint: "rk_live_…0123", custody: "device" });

    const live = { livemode: true, payment_link: LIVE_LINK, payment_intent: `pi_3${"Live"}ABCDEFGHJKLMNPQRSTU` };
    const tapEvent = tap(`ch_3${"Live"}ABCDEFGHJKLMNPQRSTU`, NOW - MIN);
    tapEvent.data.object.livemode = true;
    for (const event of [
      checkout(sessionId("tip"), NOW - 2 * MIN, live),
      checkout(sessionId("song"), NOW - 2 * MIN, { ...live, payment_link: LIVE_SONG }),
      tapEvent,
    ]) {
      expect((await deliver(connectionId, secret, { ...event, livemode: true })).status).toBe(200);
    }
    expect(statusOf(A)).toHaveProperty("verifiedAtMs");

    const { results } = await catchUp(A, [
      read(sessionId("tip"), NOW - 2 * MIN, { livemode: true, paymentLinkId: LIVE_LINK }),
      read(sessionId("missed"), NOW - 3 * MIN, { livemode: true, paymentLinkId: LIVE_LINK }),
      read(`ch_3${"Miss"}ABCDEFGHJKLMNPQRSTU`, NOW - 3 * MIN, { livemode: true }),
    ]);
    expect(results.map((r) => r.status)).toEqual(["duplicate", "stored", "stored"]);

    const stored = paths("/relayTips/").map((p) => docs.get(p)!);
    expect(stored).toHaveLength(5);
    expect(stored.map((tip) => tip["livemode"])).toEqual([true, true, true, true, true]);
    expect(docs.get(`${bandPath(A)}/relayTips/${sessionId("song")}`)).toMatchObject({ songId: "s1", songTitle: "Hey" });
    expect(stripeCalls).not.toHaveBeenCalled();
  });

  it("the key hint has to be of the same mode", async () => {
    await expect(activate(A, { keyHint: "rk_test_…0123" })).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(activate(A, { livemode: false })).rejects.toMatchObject({ code: "invalid-argument" });
    expect(pointer()).toEqual({});
  });
});

describe("sets without an end", () => {
  it("collect tips up to their last known moment and no later", async () => {
    docs.set(`${bandPath(A)}/sessions/lost`, { id: "lost", startedAt: NOW - 3 * DAY, currency: "eur", goalMinor: 1, tips: [] });
    docs.set(`${bandPath(A)}/sessions/lost/tips/relay_1`, { id: "relay_1", createdAt: NOW - 3 * DAY + 40 * MIN });
    await connect(A);
    await catchUp(A, [read("cs_in", NOW - 3 * DAY + 20 * MIN), read("cs_after", NOW - DAY)]);
    expect(placesOf("cs_in")[0]).toContain("/sessions/lost/tips/");
    expect(placesOf("cs_after")[0]).toContain("/relayTips/");
  });
});

describe("two bands on one Stripe account", () => {
  async function both() {
    const a = await connect(A);
    const b = await connect(B, { paymentLinkId: "plink_TipB", requestLinks: {}, sharesAccountWith: [A] });
    expect(connectionOf(B).accountTag).toBe(connectionOf(A).accountTag);
    return { a, b };
  }

  it("a tap goes to the band that plays, once (scenario 19)", async () => {
    const { a, b } = await both();
    startSet(A, "tonight", NOW - 30 * MIN);
    await Promise.all([
      deliver(b.connectionId, b.secret, tap("ch_1", NOW - MIN)),
      deliver(a.connectionId, a.secret, tap("ch_1", NOW - MIN)),
    ]);
    expect(placesOf("ch_1")).toEqual([`${bandPath(A)}/sessions/tonight/tips/ch_1`]);
    expect(paths("/notifications/")).toHaveLength(1);
    expect((await catchUp(B, [read("ch_1", NOW - MIN)])).results[0]!.status).toBe("duplicate");
  });

  it("otherwise to the band that played last before it (scenario 20)", async () => {
    const { b } = await both();
    endedSet(B, "b", NOW - 3 * DAY, NOW - 3 * DAY + MIN);
    endedSet(A, "a", NOW - 2 * DAY, NOW - 2 * DAY + MIN);
    // B plays again AFTER the tap; that must not attract it.
    endedSet(B, "b2", NOW - 60 * MIN, NOW - 30 * MIN);
    await deliver(b.connectionId, b.secret, tap("ch_1", NOW - DAY));
    expect(placesOf("ch_1")).toEqual([`${bandPath(A)}/relayTips/ch_1`]);
  });

  it("otherwise to the band that connected first, also after that one was repaired (scenario 21)", async () => {
    const { b } = await both();
    docs.get(`stripeConnections/${pointer()[B]}`)!["createdAtMs"] = Date.now() + 1_000;
    await connect(A);
    await deliver(b.connectionId, b.secret, tap("ch_1", NOW - MIN));
    expect(placesOf("ch_1")).toEqual([`${bandPath(A)}/relayTips/ch_1`]);
  });

  it("a tap stays where it is after its band was disconnected", async () => {
    const { a } = await both();
    endedSet(B, "b", NOW - 7 * DAY, NOW - 7 * DAY + 60 * MIN);
    const taps = [1, 2, 3].map((n) => read(`ch_${n}`, NOW - 7 * DAY + n * MIN));
    expect((await catchUp(A, taps)).results.map((r) => r.status)).toEqual(["stored", "stored", "stored"]);
    await stripeDisconnectHandler(call({ bandId: B }));
    expect((await catchUp(A, taps)).results.map((r) => r.status)).toEqual(["duplicate", "duplicate", "duplicate"]);
    expect((await deliver(a.connectionId, a.secret, tap("ch_1", NOW - 7 * DAY + MIN))).body).toMatchObject({ duplicate: true });
    expect(placesOf("ch_1")).toEqual([`${bandPath(B)}/sessions/b/tips/ch_1`]);
    expect(listed(B, "b")).toEqual(["ch_1", "ch_2", "ch_3"]);
  });

  it("a tap never looks at another artist's band, even one with the same tag", async () => {
    const { connectionId, secret } = await connect(A);
    docs.set("stripeConnections/foreign", {
      uid: "uid_other", bandId: "band_theirs", state: "active", accountTag: connectionOf(A).accountTag, createdAtMs: 1,
    });
    await deliver(connectionId, secret, tap("ch_1", NOW - MIN));
    expect(placesOf("ch_1")).toEqual([`${bandPath(A)}/relayTips/ch_1`]);
  });

  it("joins two groups that turn out to be one account", async () => {
    docs.set(bandPath("band_c"), { name: "C" });
    await connect(A);
    await connect(B);
    expect(connectionOf(B).accountTag).not.toBe(connectionOf(A).accountTag);
    await connect("band_c", { sharesAccountWith: [A, B] });
    expect(new Set([A, B, "band_c"].map((band) => connectionOf(band).accountTag)).size).toBe(1);
  });

  it("leaves a checkout with the band that owns the link", async () => {
    const { a, b } = await both();
    startSet(A, "tonight", NOW - 30 * MIN);
    const event = checkout("cs_b", NOW - MIN, { payment_link: "plink_TipB" });
    expect((await deliver(a.connectionId, a.secret, event)).body).toEqual({ received: true, tip: false });
    await deliver(b.connectionId, b.secret, event);
    expect(placesOf("cs_b")).toEqual([`${bandPath(B)}/relayTips/cs_b`]);
  });
});

describe("stripeWebhookAddress", () => {
  const ask = async (band: string) => (await stripeWebhookAddressHandler(call({ bandId: band }))).webhook;

  it.each([true, false])("names the address that was registered at Stripe, and changes nothing (live: %s)", async (livemode) => {
    // Moved: the app registered what the reservation said.
    const { reserved, input } = await connect(B);
    // Not moved: the server had registered it itself, at the same place.
    const id = await seedStoredKey(A, { livemode, webhookEndpointId: "we_old" });
    docs.set(`users/${UID}/private/stripe`, { connections: { [A]: id, [B]: reserved.connectionId } });
    const before = JSON.stringify([...docs]);
    expect(await ask(B)).toEqual({ endpointId: input.endpointId, url: reserved.url });
    expect(await ask(A)).toEqual({ endpointId: "we_old", url: `https://tip.live.tips/stripe/webhook/${id}` });
    expect(JSON.stringify([...docs])).toBe(before);
    expect(stripeCalls).not.toHaveBeenCalled();
  });

  it("follows the setting that the registration follows", async () => {
    vi.stubEnv("STRIPE_WEBHOOK_BASE", "https://staging.example.test/hook/");
    const { reserved } = await connect(A);
    expect(reserved.url).toBe(`https://staging.example.test/hook/${reserved.connectionId}`);
    expect((await ask(A))!.url).toBe(reserved.url);
  });

  it("names nothing without a webhook, without a connection and after a disconnect", async () => {
    expect(await ask(A)).toBeNull();
    await seedStoredKey(A);
    expect(await ask(A)).toBeNull();
    await connect(A);
    expect(await ask(A)).not.toBeNull();
    await stripeDisconnectHandler(call({ bandId: A }));
    expect(await ask(A)).toBeNull();
  });

  it("tells nobody else, no revoked session, and refuses other fields", async () => {
    await connect(A);
    const other = { auth: { uid: "uid_other", token: { auth_time: NOW / 1000 } }, data: { bandId: A } } as never;
    expect(await stripeWebhookAddressHandler(other)).toEqual({ webhook: null });
    await expect(stripeWebhookAddressHandler({ data: { bandId: A } } as never)).rejects.toMatchObject({ code: "unauthenticated" });
    await expect(stripeWebhookAddressHandler(call({ bandId: A, key: "x" }))).rejects.toMatchObject({ code: "invalid-argument" });
    docs.set(`users/${UID}/private/security`, { sessionsValidAfterMs: NOW + MIN });
    await expect(ask(A)).rejects.toMatchObject({ code: "unauthenticated" });
  });
});

describe("taking a connection away", () => {
  it("stripeDisconnect removes it and names the endpoint that stays", async () => {
    const { connectionId, input, secret } = await connect(A);
    expect(await stripeDisconnectHandler(call({ bandId: A, deactivateLink: true })))
      .toEqual({ ok: true, strandedEndpoints: [input.endpointId] });
    expect(statusOf(A)).toBeUndefined();
    expect(paths("stripeConnections/")).toEqual([]);
    expect((await deliver(connectionId, secret, checkout("cs_1", NOW))).status).toBe(404);
    expect(stripeCalls).not.toHaveBeenCalled();
  });

  it("stripeDisconnect leaves a connection made meanwhile, whatever it found itself", async () => {
    for (const stored of [true, false]) {
      resetDocs();
      docs.set(bandPath(A), { name: "A" });
      if (stored) await seedStoredKey(A, { webhookEndpointId: "we_old" });
      // Another device connects after the lookup, before the traces are cleared.
      let during: Awaited<ReturnType<typeof connect>> | null = null;
      const run = fakeDb.runTransaction.bind(fakeDb);
      const spy = vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce(async (fn) => {
        during = await connect(A);
        return run(fn);
      });
      expect(await stripeDisconnectHandler(call({ bandId: A }))).toEqual({ ok: true, strandedEndpoints: stored ? ["we_old"] : [] });
      spy.mockRestore();
      const { connectionId, input, secret } = during!;
      expect(pointer()[A]).toBe(connectionId);
      expect(statusOf(A)).toMatchObject({ connectionId, endpointId: input.endpointId });
      expect(paths("stripeConnections/")).toEqual([`stripeConnections/${connectionId}`]);
      expect(docs.get(`${bandPath(A)}/secrets/v1`) ?? {}).not.toHaveProperty("stripeKeyDeletedAtMs");
      expect((await deliver(connectionId, secret, checkout("cs_1", NOW))).status).toBe(200);
      // The next disconnect is about this one, and removes it.
      await stripeDisconnectHandler(call({ bandId: A }));
      expect(pointer()).toEqual({});
      expect(statusOf(A)).toBeUndefined();
    }
  });

  it("stripeDisconnect of a named connection leaves another one alone, here and at Stripe (TIP-63)", async () => {
    const old = await connect(A);
    for (const now of ["device", "server"]) {
      if (now === "device") await connect(A);
      else {
        resetDocs();
        docs.set(bandPath(A), { name: "A" });
        await seedStoredKey(A, { webhookEndpointId: "we_1" });
      }
      const before = JSON.stringify([...docs]);
      await expect(stripeDisconnectHandler(call({ bandId: A, connectionId: old.connectionId, deactivateLink: true })))
        .rejects.toMatchObject({ code: "aborted", details: { reason: "replaced" } });
      expect(JSON.stringify([...docs]), now).toBe(before);
      expect(stripeCalls).not.toHaveBeenCalled();
    }
  });

  it("stripeDisconnect removes the connection it names, and answers a repeated call the same way", async () => {
    const { connectionId, input } = await connect(A);
    const ask = () => stripeDisconnectHandler(call({ bandId: A, connectionId }));
    expect(await ask()).toEqual({ ok: true, strandedEndpoints: [input.endpointId] });
    expect(statusOf(A)).toBeUndefined();
    expect(paths("stripeConnections/")).toEqual([]);
    expect(await ask()).toEqual({ ok: true, strandedEndpoints: [] });
  });

  it("stripeDisconnect refuses a connection id that is none, and changes nothing", async () => {
    await connect(A);
    const before = JSON.stringify([...docs]);
    for (const connectionId of [7, "", {}]) {
      await expect(stripeDisconnectHandler(call({ bandId: A, connectionId }))).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(JSON.stringify([...docs])).toBe(before);
  });

  it("stripeDisconnect clears what a half-finished one left behind", async () => {
    await connect(A);
    const connectionId = pointer()[A];
    docs.delete(`stripeConnections/${connectionId}`);
    await stripeDisconnectHandler(call({ bandId: A, connectionId }));
    expect(pointer()).toEqual({});
    expect(statusOf(A)).toBeUndefined();
  });

  it("bandDeleted removes the connection without calling Stripe", async () => {
    await connect(A);
    docs.delete(bandPath(A));
    await bandDeletedHandler({ params: { uid: UID, bandId: A }, data: undefined } as never);
    expect(paths("stripeConnections/")).toEqual([]);
    expect(paths("/stripeLedger/")).toEqual([]);
    expect(stripeCalls).not.toHaveBeenCalled();
  });

  const secretsWritten = () => bandSecretsWrittenHandler({ params: { uid: UID, bandId: A, docId: "v1" } } as never);
  const secrets = `${bandPath(A)}/secrets/v1`;

  it("bandSecretsWritten leaves a moved band alone: a key, a tombstone, no document (scenario 32)", async () => {
    const { connectionId } = await connect(A);
    for (const data of [{ stripeKey: KEY }, { stripeKeyDeletedAtMs: 1 }, null]) {
      if (data === null) docs.delete(secrets);
      else docs.set(secrets, data);
      const before = structuredClone([...docs.keys()]);
      await secretsWritten();
      expect([...docs.keys()]).toEqual(before);
      expect(pointer()[A]).toBe(connectionId);
    }
  });
});

describe("the pure rules", () => {
  it("webhookUrlFor joins the base and the connection, trailing slashes or not", () => {
    for (const base of ["https://tip.live.tips/stripe/webhook", "https://tip.live.tips/stripe/webhook///"]) {
      expect(webhookUrlFor(base, "abc123")).toBe("https://tip.live.tips/stripe/webhook/abc123");
    }
  });

  const set = (startMs: number, endMs: number, extra: Partial<SetWindow> = {}): SetWindow =>
    ({ sessionId: `s${startMs}`, startMs, endMs, running: false, settling: false, ...extra });

  it("setAt: the set that contains the moment, or one that began within the minute after", () => {
    const sets = [set(100_000, 200_000), set(230_000, 400_000)];
    expect(setAt(sets, 150_000)?.set.startMs).toBe(100_000);
    expect(setAt(sets, 200_000)).toMatchObject({ exact: true });
    expect(setAt(sets, 210_000)).toMatchObject({ exact: false, set: { startMs: 230_000 } });
    expect(setAt(sets, 39_999)).toBeNull();
    expect(setAt(sets, 400_001)).toBeNull();
  });

  it("setAt: five minutes for the running set, and never past an earlier set", () => {
    const running = set(600_000, Infinity, { running: true });
    expect(setAt([running], 300_000)).toMatchObject({ exact: false });
    expect(setAt([running], 299_999)).toBeNull();
    expect(setAt([set(100_000, 400_000), running], 350_000)?.set.startMs).toBe(100_000);
    expect(setAt([set(500_000, 550_000), running], 460_000)?.set.startMs).toBe(500_000);
  });

  it("chooseTapBand prefers a set that contains the tap to one that began just after", () => {
    expect(chooseTapBand([
      { bandId: "x", connectedAtMs: 1, sets: [set(110_000, Infinity)] },
      { bandId: "y", connectedAtMs: 2, sets: [set(0, 100_000)] },
    ], 90_000)).toBe("y");
  });

  it("lateTipUpdate counts on from the jars filled before the size changed", () => {
    const set = { currency: "eur", goalMinor: 100, capacityMinor: 1_000, bankedMinor: 130, bankedJars: 2,
      tips: [{ id: "a", amountMinor: 160, currency: "eur" }] };
    const tip = (amountMinor: number) => ({ id: "b", amountMinor, currency: "eur" });
    expect(lateTipUpdate(set, tip(900), 5)).not.toHaveProperty("bankedJars");
    expect(lateTipUpdate(set, tip(1_000), 5)).toMatchObject({ bankedMinor: 1_130, bankedJars: 3 });
  });

  it("lateTipUpdate leaves filled jars alone when currencies are mixed", () => {
    const update = lateTipUpdate(
      { currency: "eur", goalMinor: 100, tips: [{ id: "a", amountMinor: 90, currency: "gbp" }] },
      { id: "b", amountMinor: 90, currency: "eur", updatedAtMs: 1 }, 5,
    )!;
    expect(update).not.toHaveProperty("bankedJars");
    expect((update["tips"] as object[])[1]).toEqual({ id: "b", amountMinor: 90, currency: "eur" });
  });
});
