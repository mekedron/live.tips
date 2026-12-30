/// settleSet (set-settle.ts) and the mark it works from, through the real
/// handlers: a fan pays on the tip page or by card, the artist's device was
/// offline, and afterwards every tip has exactly one home. The same moves run
/// against real Firestore in test-emulator/.

import { createHmac } from "node:crypto";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

const { testWrapper, quota } = vi.hoisted(() => ({
  quota: { refuse: "" },
  testWrapper: {
    kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
    wrap: async (dek: Buffer) => Buffer.from(dek),
    unwrap: async (wrapped: Buffer) => Buffer.from(wrapped),
  },
}));
vi.mock("../src/kms", () => ({ kmsKeyWrapper: () => testWrapper }));
vi.mock("../src/turnstile", () => ({ verifyTurnstile: async () => true }));
vi.mock("../src/params", async (original) => ({
  ...(await original<object>()),
  IP_HASH_SALT: { value: () => "test-salt" },
  TURNSTILE_SECRET: { value: () => "test-secret" },
  TURNSTILE_SITE_KEY: { value: () => "test-sitekey" },
}));
vi.mock("../src/store", async (original) => {
  const { fakeDb } = await import("./fake-firestore");
  return {
    ...(await original<object>()),
    db: () => fakeDb,
    bumpQuota: async (_db: unknown, key: string) => quota.refuse === "" || !key.startsWith(quota.refuse),
  };
});

import { settleSetHandler, TIPS_PER_CALL } from "../src/set-settle";
import { sealSecret } from "../src/stripe-crypto";
import { stripeCatchUpHandler } from "../src/stripe-hook";
import { SESSION_LEASE_STALE_MS } from "../src/tip-destination";
import { stripeWebhookHandler } from "../src/stripe-webhook";
import { tipHandler } from "../src/tip";

const SEC = 1_000;
const MIN = 60 * SEC;
const UID = "uid_artist";
const BAND = "band_a";
const JAR = "j".repeat(26);
const CONNECTION = "0123456789abcdef0123456789abcdef";
const SECRET = `whsec_${"0".repeat(32)}`;
const LINK = "plink_Tip1";
/** When every test begins. Whole seconds, because Stripe's times are. */
const T0 = Date.UTC(2027, 5, 12, 19, 0, 0);

const bandPath = `users/${UID}/bands/${BAND}`;
const livePath = `users/${UID}/live/current`;
const setPath = (set: string) => `${bandPath}/sessions/${set}`;
const archived = (id: string) => docs.get(`${bandPath}/relayTips/${id}`);
const inSet = (set: string, id: string) => docs.get(`${setPath(set)}/tips/${id}`);
const ledger = (id: string) => docs.get(`${bandPath}/stripeLedger/${id}`);
const live = () => docs.get(livePath);
const listed = (set: string) => (docs.get(setPath(set))!["tips"] as { id: string }[]).map((t) => t.id);

/** Every place that counts a tip: a set that holds or lists it, and the archive
 * when the tip is marked there or is nowhere else. A copy without the mark
 * beside a set is the list for Revolut, MobilePay and Monzo. */
function homesOf(id: string): string[] {
  const homes = new Set<string>();
  for (const [path, doc] of docs) {
    const set = path.match(/\/sessions\/([^/]+)(\/tips\/(.+))?$/);
    if (set === null) continue;
    if (set[3] === id) homes.add(set[1]!);
    if (set[3] === undefined && (doc["tips"] as { id: string }[]).some((t) => t.id === id)) homes.add(set[1]!);
  }
  const copy = archived(id);
  if (copy !== undefined && ("unassignedAtMs" in copy || homes.size === 0)) homes.add("archive");
  return [...homes];
}

// --- what fans, Stripe and the app do ---

const at = (ms: number) => vi.setSystemTime(T0 + ms);

async function revolutTip(name = ""): Promise<string> {
  const before = new Set(docs.keys());
  const res = { status: vi.fn(() => res), set: () => res, send: () => {} };
  await tipHandler({
    path: `/t/${JAR}/tips`, method: "POST", protocol: "https",
    get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
    rawBody: Buffer.from(JSON.stringify({ method: "revolut", amountMinor: 500, name, message: "", turnstileToken: "tok" })),
    headers: { "x-forwarded-for": "203.0.113.9, 216.239.36.53" }, socket: { remoteAddress: "169.254.8.129" },
  } as never, res as never);
  expect(res.status).toHaveBeenCalledWith(200);
  const path = [...docs.keys()].find((p) => !before.has(p) && /\/(tips|relayTips)\/relay_/.test(p));
  return path!.slice(path!.lastIndexOf("/") + 1);
}

