/// A tip page that stays open while the artist changes prices, links and
/// currency. The page's own script runs in a real DOM, and every question it
/// asks is answered by the real handler, so page and server cannot drift apart
/// unnoticed. Only the store and Turnstile are replaced.

import { JSDOM } from "jsdom";
import { runInNewContext } from "node:vm";
import { beforeEach, describe, expect, it, vi } from "vitest";
import type { JarProfile, RequestsConfig, RequestsLive, StripeLinkCurrency, SuggestedAmounts } from "../src/types";

interface Jar {
  profile: JarProfile;
  requestsConfig?: RequestsConfig;
  requestsLive?: RequestsLive;
  suggestedAmounts?: SuggestedAmounts;
  stripeLink?: StripeLinkCurrency;
}

let jar: Jar | undefined;
/** Cloudflare accepts every verification once. */
const spent = new Set<string>();
const verifyTurnstile = vi.fn(async (token: string) => !spent.has(token) && !!spent.add(token));

vi.mock("../src/store", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../src/store")>()),
  // "duplicate" ends the accepted path before anything is stored.
  db: () => ({ runTransaction: async () => "duplicate" }),
  jarRef: () => ({ get: async () => ({ data: () => structuredClone(jar) }) }),
  jarIsLive: (doc: unknown) => doc !== undefined,
  bumpQuota: async () => true,
}));
vi.mock("../src/params", () => ({
  IP_HASH_SALT: { value: () => "salt" },
  TURNSTILE_SECRET: { value: () => "secret" },
  TURNSTILE_SITE_KEY: { value: () => "sitekey" },
}));
vi.mock("../src/turnstile", () => ({ verifyTurnstile: (token: string) => verifyTurnstile(token) }));

import { tipHandler } from "../src/tip";
import { _inlineScriptForTests } from "../src/tip-page";

const PATH = `/t/${"j".repeat(26)}`;

async function ask(path: string, init?: { method?: string; body?: string }) {
  const answer = { status: 0, body: "" };
  const res = {
    status(code: number) { answer.status = code; return res; },
    set: () => res,
    send(body: string) { answer.body = body; },
  };
  await tipHandler({
    path, method: init?.method ?? "GET", protocol: "https", get: () => undefined,
    rawBody: Buffer.from(init?.body ?? ""), headers: { "x-forwarded-for": "203.0.113.9, 1.1.1.1" },
    socket: { remoteAddress: "169.254.8.129" },
  } as never, res as never);
  return answer;
}

/** Lets every answered question reach the page. */
const settle = () => new Promise((done) => setTimeout(done, 5));

async function openPage({ desktop = false, blockTabs = false } = {}) {
  const { document, Event } = new JSDOM((await ask(PATH)).body).window;
  const world = {
    /** Where the fan was sent, and how. */
    went: [] as string[],
    sent: [] as Record<string, unknown>[],
    asked: 0,
    tabs: [] as { opener: unknown }[],
    network: "up" as "up" | "down" | "silent",
    timers: [] as ((() => void) & { ms: number })[],
    /** How many times the page began to ask every 15 seconds. */
    intervals: 0,
    turnstileResets: 0,
    /** Cloudflare needs longer than the fan for a new verification. */
    slowVerification: false,
    clock: 10_000,
    /** Answers arrive, but the page trips over what is in them. */
    garble: false,
    /** What the next forms get instead of the server's answer. 0: the connection breaks. */
    reply: undefined as { status: number; error: string } | undefined,
    /** What a garbled refusal says. */
    refused: undefined as object | undefined,
    /** What the page reported to the browser's console. */
    errors: [] as unknown[],
    /** Set: an answer is taken from the server now and arrives after this. */
    hold: undefined as Promise<void> | undefined,
  };
  let visible = "visible";
  Object.defineProperty(document, "visibilityState", { get: () => visible });
  let poll: (() => void) | undefined;
  const location = {
    pathname: PATH,
    reload() { world.went.push("reload"); },
    set href(url: string) { world.went.push(`same tab: ${url}`); },
  };
  const onWindow: Record<string, (e: unknown) => void> = {};
  runInNewContext(_inlineScriptForTests, {
    document, location, console: { error: (e: unknown) => world.errors.push(e) }, Date: { now: () => world.clock },
    window: {
      matchMedia: () => ({ matches: desktop }), scrollTo() {},
      addEventListener: (name: string, fn: (e: unknown) => void) => { onWindow[name] = fn; },
      turnstile: {
        reset() {
          world.turnstileResets += 1;
          token.value = "";
          if (!world.slowVerification) verified();
        },
      },
      open(url: string) {
        if (blockTabs) return null;
        world.went.push(`new tab: ${url}`);
        const tab = { opener: "the tip page" };
        world.tabs.push(tab);
        return tab;
      },
    },
    setInterval: (fn: () => void) => { poll = fn; world.intervals += 1; },
    setTimeout: (fn: () => void, ms: number) => world.timers.push(Object.assign(fn, { ms })), clearTimeout() {},
    fetch: (url: string, init?: { method?: string; body?: string }) => {
      if (init?.body) world.sent.push(JSON.parse(init.body) as Record<string, unknown>);
      else world.asked += 1;
      if (world.network === "down") return Promise.reject(new Error("offline"));
      if (world.network === "silent") return new Promise(() => {});
      const { hold, reply } = world;
      if (init?.body && reply) {
        return Promise.resolve(hold).then(() => {
          if (!reply.status) throw new Error("connection lost");
          return { ok: false, status: reply.status, json: async () => ({ error: reply.error }) as unknown };
        });
      }
      return ask(url, init).then(async ({ status, body }) => {
        await hold;
        return { ok: status >= 200 && status < 300, status, json: async () =>
          (world.garble ? { open: false, songs: [], offer: { methods: null }, ...world.refused } : JSON.parse(body)) as unknown };
      });
    },
  });

  const id = (x: string) => document.getElementById(x)!;
  const shown = (el: Element | null) => el !== null && el.closest("[hidden]") === null;
  const click = (el: Element | null) => (el as HTMLElement).click();
  const text = (x: string) => (shown(id(x)) ? id(x).textContent : null);
  const token = document.createElement("input");
  token.name = "cf-turnstile-response";
  const verified = () => { token.value = `tok${world.turnstileResets}`; };
  verified();
  id("s-details")?.appendChild(token);

  return {
    ...world, world, id, text, click, verified,
    step: () => ["s-tip", "s-songs", "s-votes", "s-details"].find((s) => shown(document.getElementById(s))),
    type: (x: string, value: string) => {
      (id(x) as HTMLInputElement).value = value;
      id(x).dispatchEvent(new Event("input"));
    },
    focused: () => document.activeElement,
    value: (x: string) => (id(x) as HTMLInputElement).value,
    method: (key: string) => document.querySelector(`[data-method="${key}"]`),
    reqMethod: (key: string) => document.querySelector(`[data-reqmethod="${key}"]`),
    song: (key: string) => document.querySelector(`[data-song="${key}"]`),
    songs: () => [...document.querySelectorAll("button.song")].map((s) => s.getAttribute("data-song")),
    chooseSong(key: string, votes = 1) {
      click(document.querySelector(`[data-song="${key}"]`));
      for (let i = 1; i < votes; i++) click(id("r-plus"));
    },
    byCard() { click(document.querySelector('[data-reqmethod="stripe"]')); },
    poll: async () => { poll!(); await settle(); },
    polls: () => poll !== undefined,
    leave: () => { visible = "hidden"; document.dispatchEvent(new Event("visibilitychange")); },
    comeBack: async () => {
      visible = "hidden"; document.dispatchEvent(new Event("visibilitychange"));
      visible = "visible"; document.dispatchEvent(new Event("visibilitychange"));
      await settle();
    },
    /** Leaves for another page and goes back. Like Safari on iOS 26.5: right after
     * pageshow it empties the fields with autocomplete="off", unless their
     * value attribute has a text. */
    fromBfcache: async () => {
      onWindow["pagehide"]?.({ persisted: true });
      onWindow["pageshow"]!({ persisted: true });
      document.querySelectorAll<HTMLInputElement>('input[autocomplete="off"]').forEach((field) => {
        if (!field.defaultValue) field.value = "";
      });
      await settle();
    },
    /** From now on no answer arrives, until the returned function is called. */
    holdAnswers: () => {
      let release!: () => void;
      world.hold = new Promise<void>((done) => { release = done; });
      return async () => { world.hold = undefined; release(); await settle(); };
    },
    /** A fan who has read what the page says, unless [hasty]. */
    pay: async (button: string, hasty = false) => {
      if (!hasty) world.clock += 1000;
      click(id(button));
      await settle();
    },
    submit: async () => {
      world.clock += 1000;
      id("s-details").dispatchEvent(new Event("submit", { cancelable: true }));
      await settle();
    },
  };
}

