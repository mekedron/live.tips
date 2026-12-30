/// The way back for a signed-out device on the web, against the emulators: real
/// sign-ins, real tokens and the deployed functions over HTTP. What only this can
/// show: the note that mintSessionToken puts in a token reaches readmitDevice,
/// also after the session was refreshed.

import { randomBytes } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { beforeEach, describe, expect, it } from "vitest";

const PROJECT = process.env["GCLOUD_PROJECT"] ?? "demo-livetips";
const FUNCTIONS = `http://127.0.0.1:${process.env["FUNCTIONS_PORT"] ?? 5001}/${PROJECT}/europe-west1`;
const AUTH = `http://${process.env["FIREBASE_AUTH_EMULATOR_HOST"] ?? "127.0.0.1:9099"}`;

const db = getFirestore(initializeApp({ projectId: PROJECT }, "readmit"));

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

async function call(name: string, data: object, session: Session): Promise<any> {
  const res = await fetch(`${FUNCTIONS}/${name}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${session.idToken}` },
    body: JSON.stringify({ data }),
  });
  const answer = (await res.json()) as { result?: any; error?: unknown };
  expect(answer.error, `${name}: ${JSON.stringify(answer.error)}`).toBeUndefined();
  return answer.result;
}

const claims = (session: Session) =>
  JSON.parse(Buffer.from(session.idToken.split(".")[1]!, "base64url").toString("utf8"));
/** A sign-in in the second of a sign-out counts as older. */
const nextSecond = () => new Promise((resolve) => setTimeout(resolve, 1000 - (Date.now() % 1000)));

let who = "";
const signIn = (providerId: string): Promise<Session> => accounts("signInWithIdp", {
  requestUri: "http://localhost",
  postBody: `providerId=${providerId}&id_token=${encodeURIComponent(JSON.stringify({
    sub: who, email: `${who}@example.test`, email_verified: true,
  }))}`,
});
const redeem = (token: string): Promise<Session> => accounts("signInWithCustomToken", { token });
/** What /signin and the web app do: the page signs in, the app redeems its token. */
const signInOnTheWeb = async (providerId: string) =>
  redeem((await call("mintSessionToken", {}, await signIn(providerId))).token);
async function refreshed(session: Session): Promise<Session> {
  const json = await auth("securetoken.googleapis.com/v1/token", {
    grant_type: "refresh_token", refresh_token: session.refreshToken,
  });
  return { idToken: json.id_token, refreshToken: json.refresh_token };
}

beforeEach(() => { who = randomBytes(8).toString("hex"); });

describe.each(["google.com", "apple.com"])("a device that was signed out, with %s", (provider) => {
  let old: Session;
  const entry = async (id = "b") => (await db.doc(`users/${claims(old).user_id}/devices/${id}`).get()).data();
  const readmit = (session: Session) => call("readmitDevice", { deviceId: "b" }, session);

  beforeEach(async () => {
    old = await signInOnTheWeb(provider);
    for (const id of ["a", "b"]) {
      await db.doc(`users/${claims(old).user_id}/devices/${id}`).set({ name: id, platform: "web", revoked: false });
    }
  });

  it("comes back with a new sign-in on the web, and not with its old session", async () => {
    const { token } = await call("revokeAllOtherDevices", { currentDeviceId: "a" }, old);
    expect(await entry()).toMatchObject({ revoked: true });
    expect(await readmit(old)).toEqual({ signedOut: true });
    // The session the other device goes on with is new, but nobody signed in.
    expect(await readmit(await redeem(token))).toEqual({ signedOut: true });
    expect(await entry()).toMatchObject({ revoked: true });

    const session = await signInOnTheWeb(provider);
    expect(claims(session)).toMatchObject({
      signedInWith: provider, signedInAtS: expect.any(Number), firebase: { sign_in_provider: "custom" },
    });
    expect(await readmit(session)).toEqual({ signedOut: false });
    expect(await entry()).toEqual({ name: "b", platform: "web", revoked: false });
  });

  it("comes back with a session that was refreshed since the sign-in", async () => {
    await call("revokeDevice", { deviceId: "b" }, old);
    await nextSecond();
    const session = await refreshed(await signInOnTheWeb(provider));
    expect(await readmit(session)).toEqual({ signedOut: false });
    expect(await entry()).toMatchObject({ revoked: false });
  });

  it("comes back with a sign-in inside the app", async () => {
    await call("revokeDevice", { deviceId: "b" }, old);
    await nextSecond();
    expect(await readmit(await signIn(provider))).toEqual({ signedOut: false });
    expect(await entry()).toMatchObject({ revoked: false });
  });

  it("is out at the end when \"Sign out everywhere else\" runs at the same moment", async () => {
    await call("revokeDevice", { deviceId: "b" }, old);
    await nextSecond();
    const session = await signInOnTheWeb(provider);
    await Promise.all([call("revokeAllOtherDevices", { currentDeviceId: "a" }, old), readmit(session)]);
    expect(await entry()).toMatchObject({ revoked: true });
    expect(await readmit(session)).toEqual({ signedOut: true });
  });
});
