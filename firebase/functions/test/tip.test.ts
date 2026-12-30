/// The tip POST's quota-vs-Turnstile ordering, driven through the real
/// handler with the store and siteverify mocked.
///
/// The production failure this pins down: `bumpQuota` ran BEFORE Turnstile
/// verification, keyed on a spoofable `req.ip` — so 120 unauthenticated junk
/// POSTs carrying `X-Forwarded-For: <a venue's NAT>` exhausted that address's
/// hourly bucket and 429'd every real fan in the bar, at the cost of zero
/// Turnstile solves. The quota now spends only after Turnstile vouches for
/// the request, and its key derives from the platform-appended header entry.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { ipQuotaKey } from "../src/auth";

// ---------------------------------------------------------------------------
// Module mocks: the REAL store module (constants, and above all the real
// dedupeSignature — the song-request dedupe test below is only worth anything
// against the production hash) behind an in-memory Firestore fake that
// carries the whole POST path: transaction, rate doc, pending tips.

type Doc = Record<string, unknown>;

const bumpQuota = vi.fn<(...args: unknown[]) => Promise<boolean>>();

let jar: Doc | undefined;
let rateDoc: Doc | undefined;
let pendingDocs: Doc[] = [];

const pendingCol = {
  orderBy: () => ({
    select: () => ({ get: async () => ({ size: pendingDocs.length, docs: [] as { ref: unknown }[] }) }),
  }),
  doc: () => ({ pending: true }),
};
const jarDocRef = {
  path: `jars/${"j".repeat(26)}`,
  get: async () => ({ data: () => jar }),
  collection: () => pendingCol,
};
const rateDocRef = { rate: true };

/** The account-side tree (users/**) the routed path (#71) reads and writes:
 * live/current for the destination decision, the tip doc itself, and the
 * bell-feed doc recordTipNotification appends beside it. */
const cloudDocs = new Map<string, Doc>();
/** Makes the notification write blow up — the tip must survive it. */
let failNotificationWrites = false;

function cloudDocRef(path: string) {
  return {
    path,
    get: async () => ({ exists: cloudDocs.has(path), data: () => cloudDocs.get(path) }),
    set: async (data: Doc) => {
      if (failNotificationWrites && path.includes("/notifications/")) throw new Error("boom");
      cloudDocs.set(path, { ...data });
    },
    collection: (name: string) => cloudColRef(`${path}/${name}`),
  };
}
function cloudColRef(path: string) {
  return { doc: (id: string) => cloudDocRef(`${path}/${id}`) };
}

const fakeDb = {
  collection: (name: string) => cloudColRef(name),
  getAll: async (...refs: unknown[]) =>
    refs.map((ref) => {
      const data = ref === jarDocRef ? jar : rateDoc;
      return { ref, exists: data !== undefined, data: () => data };
    }),
  runTransaction: (fn: (tx: unknown) => Promise<unknown>) =>
    fn({
      get: (ref: { get: () => Promise<unknown> }) => ref.get(),
      // Real update() semantics: a dotted key is a field PATH, creating the
      // intermediate maps — the request-bump writes (#71 Phase 3) depend on
      // exactly that.
      update(ref: unknown, patch: Doc) {
        if (ref === rateDocRef) { rateDoc = { ...patch }; return; }
        for (const [key, value] of Object.entries(patch)) {
          const parts = key.split(".");
          let node = jar!;
          for (const part of parts.slice(0, -1)) {
            const next = node[part];
            node = (typeof next === "object" && next !== null ? next : (node[part] = {})) as Doc;
          }
          node[parts.at(-1)!] = value;
        }
      },
      create(ref: unknown, data: Doc) {
        if (ref === rateDocRef) rateDoc = data;
        if ((ref as Doc)["pending"] === true) pendingDocs.push(data);
      },
      set(ref: unknown, data: Doc) {
        cloudDocs.set((ref as { path: string }).path, { ...data });
      },
    }),
};

vi.mock("../src/store", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../src/store")>()),
  db: () => fakeDb,
  jarRef: () => jarDocRef,
  jarRateRef: () => rateDocRef,
  jarIsLive: (doc: unknown) => doc !== undefined,
  bumpQuota: (...args: unknown[]) => bumpQuota(...args),
}));

vi.mock("../src/params", () => ({
  IP_HASH_SALT: { value: () => "test-salt" },
  TURNSTILE_SECRET: { value: () => "test-secret" },
  TURNSTILE_SITE_KEY: { value: () => "test-sitekey" },
}));

const verifyTurnstile = vi.fn<(...args: unknown[]) => Promise<boolean>>();
vi.mock("../src/turnstile", () => ({
  verifyTurnstile: (...args: unknown[]) => verifyTurnstile(...args),
}));

import { TIPS_PER_MINUTE } from "../src/store";
import { tipHandler } from "../src/tip";

// ---------------------------------------------------------------------------

const JAR_ID = "j".repeat(26); // valid jarId shape
const CLIENT = "203.0.113.9"; // the address the platform saw
const FORGED = "198.51.100.66"; // the venue's NAT, as typed by the attacker
const CDN = "216.239.36.53"; // the Hosting hop Cloud Run appended

/** A plain relay jar with live counters — enough for the whole POST path. */
function plainJar(): Doc {
  return {
    profile: {
      artistName: "Ana",
      message: "",
      currency: "eur",
      methods: { revolutUsername: "ana" },
    },
    ownerUid: null,
    readerUids: [],
    createdAtMs: 0,
    lastSeenDay: 0,
    tipsDay: 0,
    tipsToday: 0,
    tipsTotal: 0,
    expiresAt: { untouched: true },
  };
}