const LINK = "https://buy.stripe.com/tip1";
const NEW_LINK = "https://buy.stripe.com/tip2";

beforeEach(() => {
  verifyTurnstile.mockClear();
  spent.clear();
  jar = {
    profile: {
      artistName: "Ana", message: "", currency: "eur",
      methods: { stripeUrl: LINK, revolutUsername: "ana", monzoUsername: "ana" },
    },
    stripeLink: { url: LINK, currency: "eur" },
    requestsConfig: {
      enabled: true, defaultPriceMinor: 300, methods: ["stripe", "revolut"],
      songs: [
        { id: "s1", title: "Wonderwall", priceMinor: 500, stripeUrl: "https://buy.stripe.com/song1" },
        { id: "s2", title: "Hallelujah" },
      ],
    },
    requestsLive: { openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur", songs: {} },
  };
});

const plain = () => { delete jar!.requestsConfig; delete jar!.requestsLive; };
const reprice = (priceMinor: number, stripeUrl?: string) => {
  const { stripeUrl: _, ...song } = jar!.requestsConfig!.songs[0]!;
  jar!.requestsConfig!.songs[0] = { ...song, priceMinor, ...(stripeUrl ? { stripeUrl } : {}) };
};
const toKronor = () => {
  jar!.profile.currency = "sek";
  jar!.profile.methods.stripeUrl = NEW_LINK;
  jar!.stripeLink = { url: NEW_LINK, currency: "sek" };
};

describe("an open page follows the artist", () => {
  it("shows a song's new price and pays with its new card link", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    reprice(700, "https://buy.stripe.com/song1b");
    await p.poll();
    expect(p.song("s1")!.textContent).toContain("Request · 7\u00a0€");
    p.chooseSong("s1");
    p.byCard();
    expect(p.text("req-continue")).toBe("Pay 7\u00a0€ with card →");
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1b"]);
  });

  it("gets new songs, renamed ones and drops removed ones, as text and not as markup", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    jar!.requestsConfig!.songs = [
      { id: "s2", title: "Halleluja", artist: "Cohen" },
      { id: "s9", title: "<img src=x>", artist: "Neu", priceMinor: 900 },
    ];
    await p.poll();
    expect(p.songs()).toEqual(["s2", "s9"]);
    expect(p.song("s2")!.textContent).toContain("Cohen");
    expect(p.song("s9")!.querySelector("img")).toBeNull();
    expect(p.song("s9")!.querySelector(".song-title")!.textContent).toBe("<img src=x>");
    p.chooseSong("s9", 2);
    expect(p.text("r-total")).toBe("2 × 9\u00a0€ = 18\u00a0€");
  });

  it("offers the card for a song whose first link arrives later", async () => {
    reprice(500);
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    expect(p.reqMethod("stripe")).toBeNull();
    reprice(500, "https://buy.stripe.com/late");
    await p.poll();
    p.click(p.reqMethod("stripe"));
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/late"]);
  });

  it("a page without song requests asks on return, and not all the time", async () => {
    plain();
    const p = await openPage();
    expect(p.polls()).toBe(false);
    toKronor();
    await p.comeBack();
    expect(p.world.asked).toBe(1);
    expect(p.text("f-sym-post")).toBe("kr");
    expect(p.text("tip-error")).toBe("The currency is now SEK. The amount changed to 50\u00a0kr.");
    await p.fromBfcache();
    expect(p.world.asked).toBe(2);
  });

  it("a payment method the artist adds or removes", async () => {
    plain();
    const p = await openPage();
    p.click(p.method("monzo"));
    delete jar!.profile.methods.monzoUsername;
    jar!.profile.methods.mobilepayBoxId = "0a1b2c3d-0000-4000-8000-000000000000";
    await p.comeBack();
    expect(p.method("monzo")).toBeNull();
    expect(p.text("tip-error")).toBe(
      "Monzo is no longer available here. The currency is now EUR. The amount changed to 5\u00a0€.");
    p.click(p.method("mobilepay"));
    expect(p.text("tip-cta")).toBe("Tip 5\u00a0€ with MobilePay →");
    expect(p.id("f-fallback").innerHTML).toContain("qr.mobilepay.fi");
    expect(p.id("f-fallback").innerHTML).not.toContain("monzo");
  });

  it("a list goes on after the song the fan had opened is deleted", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.click(p.id("prog-back"));
    const [, second] = jar!.requestsConfig!.songs;
    jar!.requestsConfig!.songs = [second!];
    await p.poll();
    expect(p.songs()).toEqual(["s2"]);
    jar!.requestsConfig!.songs = [{ ...second!, priceMinor: 800 }, { id: "s9", title: "Gamma" }];
    await p.poll();
    expect(p.songs()).toEqual(["s2", "s9"]);
    expect(p.song("s2")!.textContent).toContain("8\u00a0€");
    expect(p.world.errors).toEqual([]);
  });

  it("a page opened with card alone does not offer what it has no form for", async () => {
    jar!.profile.methods = { stripeUrl: LINK };
    const p = await openPage();
    p.click(p.id("tab-requests"));
    jar!.profile.methods.revolutUsername = "ana";
    await p.poll();
    p.chooseSong("s1");
    expect(p.reqMethod("revolut")).toBeNull();
    expect(p.text("req-continue")).toBe("Pay 5\u00a0€ with card →");
    p.chooseSong("s2"); // no card link
    expect(p.text("req-error")).toContain("cannot be paid for right now");
  });

  it("an older answer never replaces a newer one", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    let release!: () => void;
    p.world.hold = new Promise<void>((done) => { release = done; });
    await p.poll();
    p.world.hold = undefined;
    reprice(800);
    await p.poll();
    release();
    await settle();
    expect(p.song("s1")!.textContent).toContain("8\u00a0€");
  });
});

