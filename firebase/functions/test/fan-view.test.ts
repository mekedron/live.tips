/// "See it as a fan": the page the app carries, run in a real DOM up to the
/// moment a fan would pay.

import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { JSDOM, VirtualConsole } from "jsdom";
import { describe, expect, it, vi } from "vitest";
// @ts-expect-error a plain script
import { buildFanView, FAN_VIEW_FILE } from "../scripts/build-fan-view.mjs";
import { renderTipPage } from "../src/tip-page";

const file = readFileSync(FAN_VIEW_FILE, "utf8");

const songs = {
  enabled: true,
  defaultPriceMinor: 500,
  methods: ["revolut", "stripe"],
  songs: [
    { id: "s1", title: "Midnight Train", artist: "The Midnight Foxes" },
    { id: "s2", title: "Paper Boats", stripeUrl: "#" },
  ],
};
const page = {
  artistName: "The Midnight Foxes",
  message: "",
  currency: "eur",
  methods: ["card", "revolut", "mobilepay", "monzo"],
  cardCurrency: "eur",
  routed: true,
  amounts: null as object | null,
  songs: null as object | null,
};

function open(data: Partial<typeof page> = {}) {
  const said: { step: string; method?: string }[] = [];
  const errors: string[] = [];
  const asked = vi.fn();
  const virtualConsole = new VirtualConsole();
  // jsdom reports here that the page tried to go somewhere.
  virtualConsole.on("jsdomError", (e) => errors.push(e.message));
  const slot = '<script type="application/json" id="data">null</script>';
  expect(file).toContain(slot);
  const html = file.replace(slot, () =>
    slot.replace("null", () => JSON.stringify({ ...page, ...data }).replaceAll("<", "\\u003c")));
  const dom = new JSDOM(html, {
    runScripts: "dangerously",
    virtualConsole,
    beforeParse(window) {
      Object.assign(window, {
        // Every browser has it. jsdom does not.
        TextEncoder,
        LiveTips: { postMessage: (text: string) => said.push(JSON.parse(text)) },
        // The ways out that a browser would have.
        fetch: asked,
        open: asked,
        matchMedia: () => ({ matches: true }),
        scrollTo: () => {},
      });
      window.navigator.sendBeacon = asked;
    },
  });
  const { document } = dom.window;
  const $ = (selector: string) => document.querySelector<HTMLElement>(selector)!;
  const method = (name: string) => $(`[data-method="${name}"]`);
  return { dom, document, $, method, said, errors, asked, text: () => document.body.textContent };
}

/** Longer than the page waits for its server before it opens a card link. */
async function later(run: () => Promise<void> | void) {
  await run();
  await new Promise((done) => setTimeout(done, 4200));
}

function sentNothing(view: ReturnType<typeof open>) {
  expect(view.asked).not.toHaveBeenCalled();
  expect(view.errors).toEqual([]);
  expect(view.dom.window.location.href).toBe("about:blank");
}

