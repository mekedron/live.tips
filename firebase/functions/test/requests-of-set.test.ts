/// The votes of a set on the fan page with several devices, or a new tip page
/// link: through the real handlers, with what each device says in the order it
/// can reach the server. The same against real Firestore is in test-emulator/.

import { createHmac } from "node:crypto";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

const { testWrapper } = vi.hoisted(() => ({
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
  return { ...(await original<object>()), db: () => fakeDb, bumpQuota: async () => true };
});

import { sha256Hex } from "../src/auth";
import { setJarRequestsHandler } from "../src/jars";
import { sealSecret } from "../src/stripe-crypto";
import { stripeWebhookHandler } from "../src/stripe-webhook";
import { bumpJarRequestsForBand } from "../src/tip-destination";
import { tipHandler } from "../src/tip";

const UID = "uid_artist";
const BAND = "band_a";
const OLD_PAGE = "o".repeat(26);
const PAGE = "n".repeat(26);
const LAST_NIGHT = "ses_mk0a1b2c";
const SET = "ses_mkb3d4e5";
const CONNECTION = "0123456789abcdef0123456789abcdef";
const SECRET = `whsec_${"0".repeat(32)}`;

const bandPath = `users/${UID}/bands/${BAND}`;
const tipsPath = `${bandPath}/sessions/${SET}/tips`;

type Song = { t: number; c: number; s: string };
const live = (page = PAGE) => docs.get(`jars/${page}`)!["requestsLive"] as Record<string, unknown> | undefined;
const votes = (page = PAGE) => live(page)!["songs"] as Record<string, Song>;
const played = (t: number, c: number): Song => ({ t, c, s: "p" });
const queued = (t: number, c: number): Song => ({ t, c, s: "q" });

function page(id: string, requestsLive?: Record<string, unknown>) {
  docs.set(`jars/${id}`, {
    profile: { artistName: "Ana", message: "", currency: "eur", methods: { revolutUsername: "ana" } },
    ownerUid: UID, bandId: BAND, readerUids: [UID], createdAtMs: 0, lastSeenDay: 0,
    tipsDay: 0, tipsToday: 0, tipsTotal: 0, expiresAt: { toMillis: () => Date.now() + 1e9 },
    requestsConfig: {
      enabled: true, defaultPriceMinor: 300, methods: ["revolut", "stripe"],
      songs: [{ id: "s1", title: "Wonderwall" }, { id: "s2", title: "Hallelujah" }],
    },
    ...(requestsLive === undefined ? {} : { requestsLive }),
  });
  docs.set(`jars/${id}/private/auth`, { secretHash: sha256Hex("sec") });
}
const lastNight = () => ({
  openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur", resetBy: LAST_NIGHT,
  songs: { old: queued(900, 3) },
});

/** What a device says to a page about its set. */
const say = (data: Record<string, unknown>, to = PAGE) => setJarRequestsHandler({
  auth: { uid: UID, token: { auth_time: Date.now() / 1000 } }, data: { jarId: to, ...data },
} as never);
const names = (queue: Record<string, Song> = {}, open: boolean | null = true, set = SET) =>
  say({ queue, resetBy: set, ...(open === null ? {} : { open }) });

let fans = 0;
async function fanPays(songId = "s1", on = PAGE): Promise<number> {
  const res = { status: vi.fn(() => res), set: () => res, send: () => {} };
  await tipHandler({
    path: `/t/${on}/tips`, method: "POST", protocol: "https",
    get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
    rawBody: Buffer.from(JSON.stringify({ method: "revolut", songId, name: `Fan ${++fans}`, message: "", turnstileToken: "tok" })),
    headers: { "x-forwarded-for": "203.0.113.9, 216.239.36.53" }, socket: { remoteAddress: "169.254.8.129" },
  } as never, res as never);
  return (res.status.mock.calls as unknown as number[][])[0]![0]!;
}

/** A song paid by card, as Stripe reports it. */
async function cardPaid(id: string) {
  const paid = Math.floor(Date.now() / 1000);
  const body = JSON.stringify({
    id: `evt_${id}`, type: "checkout.session.completed", created: paid,
    data: { object: {
      id, created: paid - 30, amount_total: 300, currency: "eur", livemode: false, payment_status: "paid",
      payment_link: "plink_Song1", payment_intent: "pi_1", custom_fields: [],
    } },
  });
  const signature = `t=${paid},v1=${createHmac("sha256", SECRET).update(`${paid}.${body}`).digest("hex")}`;
  const res = { status: vi.fn(() => res), set: () => res, json: () => res };
  await stripeWebhookHandler({
    method: "POST", path: `/stripe/webhook/${CONNECTION}`, rawBody: Buffer.from(body), get: () => signature,
  } as never, res as never);
  expect(res.status).toHaveBeenCalledWith(200);
}

beforeEach(async () => {
  resetDocs();
  docs.set(bandPath, { name: "A", relayJar: { jarId: PAGE } });
  docs.set(`users/${UID}/live/current`, {
    active: true, bandId: BAND, sessionId: SET, leaderLeaseUntilMs: Date.now() + 45_000,
  });
  docs.set(`${bandPath}/sessions/${SET}`, { id: SET, startedAt: Date.now() - 3_600_000, tips: [] });
  docs.set(`stripeConnections/${CONNECTION}`, {
    uid: UID, bandId: BAND, state: "active", livemode: false, webhookEndpointId: "we_1",
    webhookSecret: await sealSecret(SECRET, testWrapper), paymentLinkId: "plink_Tip1", pastPaymentLinkIds: [],
    requestLinks: { plink_Song1: { songId: "s1", title: "Wonderwall" } },
    createdAtMs: 0, accountTag: "t", ledgerBuiltAtMs: 1, ledgerVersion: 1, verifiedAtMs: 1,
  });
});

describe("case 1: a fan pays through the old page around a new link", () => {
  it("after the new page got its list: the song is there once a device has heard of it", async () => {
    page(OLD_PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    page(PAGE);
    await names();
    await fanPays("s1", OLD_PAGE);
    expect(votes()).toEqual({});

    await names({ s1: queued(300, 1) }, null);
    expect(votes()).toEqual({ s1: queued(300, 1) });
  });

  it("a song with too few votes gets the missing one, and a repeat changes nothing", async () => {
    page(OLD_PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    page(PAGE);
    await names();
    await fanPays("s1", OLD_PAGE);
    await fanPays("s1", PAGE);
    expect(votes()["s1"]!.c).toBe(1);

    for (let i = 0; i < 2; i++) {
      await names({ s1: played(600, 2) }, null);
      expect(votes()).toEqual({ s1: played(600, 2) });
    }
  });
});

describe("cases 2 and 4: the first list comes from a device that lacks tips", () => {
  for (const named of [undefined, LAST_NIGHT]) {
    it(`the page gets the songs of the set, not of the message (${named ?? "a new page"})`, async () => {
      page(OLD_PAGE, { ...lastNight(), resetBy: SET, songs: {} });
      page(PAGE, named === undefined ? undefined : lastNight());
      await fanPays("s1", OLD_PAGE);
      await fanPays("s2", OLD_PAGE);

      await names({ s1: played(1, 1) }, false);
      expect(votes()).toEqual({ s1: played(300, 1), s2: queued(300, 1) });
      expect(live()).toMatchObject({ resetBy: SET, openUntilMs: 0, currency: "eur" });
    });
  }
});

describe("case 3: another device opened the page before the set was named", () => {
  it("the paid song stays, and last night's songs go", async () => {
    page(PAGE, { ...lastNight(), openUntilMs: 0 });
    // An app from before this change names no set here.
    await say({ open: true, statuses: {} });
    await fanPays("s1");
    await names();
    expect(votes()).toEqual({ s1: queued(300, 1) });
  });
});

describe("a tip is counted once", () => {
  it("a card tip that the list took in before its own count", async () => {
    page(PAGE, lastNight());
    // Stored, and the page is named before the webhook counts it.
    docs.set(`${tipsPath}/cs_1`, { id: "cs_1", amountMinor: 300, currency: "eur", songId: "s1", createdAt: 1 });
    await names();
    expect(votes()).toEqual({ s1: queued(300, 1) });
    await bumpJarRequestsForBand(fakeDb as never, UID, BAND, "s1", 300, Date.now(), "cs_1");
    expect(votes()).toEqual({ s1: queued(300, 1) });

    await cardPaid("cs_2");
    expect(votes()).toEqual({ s1: queued(600, 2) });
  });

  it("a fan's tip that arrives at the same moment, before or after", async () => {
    page(PAGE, lastNight());
    await Promise.all([fanPays("s1"), names(), fanPays("s1"), names({ s1: queued(300, 1) }), fanPays("s2")]);
    expect(votes()).toEqual({ s1: queued(600, 2), s2: queued(300, 1) });
  });

  it("a tip that is counted is stored, too", async () => {
    page(PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    // Storing the tip fails: then the vote must not stand there alone.
    const { runTransaction } = fakeDb;
    fakeDb.runTransaction = (fn) => runTransaction((tx) => fn(new Proxy(tx as object, {
      get: (target, key) => key === "set"
        ? (ref: { path: string }, ...rest: unknown[]) => {
            if (ref.path.includes("/tips/")) throw new Error("not stored");
            return (target as Record<string, (...args: unknown[]) => unknown>)["set"]!(ref, ...rest);
          }
        : (target as Record<PropertyKey, unknown>)[key],
    })));
    try {
      await expect(fanPays("s1")).rejects.toThrow("not stored");
    } finally {
      fakeDb.runTransaction = runTransaction;
    }
    expect(votes()).toEqual({});
  });
});

describe("many at the same moment: nobody waits for the others, and nobody's numbers get lost", () => {
  /** Lets [change] happen right after the next read of the page. */
  function afterTheNextLook(change: () => void) {
    const { runTransaction } = fakeDb;
    vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce((body) => runTransaction(async (tx) => {
      const result = await body(tx);
      change();
      return result;
    }));
  }
  const otherFan = () => {
    const jar = docs.get(`jars/${PAGE}`)!;
    docs.set(`${tipsPath}/relay_other`, { id: "relay_other", amountMinor: 300, songId: "s1" });
    docs.set(`jars/${PAGE}`, {
      ...jar, tipsTotal: 1,
      requestsLive: { ...lastNight(), ...(jar["requestsLive"] as object), songs: { ...votes(), s1: queued(300, 1) } },
    });
  };
  afterEach(() => { vi.restoreAllMocks(); });

  it("a fan's tip that was overtaken by another one is stored and counted, once", async () => {
    page(PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    afterTheNextLook(otherFan);
    expect(await fanPays("s1")).toBe(200);
    expect(votes()).toEqual({ s1: queued(600, 2) });
    expect(docs.get(`jars/${PAGE}`)).toMatchObject({ tipsTotal: 2 });
    expect([...docs.keys()].filter((path) => path.startsWith(tipsPath))).toHaveLength(2);
  });

  it("a card tip that was overtaken is counted, once", async () => {
    page(PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    afterTheNextLook(otherFan);
    await bumpJarRequestsForBand(fakeDb as never, UID, BAND, "s1", 300, Date.now(), "cs_1");
    expect(votes()).toEqual({ s1: queued(600, 2) });
  });

  it("the count of a set starts again when a fan's tip came in between", async () => {
    page(PAGE, lastNight());
    afterTheNextLook(otherFan);
    await names();
    expect(votes()).toEqual({ s1: queued(300, 1) });
  });

  it("no transaction locks the page or its counters by reading them", async () => {
    page(PAGE, lastNight());
    const locked: string[] = [];
    const { runTransaction } = fakeDb;
    vi.spyOn(fakeDb, "runTransaction").mockImplementation((body) => runTransaction((tx) => body(new Proxy(tx as object, {
      get: (target, key) => (...args: { path?: string }[]) => {
        if (key === "get" || key === "getAll") locked.push(...args.map((ref) => ref.path ?? "a query"));
        return (target as Record<PropertyKey, (...a: unknown[]) => unknown>)[key]!(...args);
      },
    }))));
    await names();
    await fanPays("s1");
    await bumpJarRequestsForBand(fakeDb as never, UID, BAND, "s1", 300, Date.now(), "cs_1");
    expect(votes()).toEqual({ s1: queued(600, 2) });
    expect(new Set(locked)).toEqual(new Set([`users/${UID}/live/current`]));
  });
});

describe("a card tip whose answer from the database gets lost", () => {
  const cardVote = (id: string) => bumpJarRequestsForBand(fakeDb as never, UID, BAND, "s1", 300, Date.now(), id);
  /** The page stores the vote, we do not hear of it, and [meanwhile] comes
   * before the repeat. */
  function loseTheAnswer(meanwhile: () => unknown = () => {}) {
    const { runTransaction } = fakeDb;
    vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce(async (body) => {
      await runTransaction(body);
      await meanwhile();
      throw Object.assign(new Error("14 UNAVAILABLE"), { code: 14 });
    });
  }
  beforeEach(() => { page(PAGE, { ...lastNight(), resetBy: SET, songs: {} }); });
  afterEach(() => { vi.restoreAllMocks(); });

  it.each([
    ["the library repeats it", async (body: () => Promise<unknown>) => { await body(); return body(); }],
    ["we repeat it", async (body: () => Promise<unknown>) => {
      await body();
      throw new Error("3 INVALID_ARGUMENT: Transaction is invalid or closed.");
    }],
  ])("already when the tip is stored (%s): tip, vote and notification are there once", async (_, lose) => {
    const count = (part: string) => [...docs.keys()].filter((path) => path.includes(part)).length;
    const once = () => {
      expect(votes()).toEqual({ s1: queued(300, 1) });
      expect([count(`${tipsPath}/cs_`), count("/notifications/")]).toEqual([1, 1]);
    };
    const { runTransaction } = fakeDb;
    vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce((body) => lose(() => runTransaction(body)) as never);
    await cardPaid("cs_1");
    once();
    // Stripe sends the message again: in the same set, and in the next one.
    await cardPaid("cs_1");
    once();
    docs.get(`users/${UID}/live/current`)!["sessionId"] = "ses_mkz9z9z9";
    await names({}, true, "ses_mkz9z9z9");
    await cardPaid("cs_1");
    expect(votes()).toEqual({});
  });

  it("counts once, and so does the next one", async () => {
    loseTheAnswer();
    await cardVote("cs_1");
    expect(votes()).toEqual({ s1: queued(300, 1) });
    loseTheAnswer();
    await cardVote("cs_2");
    expect(votes()).toEqual({ s1: queued(600, 2) });
  });

  it("also when the page is counted again from the set's tips, which lack this one", async () => {
    // It was paid before the set, so it lies in the archive.
    docs.set(`${tipsPath}/cs_2`, { id: "cs_2", amountMinor: 300, songId: "s2" });
    loseTheAnswer(() => names({ s2: queued(300, 1) }));
    await cardVote("cs_1");
    expect(votes()).toEqual({ s1: queued(300, 1), s2: queued(300, 1) });
    expect(live()).toMatchObject({ counted: ["cs_2"], bumped: ["cs_1"] });
  });

  it("the list of counted tips starts again with the next set", async () => {
    await cardVote("cs_1");
    expect(live()!["bumped"]).toEqual(["cs_1"]);
    docs.get(`users/${UID}/live/current`)!["sessionId"] = "ses_mkz9z9z9";
    await names({}, true, "ses_mkz9z9z9");
    expect(live()).toMatchObject({ counted: [], bumped: [] });
  });

  it("and has an end where no set ever names itself", async () => {
    live()!["bumped"] = Array.from({ length: 500 }, (_, i) => `cs_old${i}`);
    await cardVote("cs_new");
    const bumped = live()!["bumped"] as string[];
    expect([bumped.length, bumped[0], bumped.at(-1)]).toEqual([500, "cs_old1", "cs_new"]);
  });

  it("the end never drops a tip of the set's own list, whose own count may still come", async () => {
    page(PAGE, lastNight());
    const id = (i: number) => `cs_${String(i).padStart(3, "0")}`;
    for (let i = 0; i <= 500; i++) docs.set(`${tipsPath}/${id(i)}`, { id: id(i), amountMinor: 300, songId: "s1" });
    await names();
    await cardVote("cs_new");
    await cardVote(id(0));
    expect(votes()["s1"]!.c).toBe(502);
  });

  it("one song: a tip that the page did not take from the set still gets its vote", async () => {
    // Paid before the set, so it lies in the archive. The page has its vote.
    await cardVote("cs_archive");
    // Stored in the set, and not counted yet, when a fan's request comes over.
    docs.set(`${tipsPath}/cs_set`, { id: "cs_set", amountMinor: 300, songId: "s1" });
    await names({ s2: queued(300, 1) });
    expect(votes()).toEqual({ s1: queued(300, 1) });
    await cardVote("cs_set");
    expect(votes()).toEqual({ s1: queued(600, 2) });
    await cardVote("cs_set");
    expect(votes()).toEqual({ s1: queued(600, 2) });
  });
});

describe("what stays as it was", () => {
  it("a tip that no set has yet keeps its vote", async () => {
    page(PAGE, { ...lastNight(), resetBy: SET, songs: {} });
    docs.get(`users/${UID}/live/current`)!["leaderLeaseUntilMs"] = 1;
    await fanPays("s1");
    await names({}, null);
    expect(votes()).toEqual({ s1: queued(300, 1) });
  });

  it("a late message of another set does not touch the page of the running one", async () => {
    page(PAGE, { ...lastNight(), resetBy: SET, songs: { s1: played(300, 1) } });
    const before = structuredClone(live());
    await names({ old: queued(900, 3) }, false, LAST_NIGHT);
    expect(live()).toEqual(before);
  });

  it("a set whose id is older than the last one still gets the page", async () => {
    // The last set came from a device whose clock was ahead.
    page(PAGE, { ...lastNight(), resetBy: "ses_zzzzzzzz" });
    await names();
    expect(live()).toMatchObject({ resetBy: SET, songs: {} });
  });

  it("a page without the route to an account takes the list of the app", async () => {
    page(PAGE, lastNight());
    docs.get(`jars/${PAGE}`)!["bandId"] = null;
    await names({ s2: queued(700, 1) });
    expect(votes()).toEqual({ s2: queued(700, 1) });
    await names({ s2: played(900, 4) });
    expect(votes()).toEqual({ s2: played(700, 1) });
  });

  it("a list without an opening does not open a page that never was", async () => {
    page(PAGE);
    await names({}, null);
    expect(live()).toMatchObject({ openUntilMs: 0, songs: {} });
  });
});