describe("song requests that open while the page is open", () => {
  const closeRequests = () => { jar!.requestsLive!.openUntilMs = 1; };
  const openRequests = () => { jar!.requestsLive!.openUntilMs = Date.now() + 3_600_000; };
  /** The fan looks at what is new before the next tap. */
  const look = (p: Awaited<ReturnType<typeof openPage>>) => { p.world.clock += 1000; };
  beforeEach(closeRequests);

  it("appear when the fan returns, and a song can be paid for by card", async () => {
    const p = await openPage();
    expect([p.text("tab-tip"), p.text("tab-requests")]).toEqual([null, null]);
    openRequests();
    jar!.requestsLive!.songs = { s2: { t: 600, c: 2, s: "q" } };
    await p.comeBack();
    expect(p.text("tab-requests")).toBe("Song requests");
    expect(p.step()).toBe("s-tip");
    look(p);
    p.click(p.id("tab-requests"));
    expect(p.step()).toBe("s-songs");
    expect(p.songs()).toEqual(["s2", "s1"]);
    expect(p.song("s1")!.textContent).toContain("Request · 5\u00a0€");
    expect(p.song("s2")!.textContent).toContain("6\u00a0€ · 2 fans");
    p.chooseSong("s1", 2);
    p.byCard();
    expect(p.text("req-continue")).toBe("Pay with card →");
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1"]);
    expect(p.world.errors).toEqual([]);
  });

  it("and with Revolut, up to the queue the fan sees at the end", async () => {
    const p = await openPage();
    openRequests();
    jar!.requestsLive!.songs = { s1: { t: 500, c: 1, s: "q" } };
    await p.comeBack();
    look(p);
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.click(p.reqMethod("revolut"));
    await p.pay("req-continue");
    await p.submit();
    expect(p.world.sent.at(-1)).toMatchObject({ songId: "s1", votes: 1, shownAmountMinor: 500 });
    expect(p.went).toEqual([expect.stringContaining("amount=500")]);
    await p.comeBack();
    expect(p.text("success-queue")).toContain("Wonderwall");
  });

  it("the page asks every 15 seconds from then on, and starts that once", async () => {
    const p = await openPage();
    await p.comeBack();
    expect(p.world.intervals).toBe(0);
    openRequests();
    await p.comeBack();
    await p.comeBack();
    await p.poll();
    closeRequests();
    await p.poll();
    openRequests();
    await p.poll();
    expect(p.world.intervals).toBe(1);
  });

  it("open, close and open again", async () => {
    const p = await openPage();
    openRequests();
    await p.comeBack();
    closeRequests();
    await p.poll();
    expect(p.text("tab-requests")).toBeNull();
    expect(p.text("tip-error")).toBeNull(); // the fan was not looking at the songs
    openRequests();
    await p.poll();
    look(p);
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    closeRequests();
    await p.poll();
    expect(p.step()).toBe("s-tip");
    expect(p.text("tip-error")).toBe("Song requests just closed. You can still send a regular tip.");
    openRequests();
    await p.poll();
    expect(p.text("tip-error")).toBeNull();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1"]);
    expect(p.world.errors).toEqual([]);
  });

  it("a page that never had them says and shows nothing about them", async () => {
    const p = await openPage();
    await p.comeBack();
    await p.pay("tip-cta");
    expect([p.text("tab-tip"), p.text("tab-requests"), p.text("tip-error")]).toEqual([null, null, null]);
    p.click(p.method("revolut"));
    await p.pay("tip-cta");
    await p.submit();
    await p.comeBack();
    p.click(p.id("success").querySelector("[data-done]"));
    expect(p.step()).toBe("s-tip");
    expect([p.text("tab-tip"), p.text("tab-requests")]).toEqual([null, null]);
  });

  it("do not disturb a tip that is being filled in", async () => {
    const p = await openPage();
    p.click(p.method("revolut"));
    p.id("f-amount").focus();
    p.type("f-amount", "8");
    openRequests();
    await p.comeBack();
    expect(p.text("tab-requests")).not.toBeNull();
    expect([p.step(), p.value("f-amount"), p.text("tip-cta"), p.text("tip-error")])
      .toEqual(["s-tip", "8", "Tip 8\u00a0€ with Revolut →", null]);
    expect(p.focused()).toBe(p.id("f-amount"));
  });

  it("nor its name and message", async () => {
    const p = await openPage();
    p.click(p.method("revolut"));
    p.type("f-amount", "8");
    await p.pay("tip-cta");
    p.type("f-name", "Bo");
    p.type("f-message", "Hi!");
    p.id("f-message").focus();
    openRequests();
    await p.comeBack();
    expect(p.text("tab-requests")).not.toBeNull();
    expect([p.step(), p.text("f-title"), p.value("f-name"), p.value("f-message")])
      .toEqual(["s-details", "Tip 8\u00a0€ with Revolut", "Bo", "Hi!"]);
    expect(p.focused()).toBe(p.id("f-message"));
    await p.submit();
    expect(p.world.sent.at(-1)).toMatchObject({ method: "revolut", amountMinor: 800, name: "Bo", message: "Hi!" });
    expect(p.world.sent.at(-1)).not.toHaveProperty("songId");
  });

  it("a tap in the moment the form moves down does nothing", async () => {
    const p = await openPage();
    p.type("f-amount", "8");
    openRequests();
    await p.comeBack();
    const asked = p.world.asked;
    await p.pay("tip-cta", true);
    p.click(p.method("revolut"));
    p.click(p.id("f-chips").firstElementChild);
    expect([p.went, p.world.asked, p.value("f-amount")]).toEqual([[], asked, "8"]);
    expect(p.text("tip-cta")).toBe("Pay 8\u00a0€ with card →");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${LINK}?prefilled_amount=800`]);
  });

  it("later answers do not block taps, because nothing moves then", async () => {
    const p = await openPage();
    openRequests();
    await p.comeBack();
    look(p);
    await p.poll();
    p.click(p.id("tab-requests"));
    expect(p.step()).toBe("s-songs");
  });

  it("a card tip goes on as chosen when they open during its question", async () => {
    const p = await openPage();
    p.type("f-amount", "8");
    openRequests();
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${LINK}?prefilled_amount=800`]);
    expect(p.text("tab-requests")).not.toBeNull();
    expect(p.text("tip-error")).toBeNull();
  });

  it("wait behind 'You tipped!' until the fan is done", async () => {
    const p = await openPage();
    p.click(p.method("revolut"));
    await p.pay("tip-cta");
    await p.submit();
    openRequests();
    await p.comeBack();
    expect(p.text("success-title")).toBe("You tipped!");
    expect(p.text("tab-requests")).toBeNull();
    p.click(p.id("success").querySelector("[data-done]"));
    expect(p.text("tab-requests")).not.toBeNull();
    p.click(p.id("tab-requests"));
    expect(p.step()).toBe("s-songs");
  });

  it("on a page opened with card alone they can be paid by card only", async () => {
    jar!.profile.methods = { stripeUrl: LINK };
    const p = await openPage();
    jar!.profile.methods.revolutUsername = "ana";
    openRequests();
    await p.comeBack();
    look(p);
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    expect(p.reqMethod("revolut")).toBeNull();
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1"]);
    expect(p.world.errors).toEqual([]);
  });
});

it("a change of the methods does not rename the app a song is being paid with", async () => {
  const p = await openPage();
  p.click(p.id("tab-requests"));
  p.chooseSong("s1");
  p.click(p.reqMethod("revolut"));
  await p.pay("req-continue");
  delete jar!.profile.methods.monzoUsername;
  await p.poll();
  await p.submit();
  await p.comeBack();
  expect(p.text("success-app")).toBe("Revolut");
});

describe("the payment method of a song and the one of a tip", () => {
  const songByRevolut = async (p: Awaited<ReturnType<typeof openPage>>) => {
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.click(p.reqMethod("revolut"));
    await p.pay("req-continue");
  };

  it("a tip names the app it opens, also after a song was started with another one", async () => {
    const p = await openPage();
    p.click(p.method("monzo"));
    await songByRevolut(p);
    expect(p.text("f-submit")).toBe("Open Revolut →");
    p.click(p.id("tab-tip"));
    p.type("f-amount", "8");
    expect(p.text("tip-cta")).toBe("Tip £8 with Monzo →");
    await p.pay("tip-cta");
    expect([p.text("f-title"), p.text("f-submit")]).toEqual(["Tip £8 with Monzo", "Open Monzo →"]);
    await p.submit();
    expect(p.world.sent.at(-1)).toMatchObject({ method: "monzo" });
    expect(p.went).toEqual([expect.stringContaining("monzo.me/ana/8")]);
    await p.comeBack();
    expect(p.text("success-app")).toBe("Monzo");
  });

  it("the page names the method that went away, not the one of the song", async () => {
    const p = await openPage();
    await songByRevolut(p);
    delete jar!.profile.methods.stripeUrl;
    await p.poll();
    p.click(p.id("tab-tip"));
    expect(p.text("tip-error")).toBe("Card is no longer available here. Check how you pay before you continue.");
    expect(p.text("tip-cta")).toBe("Tip 5\u00a0€ with Revolut →");
  });
});

describe("the fan goes back to the page in Safari", () => {
  it("from Stripe: the amount is still there, and the next tap sends it again", async () => {
    plain();
    const p = await openPage();
    p.type("f-amount", "8");
    for (const amount of ["8", "12"]) {
      p.type("f-amount", amount);
      await p.pay("tip-cta");
      await p.fromBfcache();
      expect([p.value("f-amount"), p.text("tip-cta")]).toEqual([amount, `Pay ${amount}\u00a0€ with card →`]);
    }
    await p.pay("tip-cta");
    expect(p.went.at(-1)).toBe(`same tab: ${LINK}?prefilled_amount=1200`);
  });

  it("an amount the fan emptied stays empty", async () => {
    plain();
    const p = await openPage();
    await p.fromBfcache();
    p.type("f-amount", "");
    await p.fromBfcache();
    expect([p.value("f-amount"), p.text("tip-cta")]).toEqual(["", "Pay with card →"]);
  });

  it("from Revolut: the amount and the name are still there", async () => {
    const p = await openPage();
    p.click(p.method("revolut"));
    p.type("f-amount", "8");
    await p.pay("tip-cta");
    p.type("f-name", "Bo");
    await p.submit();
    await p.fromBfcache();
    expect([p.value("f-amount"), p.value("f-name")]).toEqual(["8", "Bo"]);
  });

  it("from the card page of a song: the search and the list it filtered still fit", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.type("req-search", "wonder");
    p.chooseSong("s1");
    p.byCard();
    await p.pay("req-continue");
    await p.fromBfcache();
    p.click(p.id("prog-back"));
    expect(p.value("req-search")).toBe("wonder");
    expect(p.song("s2")!.closest("[hidden]")).not.toBeNull();
  });
});

