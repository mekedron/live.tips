import { describe, expect, it } from "vitest";
import { createHash } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { runInNewContext } from "node:vm";
import { _inlineScriptForTests, renderDemoPage, renderNotFoundPage, renderTipPage as render, tipPageCsp, type TipPageContext } from "../src/tip-page";
import { usualAmounts } from "../src/validate";
import type { JarProfile, RequestsConfig, RequestsLive } from "../src/types";

const profile: JarProfile = {
  artistName: "Ada <script>",
  message: 'Thanks & "see you"',
  currency: "eur",
  methods: {
    revolutUsername: "mekedron",
    monzoUsername: "daniel",
    stripeUrl: "https://buy.stripe.com/abc123",
  },
};

const PAGE_URL = "https://tip.live.tips/t/abc";

function renderTipPage(
  p: JarProfile,
  siteKey: string,
  config?: RequestsConfig,
  live?: RequestsLive,
  context: TipPageContext = { routed: false, url: PAGE_URL },
): string {
  return render(p, siteKey, config, live, context);
}

// A hostile song library: every fan-visible string tries to break out.
const hostileConfig: RequestsConfig = {
  enabled: true,
  defaultPriceMinor: 300,
  methods: ["stripe", "revolut", "monzo"],
  songs: [
    { id: "s1", title: 'Wonder<script>alert(1)</script>wall', artist: 'The "Oasis" & Co' },
    { id: "s2", title: "Hallelujah", priceMinor: 550, stripeUrl: "https://buy.stripe.com/xyz789" },
    { id: "s3", title: "x'); alert(2); ('" },
  ],
};

