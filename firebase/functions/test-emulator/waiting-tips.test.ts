/// A page moves into an account while fans send tips on it, against real
/// Firestore: transactions that meet are what a fake cannot show. The handlers
/// run in this process, because the fans need a Turnstile that says yes.

import { randomBytes } from "node:crypto";
import { Timestamp } from "firebase-admin/firestore";
import { expect, it, vi } from "vitest";

vi.mock("../src/turnstile", () => ({ verifyTurnstile: async () => true }));
vi.mock("../src/params", async (original) => ({
  ...(await original<object>()),
  IP_HASH_SALT: { value: () => "test-salt" },
  TURNSTILE_SECRET: { value: () => "test-secret" },
  TURNSTILE_SITE_KEY: { value: () => "test-sitekey" },
}));
// All fans here have one address, which would be the only thing they wait for.
vi.mock("../src/store", async (original) => ({ ...(await original<object>()), bumpQuota: async () => true }));

import { sha256Hex } from "../src/auth";
import { claimJarHandler } from "../src/jars";
import { db } from "../src/store";
import { tipHandler } from "../src/tip";
import { MOVE_TERMS_VERSION } from "../src/waiting-tips";

const SECRET = "secret-of-the-page";

async function fanTips(jarId: string, name: string): Promise<string> {
  const res = { status: vi.fn(() => res), set: () => res, send: () => {} };
  await tipHandler({
    path: `/t/${jarId}/tips`, method: "POST", protocol: "https",
    get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
    rawBody: Buffer.from(JSON.stringify({ method: "revolut", amountMinor: 500, name, message: "", turnstileToken: "tok" })),
    headers: { "x-forwarded-for": "203.0.113.9, 216.239.36.53" }, socket: { remoteAddress: "169.254.8.129" },
  } as never, res as never);
  expect(res.status).toHaveBeenCalledWith(200);
  return name;
}

async function moveUnderLoad(round: number) {
  const jarId = randomBytes(13).toString("hex");
  const uid = `uid_${jarId}`;
  const jar = db().doc(`jars/${jarId}`);
  await jar.set({
    profile: { artistName: "Ana", message: "", currency: "eur", methods: { revolutUsername: "ana" } },
    ownerUid: null, readerUids: [], createdAtMs: 0, lastSeenDay: 0, tipsDay: 0, tipsToday: 0, tipsTotal: 0,
    expiresAt: Timestamp.fromMillis(Date.now() + 86_400_000),
  });
  await db().doc(`users/${uid}`).set({ termsAcceptance: { version: MOVE_TERMS_VERSION, language: "en" } });
  await jar.collection("private").doc("auth").set({ secretHash: sha256Hex(SECRET) });
  const claim = () => claimJarHandler({
    auth: { uid, token: {} }, data: { jarId, secret: SECRET, owned: true, bandId: "band_a" },
  } as never);
  const later = async <T>(ms: number, run: () => Promise<T>) => {
    await new Promise((done) => setTimeout(done, ms));
    return run();
  };

  const sent = [await fanTips(jarId, "waits 1"), await fanTips(jarId, "waits 2")];
  // Two devices of the account open at once, and three fans tip around it.
  const [, , ...during] = await Promise.all([
    later(10, claim), later(10 + round, claim),
    fanTips(jarId, "now 1"), later(5 + round, () => fanTips(jarId, "now 2")), later(10 + 3 * round, () => fanTips(jarId, "now 3")),
  ]);
  sent.push(...during);

  // Before any further claim: nothing may count on the app opening again.
  expect((await jar.collection("pendingTips").get()).size).toBe(0);
  const account = await db().collection(`users/${uid}/bands/band_a/relayTips`).get();
  expect(account.docs.map((tip) => tip.get("name") as string).sort()).toEqual(sent.sort());
}

it("every tip is in the account once, whenever it was sent", async () => {
  for (let batch = 0; batch < 2; batch++) {
    await Promise.all([0, 1, 2, 3].map((i) => moveUnderLoad(batch * 16 + i)));
  }
});
