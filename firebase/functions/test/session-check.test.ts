/// Which sessions may use an account after "Sign out everywhere else". The
/// handlers and the sign-out are the real ones, over the shared in-memory
/// Firestore, on a clock the test sets. A session here has the fields of a custom
/// token and the provider "custom".

import { Timestamp } from "firebase-admin/firestore";
import type { CallableRequest } from "firebase-functions/v2/https";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { sha256Hex } from "../src/auth";
import { docs, resetDocs } from "./fake-firestore";

vi.mock("../src/store", async (original) => ({
  ...(await original<typeof import("../src/store")>()),
  db: () => fakeDb,
}));
vi.mock("../src/params", async (original) => ({
  ...(await original<typeof import("../src/params")>()),
  IP_HASH_SALT: { value: () => "test-salt" },
}));
const { createCustomToken } = vi.hoisted(() => ({
  createCustomToken: vi.fn<(uid: string, claims: object) => Promise<string>>(),
}));
vi.mock("firebase-admin/auth", () => ({
  getAuth: () => ({ createCustomToken, revokeRefreshTokens: async () => {}, deleteUser: async () => {} }),
}));

import { fakeDb } from "./fake-firestore";
import { deleteAccountHandler } from "../src/account";
import {
  collectLinkTokenHandler,
  confirmLinkCodeHandler,
  createLinkCodeHandler,
  requireFreshSession,
  revokeAllOtherDevicesHandler,
  revokeDeviceHandler,
} from "../src/devices";
import { mintSessionTokenHandler } from "../src/session-token";
import { stripeProxyHandler } from "../src/stripe-proxy";

const UID = "uid_artist";
const CODE = "A".repeat(22);
const NONCE = "n".repeat(22);
const SECURITY = `users/${UID}/private/security`;

/** A clock time of the test's day, in milliseconds. */
const at = (time: string) => Date.parse(`2030-01-01T${time}Z`);
const PRESSED = at("12:00:00.500");

type Token = Record<string, unknown>;
const session = (claims: object, time = "12:01:00", provider: string | undefined = "custom"): Token =>
  ({ ...claims, auth_time: Math.floor(at(time) / 1000), firebase: { sign_in_provider: provider } });
const request = (token: Token | null, data: object = {}) => ({
  auth: token === null ? undefined : { uid: UID, token },
  data,
  rawRequest: { headers: {}, socket: { remoteAddress: "203.0.113.7" } },
}) as unknown as CallableRequest;

/** "Sign out everywhere else" at [time]. Returns the fields of the caller's new token. */
async function press(time: string, token: Token = session({}, time, "google.com")): Promise<object> {
  vi.setSystemTime(at(time));
  const done = revokeAllOtherDevicesHandler(request(token, { currentDeviceId: "device-a" }));
  done.catch(() => {});
  // It waits for the next second before it answers.
  await vi.advanceTimersByTimeAsync(1000);
  expect(await done).toMatchObject({ unfinished: false });
  return lastClaims();
}
const lastClaims = () => createCustomToken.mock.lastCall![1];
const check = (token: Token) => requireFreshSession(fakeDb as never, UID, request(token));
const REFUSED = { code: "unauthenticated" };

function seedCode(status: string, time: string) {
  docs.set(`linkCodes/${CODE}`, {
    uid: UID, status, attempts: 1, createdAtMs: at(time), confirmedAtMs: at(time),
    expiresAt: Timestamp.fromMillis(at("23:00:00")), redeemNonceHash: sha256Hex(NONCE),
  });
}
const collect = () => collectLinkTokenHandler(request(null, { code: CODE, nonce: NONCE }));

beforeEach(() => {
  resetDocs();
  vi.useFakeTimers();
  vi.setSystemTime(at("11:00:00"));
  createCustomToken.mockReset();
  createCustomToken.mockResolvedValue("a-token");
  docs.set(`users/${UID}/devices/device-a`, { name: "a", platform: "web", revoked: false });
});
afterEach(() => { vi.useRealTimers(); });

describe("requireFreshSession", () => {
  it.each([
    ["with a number", { seenValidAfterMs: 0 }], ["without one", {}],
  ])("an account that never signed out others lets every session in: %s", async (_name, claims) => {
    expect(await check(session(claims))).toBe(0);
    expect(await check(session(claims, "12:01:00", "password"))).toBe(0);
  });

  describe("the session has a number", () => {
    beforeEach(() => press("12:00:00.500"));

    it.each([["equal to", PRESSED], ["higher than", PRESSED + 1]])("%s the account's: it gets the account's value", async (_name, seenValidAfterMs) => {
      expect(await check(session({ seenValidAfterMs }))).toBe(PRESSED);
    });

    it.each([
      ["older than the account's", PRESSED - 1], ["0", 0], ["a text", String(PRESSED)], ["null", null], ["true", true],
    ])("%s: refused, whatever the provider", async (_name, seenValidAfterMs) => {
      for (const provider of ["custom", "google.com", "anonymous"]) {
        await expect(check(session({ seenValidAfterMs }, "12:01:00", provider))).rejects.toMatchObject(REFUSED);
      }
    });

    it("the account's, but auth_time is older: refused", async () => {
      await expect(check(session({ seenValidAfterMs: PRESSED }, "11:59:00"))).rejects.toMatchObject(REFUSED);
    });
  });

  describe("the session has no number", () => {
    const providers = ["custom", "password", "google.com", "apple.com", "anonymous", "another", undefined];
    const direct = ["google.com", "apple.com", "anonymous"];
    // A parameter default would turn undefined into "custom".
    const without = (provider: string | undefined, time?: string): Token =>
      ({ ...session({}, time), firebase: { sign_in_provider: provider } });

    it.each(providers)("seenRequiredAfterMs is equal to sessionsValidAfterMs: %s", async (provider) => {
      await press("12:00:00.500");
      if (direct.includes(provider!)) expect(await check(without(provider))).toBe(PRESSED);
      else await expect(check(without(provider))).rejects.toMatchObject(REFUSED);
    });

    it.each(providers)("seenRequiredAfterMs is missing or another one: %s passes with a new auth_time only", async (provider) => {
      for (const other of [{}, { seenRequiredAfterMs: PRESSED - 5000 }]) {
        docs.set(SECURITY, { sessionsValidAfterMs: PRESSED, ...other });
        expect(await check(without(provider))).toBe(PRESSED);
        await expect(check(without(provider, "11:59:00"))).rejects.toMatchObject(REFUSED);
      }
    });
  });
});