function openLive(over: Partial<RequestsLive> = {}): RequestsLive {
  return { openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur", songs: {}, ...over };
}

describe("renderTipPage", () => {
  it("escapes every interpolated value", () => {
    const html = renderTipPage(profile, "sitekey");
    expect(html).toContain("Ada &lt;script&gt;");
    expect(html).toContain("Thanks &amp; &quot;see you&quot;");
    expect(html).not.toContain("Ada <script>");
  });

  it("does not claim that a set is running when the artist has no message", () => {
    const html = renderTipPage({ ...profile, message: "" }, "sitekey");
    expect(html).not.toMatch(/live now/i);
    expect(html).not.toContain('class="hdr-msg"');
  });

  it("keeps the inline script a static constant (CSP hash invariant)", () => {
    const html = renderTipPage(profile, "sitekey");
    expect(html).toContain(`<script>${_inlineScriptForTests}</script>`);
    // No template holes: rendering a hostile profile never changes the script.
    const hostile = renderTipPage({ ...profile, artistName: "x'); alert(1); ('" }, "k");
    expect(hostile).toContain(`<script>${_inlineScriptForTests}</script>`);
    // Nor does a hostile song library riding an open request window.
    const withRequests = renderTipPage(profile, "k", hostileConfig, openLive());
    expect(withRequests).toContain(`<script>${_inlineScriptForTests}</script>`);
  });

  it("lists Card first, then the relay methods, and marks Monzo's GBP on a EUR jar", () => {
    const html = renderTipPage(profile, "sitekey");
    // Card is a UI method (data-method="card") carrying its Stripe link.
    expect(html).toContain('data-method="card"');
    expect(html).toContain('<span class="method-label">Monzo · GBP</span>');
    expect(html).toContain('<span class="method-label">Revolut</span>');
    // Its own currency (EUR) rides no suffix.
    expect(html).toContain('<span class="method-label">Revolut</span>');
    expect(html).not.toContain("Revolut · EUR");
  });

  it("marks each priced method with its currency symbol and placement", () => {
    // EUR trails, GBP leads — the script formats amounts from these fields.
    const eur = renderTipPage(profile, "sitekey");
    expect(eur).toContain(escapeAttr('"sym":"€"'));
    expect(eur).toContain(escapeAttr('"symLeads":false'));
    const gbp = renderTipPage({ ...profile, currency: "gbp" }, "sitekey");
    expect(gbp).toContain(escapeAttr('"sym":"£"'));
    expect(gbp).toContain(escapeAttr('"symLeads":true'));
  });

  it("emits the CSP with the real script hash", () => {
    const csp = tipPageCsp();
    expect(csp).toContain("default-src 'none'");
    expect(csp).toMatch(/script-src 'sha256-[A-Za-z0-9+/=]+' https:\/\/challenges\.cloudflare\.com/);
  });

  it("renders the anti-enumeration 404 page", () => {
    expect(renderNotFoundPage()).toContain("This tip jar isn't active");
  });
});

/** Runs the page's own script over just enough of a DOM for the amount step. */
function openPage(html: string) {
  type El = Record<string, any>;
  const opened: string[] = [];
  const element = (attrs: Record<string, string> = {}): El => {
    const on: Record<string, () => void> = {};
    const el: El = {
      attrs, children: [] as El[], style: {}, value: "", placeholder: "", _text: "",
      classList: { add() {}, remove() {}, toggle() {} },
      getAttribute: (k: string) => attrs[k] ?? null,
      setAttribute() {}, removeAttribute() {}, focus() {}, blur() {},
      appendChild(c: El) { el.children.push(c); },
      addEventListener(name: string, fn: () => void) { on[name] = fn; },
      querySelector: () => null, querySelectorAll: () => [],
      click: () => on["click"]?.(), input: () => on["input"]?.(),
    };
    Object.defineProperty(el, "textContent", {
      get: () => el._text,
      set: (t: string) => { el._text = t; el.children = []; },
    });
    return el;
  };
  const unescape = (t: string) => t.replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, "&");
  const ids: Record<string, El> = {};
  for (const name of ["progress", "prog-segs", "prog-back", "f-amount", "f-chips", "f-sym-pre", "f-sym-post",
    "tip-cta", "tip-error", "method-list", "s-tip"]) ids[name] = element();
  ids["f-amount"]!.placeholder = /id="f-amount"[^>]*placeholder="([^"]*)"/.exec(html)![1]!;
  const methods = [...html.matchAll(/data-method="(\w+)" data-label="([^"]*)"/g)]
    .map((m) => element({ "data-method": m[1]!, "data-label": m[2]! }));
  ids["method-list"]!.querySelectorAll = () => methods;
  ids["method-list"]!.querySelector = () => methods[0] ?? null;
  const main = element({ "data-methods": unescape(/data-methods="([^"]*)"/.exec(html)![1]!) });
  runInNewContext(_inlineScriptForTests, {
    document: {
      querySelector: () => main, getElementById: (x: string) => ids[x] ?? null,
      createElement: () => element(), addEventListener() {},
    },
    window: {
      matchMedia: () => ({ matches: true }), scrollTo() {}, addEventListener() {},
      open: (url: string) => { opened.push(url); return {}; },
    },
    location: { pathname: "/t/abc" }, setTimeout() {}, clearTimeout() {},
    // Without an answer the page pays with the link it has. What it does with
    // one is in tip-page-open.test.ts.
    fetch: () => Promise.reject(new Error("offline")),
  });
  const buttons = () => ids["f-chips"]!.children;
  return {
    placeholder: /id="f-amount"[^>]*placeholder="([^"]*)"/.exec(html)![1]!,
    amount: ids["f-amount"]!,
    cta: ids["tip-cta"]!,
    error: ids["tip-error"]!,
    opened,
    pay: async () => { ids["tip-cta"]!.click(); await new Promise((done) => setImmediate(done)); },
    chips: () => buttons().map((b: El) => b.textContent as string),
    tap: (label: string) => buttons().find((b: El) => b.textContent === label)!.click(),
    choose: (method: string) => methods.find((m) => m.attrs["data-method"] === method)!.click(),
  };
}

