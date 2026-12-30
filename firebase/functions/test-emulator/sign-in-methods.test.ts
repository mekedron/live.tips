/// The kept sign-in methods against the emulators: real links and tokens, the
/// functions over HTTP and Firestore with its rules. What only this can show: the
/// id Firebase writes into a token is the one the server and the rules compare,
/// and the stored list is replaced, not merged.
///
/// The Auth emulator moves auth_time when somebody else signs in, and Firebase does
/// not. So nothing here depends on sinceMs: test/sign-in-methods.test.ts does that.

import { randomBytes } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { beforeEach, expect, it } from "vitest";

const PROJECT = process.env["GCLOUD_PROJECT"] ?? "demo-livetips";
const FUNCTIONS = `http://127.0.0.1:${process.env["FUNCTIONS_PORT"] ?? 5001}/${PROJECT}/europe-west1`;
const AUTH = `http://${process.env["FIREBASE_AUTH_EMULATOR_HOST"] ?? "127.0.0.1:9099"}`;
const FIRESTORE = `http://${process.env["FIRESTORE_EMULATOR_HOST"] ?? "127.0.0.1:8080"}/v1/projects/${PROJECT}/databases/(default)/documents`;

const app = initializeApp({ projectId: PROJECT }, "sign-in-methods");
const db = getFirestore(app);

interface Session { idToken: string; refreshToken: string }

