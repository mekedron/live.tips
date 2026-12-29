/// The scripts around the move of the Stripe keys, on a project of their own in
/// the Firestore emulator, where no function listens.

import { readFileSync } from "node:fs";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import { LANGUAGES, reminder } from "../scripts/key-move-reminder.mjs";
import { pushStrings } from "../src/push-strings";
import { openSecret, sealSecret, type KeyWrapper } from "../src/stripe-crypto";
import { breakingFirestore, fakeGoogle, run, type GoogleAnswer, type GoogleCall } from "./scripts-setup";

const PROJECT = "demo-scripts";
const DAY = 24 * 60 * 60_000;
// Assembled, never written whole (see test/stripe-hook.test.ts).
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
      expect(reminder(code, 0).title, code).toBe(app["stripe.card_late.title"]);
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

describe("delete-stored-keys", () => {
  const del = (...args: string[]) => script("delete-stored-keys.mjs", args);
  const secrets = (uid: string, data: object, bandId = "a", id = "v1") =>
    db.doc(`users/${uid}/bands/${bandId}/secrets/${id}`).set(data);

  async function seed() {
    await connection("leak1", "a", { ...stored, webhookEndpointId: "we_1", webhookSecret: SEALED });
    await connection("leak1", "b", { ...stored, requestLinks: { plink_9: { songId: "s", title: "T" } } });
    await connection("leak2", "a", { key: "not an envelope" });
    await connection("leak3", "a", { key: null }, false);
    await connection("leak4", "a", { ...moved, verifiedAtMs: 5 });
    await secrets("leak1", { stripeKey: KEY, relaySecret: "leaksecret" });
    await secrets("leak2", { stripeKey: "" });
    await secrets("leak3", { stripeKey: 7 });
    await secrets("leak4", { stripeKey: { odd: [1] }, stripeKeyDeletedAtMs: 5 });
    await secrets("leak5", { stripeKey: null }); // its band is gone
    await secrets("leak6", { relaySecret: "leaksecret", stripeKeyDeletedAtMs: 5 });
  }
  const NOTHING_BLOCKS = "moved, but not reached by Stripe for over a day: live mode: 0, and 0 without a band; test mode: 0, and 0 without a band";
  const TOTALS = "stored keys: 4 sealed, 5 readable";
  const path = (line: string) => line.split(" ")[0]!;

  it("a dry run counts every kind of leftover and changes nothing", async () => {
    await seed();
    const before = await everything();
    expect(await del()).toEqual({ code: 0,
      out: `connections: 5, moved: 1\n${NOTHING_BLOCKS}\n${TOTALS}\n` });
    expect(await everything()).toEqual(before);
  });

  it("removes the keys and nothing else", async () => {
    await seed();
    const before = await everything();
    const real = await del("--apply");
    expect(real.code).toBe(0);
    expect(real.out).toMatch(/deleted: 9, skipped because the document changed or went away: 0, still stored: 0\n.*--keys-deleted-at \d{4}-/);
    expectNoLeak(real.out);
    const after = await everything();
    expect(after.map(path)).toEqual(before.map(path)); // no document came or went
    expect(after.join("\n")).not.toMatch(/"key":|"stripeKey":/);
    // Documents without a key were not even written.
    const untouched = before.filter((line) => !/"key":|"stripeKey":/.test(line));
    expect(after).toEqual(expect.arrayContaining(untouched));
    // The rest of a document that had one is what it was.
    const strip = (line: string) => {
      const { key: _k, stripeKey, stripeKeyDeletedAtMs, ...rest } = JSON.parse(line.slice(line.indexOf("{")));
      return { ...rest, ...(stripeKey === undefined && stripeKeyDeletedAtMs !== undefined ? { stripeKeyDeletedAtMs } : {}) };
    };
    expect(after.map(strip)).toEqual(before.map(strip));
    expect((await del("--apply")).out).toMatch(/deleted: 0, .*still stored: 0/);
  });

  it("goes on after a stop halfway", async () => {
    await seed();
    expect(await del("--apply", "--limit", "4")).toMatchObject({ code: 0, out: expect.stringMatching(/deleted: 4, .*still stored: 5/) });
    expect((await del()).out).toContain("stored keys: 4 sealed, 1 readable");
    expect(await del("--apply")).toMatchObject({ code: 0, out: expect.stringMatching(/deleted: 5, .*still stored: 0/) });
  });

  it("refuses while Stripe has not reached a moved connection for over a day", async () => {
    await seed();
    await connection("leak7", "a", moved);
    await connection("leak8", "a", { ...moved, livemode: false }, false);
    const before = await everything();
    const dayLater = { FAKE_CLOCK_AHEAD_MS: String(DAY + 60_000) };
    const refused = await script("delete-stored-keys.mjs", ["--apply"], dayLater);
    expect(refused).toMatchObject({ code: 1, out: expect.stringContaining(
      "moved, but not reached by Stripe for over a day: live mode: 1, and 0 without a band; test mode: 0, and 1 without a band") });
    expect(refused.out).toContain("not allowed");
    expect(await everything()).toEqual(before);
    // The count script names the same ones.
    const line = refused.out.split("\n").find((l) => l.startsWith("moved, but not reached"));
    expect((await script("count-key-moves.mjs", [], dayLater)).out).toContain(`${line}\n`);
    // Within its first day the same connection stops nothing, although it
    // carries the createdAtMs of the one it replaced.
    expect(await del("--apply")).toMatchObject({ code: 0, out: expect.stringContaining("still stored: 0") });
  });

  it("leaves a secrets document that changed since it was listed, and says that it is not finished", async () => {
    await connection("leak1", "a", stored);
    await connection("leak2", "a", stored);
    await secrets("leak1", { stripeKey: KEY });
    await secrets("leak2", { stripeKey: KEY });
    // Both change between the listing and the first write.
    let changes: Promise<unknown> | undefined;
    const firestore = await breakingFirestore(() => false, async (path) => {
      if (path.endsWith(":commit")) await (changes ??= Promise.all([
        secrets("leak1", { stripeKeyDeletedAtMs: 7 }), // the oldest builds disconnect like this
        secrets("leak2", { stripeKey: KEY, relaySecret: "leaksecret" }),
      ]));
    });
    const first = await script("delete-stored-keys.mjs", ["--apply"], firestore.env);
    await firestore.close();
    expect(first.code).toBe(1);
    expect(first.out).toContain("deleted: 2, skipped because the document changed or went away: 2, still stored: 1\nnot finished");
    expect(first.out).not.toContain("no key is stored any more");
    expect((await db.doc("users/leak1/bands/a/secrets/v1").get()).data()).toEqual({ stripeKeyDeletedAtMs: 7 });
    expect(await del("--apply")).toMatchObject({ code: 0, out: expect.stringMatching(/deleted: 1, .*still stored: 0/) });
    expect((await db.doc("users/leak2/bands/a/secrets/v1").get()).data()).toEqual({ relaySecret: "leaksecret" });
  });

  // Each kind of query the script makes, in its first and in its last look.
  const lists = (q: any) => q.from[0].collectionId;
  it.each<[string, (q: any) => boolean, number]>([
    ["the connections", (q) => q.select.fields.some((f: any) => f.fieldPath === "uid"), 1],
    ["the sealed keys", (q) => q.select.fields.some((f: any) => f.fieldPath === "key"), 1],
    ["the sealed keys, at the end", (q) => q.select.fields.some((f: any) => f.fieldPath === "key"), 2],
    ["the secrets", (q) => lists(q) === "secrets" && q.from[0].allDescendants === true, 1],
    ["the secrets, at the end", (q) => lists(q) === "secrets" && q.from[0].allDescendants === true, 2],
    ["one band's secrets", (q) => lists(q) === "secrets" && q.orderBy !== undefined, 1],
  ])("never says it is done when Firestore's answer broke off: %s", async (_name, picks, nth) => {
    await connection("leak1", "a", stored);
    await secrets("leak1", { stripeKey: KEY });
    let seen = 0;
    const firestore = await breakingFirestore((q) => picks(q) && ++seen === nth);
    const broken = await script("delete-stored-keys.mjs", ["--apply"], firestore.env);
    await firestore.close();
    expect(seen).toBe(nth);
    expect(broken).toMatchObject({ code: 1, out: expect.stringContaining("firestore answered 503") });
    expect(broken.out).not.toContain("no key is stored any more. For");
    expectNoLeak(broken.out);
  });
});