describe("the suggested amounts", () => {
  const all: JarProfile = {
    ...profile,
    methods: { ...profile.methods, mobilepayBoxId: "0a1b2c3d-0000-4000-8000-000000000000" },
  };
  const page = (p: JarProfile, suggestedAmounts?: TipPageContext["suggestedAmounts"]) =>
    openPage(renderTipPage(p, "k", undefined, undefined, { routed: false, url: PAGE_URL, suggestedAmounts }));

  it("stay the usual ones for an artist who chose nothing", () => {
    for (const none of [undefined, null]) {
      const eur = page(all, none);
      expect(eur.chips()).toEqual(["2\u00a0€", "5\u00a0€", "10\u00a0€", "Other"]);
      expect([eur.placeholder, eur.amount.value]).toEqual(["5", "5"]);
      const jpy = page({ ...all, currency: "jpy" }, none);
      expect(jpy.chips()).toEqual(["¥500", "¥1000", "¥2000", "Other"]);
      expect([jpy.placeholder, jpy.amount.value]).toEqual(["1000", "1000"]);
    }
  });

  // The same table is in app/test/suggested_amounts_test.dart: the app must
  // show what fans see.
  it.each([
    ["eur", [200, 500, 1000]],
    ["usd", [200, 500, 1000]],
    ["gbp", [200, 500, 1000]],
    ["cad", [200, 500, 1000]],
    ["aud", [200, 500, 1000]],
    ["nzd", [200, 500, 1000]],
    ["chf", [200, 500, 1000]],
    ["sgd", [200, 500, 1000]],
    ["pln", [800, 2000, 4000]],
    ["ron", [800, 2000, 4000]],
    ["brl", [800, 2000, 4000]],
    ["myr", [800, 2000, 4000]],
    ["aed", [800, 2000, 4000]],
    ["ils", [800, 2000, 4000]],
    ["sek", [2000, 5000, 10000]],
    ["nok", [2000, 5000, 10000]],
    ["dkk", [2000, 5000, 10000]],
    ["hkd", [2000, 5000, 10000]],
    ["czk", [4000, 10000, 20000]],
    ["mxn", [4000, 10000, 20000]],
    ["thb", [4000, 10000, 20000]],
    ["inr", [20000, 50000, 100000]],
    ["huf", [80000, 200000, 400000]],
    ["jpy", [500, 1000, 2000]],
  ])("the usual ones fit the currency: %s", (currency, amounts) => {
    expect(usualAmounts(currency)).toEqual(amounts);
  });

  it("in forint are not 2, 5 and 10, unless the artist chose them", () => {
    const huf = { ...all, currency: "huf" };
    for (const none of [undefined, null, { currency: "eur", amounts: [300, 700, 1500] }]) {
      const p = page(huf, none);
      expect(p.chips().map((c) => c.replace(/\D/g, ""))).toEqual(["800", "2000", "4000", ""]);
      expect([p.placeholder, p.amount.value]).toEqual(["2000", "2000"]);
    }
    const own = page(huf, { currency: "huf", amounts: [200, 500, 1000] });
    expect(own.chips().map((c) => c.replace(/\D/g, ""))).toEqual(["2", "5", "10", ""]);
  });

  it("show the artist's own, cents included, on the button, in the field and as its hint", () => {
    const p = page(all, { currency: "eur", amounts: [150, 250, 2000] });
    expect(p.chips()).toEqual(["1.50\u00a0€", "2.50\u00a0€", "20\u00a0€", "Other"]);
    expect([p.placeholder, p.amount.value]).toEqual(["2.50", "2.50"]);
    p.choose("revolut");
    p.tap("1.50\u00a0€");
    expect(p.amount.value).toBe("1.50");
    expect(p.cta.textContent).toBe("Tip 1.50\u00a0€ with Revolut →");
  });

  it("only for the methods that collect in their currency", () => {
    const p = page(all, { currency: "eur", amounts: [150, 250, 2000] });
    p.choose("mobilepay");
    expect(p.chips()).toEqual(["1.50\u00a0€", "2.50\u00a0€", "20\u00a0€", "Other"]);
    p.choose("monzo");
    expect(p.chips()).toEqual(["£2", "£5", "£10", "Other"]);
    p.tap("Other");
    expect([p.amount.value, p.amount.placeholder]).toEqual(["", "5"]);
  });

  it("go back to the usual ones when the artist changes the currency, for every method", () => {
    const p = page({ ...all, currency: "jpy" }, { currency: "eur", amounts: [150, 250, 2000] });
    expect(p.chips()).toEqual(["¥500", "¥1000", "¥2000", "Other"]);
    p.choose("mobilepay");
    expect(p.chips()).toEqual(["2\u00a0€", "5\u00a0€", "10\u00a0€", "Other"]);
  });

  it.each([
    ["eur", "10001", "Please enter an amount from 1\u00a0€ to 10\u00a0000\u00a0€."],
    ["huf", "1000001", "Please enter an amount from 1\u00a0Ft to 1\u00a0000\u00a0000\u00a0Ft."],
    ["thb", "200001", "Please enter an amount from 1\u00a0THB to 200\u00a0000\u00a0THB."],
    ["jpy", "1000001", "Please enter an amount from ¥1 to ¥1\u00a0000\u00a0000."],
  ])("name the smallest and the largest one to a fan who typed another: %s", (currency, tooMuch, text) => {
    for (const typed of [tooMuch, "0", "", " "]) {
      const p = page({ ...all, currency });
      p.choose("revolut");
      p.amount.value = typed;
      p.cta.click();
      expect(p.error.textContent, typed).toBe(text);
    }
    // MobilePay takes euros on every page.
    const p = page({ ...all, currency });
    p.choose("mobilepay");
    p.amount.value = "10001";
    p.cta.click();
    expect(p.error.textContent).toBe("Please enter an amount from 1\u00a0€ to 10\u00a0000\u00a0€.");
  });

  // The app reads an amount the same way (`suggested_amounts.dart`, `parse`).
  const UNREADABLE = "Please type a plain number, without a comma or a dot for thousands, like 2000.";
  it.each([
    ["huf", "19000", "19\u00a0000\u00a0Ft"],
    ["huf", "19 000", "19\u00a0000\u00a0Ft"],
    ["huf", " 19\u00a0000 ", "19\u00a0000\u00a0Ft"],
    ["huf", "19\u202f000", "19\u00a0000\u00a0Ft"],
    ["huf", "19\u2009000", "19\u00a0000\u00a0Ft"],
    ["huf", "1 000 000", "1\u00a0000\u00a0000\u00a0Ft"],
    ["huf", "19,000", null],
    ["huf", "19.000", null],
    ["jpy", "19 000", "¥19\u00a0000"],
    ["jpy", "19\u202f000", "¥19\u00a0000"],
    ["jpy", "9999", "¥9999"],
    ["jpy", "19,000", null],
    ["jpy", "12.5", null],
    ["eur", "12,50", "12.50\u00a0€"],
    ["eur", "12.50", "12.50\u00a0€"],
    ["eur", "12.5", "12.50\u00a0€"],
    ["eur", "1 234,50", "1234.50\u00a0€"],
    ["eur", "10 000", "10\u00a0000\u00a0€"],
    ["eur", "1,234.50", null],
    ["eur", "1,000", null],
    ["eur", "1.000", null],
    ["eur", "12,", null],
    ["eur", "5\u00a0€", null],
    ["eur", "1e3", null],
    ["eur", "-5", null],
    ["eur", "abc", null],
  ])("are read as people write them, or not at all: %s %j", (currency, typed, read) => {
    const p = page({ ...all, currency });
    p.choose("revolut");
    p.amount.value = typed;
    p.amount.input();
    expect(p.cta.textContent).toBe(read ? `Tip ${read} with Revolut →` : "Tip with Revolut →");
    if (read) return;
    p.cta.click();
    // Yen have no cents, so there "12.5" is refused as well.
    expect(p.error.textContent).toBe(currency === "jpy" ? UNREADABLE.replace(" for thousands", "") : UNREADABLE);
  });

  describe("on the card button", () => {
    const URL = "https://buy.stripe.com/abc123";
    const card = (currency: string, amounts: number[], stripeLink?: TipPageContext["stripeLink"]) =>
      openPage(renderTipPage({ ...all, currency }, "k", undefined, undefined, {
        routed: false, url: PAGE_URL, suggestedAmounts: { currency, amounts }, stripeLink,
      }));

    it("go to Stripe, which asked for them again before", async () => {
      const p = card("eur", [150, 250, 2000], { url: URL, currency: "eur" });
      expect(p.cta.textContent).toBe("Pay 2.50\u00a0€ with card →");
      await p.pay();
      p.tap("Other");
      expect(p.cta.textContent).toBe("Pay with card →");
      await p.pay();
      expect(p.opened).toEqual([`${URL}?prefilled_amount=250`, URL]);
    });

    it("stay away from a link that may take another currency", async () => {
      const cases: Record<string, TipPageContext["stripeLink"]> = {
        "a new link in another currency": { url: URL, currency: "eur" },
        "an old app has put another link there": { url: "https://buy.stripe.com/before", currency: "sek" },
        "a page that no new app has saved yet": undefined,
      };
      for (const [what, stripeLink] of Object.entries(cases)) {
        const p = card("sek", [2000, 5000, 10_000], stripeLink);
        expect(p.cta.textContent, what).toBe("Pay with card →");
        await p.pay();
        expect(p.opened, what).toEqual([URL]);
        p.choose("revolut");
        expect(p.cta.textContent, what).toBe("Tip 50\u00a0kr with Revolut →");
      }
    });

    it("are not promised below what Stripe accepts", async () => {
      const p = card("czk", [500, 1700, 1800], { url: URL, currency: "czk" });
      p.tap("5\u00a0Kč");
      await p.pay();
      p.tap("17\u00a0Kč");
      expect(p.cta.textContent).toBe("Pay with card →");
      p.tap("18\u00a0Kč");
      expect(p.cta.textContent).toBe("Pay 18\u00a0Kč with card →");
      await p.pay();
      expect(p.opened).toEqual([URL, `${URL}?prefilled_amount=1800`]);
    });

    // Above these Stripe leaves its field empty: 90,000 kr, 30,000 ₪ and, in
    // forint, just under 1,000,000.
    it.each([
      ["eur", "9000", "9000\u00a0€", "9001"],
      ["sek", "80000", "80\u00a0000\u00a0kr", "80001"],
      ["ils", "20000", "₪20\u00a0000", "20001"],
      ["huf", "900000", "900\u00a0000\u00a0Ft", "900001"],
      ["jpy", "900000", "¥900\u00a0000", "900001"],
    ])("are not promised where Stripe may drop them: %s", async (currency, most, shown, more) => {
      const p = card(currency, [2000, 5000, 10_000], { url: URL, currency });
      for (const typed of [most, more]) {
        p.amount.value = typed;
        p.amount.input();
        expect(p.cta.textContent).toBe(typed === most ? `Pay ${shown} with card →` : "Pay with card →");
        await p.pay();
      }
      const minor = Number(most) * (currency === "jpy" ? 1 : 100);
      expect(p.opened).toEqual([`${URL}?prefilled_amount=${minor}`, URL]);
    });

    it("stop a fan whose amount cannot be read, but not one who left it empty", async () => {
      const p = card("huf", [80_000, 200_000, 400_000], { url: URL, currency: "huf" });
      p.amount.value = "19,000";
      p.amount.input();
      await p.pay();
      expect(p.opened).toEqual([]);
      expect(p.error.textContent).toBe(UNREADABLE);
      p.amount.value = "";
      await p.pay();
      expect(p.opened).toEqual([URL]);
    });

    it("are not promised in a currency whose minimum is not known", () => {
      expect(card("isk", [50_000, 60_000, 70_000], { url: URL, currency: "isk" }).cta.textContent)
        .toBe("Pay with card →");
    });
  });
});