/** Paid now; the checkout was opened [openedSec] earlier. */
async function cardTip(id: string, openedSec = 30) {
  const paid = Date.now() / 1000;
  const body = JSON.stringify({
    id: `evt_${id}`, type: "checkout.session.completed", created: paid,
    data: { object: {
      id, created: paid - openedSec, amount_total: 700, currency: "eur", livemode: false, payment_status: "paid",
      payment_link: LINK, payment_intent: "pi_1", custom_fields: [],
    } },
  });
  const signature = `t=${paid},v1=${createHmac("sha256", SECRET).update(`${paid}.${body}`).digest("hex")}`;
  const res = { status: vi.fn(() => res), set: () => res, json: () => res };
  await stripeWebhookHandler({
    method: "POST", path: `/stripe/webhook/${CONNECTION}`, rawBody: Buffer.from(body), get: () => signature,
  } as never, res as never);
  expect(res.status).toHaveBeenCalledWith(200);
}

const call = (data: Record<string, unknown>, uid = UID, provider = "google.com") =>
  ({ auth: { uid, token: { auth_time: T0 / 1000, firebase: { sign_in_provider: provider } } }, data }) as never;

/** The device's poll hands a payment it read from Stripe to the server. */
const polled = (id: string, paidAtMs: number) => stripeCatchUpHandler(call({ bandId: BAND, tips: [{
  id, amountMinor: 700, currency: "eur", createdAtMs: paidAtMs - 30 * SEC, paidAtMs, livemode: false, paymentLinkId: LINK,
}] }));

/** Start: the claim in live/current, then the set's own document. */
function claim(set: string, startMs: number) {
  docs.set(livePath, {
    active: true, bandId: BAND, sessionId: set, startedAtMs: T0 + startMs, leaderLeaseUntilMs: Date.now() + 45 * SEC,
  });
  docs.set(setPath(set), {
    id: set, startedAt: T0 + startMs, currency: "eur", goalMinor: 1_000, bankedMinor: 0, bankedJars: 0, tips: [],
  });
}
const renew = () => docs.set(livePath, { ...live()!, leaderLeaseUntilMs: Date.now() + 45 * SEC });
/** The final list as the app writes it, without touching live/current. */
function finish(set: string, endMs: number, tips: string[] = []) {
  docs.set(setPath(set), {
    ...docs.get(setPath(set))!, endedAt: T0 + endMs, tips: tips.map((id) => ({ id, amountMinor: 500, currency: "eur" })),
  });
}
const settle = (set: string, deviceNowMs = Date.now()) =>
  settleSetHandler(call({ bandId: BAND, sessionId: set, deviceNowMs }));

/** What the app does with a card tip from the minute before its set, in one
 * transaction (cloud_session_coordinator.dart, _takeIn). */
function appTakesIn(set: string, id: string) {
  const { unassignedAtMs, ...tip } = archived(id)!;
  if (unassignedAtMs === undefined) return;
  docs.set(`${setPath(set)}/tips/${id}`, inSet(set, id) ?? tip);
  docs.set(`${bandPath}/relayTips/${id}`, tip);
}

function mark(id: string, paidMs: number, extra = {}) {
  docs.set(`${bandPath}/relayTips/${id}`, {
    id, amountMinor: 500, currency: "eur", createdAt: T0 + paidMs, method: "revolut", verified: false,
    unassignedAtMs: T0 + paidMs, ...extra,
  });
}

