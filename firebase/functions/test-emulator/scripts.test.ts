/// The scripts around the move of the Stripe keys, on a project of their own in
/// the Firestore emulator, where no function listens.

import { readFileSync } from "node:fs";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import { LANGUAGES, reminder } from "../scripts/key-move-reminder.mjs";
import { pushStrings } from "../src/push-strings";
import { breakingFirestore, fakeGoogle, run, type GoogleAnswer, type GoogleCall } from "./scripts-setup";

const PROJECT = "demo-scripts";
const DAY = 24 * 60 * 60_000;
// Assembled, never written whole (see test/stripe-api.test.ts).
const KEY = `rk_live_51${"Stored"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const SEALED = { v: 1, kmsKeyName: "k", wrappedDek: "d3JhcHBlZA==", iv: "aXY=", ciphertext: "c2VhbGVk" };

const db = getFirestore(initializeApp({ projectId: PROJECT }, "scripts"));
let google: Awaited<ReturnType<typeof fakeGoogle>>;
let answer: (call: GoogleCall) => GoogleAnswer = () => ({ status: 200 });
let providers: Record<string, string[] | null> = {};

const script = (name: string, args: string[] = [], env = {}) =>
  run(name, args, { PROJECT_ID: PROJECT, FAKE_GOOGLE_ORIGIN: google.origin, ...env });
const day = (ms: number) => new Date(ms).toISOString().slice(0, 10);

let ids = 0;
/** A connection with a recognisable id, so that a leak would show. */
async function connection(uid: string, bandId: string, extra: object = {}, attached = true) {
  const id = `leakconn${String(++ids).padStart(24, "0")}`;
  await db.doc(`stripeConnections/${id}`).set({
    uid, bandId, livemode: true, webhookEndpointId: null, webhookSecret: null, paymentLinkId: "plink_1", createdAtMs: 1, ...extra,
  });
  if (attached) await db.doc(`users/${uid}/private/stripe`).set({ connections: { [bandId]: id } }, { merge: true });
  await db.doc(`users/${uid}/bands/${bandId}`).set({ name: "leakname" });
  return id;
}
const stored = { key: SEALED };
const moved = { state: "active", webhookEndpointId: "we_1", webhookSecret: SEALED };
const device = (uid: string, id: string, data: object = {}) =>
  db.doc(`users/${uid}/devices/${id}`).set({ revoked: false, fcmToken: `leaktoken-${uid}-${id}`, ...data });

/** Every document, with the time it was last written. */
async function everything(): Promise<string[]> {
  const found: string[] = [];
  const walk = async (cols: FirebaseFirestore.CollectionReference[]) => {
    for (const col of cols) {
      for (const ref of await col.listDocuments()) {
        const snap = await ref.get();
        if (snap.exists) found.push(`${ref.path} ${snap.updateTime!.toMillis()} ${JSON.stringify(snap.data())}`);
        await walk(await ref.listCollections());
      }
    }
  };
  await walk(await db.listCollections());
  return found.sort();
}
const expectNoLeak = (out: string) => expect(out).not.toMatch(/leak|rk_|plink_|we_1|users\/|stripeConnections|d3JhcHB|c2VhbGVk/);

beforeAll(async () => { google = await fakeGoogle((call) => answer(call), (uid) => uid in providers ? providers[uid]! : ["google.com"]); });
afterAll(async () => { await google.close(); });
beforeEach(async () => {
  await fetch(`http://${process.env["FIRESTORE_EMULATOR_HOST"]}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, { method: "DELETE" });
  google.calls.length = 0;
  google.lookup.status = 200;
  answer = () => ({ status: 200 });
  providers = {};
});