describe("a page with cards alone", () => {
  const LINK = "https://buy.stripe.com/abc123";
  const cards: JarProfile = { ...profile, methods: { stripeUrl: LINK } };
  const html = (over: Partial<TipPageContext> = {}) =>
    renderTipPage(cards, "k", undefined, undefined, { routed: true, url: PAGE_URL, ...over });

  it("offers the artist's amounts and hands the chosen one to Stripe", async () => {
    const p = openPage(html({
      suggestedAmounts: { currency: "eur", amounts: [200, 700, 1500] }, stripeLink: { url: LINK, currency: "eur" },
    }));
    expect(p.chips()).toEqual(["2\u00a0€", "7\u00a0€", "15\u00a0€", "Other"]);
    p.tap("15\u00a0€");
    expect(p.cta.textContent).toBe("Pay 15\u00a0€ with card →");
    await p.pay();
    expect(p.opened).toEqual([`${LINK}?prefilled_amount=1500`]);
  });

  it("offers the usual amounts to an artist who chose none, and names none for a link of unknown currency", async () => {
    const p = openPage(html());
    expect(p.chips()).toEqual(["2\u00a0€", "5\u00a0€", "10\u00a0€", "Other"]);
    expect(p.cta.textContent).toBe("Pay with card →");
    await p.pay();
    expect(p.opened).toEqual([LINK]);
  });

  it("asks for no name and loads nothing from Cloudflare", () => {
    expect(html()).not.toContain('id="s-details"');
    expect(html()).not.toContain('src="https://challenges.cloudflare.com');
  });
});