beforeEach(async () => {
  vi.useFakeTimers({ toFake: ["Date"], now: T0 });
  vi.spyOn(console, "error").mockImplementation(() => {});
  resetDocs();
  quota.refuse = "";
  docs.set(bandPath, { name: "A" });
  docs.set(`jars/${JAR}`, {
    profile: { artistName: "Ana", message: "", currency: "eur", methods: { revolutUsername: "ana" } },
    ownerUid: UID, bandId: BAND, readerUids: [], createdAtMs: 0, lastSeenDay: 0, tipsDay: 0, tipsToday: 0, tipsTotal: 0,
  });
  docs.set(`stripeConnections/${CONNECTION}`, {
    uid: UID, bandId: BAND, state: "active", livemode: false, webhookEndpointId: "we_1",
    webhookSecret: await sealSecret(SECRET, testWrapper), paymentLinkId: LINK, requestLinks: {}, pastPaymentLinkIds: [],
    createdAtMs: 0, accountTag: "t", ledgerBuiltAtMs: 1, ledgerVersion: 1, verifiedAtMs: 1,
  });
  docs.set(`users/${UID}/private/stripe`, { connections: { [BAND]: CONNECTION } });
});
afterEach(() => {
  vi.restoreAllMocks();
  vi.useRealTimers();
});

describe("the mark", () => {
  it("is on a fan-page tip and a card tip that found no set, with the time of payment", async () => {
    const relay = await revolutTip();
    await cardTip("cs_1", 40);
    expect(archived(relay)).toMatchObject({ createdAt: T0, unassignedAtMs: T0 });
    // The checkout was opened earlier than it was paid.
    expect(archived("cs_1")).toMatchObject({ createdAt: T0 - 40 * SEC, unassignedAtMs: T0 });
    expect(ledger("cs_1")).toEqual({ place: "archive", paidAtMs: T0, storedAtMs: T0, storedBy: expect.any(String) as string });
  });

  it("is on a card tip of a band whose key the server still holds", async () => {
    const { state: _, ...keyHeldHere } = docs.get(`stripeConnections/${CONNECTION}`)!;
    docs.set(`stripeConnections/${CONNECTION}`, keyHeldHere);
    const stored: { path: string; data: Record<string, unknown> }[] = [];
    const batch = {
      create: (r: { path: string }, data: Record<string, unknown>) => stored.push({ path: r.path, data }),
      set: (r: { path: string }, data: Record<string, unknown>) => stored.push({ path: r.path, data }),
      commit: async () => {},
    };
    vi.spyOn(fakeDb, "batch").mockReturnValue(batch as never);
    await cardTip("cs_1", 40);
    claim("tonight", 0);
    await cardTip("cs_2", 40);
    const of = (part: string) => stored.find((w) => w.path.endsWith(part))!.data;
    expect(of("/relayTips/cs_1")).toMatchObject({ createdAt: T0 - 40 * SEC, unassignedAtMs: T0 });
    expect(of("/tonight/tips/cs_2")).not.toHaveProperty("unassignedAtMs");
    expect(of("processedEvents/cs_2")).toMatchObject({ paidAtMs: T0 });
  });

  it("is never on a tip that goes into a set", async () => {
    claim("tonight", 0);
    const relay = await revolutTip();
    await cardTip("cs_1");
    expect(inSet("tonight", relay)).toBeDefined();
    expect(inSet("tonight", relay)).not.toHaveProperty("unassignedAtMs");
    expect(inSet("tonight", "cs_1")).toBeDefined();
    expect(inSet("tonight", "cs_1")).not.toHaveProperty("unassignedAtMs");
  });
});

describe("case 2: the internet was off for minutes during a set", () => {
  it("the running set adopts what was paid meanwhile, once, and nothing else", async () => {
    const older = await revolutTip("Older");
    at(MIN);
    claim("tonight", MIN);
    at(MIN + 45 * SEC + SESSION_LEASE_STALE_MS + SEC); // no renewal arrived
    const relay = await revolutTip("Late");
    await cardTip("cs_late");
    expect(homesOf(relay)).toEqual(["archive"]);
    expect(inSet("tonight", "cs_late")).toBeUndefined();
    // A device's own copy of another tip, without the mark.
    docs.set(`${bandPath}/relayTips/relay_copy`, { id: "relay_copy", createdAt: Date.now(), amountMinor: 1, currency: "eur" });

    renew();
    expect(await settle("tonight")).toEqual({ ok: true, more: false });

    expect(homesOf(relay)).toEqual(["tonight"]);
    expect(homesOf("cs_late")).toEqual(["tonight"]);
    expect(homesOf(older)).toEqual(["archive"]);
    expect(homesOf("relay_copy")).toEqual(["archive"]);
    expect(inSet("tonight", relay)).toMatchObject({ id: relay, name: "Late", amountMinor: 500, verified: false });
    expect(inSet("tonight", relay)).not.toHaveProperty("unassignedAtMs");
    expect(ledger("cs_late")).toMatchObject({ place: "session", sessionId: "tonight" });
    expect(live()).toMatchObject({ active: true }); // a running set is not ended

    const before = new Map(docs);
    expect(await settle("tonight")).toEqual({ ok: true, more: false });
    expect(docs).toEqual(before);
  });

  it("a tip the device has already put into the set stays as it is", async () => {
    claim("tonight", 0);
    mark("relay_1", MIN);
    docs.set(`${setPath("tonight")}/tips/relay_1`, { id: "relay_1", amountMinor: 500, currency: "eur", createdAt: T0 + MIN });
    await settle("tonight");
    expect(inSet("tonight", "relay_1")).not.toHaveProperty("verified"); // confirmed by the artist
    expect(homesOf("relay_1")).toEqual(["tonight"]);
  });

  it("a set without an end that does not run adopts nothing", async () => {
    claim("abandoned", 0);
    mark("relay_1", MIN);
    at(10 * MIN); // the lease ran out
    expect(await settle("abandoned")).toEqual({ ok: true, more: false });
    claim("other", 9 * MIN); // live/current names another set
    await settle("abandoned");
    expect(homesOf("relay_1")).toEqual(["archive"]);
  });
});

