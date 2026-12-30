/// The tips that wait on a page without an account, when the page moves into
/// one (claimJar): through the real handlers, from the fan's form to the band's
/// history. Every tip that waited is in the account once, and in no other one.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { sha256Hex } from "../src/auth";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

/** What happens while Turnstile checks a fan: tip.ts has read the page by then. */
const { turnstile } = vi.hoisted(() => ({ turnstile: { meanwhile: async () => {} } }));
vi.mock("../src/turnstile", () => ({
  verifyTurnstile: async () => {
    await turnstile.meanwhile();
    return true;
  },
}));
vi.mock("../src/params", async (original) => ({
  ...(await original<object>()),
  IP_HASH_SALT: { value: () => "test-salt" },
  TURNSTILE_SECRET: { value: () => "test-secret" },
  TURNSTILE_SITE_KEY: { value: () => "test-sitekey" },
}));
vi.mock("../src/store", async (original) => {
  const { fakeDb } = await import("./fake-firestore");
  return { ...(await original<object>()), db: () => fakeDb, bumpQuota: async () => true };
});

import { claimJarHandler } from "../src/jars";
import { settleSetHandler } from "../src/set-settle";
import { MAX_PENDING } from "../src/store";
import { tipHandler } from "../src/tip";
import { MOVE_TERMS_VERSION } from "../src/waiting-tips";

const SEC = 1_000;
const MIN = 60 * SEC;
const UID = "uid_artist";
const OTHER = "uid_other";
const BAND = "band_a";
const JAR = "j".repeat(26);
const SECRET = "secret-of-the-page";
const T0 = Date.UTC(2027, 5, 12, 19, 0, 0);

const at = (ms: number) => vi.setSystemTime(T0 + ms);
const jarPath = `jars/${JAR}`;
const ids = (collection: string) =>
  [...docs.keys()].filter((p) => p.startsWith(`${collection}/`)).map((p) => p.slice(collection.length + 1));
const waiting = () => ids(`${jarPath}/pendingTips`);
const archive = (uid = UID) => ids(`users/${uid}/bands/${BAND}/relayTips`);
const archived = (id: string) => docs.get(`users/${UID}/bands/${BAND}/relayTips/${id}`);
const inSet = (set: string) => ids(`users/${UID}/bands/${BAND}/sessions/${set}/tips`);

/** A fan's tip, sent now. Returns the id it waits under, or null. */
async function fanTips(name: string, extra: Record<string, unknown> = {}): Promise<string | null> {
  const before = new Set(waiting());
  const res = { status: vi.fn(() => res), set: () => res, send: () => {} };
  await tipHandler({
    path: `/t/${JAR}/tips`, method: "POST", protocol: "https",
    get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
    rawBody: Buffer.from(JSON.stringify({
      method: "revolut", amountMinor: 500, name, message: "", turnstileToken: "tok", ...extra,
    })),
    headers: { "x-forwarded-for": "203.0.113.9, 216.239.36.53" }, socket: { remoteAddress: "169.254.8.129" },
  } as never, res as never);
  expect(res.status).toHaveBeenCalledWith(200);
  return waiting().find((id) => !before.has(id)) ?? null;
}

const call = (uid: string, data: Record<string, unknown>) =>
  ({ auth: { uid, token: { auth_time: T0 / 1000, firebase: { sign_in_provider: "google.com" } } }, data }) as never;

/** The account connects the page, as RelayKeepalive does. */
const connect = (uid = UID) => claimJarHandler(call(uid, { jarId: JAR, secret: SECRET, owned: true, bandId: BAND }));
/** A device without an account opens its feed, and so does readPendingTips. */
const join = (uid = "uid_transport") => claimJarHandler(call(uid, { jarId: JAR, secret: SECRET }));

/** The artist accepts the terms in the app. */
const accept = (version: unknown, uid = UID) => docs.set(`users/${uid}`, { termsAcceptance: { version, language: "en" } });

function startSet(set: string, startedAtMs: number) {
  docs.set(`users/${UID}/live/current`, {
    active: true, bandId: BAND, sessionId: set, startedAtMs, leaderLeaseUntilMs: Date.now() + 45 * SEC,
  });
  docs.set(`users/${UID}/bands/${BAND}/sessions/${set}`, {
    id: set, startedAt: startedAtMs, currency: "eur", goalMinor: 1_000, bankedMinor: 0, bankedJars: 0, tips: [],
  });
}