describe("a page without any payment method", () => {
  // The songs still have their card links: the artist disconnected Stripe.
  const html = renderTipPage({ ...profile, methods: {} }, "k", hostileConfig, openLive()).split("<script>")[0]!;

  it("is one line, without amounts, buttons, songs or a word about what happens to a tip", () => {
    expect(html).toContain(">You can't tip here right now.</p>");
    for (const gone of ['id="f-amount"', 'id="tip-cta"', 'class="tabs"', 'id="requests"', "data-requests", "Your tip ", "optional"]) {
      expect(html, gone).not.toContain(gone);
    }
    for (const kept of ["Ada &lt;script&gt;", ">Privacy</a>", ">Terms</a>", ">Report this page</a>"]) {
      expect(html, kept).toContain(kept);
    }
  });

  it("is not what a page with a method says", () => {
    for (const methods of [{ stripeUrl: "https://buy.stripe.com/abc123" }, { revolutUsername: "ada" }]) {
      expect(renderTipPage({ ...profile, methods }, "k")).not.toContain("You can't tip here");
    }
  });
});

describe("the tab icon", () => {
  const LINK = '<link rel="icon" type="image/png" sizes="96x96" href="/favicon.png">';
  const HOSTING = fileURLToPath(new URL("../../hosting-public/", import.meta.url));

  it("is named in the head of every page of tip.live.tips", () => {
    const pages = {
      tip: renderTipPage(profile, "sitekey"),
      notFound: renderNotFoundPage(),
      demo: renderDemoPage(),
      ...Object.fromEntries(
        ["index.html", "link.html", "signin.html"].map((f) => [f, readFileSync(HOSTING + f, "utf8")]),
      ),
    };
    for (const [name, page] of Object.entries(pages)) {
      expect(page.split("</head>")[0], name).toContain(LINK);
    }
  });

  it("is a file on the same address, which the CSP allows", () => {
    expect(existsSync(`${HOSTING}favicon.png`)).toBe(true);
    expect(tipPageCsp()).toContain("img-src 'self'");
  });
});