describe("Stop while a fan's tip is on its way", () => {
  type Tx = Record<string, (...args: unknown[]) => unknown>;

  it.each([
    ["before the tip is stored", 0],
    ["and storing the tip has to start again", 1],
  ])("%s: it is stored once, in the archive, and still joins the set", async (_, lost) => {
    claim("tonight", 0);
    at(MIN);
    const real = fakeDb.runTransaction;
    const attempts: string[] = [];
    const stopped = () => {
      finish("tonight", 2 * MIN);
      docs.set(livePath, { ...live()!, active: false });
    };
    const store = vi.spyOn(fakeDb, "runTransaction");
    // An attempt that Firestore throws away, because somebody else wrote.
    for (let i = 0; i < lost; i++) {
      store.mockImplementationOnce(async (body) => {
        await real((tx) => body(new Proxy(tx as Tx, {
          get: (target, key) => ["create", "set", "update"].includes(String(key))
            ? (ref: { path: string }) => { attempts.push(ref.path); }
            : target[key as string],
        })));
        stopped();
        throw Object.assign(new Error("ABORTED: Transaction lock timeout."), { code: 10 });
      });
    }
    if (lost === 0) store.mockImplementationOnce((body) => { stopped(); return real(body); });
    const id = await revolutTip("Fan");
    // The lost attempt was for the set, with the same id.
    expect(attempts.filter((path) => path.includes("/tips/")).map((path) => path.split("/").at(-1)))
      .toEqual(Array(lost).fill(id));
    expect(homesOf(id)).toEqual(["archive"]);
    expect([...docs.keys()].filter((path) => path.includes("/relay_") && !path.includes("/notifications/"))).toHaveLength(1);

    await settle("tonight");
    expect(homesOf(id)).toEqual(["tonight"]);
    expect(listed("tonight")).toEqual([id]);
  });
});