async function accounts(method: string, body: object): Promise<Session> {
  const res = await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:${method}?key=demo`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ returnSecureToken: true, ...body }),
  });
  const json = (await res.json()) as Session;
  expect(res.status, `${method}: ${JSON.stringify(json)}`).toBe(200);
  return json;
}
/** Signs in with Google or Apple, or links it to the account of [to]. */
const provider = (kind: "google" | "apple", sub: string, to?: Session) => accounts("signInWithIdp", {
  requestUri: "http://localhost",
  postBody: `providerId=${kind}.com&id_token=${encodeURIComponent(JSON.stringify({
    sub, email: `${sub}@example.test`, email_verified: true,
  }))}`,
  ...(to && { idToken: to.idToken }),
});
const redeem = (token: string) => accounts("signInWithCustomToken", { token });

/** The answer of a function, or the reason or status of its refusal. */
async function call(name: string, data: object, session: Session): Promise<any> {
  const res = await fetch(`${FUNCTIONS}/${name}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${session.idToken}` },
    body: JSON.stringify({ data }),
  });
  const { result, error } = (await res.json()) as {
    result?: any; error?: { status: string; details?: { reason?: string } };
  };
  return error === undefined ? result : (error.details?.reason ?? error.status);
}
const readsProfile = async (session: Session) => (await fetch(`${FIRESTORE}/users/${uid}`, {
  headers: { Authorization: `Bearer ${session.idToken}` },
})).status;

let mine = "";
let theirs = "";
let uid = "";
let own: Session;
const security = async () => (await db.doc(`users/${uid}/private/security`).get()).data();
const linked = async () =>
  (await getAuth(app).getUser(uid)).providerData.map((p) => `${p.providerId} ${p.uid}`).sort();
const tokenOf = async (session: Session) => (await call("mintSessionToken", {}, session)).token as string;

/** A's account, signed in with Apple. */
beforeEach(async () => {
  mine = `mine-${randomBytes(6).toString("hex")}`;
  theirs = `theirs-${randomBytes(6).toString("hex")}`;
  own = await redeem(await tokenOf(await provider("apple", mine)));
  uid = JSON.parse(Buffer.from(own.idToken.split(".")[1]!, "base64url").toString("utf8")).user_id;
  await db.doc(`users/${uid}`).set({ name: "Casey" });
  await db.doc(`users/${uid}/devices/a`).set({ name: "a", platform: "web", revoked: false });
});

/** What the app sends: a new session, whose token names what is linked now. */
async function press(keep: object[], remove: object[]): Promise<Session> {
  own = await redeem(await tokenOf(own));
  const answer = await call("revokeAllOtherDevices", { currentDeviceId: "a", methods: { keep, remove } }, own);
  expect(answer).toMatchObject({ unfinished: false });
  return redeem(answer.token);
}

it("only a kept account reads the profile and gets a token", async () => {
  const other = await provider("google", theirs, await redeem(await tokenOf(own)));
  expect(await readsProfile(other)).toBe(200);

  own = await press([{ kind: "apple", id: mine }], [{ kind: "google", id: theirs }]);
  expect((await security())!["signInMethods"]).toEqual({
    apple: { id: mine, sinceMs: expect.any(Number) },
  });
  expect(await linked()).toEqual([`apple.com ${mine}`]);
  expect((await getAuth(app).getUser(uid)).email).toBe(`${mine}@example.test`);
  expect(await readsProfile(other)).toBe(403);
  expect(await call("mintSessionToken", {}, other)).toBe("UNAUTHENTICATED");

  const again = await provider("google", theirs, await redeem(await tokenOf(own)));
  expect(await linked()).toContain(`google.com ${theirs}`);
  for (const session of [again, await provider("google", theirs)]) {
    expect(await readsProfile(session)).toBe(403);
    expect(await call("mintSessionToken", {}, session)).toBe("method-off");
  }

  // The artist's own session and sign-in go on, and one tap clears the other away.
  expect(await readsProfile(own)).toBe(200);
  expect(await call("removeSignInMethod", { kind: "google" }, own)).toEqual({ ok: true });
  expect(await linked()).toEqual([`apple.com ${mine}`]);
  expect(await readsProfile(own)).toBe(200);
});

it("a password is removed, too, and the new session outlives the end of all others", async () => {
  const { idToken } = await redeem(await tokenOf(own));
  await accounts("update", { idToken, email: `${mine}@example.test`, password: randomBytes(12).toString("hex") });
  expect(await linked()).toHaveLength(2);
  own = await press([{ kind: "apple", id: mine }], []);
  expect(await linked()).toEqual([`apple.com ${mine}`]);
  expect((await getAuth(app).getUser(uid)).email).toBe(`${mine}@example.test`);
  expect(await readsProfile(own)).toBe(200);
  expect(await call("mintSessionToken", {}, own)).toHaveProperty("token");
});

it("a press that keeps one of two leaves one on the stored list", async () => {
  await provider("google", theirs, await redeem(await tokenOf(own)));
  own = await press([{ kind: "apple", id: mine }, { kind: "google", id: theirs }], []);
  expect(Object.keys((await security())!["signInMethods"]).sort()).toEqual(["apple", "google"]);

  own = await press([{ kind: "google", id: theirs }], [{ kind: "apple", id: mine }]);
  expect(Object.keys((await security())!["signInMethods"])).toEqual(["google"]);
  expect(await linked()).toEqual([`google.com ${theirs}`]);
  expect(await readsProfile(own)).toBe(200);
});

it("on an account with a list, a new account opens it once the server kept it", async () => {
  own = await press([{ kind: "apple", id: mine }], []);
  const google = await provider("google", theirs, own);
  expect(await call("mintSessionToken", {}, google)).toBe("method-off");

  expect(await call("keepSignInMethod", { kind: "google", id: theirs }, own)).toEqual({ listed: true });
  const list = (await security())!["signInMethods"];
  expect(list["google"].id).toBe(theirs);
  expect(list["apple"].id).toBe(mine);
  const session = await provider("google", theirs);
  expect(await readsProfile(session)).toBe(200);
  expect(await call("mintSessionToken", {}, session)).toHaveProperty("token");
});

it("an account that opens another live.tips account is refused, and nothing changes", async () => {
  await provider("google", theirs);
  own = await press([{ kind: "apple", id: mine }], []);
  const before = await security();
  expect(await call("keepSignInMethod", { kind: "google", id: theirs }, own)).toBe("in-use");
  expect(await security()).toEqual(before);
  expect(await linked()).toEqual([`apple.com ${mine}`]);
});