describe("what the page tells a fan about their data", () => {
  const footerOf = (html: string) =>
    html.slice(html.indexOf("<footer>"), html.indexOf("</footer>")).replace(/\s+/g, " ");
  const routed = { routed: true, url: PAGE_URL };

  it("an unrouted jar: an hour in the queue, then deleted, and no word of a history on our side", () => {
    const footer = footerOf(renderTipPage(profile, "k"));
    expect(footer).toContain("for about an hour and is then deleted");
    expect(footer).not.toContain("24 months");
    expect(footer).not.toContain("tip history");
  });

  it("a routed jar: kept in the history, name and message gone after 24 months, no promise of deletion", () => {
    const footer = footerOf(renderTipPage(profile, "k", undefined, undefined, routed));
    expect(footer).toContain("kept in the performer's tip history");
    expect(footer).toContain("removed from it after 24 months");
    expect(footer).not.toContain("hour");
  });

  it("no page claims that live.tips keeps no history", () => {
    for (const context of [routed, undefined]) {
      expect(renderTipPage(profile, "k", undefined, undefined, context)).not.toContain("keeps no tip history");
    }
  });

  it("a page with cards alone says nothing of a tip that waits with us, connected or not", () => {
    const cards = { ...profile, methods: { stripeUrl: "https://buy.stripe.com/abc123" } };
    for (const context of [undefined, routed]) {
      const footer = footerOf(renderTipPage(cards, "k", undefined, undefined, context));
      expect(footer).not.toContain("hour");
      expect(footer).toContain("optional and may be shown on screen in front of the audience");
      expect(footer).toContain("Card payments are handled by Stripe");
    }
  });

  it("the footer alone is enough for a fan who pays by card", () => {
    const footer = footerOf(renderTipPage(profile, "k"));
    expect(footer).toContain("optional and may be shown on screen in front of the audience");
    expect(footer).toContain("Card payments are handled by Stripe");
    const noCard = { ...profile, methods: { revolutUsername: "mekedron" } };
    expect(footerOf(renderTipPage(noCard, "k"))).not.toContain("Stripe");
  });

  it("the form says it right before the submit button, and its links keep the typed text", () => {
    const html = renderTipPage(profile, "k", hostileConfig, openLive());
    const form = html.slice(html.indexOf('<form id="s-details"'), html.indexOf("</form>"));
    const notice = form.indexOf('class="notice"');
    expect(notice).toBeGreaterThan(form.indexOf('id="f-message"'));
    expect(notice).toBeLessThan(form.indexOf('id="f-submit"'));
    expect(form).toContain("Name and message are optional");
    expect(form).toContain("Please don't include anything sensitive");
    expect(form).toContain('<a href="https://live.tips/privacy/" target="_blank"');
    expect(form).toContain('<a href="https://live.tips/terms/" target="_blank"');
  });

  it("the report link carries the page address, encoded for the mail and for the attribute", () => {
    const url = 'https://tip.live.tips/t/a&b?"><script>';
    const html = renderTipPage(profile, "k", undefined, undefined, { routed: false, url });
    const href = /href="(mailto:[^"]+)"/.exec(html)![1]!.replaceAll("&amp;", "&");
    const mail = new URL(href);
    expect(mail.pathname).toBe("contact@live.tips");
    expect(mail.searchParams.get("subject")).toBe("Report a tip page");
    expect(mail.searchParams.get("body")).toContain(url);
    expect(href).not.toMatch(/[ \n<>]/);
  });

  it("the demo page links the same documents", () => {
    expect(renderDemoPage()).toContain('href="https://live.tips/privacy/"');
    expect(renderDemoPage()).toContain('href="https://live.tips/terms/"');
  });

  it("the script that ships is the one the CSP allows, routed or not", () => {
    const html = renderTipPage(profile, "k", hostileConfig, openLive(), routed);
    const script = /<script>([\s\S]*?)<\/script>/.exec(html)![1]!;
    expect(tipPageCsp()).toContain(createHash("sha256").update(script, "utf8").digest("base64"));
  });
});

