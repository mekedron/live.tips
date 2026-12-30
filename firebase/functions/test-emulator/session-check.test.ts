/// What a session may do after "Sign out everywhere else", against the emulators:
/// real sign-ins and tokens, the functions over HTTP and Firestore with its rules.
/// What only this can show: the field of mintToken reaches both the rules and the
/// functions, and stays after a refresh.

import { randomBytes } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { beforeEach, describe, expect, it } from "vitest";

const PROJECT = process.env["GCLOUD_PROJECT"] ?? "demo-livetips";
const FUNCTIONS = `http://127.0.0.1:${process.env["FUNCTIONS_PORT"] ?? 5001}/${PROJECT}/europe-west1`;
const AUTH = `http://${process.env["FIREBASE_AUTH_EMULATOR_HOST"] ?? "127.0.0.1:9099"}`;
const FIRESTORE = `http://${process.env["FIRESTORE_EMULATOR_HOST"] ?? "127.0.0.1:8080"}/v1/projects/${PROJECT}/databases/(default)/documents`;

const app = initializeApp({ projectId: PROJECT }, "session-check");
const db = getFirestore(app);

interface Session { idToken: string; refreshToken: string }

async function auth(path: string, body: object): Promise<any> {
  const res = await fetch(`${AUTH}/${path}?key=demo`, {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(body),
  });
  const json = await res.json();
  expect(res.status, `${path}: ${JSON.stringify(json)}`).toBe(200);
  return json;
}
const accounts = (method: string, body: object) =>
  auth(`identitytoolkit.googleapis.com/v1/accounts:${method}`, { returnSecureToken: true, ...body });

/** The answer of a function, or the status of its refusal. */
async function call(name: string, data: object, session: Session): Promise<any> {
  const res = await fetch(`${FUNCTIONS}/${name}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${session.idToken}` },
    body: JSON.stringify({ data }),
  });
  const answer = (await res.json()) as { result?: any; error?: { status: string } };
  return answer.result ?? answer.error!.status;
}
/** The HTTP status of one request to Firestore, which asks the rules. */
async function firestore(method: "GET" | "PATCH" | "DELETE", path: string, session: Session): Promise<number> {
  const res = await fetch(`${FIRESTORE}/${path}`, {
    method,
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${session.idToken}` },
    ...(method === "PATCH" ? { body: JSON.stringify({ fields: { theme: { stringValue: "dark" } } }) } : {}),
  });
  await res.text();
  return res.status;
}

const claims = (session: Session) =>
  JSON.parse(Buffer.from(session.idToken.split(".")[1]!, "base64url").toString("utf8"));
const redeem = (token: string): Promise<Session> => accounts("signInWithCustomToken", { token });
async function refreshed(session: Session): Promise<Session> {
  const json = await auth("securetoken.googleapis.com/v1/token", {
    grant_type: "refresh_token", refresh_token: session.refreshToken,
  });
  return { idToken: json.id_token, refreshToken: json.refresh_token };
}
/** What the app does for a new account name, and the session after it. */
async function renamed(session: Session, displayName: string): Promise<Session> {
  await accounts("update", { idToken: session.idToken, displayName });
  return refreshed(session);
}

let who = "";
let uid = "";
let own: Session;
const signIn = (): Promise<Session> => accounts("signInWithIdp", {
  requestUri: "http://localhost",
  postBody: `providerId=google.com&id_token=${encodeURIComponent(JSON.stringify({
    sub: who, email: `${who}@example.test`, email_verified: true,
  }))}`,
});
const tokenOf = async (session: Session): Promise<string> => (await call("mintSessionToken", {}, session)).token;
const press = async (session: Session) => {
  const answer = await call("revokeAllOtherDevices", { currentDeviceId: "a" }, session);
  expect(answer).toMatchObject({ unfinished: false });
  return redeem(answer.token);
};
const watermark = async () => (await db.doc(`users/${uid}/private/security`).get()).get("sessionsValidAfterMs");

/** The account's data and one function, for a session. */
async function works(session: Session): Promise<void> {
  expect(await firestore("GET", `users/${uid}`, session)).toBe(200);
  expect(await firestore("PATCH", `users/${uid}/settings/app`, session)).toBe(200);
  expect(await firestore("GET", `jars/${who}`, session)).toBe(200);
  expect(await firestore("GET", `jars/${who}/pendingTips/t1`, session)).toBe(200);
  expect(await call("mintSessionToken", {}, session)).toHaveProperty("token");
}
async function refused(session: Session): Promise<void> {
  expect(await firestore("GET", `users/${uid}`, session)).toBe(403);
  expect(await firestore("PATCH", `users/${uid}/settings/app`, session)).toBe(403);
  expect(await firestore("GET", `jars/${who}`, session)).toBe(403);
  expect(await firestore("GET", `jars/${who}/pendingTips/t1`, session)).toBe(403);
  expect(await firestore("DELETE", `jars/${who}/pendingTips/t1`, session)).toBe(403);
  expect(await call("mintSessionToken", {}, session)).toBe("UNAUTHENTICATED");
}

beforeEach(async () => {
  who = randomBytes(8).toString("hex");
  own = await redeem(await tokenOf(await signIn()));
  uid = claims(own).user_id;
  await seedAccount();
});

/** The account [uid] with a device and a tip page, where one tip waits. */
async function seedAccount(): Promise<void> {
  await db.doc(`users/${uid}`).set({ name: "Casey" });
  await db.doc(`users/${uid}/devices/a`).set({ name: "a", platform: "web", revoked: false });
  await db.doc(`jars/${who}`).set({ ownerUid: uid, readerUids: [uid] });
  await db.doc(`jars/${who}/pendingTips/t1`).set({ amountMinor: 500 });
}

it("the number of a token stays in the session, also after a refresh", async () => {
  expect(claims(own)).toMatchObject({ seenValidAfterMs: 0, firebase: { sign_in_provider: "custom" } });
  expect(claims(await refreshed(own))).toMatchObject({ seenValidAfterMs: 0 });

  const session = await press(own);
  expect(claims(session)["seenValidAfterMs"]).toBe(await watermark());
  expect(claims(await refreshed(session))["seenValidAfterMs"]).toBe(await watermark());
});

describe("after \"Sign out everywhere else\"", () => {
  it.each([
    ["the token's number is older than the account's", { seenValidAfterMs: 1 }],
    ["the token has no number", {}],
  ])("%s: refused", async (_name, fields) => {
    await works(own);
    await press(own);
    const session = await redeem(await getAuth(app).createCustomToken(uid, fields));
    expect(claims(session)["auth_time"] * 1000).toBeGreaterThan(await watermark());
    await refused(session);
    await refused(await refreshed(session));
  });

  it("a session from a password, which has no number: refused", async () => {
    who = randomBytes(8).toString("hex");
    const session: Session = await accounts("signUp", { email: `${who}@example.test`, password: `pw-${who}` });
    uid = claims(session).user_id;
    await seedAccount();
    expect(claims(session)).toMatchObject({ firebase: { sign_in_provider: "password" } });
    await works(session);
    await db.doc(`users/${uid}/private/security`).set({ sessionsValidAfterMs: 1, seenRequiredAfterMs: 1 });
    await refused(session);
  });

  it("the device that signed out the others goes on, also under a new name", async () => {
    const session = await press(own);
    await works(session);
    const after = await renamed(session, "Casey Fox");
    await works(after);
    await works(await press(after));
  });

  it("a new sign-in works, straight from Google and through its token", async () => {
    await press(own);
    const direct = await signIn();
    await works(direct);
    await works(await redeem(await tokenOf(direct)));
  });
});
