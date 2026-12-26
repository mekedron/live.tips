/// Card tips without a Stripe key on the server, against the emulators: the
/// deployed functions over HTTP, real Firestore queries, transactions and
/// triggers, and events signed the way Stripe signs them. Stripe itself is
/// never called. The numbers are the scenarios of the approved plan.
///
/// Every test signs up an artist of its own, so nothing has to be cleaned up.

import { createHmac, randomBytes } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore, type DocumentData } from "firebase-admin/firestore";
import { beforeAll, beforeEach, describe, expect, it } from "vitest";
import { run } from "./scripts-setup";

const PROJECT = process.env["GCLOUD_PROJECT"] ?? "demo-livetips";
const FUNCTIONS = `http://127.0.0.1:${process.env["FUNCTIONS_PORT"] ?? 5001}/${PROJECT}/europe-west1`;
const AUTH = `http://${process.env["FIREBASE_AUTH_EMULATOR_HOST"] ?? "127.0.0.1:9099"}`;

const MIN = 60_000;
const DAY = 24 * 60 * MIN;
const NOW = Math.floor(Date.now() / 1000) * 1000;
const LINK = "plink_Tip1";
const SONG = "plink_Song1";
const A = "band_a";
const B = "band_b";
// Assembled, never written whole (see test/stripe-hook.test.ts).
const KEY = `rk_test_51${"Stored"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;

const app = initializeApp({ projectId: PROJECT });
const db = getFirestore(app);

let uid = "";
let token = "";

async function signUp(body: object): Promise<{ uid: string; token: string }> {
  const res = await fetch(`${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`, {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ returnSecureToken: true, ...body }),
  });
  const json = (await res.json()) as { localId: string; idToken: string };
  return { uid: json.localId, token: json.idToken };
}

type Answer = { result?: any; error?: { status: string; message: string; details?: { reason?: string } } };
async function call(name: string, data: object, as = token): Promise<Answer> {
  const res = await fetch(`${FUNCTIONS}/${name}`, {
    method: "POST", headers: { "Content-Type": "application/json", Authorization: `Bearer ${as}` }, body: JSON.stringify({ data }),
  });
  return (await res.json()) as Answer;
}
async function ok(name: string, data: object): Promise<any> {
  const answer = await call(name, data);
  expect(answer.error, `${name}: ${JSON.stringify(answer.error)}`).toBeUndefined();
  return answer.result;
}

const band = (id: string) => db.doc(`users/${uid}/bands/${id}`);
const data = async (path: string): Promise<DocumentData | undefined> => (await db.doc(path).get()).data();
const connectionId = async (id: string) => (await data(`users/${uid}/private/stripe`))?.["connections"]?.[id] as string | undefined;
const count = async (path: string) => (await db.collection(path).get()).size;
/** Every copy of a tip in the account, as "band/set" or "band/archive". */
async function copiesOf(tipId: string): Promise<string[]> {
  const found: string[] = [];
  for (const b of await band(A).parent.listDocuments()) {
    if ((await b.collection("relayTips").doc(tipId).get()).exists) found.push(`${b.id}/archive`);
    for (const s of await b.collection("sessions").listDocuments()) {
      if ((await s.collection("tips").doc(tipId).get()).exists) found.push(`${b.id}/${s.id}`);
    }
  }
  return found;
}
const listed = async (id: string, set: string) =>
  ((await band(id).collection("sessions").doc(set).get()).get("tips") as { id: string }[]).map((t) => t.id);

function activation(bandId: string, reserved: { connectionId: string; replaces: string | null }, extra = {}) {
  return {
    bandId, connectionId: reserved.connectionId, replaces: reserved.replaces,
    endpointId: `we_${randomBytes(8).toString("hex")}`, signingSecret: `whsec_${randomBytes(16).toString("hex")}`,
    livemode: false, keyHint: "rk_test_…0123", paymentLinkId: LINK,
    requestLinks: { [SONG]: { songId: "s1", title: "Hey" } }, sharesAccountWith: [], ...extra,
  };
}
async function connect(bandId: string, extra = {}) {
  const input = activation(bandId, await ok("stripeHookReserve", { bandId }), extra);
  const answer = await ok("stripeHookActivate", input);
  return { id: input.connectionId, secret: input.signingSecret, input, answer };
}

async function deliver(hook: { id: string; secret: string }, event: object): Promise<{ status: number; body: any }> {
  const body = JSON.stringify(event);
  const t = Math.floor(Date.now() / 1000);
  const v1 = createHmac("sha256", hook.secret).update(`${t}.${body}`).digest("hex");
  const res = await fetch(`${FUNCTIONS}/stripeWebhook/stripe/webhook/${hook.id}`, {
    method: "POST", headers: { "Content-Type": "application/json", "Stripe-Signature": `t=${t},v1=${v1}` }, body,
  });
  return { status: res.status, body: await res.json() };
}
const checkout = (id: string, paidAtMs: number, link = LINK) => ({
  id: `evt_${id}`, type: "checkout.session.completed", created: paidAtMs / 1000,
  data: { object: {
    id, created: paidAtMs / 1000 - 30, amount_total: 500, currency: "eur", livemode: false, payment_status: "paid",
    payment_link: link, payment_intent: "pi_1", custom_fields: [{ key: "nickname", text: { value: "Ann" } }],
  } },
});
const tap = (id: string, paidAtMs: number) => ({
  id: `evt_${id}`, type: "charge.succeeded", created: paidAtMs / 1000,
  data: { object: {
    id, created: paidAtMs / 1000, amount: 700, currency: "eur", livemode: false, status: "succeeded", paid: true,
    payment_method_details: { type: "card_present" },
  } },
});
const read = (id: string, paidAtMs: number) => ({
  id, amountMinor: 500, currency: "eur", createdAtMs: paidAtMs - 30_000, paidAtMs, livemode: false,
  ...(id.startsWith("cs_") ? { paymentLinkId: LINK, name: "Ann" } : {}),
});
const catchUp = async (bandId: string, ...tips: object[]): Promise<string[]> =>
  (await ok("stripeCatchUp", { bandId, tips })).results.map((r: { status: string }) => r.status);

async function startSet(bandId: string, id: string, startMs: number) {
  await db.doc(`users/${uid}/live/current`).set({
    active: true, bandId, sessionId: id, startedAtMs: startMs, leaderLeaseUntilMs: Date.now() + 45_000,
  });
  await band(bandId).collection("sessions").doc(id).set({ id, startedAt: startMs, currency: "eur", goalMinor: 9_999, tips: [] });
}
async function endedSet(bandId: string, id: string, startMs: number, endMs: number, tips: object[] = []) {
  await band(bandId).collection("sessions").doc(id).set({
    id, startedAt: startMs, endedAt: endMs, currency: "eur", goalMinor: 9_999, bankedMinor: 0, bankedJars: 0, tips,
  });
}
/** What the app does at Stop: live/current first, then the finished set. */
async function stopSet(bandId: string, id: string, startMs: number, tips: object[]) {
  await db.doc(`users/${uid}/live/current`).update({ active: false, endedAtMs: Date.now() });
  await endedSet(bandId, id, startMs, Date.now(), tips);
}
async function until(what: string, check: () => Promise<boolean>) {
  for (let i = 0; i < 60; i++) {
    if (await check()) return;
    await new Promise((resolve) => setTimeout(resolve, 250));
  }
  throw new Error(`timed out waiting: ${what}`);
}

beforeAll(async () => {
  const res = await fetch(`${FUNCTIONS}/stripeWebhook/x`);
  expect(res.status, "the functions emulator is up").toBe(405);
});

beforeEach(async () => {
  ({ uid, token } = await signUp({ email: `${randomBytes(6).toString("hex")}@example.test`, password: "secret-1" }));
  await band(A).set({ name: "A" });
  await band(B).set({ name: "B" });
});

describe("connecting", () => {
  it("5: an app killed before the activation starts over; one connection works", async () => {
    const lost = await ok("stripeHookReserve", { bandId: A });
    expect((await deliver({ id: lost.connectionId, secret: "whsec_x" }, checkout("cs_1", NOW))).status).toBe(404);
    expect((await ok("stripeHookReserve", { bandId: A })).active).toBeNull();
    const hook = await connect(A);
    expect(await connectionId(A)).toBe(hook.id);
    expect((await deliver(hook, { type: "payment_link.updated", data: { object: {} } })).body).toEqual({ received: true, tip: false });
    expect((await band(A).get()).get("stripeConnection")).toMatchObject({
      custody: "device", connectionId: hook.id, endpointId: hook.input.endpointId, verifiedAtMs: expect.any(Number),
    });
    const stored = await data(`stripeConnections/${hook.id}`);
    expect(stored).not.toHaveProperty("key");
    expect(stored!["webhookSecret"].kmsKeyName).toBe("local-demo");
    expect(JSON.stringify(stored)).not.toContain(hook.secret);
  });

  it("16: two devices activate at the same moment: one wins, the other is told", async () => {
    const [phone, tablet] = await Promise.all([ok("stripeHookReserve", { bandId: A }), ok("stripeHookReserve", { bandId: A })]);
    const answers = await Promise.all([phone, tablet].map((r) => call("stripeHookActivate", activation(A, r))));
    const won = answers.filter((a) => a.result);
    const refused = answers.filter((a) => a.error);
    expect(won).toHaveLength(1);
    expect(refused).toHaveLength(1);
    expect(refused[0]!.error).toMatchObject({ status: "ABORTED", details: { reason: "replaced" } });
    expect(await connectionId(A)).toBe(won[0]!.result.connectionId);
  });

  it("a disconnect during an activation leaves the band connected or not, and nothing hidden", async () => {
    for (let i = 0; i < 5; i++) {
      const input = activation(A, await ok("stripeHookReserve", { bandId: A }));
      const [activated] = await Promise.all([call("stripeHookActivate", input), ok("stripeDisconnect", { bandId: A })]);
      if (activated.error) expect(activated.error.details?.reason).toBe("replaced");
      const active = await db.collection("stripeConnections").where("uid", "==", uid).where("state", "==", "active").get();
      const pointed = await connectionId(A);
      expect(active.docs.map((d) => d.id)).toEqual(pointed === undefined ? [] : [pointed]);
      expect((await band(A).get()).get("stripeConnection")?.connectionId).toBe(pointed);
    }
  });

  it("17: the answer to an activation is lost; the next attempt finds the same connection", async () => {
    const first = await connect(A);
    expect(await ok("stripeHookActivate", first.input)).toEqual(first.answer);
    const again = await ok("stripeHookReserve", { bandId: A });
    expect(again).toMatchObject({ replaces: first.id, active: { connectionId: first.id, endpointId: first.input.endpointId } });
    expect((await deliver(first, checkout("cs_1", NOW))).status).toBe(200);
  });

  it("a guest and a revoked session get nothing", async () => {
    const guest = await signUp({});
    expect((await call("stripeHookReserve", { bandId: A }, guest.token)).error?.details?.reason).toBe("guest");
    await db.doc(`users/${uid}/private/security`).set({ sessionsValidAfterMs: Date.now() + DAY });
    expect((await call("stripeCatchUp", { bandId: A, tips: [] })).error?.status).toBe("UNAUTHENTICATED");
  });
});

describe("one tip is stored once", () => {
  it("7: polled during a set, caught up after it", async () => {
    const start = NOW - 30 * MIN;
    await startSet(A, "tonight", start);
    await connect(A);
    expect(await catchUp(A, read("cs_1", NOW - MIN))).toEqual(["stored"]);
    await stopSet(A, "tonight", start, [{ id: "cs_1", amountMinor: 500, currency: "eur" }]);
    expect(await catchUp(A, read("cs_1", NOW - MIN))).toEqual(["duplicate"]);
    expect(await copiesOf("cs_1")).toEqual(["band_a/tonight"]);
    expect(await listed(A, "tonight")).toEqual(["cs_1"]);
  });

  it("7: a tip that reaches us only after the set ended joins the set's own list", async () => {
    const start = NOW - 30 * MIN;
    await startSet(A, "tonight", start);
    const hook = await connect(A);
    await stopSet(A, "tonight", start, []);
    expect((await deliver(hook, checkout("cs_late", NOW - MIN))).status).toBe(200);
    expect(await copiesOf("cs_late")).toEqual(["band_a/tonight"]);
    expect(await listed(A, "tonight")).toEqual(["cs_late"]);
  });

  it("7: a stored tip that the finished set's list lacks is added to it", async () => {
    const start = NOW - 30 * MIN;
    await startSet(A, "tonight", start);
    const hook = await connect(A);
    await deliver(hook, checkout("cs_1", NOW - MIN));
    await stopSet(A, "tonight", start, []);
    expect(await catchUp(A, read("cs_1", NOW - MIN))).toEqual(["duplicate"]);
    expect(await listed(A, "tonight")).toEqual(["cs_1"]);
    expect(await copiesOf("cs_1")).toEqual(["band_a/tonight"]);
  });

  it("8: stored during a set, replayed 5 days later", async () => {
    // Time cannot be moved here, so everything happened 5 days ago instead.
    const then = NOW - 5 * DAY;
    await endedSet(A, "then", then - 30 * MIN, then);
    const hook = await connect(A);
    expect((await deliver(hook, checkout("cs_1", then - MIN))).body).toEqual({ received: true });
    await band(A).collection("stripeLedger").doc("cs_1").update({ storedAtMs: then });
    await startSet(A, "tonight", NOW - 30 * MIN);
    expect((await deliver(hook, checkout("cs_1", then - MIN))).body).toEqual({ received: true, duplicate: true });
    expect(await copiesOf("cs_1")).toEqual(["band_a/then"]);
  });

  it("9: a ten-day-old tip during tonight's set: the old set or the archive, and no push", async () => {
    await endedSet(A, "old", NOW - 10 * DAY - 60 * MIN, NOW - 10 * DAY);
    await startSet(A, "tonight", NOW - 30 * MIN);
    await connect(A);
    expect(await catchUp(A, read("cs_in", NOW - 10 * DAY - MIN), read("cs_out", NOW - 10 * DAY + 5 * MIN))).toEqual(["stored", "stored"]);
    expect(await copiesOf("cs_in")).toEqual(["band_a/old"]);
    expect(await listed(A, "old")).toEqual(["cs_in"]);
    expect(await copiesOf("cs_out")).toEqual(["band_a/archive"]);
    expect(await count(`users/${uid}/notifications`)).toBe(0);
    // For comparison: tonight's tip rings.
    expect(await catchUp(A, read("cs_now", NOW - MIN))).toEqual(["stored"]);
    expect(await copiesOf("cs_now")).toEqual(["band_a/tonight"]);
    expect(await count(`users/${uid}/notifications`)).toBe(1);
  });

  it("10: a band with 40 days of polled history moves; nothing is doubled", async () => {
    const tips: object[] = [];
    const batch = db.batch();
    for (let day = 40; day > 0; day--) {
      const at = NOW - day * DAY;
      const id = `cs_day${day}`;
      tips.push(read(id, at + MIN));
      if (day % 3 === 0) {
        batch.set(band(A).collection("relayTips").doc(id), { id, createdAt: at + MIN, amountMinor: 500, currency: "eur" });
        continue;
      }
      const set = band(A).collection("sessions").doc(`set${day}`);
      batch.set(set, { id: set.id, startedAt: at, endedAt: at + 60 * MIN, currency: "eur", goalMinor: 1, tips: [{ id }] });
      // Every other set was uploaded from a local profile: only its list.
      if (day % 2 === 0) batch.set(set.collection("tips").doc(id), { id, createdAt: at + MIN });
    }
    await batch.commit();
    const before = await Promise.all(tips.map((t) => copiesOf((t as { id: string }).id)));
    expect((await connect(A)).answer.ledgerBuilt).toBe(true);
    expect(await count(`users/${uid}/bands/${A}/stripeLedger`)).toBe(40);
    expect(new Set(await catchUp(A, ...tips))).toEqual(new Set(["duplicate"]));
    expect(await Promise.all(tips.map((t) => copiesOf((t as { id: string }).id)))).toEqual(before);
    expect(await listed(A, "set40")).toEqual(["cs_day40"]);
  });

  it("11: a tip paid 45 days ago appears once", async () => {
    await connect(A);
    const tip = read("cs_45", NOW - 45 * DAY);
    const twice = await Promise.all([catchUp(A, tip), catchUp(A, tip)]);
    expect(twice.flat().sort()).toEqual(["duplicate", "stored"]);
    expect(await copiesOf("cs_45")).toEqual(["band_a/archive"]);
  });

  it("12: the old and the new endpoint of a switch both report a tip", async () => {
    const first = await connect(A);
    await deliver(first, checkout("cs_1", NOW - MIN));
    const second = await connect(A);
    expect((await deliver(second, checkout("cs_1", NOW - MIN))).body).toMatchObject({ duplicate: true });
    expect((await deliver(first, checkout("cs_1", NOW - MIN))).status).toBe(404);
    expect(await copiesOf("cs_1")).toEqual(["band_a/archive"]);
  });

  it("the webhook and the poll bring one tip at the same moment", async () => {
    await startSet(A, "tonight", NOW - 30 * MIN);
    const hook = await connect(A);
    const [hooked, polled] = await Promise.all([deliver(hook, checkout("cs_1", NOW - MIN)), catchUp(A, read("cs_1", NOW - MIN))]);
    expect(hooked.status).toBe(200);
    expect([hooked.body.duplicate === true, polled[0] === "duplicate"].filter(Boolean)).toHaveLength(1);
    expect(await copiesOf("cs_1")).toEqual(["band_a/tonight"]);
    expect(await count(`users/${uid}/notifications`)).toBe(1);
  });
});

describe("two bands on one Stripe account", () => {
  const both = async () => {
    const a = await connect(A);
    const b = await connect(B, { paymentLinkId: "plink_TipB", requestLinks: {}, sharesAccountWith: [A] });
    return { a, b };
  };

  it("19: a tap while A plays is in A's set once, and not in B", async () => {
    const { a, b } = await both();
    await startSet(A, "tonight", NOW - 30 * MIN);
    const answers = await Promise.all([deliver(b, tap("ch_1", NOW - MIN)), deliver(a, tap("ch_1", NOW - MIN))]);
    expect(answers.map((r) => r.status)).toEqual([200, 200]);
    expect(await copiesOf("ch_1")).toEqual(["band_a/tonight"]);
    expect(await catchUp(B, read("ch_1", NOW - MIN))).toEqual(["duplicate"]);
  });

  it("20: no set runs and A played last: A's archive, once", async () => {
    const { a, b } = await both();
    await endedSet(B, "b", NOW - 3 * DAY, NOW - 3 * DAY + MIN);
    await endedSet(A, "a", NOW - 2 * DAY, NOW - 2 * DAY + MIN);
    await deliver(b, tap("ch_1", NOW - MIN));
    await deliver(a, tap("ch_1", NOW - MIN));
    expect(await copiesOf("ch_1")).toEqual(["band_a/archive"]);
  });

  it("taps of a band that was disconnected since are not stored again", async () => {
    await both();
    await endedSet(B, "b", NOW - 7 * DAY, NOW - 7 * DAY + 60 * MIN);
    const taps = [1, 2, 3].map((n) => read(`ch_${n}`, NOW - 7 * DAY + n * MIN));
    expect(await catchUp(A, ...taps)).toEqual(["stored", "stored", "stored"]);
    await ok("stripeDisconnect", { bandId: B });
    expect(await catchUp(A, ...taps)).toEqual(["duplicate", "duplicate", "duplicate"]);
    expect(await copiesOf("ch_1")).toEqual(["band_b/b"]);
  });

  it("21: neither ever played: the band that connected first", async () => {
    const { a, b } = await both();
    await deliver(b, tap("ch_1", NOW - MIN));
    await deliver(a, tap("ch_1", NOW - MIN));
    expect(await copiesOf("ch_1")).toEqual(["band_a/archive"]);
  });
});

describe("older builds, and bands that have not moved", () => {
  /** What a connection from before looks like: a stored key, no `state`, and a
   * webhook only if the key had been allowed to make one. */
  async function notMoved(bandId: string, webhook: boolean, extra = {}) {
    const hook = await connect(bandId, extra);
    const ref = db.doc(`stripeConnections/${hook.id}`);
    await ref.update({
      state: FieldValue.delete(), key: { v: 1, kmsKeyName: "local-demo", wrappedDek: "eA==", iv: "eA==", ciphertext: "eA==" },
      ledgerBuiltAtMs: FieldValue.delete(), ledgerVersion: FieldValue.delete(), accountTag: FieldValue.delete(),
      ...(webhook ? {} : { webhookEndpointId: null, webhookSecret: null }),
    });
    await band(bandId).update({ stripeConnection: { livemode: false, keyHint: "rk_test_…0123", connectedAtMs: 1 } });
    return { ...hook, ref };
  }

  it("the functions that took or used a key are gone", async () => {
    for (const name of ["stripeConnect", "stripeProxy"]) {
      const res = await fetch(`${FUNCTIONS}/${name}`, {
        method: "POST", headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
        body: JSON.stringify({ data: { bandId: A, key: KEY } }),
      });
      expect(res.status, name).toBe(404);
    }
  });

  it("an old build's tombstone disconnects a band that has not moved, and only that", async () => {
    const old = await notMoved(A, true);
    const hook = await connect(B);
    for (const id of [B, A]) await band(id).collection("secrets").doc("v1").set({ stripeKeyDeletedAtMs: Date.now() });
    await until("the connection is gone", async () => !(await old.ref.get()).exists && (await connectionId(A)) === undefined);
    expect((await band(A).get()).get("stripeConnection")).toBeUndefined();
    expect(await connectionId(B)).toBe(hook.id);
  });

  it("34: all stored keys go; webhooks go on, and a late song payment counts after connecting again", async () => {
    const withHook = await notMoved(A, true);
    // The song is no longer in the band document, only on the connection.
    const without = await notMoved(B, false, { paymentLinkId: "plink_TipB", requestLinks: { plink_OldSong: { songId: "old", title: "Removed" } } });
    await band(A).collection("secrets").doc("v1").set({ relaySecret: "keep", stripeKey: KEY, stripeKeyDeletedAtMs: 5 });
    await band(B).collection("secrets").doc("v1").set({ stripeKey: { odd: "value" } });
    const before = await Promise.all([withHook, without].map(async (c) => (await c.ref.get()).data()!));

    const env = { PROJECT_ID: PROJECT };
    const dry = await run("delete-stored-keys.mjs", [], env);
    expect(dry).toMatchObject({ code: 0, out: expect.stringContaining("stored keys: 2 sealed, 2 readable") });
    expect((await withHook.ref.get()).data()).toEqual(before[0]);
    const real = await run("delete-stored-keys.mjs", ["--apply"], env);
    expect(real).toMatchObject({ code: 0, out: expect.stringMatching(/deleted: 4, .*still stored: 0/) });

    for (const [i, c] of [withHook, without].entries()) {
      const { key: _key, ...rest } = before[i]!;
      expect((await c.ref.get()).data()).toEqual(rest);
    }
    expect((await db.collection("stripeConnections").get()).docs.filter((d) => d.get("key") !== undefined)).toEqual([]);
    expect((await band(A).collection("secrets").doc("v1").get()).data()).toEqual({ relaySecret: "keep" });
    expect((await band(B).collection("secrets").doc("v1").get()).data()).toEqual({});

    expect((await deliver(withHook, checkout("cs_after", NOW - MIN))).status).toBe(200);
    expect(await copiesOf("cs_after")).toEqual(["band_a/archive"]);
    // The trigger has run for the deletion too, and left the connections alone.
    expect([await connectionId(A), await connectionId(B)]).toEqual([withHook.id, without.id]);

    const again = await connect(B, { paymentLinkId: "plink_TipB", requestLinks: {} });
    expect((await deliver(again, checkout("cs_song", NOW - MIN, "plink_OldSong"))).status).toBe(200);
    expect(await copiesOf("cs_song")).toEqual(["band_b/archive"]);
    expect((await band(B).collection("relayTips").doc("cs_song").get()).data()).toMatchObject({ songId: "old", songTitle: "Removed" });
  });

  it("the address of the webhook is the one the app was told to register, and it hears Stripe", async () => {
    const reserved = await ok("stripeHookReserve", { bandId: A });
    const input = activation(A, reserved);
    await ok("stripeHookActivate", input);
    expect(await ok("stripeWebhookAddress", { bandId: A })).toEqual({ webhook: { endpointId: input.endpointId, url: reserved.url } });
    const id = reserved.url.split("/").at(-1);
    expect((await deliver({ id, secret: input.signingSecret }, checkout("cs_1", NOW))).status).toBe(200);
    expect(await ok("stripeWebhookAddress", { bandId: B })).toEqual({ webhook: null });
  });

  it("a disconnect names the endpoint that stays at Stripe, and a deleted band leaves nothing here", async () => {
    const a = await connect(A);
    expect(await ok("stripeDisconnect", { bandId: A })).toEqual({ ok: true, strandedEndpoints: [a.input.endpointId] });
    expect((await deliver(a, checkout("cs_1", NOW))).status).toBe(404);
    const b = await connect(B);
    await band(B).delete();
    await until("bandDeleted removes the connection", async () => (await data(`stripeConnections/${b.id}`)) === undefined);
  });
});
