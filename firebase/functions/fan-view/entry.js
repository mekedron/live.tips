// "See it as a fan" in the app: the real tip page of src/tip-page.ts, filled
// with what the app knows about it, in a frame that cannot send or pay.
// scripts/build-fan-view.mjs makes one file of it for the app.
//
// Nothing leaves this page, on four grounds:
// 1. the app never hands over an address to pay at, and the ones made here are
//    blanked before the page's script sees them;
// 2. the page's own ways out, fetch() and window.open(), are replaced here;
// 3. the policy in the head allows no connection, no form target and no script
//    but these two;
// 4. the frame around it (app/lib/features/fan_view) opens no window. In the
//    iPhone and Android apps it goes to no other page either. A browser would
//    let a script move the frame: there only 1. and 3. stand against it, no
//    address to go to and no script but these two.
import { _inlineScriptForTests as pageScript, renderTipPage } from "../src/tip-page";

/** Stands in for every address. The page only asks whether there is one. */
const NOWHERE = "#";
/** A card link has to look like one until the page is built. */
const CARD_LINK = "https://nowhere.invalid/";

function tell(message) {
  const text = JSON.stringify(message);
  if (window.LiveTips) window.LiveTips.postMessage(text);
  else window.parent.postMessage({ liveTipsFanView: text }, "*");
}

/** The page as a fan gets it during a set. */
function pageOf(data) {
  const has = (method) => data.methods.includes(method);
  return renderTipPage(
    {
      artistName: data.artistName,
      message: data.message,
      currency: data.currency,
      methods: {
        ...(has("card") ? { stripeUrl: CARD_LINK } : {}),
        ...(has("revolut") ? { revolutUsername: "nobody" } : {}),
        ...(has("mobilepay") ? { mobilepayBoxId: "00000000-0000-0000-0000-000000000000" } : {}),
        ...(has("monzo") ? { monzoUsername: "nobody" } : {}),
      },
    },
    "",
    data.songs ?? undefined,
    // Open here, whatever the server says to fans.
    data.songs ? { openUntilMs: Date.now() + 86_400_000, updatedAtMs: 0, currency: data.currency, songs: {} } : undefined,
    {
      routed: data.routed,
      url: CARD_LINK,
      suggestedAmounts: data.amounts,
      ...(data.cardCurrency ? { stripeLink: { url: CARD_LINK, currency: data.cardCurrency } } : {}),
    },
  );
}

/** The page without a single address, and without what only a server needs. */
function harmless(markup) {
  const page = new DOMParser().parseFromString(markup, "text/html");
  for (const el of page.querySelectorAll("script, noscript, link, meta")) el.remove();
  for (const el of page.querySelectorAll("[href]")) el.removeAttribute("href");

  const main = page.querySelector("main");
  const methods = JSON.parse(main.getAttribute("data-methods"));
  for (const key of Object.keys(methods)) methods[key].href = NOWHERE;
  main.setAttribute("data-methods", JSON.stringify(methods));
  if (main.hasAttribute("data-requests")) {
    const requests = JSON.parse(main.getAttribute("data-requests"));
    for (const song of requests.songs) if (song.stripeUrl) song.stripeUrl = NOWHERE;
    main.setAttribute("data-requests", JSON.stringify(requests));
  }

  // The check for robots needs the internet. Here everybody has passed it.
  const check = page.querySelector(".turnstile-slot");
  if (check) {
    const passed = page.createElement("input");
    passed.type = "hidden";
    passed.name = "cf-turnstile-response";
    passed.value = "passed";
    check.replaceWith(passed);
  }
  return page;
}

let over = false;

/** The last step: a fan would pay with [method] now. */
function end(method) {
  if (over) return;
  over = true;
  // A second tap or a key finds nothing.
  document.body.textContent = "";
  tell({ step: "end", method });
}

/** Whether the page waits to open the card payment: its button is off then. */
function paysByCard() {
  return ["tip-cta", "req-continue"].some((id) => document.getElementById(id)?.disabled);
}

window.open = () => null;
window.fetch = (url, options) => {
  if (/\/tips$/.test(url)) {
    end(JSON.parse(options.body).method);
  } else if (paysByCard()) {
    end("card");
    // "Gone" is the one answer after which the page opens nothing.
    return Promise.resolve({ status: 404, ok: false });
  }
  // Any other question is about news from the server. There are none.
  return new Promise(() => {});
};

const page = harmless(pageOf(JSON.parse(document.getElementById("data").textContent)));
document.title = page.title;
document.head.append(...page.querySelectorAll("style"));
document.body.replaceChildren(...page.body.childNodes);

const songs = document.getElementById("tab-requests");
if (songs) {
  new MutationObserver(() => {
    if (!over) tell({ step: songs.getAttribute("aria-selected") === "true" ? "songs" : "tip" });
  }).observe(songs, { attributeFilter: ["aria-selected"] });
}

const script = document.createElement("script");
script.textContent = pageScript;
document.body.append(script);
