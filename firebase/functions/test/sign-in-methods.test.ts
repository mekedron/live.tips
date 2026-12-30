/// The list of Google and Apple accounts that open an account: who passes with
/// it, how "Sign out everywhere else" writes it, and the two functions that
/// change it. The handlers are the real ones, over the shared in-memory
/// Firestore. The tokens are made by hand: the Auth emulator moves auth_time when
/// somebody else signs in, and Firebase does not.

import type { CallableRequest } from "firebase-functions/v2/https";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { docs, duringNextTransaction, fakeDb, resetDocs } from "./fake-firestore";

vi.mock("../src/store", async (original) => ({
  ...(await original<typeof import("../src/store")>()),
  db: () => fakeDb,
}));
vi.mock("../src/params", async (original) => ({
  ...(await original<typeof import("../src/params")>()),
  IP_HASH_SALT: { value: () => "test-salt" },
}));

interface Info { providerId: string; uid: string; email?: string }
interface User { uid: string; email?: string; providerData: Info[] }
/** Firebase's own accounts, by uid, and every call that changes something. */
const users = new Map<string, User>();
const calls: string[] = [];
let failing: Record<string, unknown> = {};
/** Runs when the sessions are ended for the nth time. */
let onEnd: (nth: number) => void = () => {};
let endedAtMs = 0;
let tokenAtMs = 0;
const auth = {
  getUser: async (uid: string) => {
    if (failing["getUser"]) throw failing["getUser"];
    return structuredClone(users.get(uid)!);
  },
  getUserByProviderUid: async (providerId: string, id: string) => {
    if (failing["getUserByProviderUid"]) throw failing["getUserByProviderUid"];
    for (const user of users.values()) {
      if (user.providerData.some((i) => i.providerId === providerId && i.uid === id)) return user;
    }
    throw Object.assign(new Error("none"), { code: "auth/user-not-found" });
  },
  updateUser: async (uid: string, change: { providersToUnlink?: string[]; email?: string }) => {
    const what = change.email === undefined ? "unlink" : "email";
    calls.push(`${what} ${JSON.stringify(change)}`);
    if (failing[what]) throw failing[what];
    const user = users.get(uid)!;
    user.providerData = user.providerData.filter((i) => !change.providersToUnlink?.includes(i.providerId));
    if (change.providersToUnlink?.includes("password")) delete user.email;
    if (change.email !== undefined) user.email = change.email;
    return { ...user };
  },
  revokeRefreshTokens: async () => {
    calls.push("end sessions");
    endedAtMs = Date.now();
    onEnd(calls.filter((c) => c === "end sessions").length);
  },
  createCustomToken: async () => {
    calls.push("token");
    tokenAtMs = Date.now();
    return "a-token";
  },
};
vi.mock("firebase-admin/auth", () => ({ getAuth: () => auth }));

import {
  createLinkCodeHandler,
  keepSignInMethodHandler,
  readmitDeviceHandler,
  removeSignInMethodHandler,
  requireFreshSession,
  revokeAllOtherDevicesHandler,
} from "../src/devices";
import { mintSessionTokenHandler } from "../src/session-token";

const UID = "uid_artist";
const SECURITY = `users/${UID}/private/security`;
const at = (time: string) => Date.parse(`2030-01-01T${time}Z`);
const NOW = at("12:00:00.500");
/** What the server writes for a method kept at [NOW]. */
const SINCE = at("12:00:00");

const google = (id = "g-anna", email?: string): Info => ({ providerId: "google.com", uid: id, ...(email && { email }) });
const apple = (id = "a-anna", email?: string): Info => ({ providerId: "apple.com", uid: id, ...(email && { email }) });
const account = (email: string | undefined, ...providerData: Info[]) =>
  users.set(UID, { uid: UID, providerData, ...(email && { email }) });
const listed = () => docs.get(SECURITY)?.["signInMethods"];
const list = (signInMethods: object) =>
  docs.set(SECURITY, { sessionsValidAfterMs: at("10:00:00"), seenRequiredAfterMs: at("10:00:00"), signInMethods });
const entry = (id: string, sinceMs = at("10:00:00")) => ({ id, sinceMs });