/** plainJar plus a published song library and an OPEN request window. */
function requestsJar(): Doc {
  return {
    ...plainJar(),
    requestsConfig: {
      enabled: true,
      defaultPriceMinor: 300,
      methods: ["revolut"],
      songs: [
        { id: "s1", title: "Wonderwall" },
        { id: "s2", title: "Hallelujah", priceMinor: 500 },
        { id: "s3", title: "Yesterday" },
      ],
    },
    requestsLive: { openUntilMs: Date.now() + 3_600_000, updatedAtMs: 0, currency: "eur", songs: {} },
  };
}

/** A POST /t/:jarId/tips as Cloud Run hands it over: the forged entry the
 * attacker sent on the left, the platform-appended chain on the right.
 * `bodyOverrides` replaces the default plain-tip body wholesale when it
 * carries a method of its own. */
function tipPost(xff: string, bodyOverrides: Doc = {}): never {
  const body = {
    method: "revolut", amountMinor: 500, name: "", message: "", turnstileToken: "tok",
    ...bodyOverrides,
  };
  return {
    path: `/t/${JAR_ID}/tips`,
    method: "POST",
    protocol: "https",
    get: (header: string) => (header === "host" ? "tip.live.tips" : undefined),
    rawBody: Buffer.from(JSON.stringify(body)),
    headers: { "x-forwarded-for": xff },
    socket: { remoteAddress: "169.254.8.129" },
  } as never;
}

/** A request-mode body: songId in, amountMinor deliberately OUT. */
function requestBody(overrides: Doc = {}): Doc {
  return {
    method: "revolut", amountMinor: undefined, songId: "s1", name: "Ada", message: "",
    turnstileToken: "tok", ...overrides,
  };
}

function fakeRes() {
  const res = {
    statusCode: 0,
    body: undefined as Record<string, unknown> | undefined,
    status(code: number) { this.statusCode = code; return this; },
    set() { return this; },
    send(payload: string) { this.body = JSON.parse(payload) as Record<string, unknown>; },
  };
  return res;
}

beforeEach(() => {
  bumpQuota.mockReset();
  verifyTurnstile.mockReset();
  jar = plainJar();
  rateDoc = undefined;
  pendingDocs = [];
  cloudDocs.clear();
  failNotificationWrites = false;
});

describe("tip POST: no quota spent without a Turnstile pass", () => {
  it("a failed verification consumes NO one's bucket — griefing costs a real solve", async () => {
    verifyTurnstile.mockResolvedValue(false);
    const res = fakeRes();

    await tipHandler(tipPost(`${FORGED}, ${CLIENT}, ${CDN}`), res as never);

    expect(res.statusCode).toBe(403);
    expect(bumpQuota).not.toHaveBeenCalled();
  });

  it("verification runs first; only then does the quota spend", async () => {
    verifyTurnstile.mockResolvedValue(true);
    bumpQuota.mockResolvedValue(false); // over quota: the handler stops here
    const res = fakeRes();

    await tipHandler(tipPost(`${FORGED}, ${CLIENT}, ${CDN}`), res as never);

    expect(res.statusCode).toBe(429);
    expect(verifyTurnstile.mock.invocationCallOrder[0]!)
      .toBeLessThan(bumpQuota.mock.invocationCallOrder[0]!);
  });
});

describe("tip POST: the quota key comes from the platform, not the attacker", () => {
  it("keys on the Hosting-appended entry; the forged one is inert", async () => {
    verifyTurnstile.mockResolvedValue(true);
    bumpQuota.mockResolvedValue(false);
    const res = fakeRes();

    await tipHandler(tipPost(`${FORGED}, ${CLIENT}, ${CDN}`), res as never);

    const key = bumpQuota.mock.calls[0]![1];
    expect(key).toBe(ipQuotaKey(CLIENT, "test-salt", "tips"));
    expect(key).not.toBe(ipQuotaKey(FORGED, "test-salt", "tips"));
    // Turnstile is told about the same derived address, not the forged one.
    expect(verifyTurnstile).toHaveBeenCalledWith("tok", CLIENT, "test-secret");
  });

  it("rotating the forged entry lands every request in the same bucket", async () => {
    verifyTurnstile.mockResolvedValue(true);
    bumpQuota.mockResolvedValue(false);

    for (const junk of ["10.0.0.1", "8.8.8.8", "2001:db8::1"]) {
      await tipHandler(tipPost(`${junk}, ${CLIENT}, ${CDN}`), fakeRes() as never);
    }

    const keys = new Set(bumpQuota.mock.calls.map((call) => call[1]));
    expect(keys).toEqual(new Set([ipQuotaKey(CLIENT, "test-salt", "tips")]));
  });
});

// ---------------------------------------------------------------------------
// Song requests (#64) on the same POST.

const XFF = `${CLIENT}, ${CDN}`;

function allowThrough() {
  verifyTurnstile.mockResolvedValue(true);
  bumpQuota.mockResolvedValue(true);
}