describe("the thank-you", () => {
  type Page = Awaited<ReturnType<typeof openPage>>;
  const openForm = async (p: Page, method: string) => {
    p.click(p.method(method));
    await p.pay("tip-cta");
  };
  const openSongForm = async (p: Page) => {
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.click(p.reqMethod("revolut"));
    await p.pay("req-continue");
  };
  const done = (p: Page) => p.click(p.id("success").querySelector("[data-done]"));
  const thanks = (p: Page) => (p.text("success-title") ? `${p.text("success-title")} ${p.text("success-app")}` : null);
  /** A fan who sent a tip with Revolut, came back and tapped "Done". */
  const afterOneTip = async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    await p.submit();
    await p.comeBack();
    expect(thanks(p)).toBe("You tipped! Revolut");
    done(p);
    return p;
  };

  it("does not come back for the form of a song that was not sent", async () => {
    const p = await afterOneTip();
    await openSongForm(p);
    await p.comeBack();
    expect([thanks(p), p.step(), p.text("f-title")]).toEqual([null, "s-details", "Wonderwall · 1 vote · 5\u00a0€"]);
  });

  it("nor for the form of a second tip that was not sent", async () => {
    const p = await afterOneTip();
    await openForm(p, "monzo");
    await p.comeBack();
    expect([thanks(p), p.step(), p.text("f-title")]).toEqual([null, "s-details", "Tip £5 with Monzo"]);
  });

  it("nor for a card payment, which the page knows nothing about", async () => {
    const p = await afterOneTip();
    p.click(p.method("card"));
    await p.pay("tip-cta");
    expect(p.went.at(-1)).toBe(`same tab: ${LINK}?prefilled_amount=500`);
    await p.comeBack();
    expect([thanks(p), p.step()]).toEqual([null, "s-tip"]);
  });

  it("comes for a second tip and for a song that were sent", async () => {
    const p = await afterOneTip();
    await openForm(p, "monzo");
    await p.submit();
    await p.comeBack();
    expect(thanks(p)).toBe("You tipped! Monzo");
    done(p);
    await openSongForm(p);
    await p.submit();
    await p.comeBack();
    expect(thanks(p)).toBe("Request sent! Revolut");
  });

  it("a second tip and a song are sent with the first tap, each with a new verification", async () => {
    const p = await afterOneTip();
    expect(p.world.turnstileResets).toBe(1); // at the return, long before the next form
    await openForm(p, "monzo");
    await p.submit();
    expect(p.text("f-error")).toBeNull();
    expect(p.went.at(-1)).toContain("monzo.me/ana/5");
    await p.comeBack();
    done(p);
    await openSongForm(p);
    await p.submit();
    expect(p.text("f-error")).toBeNull();
    expect(p.world.sent.map((s) => s["turnstileToken"])).toEqual(["tok0", "tok1", "tok2"]);
    expect(p.went).toHaveLength(3);
  });

  it("the next tip is sent too when the fan never left the page", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    await p.submit(); // the browser asks whether to open the app, and the fan stays
    expect(p.world.turnstileResets).toBe(0); // the page may be leaving
    p.click(p.id("prog-back"));
    await openForm(p, "monzo");
    await p.submit();
    expect(p.went).toHaveLength(2);
    expect(p.text("f-error")).toBeNull();
  });

  it("a fan who is faster than the new verification waits, and gets no direct links", async () => {
    const p = await openPage();
    p.world.slowVerification = true;
    await openForm(p, "revolut");
    await p.submit();
    await p.comeBack();
    done(p);
    await openForm(p, "revolut");
    await p.submit();
    expect(p.text("f-error")).toBe("Please complete the verification above.");
    expect(p.text("f-fallback")).toBeNull();
    expect(p.world.turnstileResets).toBe(1); // opening the form does not start it again
    expect(p.went).toHaveLength(1);
    p.verified();
    await p.submit();
    expect(p.went).toHaveLength(2);
  });

  it("stays until 'Done', also when the fan leaves and comes back again", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    await p.submit();
    await p.comeBack();
    await p.comeBack();
    expect(thanks(p)).toBe("You tipped! Revolut");
  });

  it("is about what was sent, not about the form the fan opened after that", async () => {
    const p = await openPage();
    await openSongForm(p);
    await p.submit(); // the browser asks whether to open the app, and the fan stays
    p.click(p.id("tab-tip"));
    await openForm(p, "monzo");
    await p.comeBack();
    expect(thanks(p)).toBe("Request sent! Revolut");
  });

  it("names the app and the song that were sent, also when the fan opens another form before the answer", async () => {
    jar!.requestsLive!.songs = { s1: { t: 500, c: 1, s: "q" }, s2: { t: 300, c: 1, s: "q" } };
    const p = await openPage();
    await openSongForm(p);
    const answer = p.holdAnswers();
    await p.submit();
    p.click(p.id("tab-requests"));
    p.chooseSong("s2");
    p.click(p.id("tab-tip"));
    await openForm(p, "monzo");
    await answer();
    expect(p.went).toEqual([expect.stringContaining("revolut.me/ana")]);
    await p.comeBack();
    expect(thanks(p)).toBe("Request sent! Revolut");
    expect(p.id("success-queue").querySelector(".mine")!.textContent).toContain("Wonderwall");
  });

  it("for a song: the queue has the fan's own song as soon as the page knows it", async () => {
    const p = await openPage();
    await openSongForm(p);
    await p.submit();
    jar!.requestsLive!.songs = { s2: { t: 300, c: 1, s: "q" }, s1: { t: 500, c: 1, s: "q" } };
    const answer = p.holdAnswers();
    await p.comeBack();
    expect(p.text("success-queue")).toBe(""); // the page still has the queue from before
    await answer();
    expect(p.text("success-queue")).toContain("Wonderwall");
    expect(p.id("success-queue").querySelector(".mine")!.textContent).toContain("5\u00a0€ · 1 fan");
    jar!.requestsLive!.songs["s1"] = { t: 1000, c: 2, s: "q" };
    await p.poll();
    expect(p.id("success-queue").querySelectorAll(".sq-row")).toHaveLength(2);
    expect(p.id("success-queue").querySelector(".mine")!.textContent).toContain("10\u00a0€ · 2 fans");
  });

  it.each([["behind it", true], ["before the fan is back", false]])(
    "a second form that fails %s: the fan reads it after 'Done'", async (_, shown) => {
      const p = await openPage();
      await openForm(p, "revolut");
      await p.submit(); // the browser asks whether to open the app, and the fan stays
      await openForm(p, "monzo");
      p.world.reply = { status: 429, error: "too many tips right now" };
      const answer = p.holdAnswers();
      await p.submit();
      p.leave();
      if (shown) await p.comeBack();
      await answer();
      if (!shown) await p.comeBack();
      expect([thanks(p), p.text("tip-error")]).toEqual(["You tipped! Revolut", null]);
      done(p);
      expect([p.step(), p.text("tip-error")]).toEqual(["s-tip", "Your tip with Monzo was not sent."]);
      expect(p.text("f-fallback")).toBeNull();
    });

  it.each([["while the fan is away", false], ["while it is shown", true]])(
    "for a song is not hidden when requests close %s", async (_, later) => {
      const p = await openPage();
      await openSongForm(p);
      await p.submit();
      if (later) await p.comeBack();
      jar!.requestsLive!.openUntilMs = 1;
      if (later) await p.poll();
      else await p.comeBack();
      expect([thanks(p), p.step(), p.text("tip-error")]).toEqual(["Request sent! Revolut", undefined, null]);
      done(p);
      expect([thanks(p), p.step()]).toEqual([null, "s-tip"]);
      expect(p.text("tip-error")).toBe("Song requests just closed. You can still send a regular tip.");
    });
});