describe("case 3: Stop without internet", () => {
  it("a set that ends while its tips are adopted takes none from after its end", async () => {
    claim("tonight", 0);
    mark("relay_1", 30 * SEC);
    mark("relay_2", 50 * SEC);
    at(MIN);
    renew();
    const real = fakeDb.runTransaction;
    vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce((body) => {
      finish("tonight", 45 * SEC);
      return real(body);
    });
    await settle("tonight");
    expect(homesOf("relay_1")).toEqual(["tonight"]);
    expect(listed("tonight")).toEqual(["relay_1"]);
    expect(homesOf("relay_2")).toEqual(["archive"]);
  });

  it("completes the list and the filled jars, and ends the set on the server", async () => {
    claim("tonight", 0);
    at(MIN);
    const seen = await revolutTip("Seen");
    at(2 * MIN);
    const unseen = await revolutTip("Unseen"); // in the set, but not on the device
    at(4 * MIN);
    const late = await revolutTip("Late"); // the server had given the set up
    at(5 * MIN);
    finish("tonight", 5 * MIN, [seen]);
    at(6 * MIN);
    const after = await revolutTip("After");

    await settle("tonight");

    expect(listed("tonight").sort()).toEqual([seen, unseen, late].sort());
    expect(docs.get(setPath("tonight"))).toMatchObject({ bankedMinor: 1_000, bankedJars: 1 }); // 15 € of 10 €
    expect(live()).toMatchObject({ active: false, endedAtMs: T0 + 5 * MIN });
    expect([seen, unseen, late].map(homesOf)).toEqual([["tonight"], ["tonight"], ["tonight"]]);
    expect(homesOf(after)).toEqual(["archive"]);

    const before = new Map(docs);
    await settle("tonight");
    expect(docs).toEqual(before);
  });

  it("makes the whole list when the device only knew the end", async () => {
    claim("tonight", 0);
    at(MIN);
    const tips = [await revolutTip("One"), await revolutTip("Two"), await revolutTip("Three")];
    finish("tonight", 5 * MIN);
    expect(listed("tonight")).toEqual([]);

    await settle("tonight");

    expect(listed("tonight").sort()).toEqual([...tips].sort());
    expect(docs.get(setPath("tonight"))).toMatchObject({ bankedMinor: 1_000, bankedJars: 1 }); // 15 € of 10 €
    expect(live()).toMatchObject({ active: false, endedAtMs: T0 + 5 * MIN });
  });

  it("a tip paid after the end leaves the set for the archive, with the mark", async () => {
    claim("tonight", 0);
    at(2 * MIN);
    const relay = await revolutTip("After"); // the server still thinks the set runs
    await cardTip("cs_after");
    expect(homesOf(relay)).toEqual(["tonight"]);
    // A second device copies every fan-page tip of a set into the archive.
    docs.set(`${bandPath}/relayTips/${relay}`, { ...inSet("tonight", relay)! });
    finish("tonight", MIN);

    await settle("tonight");

    expect(homesOf(relay)).toEqual(["archive"]);
    expect(archived(relay)).toMatchObject({ id: relay, name: "After", unassignedAtMs: T0 + 2 * MIN });
    expect(homesOf("cs_after")).toEqual(["archive"]);
    expect(ledger("cs_after")).toEqual({ place: "archive", paidAtMs: T0 + 2 * MIN, storedAtMs: T0 + 2 * MIN });
    expect(listed("tonight")).toEqual([]);
  });

  it("a card tip counts by its payment, not by when its checkout was opened", async () => {
    claim("tonight", 0);
    at(MIN + 10 * SEC);
    await cardTip("cs_1", 30); // opened before Stop, paid after it
    docs.set(`${setPath("tonight")}/tips/cs_2`, { id: "cs_2", createdAt: T0 + 50 * SEC, amountMinor: 1, currency: "eur" });
    docs.set("processedEvents/cs_2", { paidAtMs: T0 + MIN + SEC }); // the same, in a band whose key the server holds
    finish("tonight", MIN);
    await settle("tonight");
    expect(homesOf("cs_1")).toEqual(["archive"]);
    expect(homesOf("cs_2")).toEqual(["archive"]);
  });

  it("a tip that the final list holds stays, whatever its time", async () => {
    claim("tonight", 0);
    at(2 * MIN);
    const relay = await revolutTip();
    finish("tonight", MIN, [relay]);
    await settle("tonight");
    expect(homesOf(relay)).toEqual(["tonight"]);
    expect(inSet("tonight", relay)).toBeDefined();
  });

  it("another set in live/current goes on", async () => {
    claim("first", 0);
    finish("first", MIN);
    claim("second", 2 * MIN);
    await settle("first");
    expect(live()).toMatchObject({ active: true, sessionId: "second" });
  });
});