describe("tip POST: song requests", () => {
  it("prices an accepted request server-side and queues songId + songTitle", async () => {
    jar = requestsJar();
    allowThrough();
    const res = fakeRes();

    // votes × per-song override: 2 × 500, not 2 × 300 and not fan-chosen.
    await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2 })), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({ queued: true });
    expect(pendingDocs).toHaveLength(1);
    expect(pendingDocs[0]).toMatchObject({
      method: "revolut",
      amountMinor: 1000,
      currency: "eur",
      name: "Ada",
      songId: "s2",
      songTitle: "Hallelujah",
    });
    // The deep link carries the computed amount and the title-first note.
    const url = new URL(res.body!["redirectUrl"] as string);
    expect(url.searchParams.get("amount")).toBe("1000");
    expect(url.searchParams.get("note")).toBe("♪ Hallelujah — Ada");
  });

  it("falls back to the default price at one vote", async () => {
    jar = requestsJar();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, requestBody()), res as never);

    expect(pendingDocs[0]).toMatchObject({ amountMinor: 300, songId: "s1", songTitle: "Wonderwall" });
  });

  it("is 409 requests_closed when the window has lapsed — before Turnstile spends anything", async () => {
    jar = requestsJar();
    (jar["requestsLive"] as Doc)["openUntilMs"] = Date.now() - 1;
    const res = fakeRes();

    await tipHandler(tipPost(XFF, requestBody()), res as never);

    expect(res.statusCode).toBe(409);
    expect(res.body).toEqual({ error: "requests_closed" });
    // A stale page must not burn the fan's Turnstile solve on a dead sale.
    expect(verifyTurnstile).not.toHaveBeenCalled();
    expect(pendingDocs).toHaveLength(0);
  });

  it("is 409 when requests are configured but disabled, and on a jar with no config at all", async () => {
    jar = requestsJar();
    (jar["requestsConfig"] as Doc)["enabled"] = false;
    const res = fakeRes();
    await tipHandler(tipPost(XFF, requestBody()), res as never);
    expect(res.statusCode).toBe(409);

    jar = plainJar(); // dark until a profile carries config
    const res2 = fakeRes();
    await tipHandler(tipPost(XFF, requestBody()), res2 as never);
    expect(res2.statusCode).toBe(409);
    expect(res2.body).toEqual({ error: "requests_closed" });
  });

  it("rejects an unknown songId with 422", async () => {
    jar = requestsJar();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, requestBody({ songId: "nope" })), res as never);

    expect(res.statusCode).toBe(422);
    expect(pendingDocs).toHaveLength(0);
  });

  it("rejects a fan-sent amountMinor alongside songId with 422", async () => {
    jar = requestsJar();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, requestBody({ amountMinor: 100 })), res as never);

    expect(res.statusCode).toBe(422);
    expect(pendingDocs).toHaveLength(0);
  });

  it("refuses a price the fan did not see, before Turnstile, and says the current one", async () => {
    jar = requestsJar();
    allowThrough();
    const refused: Doc[] = [
      requestBody({ songId: "s2", votes: 2, shownAmountMinor: 800, shownCurrency: "eur" }),
      requestBody({ songId: "s2", votes: 2, shownAmountMinor: 1200, shownCurrency: "eur" }),
      requestBody({ songId: "s2", votes: 2, shownAmountMinor: 1000, shownCurrency: "sek" }),
      // Too small for euros: still a new currency, not a wrong amount.
      { amountMinor: 50, shownCurrency: "jpy" },
    ];
    for (const body of refused) {
      const res = fakeRes();
      await tipHandler(tipPost(XFF, body), res as never);
      expect([res.statusCode, res.body?.["error"]]).toEqual([409, "price_changed"]);
      expect(res.body).toMatchObject({ open: true, offer: { requests: { defaultPriceMinor: 300 } } });
    }
    expect(verifyTurnstile).not.toHaveBeenCalled();
    expect(pendingDocs).toHaveLength(0);
  });

  it("accepts the shown price when it is right, and pages from before that send none", async () => {
    for (const shown of [{ shownAmountMinor: 1000, shownCurrency: "eur" }, {}]) {
      jar = requestsJar();
      rateDoc = undefined;
      allowThrough();
      const res = fakeRes();
      await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2, ...shown })), res as never);
      expect(res.body).toMatchObject({ queued: true });
      expect(pendingDocs.at(-1)).toMatchObject({ amountMinor: 1000 });
      expect(pendingDocs.at(-1)).not.toHaveProperty("shownCurrency");
    }
    // Their refusals stay as they were.
    const old = fakeRes();
    await tipHandler(tipPost(XFF, requestBody({ songId: "nope" })), old as never);
    expect(old.body).toEqual({ error: "unknown song" });
  });

  it("refuses malformed shown prices", async () => {
    jar = requestsJar();
    for (const body of [
      requestBody({ shownAmountMinor: "300" }), requestBody({ shownCurrency: 5 }),
      { shownAmountMinor: 500 },
    ]) {
      const res = fakeRes();
      await tipHandler(tipPost(XFF, body), res as never);
      expect(res.statusCode).toBe(422);
    }
  });

  it("dedupe: two same-priced requests for DIFFERENT songs both queue", async () => {
    // s1 and s3 both cost the default 300 from the same anonymous fan within
    // the 60s window — identical method/amount/name/message. Without songId
    // in the dedupe signature the second paid request would silently vanish.
    jar = requestsJar();
    allowThrough();

    const first = fakeRes();
    await tipHandler(tipPost(XFF, requestBody({ songId: "s1", name: "" })), first as never);
    const second = fakeRes();
    await tipHandler(tipPost(XFF, requestBody({ songId: "s3", name: "" })), second as never);

    expect(first.body).toMatchObject({ queued: true });
    expect(second.body).toMatchObject({ queued: true });
    expect(pendingDocs).toHaveLength(2);
    expect(pendingDocs.map((d) => d["songId"])).toEqual(["s1", "s3"]);

    // The SAME song twice is still a duplicate: accepted, not re-queued.
    const third = fakeRes();
    await tipHandler(tipPost(XFF, requestBody({ songId: "s3", name: "" })), third as never);
    expect(third.statusCode).toBe(200);
    expect(third.body).toMatchObject({ queued: false });
    expect(pendingDocs).toHaveLength(2);
  });
});