describe("a second form while the first one is on its way", () => {
  type Page = Awaited<ReturnType<typeof openPage>>;
  const openForm = async (p: Page, method: string) => {
    p.click(p.id("tab-tip"));
    p.click(p.method(method));
    await p.pay("tip-cta");
  };
  const openSongForm = async (p: Page, song = "s1") => {
    p.click(p.id("tab-requests"));
    p.chooseSong(song);
    p.click(p.reqMethod("revolut"));
    await p.pay("req-continue");
  };
  const button = (p: Page) => [p.text("f-submit"), (p.id("f-submit") as HTMLButtonElement).disabled];

  it("waits, says so, and is sent with a new verification after the answer", async () => {
    const p = await openPage();
    await openSongForm(p);
    const answer = p.holdAnswers();
    await p.submit();
    await openForm(p, "monzo");
    expect(button(p)).toEqual(["Your song request is still being sent…", true]);
    await p.submit(); // the Enter key
    expect(p.world.sent).toHaveLength(1);

    await answer();
    expect(p.went).toHaveLength(1);
    expect(button(p)).toEqual(["Open Monzo →", false]);
    await p.submit(); // the fan never left the page
    expect([p.text("f-error"), p.text("f-fallback")]).toEqual([null, null]);
    expect(p.world.sent.map((s) => [s["method"], s["turnstileToken"]])).toEqual([["revolut", "tok0"], ["monzo", "tok1"]]);
    expect(p.went.at(-1)).toContain("monzo.me/ana");
    await p.comeBack();
    expect(p.text("success-app")).toBe("Monzo");
  });

  it("also when it is the same form, opened again", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    const answer = p.holdAnswers();
    await p.submit();
    expect(button(p)).toEqual(["Open Revolut →", true]);
    p.click(p.id("prog-back"));
    await openForm(p, "revolut");
    expect(button(p)).toEqual(["Your tip is still being sent…", true]);
    await answer();
    expect(button(p)).toEqual(["Open Revolut →", false]);
  });

  it("is told that the first one failed, without its error and links, and can be sent", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    verifyTurnstile.mockResolvedValueOnce(false);
    const answer = p.holdAnswers();
    await p.submit();
    await openForm(p, "monzo");
    await answer();
    expect([p.text("f-error"), p.text("f-fallback")]).toEqual(["Your tip with Revolut may not have been sent.", null]);
    expect(button(p)).toEqual(["Open Monzo →", false]);
    await p.submit();
    expect(p.went).toEqual([expect.stringContaining("monzo.me/ana")]);
  });

  it("of a song does not get the direct links of a tip", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    verifyTurnstile.mockResolvedValueOnce(false);
    const answer = p.holdAnswers();
    await p.submit();
    await openSongForm(p);
    await answer();
    expect([p.text("f-error"), p.text("f-fallback")]).toEqual(["Your tip with Revolut may not have been sent.", null]);
  });

  it("the first one fails and the page trips over the answer: the fan reads both", async () => {
    const p = await openPage();
    await openSongForm(p);
    reprice(700);
    const answer = p.holdAnswers();
    await p.submit();
    p.world.garble = true;
    p.world.refused = { error: "price_changed" };
    p.click(p.id("tab-tip"));
    await answer();
    expect(p.text("tip-error")).toBe(
      "This page could not load the latest prices. Please reload it. Your song request with Revolut was not sent.");
  });

  it("a refused price of the first one is not mistaken for one of the second", async () => {
    const p = await openPage();
    await openSongForm(p);
    reprice(700);
    const answer = p.holdAnswers();
    await p.submit();
    await openSongForm(p, "s2");
    await answer();
    expect(p.text("f-error")).toBe("Your song request with Revolut was not sent.");
    expect(p.world.turnstileResets).toBe(0); // it was not looked at: still good
    await p.submit();
    expect(p.went).toHaveLength(1);
    expect(p.world.sent.at(-1)).toMatchObject({ songId: "s2" });
  });

  it("without an answer counts as failed after 30 seconds, and an answer after that opens no app", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    const answer = p.holdAnswers();
    await p.submit();
    await openForm(p, "monzo");
    p.world.timers.find((t) => t.ms === 30_000)!();
    expect(p.text("f-error")).toBe("Your tip with Revolut may not have been sent.");
    expect(button(p)).toEqual(["Open Monzo →", false]);
    expect(p.world.turnstileResets).toBe(1);

    await answer();
    expect(p.went).toEqual([]);
    expect(p.world.turnstileResets).toBe(1);
    await p.comeBack();
    expect([p.text("success-title"), p.text("f-title")]).toEqual([null, "Tip £5 with Monzo"]);
    await p.submit();
    expect(p.went).toEqual([expect.stringContaining("monzo.me/ana")]);
  });

  it("without an answer, on its own form: the error and the direct links, like without a connection", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    p.world.network = "silent";
    await p.submit();
    p.world.timers.find((t) => t.ms === 30_000)!();
    expect(p.text("f-error")).toBe("Something went wrong sending your message. You can still pay directly:");
    expect(p.text("f-fallback")).toContain("Open Revolut");
    expect(button(p)).toEqual(["Open Revolut →", false]);
  });

  it("the 30 seconds are over after an answer", async () => {
    const p = await openPage();
    await openForm(p, "revolut");
    await p.submit();
    await openForm(p, "monzo");
    p.world.timers.find((t) => t.ms === 30_000)!();
    expect([p.text("f-error"), p.went.length]).toEqual([null, 1]);
    await p.comeBack();
    expect(p.text("success-app")).toBe("Revolut");
  });

  it.each([
    ["the connection broke", 0, "", "may not have been sent."],
    ["the verification was used, maybe by the browser's own repeat", 403, "verification failed", "may not have been sent."],
    ["the server failed on the way", 500, "", "may not have been sent."],
    ["a foreign page", 403, "forbidden", "was not sent."],
    ["too many tips", 429, "too many tips right now", "was not sent."],
    ["the method is gone", 422, "method not available", "was not sent."],
  ])("%s: says only what the page can know", async (_, status, error, end) => {
    const p = await openPage();
    await openForm(p, "revolut");
    p.world.reply = { status, error };
    const answer = p.holdAnswers();
    await p.submit();
    p.world.reply = undefined;
    await openForm(p, "monzo");
    await answer();
    expect(p.text("f-error")).toBe(`Your tip with Revolut ${end}`);
  });

  it.each([
    ["the amount", "tip-error", (p: Page) => p.click(p.id("prog-back"))],
    ["the songs", "songs-error", (p: Page) => p.click(p.id("tab-requests"))],
    ["the votes", "req-error", (p: Page) => { p.click(p.id("tab-requests")); p.chooseSong("s1"); }],
  ])("a fan who went back to %s reads there that it failed", async (_, where, go) => {
    const p = await openPage();
    await openForm(p, "revolut");
    verifyTurnstile.mockResolvedValueOnce(false);
    const answer = p.holdAnswers();
    await p.submit();
    go(p);
    await answer();
    expect(p.text(where)).toBe("Your tip with Revolut may not have been sent.");
  });
});

describe("a page opened with card alone", () => {
  const closeRequests = () => { jar!.requestsLive!.openUntilMs = 1; };
  const openRequests = () => { jar!.requestsLive!.openUntilMs = Date.now() + 3_600_000; };
  const RELOAD = "Card is no longer available here. Please reload this page to see how you can pay.";
  beforeEach(() => {
    jar!.profile.methods = { stripeUrl: LINK };
    closeRequests();
  });

  it("shows the amounts and the button, and Stripe gets the chosen amount", async () => {
    const p = await openPage();
    expect(p.step()).toBe("s-tip");
    expect(p.text("f-chips")).toBe("2\u00a0€5\u00a0€10\u00a0€Other");
    p.click(p.id("f-chips").children[2]!);
    expect(p.text("tip-cta")).toBe("Pay 10\u00a0€ with card →");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${LINK}?prefilled_amount=1000`]);
    expect(p.world.errors).toEqual([]);
  });

  it("has no form, and does not load what only the form needs", async () => {
    const { body } = await ask(PATH);
    for (const part of ['id="s-details"', 'id="success"', "challenges.cloudflare.com"]) {
      expect(body).not.toContain(part);
    }
  });

  it("does not offer a new method that needs the form, and follows a new price and link", async () => {
    const p = await openPage();
    p.type("f-amount", "8");
    jar!.profile.methods.revolutUsername = "ana";
    await p.comeBack();
    expect(p.method("revolut")).toBeNull();
    expect([p.text("tip-cta"), p.text("tip-error")]).toEqual(["Pay 8\u00a0€ with card →", null]);
    toKronor();
    await p.pay("tip-cta");
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toBe("The currency is now SEK. The amount changed to 50\u00a0kr.");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}?prefilled_amount=5000`]);
    expect(p.world.errors).toEqual([]);
  });

  it.each([["when the fan returns", false], ["during the question before the payment", true]])(
    "offers to reload when Revolut replaces the card %s", async (_, paying) => {
      const p = await openPage();
      jar!.profile.methods = { revolutUsername: "ana" };
      if (paying) await p.pay("tip-cta");
      else await p.comeBack();
      expect(p.went).toEqual([]); // not to the card link that is off
      expect([p.text("tip-error"), p.text("tip-cta")]).toEqual([RELOAD, "Reload this page"]);
      p.type("f-amount", "8");
      p.click(p.id("f-chips").firstElementChild);
      expect([p.text("tip-error"), p.text("tip-cta")]).toEqual([RELOAD, "Reload this page"]);
      await p.pay("tip-cta", true); // a double tap
      expect(p.went).toEqual([]);
      await p.pay("tip-cta");
      expect(p.went).toEqual(["reload"]);
      expect(p.world.errors).toEqual([]);
    });

  it("promises no regular tip when requests close and the card goes away at once", async () => {
    openRequests();
    const p = await openPage();
    p.click(p.id("tab-requests"));
    jar!.profile.methods = { revolutUsername: "ana" };
    closeRequests();
    await p.poll();
    expect(p.step()).toBe("s-tip");
    expect(p.text("tip-error")).toBe(`${RELOAD} Song requests just closed.`);
    jar!.profile.methods = { stripeUrl: LINK };
    await p.poll();
    expect(p.text("tip-error")).toBe("Song requests just closed. You can still send a regular tip.");
  });

  it("goes on when the card comes back", async () => {
    const p = await openPage();
    p.type("f-amount", "8");
    jar!.profile.methods = { revolutUsername: "ana" };
    await p.comeBack();
    jar!.profile.methods.stripeUrl = NEW_LINK;
    jar!.stripeLink = { url: NEW_LINK, currency: "eur" };
    await p.comeBack();
    expect([p.text("tip-error"), p.text("tip-cta")]).toEqual([null, "Pay 8\u00a0€ with card →"]);
    expect(p.method("card")!.classList.contains("selected")).toBe(true);
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}?prefilled_amount=800`]);
  });

  it("song requests: closed, open later, closed again", async () => {
    const p = await openPage();
    expect(p.text("tab-requests")).toBeNull();
    openRequests();
    await p.comeBack();
    p.world.clock += 1000;
    expect(p.step()).toBe("s-tip");
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    expect(p.text("req-continue")).toBe("Pay 5\u00a0€ with card →");
    closeRequests();
    await p.pay("req-continue");
    expect(p.went).toEqual([]);
    expect(p.step()).toBe("s-tip");
    expect(p.text("tip-error")).toBe("Song requests just closed. You can still send a regular tip.");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${LINK}?prefilled_amount=500`]);
    expect(p.world.errors).toEqual([]);
  });

  it("a song that only the form could pay for says that a reload helps", async () => {
    openRequests();
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s2");
    expect(p.text("req-error")).toBe("This song cannot be paid for right now. Please pick another one or reload this page.");
  });
});