describe("a card tip that is reported again after Stop", () => {
  /** Stop without internet after a minute; the server thinks the set runs. */
  async function paidAfterStop() {
    claim("tonight", 0);
    at(2 * MIN);
    await cardTip("cs_1");
    expect(homesOf("cs_1")).toEqual(["tonight"]);
    finish("tonight", MIN);
  }

  it.each([
    ["the app", () => polled("cs_1", T0 + 2 * MIN)],
    ["Stripe", () => cardTip("cs_1")],
  ])("by %s: a tip paid after it is in the general list, once, without settleSet", async (_, again) => {
    await paidAfterStop();
    const bells = [...docs.keys()].filter((p) => p.includes("/notifications/")).length;
    await again();
    const moved = new Map(docs);
    await again();
    expect(docs).toEqual(moved);
    expect(archived("cs_1")).toMatchObject({ id: "cs_1", amountMinor: 700, unassignedAtMs: T0 + 2 * MIN });
    expect(inSet("tonight", "cs_1")).toBeUndefined();
    expect(listed("tonight")).toEqual([]);
    expect(homesOf("cs_1")).toEqual(["archive"]);
    expect(ledger("cs_1")).toEqual({ place: "archive", paidAtMs: T0 + 2 * MIN, storedAtMs: T0 + 2 * MIN });
    expect([...docs.keys()].filter((p) => p.includes("/notifications/"))).toHaveLength(bells);
  });

  it("the stored time of payment counts, not the one that is reported", async () => {
    await paidAfterStop();
    await polled("cs_1", T0 + 30 * SEC);
    expect(homesOf("cs_1")).toEqual(["archive"]);
  });

  it("a tip paid before it joins the list, and a listed one stays", async () => {
    claim("tonight", 0);
    at(30 * SEC);
    await cardTip("cs_1");
    at(2 * MIN);
    await cardTip("cs_2");
    finish("tonight", MIN, ["cs_2"]);
    await polled("cs_1", T0 + 30 * SEC);
    await polled("cs_2", T0 + 2 * MIN);
    expect(listed("tonight").sort()).toEqual(["cs_1", "cs_2"]);
    expect(homesOf("cs_2")).toEqual(["tonight"]);
  });
});

describe("a device that was offline stopped a set that another one plays on", () => {
  /** The laptop's Stop at one minute. The phone's last renewal was at [ms]. */
  async function phoneRenewed(ms: number) {
    claim("tonight", 0);
    at(90 * SEC);
    await cardTip("cs_1");
    finish("tonight", MIN);
    at(ms);
    renew();
    at(3 * MIN);
    mark("relay_1", 100 * SEC);
  }

  it("the set goes on, keeps its tips and adopts more", async () => {
    await phoneRenewed(MIN + 31 * SEC);
    await polled("cs_1", T0 + 90 * SEC);
    expect(homesOf("cs_1")).toEqual(["tonight"]);
    await settle("tonight");
    expect(live()).toMatchObject({ active: true });
    expect(homesOf("cs_1")).toEqual(["tonight"]);
    expect(homesOf("relay_1")).toEqual(["tonight"]);
  });

  it("a renewal up to 30 s after the end is not taken for playing on", async () => {
    await phoneRenewed(MIN + 30 * SEC);
    await settle("tonight");
    expect(live()).toMatchObject({ active: false, endedAtMs: T0 + MIN });
    expect(homesOf("cs_1")).toEqual(["archive"]);
    expect(homesOf("relay_1")).toEqual(["archive"]);
  });

  it("when the other device fell silent: not ended here, the tips follow the end, and return with it", async () => {
    await phoneRenewed(2 * MIN);
    at(2 * MIN + 45 * SEC + SESSION_LEASE_STALE_MS);
    await settle("tonight");
    expect(live()).toMatchObject({ active: true });
    expect(homesOf("cs_1")).toEqual(["archive"]);
    renew();
    await settle("tonight");
    expect(homesOf("cs_1")).toEqual(["tonight"]);
    expect(homesOf("relay_1")).toEqual(["tonight"]);
  });
});

describe("giving back fails halfway", () => {
  type Tx = Record<string, (...args: { path: string }[]) => unknown>;
  const real = fakeDb.runTransaction;

  async function lateTip(): Promise<string> {
    claim("tonight", 0);
    at(2 * MIN);
    await cardTip("cs_after");
    finish("tonight", MIN);
    return "cs_after";
  }

  it.each(["set", "delete"])("at its %s: the tip stays in the set, and the next call moves it", async (step) => {
    const id = await lateTip();
    vi.spyOn(fakeDb, "runTransaction").mockImplementation((body) => real((tx) => body(new Proxy(tx as Tx, {
      get: (t, name: string) => name !== step ? t[name] : (...args: { path: string }[]) => {
        if (args[0]!.path.endsWith(`/${id}`)) throw new Error("connection lost");
        return t[name]!(...args);
      },
    }))));
    await expect(settle("tonight")).rejects.toMatchObject({ code: "unavailable" });
    expect(homesOf(id)).toEqual(["tonight"]);
    expect(archived(id)).toBeUndefined();
    expect(ledger(id)).toMatchObject({ place: "session" });

    vi.mocked(fakeDb.runTransaction).mockRestore();
    await settle("tonight");
    expect(homesOf(id)).toEqual(["archive"]);
  });

  it("after the commit, so that Firestore repeats it: the tip is in the archive only", async () => {
    const id = await lateTip();
    let dropped = false;
    vi.spyOn(fakeDb, "runTransaction").mockImplementation(async (body) => {
      const answer = await real(body);
      if (!dropped && archived(id) !== undefined) {
        dropped = true;
        throw new Error("Transaction is invalid or closed");
      }
      return answer;
    });
    await settle("tonight");
    expect(dropped).toBe(true);
    expect(homesOf(id)).toEqual(["archive"]);
    expect(inSet("tonight", id)).toBeUndefined();
  });
});