describe("retire-key-version", () => {
  const KEY_NAME = `projects/${PROJECT}/locations/europe-west1/keyRings/livetips/cryptoKeys/stripe-secrets`;
  const DELETED = new Date(Date.now() - 1000).toISOString();
  const AFTER_WEEK = 7 * DAY + 60_000;
  const clock = { ms: AFTER_WEEK };
  let versions: { name: string; state: string; createTime: string; destroyTime?: string }[] = [];
  let primary = "";
  /** What Google's side does besides the documented answers. */
  let before: ((call: GoogleCall) => GoogleAnswer | null) = () => null;

  const iso = (ms: number) => new Date(ms).toISOString();
  const version = (n: number) => versions[n - 1]!;
  /** Cloud KMS as its documentation describes it, with the version readable in
   * the ciphertext. It is not the real one: see README.md. */
  const kms = (call: GoogleCall): GoogleAnswer => before(call) ?? kmsAnswer(call);
  function kmsAnswer(call: GoogleCall): GoogleAnswer {
    const [method, url] = call.path.split(" ") as [string, string];
    const [resource, action] = decodeURIComponent(url.slice("/v1/".length)).split("?")[0]!.split(":") as [string, string?];
    const target = versions.find((v) => v.name === (action === "encrypt" && resource === KEY_NAME ? primary : resource));
    if (action === "encrypt") {
      return { status: 200, body: { name: target!.name, ciphertext: btoa(JSON.stringify([target!.name, call.body.plaintext])) } };
    }
    if (action === "decrypt") {
      let name = "", plaintext = "";
      try { [name, plaintext] = JSON.parse(atob(call.body.ciphertext)); } catch { return { status: 400 }; }
      if (versions.find((v) => v.name === name)?.state !== "ENABLED") return { status: 400 };
      return { status: 200, body: { plaintext, ...(name === primary ? { usedPrimary: true } : {}) } };
    }
    if (action === "updatePrimaryVersion") {
      primary = `${KEY_NAME}/cryptoKeyVersions/${call.body.cryptoKeyVersionId}`;
      return { status: 200, body: {} };
    }
    if (action === "destroy") {
      Object.assign(target!, { state: "DESTROY_SCHEDULED", destroyTime: iso(Date.now() + clock.ms + 30 * DAY) });
      return { status: 200, body: target };
    }
    if (resource === KEY_NAME) return { status: 200, body: { name: KEY_NAME, primary: versions.find((v) => v.name === primary) } };
    if (method === "GET") return { status: 200, body: { cryptoKeyVersions: versions } };
    versions.push({ name: `${KEY_NAME}/cryptoKeyVersions/${versions.length + 1}`, state: "ENABLED", createTime: iso(Date.now() + clock.ms) });
    return { status: 200, body: versions.at(-1) };
  }
  /** The wrapper the functions use, on the same fake. */
  const functions: KeyWrapper = {
    kmsKeyName: KEY_NAME,
    wrap: async (dek) => Buffer.from((kms({ path: `POST /v1/${KEY_NAME}:encrypt`, body: { plaintext: dek.toString("base64") } }).body as any).ciphertext, "base64"),
    unwrap: async (wrapped) => {
      const { status, body } = kms({ path: `POST /v1/${KEY_NAME}:decrypt`, body: { ciphertext: wrapped.toString("base64") } });
      if (status !== 200) throw new Error("KMS refused");
      return Buffer.from((body as any).plaintext, "base64");
    },
  };
  const retire = (...args: string[]) =>
    script("retire-key-version.mjs", ["--keys-deleted-at", DELETED, ...args], { FAKE_CLOCK_AHEAD_MS: String(clock.ms) });
  const states = () => versions.map((v) => v.state);
  const signing = async (uid: string, secret: string) =>
    connection(uid, "a", { ...moved, verifiedAtMs: 5, webhookSecret: await sealSecret(secret, functions) });
  const opened = async (id: string) => openSecret((await db.doc(`stripeConnections/${id}`).get()).get("webhookSecret"), functions);
  const changes = () => google.calls.filter((c) => /:(destroy|updatePrimaryVersion|encrypt)|POST .*cryptoKeyVersions$/.test(c.path));

  let first = "", second = "";
  beforeEach(async () => {
    clock.ms = AFTER_WEEK;
    before = () => null;
    answer = kms;
    versions = [1, 2].map((n) => ({ name: `${KEY_NAME}/cryptoKeyVersions/${n}`, state: "ENABLED", createTime: iso(Date.now() - (30 - n) * DAY) }));
    // One secret from before a rotation, one from after it.
    primary = version(1).name;
    first = await signing("leak1", "whsec_leakone");
    primary = version(2).name;
    second = await signing("leak2", "whsec_leaktwo");
    await connection("leak3", "a", { state: "pending" }, false);
  });

  it("a dry run opens every secret, prints totals and changes nothing", async () => {
    const start = await everything();
    expect(await retire()).toEqual({ code: 0, out:
      "stored Stripe keys: 0, old key versions not destroyed: 2, version in use: old\n" +
      "signing secrets: 2, opened with the version in use: 1, with another one: 1, not opened: 0\n" });
    expect(await everything()).toEqual(start);
    expect(changes()).toEqual([]);
  });

  it("seals again in the first run and destroys the old versions in a later one", async () => {
    const one = await retire("--apply");
    expect(one).toMatchObject({ code: 0, out: expect.stringContaining("made a new key version\nsealed again: 2 of 2\nthe old version stays for now") });
    expectNoLeak(one.out);
    expect(states()).toEqual(["ENABLED", "ENABLED", "ENABLED"]);
    expect(await opened(first)).toBe("whsec_leakone");

    // Too early: nothing new is made and nothing is destroyed.
    clock.ms += DAY / 2;
    expect((await retire("--apply")).out).toContain("the old version stays for now");
    expect(states()).toEqual(["ENABLED", "ENABLED", "ENABLED"]);

    clock.ms += DAY;
    const two = await retire("--apply");
    expect(two).toMatchObject({ code: 0, out: expect.stringContaining("old key versions scheduled for destruction: 2. They can be restored until ") });
    expectNoLeak(two.out);
    expect(states()).toEqual(["DESTROY_SCHEDULED", "DESTROY_SCHEDULED", "ENABLED"]);
    expect([await opened(first), await opened(second)]).toEqual(["whsec_leakone", "whsec_leaktwo"]);
    expect(await retire("--apply")).toMatchObject({ code: 0, out: expect.stringContaining("nothing left to do") });
  });

  it("a secret sealed with the old version after the first run is sealed again before anything is destroyed", async () => {
    await retire("--apply");
    const current = primary;
    primary = version(2).name; // a function that has not seen the new version yet
    const late = await signing("leak4", "whsec_leaklate");
    primary = current;
    clock.ms += 2 * DAY;
    const log = await retire("--apply");
    expect(log.out).toContain("sealed again: 1 of 1");
    expect(states()).toEqual(["DESTROY_SCHEDULED", "DESTROY_SCHEDULED", "ENABLED"]);
    expect(await opened(late)).toBe("whsec_leaklate");
    // Every secret was opened after the last change and before the first destroy.
    const order = google.calls.map((c) => c.path.split(":").at(-1)!);
    const opens = order.slice(order.lastIndexOf("encrypt"), order.indexOf("destroy")).filter((a) => a === "decrypt");
    expect(opens.length).toBeGreaterThanOrEqual(3);
  });

  it("destroys nothing while one secret does not open", async () => {
    await retire("--apply");
    const broken = await connection("leak5", "a", { ...moved, verifiedAtMs: 5, webhookSecret: SEALED });
    clock.ms += 2 * DAY;
    const refused = await retire("--apply");
    expect(refused).toMatchObject({ code: 1, out: expect.stringContaining("not opened: 1") });
    expect(refused.out).toContain("not allowed");
    expect(states()).toEqual(["ENABLED", "ENABLED", "ENABLED"]);
    await db.doc(`stripeConnections/${broken}`).update({ webhookSecret: "no envelope" });
    expect(await retire("--apply")).toMatchObject({ code: 1, out: expect.stringContaining("not opened: 1") });
    expect(states()).toEqual(["ENABLED", "ENABLED", "ENABLED"]);
  });

  it("destroys nothing when the last look still finds an old version in use", async () => {
    await retire("--apply");
    clock.ms += 2 * DAY;
    // The new version stops counting as the one in use between the two looks.
    let decrypts = 0;
    before = (call) => {
      if (call.path.endsWith(":decrypt") && ++decrypts === 3) primary = version(2).name;
      return null;
    };
    const refused = await retire("--apply");
    expect(refused).toMatchObject({ code: 1, out: expect.stringContaining("still needs an old version") });
    expect(states()).not.toContain("DESTROY_SCHEDULED");
  });

  it("goes on after a stop without making another version", async () => {
    before = (call) => {
      if (!call.path.endsWith(":encrypt")) return null;
      before = () => null;
      return { status: 503 }; // stops the first run after the new version exists
    };
    expect((await retire("--apply")).code).toBe(1);
    expect(await opened(first)).toBe("whsec_leakone");
    // The next one finds it in use, makes no other, and finishes the work.
    expect((await retire("--apply")).out).toContain("sealed again: 2 of 2");
    expect(versions).toHaveLength(3);
  });

  it("does not bring back or overwrite a connection that changed meanwhile", async () => {
    const replacement = await sealSecret("whsec_leaknew", functions);
    // The documents are read by now, and nothing is written before this answer.
    before = (call) => {
      if (!call.path.endsWith("updatePrimaryVersion")) return null;
      return { ...kmsAnswer(call), after: Promise.all([
        db.doc(`stripeConnections/${first}`).delete(),
        db.doc(`stripeConnections/${second}`).update({ webhookSecret: replacement }),
      ]) };
    };
    expect(await retire("--apply")).toMatchObject({ code: 0, out: expect.stringContaining("sealed again: 0 of 2") });
    expect((await db.doc(`stripeConnections/${first}`).get()).exists).toBe(false);
    expect(await opened(second)).toBe("whsec_leaknew");
  });

  it.each([["the first look", 1], ["the last look", 2]])("destroys nothing when Firestore's answer broke off in %s", async (_name, nth) => {
    await retire("--apply");
    // One secret was sealed with the old version since, by a function that has
    // not seen the new one. The broken answer hides it.
    const current = primary;
    primary = version(2).name;
    await signing("leak9", "whsec_leaklate");
    primary = current;
    clock.ms += 2 * DAY;
    let seen = 0;
    const firestore = await breakingFirestore((q) => q.select.fields.some((f: any) => f.fieldPath === "webhookSecret") && ++seen === nth);
    const broken = await script("retire-key-version.mjs", ["--keys-deleted-at", DELETED, "--apply"],
      { FAKE_CLOCK_AHEAD_MS: String(clock.ms), ...firestore.env });
    await firestore.close();
    expect(seen).toBe(nth);
    expect(broken).toMatchObject({ code: 1, out: expect.stringContaining("firestore answered 503") });
    expect(states()).toEqual(["ENABLED", "ENABLED", "ENABLED"]);
  });

  it.each([
    ["a sealed key is left", async () => { await connection("leak6", "a", stored); }, "delete-stored-keys.mjs has to finish first"],
    ["a readable key is left", async () => { await db.doc("users/leak6/bands/a/secrets/v1").set({ stripeKey: KEY }); }, "delete-stored-keys.mjs has to finish first"],
    ["a week has not passed", async () => { clock.ms = 6 * DAY; }, "seven days have to pass"],
  ])("refuses when %s", async (_name, prepare, reason) => {
    await prepare();
    expect(await retire("--apply")).toMatchObject({ code: 1, out: expect.stringContaining(reason) });
    expect(changes()).toEqual([]);
  });

  it("stops without a change when KMS refuses the person who runs it", async () => {
    before = (call) => (call.path.endsWith(":decrypt") ? { status: 403 } : null);
    const refused = await retire("--apply");
    expect(refused).toMatchObject({ code: 1, out: expect.stringContaining("cloudkms answered 403") });
    expectNoLeak(refused.out.replace(/file:\/\/\S+|\/Users\/\S+/g, ""));
    expect(changes()).toEqual([]);
  });

  it.each([[[]], [["--keys-deleted-at", "yesterday"]], [["--keys-deleted-at", iso(Date.now() + 30 * DAY)]]])("refuses %j", async (args) => {
    expect((await script("retire-key-version.mjs", [...args, "--apply"])).code).toBe(1);
    expect(google.calls).toEqual([]);
  });
});
