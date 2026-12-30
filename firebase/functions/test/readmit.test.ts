/// readmitDevice: a device the artist signed out may stay after a new sign-in
/// with Google or Apple, and after nothing else. The sign-outs here are the real
/// handlers, over the shared in-memory Firestore, on a clock the test sets.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { docs, duringNextTransaction, resetDocs } from "./fake-firestore";

vi.mock("../src/store", async (original) => ({
  ...(await original<typeof import("../src/store")>()),
  db: () => fakeDb,
}));
vi.mock("../src/params", () => ({ IP_HASH_SALT: { value: () => "test-salt" } }));
vi.mock("firebase-admin/auth", () => ({
  getAuth: () => ({ createCustomToken: async () => "caller-token", revokeRefreshTokens: async () => {} }),
}));

import { fakeDb } from "./fake-firestore";
import { readmitDeviceHandler, revokeAllOtherDevicesHandler, revokeDeviceHandler } from "../src/devices";

const UID = "uid_artist";
const A = "device-a";
const B = "device-b";
const entry = () => docs.get(`users/${UID}/devices/${B}`);
const validAfterMs = () => docs.get(`users/${UID}/private/security`)?.["sessionsValidAfterMs"];

/** A clock time of the test's day, in milliseconds. */
const at = (time: string) => Date.parse(`2030-01-01T${time}Z`);
const seconds = (time: string) => Math.floor(at(time) / 1000);

type Token = Record<string, unknown>;
const direct = (provider: string, time: string): Token =>
  ({ auth_time: seconds(time), firebase: { sign_in_provider: provider } });
/** The web app's session: the token was made after a sign-in at [signedIn]. */
const web = (signedIn: string, session = signedIn, provider = "google.com"): Token =>
  ({ ...direct("custom", session), signedInWith: provider, signedInAtS: seconds(signedIn) });

const request = (token: Token, data: object) => ({ auth: { uid: UID, token }, data, rawRequest: {} }) as never;
/** A session from a custom token has seen the last sign-out, unless [token] says something else. */
const seen = (token: Token): Token =>
  (token["firebase"] as Token)["sign_in_provider"] === "custom" ? { seenValidAfterMs: validAfterMs() ?? 0, ...token } : token;
const readmit = (token: Token, deviceId: unknown = B) => readmitDeviceHandler(request(seen(token), { deviceId }));

const signOutB = async (time: string) => {
  vi.setSystemTime(at(time));
  await revokeDeviceHandler(request(direct("google.com", time), { deviceId: B }));
};
const signOutOthers = async (time: string) => {
  vi.setSystemTime(at(time));
  // It waits for the next second before it answers.
  const done = revokeAllOtherDevicesHandler(request(direct("google.com", time), { currentDeviceId: A }));
  await vi.advanceTimersByTimeAsync(1000);
  expect(await done).toMatchObject({ unfinished: false });
};

beforeEach(() => {
  resetDocs();
  vi.useFakeTimers();
  for (const id of [A, B]) docs.set(`users/${UID}/devices/${id}`, { name: id, platform: "web", revoked: false });
});
afterEach(() => { vi.useRealTimers(); });

async function staysOut(token: Token): Promise<void> {
  const before = entry();
  expect(before).toMatchObject({ revoked: true });
  expect(await readmit(token)).toEqual({ signedOut: true });
  expect(entry()).toBe(before);
}

describe.each([
  ["Sign out everywhere else", signOutOthers],
  ["the sign-out of this one device", signOutB],
])("after %s", (_, signOut) => {
  beforeEach(() => signOut("12:00:00.500"));

  it.each([
    ["Google in the app", direct("google.com", "12:01:00")],
    ["Apple in the app", direct("apple.com", "12:01:00")],
    ["Google on the web", web("12:01:00", "12:01:05")],
    ["Apple on the web", web("12:01:00", "12:01:05", "apple.com")],
    ["Google in the next second", direct("google.com", "12:00:01")],
  ])("a new sign-in clears the mark: %s", async (_name, token) => {
    expect(await readmit(token)).toEqual({ signedOut: false });
    expect(entry()).toEqual({ name: B, platform: "web", revoked: false });
  });

  it.each([
    ["the sign-in is older than the last sign-out", direct("google.com", "11:59:00")],
    ["the same second counts as older", direct("google.com", "12:00:00")],
    ["on the web, the sign-in is older than the last sign-out", web("11:59:00", "12:01:00")],
    ["on the web, the same second counts as older", web("12:00:00", "12:01:00")],
    ["\"Add device\" is no sign-in with Google or Apple", direct("custom", "12:01:00")],
    ["a guest", direct("anonymous", "12:01:00")],
    ["another provider in the note", web("12:01:00", "12:01:05", "password")],
    ["a note without a time", { ...direct("custom", "12:01:00"), signedInWith: "google.com" }],
    ["a note in a guest's token", { ...web("12:01:00"), firebase: { sign_in_provider: "anonymous" } }],
    ["a session without a time", { ...web("12:01:00"), auth_time: undefined }],
  ])("stays out: %s", (_name, token) => staysOut(token));

  it("a mark that lands late is cleared again", async () => {
    const mark = entry()!;
    const token = web("12:01:00");
    expect(await readmit(token)).toEqual({ signedOut: false });
    docs.set(`users/${UID}/devices/${B}`, mark);
    expect(await readmit(token)).toEqual({ signedOut: false });
    expect(entry()!["revoked"]).toBe(false);
  });
});