/** A session. Its token names the linked accounts, as Firebase's do. */
function session(provider = "custom", { time = "11:00:00", ids = undefined as object | undefined } = {}) {
  const linked = Object.fromEntries((users.get(UID)?.providerData ?? []).map((i) => [i.providerId, [i.uid]]));
  return {
    auth_time: at(time) / 1000,
    ...(provider === "custom" && { seenValidAfterMs: at("23:00:00") }),
    firebase: { sign_in_provider: provider, identities: ids ?? linked },
  };
}
type Token = ReturnType<typeof session>;
const request = (data: object, token: Token = session()) =>
  ({ auth: { uid: UID, token }, data, rawRequest: { headers: {}, socket: {} } }) as unknown as CallableRequest;
const check = (token: Token) => requireFreshSession(fakeDb as never, UID, request({}, token));
const OFF = { code: "unauthenticated", details: { reason: "method-off" } };
const refusedWith = (reason: string) => ({ code: "failed-precondition", details: { reason } });

type Marks = { keep: { kind: string; id: string }[]; remove: { kind: string; id: string }[] };
const G = { kind: "google", id: "g-anna" };
const A = { kind: "apple", id: "a-anna" };
async function press(methods?: Marks, token?: Token) {
  const done = revokeAllOtherDevicesHandler(request({ currentDeviceId: "dev-a", ...(methods && { methods }) }, token));
  done.catch(() => {});
  await vi.advanceTimersByTimeAsync(60_000);
  return done;
}

beforeEach(() => {
  resetDocs();
  users.clear();
  calls.length = 0;
  failing = {};
  onEnd = () => {};
  vi.useFakeTimers();
  vi.setSystemTime(NOW);
  vi.spyOn(console, "error").mockImplementation(() => {});
  vi.spyOn(console, "warn").mockImplementation(() => {});
  docs.set(`users/${UID}/devices/dev-a`, { revoked: false });
  docs.set(`users/${UID}/devices/dev-b`, { revoked: false });
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); });

describe("which sessions pass", () => {
  it.each(["custom", "google.com", "apple.com", "anonymous", "password"])("no list: %s passes", async (provider) => {
    await check(session(provider));
    docs.set(SECURITY, { sessionsValidAfterMs: at("10:00:00") });
    await check(session(provider));
  });

  describe("with a list", () => {
    beforeEach(() => {
      account(undefined, google(), apple());
      list({ google: entry("g-anna", at("11:00:00")) });
    });

    it("a token of ours passes, and so does the kept account from the second it was kept", async () => {
      await check(session("custom"));
      await check(session("google.com", { time: "11:00:00" }));
    });

    it("a kept Apple account passes", async () => {
      list({ apple: entry("a-anna") });
      await check(session("apple.com"));
    });

    it.each<[string, () => Token]>([
      ["another id", () => session("google.com", { ids: { "google.com": ["g-other"] } })],
      ["no id", () => session("google.com", { ids: {} })],
      ["no identities at all", () => ({ ...session(), firebase: { sign_in_provider: "google.com" } }) as never],
      ["a kind that is not on the list", () => session("apple.com")],
      ["a guest", () => session("anonymous")],
      ["the right id, signed in before it was kept", () => session("google.com", { time: "10:59:59" })],
    ])("%s: refused, with the reason", async (_name, token) => {
      await expect(check(token())).rejects.toMatchObject(OFF);
    });

    it("a password: refused, also where a session needs no number", async () => {
      docs.set(SECURITY, { sessionsValidAfterMs: at("10:00:00"), signInMethods: { google: entry("g-anna") } });
      await expect(check(session("password"))).rejects.toMatchObject(OFF);
    });

    it.each<[string, object]>([
      ["only Apple", { apple: entry("a-anna") }],
      ["another Google", { google: entry("g-anna") }],
      ["Apple and another Google", { apple: entry("a-anna"), google: entry("g-anna") }],
    ])("a new sign-in with a Google account that is not on the list: refused. The list has %s", async (_name, methods) => {
      list(methods);
      const token = session("google.com", { time: "11:59:59", ids: { "google.com": ["g-new"], "apple.com": ["a-anna"] } });
      await expect(check(token)).rejects.toMatchObject(OFF);
      await expect(mintSessionTokenHandler(request({}, token))).rejects.toMatchObject(OFF);
      expect(calls).toEqual([]);
      // Without a list every linked account counts.
      docs.set(SECURITY, { sessionsValidAfterMs: at("10:00:00") });
      await check(token);
    });

    it("an empty list takes tokens of ours only", async () => {
      list({});
      await check(session("custom"));
      await expect(check(session("google.com"))).rejects.toMatchObject(OFF);
    });

    it("a refused session gets no token, no code, and does not come back by itself", async () => {
      docs.set(`users/${UID}/devices/dev-b`, { revoked: true, revokedAtMs: at("10:30:00") });
      const token = session("apple.com");
      await expect(mintSessionTokenHandler(request({}, token))).rejects.toMatchObject(OFF);
      await expect(createLinkCodeHandler(request({}, token))).rejects.toMatchObject(OFF);
      expect(await readmitDeviceHandler(request({ deviceId: "dev-b" }, token))).toEqual({ signedOut: true });
      expect(calls).toEqual([]);
      expect(await readmitDeviceHandler(request({ deviceId: "dev-b" }, session("google.com")))).toEqual({ signedOut: false });
    });
  });
});