describe("a fan never sees one price and pays another", () => {
  it("card tip: a new link is used without a word", async () => {
    plain();
    const p = await openPage();
    p.type("f-amount", "8");
    jar!.profile.methods.stripeUrl = NEW_LINK;
    jar!.stripeLink = { url: NEW_LINK, currency: "eur" };
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}?prefilled_amount=800`]);
    expect(p.text("tip-error")).toBeNull();
  });

  it("card tip: a new currency is shown first, with its usual amount instead of the typed one", async () => {
    plain();
    const p = await openPage();
    p.type("f-amount", "8");
    toKronor();
    await p.pay("tip-cta");
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toBe("The currency is now SEK. The amount changed to 50\u00a0kr.");
    expect(p.value("f-amount")).toBe("50");
    p.type("f-amount", "80");
    expect(p.text("tip-cta")).toBe("Pay 80\u00a0kr with card →");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}?prefilled_amount=8000`]);
  });

  it("card tip: a link that may take another currency is not opened behind 'Pay 8 €'", async () => {
    plain();
    const p = await openPage();
    p.type("f-amount", "8");
    expect(p.text("tip-cta")).toBe("Pay 8\u00a0€ with card →");
    jar!.profile.methods.stripeUrl = NEW_LINK;
    jar!.stripeLink = { url: NEW_LINK, currency: "sek" };
    await p.pay("tip-cta");
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toBe("You now enter the amount on the payment page. Check the currency there before you pay.");
    expect(p.text("tip-cta")).toBe("Pay with card →");
    expect(p.value("f-amount")).toBe("8");
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}`]);
  });

  it("a typed amount stays when the payment method disappears, but not in another currency", async () => {
    plain();
    const p = await openPage();
    p.click(p.method("revolut"));
    p.type("f-amount", "30");
    delete jar!.profile.methods.revolutUsername;
    await p.comeBack();
    expect(p.text("tip-cta")).toBe("Pay 30\u00a0€ with card →");
    expect(p.text("tip-error")).toBe("Revolut is no longer available here. Check how you pay before you continue.");
    p.click(p.method("monzo"));
    p.type("f-amount", "20");
    delete jar!.profile.methods.monzoUsername;
    await p.comeBack();
    expect(p.text("tip-cta")).toBe("Pay 5\u00a0€ with card →");
    expect(p.text("tip-error")).toBe("Revolut is no longer available here. Monzo is no longer available here. " +
      "The currency is now EUR. The amount changed to 5\u00a0€.");
  });

  it("notices a new currency that has the same symbol", async () => {
    plain();
    toKronor();
    const p = await openPage();
    jar!.profile.currency = "nok";
    await p.pay("tip-cta");
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toContain("NOK");
  });

  it("an amount nobody chose becomes the usual one of the new currency", async () => {
    plain();
    const p = await openPage();
    toKronor();
    await p.pay("tip-cta");
    expect(p.text("tip-cta")).toBe("Pay 50\u00a0kr with card →");
  });

  it("card song: a new price is shown first, votes stay, the second tap pays", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1", 3);
    p.byCard();
    reprice(700, "https://buy.stripe.com/song1b");
    await p.pay("req-continue");
    expect(p.went).toEqual([]);
    expect(p.text("req-error")).toBe("One vote is now 7\u00a0€. Check the total before you continue.");
    expect(p.text("r-total")).toBe("3 × 7\u00a0€ = 21\u00a0€");
    expect(p.text("req-continue")).toBe("Pay with card →");
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1b"]);
    expect(p.text("req-error")).toBeNull();
  });

  it("a tap that comes too soon after a new price does not pay it", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    reprice(700, "https://buy.stripe.com/song1b");
    await p.poll(); // the price changes under the finger
    await p.pay("req-continue", true);
    expect(p.went).toEqual([]);
    expect(p.text("req-error")).toContain("7\u00a0€");
    reprice(900, "https://buy.stripe.com/song1c");
    await p.pay("req-continue"); // a double tap
    await p.pay("req-continue", true);
    expect(p.went).toEqual([]);
    expect(p.text("req-error")).toContain("9\u00a0€");
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1c"]);
  });

  it("a notice on a step the fan does not see swallows no tap", async () => {
    const p = await openPage();
    p.click(p.method("monzo"));
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    delete jar!.profile.methods.monzoUsername;
    await p.poll();
    await p.pay("req-continue", true);
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1"]);
  });

  it.each([["p", "This song was already played."], ["k", "This song was skipped."]] as const)(
    "a song that is over (%s) is not paid for", async (s, text) => {
      const p = await openPage();
      p.click(p.id("tab-requests"));
      p.chooseSong("s1");
      p.byCard();
      jar!.requestsLive!.songs = { s1: { t: 500, c: 1, s } };
      await p.pay("req-continue");
      expect(p.went).toEqual([]);
      expect(p.step()).toBe("s-songs");
      expect(p.text("songs-error")).toBe(`${text} Please pick another one.`);
      expect(p.world.errors).toEqual([]);
      p.chooseSong("s2");
      expect(p.step()).toBe("s-votes");
    });

  it("card song: a new link at the same price is used without a word", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    reprice(500, "https://buy.stripe.com/song1b");
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1b"]);
  });

  it("card song: without a link yet, the fan chooses again instead of landing on the old one", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    reprice(700);
    await p.pay("req-continue");
    expect(p.went).toEqual([]);
    expect(p.text("req-error")).toBe(
      "Card is no longer available for this song. One vote is now 7\u00a0€. Check the total before you continue.");
    expect(p.text("req-continue")).toBe("Continue with Revolut →");
  });

  it("a song that is gone, and one that cannot be paid for", async () => {
    jar!.requestsConfig!.methods = ["stripe"];
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    reprice(500);
    await p.pay("req-continue");
    expect(p.text("req-error")).toBe("This song cannot be paid for right now. Please pick another one or try again in a minute.");
    reprice(500, "https://buy.stripe.com/back");
    await p.poll();
    expect(p.text("req-continue")).toBe("Pay 5\u00a0€ with card →");
    expect(p.text("req-error")).toBeNull();
    jar!.requestsConfig!.songs.shift();
    await p.pay("req-continue");
    expect(p.step()).toBe("s-songs");
    expect(p.text("songs-error")).toBe("This song is no longer on the list. Please pick another one.");
    expect(p.went).toEqual([]);
  });

  it("requests that close send the fan to a normal tip", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1");
    p.byCard();
    jar!.requestsLive!.openUntilMs = 1;
    await p.pay("req-continue");
    expect(p.went).toEqual([]);
    expect(p.step()).toBe("s-tip");
    expect(p.text("tip-error")).toBe("Song requests just closed. You can still send a regular tip.");
    expect(p.text("tab-requests")).toBeNull();
  });

  it("Revolut song: the server refuses the old price, the form keeps everything, the second tap sends", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1", 2);
    p.click(p.reqMethod("revolut"));
    p.click(p.id("req-continue"));
    p.type("f-name", "Bo");
    p.type("f-message", "Hi!");
    reprice(700);
    await p.submit();
    expect(p.went).toEqual([]);
    expect(verifyTurnstile).not.toHaveBeenCalled();
    expect(p.world.turnstileResets).toBe(0);
    expect(p.step()).toBe("s-details");
    expect(p.text("f-title")).toBe("Wonderwall · 2 votes · 14\u00a0€");
    expect(p.text("f-error")).toBe("One vote is now 7\u00a0€. Check the total before you continue.");
    expect([p.value("f-name"), p.value("f-message")]).toEqual(["Bo", "Hi!"]);
    await p.submit();
    expect(p.went).toEqual([expect.stringContaining("amount=1400")]);
    expect(p.world.sent.at(-1)).toMatchObject({ songId: "s1", votes: 2, shownAmountMinor: 1400, shownCurrency: "eur" });
  });

  it("Revolut song: gone while the fan was typing", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s2");
    p.click(p.id("req-continue"));
    jar!.requestsConfig!.songs.pop();
    await p.submit();
    expect(p.step()).toBe("s-songs");
    expect(p.text("songs-error")).toContain("no longer on the list");
  });

  it("Revolut tip: a new currency goes back to the amount, name and message stay", async () => {
    plain();
    const p = await openPage();
    p.click(p.method("revolut"));
    p.type("f-amount", "8");
    p.click(p.id("tip-cta"));
    p.type("f-name", "Bo");
    toKronor();
    await p.submit();
    expect(p.went).toEqual([]);
    expect(p.step()).toBe("s-tip");
    expect(p.text("tip-error")).toBe("The currency is now SEK. The amount changed to 50\u00a0kr.");
    expect(p.text("tip-cta")).toBe("Tip 50\u00a0kr with Revolut →");
    await p.pay("tip-cta");
    expect(p.text("f-title")).toBe("Tip 50\u00a0kr with Revolut");
    expect(p.value("f-name")).toBe("Bo");
    await p.submit();
    expect(p.went).toEqual([expect.stringMatching(/amount=5000&currency=sek/)]);
  });

  it("a method that always takes the same currency goes on", async () => {
    plain();
    const p = await openPage();
    p.click(p.method("monzo"));
    p.click(p.id("tip-cta"));
    toKronor();
    await p.submit();
    expect(p.went).toEqual([expect.stringContaining("monzo.me/ana/5")]);
  });

  it("a mistake of the fan is still a mistake, not a new price", async () => {
    plain();
    const p = await openPage();
    p.click(p.method("revolut"));
    p.click(p.id("tip-cta"));
    p.type("f-message", "x".repeat(201));
    await p.submit();
    expect(p.text("f-error")).toContain("Something went wrong");
    expect(p.world.turnstileResets).toBe(1);
  });
});

describe("the amount and the payment method", () => {
  beforeEach(plain);

  it("a typed amount stays with every method of the same currency, also an empty or unreadable one", async () => {
    const p = await openPage();
    for (const typed of ["19", "19,000", ""]) {
      p.type("f-amount", typed);
      for (const key of ["revolut", "card", "card"]) {
        p.click(p.method(key));
        expect(p.value("f-amount")).toBe(typed);
        expect(p.text("tip-error")).toBeNull();
      }
    }
  });

  it("another currency brings its usual amount and says so, there and back", async () => {
    const p = await openPage();
    p.type("f-amount", "19");
    p.click(p.method("monzo"));
    expect(p.value("f-amount")).toBe("5");
    expect(p.text("tip-cta")).toBe("Tip £5 with Monzo →");
    expect(p.text("tip-error")).toBe("The currency is now GBP. The amount changed to £5.");
    p.type("f-amount", "8");
    expect(p.text("tip-error")).toBe("The currency is now GBP.");
    p.click(p.method("card"));
    expect(p.value("f-amount")).toBe("5");
    expect(p.text("tip-error")).toBe("The currency is now EUR. The amount changed to 5\u00a0€.");
    p.type("f-amount", "");
    p.click(p.method("monzo"));
    expect(p.value("f-amount")).toBe("");
    expect(p.text("tip-error")).toBe("The currency is now GBP.");
  });

  it("the button, the title, the stored tip and the payment app have the same amount", async () => {
    jar!.profile.currency = "huf";
    const p = await openPage();
    p.type("f-amount", "19 000");
    p.click(p.method("revolut"));
    expect(p.text("tip-cta")).toBe("Tip 19\u00a0000\u00a0Ft with Revolut →");
    await p.pay("tip-cta");
    expect(p.text("f-title")).toBe("Tip 19\u00a0000\u00a0Ft with Revolut");
    await p.submit();
    expect(p.world.sent.at(-1)).toMatchObject({ amountMinor: 1_900_000, shownCurrency: "huf" });
    expect(p.went).toEqual([expect.stringMatching(/amount=1900000&currency=huf/)]);
  });

  it("an unreadable amount does not leave for Stripe, and asks the server nothing", async () => {
    const p = await openPage();
    p.type("f-amount", "19,000");
    await p.pay("tip-cta");
    expect([p.went, p.world.asked]).toEqual([[], 0]);
    expect(p.text("tip-error")).toContain("like 2000");
  });

  it("an amount above what Stripe fills in goes there without one, and without a notice", async () => {
    const p = await openPage();
    p.type("f-amount", "9500");
    expect(p.text("tip-cta")).toBe("Pay with card →");
    jar!.profile.methods.stripeUrl = NEW_LINK; // its currency is not known
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${NEW_LINK}`]);
    expect(p.text("tip-error")).toBeNull();
  });
});