describe("the page behind \"See it as a fan\"", () => {
  it("is made from the tip page of today: npm run build:fan-view", async () => {
    expect(await buildFanView()).toBe(file);
  });

  it("may run its two scripts and nothing else", () => {
    const document = new JSDOM(file).window.document;
    const policy = document.querySelector("meta[http-equiv]")!.getAttribute("content")!;
    expect(policy).toContain("default-src 'none'");
    expect(policy).toContain("form-action 'none'");
    expect(policy).toContain("base-uri 'none'");
    expect(policy).not.toMatch(/connect-src|frame-src|https?:|'self'|unsafe-eval|script-src[^;]*unsafe/);
    const own = [...document.querySelectorAll("script:not([type])")].map((s) => s.textContent!);
    expect(own).toHaveLength(1);
    const view = open();
    const scripts = [...own, view.document.querySelector("script")!.textContent!];
    for (const script of scripts) {
      expect(policy).toContain(`'sha256-${createHash("sha256").update(script).digest("base64")}'`);
    }
    expect(policy.match(/'sha256-/g)).toHaveLength(2);
  });

  it("shows what the tip page shows", () => {
    const view = open({ songs });
    const real = new JSDOM(renderTipPage(
      {
        artistName: page.artistName, message: "", currency: "eur",
        methods: { stripeUrl: "https://buy.stripe.com/x", revolutUsername: "a", mobilepayBoxId: "b", monzoUsername: "c" },
      },
      "", songs, { openUntilMs: Date.now() + 1e6, updatedAtMs: 0, currency: "eur", songs: {} },
      { routed: true, url: "https://tip.live.tips/t/x" },
    )).window.document;
    for (const selector of ["h1", ".tabs", ".methods", "#req-method-list", "footer", "#s-details .notice"]) {
      expect(view.$(selector).textContent).toBe(real.querySelector(selector)!.textContent);
    }
    expect(view.document.head.querySelector("style")!.textContent).toBe(real.querySelector("style")!.textContent);
  });

  it("has no address on it", () => {
    const view = open({ songs });
    const markup = view.document.body.cloneNode(true) as HTMLElement;
    markup.querySelector("script")!.remove();
    expect(markup.outerHTML).not.toMatch(/ (href|src|action)=|https?:|nobody|nowhere/);
    expect(view.document.querySelectorAll("iframe, link, script[src]")).toHaveLength(0);
  });

  it("shows the artist's own amounts", () => {
    const view = open({ amounts: { currency: "eur", amounts: [300, 700, 1500] } });
    expect([...view.document.querySelectorAll(".chip")].map((c) => c.textContent)).toEqual([
      "3\u00a0€", "7\u00a0€", "15\u00a0€", "Other",
    ]);
  });

  for (const name of ["revolut", "mobilepay", "monzo"]) {
    it.concurrent(`ends before ${name} opens`, async () => {
      const view = open({ methods: [name] });
      await later(() => {
        view.method(name).click();
        view.$("#tip-cta").click();
        const submit = view.$("#f-submit");
        // As fast as a finger or a keyboard can.
        submit.click();
        submit.click();
        view.dom.window.document.querySelector("form")?.requestSubmit();
      });
      expect(view.said).toEqual([{ step: "end", method: name }]);
      expect(view.text()).toBe("");
      sentNothing(view);
    }, 10_000);
  }

  it.concurrent("ends before Stripe opens", async () => {
    const view = open();
    await later(() => {
      view.method("card").click();
      const pay = view.$("#tip-cta");
      expect(pay.textContent).toBe("Pay 5\u00a0€ with card →");
      pay.click();
      pay.click();
    });
    expect(view.said).toEqual([{ step: "end", method: "card" }]);
    expect(view.text()).toBe("");
    sentNothing(view);
  }, 10_000);

  it.concurrent("shows the songs outside a set, and ends before a request is sent", async () => {
    const view = open({ songs });
    await later(async () => {
      view.$("#tab-requests").click();
      await Promise.resolve();
      expect(view.said).toEqual([{ step: "songs" }]);
      view.$('[data-song="s1"]').click();
      view.$("#req-continue").click();
      view.$("#f-submit").click();
    });
    expect(view.said).toEqual([{ step: "songs" }, { step: "end", method: "revolut" }]);
    sentNothing(view);
  }, 10_000);

  it.concurrent("ends before a song is paid at Stripe", async () => {
    const view = open({ songs });
    await later(() => {
      view.$("#tab-requests").click();
      view.$('[data-song="s2"]').click();
      view.$('[data-reqmethod="stripe"]').click();
      view.$("#req-continue").click();
    });
    expect(view.said).toEqual([{ step: "end", method: "card" }]);
    sentNothing(view);
  }, 10_000);

  it("says when the fan is back at the tip", async () => {
    const view = open({ songs });
    view.$("#tab-requests").click();
    await Promise.resolve();
    view.$("#tab-tip").click();
    await Promise.resolve();
    expect(view.said).toEqual([{ step: "songs" }, { step: "tip" }]);
  });

  it("asks nobody while it is open", async () => {
    const view = open({ songs });
    view.document.dispatchEvent(new view.dom.window.Event("visibilitychange"));
    view.dom.window.dispatchEvent(new view.dom.window.Event("pageshow"));
    sentNothing(view);
    expect(view.dom.window.open("https://example.com")).toBeNull();
    sentNothing(view);
  });

  it("takes a name that looks like code as a name", () => {
    const view = open({ artistName: "</script><script>alert(1)</script>" });
    expect(view.$("h1").textContent).toBe("</script><script>alert(1)</script>");
    expect(view.document.querySelectorAll("script")).toHaveLength(1);
  });
});