describe("\"Sign out everywhere else\" with the artist's choice", () => {
  beforeEach(() => { account("anna@example.test", google("g-anna", "anna@example.test"), apple()); });

  it("keeps one and removes the other, before the new session is made", async () => {
    expect(await press({ keep: [G], remove: [A] })).toEqual({
      ok: true, revokedCount: 1, unfinished: false, token: "a-token", removed: [{ kind: "apple" }],
    });
    expect(docs.get(SECURITY)).toEqual({
      sessionsValidAfterMs: NOW, seenRequiredAfterMs: NOW, signInMethods: { google: entry("g-anna", SINCE) },
    });
    expect(calls).toEqual(["end sessions", 'unlink {"providersToUnlink":["apple.com"]}', "end sessions", "token"]);
  });

  it("keeps both and unlinks nothing", async () => {
    expect(await press({ keep: [G, A], remove: [] })).toMatchObject({ removed: [] });
    expect(listed()).toEqual({ google: entry("g-anna", SINCE), apple: entry("a-anna", SINCE) });
    expect(calls).toEqual(["end sessions", "token"]);
  });

  it("replaces an earlier list as a whole", async () => {
    list({ google: entry("g-anna"), apple: entry("a-old") });
    await press({ keep: [G], remove: [A] });
    expect(listed()).toEqual({ google: entry("g-anna", SINCE) });
  });

  it("the second write carries the list too", async () => {
    // A device that disappears between the list and the write fails the first one.
    duringNextTransaction(async () => { docs.delete(`users/${UID}/devices/dev-b`); });
    expect(await press({ keep: [G], remove: [A] })).toMatchObject({ token: "a-token" });
    expect(docs.get(SECURITY)).toMatchObject({ sessionsValidAfterMs: NOW, signInMethods: { google: entry("g-anna", SINCE) } });
  });

  it.each<[string, () => void]>([
    ["has another id now", () => account(undefined, google("g-other"), apple())],
    ["is not linked any more", () => account(undefined, apple())],
  ])("a kept account %s: nothing happens", async (_name, seed) => {
    seed();
    const before = new Map(docs);
    await expect(press({ keep: [G], remove: [A] })).rejects.toMatchObject(refusedWith("methods-changed"));
    expect(new Map(docs)).toEqual(before);
    expect(calls).toEqual([]);
  });

  it("an account that appeared after the artist looked is removed and named", async () => {
    account(undefined, google(), apple("a-new", "new@example.test"));
    expect(await press({ keep: [G], remove: [] })).toMatchObject({
      unfinished: false, removed: [{ kind: "apple", email: "new@example.test" }],
    });
    expect(listed()).toEqual({ google: entry("g-anna", SINCE) });
    expect(users.get(UID)!.providerData).toEqual([google()]);
  });

  it("an account to remove that is gone already is fine", async () => {
    account(undefined, google());
    expect(await press({ keep: [G], remove: [A] })).toMatchObject({ unfinished: false, removed: [] });
    expect(listed()).toEqual({ google: entry("g-anna", SINCE) });
  });

  it("a password and a phone go, too", async () => {
    account(undefined, google(), { providerId: "password", uid: "x@example.test", email: "x@example.test" },
      { providerId: "phone", uid: "+100" });
    expect(await press({ keep: [G], remove: [] })).toMatchObject({
      unfinished: false, removed: [{ kind: "other", email: "x@example.test" }, { kind: "other" }],
    });
    expect(users.get(UID)!.providerData).toEqual([google()]);
  });

  it("something that was not kept is linked at the last look: the answer says it", async () => {
    onEnd = (nth) => { if (nth === 2) users.get(UID)!.providerData.push(apple()); };
    expect(await press({ keep: [G], remove: [A] })).toMatchObject({ unfinished: true, token: "a-token" });
  });

  it("the new session is made in a later second than the last end of the sessions", async () => {
    // The removal takes until the watermark's own second is over.
    const wait = new Promise<void>((done) => setTimeout(done, 1500));
    const updateUser = vi.spyOn(auth, "updateUser").mockImplementation(async () => { await wait; return users.get(UID)!; });
    await press({ keep: [G], remove: [A] });
    expect(updateUser).toHaveBeenCalled();
    expect(Math.floor(endedAtMs / 1000)).toBeGreaterThan(Math.floor(NOW / 1000));
    expect(Math.floor(tokenAtMs / 1000)).toBeGreaterThan(Math.floor(endedAtMs / 1000));
  });

  it("nothing kept: nothing happens", async () => {
    const before = new Map(docs);
    await expect(press({ keep: [], remove: [G, A] })).rejects.toMatchObject(refusedWith("no-method-left"));
    expect(new Map(docs)).toEqual(before);
    expect(calls).toEqual([]);
  });

  it("nothing linked, no list and no email: a guest goes on as always", async () => {
    account(undefined);
    expect(await press({ keep: [], remove: [] }, session("anonymous"))).toMatchObject({ token: "a-token", removed: [] });
    expect(listed()).toBeUndefined();
  });

  it.each<[string, () => void]>([
    ["a list", () => { account(undefined); list({ google: entry("g-anna") }); }],
    ["an empty list", () => { account(undefined); list({}); }],
    ["an email", () => account("anna@example.test")],
    ["an email and a password", () => account("x@example.test", { providerId: "password", uid: "x@example.test" })],
  ])("nothing linked, but %s: no guest, and nothing happens", async (_name, seed) => {
    seed();
    const before = new Map(docs);
    await expect(press({ keep: [], remove: [] })).rejects.toMatchObject(refusedWith("no-method-left"));
    expect(new Map(docs)).toEqual(before);
    expect(calls).toEqual([]);
  });

  it("Firebase does not say what is linked: nothing happens", async () => {
    failing = { getUser: new Error("down") };
    await expect(press({ keep: [G], remove: [A] })).rejects.toMatchObject({ code: "unavailable" });
    expect(docs.has(SECURITY)).toBe(false);
    expect(calls).toEqual([]);
  });

  it.each([{}, { keep: [G] }, { keep: [G, G], remove: [] }, { keep: [{ kind: "google" }], remove: [] },
    { keep: [{ kind: "phone", id: "1" }], remove: [] }, "both"])("a choice of another shape is refused: %j", async (methods) => {
    await expect(press(methods as never)).rejects.toMatchObject({ code: "invalid-argument" });
  });

  it("without a choice, from an installed app: an earlier list stays, and nothing is asked or unlinked", async () => {
    list({ google: entry("g-anna") });
    failing = { getUser: new Error("not to be asked") };
    expect(await press()).toMatchObject({ unfinished: false, removed: [] });
    expect(docs.get(SECURITY)).toEqual({
      sessionsValidAfterMs: NOW, seenRequiredAfterMs: NOW, signInMethods: { google: entry("g-anna") },
    });
    expect(calls).toEqual(["end sessions", "token"]);
  });

  it("without a choice on an account without a list: none is written", async () => {
    account("max@example.test", google(), apple("a-anna", "anna@example.test"));
    expect(await press()).toMatchObject({ unfinished: false, removed: [] });
    expect(docs.get(SECURITY)).toEqual({ sessionsValidAfterMs: NOW, seenRequiredAfterMs: NOW });
    expect(calls).toEqual(["end sessions", "token"]);
  });

  it("unlinking fails: the list is there, the token comes, and the answer says it", async () => {
    failing = { unlink: new Error("down") };
    expect(await press({ keep: [G], remove: [A] })).toMatchObject({ unfinished: true, token: "a-token" });
    expect(listed()).toEqual({ google: entry("g-anna", SINCE) });
  });

  it("the last look gets no answer: the answer says that something may be left", async () => {
    onEnd = (nth) => { if (nth === 2) failing = { getUser: new Error("down") }; };
    expect(await press({ keep: [G], remove: [A] })).toMatchObject({ unfinished: true, token: "a-token" });
  });

  it("another device signed this one out during the call: refused, and its list stays", async () => {
    duringNextTransaction(async () => list({ apple: entry("a-anna") }));
    // The other device's sign-out is newer than this session.
    const token = session("google.com", { time: "09:00:00" });
    await expect(press({ keep: [G], remove: [A] }, token)).rejects.toMatchObject({ code: "unauthenticated" });
    expect(listed()).toEqual({ apple: entry("a-anna") });
    expect(calls).toEqual([]);
  });

  describe("the ids in the caller's token", () => {
    beforeEach(() => { list({ google: entry("g-old"), apple: entry("a-anna") }); });

    it("another id for a kept account: nothing happens", async () => {
      const before = new Map(docs);
      await expect(press({ keep: [G], remove: [A] }, session("custom", { ids: { "google.com": ["g-old"] } })))
        .rejects.toMatchObject(refusedWith("methods-changed"));
      expect(new Map(docs)).toEqual(before);
      expect(calls).toEqual([]);
    });

    it("no id for a kept account: signed out and removed, no list, and the log names the kind only", async () => {
      expect(await press({ keep: [G], remove: [A] }, session("custom", { ids: {} }))).toMatchObject({ unfinished: false });
      expect(docs.get(SECURITY)).toEqual({ sessionsValidAfterMs: NOW, seenRequiredAfterMs: NOW });
      expect(calls).toContain('unlink {"providersToUnlink":["apple.com"]}');
      const logged = JSON.stringify(vi.mocked(console.warn).mock.calls);
      expect(logged).toContain("google");
      expect(logged).not.toContain("g-anna");
    });

    it("no id for a removed account does not matter", async () => {
      await press({ keep: [G], remove: [A] }, session("custom", { ids: { "google.com": ["g-anna"] } }));
      expect(listed()).toEqual({ google: entry("g-anna", SINCE) });
    });
  });
});