// ---------------------------------------------------------------------------
// GET /t/:jarId/queue — the poll the tip page runs while its section shows.

/** A bare GET as the Hosting rewrite forwards it. */
function getReq(path: string): never {
  return {
    path,
    method: "GET",
    protocol: "https",
    get: () => undefined,
    headers: {},
    socket: { remoteAddress: "169.254.8.129" },
  } as never;
}

/** Like fakeRes, but keeps the raw payload and headers: the 404 comparison
 * below is about BYTES (HTML page vs JSON body), not parsed shapes. */
function rawRes() {
  return {
    statusCode: 0,
    headers: {} as Record<string, string>,
    payload: "",
    status(code: number) { this.statusCode = code; return this; },
    set(h: Record<string, string>) { Object.assign(this.headers, h); return this; },
    send(payload: string) { this.payload = payload; },
  };
}

describe("GET /t/demo — the QR the app shows in demo mode", () => {
  it("answers 200 with the demo page, without a jar in Firestore", async () => {
    jar = undefined;
    const res = rawRes();
    await tipHandler(getReq("/t/demo"), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.payload).toContain("This is a demo tip jar");
  });

  it("offers no way to pay: no form, no payment link", async () => {
    const res = rawRes();
    await tipHandler(getReq("/t/demo"), res as never);

    expect(res.payload).not.toMatch(/<form|<button|revolut\.me|buy\.stripe\.com|monzo\.me|mobilepay/i);
  });

  it("is the only exception: demo takes no tips, and other junk ids stay 404", async () => {
    const queue = rawRes();
    await tipHandler(getReq("/t/demo/queue"), queue as never);
    expect(queue.statusCode).toBe(404);

    const junk = rawRes();
    await tipHandler(getReq("/t/demo2"), junk as never);
    expect(junk.statusCode).toBe(404);
  });
});

describe("GET /t/:jarId: the page tells the fan where THIS jar's tips go", () => {
  const pageOf = async (over: Doc) => {
    jar = { ...plainJar(), ...over };
    const res = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}`), res as never);
    expect(res.statusCode).toBe(200);
    return res.payload;
  };

  it("both halves of the route: the permanent history", async () => {
    const html = await pageOf({ ownerUid: "uid_artist", bandId: "acc_1" });
    expect(html).toContain("tip history");
    expect(html).not.toContain("about an hour");
    expect(html).toContain(encodeURIComponent(`https://tip.live.tips/t/${JAR_ID}`));
  });

  it("the artist's own amounts reach the page, and a page without them stays as it was", async () => {
    const own = await pageOf({ suggestedAmounts: { currency: plainJar().profile.currency, amounts: [250, 700, 1500] } });
    expect(own).toContain("&quot;chips&quot;:[250,700,1500]");
    expect(await pageOf({})).toContain("&quot;chips&quot;:[200,500,1000]");
  });

  it("the currency of the card link reaches the page", async () => {
    const { profile } = plainJar();
    const url = "https://buy.stripe.com/abc";
    const jar = { profile: { ...profile, currency: "eur", methods: { ...profile.methods, stripeUrl: url } } };
    expect(await pageOf({ ...jar, stripeLink: { url, currency: "eur" } })).toContain("&quot;cardRange&quot;:[100,900000]");
    expect(await pageOf(jar)).toContain("&quot;cardRange&quot;:null");
  });

  it("anything less is the queue: no owner, an owner without a band, a jar from before bandId", async () => {
    for (const over of [{ bandId: null }, { ownerUid: "uid_artist" }, { ownerUid: "uid_artist", bandId: null }, { bandId: "acc_1" }]) {
      const html = await pageOf(over);
      expect(html).toContain("about an hour");
      expect(html).not.toContain("kept in the performer's tip history");
    }
  });
});

/** Closed is one shape: how to send a normal tip, and nothing about songs. */
function expectClosed(payload: string) {
  expect(JSON.parse(payload)).toEqual({ open: false, songs: [], offer: { methods: { revolut: expect.anything() } } });
  expect(payload).not.toMatch(/Wonderwall|Hallelujah|Yesterday/);
}