describe("the token's number against the account's", () => {
  const CALLS: [string, (token: Token) => Promise<unknown>][] = [
    ["mintSessionToken", (token) => mintSessionTokenHandler(request(token))],
    ["createLinkCode", (token) => createLinkCodeHandler(request(token))],
    ["confirmLinkCode", (token) => confirmLinkCodeHandler(request(token, { code: CODE }))],
    ["revokeDevice", (token) => revokeDeviceHandler(request(token, { deviceId: "device-a" }))],
    ["revokeAllOtherDevices", (token) => revokeAllOtherDevicesHandler(request(token, { currentDeviceId: "device-b" }))],
    ["deleteAccount", (token) => deleteAccountHandler(request(token))],
    ["stripeProxy", (token) => stripeProxyHandler(request(token, { bandId: "acc_band1", op: "listEvents", params: {} }))],
  ];
  const SOURCES: [string, () => Promise<unknown>][] = [
    ["mintSessionToken", () => mintSessionTokenHandler(request(session({}, "11:00:00", "google.com")))],
    ["collectLinkToken", () => { seedCode("confirmed", "11:00:00"); return collect(); }],
    ["revokeAllOtherDevices", () => press("11:00:00")],
  ];

  for (const [source, make] of SOURCES) {
    it.each(CALLS)(`older, in a token of ${source}: %s refuses and writes nothing`, async (_name, call) => {
      await make();
      const older = lastClaims();
      await press("12:00:00.500");
      seedCode("claimed", "12:00:30");
      vi.setSystemTime(at("12:01:00"));
      const before = new Map(docs);
      const tokens = createCustomToken.mock.calls.length;
      await expect(call(session(older))).rejects.toMatchObject(REFUSED);
      expect(new Map(docs)).toEqual(before);
      expect(createCustomToken).toHaveBeenCalledTimes(tokens);
    });
  }

  it.each(CALLS)("equal: %s does not refuse the session", async (_name, call) => {
    const claims = await press("12:00:00.500");
    seedCode("claimed", "12:00:30");
    vi.setSystemTime(at("12:01:00"));
    const answer = call(session(claims)).then(() => "done", (e: { code?: string }) => e.code);
    await vi.advanceTimersByTimeAsync(1000);
    expect(["done", "failed-precondition", "not-found"]).toContain(await answer);
  });

  it("the sign-out is written while mintSessionToken makes the token: it carries the value read before", async () => {
    createCustomToken.mockImplementationOnce(async () => { await press("12:00:00.500"); return "a-token"; });
    await mintSessionTokenHandler(request(session({}, "11:00:00", "google.com")));
    const [, claims] = createCustomToken.mock.calls[0]!;
    expect(claims).toMatchObject({ seenValidAfterMs: 0 });
    await expect(check(session(claims))).rejects.toMatchObject(REFUSED);
  });

  it("the sign-out is written while collectLinkToken makes the token: nobody gets it", async () => {
    seedCode("confirmed", "11:00:00");
    createCustomToken.mockImplementationOnce(async () => { await press("12:00:00.500"); return "a-token"; });
    await expect(collect()).rejects.toMatchObject({ code: "failed-precondition" });
    expect(createCustomToken.mock.calls[0]![1]).toEqual({ seenValidAfterMs: 0 });
  });
});

describe("the device that signed out the others", () => {
  it("goes on with its new token at once, and again after a second press", async () => {
    const first = session(await press("12:00:00.500"), "12:00:01");
    expect(await check(first)).toBe(PRESSED);

    const second = session(await press("12:00:05.250", first), "12:00:06");
    expect(await check(second)).toBe(at("12:00:05.250"));
    await expect(check(first)).rejects.toMatchObject(REFUSED);
  });

  it("makes tokens that hold, too", async () => {
    const own = session(await press("12:00:00.500"));
    await mintSessionTokenHandler(request(own));
    expect(lastClaims()).toEqual({ seenValidAfterMs: PRESSED });
    seedCode("confirmed", "12:00:30");
    await collect();
    expect(lastClaims()).toEqual({ seenValidAfterMs: PRESSED });
    expect(await check(session(lastClaims()))).toBe(PRESSED);
  });
});