describe("the account's email", () => {
  const removeGoogle = () => press({ keep: [A], remove: [G] });
  const emails = () => calls.filter((c) => c.startsWith("email"));

  it("is the removed account's: it becomes the kept one's, after the unlink and before the token", async () => {
    account("max@example.test", google("g-anna", "max@example.test"), apple("a-anna", "anna@example.test"));
    expect(await removeGoogle()).toMatchObject({ unfinished: false });
    expect(calls).toEqual([
      "end sessions", 'unlink {"providersToUnlink":["google.com"]}',
      'email {"email":"anna@example.test","emailVerified":true}', "end sessions", "token",
    ]);
  });

  it("goes together with a password: it becomes the kept one's, in the same press", async () => {
    account("anna@example.test", { providerId: "password", uid: "anna@example.test", email: "anna@example.test" },
      apple("a-anna", "anna@example.test"));
    expect(await press({ keep: [A], remove: [] })).toMatchObject({ unfinished: false });
    expect(calls).toEqual([
      "end sessions", 'unlink {"providersToUnlink":["password"]}',
      'email {"email":"anna@example.test","emailVerified":true}', "end sessions", "token",
    ]);
  });

  it("is of no kept account, and nothing is removed: it changes, and the sessions end after it", async () => {
    account("max@example.test", apple("a-anna", "anna@example.test"));
    expect(await press({ keep: [A], remove: [] })).toMatchObject({ unfinished: false, removed: [] });
    expect(listed()).toEqual({ apple: entry("a-anna", SINCE) });
    expect(calls).toEqual([
      "end sessions", 'email {"email":"anna@example.test","emailVerified":true}', "end sessions", "token",
    ]);
  });

  it("is of a Google account that the artist did not see: that one goes too, then the email changes", async () => {
    account("max@example.test", google("g-max", "max@example.test"), apple("a-anna", "anna@example.test"));
    expect(await press({ keep: [A], remove: [] }))
      .toMatchObject({ unfinished: false, removed: [{ kind: "google", email: "max@example.test" }] });
    expect(listed()).toEqual({ apple: entry("a-anna", SINCE) });
    expect(calls).toEqual([
      "end sessions", 'unlink {"providersToUnlink":["google.com"]}',
      'email {"email":"anna@example.test","emailVerified":true}', "end sessions", "token",
    ]);
  });

  it.each<[string, string, string | undefined]>([
    ["is the kept one's already", "Anna@example.test", "anna@example.test"],
    ["stays when the kept one has none", "max@example.test", undefined],
  ])("%s: no change", async (_name, email, kept) => {
    account(email, google("g-anna", "max@example.test"), apple("a-anna", kept));
    await removeGoogle();
    expect(emails()).toEqual([]);
  });

  it("belongs to another account: it stays, and the call is finished", async () => {
    account("max@example.test", google("g-anna", "max@example.test"), apple("a-anna", "anna@example.test"));
    failing = { email: Object.assign(new Error("taken"), { code: "auth/email-already-exists" }) };
    expect(await removeGoogle()).toMatchObject({ unfinished: false, token: "a-token" });
    // Only what is on the list opens the account.
    for (const id of ["g-anna", "g-other"]) {
      const token = session("google.com", { time: "12:30:00", ids: { "google.com": [id] } });
      await expect(check(token)).rejects.toMatchObject(OFF);
    }
  });

  it("is not changed for another reason: the answer says that something is left", async () => {
    account("max@example.test", google("g-anna", "max@example.test"), apple("a-anna", "anna@example.test"));
    failing = { email: new Error("down") };
    expect(await removeGoogle()).toMatchObject({ unfinished: true, token: "a-token" });
  });
});