describe("GET /t/:jarId/queue", () => {
  it("sends open pages exactly the offer that a new page is rendered with", async () => {
    jar = requestsJar();
    const page = rawRes();
    const queue = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}`), page as never);
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), queue as never);

    const attr = (name: string) =>
      JSON.parse(new RegExp(`${name}="([^"]*)"`).exec(page.payload)![1]!.replace(/&quot;/g, '"')) as Doc;
    const { offer } = JSON.parse(queue.payload) as { offer: Doc };
    expect(offer["methods"]).toEqual(attr("data-methods"));
    expect({ ...(offer["requests"] as Doc), queue: {} }).toEqual(attr("data-requests"));
  });

  it("returns the live standings of an open jar, uncacheable", async () => {
    jar = requestsJar();
    (jar["requestsLive"] as Doc)["updatedAtMs"] = 42;
    (jar["requestsLive"] as Doc)["songs"] = {
      s1: { t: 900, c: 3, s: "q" },
      s2: { t: 500, c: 1, s: "p" },
    };
    const res = rawRes();

    await tipHandler(getReq(`/t/${JAR_ID}/queue`), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.headers["Cache-Control"]).toBe("no-store");
    expect(JSON.parse(res.payload)).toEqual({
      open: true,
      currency: "eur",
      updatedAtMs: 42,
      songs: [
        { id: "s1", totalMinor: 900, count: 3, status: "q" },
        { id: "s2", totalMinor: 500, count: 1, status: "p" },
      ],
      offer: expect.objectContaining({ requests: expect.objectContaining({ defaultPriceMinor: 300 }) }),
    });
  });

  it("survives a doc armed open before any queue publish — no songs map at all", async () => {
    // The go-live shape: setJarRequests({open:true}) lands before the leader's
    // first queue push, so requestsLive holds no `songs`. Both readers (page
    // and poll) crashed on this in prod on 2026-07-14; never trust the shape.
    jar = requestsJar();
    delete (jar["requestsLive"] as Doc)["songs"];

    const queue = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), queue as never);
    expect(queue.statusCode).toBe(200);
    expect(JSON.parse(queue.payload)).toEqual({
      open: true,
      currency: "eur",
      updatedAtMs: 0,
      songs: [],
      offer: expect.anything(),
    });

    const page = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}`), page as never);
    expect(page.statusCode).toBe(200);
    expect(page.payload).toContain("Wonderwall"); // the section renders, standings empty
  });

  it("reports a lapsed window as closed, with no song data", async () => {
    jar = requestsJar();
    (jar["requestsLive"] as Doc)["openUntilMs"] = Date.now() - 1;
    const res = rawRes();

    await tipHandler(getReq(`/t/${JAR_ID}/queue`), res as never);

    expect(res.statusCode).toBe(200);
    expectClosed(res.payload);
  });

  it("reports a disabled config — and a jar with none — as the same closed shape", async () => {
    jar = requestsJar();
    (jar["requestsConfig"] as Doc)["enabled"] = false;
    const res = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), res as never);
    expectClosed(res.payload);

    jar = plainJar();
    const res2 = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), res2 as never);
    expect(res2.statusCode).toBe(200);
    expectClosed(res2.payload);
  });

  it("serves the page's own 404 for an unknown jar — no enumeration oracle", async () => {
    jar = undefined;
    const page = rawRes();
    const queue = rawRes();

    await tipHandler(getReq(`/t/${JAR_ID}`), page as never);
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), queue as never);

    expect(queue.statusCode).toBe(404);
    expect(queue.statusCode).toBe(page.statusCode);
    expect(queue.payload).toBe(page.payload); // the identical HTML body
    expect(queue.headers["Content-Type"]).toBe(page.headers["Content-Type"]);
  });

  it("serves that same 404 for a junk jarId, before Firestore is ever asked", async () => {
    const page = rawRes();
    const queue = rawRes();

    await tipHandler(getReq("/t/NOT-A-JAR"), page as never);
    await tipHandler(getReq("/t/NOT-A-JAR/queue"), queue as never);

    expect(queue.statusCode).toBe(404);
    expect(queue.payload).toBe(page.payload);
  });
});

// ---------------------------------------------------------------------------
// Routed jars (#71): ownerUid + bandId on the jar doc make the accepted tip
// write server-direct — the live session's tips subcollection while a set
// runs, the band's relayTips archive otherwise. Everything up to and
// including the rate/dedupe transaction is IDENTICAL to the queue path; only
// the final write moves. Jars without a complete route keep pendingTips
// byte-for-byte (pinned at the bottom).

const OWNER = "uid_owner";
const BAND = "acc_m3k9zq1a2b3c";
const LIVE_PATH = `users/${OWNER}/live/current`;
const SESSION_TIPS = `users/${OWNER}/bands/${BAND}/sessions/sess_tonight/tips`;
const RELAY_TIPS = `users/${OWNER}/bands/${BAND}/relayTips`;

function routedJar(): Doc {
  return { ...plainJar(), ownerUid: OWNER, bandId: BAND };
}

/** live/current as the app's claim transaction writes it, lease fresh. */
function seedLive(overrides: Doc = {}) {
  cloudDocs.set(LIVE_PATH, {
    active: true,
    bandId: BAND,
    sessionId: "sess_tonight",
    leaderDeviceId: "device_a",
    leaderLeaseUntilMs: Date.now() + 45_000,
    ...overrides,
  });
}

/** The one tip doc written under `colPath`, as [docId, doc]; fails if the
 * count is not exactly one. */
function soleCloudDoc(colPath: string): [string, Doc] {
  const hits = [...cloudDocs.entries()].filter(([p]) => p.startsWith(`${colPath}/`));
  expect(hits).toHaveLength(1);
  const [path, doc] = hits[0]!;
  return [path.slice(colPath.length + 1), doc];
}

describe("tip POST: routed jars write server-direct (#71)", () => {
  it("a set running: the tip lands in the session's tips subcollection, in the leader's exact wire shape", async () => {
    jar = routedJar();
    seedLive();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { name: "Ada", message: "great show" }), res as never);

    // The fan sees NOTHING different: same response contract as the queue.
    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({ queued: true });

    const [docId, doc] = soleCloudDoc(SESSION_TIPS);
    // toEqual against the app's serializer rules (Tip.relayTip → toJson +
    // updatedAtMs, cloud_session_coordinator._publish): absent keys are as
    // load-bearing as present ones, and the doc id IS the wire id.
    expect(doc).toEqual({
      id: docId,
      amountMinor: 500,
      currency: "eur",
      createdAt: expect.any(Number) as number,
      name: "Ada",
      message: "great show",
      livemode: true,
      viaService: true,
      method: "revolut",
      verified: false,
      updatedAtMs: expect.any(Number) as number,
    });
    expect(docId).toMatch(/^relay_[0-9a-f-]{36}$/); // Tip.relayTip's id scheme

    // The queue path did not fire: two ingestion paths can never both run.
    expect(pendingDocs).toHaveLength(0);
  });

  it("empty name/message are ABSENT keys, matching the app's ''→null→omitted chain", async () => {
    jar = routedJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF), fakeRes() as never); // name: "", message: ""

    const [, doc] = soleCloudDoc(SESSION_TIPS);
    expect("name" in doc).toBe(false);
    expect("message" in doc).toBe(false);
  });

  it("a request tip carries songId/songTitle into the session — the on-stage queue keeps working", async () => {
    jar = { ...requestsJar(), ownerUid: OWNER, bandId: BAND };
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2 })), fakeRes() as never);

    const [, doc] = soleCloudDoc(SESSION_TIPS);
    expect(doc).toMatchObject({
      amountMinor: 1000, // 2 × the per-song override, server-priced
      songId: "s2",
      songTitle: "Hallelujah",
      verified: false,
    });
    expect(pendingDocs).toHaveLength(0);
  });

  it("no set running: the tip waits durably in relayTips — the 03:00 tip survives the night", async () => {
    jar = routedJar();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { name: "Ada" }), res as never);

    expect(res.body).toMatchObject({ queued: true });
    const [docId, doc] = soleCloudDoc(RELAY_TIPS);
    expect(doc).toMatchObject({ id: docId, amountMinor: 500, name: "Ada", verified: false });
    // No expiresAt: this is the artist's own history, nothing sweeps it.
    expect("expiresAt" in doc).toBe(false);
    expect(pendingDocs).toHaveLength(0);
  });

  it("a lease dead past staleMs routes to relayTips; one still inside it keeps feeding the set", async () => {
    jar = routedJar();
    allowThrough();

    // Crashed leader, no takeover yet (lease expired 1 min ago, < 2 min
    // staleMs): money keeps flowing into the session with nobody leading.
    seedLive({ leaderLeaseUntilMs: Date.now() - 60_000 });
    await tipHandler(tipPost(XFF, { name: "During" }), fakeRes() as never);
    soleCloudDoc(SESSION_TIPS);

    // Abandoned session (lease dead past staleMs): off-session archive.
    seedLive({ leaderLeaseUntilMs: Date.now() - 2 * 60_000 - 1 });
    await tipHandler(tipPost(XFF, { name: "After" }), fakeRes() as never);
    soleCloudDoc(RELAY_TIPS);
  });

  it("a cleanly stopped set (active:false) and another band's set both route to relayTips", async () => {
    jar = routedJar();
    allowThrough();

    seedLive({ active: false });
    await tipHandler(tipPost(XFF, { name: "A" }), fakeRes() as never);

    seedLive({ bandId: "acc_other_band" });
    await tipHandler(tipPost(XFF, { name: "B" }), fakeRes() as never);

    const relayed = [...cloudDocs.keys()].filter((p) => p.startsWith(`${RELAY_TIPS}/`));
    expect(relayed).toHaveLength(2);
    expect([...cloudDocs.keys()].some((p) => p.includes("/sessions/"))).toBe(false);
  });

  it("a duplicate on a routed jar is accepted-not-delivered, exactly like the queue path", async () => {
    jar = routedJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, { name: "Ada" }), fakeRes() as never);
    const res = fakeRes();
    await tipHandler(tipPost(XFF, { name: "Ada" }), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({ queued: false });
    soleCloudDoc(SESSION_TIPS); // still exactly one doc
  });

  it("a failed Turnstile writes nothing anywhere — the gate order is unchanged for routed jars", async () => {
    jar = routedJar();
    seedLive();
    verifyTurnstile.mockResolvedValue(false);
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { name: "Ada" }), res as never);

    expect(res.statusCode).toBe(403);
    expect([...cloudDocs.keys()]).toEqual([LIVE_PATH]);
    expect(pendingDocs).toHaveLength(0);
    expect(bumpQuota).not.toHaveBeenCalled();
  });

  // ------------------------------------------------- the bell feed rider ---

  it("no set running: a bell notification lands beside the relayTips write, under the tip's id", async () => {
    jar = routedJar();
    allowThrough();

    await tipHandler(tipPost(XFF, { name: "Ada" }), fakeRes() as never);

    const [tipId] = soleCloudDoc(RELAY_TIPS);
    const [noteId, note] = soleCloudDoc(`users/${OWNER}/notifications`);
    expect(noteId).toBe(tipId);
    expect(note).toEqual({
      kind: "tip",
      bandId: BAND,
      tipId,
      amountMinor: 500,
      currency: "eur",
      name: "Ada",
      createdAtMs: expect.any(Number) as number,
    });
  });

  it("a request tip off-session is a songRequest notification, title included", async () => {
    jar = { ...requestsJar(), ownerUid: OWNER, bandId: BAND };
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2 })), fakeRes() as never);

    const [, note] = soleCloudDoc(`users/${OWNER}/notifications`);
    expect(note).toMatchObject({ kind: "songRequest", songTitle: "Hallelujah", amountMinor: 1000 });
  });

  it("a set running: the notification STILL lands — only the stage device goes quiet, at fan-out", async () => {
    jar = routedJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, { name: "Ada" }), fakeRes() as never);

    const [tipId] = soleCloudDoc(SESSION_TIPS);
    const [noteId] = soleCloudDoc(`users/${OWNER}/notifications`);
    expect(noteId).toBe(tipId);
  });

  it("a notification write failure never takes down the fan's response — the tip already landed", async () => {
    jar = routedJar();
    allowThrough();
    failNotificationWrites = true;
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { name: "Ada" }), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({ queued: true });
    soleCloudDoc(RELAY_TIPS); // the money write survived
    expect([...cloudDocs.keys()].some((p) => p.includes("/notifications/"))).toBe(false);
  });
});

// ---------------------------------------------------------------------------
// Server-computed request aggregates (#71 Phase 3): on a ROUTED jar every
// accepted request tip folds itself into requestsLive.songs inside the accept
// transaction — the fan-page /queue counts with nobody leading. The app's
// leader keeps only the verdicts (setJarRequests statuses, jars.test.ts).

function routedRequestsJar(): Doc {
  return { ...requestsJar(), ownerUid: OWNER, bandId: BAND };
}
function liveSongs(): Record<string, Doc> {
  return ((jar!["requestsLive"] as Doc)["songs"] ?? {}) as Record<string, Doc>;
}

describe("tip POST: a routed request tip bumps the fan-page queue at accept time (#71 P3)", () => {
  it("first request: the entry appears queued, priced server-side, updatedAtMs stamped", async () => {
    jar = routedRequestsJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2 })), fakeRes() as never);

    expect(liveSongs()).toEqual({ s2: { t: 1000, c: 1, s: "q" } }); // 2 × the 500 override
    expect((jar!["requestsLive"] as Doc)["updatedAtMs"]).toBeGreaterThan(0);
    // The window itself is the leader's: an accepted tip must not re-arm it.
    expect((jar!["requestsLive"] as Doc)["openUntilMs"]).toBeLessThan(Date.now() + 3_600_001);
  });

  it("requests accumulate: t sums the server-priced amounts, c counts tips (not votes)", async () => {
    jar = routedRequestsJar();
    seedLive();
    allowThrough();

    // Distinct fan names defeat the 60s dedupe — these are two real fans.
    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), fakeRes() as never);
    await tipHandler(tipPost(XFF, requestBody({ name: "Grace", votes: 3 })), fakeRes() as never);

    expect(liveSongs()["s1"]).toEqual({ t: 1200, c: 2, s: "q" }); // 300 + 3×300
  });

  it("an existing played verdict survives the bump — totals are the server's, the verdict stays the app's", async () => {
    jar = routedRequestsJar();
    (jar["requestsLive"] as Doc)["songs"] = { s1: { t: 300, c: 1, s: "p" } };
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), fakeRes() as never);

    expect(liveSongs()["s1"]).toEqual({ t: 600, c: 2, s: "p" });
  });

  it("a duplicate POST bumps nothing, exactly as it queues nothing", async () => {
    jar = routedRequestsJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), fakeRes() as never);
    const res = fakeRes();
    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), res as never);

    expect(res.body).toMatchObject({ queued: false });
    expect(liveSongs()["s1"]).toEqual({ t: 300, c: 1, s: "q" });
  });

  it("a plain tip on a routed requests jar leaves the queue untouched", async () => {
    jar = routedRequestsJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, { name: "Ada" }), fakeRes() as never);

    expect(liveSongs()).toEqual({});
    soleCloudDoc(SESSION_TIPS); // the money still landed
  });

  it("an UNROUTED requests jar gets no bump: the leader-published queue stays the only writer", async () => {
    jar = requestsJar(); // open window, no route
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), fakeRes() as never);

    expect(liveSongs()).toEqual({});
    expect(pendingDocs).toHaveLength(1); // the old path, byte-for-byte
  });

  it("off-session (tip → relayTips) still bumps: the queue mirrors the sale window, not liveness", async () => {
    jar = routedRequestsJar();
    allowThrough(); // no live/current at all

    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), fakeRes() as never);

    soleCloudDoc(RELAY_TIPS);
    expect(liveSongs()["s1"]).toEqual({ t: 300, c: 1, s: "q" });
  });

  it("totals saturate at the wire bounds instead of refusing the tip", async () => {
    jar = routedRequestsJar();
    (jar["requestsLive"] as Doc)["songs"] = { s1: { t: 99_999_900, c: 10_000, s: "q" } };
    seedLive();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, requestBody({ name: "Ada" })), res as never);

    expect(res.body).toMatchObject({ queued: true }); // the tip is accepted
    expect(liveSongs()["s1"]).toEqual({ t: 100_000_000, c: 10_000, s: "q" });
  });

  it("the bumped standings are exactly what GET /queue serves — no leader publish in between", async () => {
    jar = routedRequestsJar();
    seedLive();
    allowThrough();

    await tipHandler(tipPost(XFF, requestBody({ songId: "s2", votes: 2, name: "Ada" })), fakeRes() as never);
    const res = rawRes();
    await tipHandler(getReq(`/t/${JAR_ID}/queue`), res as never);

    expect(JSON.parse(res.payload)).toMatchObject({
      open: true,
      songs: [{ id: "s2", totalMinor: 1000, count: 1, status: "q" }],
    });
  });
});

describe("tip POST: jars WITHOUT a complete route keep pendingTips byte-for-byte", () => {
  // The structural pin: ownerUid alone (a pre-#71 cloud claim), bandId
  // alone (cannot happen via claimJar, but the route test must not care),
  // an explicitly cleared route (bandId: null after a foreign re-claim),
  // and the plain local jar. All four are THE SAME jar to the tip POST.
  const unrouted: [string, () => Doc][] = [
    ["ownerUid set, no bandId (pre-#71 cloud jar)", () => ({ ...plainJar(), ownerUid: OWNER })],
    ["ownerUid set, bandId null (route cleared)", () => ({ ...plainJar(), ownerUid: OWNER, bandId: null })],
    ["bandId set, no ownerUid", () => ({ ...plainJar(), bandId: BAND })],
    ["local jar (neither)", () => plainJar()],
  ];

  for (const [label, make] of unrouted) {
    it(`${label}: queues exactly the old PendingTipDoc`, async () => {
      jar = make();
      seedLive(); // even with a set running for the band — no route, no direct write
      allowThrough();
      const res = fakeRes();

      await tipHandler(tipPost(XFF, { name: "Ada", message: "hi" }), res as never);

      expect(res.statusCode).toBe(200);
      expect(res.body).toMatchObject({ queued: true });
      expect(pendingDocs).toHaveLength(1);
      // The exact pre-#71 queue shape, expiresAt and all.
      expect(pendingDocs[0]).toEqual({
        tsMs: expect.any(Number) as number,
        method: "revolut",
        amountMinor: 500,
        currency: "eur",
        name: "Ada",
        message: "hi",
        expiresAt: expect.anything() as unknown,
      });
      // And nothing touched the account tree beyond the seeded live doc.
      expect([...cloudDocs.keys()]).toEqual([LIVE_PATH]);
    });
  }
});

describe("tip POST: plain tips are untouched by the requests feature", () => {
  it("queues a plain tip with no request fields, even while requests are open", async () => {
    jar = requestsJar(); // open window, but this fan just tips
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { name: "Ada", message: "great show" }), res as never);

    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({ queued: true });
    expect(pendingDocs).toHaveLength(1);
    const doc = pendingDocs[0]!;
    expect(doc).toMatchObject({ method: "revolut", amountMinor: 500, name: "Ada" });
    // Absent KEYS, not undefined values — the pending doc keeps its old shape.
    expect("songId" in doc).toBe(false);
    expect("songTitle" in doc).toBe(false);
    const url = new URL(res.body!["redirectUrl"] as string);
    expect(url.searchParams.get("note")).toBe("Ada: great show");
  });

  it("rejects votes without a songId — the old strict key set still bites", async () => {
    jar = plainJar();
    allowThrough();
    const res = fakeRes();

    await tipHandler(tipPost(XFF, { votes: 3 }), res as never);

    expect(res.statusCode).toBe(422);
  });
});

describe("the database stores the tip, but its answer gets lost", () => {
  /** The next [times] transactions are stored, and we hear that they failed. */
  function loseAnswers(times = 1, meanwhile = () => {}) {
    const { runTransaction } = fakeDb;
    const spy = vi.spyOn(fakeDb, "runTransaction");
    for (let i = 0; i < times; i++) {
      spy.mockImplementationOnce(async (body) => {
        await runTransaction(body);
        meanwhile();
        throw Object.assign(new Error("14 UNAVAILABLE"), { code: 14 });
      });
    }
    return spy;
  }
  const stored = (kind: string) => [...cloudDocs.keys()].filter((path) => path.includes(`/${kind}/`));
  const send = async (body: Doc = {}) => {
    const res = fakeRes();
    await tipHandler(tipPost(XFF, body), res as never);
    return res;
  };
  beforeEach(allowThrough);
  afterEach(() => { vi.restoreAllMocks(); });

  it("page without an account: the tip waits for the artist, once", async () => {
    loseAnswers(2);
    expect((await send()).body).toMatchObject({ queued: true });
    expect(pendingDocs).toHaveLength(1);
    expect(jar).toMatchObject({ tipsTotal: 1 });
    expect(rateDoc).toMatchObject({ minuteCount: 1, hourCount: 1 });
    expect(stored("notifications")).toEqual([]);
  });

  it("the page moves into an account before the repeat: the tip still counts as one that waits", async () => {
    loseAnswers(1, () => Object.assign(jar!, { ownerUid: "uid_artist", bandId: "acc_1" }));
    expect((await send()).body).toMatchObject({ queued: true });
    expect(pendingDocs).toHaveLength(1);
    expect(stored("notifications")).toEqual([]);
  });

  it("page with an account: tip, vote and notification are there once", async () => {
    jar = routedRequestsJar();
    loseAnswers();
    expect((await send(requestBody())).body)
      .toMatchObject({ queued: true });
    expect(stored("relayTips")).toHaveLength(1);
    expect(stored("notifications")).toHaveLength(1);
    expect(liveSongs()).toEqual({ s1: { t: 300, c: 1, s: "q" } });
    expect(jar).toMatchObject({ tipsTotal: 1 });
  });

  it("the last tip that the limit allows is not refused by its own entry", async () => {
    for (let i = 1; i < TIPS_PER_MINUTE; i++) await send({ message: `${i}` });
    loseAnswers();
    expect((await send()).statusCode).toBe(200);
    expect(pendingDocs).toHaveLength(TIPS_PER_MINUTE);
    expect((await send({ message: "one more" })).statusCode).toBe(429);
  });

  it("a fan who sends the same tip again is still counted once, also when that answer gets lost", async () => {
    loseAnswers();
    await send();
    expect((await send()).body).toMatchObject({ queued: false });
    loseAnswers();
    expect((await send()).body).toMatchObject({ queued: false });
    expect(pendingDocs).toHaveLength(1);
    expect(jar).toMatchObject({ tipsTotal: 1 });
    expect(rateDoc).toMatchObject({ minuteCount: 3 });
  });
});