describe("count-key-moves", () => {
  it("counts live and test mode apart, prints totals only and changes nothing", async () => {
    await connection("leak1", "a", { ...moved, verifiedAtMs: 5 });
    await connection("leak1", "b", moved);
    await connection("leak2", "a", stored);
    await connection("leak3", "a", { ...stored, livemode: false });
    await connection("leak4", "a", { ...moved, livemode: false, verifiedAtMs: 5 });
    await connection("leak5", "a", { state: "pending", livemode: false }, false);
    await connection("leak6", "a", stored, false);
    await db.doc("users/leak7/bands/a/secrets/v1").set({ stripeKey: KEY });
    const before = await everything();

    const fresh = await script("count-key-moves.mjs");
    expect(fresh).toEqual({ code: 0, out: [
      "live mode: moved: 2, of them reached by Stripe: 1, not reached for over a day: 0; not moved: 1",
      "test mode: moved: 1, of them reached by Stripe: 1, not reached for over a day: 0; not moved: 1",
      "connections that belong to no band: 1",
      "moved, but not reached by Stripe for over a day: live mode: 0, and 0 without a band; test mode: 0, and 0 without a band",
      "keys outside a connection (secrets/v1): 1",
      "",
    ].join("\n") });
    const later = await script("count-key-moves.mjs", [], { FAKE_CLOCK_AHEAD_MS: String(DAY + 60_000) });
    expect(later.out).toContain("live mode: moved: 2, of them reached by Stripe: 1, not reached for over a day: 1;");
    expect(await everything()).toEqual(before);
    expect(google.calls).toEqual([]);
  });

  it("names a moved connection without a band that Stripe has not reached", async () => {
    await connection("leak1", "a", moved);
    await connection("leak2", "a", moved, false);
    await connection("leak3", "a", { ...moved, livemode: false }, false);
    await connection("leak4", "a", { ...moved, verifiedAtMs: 5 }, false);
    const later = await script("count-key-moves.mjs", [], { FAKE_CLOCK_AHEAD_MS: String(DAY + 60_000) });
    expect(later.out).toContain("connections that belong to no band: 3\n" +
      "moved, but not reached by Stripe for over a day: live mode: 1, and 1 without a band; test mode: 0, and 1 without a band\n");
  });

  it("fails instead of counting an answer that broke off", async () => {
    await connection("leak1", "a", stored);
    const firestore = await breakingFirestore((q) => q.from[0].collectionId === "stripeConnections");
    const broken = await script("count-key-moves.mjs", [], firestore.env);
    await firestore.close();
    expect(broken).toMatchObject({ code: 1, out: expect.stringContaining("firestore answered 503") });
    expect(broken.out).not.toContain("not moved:");
    expectNoLeak(broken.out);
  });
});