describe("keepSignInMethod", () => {
  const keep = (id = "g-new", token?: Token) => keepSignInMethodHandler(request({ kind: "google", id }, token));

  it("puts the account on the list from now on, also one that was on it", async () => {
    account(undefined, apple());
    list({ apple: entry("a-anna"), google: entry("g-new") });
    expect(await keep()).toEqual({ listed: true });
    expect(listed()).toEqual({ apple: entry("a-anna"), google: entry("g-new", SINCE) });
    expect(calls).toEqual([]);
  });

  it("unlinks another one of the kind, once the new one is on the list", async () => {
    account(undefined, google());
    list({ google: entry("g-anna") });
    await keep();
    expect(listed()).toEqual({ google: entry("g-new", SINCE) });
    expect(calls).toEqual(['unlink {"providersToUnlink":["google.com"]}']);
  });

  it("leaves the same one linked", async () => {
    account(undefined, google("g-new"));
    list({});
    await keep();
    expect(calls).toEqual([]);
  });

  it("does nothing on an account without a list", async () => {
    account(undefined, google());
    expect(await keep()).toEqual({ listed: false });
    expect(docs.has(SECURITY)).toBe(false);
    expect(calls).toEqual([]);
  });

  it("refuses an account that opens another one, with and without a list", async () => {
    account(undefined, google());
    users.set("uid_other", { uid: "uid_other", providerData: [google("g-new")] });
    await expect(keep()).rejects.toMatchObject(refusedWith("in-use"));
    list({ google: entry("g-anna") });
    await expect(keep()).rejects.toMatchObject(refusedWith("in-use"));
    expect(listed()).toEqual({ google: entry("g-anna") });
    expect(calls).toEqual([]);
  });

  it("refuses to replace what the session itself signed in with", async () => {
    account(undefined, google());
    list({ google: entry("g-anna") });
    await expect(keep("g-new", session("google.com"))).rejects.toMatchObject(refusedWith("own-session"));
    expect(listed()).toEqual({ google: entry("g-anna") });
  });

  it("always needs an id", async () => {
    account(undefined, google());
    list({});
    await expect(keepSignInMethodHandler(request({ kind: "google" }))).rejects.toMatchObject({ code: "invalid-argument" });
    expect(listed()).toEqual({});
  });

  it("refuses a session that does not pass", async () => {
    account(undefined, apple("a-other"));
    list({ apple: entry("a-anna") });
    await expect(keep("g-new", session("apple.com"))).rejects.toMatchObject(OFF);
    expect(listed()).toEqual({ apple: entry("a-anna") });
  });

  it("began before a sign-out and writes after it: refused", async () => {
    account(undefined, apple());
    list({ apple: entry("a-anna") });
    duringNextTransaction(async () => docs.set(SECURITY, {
      sessionsValidAfterMs: NOW, seenRequiredAfterMs: NOW, signInMethods: { apple: entry("a-anna", SINCE) },
    }));
    await expect(keep("g-new", session("apple.com"))).rejects.toMatchObject({ code: "unauthenticated" });
    expect(listed()).toEqual({ apple: entry("a-anna", SINCE) });
  });
});