beforeEach(() => {
  vi.useFakeTimers({ toFake: ["Date"] });
  at(0);
  resetDocs();
  turnstile.meanwhile = async () => {};
  docs.set(jarPath, {
    profile: { artistName: "Ana", message: "", currency: "eur", methods: { revolutUsername: "ana" } },
    ownerUid: null, readerUids: ["uid_transport"], createdAtMs: 0, lastSeenDay: 0,
    tipsDay: 0, tipsToday: 0, tipsTotal: 0, expiresAt: { toMillis: () => T0 + 90 * 24 * 60 * MIN },
    requestsConfig: { enabled: true, defaultPriceMinor: 300, methods: ["revolut"], songs: [{ id: "s1", title: "Wonderwall" }] },
    requestsLive: { openUntilMs: T0 + 12 * 60 * MIN, updatedAtMs: T0, currency: "eur", songs: {} },
  });
  docs.set(`${jarPath}/private/auth`, { secretHash: sha256Hex(SECRET) });
  docs.set(`users/${UID}/bands/${BAND}`, { name: "Ana" });
  for (const uid of [UID, OTHER]) accept(MOVE_TERMS_VERSION, uid);
});
afterEach(() => {
  vi.restoreAllMocks();
  vi.useRealTimers();
});

describe("only for an artist who has accepted the terms that say so", () => {
  it.each([
    ["no account document", undefined],
    ["nothing accepted", {}],
    ["the terms before", { termsAcceptance: { version: "2026-12-28", language: "en" } }],
    ["a version that is no text", { termsAcceptance: { version: 20270101 } }],
  ])("%s: the page is connected, and the tips stay in the queue", async (_, account) => {
    if (account) docs.set(`users/${UID}`, account);
    else docs.delete(`users/${UID}`);
    const ada = await fanTips("Ada");

    await connect();

    expect(waiting()).toEqual([ada]);
    expect(archive()).toEqual([]);
    expect(docs.get(jarPath)).toMatchObject({ ownerUid: UID, bandId: BAND });
  });

  it("accepted later: the next opening of the app takes along what still waits", async () => {
    accept("2026-12-28");
    const ada = await fanTips("Ada");
    await connect();
    accept(MOVE_TERMS_VERSION);

    await connect();

    expect(waiting()).toEqual([]);
    expect(archive()).toEqual([`relay_${ada}`]);
  });

  it("later terms include it", async () => {
    accept("2027-03-01");
    const ada = await fanTips("Ada");
    await connect();
    expect(archive()).toEqual([`relay_${ada}`]);
  });
});

describe("a page moves into an account", () => {
  it("every waiting tip comes along, once, as it was paid", async () => {
    const ada = await fanTips("Ada", { message: "great show" });
    at(1 * MIN);
    const song = await fanTips("Bob", { amountMinor: undefined, songId: "s1" });
    at(10 * MIN);

    await connect();

    expect(waiting()).toEqual([]);
    expect(archive().sort()).toEqual([`relay_${ada}`, `relay_${song}`].sort());
    expect(archived(`relay_${ada}`)).toEqual({
      id: `relay_${ada}`, amountMinor: 500, currency: "eur", createdAt: T0, name: "Ada", message: "great show",
      livemode: true, viaService: true, method: "revolut", verified: false,
      unassignedAtMs: T0, updatedAtMs: T0 + 10 * MIN,
    });
    expect(archived(`relay_${song}`)).toMatchObject({
      amountMinor: 300, name: "Bob", songId: "s1", songTitle: "Wonderwall", createdAt: T0 + MIN, unassignedAtMs: T0 + MIN,
    });
  });

  it("no notification comes for them", async () => {
    await fanTips("Ada");
    await connect();
    expect(archive()).toHaveLength(1);
    expect(ids(`users/${UID}/notifications`)).toEqual([]);
  });

  it("a second claim changes nothing", async () => {
    await fanTips("Ada");
    await connect();
    const after = structuredClone(archive().map(archived));
    expect(after).toHaveLength(1);
    at(MIN);
    await connect();
    expect(archive().map(archived)).toEqual(after);
  });

  it("a claim that fails leaves the page and its tips as they were, and the next one moves them", async () => {
    const ada = await fanTips("Ada");
    const run = fakeDb.runTransaction;
    vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce((body) => run(async (tx) => {
      await body(tx);
      throw new Error("aborted");
    }));
    await expect(connect()).rejects.toThrow("aborted");
    expect(docs.get(jarPath)).toMatchObject({ ownerUid: null });
    expect(waiting()).toEqual([ada]);

    await connect();
    expect(waiting()).toEqual([]);
    expect(archive()).toEqual([`relay_${ada}`]);
  });

  it("tips still waiting on a page that is connected already come with the next claim", async () => {
    const ada = await fanTips("Ada");
    Object.assign(docs.get(jarPath)!, { ownerUid: UID, bandId: BAND });
    await connect();
    expect(waiting()).toEqual([]);
    expect(archive()).toEqual([`relay_${ada}`]);
  });

  it("a tip that is sent while the page moves goes into the account", async () => {
    turnstile.meanwhile = async () => { await connect(); };
    expect(await fanTips("Ada")).toBeNull();
    expect(waiting()).toEqual([]);
    expect(archive()).toHaveLength(1);
    expect(archived(archive()[0]!)).toMatchObject({ name: "Ada", unassignedAtMs: T0 });
  });
});