describe("case 4: a new set shortly after", () => {
  it("adopts the tips the first one gave back", async () => {
    claim("first", 0);
    at(90 * SEC);
    const relay = await revolutTip(); // paid in the second set, routed to the first
    await cardTip("cs_1");
    finish("first", MIN);
    at(2 * MIN);
    await settle("first");
    claim("second", 80 * SEC);
    await settle("second");
    expect(homesOf(relay)).toEqual(["second"]);
    expect(homesOf("cs_1")).toEqual(["second"]);
    expect(ledger("cs_1")).toMatchObject({ place: "session", sessionId: "second", paidAtMs: T0 + 90 * SEC });
  });

  it("Stop and Go live, both offline: a card tip that both devices and Stripe report ends in the new set only", async () => {
    claim("first", 0);
    at(90 * SEC);
    await cardTip("cs_1");
    at(2 * MIN);
    finish("first", MIN);
    // The new stage polls Stripe before the first set is settled. That must not
    // write the tip into the finished list of the first one.
    await polled("cs_1", T0 + 90 * SEC);
    expect(homesOf("cs_1")).toEqual(["archive"]);
    await settle("first");
    claim("second", 80 * SEC);
    await polled("cs_1", T0 + 90 * SEC);
    await settle("second");
    expect(homesOf("cs_1")).toEqual(["second"]);
  });

  it.each([
    ["later", "tablet"],
    ["earlier", "phone"],
  ])("a new set on a second device, the first set finished %s: the card tip is in the set of the %s", async (when, home) => {
    claim("phone", 0);
    // The phone has no internet, and its lease has run out.
    at(4 * MIN);
    await cardTip("cs_1");
    expect(homesOf("cs_1")).toEqual(["archive"]);
    at(4.5 * MIN);
    claim("tablet", 4.5 * MIN);
    await polled("cs_1", T0 + 4 * MIN);
    expect(homesOf("cs_1")).toEqual(["archive"]);

    // The phone is back. Its set ended where the next one began.
    const finishPhone = async () => {
      finish("phone", 4.5 * MIN);
      await settle("phone");
    };
    if (when === "earlier") await finishPhone();
    appTakesIn("tablet", "cs_1");
    if (when === "later") await finishPhone();
    expect(homesOf("cs_1")).toEqual([home]);

    // Another report and the end of the new set change nothing.
    await polled("cs_1", T0 + 4 * MIN);
    finish("tablet", 6 * MIN, home === "tablet" ? ["cs_1"] : []);
    at(7 * MIN);
    await settle("tablet");
    await settle("phone");
    expect(homesOf("cs_1")).toEqual([home]);
  });

  it("two sets that overlap cannot both take a tip", async () => {
    claim("first", 0);
    finish("first", 5 * MIN);
    claim("second", 4 * MIN);
    finish("second", 9 * MIN);
    mark("relay_1", 4.5 * MIN);
    at(10 * MIN);
    await Promise.all([settle("first"), settle("second")]);
    expect(homesOf("relay_1")).toHaveLength(1);
  });

  it("through every order of the calls, each tip has exactly one home", async () => {
    for (const order of [["first", "second"], ["second", "first"], ["first", "second", "first"], ["second", "first", "second"]]) {
      resetDocs();
      docs.set(bandPath, { name: "A" });
      at(0);
      claim("first", 0);
      finish("first", MIN);
      at(2 * MIN);
      claim("second", 2 * MIN);
      finish("second", 3 * MIN);
      const times = { relay_a: 30, relay_b: 60, relay_c: 90, relay_d: 120, relay_e: 180, relay_f: 200 };
      for (const [id, sec] of Object.entries(times)) mark(id, sec * SEC);
      for (const id of ["relay_g", "relay_h"]) {
        docs.set(`${setPath("first")}/tips/${id}`, { id, amountMinor: 1, currency: "eur", createdAt: T0 + (id === "relay_g" ? 50 : 130) * SEC });
      }
      at(5 * MIN);
      for (const set of [...order, ...order]) await settle(set);
      expect([..."abcdefgh"].map((l) => homesOf(`relay_${l}`)), order.join()).toEqual([
        ["first"], ["first"], ["archive"], ["second"], ["second"], ["archive"], ["first"], ["second"],
      ]);
    }
  });
});

