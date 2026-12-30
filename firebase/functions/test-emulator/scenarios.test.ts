/// Card tips without a Stripe key on the server, against the emulators: the
/// deployed functions over HTTP, real Firestore queries, transactions and
/// triggers, and events signed the way Stripe signs them. Stripe itself is
/// never called. The numbers are the scenarios of the approved plan.
///
/// Every test signs up an artist of its own, so nothing has to be cleaned up.

import { createHmac, randomBytes } from "node:crypto";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, Timestamp, type DocumentData } from "firebase-admin/firestore";
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("../src/turnstile", () => ({ verifyTurnstile: async () => true }));
vi.mock("../src/params", async (original) => ({
  ...(await original<object>()),
  IP_HASH_SALT: { value: () => "test-salt" },
  TURNSTILE_SECRET: { value: () => "test-secret" },
}));

import { storeStripeTip } from "../src/stripe-ledger";
import { tipHandler } from "../src/tip";
import { bumpJarRequestsForBand } from "../src/tip-destination";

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
// Assembled, never written whole (see test/stripe-api.test.ts).
const KEY = `rk_test_51${"Stored"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;

// A name of its own: the handlers bring the app without a name.
const app = initializeApp({ projectId: PROJECT }, "test");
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

describe("settleSet: tips that came while the artist's device was offline", () => {
  const settle = (set: string) => ok("settleSet", { bandId: A, sessionId: set, deviceNowMs: Date.now() });
  const archived = (id: string) => data(`users/${uid}/bands/${A}/relayTips/${id}`);
  const ledger = (id: string) => data(`users/${uid}/bands/${A}/stripeLedger/${id}`);

  it("a running set adopts the marked tips paid since its start, once", async () => {
    const hook = await connect(A);
    for (const [id, paid] of [["cs_before", 20], ["cs_during", 5]] as const) {
      expect((await deliver(hook, checkout(id, NOW - paid * MIN))).status).toBe(200);
      expect(await archived(id)).toMatchObject({ unassignedAtMs: NOW - paid * MIN });
    }
    await startSet(A, "tonight", NOW - 10 * MIN);
    // Two devices, or a call that is repeated while the first still runs.
    await Promise.all([settle("tonight"), settle("tonight")]);
    expect(await settle("tonight")).toEqual({ ok: true, more: false });
    expect(await data(`users/${uid}/bands/${A}/sessions/tonight/tips/cs_during`)).not.toHaveProperty("unassignedAtMs");
    expect(await archived("cs_during")).not.toHaveProperty("unassignedAtMs");
    expect(await ledger("cs_during")).toMatchObject({ place: "session", sessionId: "tonight" });
    expect(await copiesOf("cs_before")).toEqual(["band_a/archive"]);
    expect(await archived("cs_before")).toHaveProperty("unassignedAtMs");
  });

  it("Stop and Go live without internet: each tip ends in the set it was paid in", async () => {
    await startSet(A, "first", NOW - 30 * MIN);
    const hook = await connect(A);
    await deliver(hook, checkout("cs_first", NOW - 20 * MIN));
    const late = Array.from({ length: 12 }, (_, i) => `cs_late${i}`);
    for (const id of late) await deliver(hook, checkout(id, NOW - 5 * MIN));
    expect(await copiesOf("cs_late0")).toEqual(["band_a/first"]);

    // live/current still names it as running, with the last lease before Stop.
    await endedSet(A, "first", NOW - 30 * MIN, NOW - 10 * MIN);
    await db.doc(`users/${uid}/live/current`).update({ leaderLeaseUntilMs: NOW - 10 * MIN + 45_000 });
    // Repeated calls and Stripe's redeliveries at the same moment.
    await Promise.all([settle("first"), settle("first"), ...late.map((id) => deliver(hook, checkout(id, NOW - 5 * MIN)))]);
    await settle("first");
    expect(await listed(A, "first")).toEqual(["cs_first"]);
    for (const id of late) {
      expect(await copiesOf(id)).toEqual(["band_a/archive"]);
      expect(await archived(id)).toMatchObject({ unassignedAtMs: NOW - 5 * MIN });
      expect(await ledger(id)).toMatchObject({ place: "archive" });
    }
    expect(await data(`users/${uid}/live/current`)).toMatchObject({ active: false, endedAtMs: NOW - 10 * MIN });

    await startSet(A, "second", NOW - 8 * MIN);
    await Promise.all([settle("second"), settle("first")]);
    expect(await count(`users/${uid}/bands/${A}/sessions/second/tips`)).toBe(late.length);
    expect(await count(`users/${uid}/bands/${A}/sessions/first/tips`)).toBe(1);
    expect(await listed(A, "first")).toEqual(["cs_first"]);
  });

  it("a tip paid after Stop and reported again goes to the general list, once, without settleSet", async () => {
    await startSet(A, "tonight", NOW - 30 * MIN);
    const hook = await connect(A);
    await deliver(hook, checkout("cs_1", NOW - 5 * MIN));
    await endedSet(A, "tonight", NOW - 30 * MIN, NOW - 6 * MIN);
    await db.doc(`users/${uid}/live/current`).update({ leaderLeaseUntilMs: NOW - 6 * MIN + 45_000 });
    // The app and Stripe, several times at the same moment, and settleSet.
    await Promise.all([
      catchUp(A, read("cs_1", NOW - 5 * MIN)), catchUp(A, read("cs_1", NOW - 5 * MIN)),
      deliver(hook, checkout("cs_1", NOW - 5 * MIN)), settle("tonight"),
    ]);
    expect(await catchUp(A, read("cs_1", NOW - 5 * MIN))).toEqual(["duplicate"]);
    expect(await copiesOf("cs_1")).toEqual(["band_a/archive"]);
    expect(await archived("cs_1")).toMatchObject({ unassignedAtMs: NOW - 5 * MIN });
    expect(await ledger("cs_1")).toMatchObject({ place: "archive" });
    expect(await listed(A, "tonight")).toEqual([]);
  });

  it("a set that another device plays on is not ended", async () => {
    await startSet(A, "tonight", NOW - 30 * MIN); // the lease was renewed just now
    await endedSet(A, "tonight", NOW - 30 * MIN, NOW - 10 * MIN);
    await settle("tonight");
    expect(await data(`users/${uid}/live/current`)).toMatchObject({ active: true });
  });

  it("a guest may call; another account and a revoked session may not", async () => {
    await startSet(A, "tonight", NOW - MIN);
    const input = { bandId: A, sessionId: "tonight", deviceNowMs: Date.now() };
    const guest = await signUp({});
    expect((await call("settleSet", input, guest.token)).error?.details?.reason).toBe("no-band");
    await db.doc(`users/${guest.uid}/bands/${A}`).set({ name: "G" });
    await db.doc(`users/${guest.uid}/bands/${A}/sessions/tonight`).set({ startedAt: NOW, tips: [] });
    expect((await call("settleSet", input, guest.token)).result).toEqual({ ok: true, more: false });
    await db.doc(`users/${uid}/private/security`).set({ sessionsValidAfterMs: Date.now() + DAY });
    expect((await call("settleSet", input)).error?.status).toBe("UNAUTHENTICATED");
  });
});

describe("the votes of a set on the fan page", () => {
  const LAST_NIGHT = "ses_mk0a1b2c";
  const SET = "ses_mkb3d4e5";
  let page = "";
  /** The address of all fans of a page: one venue, one Wi-Fi. */
  let wifi = "";
  const jar = () => db.doc(`jars/${page}`);
  const live = async () => (await jar().get()).get("requestsLive") as DocumentData;
  const says = (queue: object, extra: object = {}) =>
    ok("setJarRequests", { jarId: page, queue, resetBy: SET, ...extra });
  /** A request tip as `tipHandler` writes it, together with its vote. */
  const fanPays = (id: string, song: string, counted = true) => db.runTransaction(async (tx) => {
    const songs = (await tx.get(jar())).get("requestsLive.songs") as DocumentData;
    const { t = 0, c = 0 } = songs[song] ?? {};
    tx.set(band(A).collection("sessions").doc(SET).collection("tips").doc(`relay_${id}`), {
      id: `relay_${id}`, amountMinor: 300, currency: "eur", createdAt: NOW, songId: song, songTitle: "Hey",
    });
    if (counted) tx.update(jar(), { [`requestsLive.songs.${song}`]: { t: t + 300, c: c + 1, s: "q" } });
  });

  /** A fan pays for a song through the real handler. It runs here and not in the
   * functions emulator, which would ask Cloudflare about the fan. */
  async function tipPage(fan: string, songId: string) {
    let status = 0;
    const res = { status: (code: number) => { status = code; return res; }, set: () => res, send: () => res };
    await tipHandler({
      path: `/t/${page}/tips`, method: "POST", protocol: "https", get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
      headers: { "x-forwarded-for": `${wifi}, 216.239.36.53` }, socket: {},
      rawBody: Buffer.from(JSON.stringify({ method: "revolut", songId, name: `Fan ${fan}`, message: "", turnstileToken: "tok" })),
    } as never, res as never);
    expect(status, `fan ${fan}`).toBe(200);
  }

  beforeEach(async () => {
    page = randomBytes(13).toString("hex");
    wifi = `10.${[...randomBytes(3)].join(".")}`;
    await jar().set({
      profile: { artistName: "Ana", message: "", currency: "eur", methods: { revolutUsername: "ana" } },
      ownerUid: uid, bandId: A, readerUids: [uid],
      expiresAt: Timestamp.fromMillis(NOW + DAY), tipsTotal: 0, tipsToday: 0, tipsDay: 0,
      requestsConfig: { enabled: true, defaultPriceMinor: 300, methods: ["revolut"], songs: [{ id: "s1", title: "Hey" }] },
      requestsLive: { openUntilMs: 0, updatedAtMs: 1, currency: "eur", resetBy: LAST_NIGHT, songs: { old: { t: 900, c: 3, s: "q" } } },
    });
    await db.doc(`jars/${page}/private/auth`).set({ secretHash: "0".repeat(64) });
    await band(A).update({ relayJar: { jarId: page } });
    await startSet(A, SET, NOW - 10 * MIN);
  });

  it("the first list comes from the stored tips, and last night's songs go", async () => {
    await fanPays("1", "s1");
    await fanPays("2", "s2");
    await band(A).collection("sessions").doc(SET).collection("tips").doc("relay_plain").set({ id: "relay_plain", amountMinor: 500 });
    await says({ s1: { t: 1, c: 1, s: "p" } }, { open: true });
    expect(await live()).toMatchObject({ resetBy: SET, songs: { s1: { t: 300, c: 1, s: "p" }, s2: { t: 300, c: 1, s: "q" } } });
    expect((await live())["songs"]).not.toHaveProperty("old");
  });

  it("a request paid through the old page comes over once a device has heard of it", async () => {
    await says({}, { open: true });
    await fanPays("1", "s1", false);
    await says({});
    expect((await live())["songs"]).toEqual({});
    for (let i = 0; i < 2; i++) {
      await says({ s1: { t: 300, c: 1, s: "q" } });
      expect((await live())["songs"]).toEqual({ s1: { t: 300, c: 1, s: "q" } });
    }
  });

  /** Firestore stores a transaction, but its answer does not reach us. The
   * [before] ones that come first go well. */
  function loseAnAnswer(before: number, error: Error = Object.assign(new Error("14 UNAVAILABLE"), { code: 14 })) {
    const firestore = Object.getPrototypeOf(db) as typeof db;
    const { runTransaction } = firestore;
    const spy = vi.spyOn(firestore, "runTransaction");
    for (let i = 0; i < before; i++) spy.mockImplementationOnce(runTransaction);
    spy.mockImplementationOnce(async function (this: typeof db, ...args) {
      await runTransaction.apply(this, args);
      throw error;
    });
    return spy;
  }
  afterEach(() => { vi.restoreAllMocks(); });

  it("the answer to a fan's tip gets lost: tip, vote and notification are there once", async () => {
    await says({}, { open: true });
    const spy = loseAnAnswer(1); // the first transaction is the quota of the Wi-Fi
    await tipPage("1", "s1");
    expect(spy).toHaveBeenCalledTimes(3);
    expect((await live())["songs"]).toEqual({ s1: { t: 300, c: 1, s: "q" } });
    expect(await count(`users/${uid}/bands/${A}/sessions/${SET}/tips`)).toBe(1);
    expect(await count(`users/${uid}/notifications`)).toBe(1);
    expect(await data(`jars/${page}/private/rate`)).toMatchObject({ minuteCount: 1, hourCount: 1 });
  });

  it("and on a page without an account the tip waits for the artist, once", async () => {
    await jar().update({ ownerUid: null, bandId: null, "requestsLive.openUntilMs": Date.now() + 60 * MIN });
    const spy = loseAnAnswer(1);
    await tipPage("1", "s1");
    expect(spy).toHaveBeenCalledTimes(3);
    expect(await count(`jars/${page}/pendingTips`)).toBe(1);
    expect((await jar().get()).get("tipsTotal")).toBe(1);
  });

  it("the answer to the vote of a card tip gets lost: it counts once", async () => {
    await says({}, { open: true });
    const spy = loseAnAnswer(0);
    await bumpJarRequestsForBand(db, uid, A, "s1", 500, Date.now(), "cs_lost");
    expect(spy).toHaveBeenCalledTimes(2);
    expect(await live()).toMatchObject({ songs: { s1: { t: 500, c: 1, s: "q" } }, bumped: ["cs_lost"] });
  });

  it("the answer to a stored card tip gets lost: tip, vote and notification are there once", async () => {
    await says({}, { open: true });
    const hook = await connect(A);
    const spy = loseAnAnswer(0, new Error("3 INVALID_ARGUMENT: Transaction is invalid or closed."));
    const tip = {
      tsMs: NOW - MIN, amountMinor: 500, currency: "eur", name: "", message: "", livemode: false,
      paymentIntentId: null, inPerson: false, songId: "s1", songTitle: "Hey",
    };
    const store = () => storeStripeTip(db, hook.id, { id: "cs_lost", tip, paidAtMs: NOW - MIN }, Date.now());
    expect(await store()).toBe("stored");
    expect(spy).toHaveBeenCalledTimes(3); // the tip, its repeat and the vote
    expect(await store()).toBe("duplicate");
    expect((await live())["songs"]).toEqual({ s1: { t: 500, c: 1, s: "q" } });
    expect(await copiesOf("cs_lost")).toEqual([`${A}/${SET}`]);
    expect(await count(`users/${uid}/notifications`)).toBe(1);
  });

  it("card tips, fans' tips and messages at the same moment: every request counts once", async () => {
    const hook = await connect(A);
    const cards = Array.from({ length: 6 }, (_, i) => `cs_song${i}`);
    const fans = Array.from({ length: 6 }, (_, i) => `${i}`);
    await jar().update({ "requestsLive.openUntilMs": Date.now() + 60 * MIN });
    // Nobody tries again here: neither a fan nor the app may see an error.
    await Promise.all([
      ...cards.map((id) => deliver(hook, checkout(id, NOW - MIN, SONG))),
      ...fans.map((id) => tipPage(id, "s1")),
      ...Array.from({ length: 6 }, (_, i) =>
        says({ s1: { t: 1, c: 2 * i, s: "q" } }, i % 2 === 0 ? { open: true } : {})),
    ]);
    await says({ s1: { t: 1, c: 12, s: "p" } });
    expect((await live())["songs"]).toEqual({ s1: { t: 6 * 500 + 6 * 300, c: 12, s: "p" } });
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
  it("30: a moved band looks connected; its lists are empty; Stripe changes say Update the app", async () => {
    await connect(A);
    expect(await ok("stripeProxy", { bandId: A, op: "listEvents", params: { limit: 100 } })).toEqual({ events: [], hasMore: false });
    expect(await ok("stripeProxy", { bandId: A, op: "listTips", params: { limit: 25 } })).toEqual({ sessions: [], hasMore: false, nextCursor: null });
    const change = await call("stripeProxy", {
      bandId: A, op: "updateTipJarDetails",
      params: { productId: "prod_1", paymentLinkId: LINK, displayName: "A", thankYouMessage: "Thanks" },
    });
    expect(change.error?.message).toContain("Update the app");
    expect((await call("stripeConnect", { bandId: A, key: KEY })).error).toMatchObject({ details: { reason: "update-app" } });
  });

  it("31: an older build can connect no key any more, for any band, and nothing is stored", async () => {
    await connect(A);
    const guest = await signUp({});
    await db.doc(`users/${guest.uid}/bands/${A}`).set({ name: "Guest" });
    for (const [bandId, as] of [[A, token], [B, token], [A, guest.token]] as const) {
      for (const key of [KEY, KEY.replace("_test_", "_live_")]) {
        const { error, result } = await call("stripeConnect", { bandId, key, paymentLinkId: LINK, retirePreviousLink: true }, as);
        expect(result).toBeUndefined();
        expect(error).toMatchObject({
          status: "FAILED_PRECONDITION", message: "This version of live.tips is too old to connect Stripe. Reload the page and try again.", details: { reason: "update-app" },
        });
      }
    }
    expect(await connectionId(B)).toBeUndefined();
    expect((await band(B).get()).data()).toEqual({ name: "B" });
    expect((await db.collection("stripeConnections").where("uid", "==", guest.uid).get()).size).toBe(0);
    const mine = await db.collection("stripeConnections").where("uid", "==", uid).get();
    expect(mine.docs.filter((d) => d.get("key") !== undefined)).toEqual([]);
  });

  it("31: a band whose key is stored keeps its connection", async () => {
    await band(A).collection("secrets").doc("v1").set({ stripeKey: KEY });
    await until("the trigger seals the key", async () => (await connectionId(A)) !== undefined);
    const id = await connectionId(A);
    expect((await call("stripeConnect", { bandId: A, key: KEY })).error?.details?.reason).toBe("update-app");
    expect(await connectionId(A)).toBe(id);
    expect(await data(`stripeConnections/${id}`)).toHaveProperty("key");
  });

  it("32: a readable key of an unmoved band is sealed; a moved band is left as it is", async () => {
    await band(A).collection("secrets").doc("v1").set({ stripeKey: KEY });
    await until("the trigger seals the key", async () => (await connectionId(A)) !== undefined);
    expect((await band(A).collection("secrets").doc("v1").get()).data()).not.toHaveProperty("stripeKey");
    const sealedId = await connectionId(A);
    expect(await data(`stripeConnections/${sealedId}`)).toHaveProperty("key");

    // The same band moves: the sealed key goes with its document.
    const hook = await connect(A);
    expect(await data(`stripeConnections/${sealedId}`)).toBeUndefined();
    await band(A).collection("secrets").doc("v1").set({ stripeKeyDeletedAtMs: Date.now() });
    await band(B).collection("secrets").doc("v1").set({ stripeKey: KEY });
    await until("the trigger ran for the later write", async () => (await connectionId(B)) !== undefined);
    expect(await connectionId(A)).toBe(hook.id);
  });

  it("a disconnect that names a replaced connection leaves the new one working", async () => {
    const old = await connect(A);
    const now = await connect(A);
    const refused = await call("stripeDisconnect", { bandId: A, connectionId: old.id });
    expect(refused.error).toMatchObject({ status: "ABORTED", details: { reason: "replaced" } });
    expect(await connectionId(A)).toBe(now.id);
    expect((await deliver(now, checkout("cs_1", NOW))).status).toBe(200);
    expect(await ok("stripeDisconnect", { bandId: A, connectionId: now.id }))
      .toEqual({ ok: true, strandedEndpoints: [now.input.endpointId] });
    expect(await connectionId(A)).toBeUndefined();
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