describe("removeSignInMethod", () => {
  const remove = (data: object = {}, token?: Token) => removeSignInMethodHandler(request({ kind: "google", ...data }, token));
  const UNLINKED = ['unlink {"providersToUnlink":["google.com"]}'];

  it("unlinks one of two, and takes it off the list", async () => {
    account(undefined, google(), apple());
    await remove();
    expect(calls).toEqual(UNLINKED);

    account(undefined, google(), apple());
    list({ google: entry("g-anna"), apple: entry("a-anna") });
    await remove();
    expect(listed()).toEqual({ apple: entry("a-anna") });
    expect(calls).toEqual([...UNLINKED, ...UNLINKED]);
  });

  it.each<[string, () => void]>([
    ["the only one", () => account(undefined, google())],
    ["the only one on the list", () => { account(undefined, google(), apple()); list({ google: entry("g-anna") }); }],
    ["the other is on the list but not linked", () => {
      account(undefined, google());
      list({ google: entry("g-anna"), apple: entry("a-anna") });
    }],
    ["another id of the other kind is linked", () => {
      account(undefined, google(), apple("a-other"));
      list({ google: entry("g-anna"), apple: entry("a-anna") });
    }],
  ])("the last way in stays: %s", async (_name, seed) => {
    seed();
    const before = listed();
    await expect(remove()).rejects.toMatchObject(refusedWith("no-method-left"));
    expect(listed()).toEqual(before);
    expect(calls).toEqual([]);
  });

  it("the last one goes when another of the kind follows", async () => {
    account(undefined, google());
    list({ google: entry("g-anna") });
    await remove({ forReplacement: true, newId: "g-new" });
    expect(listed()).toEqual({});
    expect(calls).toEqual(UNLINKED);
  });

  it("the one that follows opens another account: nothing is removed", async () => {
    account(undefined, google());
    users.set("uid_other", { uid: "uid_other", providerData: [google("g-new")] });
    await expect(remove({ forReplacement: true, newId: "g-new" })).rejects.toMatchObject(refusedWith("in-use"));
    expect(calls).toEqual([]);
  });

  it("nobody knows whether it does: nothing is removed", async () => {
    account(undefined, google());
    failing = { getUserByProviderUid: new Error("down") };
    await expect(remove({ forReplacement: true, newId: "g-new" })).rejects.toMatchObject({ code: "unavailable" });
    expect(calls).toEqual([]);
  });

  it("one that does not open the account always goes", async () => {
    account(undefined, google("g-other"), apple());
    list({ apple: entry("a-anna") });
    await remove();
    expect(listed()).toEqual({ apple: entry("a-anna") });
    expect(calls).toEqual(UNLINKED);
  });

  it("refuses what the session itself signed in with", async () => {
    account(undefined, google(), apple());
    await expect(remove({}, session("google.com"))).rejects.toMatchObject(refusedWith("own-session"));
    expect(calls).toEqual([]);
  });

  it("two devices that remove one each at the same moment leave one", async () => {
    account(undefined, google(), apple());
    list({ google: entry("g-anna"), apple: entry("a-anna") });
    const both = await Promise.allSettled([remove(), removeSignInMethodHandler(request({ kind: "apple" }))]);
    expect(both.map((r) => r.status).sort()).toEqual(["fulfilled", "rejected"]);
    expect(Object.keys(listed() as object)).toHaveLength(1);
  });
});