describe("the call", () => {
  it("moves at most 300 tips and says that more are waiting", async () => {
    claim("tonight", 0);
    for (let i = 0; i < TIPS_PER_CALL + 1; i++) mark(`relay_${i}`, SEC + i);
    finish("tonight", MIN);
    docs.set(`${setPath("tonight")}/tips/relay_x`, { id: "relay_x", amountMinor: 1, currency: "eur", createdAt: T0 + SEC });
    expect(await settle("tonight")).toEqual({ ok: true, more: true });
    expect(listed("tonight")).toHaveLength(TIPS_PER_CALL);
    expect(await settle("tonight")).toEqual({ ok: true, more: false });
    expect(listed("tonight")).toHaveLength(TIPS_PER_CALL + 2);
  });

  it("reads the set's times on the device's clock, and ignores a small difference", async () => {
    // The device is an hour behind: its "19:00 to 19:01" is ours an hour later.
    claim("tonight", 0);
    finish("tonight", MIN);
    mark("relay_in", 60 * MIN + 30 * SEC);
    mark("relay_out", 30 * SEC);
    at(65 * MIN);
    await settle("tonight", T0 + 5 * MIN);
    expect(homesOf("relay_in")).toEqual(["tonight"]);
    expect(homesOf("relay_out")).toEqual(["archive"]);
    expect(live()).toMatchObject({ endedAtMs: T0 + MIN }); // as the app writes it

    mark("relay_first", SEC); // a shift of 5 s would leave it outside
    await settle("tonight", Date.now() - 4_999);
    expect(homesOf("relay_first")).toEqual(["tonight"]);
  });

  it("is open to a guest", async () => {
    claim("tonight", 0);
    mark("relay_1", SEC);
    await settleSetHandler(call({ bandId: BAND, sessionId: "tonight", deviceNowMs: Date.now() }, UID, "anonymous"));
    expect(homesOf("relay_1")).toEqual(["tonight"]);
  });

  it("is refused to everybody else, and nothing moves", async () => {
    claim("tonight", 0);
    mark("relay_1", SEC);
    const input = { bandId: BAND, sessionId: "tonight", deviceNowMs: Date.now() };
    const before = new Map(docs);
    const refused = (request: never, error: object) => expect(settleSetHandler(request)).rejects.toMatchObject(error);

    await refused({ data: input } as never, { code: "unauthenticated" });
    await refused(call(input, "uid_other"), { code: "failed-precondition", details: { reason: "no-band" } });
    await refused(call({ ...input, bandId: "gone" }), { code: "failed-precondition", details: { reason: "no-band" } });
    await refused(call({ ...input, sessionId: "gone" }), { code: "failed-precondition", details: { reason: "no-set" } });
    for (const bad of [{ bandId: "a/b" }, { sessionId: "a/b" }, { deviceNowMs: "now" }, { deviceNowMs: NaN }]) {
      await refused(call({ ...input, ...bad }), { code: "invalid-argument" });
    }
    quota.refuse = "settle-";
    await refused(call(input), { code: "resource-exhausted" });
    quota.refuse = "";
    expect(docs).toEqual(before);

    docs.set(`accountDeletions/${UID}`, { uid: UID });
    await refused(call(input), { code: "failed-precondition", details: { reason: "account-deleted" } });
    docs.delete(`accountDeletions/${UID}`);
    docs.set(`users/${UID}/private/security`, { sessionsValidAfterMs: T0 + 1 });
    await refused(call(input), { code: "unauthenticated" });
    expect(homesOf("relay_1")).toEqual(["archive"]);
  });
});