describe("remind-key-move", () => {
  const until = day(Date.now() + 7 * DAY);
  const remind = (...args: string[]) => script("remind-key-move.mjs", ["--until", until, ...args]);
  const tokens = () => google.calls.map((c) => c.body.message.token).sort();

  async function seed() {
    await connection("leak1", "a", stored);
    await connection("leak1", "b", stored);
    await connection("leak1", "c", moved);
    await device("leak1", "phone", { locale: "de" });
    await device("leak1", "laptop", { locale: "xx" });
    await device("leak1", "off", { pushEnabled: false });
    await device("leak1", "revoked", { revoked: true });
    await device("leak1", "none", { fcmToken: "" });
    await connection("leak2", "a", moved); // moved: no reminder
    await device("leak2", "phone");
    await connection("leak3", "a", stored); // no push anywhere
    await connection("leak4", "a", stored, false); // belongs to no band
    await device("leak4", "phone");
    await connection("leak5", "a", stored);
    await device("leak5", "phone");
  }

  it("a dry run counts, sends nothing and writes nothing", async () => {
    await seed();
    const before = await everything();
    expect(await remind()).toEqual({ code: 0,
      out: "accounts with a key on the server: 3, guests: 0, reminded before: 0, without push: 1, reached through another account: 0, to remind: 2 on 3 devices\n" });
    expect(await everything()).toEqual(before);
    expect(google.calls).toEqual([]);
  });

  it("reaches the devices with push of accounts that have not moved, once", async () => {
    await seed();
    const first = await remind("--apply");
    expect(first.code).toBe(0);
    expect(first.out).toContain("reminded: 2, refused by Google (a new run tries again): 0, no clear answer (not tried again): 0");
    expectNoLeak(first.out);
    expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone", "leaktoken-leak5-phone"]);
    expect(new Set(google.calls.map((c) => c.path))).toEqual(new Set([`POST /v1/projects/${PROJECT}/messages:send`]));
    const german = google.calls.find((c) => c.body.message.token === "leaktoken-leak1-phone")!.body.message;
    expect(german.notification.title).toBe("Verbinde Stripe neu");
    expect(german.data).toEqual({ kind: "keyMove" });
    const ttl = Number(german.webpush.headers.TTL);
    expect(ttl).toBeGreaterThan(6 * 86_400);
    expect(ttl).toBeLessThanOrEqual(8 * 86_400);

    const again = await remind("--apply");
    expect(again.out).toContain("reminded before: 2, without push: 1, reached through another account: 0, to remind: 0 on 0 devices");
    expect(google.calls).toHaveLength(3);
  });

  it("skips a guest, whose device can be registered all the same", async () => {
    await seed();
    providers = { leak1: ["apple.com"], leak3: null, leak5: [] };
    const log = await remind("--apply");
    expect(log).toMatchObject({ code: 0, out: expect.stringContaining("accounts with a key on the server: 3, guests: 2, reminded before: 0, without push: 0,") });
    expectNoLeak(log.out);
    expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone"]);
    expect((await db.doc("users/leak5/private/keyMoveReminder").get()).exists).toBe(false);
  });

  it("sends nothing when the sign-in methods cannot be read", async () => {
    await seed();
    google.lookup.status = 403;
    const log = await remind("--apply");
    expect(log).toMatchObject({ code: 1, out: expect.stringContaining("identitytoolkit answered 403") });
    expectNoLeak(log.out);
    expect(google.calls).toEqual([]);
  });

  it("two runs at the same moment send one push", async () => {
    await seed();
    await Promise.all([remind("--apply"), remind("--apply")]);
    expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone", "leaktoken-leak5-phone"]);
  });

  it("sends nothing to an account that moved while it was running", async () => {
    await seed();
    const [leak5] = (await db.collection("stripeConnections").where("uid", "==", "leak5").get()).docs;
    // leak5 moves while the first account gets its push.
    answer = () => ({ status: 200, after: leak5!.ref.update({ state: "active" }) });
    const log = await remind("--apply");
    expect(log).toMatchObject({ code: 0, out: expect.stringContaining("reminded: 1,") });
    expect(log.out).toContain("moved during the run: 1");
    expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone"]);
    expect((await db.doc("users/leak5/private/keyMoveReminder").get()).exists).toBe(false);
  });

  it.each([["in one run", []], ["over two runs", ["--limit", "1"]]])(
    "sends one push to a device that several entries and accounts name, %s", async (_name, first) => {
      await seed();
      await device("leak5", "phone", { fcmToken: "leaktoken-leak1-phone" });
      await device("leak1", "phone-before", { fcmToken: "leaktoken-leak1-phone", locale: "de" });
      expect((await remind()).out).toContain("reached through another account: 1, to remind: 1 on 2 devices");
      await remind("--apply", ...first);
      await remind("--apply");
      expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone"]);
    });

  it("starts with one account when told to, and goes on with the rest", async () => {
    await seed();
    expect((await remind("--apply", "--limit", "1")).out).toContain("reminded: 1,");
    expect((await remind("--apply")).out).toContain("reminded: 1,");
    expect(tokens()).toEqual(["leaktoken-leak1-laptop", "leaktoken-leak1-phone", "leaktoken-leak5-phone"]);
  });

  it("tries an account again only when Google refused every device", async () => {
    await seed();
    // leak5 is refused; one of leak1's devices is, the other is not.
    answer = ({ body }) => ({ status: /leak5|laptop/.test(body.message.token) ? 404 : 200, body: { error: { message: "leak" } } });
    const refused = await remind("--apply");
    expect(refused.code).toBe(1);
    expect(refused.out).toContain("reminded: 1, refused by Google (a new run tries again): 1,");
    expectNoLeak(refused.out);
    google.calls.length = 0;
    answer = () => ({ status: 200 });
    expect((await remind("--apply")).out).toContain("reminded: 1, refused");
    expect(tokens()).toEqual(["leaktoken-leak5-phone"]);
  });

  it.each([["answers 500", { status: 500 }], ["does not answer", { status: 0, drop: true }]])(
    "never sends twice when Google %s", async (_name, broken) => {
      await seed();
      answer = () => broken;
      const unclear = await remind("--apply");
      expect(unclear.code).toBe(1);
      expect(unclear.out).toContain("reminded: 0, refused by Google (a new run tries again): 0, no clear answer (not tried again): 2");
      google.calls.length = 0;
      answer = () => ({ status: 200 });
      await remind("--apply");
      expect(google.calls).toEqual([]);
    });

  it.each([[[]], [["--until", "soon"]], [["--until", day(Date.now() - 2 * DAY)]], [["--until", day(Date.now() + 60 * DAY)]],
    [["--until", until, "--aply"]], [["--until", until, "--apply", "--limit", "0"]]])("refuses %j before it does anything", async (args) => {
    await seed();
    expect((await script("remind-key-move.mjs", args)).code).not.toBe(0);
    expect(google.calls).toEqual([]);
  });

  it("has the title of the card in the app, in every language", () => {
    for (const code of LANGUAGES) {
      const app = JSON.parse(readFileSync(new URL(`../../../app/assets/i18n/${code}.json`, import.meta.url), "utf8"));
      expect(reminder(code, 0).title, code).toBe(app["stripe.card.title"]);
    }
  });

  it("speaks every language of the other pushes, and names the day", () => {
    const lastDay = Date.UTC(2027, 1, 2);
    const english = reminder("en", lastDay);
    expect(english.body).toContain("February 2, 2027");
    for (const code of LANGUAGES.filter((c: string) => c !== "en")) {
      expect(pushStrings(code), code).not.toBe(pushStrings("en"));
      expect(reminder(code, lastDay).title, code).not.toBe(english.title);
      expect(reminder(code, lastDay).body, code).toMatch(/2027/);
      expect(reminder(code, lastDay).body, code).not.toContain("February");
    }
    expect(LANGUAGES).toHaveLength(20);
    expect(reminder("de-AT", lastDay)).toEqual(reminder("de", lastDay));
    expect(reminder("constructor", lastDay)).toEqual(english);
  });
});