describe("renderTipPage: song requests", () => {
  it("renders the section only when the config is enabled AND the window is open", () => {
    const closed = openLive({ openUntilMs: Date.now() - 1 });
    const combos: [RequestsConfig | undefined, RequestsLive | undefined, boolean][] = [
      [hostileConfig, openLive(), true], // enabled + open
      [hostileConfig, closed, false], // enabled + lapsed
      [{ ...hostileConfig, enabled: false }, openLive(), false], // disabled + open
      [undefined, undefined, false], // never configured
    ];
    for (const [config, live, expected] of combos) {
      const html = renderTipPage(profile, "sitekey", config, live);
      expect(html.includes('id="s-songs"')).toBe(expected);
      expect(html.includes("data-requests=")).toBe(expected);
      expect(html.includes('id="tab-requests"')).toBe(expected);
    }
  });

  it("is byte-identical to the plain page when the config is disabled", () => {
    const plain = renderTipPage(profile, "sitekey");
    const disabled = renderTipPage(profile, "sitekey", { ...hostileConfig, enabled: false }, openLive());
    expect(disabled).toBe(plain);
    const noLive = renderTipPage(profile, "sitekey", hostileConfig, undefined);
    expect(noLive).toBe(plain);
  });

  it("escapes hostile song titles and artists", () => {
    const html = renderTipPage(profile, "sitekey", hostileConfig, openLive());
    expect(html).toContain("Wonder&lt;script&gt;alert(1)&lt;/script&gt;wall");
    expect(html).toContain("The &quot;Oasis&quot; &amp; Co");
    expect(html).not.toContain("<script>alert(1)");
  });

  it("prices each card with the currency symbol: per-song override or the default", () => {
    const html = renderTipPage(profile, "sitekey", hostileConfig, openLive());
    expect(html).toContain("Request · 3\u00a0€"); // default 300 minor
    expect(html).toContain("Request · 5.50\u00a0€"); // s2's 550 override
  });

  it("offers no Monzo request button on a EUR jar, even when the config lists it", () => {
    // Monzo collects GBP; requests are priced in the jar's EUR — excluded,
    // exactly as the POST would refuse it. Revolut converts, so it stays.
    const html = renderTipPage(profile, "sitekey", hostileConfig, openLive());
    expect(html).toContain('data-reqmethod="revolut"');
    expect(html).not.toContain('data-reqmethod="monzo"');
    expect(html).not.toContain('data-reqmethod="mobilepay"'); // not configured on the jar at all
    // The escaped data-requests JSON carries the same filtered list.
    const rows = /data-requests="[^"]*&quot;rows&quot;:(\[.*?\])/.exec(html)![1]!.replace(/&quot;/g, '"');
    expect((JSON.parse(rows) as { key: string }[]).map((r) => r.key)).toEqual(["revolut", "stripe"]);
  });

  it("labels a song's action Boost once it has fans, Request while it has none, and hides it once done", () => {
    const live = openLive({
      songs: {
        s1: { t: 900, c: 3, s: "q" }, // has fans -> Boost
        // s2 unrequested -> "Request · <price>"
        s3: { t: 300, c: 1, s: "k" }, // done -> no action shown
      },
    });
    const html = renderTipPage(profile, "sitekey", hostileConfig, live);
    expect(html).toContain('<span class="song-action boost">Boost</span>');
    // s2 carries its own 550-minor override, not the 300-minor default.
    expect(html).toContain('<span class="song-action">Request · 5.50\u00a0€</span>');
    expect(html).toContain('<span class="song-action" hidden></span>');
  });

  it("ranks songs by standing, played/skipped last, ties broken by the artist's configured order", () => {
    const live = openLive({
      songs: {
        s1: { t: 300, c: 1, s: "q" },
        s2: { t: 900, c: 3, s: "q" },
      },
    });
    const html = renderTipPage(profile, "sitekey", hostileConfig, live);
    // s2 outranks s1 (more support) despite s1 being configured first; s3
    // (no votes) sorts after both, ranked entries carry a numeric badge.
    const s2At = html.indexOf('data-song="s2"');
    const s1At = html.indexOf('data-song="s1"');
    const s3At = html.indexOf('data-song="s3"');
    expect(s2At).toBeGreaterThan(-1);
    expect(s2At).toBeLessThan(s1At);
    expect(s1At).toBeLessThan(s3At);
    expect(html).toContain('<span class="song-rank" aria-hidden="true">1</span>');
    expect(html).toContain('<span class="song-rank" aria-hidden="true">2</span>');
  });

  it("offers the Stripe request radio only when a song carries a payment link", () => {
    // The inline script mentions [data-reqmethod="stripe"] in a selector, so
    // assert on the rendered BUTTON markup, not the bare attribute.
    const stripeRadio = 'class="method" data-reqmethod="stripe"';
    const withStripe = renderTipPage(profile, "sitekey", hostileConfig, openLive());
    expect(withStripe).toContain(stripeRadio);
    expect(withStripe).toContain(escapeAttr("https://buy.stripe.com/xyz789")); // in data-requests

    // Same songs, but "stripe" is not an accepted request method: no radio,
    // and the per-song link never even reaches the page data.
    const noStripeMethod = renderTipPage(
      profile,
      "sitekey",
      { ...hostileConfig, methods: ["revolut"] },
      openLive(),
    );
    expect(noStripeMethod).not.toContain(stripeRadio);
    expect(noStripeMethod).not.toContain("xyz789");

    const noSongLinks = renderTipPage(
      profile,
      "sitekey",
      { ...hostileConfig, songs: [{ id: "s1", title: "Wonderwall" }] },
      openLive(),
    );
    expect(noSongLinks).not.toContain(stripeRadio);
  });

  it("puts spaces into a long amount, as the script does", () => {
    const live = openLive({ currency: "huf", songs: { s1: { t: 123_456_700, c: 3, s: "q" } } });
    expect(renderTipPage({ ...profile, currency: "huf" }, "sitekey", hostileConfig, live))
      .toContain("1\u00a0234\u00a0567\u00a0Ft · 3 fans");
  });

  it("shows the live standing with the symbol, and mutes played/skipped songs under a badge", () => {
    const live = openLive({
      songs: {
        s1: { t: 900, c: 3, s: "q" },
        s2: { t: 550, c: 1, s: "p" },
        s3: { t: 300, c: 1, s: "k" },
      },
    });
    const html = renderTipPage(profile, "sitekey", hostileConfig, live);
    expect(html).toContain('<span class="song-standing">9\u00a0€ · 3 fans</span>');
    // Once a song is done, its standing is hidden — the badge takes over.
    expect(html).toContain('<span class="song-standing" hidden></span>');
    expect(html).toContain('<span class="song-badge">Played</span>');
    expect(html).toContain('<span class="song-badge">Skipped</span>');
    // Queued songs are neither badged nor muted.
    expect(html).toContain('class="song" data-song="s1"');
    expect(html).toContain('class="song done" data-song="s2"');
    expect(html).toContain('class="song done" data-song="s3"');
  });

  it("disables played/skipped songs so they cannot be donated to", () => {
    const live = openLive({
      songs: {
        s1: { t: 900, c: 3, s: "q" }, // active -> clickable
        s2: { t: 550, c: 1, s: "p" }, // played -> disabled
        s3: { t: 300, c: 1, s: "k" }, // skipped -> disabled
      },
    });
    const html = renderTipPage(profile, "sitekey", hostileConfig, live);
    expect(html).toContain('class="song done" data-song="s2" disabled>');
    expect(html).toContain('class="song done" data-song="s3" disabled>');
    // An active song stays enabled (no disabled attribute on its button tag).
    expect(html).toContain('class="song" data-song="s1">');
  });
});

/** What a string looks like once it rides an escaped data-* attribute. */
function escapeAttr(text: string): string {
  return text.replace(/&/g, "&amp;").replace(/"/g, "&quot;");
}