describe("the artist changes something while the fan is on the page", () => {
  const EURO = "The currency is now EUR.";
  const USUAL = "The amount changed to 5\u00a0€.";
  const CLOSED = "Song requests just closed. You can still send a regular tip.";
  const AT_STRIPE = "You now enter the amount on the payment page. Check the currency there before you pay.";
  const toEuro = () => {
    jar!.profile.currency = "eur";
    jar!.stripeLink = { url: LINK, currency: "eur" };
  };
  const close = () => { jar!.requestsLive!.openUntilMs = 1; };
  beforeEach(() => {
    jar!.profile.currency = "huf";
    jar!.stripeLink = { url: LINK, currency: "huf" };
  });

  it.each(["5000", "19,000", "12,50"])("%s forint become the usual amount in euro", async (typed) => {
    const p = await openPage();
    p.type("f-amount", typed);
    toEuro();
    await p.poll();
    expect(p.value("f-amount")).toBe("5");
    expect(p.text("tip-cta")).toBe("Pay 5\u00a0€ with card →");
    expect(p.text("tip-error")).toBe(`${EURO} ${USUAL}`);
    p.type("f-amount", "8"); // meant in euro now
    p.click(p.method("revolut"));
    expect(p.value("f-amount")).toBe("8");
    expect(p.text("tip-error")).toBe(EURO);
    await p.pay("tip-cta", true);
    expect(p.step()).toBe("s-tip");
    await p.pay("tip-cta");
    expect(p.text("f-title")).toBe("Tip 8\u00a0€ with Revolut");
    p.click(p.id("prog-back"));
    expect(p.text("tip-error")).toBeNull();
  });

  it("a field that the fan emptied stays empty", async () => {
    const p = await openPage();
    p.type("f-amount", "");
    toEuro();
    await p.poll();
    expect(p.value("f-amount")).toBe("");
    expect(p.text("tip-error")).toBe(EURO);
  });

  it.each([["", false], [", also during 'One moment…'", true]])(
    "2000 forint do not become 2000 euro when the change comes after 200%s", async (_, paying) => {
      const p = await openPage();
      p.id("f-amount").focus();
      p.type("f-amount", "200");
      toEuro();
      if (paying) await p.pay("tip-cta");
      else await p.poll();
      // Without the focus the last key goes nowhere.
      expect(p.focused()).not.toBe(p.id("f-amount"));
      expect(p.value("f-amount")).toBe("5");
      expect(p.text("tip-error")).toBe(`${EURO} ${USUAL}`);
      expect(p.went).toEqual([]);
    });

  it("the typed text and the focus stay when the currency does", async () => {
    const p = await openPage();
    p.id("f-amount").focus();
    p.type("f-amount", "200");
    delete jar!.profile.methods.monzoUsername;
    await p.poll();
    expect(p.focused()).toBe(p.id("f-amount"));
    expect(p.value("f-amount")).toBe("200");
    expect(p.text("tip-error")).toBeNull();
  });

  it.each([["in one answer", false], ["15 seconds later", true]])(
    "song requests that close do not hide a new currency: %s", async (_, later) => {
      const p = await openPage();
      p.type("f-amount", "5000");
      p.click(p.id("tab-requests"));
      toEuro();
      if (later) await p.poll();
      close();
      await p.poll();
      expect(p.step()).toBe("s-tip");
      expect(p.text("tip-error")).toBe(`${CLOSED} ${EURO} ${USUAL}`);
      expect(p.text("tip-cta")).toBe("Pay 5\u00a0€ with card →");
    });

  it("nor does a new card link, whose message goes when the button names an amount again", async () => {
    const p = await openPage();
    p.type("f-amount", "2000");
    toEuro();
    await p.poll();
    p.type("f-amount", "8");
    jar!.stripeLink = { url: LINK, currency: "sek" };
    await p.poll();
    expect(p.text("tip-cta")).toBe("Pay with card →");
    expect(p.text("tip-error")).toBe(`${EURO} ${AT_STRIPE}`);
    p.click(p.method("revolut")); // the message is about the card
    expect(p.text("tip-error")).toBe(EURO);
    p.click(p.method("card"));
    expect(p.text("tip-error")).toBe(`${EURO} ${AT_STRIPE}`);
    toEuro();
    await p.poll();
    expect(p.text("tip-cta")).toBe("Pay 8\u00a0€ with card →");
    expect(p.text("tip-error")).toBe(EURO);
  });

  it("a method that is gone is still named after the next change, until it is back", async () => {
    const p = await openPage();
    p.click(p.method("revolut"));
    delete jar!.profile.methods.revolutUsername;
    await p.poll();
    const gone = "Revolut is no longer available here.";
    p.click(p.method("card"));
    expect(p.text("tip-error")).toBe(`${gone} Check how you pay before you continue.`);
    p.click(p.id("tab-requests"));
    close();
    await p.poll();
    expect(p.text("tip-error")).toBe(`${gone} Check how you pay before you continue. ${CLOSED}`);
    toEuro();
    await p.poll();
    expect(p.text("tip-error")).toBe(`${gone} ${CLOSED} ${EURO} ${USUAL}`);
    jar!.profile.methods.revolutUsername = "ana";
    jar!.requestsLive!.openUntilMs = Date.now() + 3_600_000;
    await p.poll();
    expect(p.text("tip-error")).toBe(`${EURO} ${USUAL}`);
  });

  it("a message about the amount goes away with its currency", async () => {
    const p = await openPage();
    p.type("f-amount", "1000001");
    p.click(p.method("revolut"));
    await p.pay("tip-cta");
    expect(p.text("tip-error")).toContain("Please enter an amount from 1\u00a0Ft");
    toEuro();
    await p.poll();
    expect(p.text("tip-error")).toBe(`${EURO} ${USUAL}`);
  });

  it("names only the currency of now, after there and back", async () => {
    const p = await openPage();
    p.type("f-amount", "5000");
    toEuro();
    await p.poll();
    jar!.profile.currency = "huf";
    await p.poll();
    expect(p.text("tip-error")).toBe("The currency is now HUF. The amount changed to 2000\u00a0Ft.");
  });
});

