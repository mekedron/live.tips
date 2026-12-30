/// The sign-in bridge, `hosting-public/signin.html`. Its own script runs in a
/// real DOM; only the Firebase SDK, the storage and the address bar are
/// replaced. jsdom has no back/forward cache, so a restored page is played by
/// the event a browser sends for it: `pageshow` with `persisted` true.

import { JSDOM } from "jsdom";
import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
import { describe, expect, it } from "vitest";

const HTML = readFileSync(new URL("../../hosting-public/signin.html", import.meta.url), "utf8");
const APP = "https://live.tips/app/";

/** The module's code, with the SDK taken from the surroundings. */
const SCRIPT = /<script type="module">([\s\S]*?)<\/script>/.exec(HTML)![1]!
  .replace(/^import \{[^}]*\} from "[^"]*";$/gm, "");

const settle = () => new Promise((done) => setTimeout(done, 5));

/** One browser tab: its storage outlives a page, its pages do not. */
function openTab(req: { provider: string; linkToken?: string }) {
  const storage = new Map<string, string>();
  const calls: string[] = [];
  const tab = { calls, reloads: 0, left: undefined as string | undefined, load, restore, signedIn,
    mint: (token?: string) => answer.done({ data: { token } }), refuse: (e: object) => answer.failed(e),
  };
  let window: JSDOM["window"];
  let result: object | null = null;
  let answer: { done: (value: object) => void; failed: (e: object) => void };
  let hash = "#req=" + encodeURIComponent(JSON.stringify({ return: APP, state: "nonce", ...req }));

  async function load() {
    const page = new JSDOM(HTML, { url: "https://auth.live.tips/signin" }).window;
    window = page;
    const never = (name: string) => async () => { calls.push(name); await new Promise(() => {}); };
    runInNewContext(SCRIPT, {
      document: page.document, URL, URLSearchParams,
      addEventListener: page.addEventListener.bind(page),
      sessionStorage: {
        getItem: (k: string) => storage.get(k) ?? null,
        setItem: (k: string, v: string) => storage.set(k, v),
        removeItem: (k: string) => storage.delete(k),
      },
      history: { replaceState: () => { hash = ""; } },
      location: {
        get hash() { return hash; },
        pathname: "/signin",
        reload: () => { tab.reloads++; void load(); },
        replace: (to: string) => { tab.left = to; },
      },
      GoogleAuthProvider: class {},
      OAuthProvider: class { addScope() {} },
      browserSessionPersistence: {},
      initializeApp: () => ({}),
      getAuth: () => ({}),
      setPersistence: async () => {},
      signInWithCustomToken: async () => ({ user: {} }),
      // Both leave the page and never answer it.
      signInWithRedirect: never("signIn"),
      linkWithRedirect: never("link"),
      getRedirectResult: async () => { calls.push("result"); return result; },
      signOut: async () => {},
      getFunctions: () => ({}),
      httpsCallable: () => () => new Promise((done, failed) => { answer = { done, failed }; }),
    });
    await settle();
  }

  async function restore(persisted: boolean) {
    const event = new window.Event("pageshow");
    Object.defineProperty(event, "persisted", { value: persisted });
    window.dispatchEvent(event);
    await settle();
  }

  /** The provider sends the browser here again, with a result to hand out. */
  async function signedIn(user: object = {}) {
    result = { user };
    await load();
  }
  return tab;
}

describe("one step back from the provider's page", () => {
  for (const [who, req, leaves] of [
    ["Apple", { provider: "apple" }, "signIn"],
    ["Google", { provider: "google" }, "signIn"],
    ["Apple, upgrading a guest", { provider: "apple", linkToken: "t" }, "link"],
    ["Google, upgrading a guest", { provider: "google", linkToken: "t" }, "link"],
  ] as const) {
    it(`leads back into the app without an error: ${who}`, async () => {
      const tab = openTab(req);
      await tab.load();
      expect(tab.calls).toEqual([leaves]);

      await tab.restore(true);

      expect(tab.calls).toEqual([leaves, "result"]);
      const answer = encodeURIComponent(JSON.stringify({ v: 1, state: "nonce" }));
      expect(tab.left).toBe(`${APP}#signin=${answer}`);
    });
  }

  it("does not reload a page that is only being opened", async () => {
    const tab = openTab({ provider: "apple" });
    await tab.load();
    await tab.restore(false);
    expect(tab.reloads).toBe(0);
    expect(tab.left).toBeUndefined();
  });

  it("does not reload a page that is finishing a sign-in", async () => {
    const tab = openTab({ provider: "google" });
    await tab.load();
    await tab.signedIn();

    await tab.restore(true);
    expect(tab.reloads).toBe(0);

    tab.mint("session");
    await settle();
    const answer = encodeURIComponent(JSON.stringify({ v: 1, state: "nonce", token: "session" }));
    expect(tab.left).toBe(`${APP}#signin=${answer}`);
  });
});

describe("what the app gets back", () => {
  const back = (tab: { left: string | undefined }) => {
    const { v, state, ...rest } = JSON.parse(decodeURIComponent(tab.left!.split("#signin=")[1]!));
    expect({ v, state }).toEqual({ v: 1, state: "nonce" });
    return rest;
  };
  const user = (identities?: object, providerData: object[] = []) => ({
    getIdTokenResult: async () => ({ claims: { firebase: { identities } } }), providerData,
  });
  const linking = { provider: "google", linkToken: "link-token" };
  async function returned(req: { provider: string; linkToken?: string }, who: object) {
    const tab = openTab(req);
    await tab.load();
    await tab.signedIn(who);
    return tab;
  }
  const refusal = { code: "functions/unauthenticated", details: { reason: "method-off" } };

  it("a link: the new token, and the id of the account that was linked", async () => {
    const tab = await returned(linking, user({ "google.com": ["g-1"], "apple.com": ["a-1"] }));
    tab.mint("session");
    await settle();
    expect(back(tab)).toEqual({ token: "session", linkedId: "g-1" });
  });

  it("a link whose token names no id: the one Firebase shows", async () => {
    const tab = await returned({ ...linking, provider: "apple" },
      user(undefined, [{ providerId: "google.com", uid: "g-1" }, { providerId: "apple.com", uid: "a-1" }]));
    tab.mint("session");
    await settle();
    expect(back(tab)).toEqual({ token: "session", linkedId: "a-1" });
  });

  it.each<[string, (tab: Awaited<ReturnType<typeof returned>>) => void, string]>([
    ["the account does not take it yet", (tab) => tab.refuse(refusal), "method-off"],
    ["no connection", (tab) => tab.refuse({ code: "functions/internal" }), "functions/internal"],
    ["no token in the answer", (tab) => tab.mint(), "auth/internal-error"],
  ])("a link without a new token, %s: the token the app sent, and why", async (_name, answer, mintError) => {
    const tab = await returned(linking, user({ "google.com": ["g-1"] }));
    answer(tab);
    await settle();
    expect(back(tab)).toEqual({ token: "link-token", linkedId: "g-1", mintError });
  });

  it("a sign-in with an account that is switched off: the reason, and no token", async () => {
    const tab = await returned({ provider: "google" }, user({ "google.com": ["g-1"] }));
    tab.refuse(refusal);
    await settle();
    expect(back(tab)).toEqual({ error: "method-off" });
  });

  it("a sign-in names no id", async () => {
    const tab = await returned({ provider: "google" }, user({ "google.com": ["g-1"] }));
    tab.mint("session");
    await settle();
    expect(back(tab)).toEqual({ token: "session" });
  });
});