describe("a tip counts once", () => {
  it("the history that the app uploaded has it already", async () => {
    const ada = await fanTips("Ada");
    // Shown and saved on the device, which then lost its connection.
    const uploaded = { id: `relay_${ada}`, amountMinor: 500, name: "Ada", verified: true };
    docs.set(`users/${UID}/bands/${BAND}/relayTips/relay_${ada}`, uploaded);
    await connect();
    expect(waiting()).toEqual([]);
    expect(archived(`relay_${ada}`)).toEqual(uploaded);
  });

  it("a device without an account reads the page and moves nothing", async () => {
    const ada = await fanTips("Ada");
    await join();
    await join(UID);
    expect(waiting()).toEqual([ada]);
    expect(archive()).toEqual([]);
  });
});

describe("the set a waiting tip belongs to", () => {
  it("runs already: paid since its start into the set, paid before into the archive", async () => {
    const early = await fanTips("Early");
    at(5 * MIN);
    startSet("tonight", T0 + 2 * MIN);
    const during = await fanTips("During");
    await connect();
    expect(inSet("tonight")).toEqual([`relay_${during}`]);
    expect(docs.get(`users/${UID}/bands/${BAND}/sessions/tonight/tips/relay_${during}`)).not.toHaveProperty("unassignedAtMs");
    expect(archive()).toEqual([`relay_${early}`]);
  });

  it("is known only later: settleSet finds the tip by the time it was paid", async () => {
    const early = await fanTips("Early");
    at(5 * MIN);
    const during = await fanTips("During");
    at(20 * MIN);
    await connect();
    startSet("tonight", T0 + 2 * MIN);
    await settleSetHandler(call(UID, { bandId: BAND, sessionId: "tonight", deviceNowMs: Date.now() }));
    expect(inSet("tonight")).toEqual([`relay_${during}`]);
    expect(archived(`relay_${early}`)).toHaveProperty("unassignedAtMs", T0);
  });
});

describe("tips of one account never land in another", () => {
  it("another account takes the page over: what waited before that stays behind, on every claim", async () => {
    const theirs = await fanTips("Theirs");
    Object.assign(docs.get(jarPath)!, { ownerUid: OTHER, bandId: null });
    at(MIN);
    await connect();
    await connect();
    expect(archive()).toEqual([]);
    expect(waiting()).toEqual([theirs]);

    at(2 * MIN);
    await fanTips("Ours");
    expect(archive()).toHaveLength(1);
  });
});

it("the queue of a page without an account keeps its newest tips", async () => {
  for (let i = 0; i < MAX_PENDING; i++) {
    docs.set(`${jarPath}/pendingTips/old${String(i).padStart(2, "0")}`, { tsMs: T0 - 1_000 + i });
  }
  const ada = await fanTips("Ada");
  expect(waiting()).toHaveLength(MAX_PENDING);
  expect(waiting()).toContain(ada);
  expect(waiting()).not.toContain("old00");
});