describe("a song paid by card with several votes", () => {
  // Stripe always opens with a quantity of 1, and no link can change that.
  const HINT = (n: number) => `On the next page, set the quantity to ${n}.`;
  const at = async (votes: number) => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1", votes);
    p.byCard();
    return p;
  };
  const says = (p: Awaited<ReturnType<typeof openPage>>) => [p.text("req-continue"), p.text("req-quantity")];

  it("the button names no sum, and the quantity stands right above it and follows the votes", async () => {
    const p = await at(3);
    expect(says(p)).toEqual(["Pay with card →", HINT(3)]);
    expect(p.id("req-quantity").nextElementSibling).toBe(p.id("req-continue"));
    p.click(p.id("r-minus"));
    expect(says(p)).toEqual(["Pay with card →", HINT(2)]);
    await p.poll();
    expect(says(p)).toEqual(["Pay with card →", HINT(2)]);
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/song1"]);
    expect(says(p)).toEqual(["Pay with card →", HINT(2)]);
  });

  it("with one vote the button names the sum, and nothing mentions the quantity", async () => {
    const p = await at(1);
    expect(says(p)).toEqual(["Pay 5\u00a0€ with card →", null]);
    p.click(p.id("r-plus"));
    p.click(p.id("r-minus"));
    expect(says(p)).toEqual(["Pay 5\u00a0€ with card →", null]);
    expect(p.id("s-votes").textContent).not.toMatch(/quantity/i);
  });

  it("another payment method, and another song, need no quantity", async () => {
    const p = await at(2);
    p.click(p.reqMethod("revolut"));
    expect(says(p)).toEqual(["Continue with Revolut →", null]);
    p.byCard();
    expect(p.text("req-quantity")).toBe(HINT(2));
    p.click(p.id("tab-requests"));
    p.chooseSong("s2");
    expect(says(p)).toEqual(["Continue with Revolut →", null]);
  });
});

describe("the votes", () => {
  beforeEach(() => {
    jar!.profile.currency = "huf";
    jar!.requestsConfig!.songs = [
      { id: "s1", title: "Wonderwall", priceMinor: 5_000_000, stripeUrl: "https://buy.stripe.com/xyz789" },
      { id: "s2", title: "Hallelujah", priceMinor: 60_000_000 },
    ];
  });

  it("say how many are possible when they add up to more than the largest tip", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s2", 2);
    await p.pay("req-continue");
    expect(p.text("req-error")).toBe("You can send at most 1\u00a0000\u00a0000\u00a0Ft at once. Please choose 1 vote.");
    p.chooseSong("s1", 21);
    expect(p.text("req-error")).toBeNull();
    await p.pay("req-continue");
    expect(p.text("req-error")).toBe("You can send at most 1\u00a0000\u00a0000\u00a0Ft at once. Please choose 20 votes or fewer.");
    await p.poll();
    expect(p.text("req-error")).toContain("20 votes or fewer"); // a question to the server does not clear it
    // Card payments never reach our server: the fan sets the quantity at Stripe.
    p.byCard();
    await p.pay("req-continue");
    expect(p.went).toEqual(["same tab: https://buy.stripe.com/xyz789"]);
    p.click(p.reqMethod("revolut"));
    p.click(p.id("r-minus"));
    await p.pay("req-continue");
    expect(p.text("f-title")).toBe("Wonderwall · 20 votes · 1\u00a0000\u00a0000\u00a0Ft");
  });

  it("go back to the choice when a new price makes them too many", async () => {
    const p = await openPage();
    p.click(p.id("tab-requests"));
    p.chooseSong("s1", 20);
    await p.pay("req-continue");
    reprice(6_000_000);
    await p.submit();
    expect(p.step()).toBe("s-votes");
    expect(p.text("req-error")).toBe("One vote is now 60\u00a0000\u00a0Ft. Check the total before you continue.");
    await p.pay("req-continue");
    expect(p.text("req-error")).toContain("Please choose 16 votes or fewer.");
  });
});

describe("the tap on the card button", () => {
  beforeEach(plain);

  it("opens a new tab on a computer, cut off from the tip page", async () => {
    const p = await openPage({ desktop: true });
    await p.pay("tip-cta");
    expect(p.went).toEqual([`new tab: ${LINK}?prefilled_amount=500`]);
    expect(p.world.tabs[0]!.opener).toBeNull();
  });

  it("uses the same tab when the browser blocks the new one", async () => {
    const p = await openPage({ desktop: true, blockTabs: true });
    await p.pay("tip-cta");
    expect(p.went).toEqual([`same tab: ${LINK}?prefilled_amount=500`]);
  });

  it("goes on with the link it has when the server cannot be reached or stays silent", async () => {
    const p = await openPage();
    p.world.network = "down";
    await p.pay("tip-cta");
    expect(p.went).toHaveLength(1);
    p.world.network = "silent";
    await p.pay("tip-cta");
    expect(p.went).toHaveLength(1);
    expect((p.id("tip-cta") as HTMLButtonElement).disabled).toBe(true);
    p.world.timers.at(-1)!();
    expect(p.went).toHaveLength(2);
    expect((p.id("tip-cta") as HTMLButtonElement).disabled).toBe(false);
    expect(p.text("tip-cta")).toBe("Pay 5\u00a0€ with card →");
  });

  it("an error in the page's own update is reported and is not a lost connection", async () => {
    const p = await openPage();
    p.world.garble = true;
    await p.pay("tip-cta");
    expect(p.world.errors).toHaveLength(1);
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toBe("This page could not load the latest prices. Please reload it.");
    expect((p.id("tip-cta") as HTMLButtonElement).disabled).toBe(false);
  });

  it("stops when the page itself is gone", async () => {
    const p = await openPage();
    jar = undefined;
    await p.pay("tip-cta");
    expect(p.went).toEqual([]);
    expect(p.text("tip-error")).toBe("This tip page is no longer active. Ask the performer for the current QR code.");
  });

  it("does not pay when the fan changes the amount or the method meanwhile", async () => {
    const p = await openPage();
    p.click(p.id("tip-cta"));
    p.type("f-amount", "9");
    await settle();
    expect(p.went).toEqual([]);
    p.click(p.id("tip-cta"));
    p.click(p.method("revolut"));
    await settle();
    expect(p.went).toEqual([]);
    expect(p.text("tip-cta")).toBe("Tip 9\u00a0€ with Revolut →");
  });
});