describe("two sign-outs", () => {
  it("stays out: the sign-in is newer than the mark and older than the last sign-out", async () => {
    await signOutB("12:00:00");
    await signOutOthers("12:20:00");
    // The second one leaves the time of the first mark.
    expect(entry()!["revokedAtMs"]).toBe(at("12:00:00"));
    await staysOut(web("12:10:00", "12:30:00"));
    expect(await readmit(web("12:31:00"))).toEqual({ signedOut: false });
  });

  it("stays out: \"Sign out everywhere else\" lands while the device asks", async () => {
    await signOutB("12:00:00");
    duringNextTransaction(() => signOutOthers("12:20:00"));
    await staysOut(direct("google.com", "12:10:00"));
    expect(validAfterMs()).toBe(at("12:20:00"));
  });
});

describe("without a usable mark", () => {
  it("a mark without a time stays", async () => {
    docs.set(`users/${UID}/devices/${B}`, { revoked: true });
    await staysOut(direct("google.com", "12:01:00"));
  });

  it.each(["custom", "anonymous", "google.com"])("a device that is not marked may stay: %s", async (provider) => {
    const before = entry();
    expect(await readmit(direct(provider, "12:01:00"))).toEqual({ signedOut: false });
    expect(entry()).toBe(before);
  });

  it("a device without an entry may stay, and gets none", async () => {
    expect(await readmit(direct("google.com", "12:01:00"), "device-new")).toEqual({ signedOut: false });
    expect(docs.has(`users/${UID}/devices/device-new`)).toBe(false);
  });

  // "Add device" may clear the mark while the ended session still asks.
  it.each([["11:59:00", true], ["12:01:00", false]])("a session from %s, after the others were signed out at 12:00", async (time, signedOut) => {
    await signOutOthers("12:00:00");
    docs.set(`users/${UID}/devices/${B}`, { revoked: false });
    const before = entry();
    expect(await readmit(direct("custom", time))).toEqual({ signedOut });
    expect(entry()).toBe(before);
  });
});

describe("the token's own sessionsValidAfterMs", () => {
  const T = at("12:00:00.500");
  beforeEach(() => signOutOthers("12:00:00.500"));

  it.each([
    ["older than the account's", { seenValidAfterMs: T - 1 }],
    ["not a number", { seenValidAfterMs: String(T) }],
    ["missing in a session from a custom token", { seenValidAfterMs: undefined }],
  ])("%s: the session stays out, and nothing is written", async (_name, claims) => {
    const token = { ...web("12:01:00"), ...claims };
    await staysOut(token);
    docs.set(`users/${UID}/devices/${B}`, { revoked: false });
    const before = entry();
    expect(await readmit(token)).toEqual({ signedOut: true });
    expect(entry()).toBe(before);
  });

  it("equal to the account's: the mark is cleared", async () => {
    expect(await readmit({ ...web("12:01:00"), seenValidAfterMs: T })).toEqual({ signedOut: false });
    expect(entry()).toMatchObject({ revoked: false });
  });
});

describe("who may ask", () => {
  it("nobody without a session", async () => {
    await expect(readmitDeviceHandler({ data: { deviceId: B }, rawRequest: {} } as never))
      .rejects.toMatchObject({ code: "unauthenticated" });
  });

  it.each([undefined, "", "a/b", 7])("not with the device id %s", async (deviceId) => {
    await expect(readmitDeviceHandler(request(direct("google.com", "12:01:00"), { deviceId })))
      .rejects.toMatchObject({ code: "invalid-argument" });
  });
});
