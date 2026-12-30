/// The revocation watermark on the jar-mutation callables (#61). The kill
/// switch ("Sign out everywhere else") stamps sessionsValidAfterMs, but onCall
/// still accepts a stolen ID token for up to ~1h; without an app-level check a
/// revoked session could call updateJarProfile and swap the payout methods to
/// a thief's — fans then pay the thief. updateJarProfile / deleteJar / jarSeen
/// gate the OWNER-uid path on requireFreshSession; a caller who presents the
/// jar SECRET holds the root credential and is exempt.
///
/// The blind spot this widens: the jar handlers had no test that modelled a
/// revoked owner still holding a live token — fake_cloud_firestore returns "no
/// watermark" and FakeCallables carries no auth_time, so "owner uid is enough"
/// read as correct everywhere. These tests carry a real watermark and a real
/// auth_time over an in-memory Firestore, the two axes that were missing.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { sha256Hex } from "../src/auth";

// ---------------------------------------------------------------------------
// In-memory Firestore, in the revocation.test.ts mould but for the jar refs:
// getAll for authorizeJar's two-doc read, an update() on the jar ref, a
// recursiveDelete for purgeJar, and securityRef for requireFreshSession.

/** path → doc data. Reset per test. */
const docs = new Map<string, Record<string, unknown>>();

function fakeSnap(path: string) {
  const data = docs.get(path);
  return {
    exists: data !== undefined,
    data: () => (data === undefined ? undefined : { ...data }),
    get: (field: string) => data?.[field],
  };
}

function applyPatch(path: string, patch: Record<string, unknown>) {
  const doc = docs.get(path);
  if (doc === undefined) throw new Error(`update on missing ${path}`);
  // Firestore update() semantics: a dotted key is a FIELD PATH into a
  // nested map (creating intermediate maps), not a literal key — the
  // difference setJarRequests' partial writes depend on.
  for (const [key, value] of Object.entries(patch)) {
    const parts = key.split(".");
    let target = doc;
    for (const part of parts.slice(0, -1)) {
      const next = target[part];
      if (typeof next === "object" && next !== null) {
        target = next as Record<string, unknown>;
      } else {
        const fresh: Record<string, unknown> = {};
        target[part] = fresh;
        target = fresh;
      }
    }
    target[parts[parts.length - 1]!] = value;
  }
}

const fakeDb = {
  batch: () => {
    const writes: (() => void)[] = [];
    return {
      create: (ref: { path: string }, data: Record<string, unknown>) =>
        writes.push(() => docs.set(ref.path, data)),
      commit: async () => writes.forEach((write) => write()),
    };
  },
  getAll: async (...refs: { path: string }[]) => refs.map((r) => fakeSnap(r.path)),
  recursiveDelete: async (ref: { path: string }) => {
    for (const key of [...docs.keys()]) {
      if (key === ref.path || key.startsWith(`${ref.path}/`)) docs.delete(key);
    }
  },
  // Enough of a transaction for claimJar: sequential get + buffered update.
  runTransaction: async <T>(fn: (tx: unknown) => Promise<T>): Promise<T> => {
    const writes: (() => void)[] = [];
    const result = await fn({
      get: async (ref: { path: string } | { get: () => Promise<unknown> }) =>
        "get" in ref ? ref.get() : fakeSnap(ref.path),
      update: (ref: { path: string }, patch: Record<string, unknown>) =>
        writes.push(() => applyPatch(ref.path, patch)),
    });
    for (const write of writes) write();
    return result;
  },
};

function jarRef(_db: unknown, jarId: string) {
  const path = `jars/${jarId}`;
  return {
    path,
    get: async () => fakeSnap(path),
    update: async (patch: Record<string, unknown>) => applyPatch(path, patch),
    // No tip waits on these pages. The tips of a claim: waiting-tips.test.ts.
    collection: () => ({ orderBy: () => ({ get: async () => ({ docs: [] }) }) }),
  };
}

const bumpQuota = vi.fn<(...args: unknown[]) => Promise<boolean>>();

vi.mock("../src/store", () => ({
  db: () => fakeDb,
  jarRef,
  jarAuthRef: (_db: unknown, jarId: string) => ({
    path: `jars/${jarId}/private/auth`,
    get: async () => fakeSnap(`jars/${jarId}/private/auth`),
  }),
  securityRef: (_db: unknown, uid: string) => ({
    path: `users/${uid}/private/security`,
    get: async () => fakeSnap(`users/${uid}/private/security`),
  }),
  accountDeletionRef: (_db: unknown, uid: string) => ({
    get: async () => fakeSnap(`accountDeletions/${uid}`),
  }),
  expiryTimestamp: (now: number) => ({ expiresAtMs: now + 90 * 86_400_000 }),
  bumpQuota: (...args: unknown[]) => bumpQuota(...args),
  DAY_MS: 86_400_000,
  CREATES_PER_UID_PER_DAY: 10,
  CREATES_PER_IP_PER_HOUR: 10,
  MAX_READER_UIDS: 5,
  REQUESTS_PER_UID_PER_HOUR: 720,
}));

vi.mock("../src/params", () => ({
  IP_HASH_SALT: { value: () => "test-salt" },
}));

import {
  REQUESTS_OPEN_MS,
  claimJarHandler,
  createJarHandler,
  deleteJarHandler,
  jarSeenHandler,
  setJarRequestsHandler,
  updateJarProfileHandler,
} from "../src/jars";

// ---------------------------------------------------------------------------

const OWNER = "uid_owner";
const JAR_ID = "j".repeat(26); // valid jarId shape
const SECRET = "s".repeat(40);
const DAY_MS = 86_400_000;

const PROFILE = {
  artistName: "Ana",
  message: "",
  currency: "eur",
  methods: { revolutUsername: "ana" },
};

// The payload the thief would send: the SAME jar, the attacker's Revolut.
const THIEF_PROFILE = {
  artistName: "Ana",
  message: "",
  currency: "eur",
  methods: { revolutUsername: "attacker" },
};

/** A signed-in callable request. auth_time is seconds; omit for none. */
function signedIn(
  uid: string,
  data: Record<string, unknown>,
  authTimeSec?: number,
): never {
  return {
    auth: { uid, token: { auth_time: authTimeSec } },
    data,
    rawRequest: { headers: {} },
  } as never;
}

const nowSec = () => Math.floor(Date.now() / 1000);

/** An owned relay jar (ownerUid set) plus its secret hash. */
function seedOwnedJar(overrides: Record<string, unknown> = {}) {
  docs.set(`jars/${JAR_ID}`, {
    profile: PROFILE,
    ownerUid: OWNER,
    readerUids: [OWNER],
    createdAtMs: 0,
    lastSeenDay: Math.floor(Date.now() / DAY_MS) - 40,
    tipsDay: Math.floor(Date.now() / DAY_MS),
    tipsToday: 0,
    tipsTotal: 0,
    expiresAt: { untouched: true },
    ...overrides,
  });
  docs.set(`jars/${JAR_ID}/private/auth`, { secretHash: sha256Hex(SECRET) });
}

/** Stamp the kill switch: a watermark in the future relative to any nowSec(). */
function revoke(uid = OWNER) {
  docs.set(`users/${uid}/private/security`, { sessionsValidAfterMs: Date.now() + 60_000 });
}

beforeEach(() => {
  docs.clear();
  bumpQuota.mockReset();
  bumpQuota.mockResolvedValue(true);
});

// ---------------------------------------------------------------------------
// updateJarProfile — the money-redirection surface.

describe("updateJarProfile honours the revocation watermark on the owner path", () => {
  it("a revoked owner-uid session cannot swap the payout methods", async () => {
    seedOwnedJar();
    revoke();

    await expect(
      updateJarProfileHandler(signedIn(OWNER, { jarId: JAR_ID, profile: THIEF_PROFILE }, nowSec())),
    ).rejects.toMatchObject({ code: "unauthenticated" });

    // The jar still points at the artist, not the attacker.
    expect((docs.get(`jars/${JAR_ID}`)!["profile"] as typeof PROFILE).methods)
      .toEqual({ revolutUsername: "ana" });
  });

  it("a fresh owner-uid session (auth_time past the watermark) may update", async () => {
    seedOwnedJar();
    docs.set(`users/${OWNER}/private/security`, { sessionsValidAfterMs: Date.now() - 60_000 });

    await updateJarProfileHandler(
      signedIn(OWNER, { jarId: JAR_ID, profile: PROFILE }, nowSec()),
    );

    expect((docs.get(`jars/${JAR_ID}`)!["profile"] as typeof PROFILE).methods)
      .toEqual({ revolutUsername: "ana" });
  });

  it("an owner-uid session with no watermark (never revoked) may update", async () => {
    // A local/guest-owned jar, or any account that never pulled the switch:
    // requireFreshSession returns early, so nothing is gated.
    seedOwnedJar();

    await updateJarProfileHandler(
      signedIn(OWNER, { jarId: JAR_ID, profile: PROFILE }),
    );

    expect(docs.get(`jars/${JAR_ID}`)!["lastSeenDay"]).toBe(Math.floor(Date.now() / DAY_MS));
  });

  it("the jar SECRET bypasses the watermark — it is a separate root credential",
    async () => {
      // A revoked session that ALSO holds the secret is presenting the root
      // credential, not just the session, and must be let through.
      seedOwnedJar();
      revoke();

      await updateJarProfileHandler(
        signedIn(OWNER, { jarId: JAR_ID, profile: PROFILE, secret: SECRET }, nowSec()),
      );

      expect((docs.get(`jars/${JAR_ID}`)!["profile"] as typeof PROFILE).methods)
        .toEqual({ revolutUsername: "ana" });
    });
});

describe("the artist's suggested amounts live beside the profile", () => {
  const AMOUNTS = { currency: "eur", amounts: [250, 700, 1500] };
  const update = (extra: Record<string, unknown>) =>
    updateJarProfileHandler(signedIn(OWNER, { jarId: JAR_ID, profile: PROFILE, ...extra }, nowSec()));
  const stored = () => docs.get(`jars/${JAR_ID}`)!["suggestedAmounts"];

  it("an old app that re-sends the whole profile without them takes nothing away", async () => {
    seedOwnedJar();
    await update({ suggestedAmounts: AMOUNTS });
    await update({});
    expect(stored()).toEqual(AMOUNTS);
  });

  it("a new page starts with them", async () => {
    const { jarId } = await createJarHandler(
      signedIn(OWNER, { profile: PROFILE, suggestedAmounts: AMOUNTS }, nowSec()));
    expect(docs.get(`jars/${jarId}`)!["suggestedAmounts"]).toEqual(AMOUNTS);
    const plain = await createJarHandler(signedIn(OWNER, { profile: PROFILE }, nowSec()));
    expect(docs.get(`jars/${plain.jarId}`)).not.toHaveProperty("suggestedAmounts");
  });

  it("null goes back to the usual amounts", async () => {
    seedOwnedJar();
    await update({ suggestedAmounts: AMOUNTS });
    await update({ suggestedAmounts: null });
    expect(stored()).toBeNull();
  });

  it("a refused set changes nothing, the profile included", async () => {
    seedOwnedJar();
    const before = structuredClone(docs.get(`jars/${JAR_ID}`));
    await expect(update({
      profile: { ...PROFILE, artistName: "Other" },
      suggestedAmounts: { currency: "eur", amounts: [50, 700, 1500] },
    })).rejects.toMatchObject({ code: "invalid-argument" });
    expect(docs.get(`jars/${JAR_ID}`)).toEqual(before);
  });
});

describe("the currency of the card link lives beside the profile, with its address", () => {
  const withLink = (stripeUrl: string) => ({ ...PROFILE, methods: { ...PROFILE.methods, stripeUrl } });
  const ONE = "https://buy.stripe.com/one";
  const TWO = "https://buy.stripe.com/two";
  const update = (profile: object, extra: Record<string, unknown> = {}) =>
    updateJarProfileHandler(signedIn(OWNER, { jarId: JAR_ID, profile, ...extra }, nowSec()));
  const stored = () => docs.get(`jars/${JAR_ID}`)!["stripeLink"];

  it("is kept by a save of an old app, about the link it was sent with", async () => {
    seedOwnedJar();
    await update(withLink(ONE), { stripeLinkCurrency: "eur" });
    expect(stored()).toEqual({ url: ONE, currency: "eur" });
    // The old app puts another link there and cannot say what it takes.
    await update(withLink(TWO));
    expect(stored()).toEqual({ url: ONE, currency: "eur" });
    await update(withLink(TWO), { stripeLinkCurrency: "jpy" });
    expect(stored()).toEqual({ url: TWO, currency: "jpy" });
  });

  it("is on a new page from the start, and only with a link", async () => {
    const create = async (profile: object) => {
      const { jarId } = await createJarHandler(
        signedIn(OWNER, { profile, stripeLinkCurrency: "sek" }, nowSec()));
      return docs.get(`jars/${jarId}`)!;
    };
    expect((await create(withLink(ONE)))["stripeLink"]).toEqual({ url: ONE, currency: "sek" });
    expect(await create(PROFILE)).not.toHaveProperty("stripeLink");
  });

  it("anything but a currency code is refused and changes nothing", async () => {
    seedOwnedJar();
    const before = structuredClone(docs.get(`jars/${JAR_ID}`));
    for (const stripeLinkCurrency of ["EUR", "euro", "", 5, null, { url: ONE }]) {
      await expect(update(withLink(ONE), { stripeLinkCurrency }))
        .rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(docs.get(`jars/${JAR_ID}`)).toEqual(before);
  });
});

describe("createJar and \"Sign out everywhere else\"", () => {
  const create = (extra: Record<string, unknown>, authTimeSec = nowSec()) =>
    createJarHandler(signedIn(OWNER, { profile: PROFILE, ...extra }, authTimeSec));

  it("a page of the account needs a session that holds, before the quota is counted", async () => {
    revoke();
    const before = docs.size;
    await expect(create({ owned: true })).rejects.toMatchObject({ code: "unauthenticated" });
    expect(bumpQuota).not.toHaveBeenCalled();
    expect(docs.size).toBe(before);
  });

  it("a page that belongs to nobody does not", async () => {
    revoke();
    const { jarId } = await create({});
    expect(docs.get(`jars/${jarId}`)).toMatchObject({ ownerUid: null, readerUids: [OWNER] });
  });

  it("an account that never signed out others makes its page", async () => {
    const { jarId } = await create({ owned: true });
    expect(docs.get(`jars/${jarId}`)).toMatchObject({ ownerUid: OWNER });
  });

  it("a guest makes its page after signing in again", async () => {
    const validAfterMs = Date.now() - 60_000;
    docs.set(`users/${OWNER}/private/security`, { sessionsValidAfterMs: validAfterMs, seenRequiredAfterMs: validAfterMs });
    const { jarId } = await createJarHandler({
      auth: { uid: OWNER, token: { auth_time: nowSec(), firebase: { sign_in_provider: "anonymous" } } },
      data: { profile: PROFILE, owned: true },
      rawRequest: { headers: {} },
    } as never);
    expect(docs.get(`jars/${jarId}`)).toMatchObject({ ownerUid: OWNER });
  });
});

describe("createJar and a deleted account", () => {
  it("makes no page while the note of the deletion stands", async () => {
    docs.set(`accountDeletions/${OWNER}`, { uid: OWNER, completedAtMs: Date.now() });

    await expect(
      createJarHandler(signedIn(OWNER, { profile: PROFILE }, nowSec())),
    ).rejects.toMatchObject({ code: "failed-precondition" });
    expect([...docs.keys()]).toEqual([`accountDeletions/${OWNER}`]);
  });
});

// ---------------------------------------------------------------------------
// deleteJar — the defacement surface.

describe("deleteJar honours the revocation watermark on the owner path", () => {
  it("a revoked owner-uid session cannot delete the tip pages", async () => {
    seedOwnedJar();
    revoke();

    await expect(
      deleteJarHandler(signedIn(OWNER, { jarId: JAR_ID }, nowSec())),
    ).rejects.toMatchObject({ code: "unauthenticated" });

    expect(docs.has(`jars/${JAR_ID}`)).toBe(true);
  });

  it("a revoked session holding the secret may delete", async () => {
    seedOwnedJar();
    revoke();

    await deleteJarHandler(signedIn(OWNER, { jarId: JAR_ID, secret: SECRET }, nowSec()));

    expect(docs.has(`jars/${JAR_ID}`)).toBe(false);
    expect(docs.has(`jars/${JAR_ID}/private/auth`)).toBe(false);
  });

  it("an owner with no watermark may delete", async () => {
    seedOwnedJar();

    await deleteJarHandler(signedIn(OWNER, { jarId: JAR_ID }));

    expect(docs.has(`jars/${JAR_ID}`)).toBe(false);
  });
});

// ---------------------------------------------------------------------------
// jarSeen — the keep-alive surface (lowest value, gated for consistency).

describe("jarSeen honours the revocation watermark on the owner path", () => {
  it("a revoked owner-uid session cannot bump the keep-alive clock", async () => {
    seedOwnedJar({ lastSeenDay: Math.floor(Date.now() / DAY_MS) - 40 });
    revoke();

    await expect(
      jarSeenHandler(signedIn(OWNER, { jarId: JAR_ID }, nowSec())),
    ).rejects.toMatchObject({ code: "unauthenticated" });

    expect(docs.get(`jars/${JAR_ID}`)!["lastSeenDay"]).toBe(Math.floor(Date.now() / DAY_MS) - 40);
  });

  it("a fresh owner may bump the keep-alive clock", async () => {
    seedOwnedJar({ lastSeenDay: Math.floor(Date.now() / DAY_MS) - 40 });

    await jarSeenHandler(signedIn(OWNER, { jarId: JAR_ID }, nowSec()));

    expect(docs.get(`jars/${JAR_ID}`)!["lastSeenDay"]).toBe(Math.floor(Date.now() / DAY_MS));
  });
});

// ---------------------------------------------------------------------------
// setJarRequests — song requests (#64): config, open window, live queue.

const CONFIG = {
  enabled: true,
  defaultPriceMinor: 300,
  methods: ["revolut"],
  songs: [{ id: "s1", title: "Wonderwall" }],
};

const jarDoc = () => docs.get(`jars/${JAR_ID}`)!;
const live = () => jarDoc()["requestsLive"] as Record<string, unknown> | undefined;

describe("setJarRequests authorization", () => {
  it("the owner uid may publish config", async () => {
    seedOwnedJar();

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, config: CONFIG }, nowSec()));

    expect(jarDoc()["requestsConfig"]).toEqual(CONFIG);
  });

  it("the jar secret alone suffices, even from a revoked session", async () => {
    seedOwnedJar();
    revoke();

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, secret: SECRET, config: CONFIG }, nowSec()),
    );

    expect(jarDoc()["requestsConfig"]).toEqual(CONFIG);
  });

  it("neither owner nor secret is denied", async () => {
    seedOwnedJar();

    await expect(
      setJarRequestsHandler(signedIn("uid_stranger", { jarId: JAR_ID, config: CONFIG }, nowSec())),
    ).rejects.toMatchObject({ code: "permission-denied" });

    expect(jarDoc()["requestsConfig"]).toBeUndefined();
  });

  it("a revoked owner-uid session without the secret is denied", async () => {
    seedOwnedJar();
    revoke();

    await expect(
      setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, config: CONFIG }, nowSec())),
    ).rejects.toMatchObject({ code: "unauthenticated" });

    expect(jarDoc()["requestsConfig"]).toBeUndefined();
  });
});

describe("setJarRequests payload validation", () => {
  it("requires at least one of config, open or queue", async () => {
    seedOwnedJar();
    await expect(
      setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID }, nowSec())),
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  it("rejects an invalid config, a non-boolean open, and a junk queue", async () => {
    seedOwnedJar();
    const bad = [
      { config: { ...CONFIG, songs: [] } }, // enabled with no songs
      { config: { ...CONFIG, evil: 1 } },
      { config: "yes" },
      { open: "yes" },
      { queue: { s1: { t: -1, c: 0, s: "q" } } },
      { queue: [] },
    ];
    for (const data of bad) {
      await expect(
        setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, ...data }, nowSec())),
      ).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(jarDoc()["requestsConfig"]).toBeUndefined();
    expect(live()).toBeUndefined();
  });
});

describe("setJarRequests partial-write semantics", () => {
  it("open:true on a jar that never held a queue seeds an empty songs map", async () => {
    // Go-live arms `open` before the leader publishes anything; without the
    // seed the page/queue readers meet requestsLive with no `songs` (the
    // 2026-07-14 prod 500).
    seedOwnedJar({});

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true }, nowSec()));

    const l = live()!;
    expect(l["songs"]).toEqual({});
    expect(l["currency"]).toBe("eur");
    expect(l["openUntilMs"] as number).toBeGreaterThan(Date.now());
  });

  it("open:true stamps a now+12h window without clobbering published songs", async () => {
    seedOwnedJar({
      requestsLive: { openUntilMs: 0, updatedAtMs: 1, currency: "eur", songs: { s1: { t: 900, c: 3, s: "q" } } },
    });
    const before = Date.now();

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true }, nowSec()));

    const l = live()!;
    expect(l["openUntilMs"] as number).toBeGreaterThanOrEqual(before + REQUESTS_OPEN_MS);
    expect(l["songs"]).toEqual({ s1: { t: 900, c: 3, s: "q" } }); // untouched
    expect(l["currency"]).toBe("eur");
  });

  it("open:false closes without clobbering songs", async () => {
    seedOwnedJar({
      requestsLive: {
        openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur",
        songs: { s1: { t: 900, c: 3, s: "q" } },
      },
    });

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: false }, nowSec()));

    expect(live()!["openUntilMs"]).toBe(0);
    expect(live()!["songs"]).toEqual({ s1: { t: 900, c: 3, s: "q" } });
  });

  it("a queue push while OPEN re-arms the 12h window", async () => {
    const staleDeadline = Date.now() + 60_000; // open, but nearly lapsed
    seedOwnedJar({
      requestsLive: { openUntilMs: staleDeadline, updatedAtMs: 1, currency: "eur", songs: {} },
    });

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, queue: { s1: { t: 300, c: 1, s: "q" } } }, nowSec()),
    );

    const l = live()!;
    expect(l["songs"]).toEqual({ s1: { t: 300, c: 1, s: "q" } });
    expect(l["openUntilMs"] as number).toBeGreaterThan(staleDeadline);
  });

  it("a queue push while CLOSED does not open the window", async () => {
    seedOwnedJar({
      requestsLive: { openUntilMs: 0, updatedAtMs: 1, currency: "eur", songs: {} },
    });

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, queue: { s1: { t: 300, c: 1, s: "q" } } }, nowSec()),
    );

    expect(live()!["openUntilMs"]).toBe(0);
    expect(live()!["songs"]).toEqual({ s1: { t: 300, c: 1, s: "q" } });
  });

  it("queue + open:true in one call opens and publishes together", async () => {
    seedOwnedJar();
    const before = Date.now();

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, open: true, queue: { s1: { t: 300, c: 1, s: "q" } } }, nowSec()),
    );

    const l = live()!;
    expect(l["openUntilMs"] as number).toBeGreaterThanOrEqual(before + REQUESTS_OPEN_MS);
    expect(l["songs"]).toEqual({ s1: { t: 300, c: 1, s: "q" } });
    expect(l["currency"]).toBe("eur");
  });

  it("a config write leaves requestsLive alone, and vice versa", async () => {
    seedOwnedJar({
      requestsLive: { openUntilMs: 7, updatedAtMs: 1, currency: "eur", songs: { s1: { t: 1, c: 1, s: "p" } } },
    });

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, config: CONFIG }, nowSec()));

    expect(live()).toEqual({
      openUntilMs: 7, updatedAtMs: 1, currency: "eur", songs: { s1: { t: 1, c: 1, s: "p" } },
    });
  });

  it("never touches profile, lastSeenDay or expiresAt — requests are not keep-alive", async () => {
    const staleDay = Math.floor(Date.now() / DAY_MS) - 40;
    seedOwnedJar({ lastSeenDay: staleDay });

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, config: CONFIG, open: true, queue: {} }, nowSec()),
    );

    expect(jarDoc()["lastSeenDay"]).toBe(staleDay);
    expect(jarDoc()["expiresAt"]).toEqual({ untouched: true });
    expect((jarDoc()["profile"] as typeof PROFILE).methods).toEqual({ revolutUsername: "ana" });
  });
});

describe("setJarRequests reset of a fresh set", () => {
  const lastNight = () => ({
    openUntilMs: 0, updatedAtMs: 1, currency: "eur", resetBy: "ses_1",
    songs: { old: { t: 900, c: 3, s: "q" } },
  });
  const reset = (queue: Record<string, unknown> = {}, resetBy: unknown = "ses_2") =>
    setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true, queue, resetBy }, nowSec()));

  it("clears last night's songs", async () => {
    seedOwnedJar({ requestsLive: lastNight() });

    await reset();

    expect(live()).toMatchObject({ songs: {}, resetBy: "ses_2" });
    expect(live()!["openUntilMs"] as number).toBeGreaterThan(Date.now());
  });

  it("a repeat keeps what fans paid for since, opens, and brings the verdicts", async () => {
    seedOwnedJar({ requestsLive: lastNight() });
    await reset();
    live()!["songs"] = { s1: { t: 500, c: 1, s: "q" }, s2: { t: 300, c: 1, s: "q" } };
    live()!["openUntilMs"] = 0;

    await reset({ s1: { t: 1, c: 1, s: "p" } });

    expect(live()!["songs"]).toEqual({ s1: { t: 500, c: 1, s: "p" }, s2: { t: 300, c: 1, s: "q" } });
    expect(live()!["openUntilMs"] as number).toBeGreaterThan(Date.now());
  });

  it("a repeat that arrives first replaces last night with what the app knows", async () => {
    seedOwnedJar({ requestsLive: lastNight() });

    await reset({ s1: { t: 500, c: 1, s: "q" } });

    expect(live()!["songs"]).toEqual({ s1: { t: 500, c: 1, s: "q" } });
  });

  it("an app that names no set replaces the queue as before", async () => {
    seedOwnedJar({ requestsLive: { ...lastNight(), resetBy: "ses_2" } });

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true, queue: {} }, nowSec()));

    expect(live()!["songs"]).toEqual({});
  });

  it("refuses a bad id and an id without a queue", async () => {
    seedOwnedJar({ requestsLive: lastNight() });

    await expect(reset({}, "a.b")).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(
      setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true, resetBy: "ses_2" }, nowSec())),
    ).rejects.toMatchObject({ code: "invalid-argument" });
    expect(live()).toEqual(lastNight());
  });
});

describe("setJarRequests close of one set", () => {
  const seed = (resetBy?: string) =>
    seedOwnedJar({
      requestsLive: {
        openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur", songs: {},
        ...(resetBy !== undefined && { resetBy }),
      },
    });
  const send = (data: object) =>
    setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: false, ...data }, nowSec()));

  it("leaves the page of a newer set alone", async () => {
    seed("ses_2");
    const before = structuredClone(live());

    await send({ closeOf: "ses_1" });

    expect(live()).toEqual(before);
  });

  it("closes its own set, and one that nobody named", async () => {
    for (const resetBy of ["ses_1", undefined]) {
      seed(resetBy);
      await send({ closeOf: "ses_1" });
      expect(live()!["openUntilMs"]).toBe(0);
    }
  });

  it("closes a set without a name of its own, although an older one left its name", async () => {
    // Tonight's set began with requests off, so last week's name is still there.
    seed("ses_mk0a1b2c");
    await send({ closeOf: "ses_mkb3d4e5" });
    expect(live()!["openUntilMs"]).toBe(0);
  });

  it("closes when a name does not say when its set began", async () => {
    for (const [resetBy, closeOf] of [["tonight", "ses_1"], ["ses_2-x", "ses_1"], ["ses_2", "tonight"]]) {
      seed(resetBy);
      await send({ closeOf });
      expect(live()!["openUntilMs"]).toBe(0);
    }
  });

  it("a close that names no set closes any", async () => {
    seed("ses_2");
    await send({});
    expect(live()!["openUntilMs"]).toBe(0);
  });

  it("refuses a bad id and anything but a plain close beside it", async () => {
    seed("ses_1");
    for (const bad of [{ closeOf: "a.b" }, { closeOf: "ses_1", open: true }, { closeOf: "ses_1", queue: {} }]) {
      await expect(send(bad)).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(live()!["openUntilMs"] as number).toBeGreaterThan(Date.now());
  });
});

// ---------------------------------------------------------------------------
// The statuses-only publish (#71 Phase 3): on a routed jar the server computes
// t/c at tip-accept time (tip.test.ts), and the leader's queue publish shrinks
// to this — field-targeted verdict writes that can never clobber a
// concurrently bumped total.

describe("setJarRequests statuses (#71 P3)", () => {
  const seeded = () => ({
    requestsLive: {
      openUntilMs: Date.now() + 3_600_000, updatedAtMs: 1, currency: "eur",
      songs: { s1: { t: 900, c: 3, s: "q" }, s2: { t: 500, c: 1, s: "q" } },
    },
  });

  it("writes ONLY the verdict — totals and the other entries stay byte-for-byte", async () => {
    seedOwnedJar(seeded());

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s1: "p" } }, nowSec()),
    );

    expect(live()!["songs"]).toEqual({
      s1: { t: 900, c: 3, s: "p" },
      s2: { t: 500, c: 1, s: "q" },
    });
    expect(live()!["updatedAtMs"] as number).toBeGreaterThan(1);
  });

  it("a cleared verdict ('q') propagates, because the full map is resent", async () => {
    seedOwnedJar(seeded());
    (docs.get(`jars/${JAR_ID}`)!["requestsLive"] as { songs: Record<string, { s: string }> })
      .songs["s1"]!.s = "p";

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s1: "q", s2: "k" } }, nowSec()),
    );

    expect(live()!["songs"]).toEqual({
      s1: { t: 900, c: 3, s: "q" },
      s2: { t: 500, c: 1, s: "k" },
    });
  });

  it("an id the map does not hold is skipped, never upserted as a totals-less entry", async () => {
    seedOwnedJar(seeded());

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s9: "p", s1: "k" } }, nowSec()),
    );

    expect(live()!["songs"]).toEqual({
      s1: { t: 900, c: 3, s: "k" },
      s2: { t: 500, c: 1, s: "q" },
    });
  });

  it("statuses on a jar with no requestsLive at all is a clean no-op — no partial doc is minted", async () => {
    // A partial requestsLive (updatedAtMs, no openUntilMs) reads as an OPEN
    // window to /queue (`undefined <= now` is false) — the 2026-07-14
    // partial-shape family. Verdicts for a window that never existed write
    // NOTHING.
    seedOwnedJar();

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s1: "p" } }, nowSec()),
    );

    expect(live()).toBeUndefined();
  });

  it("a statuses push while OPEN re-arms the 12h window; while CLOSED it does not open it", async () => {
    const staleDeadline = Date.now() + 60_000;
    seedOwnedJar(seeded());
    (docs.get(`jars/${JAR_ID}`)!["requestsLive"] as { openUntilMs: number }).openUntilMs = staleDeadline;

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s1: "p" } }, nowSec()),
    );
    expect(live()!["openUntilMs"] as number).toBeGreaterThan(staleDeadline);

    (docs.get(`jars/${JAR_ID}`)!["requestsLive"] as { openUntilMs: number }).openUntilMs = 0;
    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, statuses: { s1: "q" } }, nowSec()),
    );
    expect(live()!["openUntilMs"]).toBe(0);
  });

  it("an explicit open:false in the same call wins over the re-arm", async () => {
    seedOwnedJar(seeded());

    await setJarRequestsHandler(
      signedIn(OWNER, { jarId: JAR_ID, open: false, statuses: { s1: "p" } }, nowSec()),
    );

    expect(live()!["openUntilMs"]).toBe(0);
    expect((live()!["songs"] as Record<string, { s: string }>)["s1"]!.s).toBe("p");
  });

  it("rejects junk: bad verdicts, junk ids, non-objects, an oversized map — and queue+statuses together", async () => {
    seedOwnedJar(seeded());
    const oversized = Object.fromEntries(
      Array.from({ length: 151 }, (_, i) => [`s${i}`, "q"]),
    );
    const bad = [
      { statuses: { s1: "played" } },
      { statuses: { "not a song id!": "p" } },
      { statuses: "p" },
      { statuses: [] },
      { statuses: oversized },
      { queue: { s1: { t: 1, c: 1, s: "q" } }, statuses: { s1: "p" } },
    ];
    for (const data of bad) {
      await expect(
        setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, ...data }, nowSec())),
      ).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(live()!["songs"]).toEqual(seeded().requestsLive.songs); // untouched
  });
});

// ---------------------------------------------------------------------------
// claimJar — the tip route (#71): ownerUid + bandId is what flips a jar's
// fan tips from the pendingTips queue to server-direct account writes, so
// the exact write/keep/clear semantics here ARE the routing table.

const BAND = "acc_m3k9zq1a2b3c";
const OTHER_OWNER = "uid_other";

describe("claimJar: bandId validation", () => {
  it("owned + a valid bandId establishes the route", async () => {
    seedOwnedJar({ ownerUid: null, readerUids: [] });

    await claimJarHandler(
      signedIn(OWNER, { jarId: JAR_ID, secret: SECRET, owned: true, bandId: BAND }),
    );

    expect(jarDoc()["ownerUid"]).toBe(OWNER);
    expect(jarDoc()["bandId"]).toBe(BAND);
    expect(jarDoc()["readerUids"]).toEqual([OWNER]);
  });

  it("junk bandId shapes are invalid-argument and write NOTHING — not even the reader join", async () => {
    seedOwnedJar({ ownerUid: null, readerUids: [] });
    // The same shape rules as every other band id (isValidBandId): a safe
    // Firestore doc id, 1–64 of [A-Za-z0-9_-].
    const junk = ["", "a/b", "a".repeat(65), "acc m3k9", 42, {}, null, ["acc_x"]];
    for (const bandId of junk) {
      await expect(
        claimJarHandler(signedIn(OWNER, { jarId: JAR_ID, secret: SECRET, owned: true, bandId })),
      ).rejects.toMatchObject({ code: "invalid-argument" });
    }
    expect(jarDoc()["ownerUid"]).toBeNull();
    expect("bandId" in jarDoc()).toBe(false);
    expect(jarDoc()["readerUids"]).toEqual([]);
  });

  it("bandId without owned is invalid-argument: a non-owner's band next to someone else's ownerUid would be a cross-account route", async () => {
    seedOwnedJar(); // owned by OWNER

    await expect(
      claimJarHandler(signedIn("uid_reader", { jarId: JAR_ID, secret: SECRET, bandId: BAND })),
    ).rejects.toMatchObject({ code: "invalid-argument" });

    expect(jarDoc()["ownerUid"]).toBe(OWNER);
    expect("bandId" in jarDoc()).toBe(false);
  });

  it("a wrong secret is unauthenticated whatever the payload says", async () => {
    seedOwnedJar();

    await expect(
      claimJarHandler(signedIn(OWNER, { jarId: JAR_ID, secret: "nope", owned: true, bandId: BAND })),
    ).rejects.toMatchObject({ code: "unauthenticated" });

    expect("bandId" in jarDoc()).toBe(false);
  });
});

describe("claimJar and \"Sign out everywhere else\"", () => {
  const claim = (extra: Record<string, unknown>) =>
    claimJarHandler(signedIn(OWNER, { jarId: JAR_ID, secret: SECRET, ...extra }, nowSec()));
  beforeEach(() => seedOwnedJar({ ownerUid: null, readerUids: [] }));

  it("a page of the account needs a session that holds, and does not change without one", async () => {
    revoke();
    const before = structuredClone(jarDoc());
    for (const extra of [{ owned: true }, { owned: true, bandId: BAND }]) {
      await expect(claim(extra)).rejects.toMatchObject({ code: "unauthenticated" });
    }
    expect(jarDoc()).toEqual(before);
  });

  it("the same session joins as a reader with the secret", async () => {
    revoke();
    await claim({});
    expect(jarDoc()).toMatchObject({ ownerUid: null, readerUids: [OWNER] });
  });

  it("a session that holds claims the page for the account", async () => {
    docs.set(`users/${OWNER}/private/security`, { sessionsValidAfterMs: Date.now() - 60_000 });
    await claim({ owned: true, bandId: BAND });
    expect(jarDoc()).toMatchObject({ ownerUid: OWNER, bandId: BAND, readerUids: [OWNER] });
  });
});

describe("claimJar: route keep/clear semantics", () => {
  it("the SAME owner re-claiming without bandId keeps the route intact", async () => {
    // A pre-#71 build's claim payload (jarId + secret + owned) must not
    // tear down the route its newer sibling device established.
    seedOwnedJar({ bandId: BAND });

    await claimJarHandler(signedIn(OWNER, { jarId: JAR_ID, secret: SECRET, owned: true }));

    expect(jarDoc()["ownerUid"]).toBe(OWNER);
    expect(jarDoc()["bandId"]).toBe(BAND);
  });

  it("ownership moving to a DIFFERENT uid without bandId clears the route", async () => {
    // The stale bandId names a band under the OLD owner's account; keeping
    // it would write the new owner's money into users/{new}/bands/{old's}.
    seedOwnedJar({ bandId: BAND });

    await claimJarHandler(signedIn(OTHER_OWNER, { jarId: JAR_ID, secret: SECRET, owned: true }));

    expect(jarDoc()["ownerUid"]).toBe(OTHER_OWNER);
    expect(jarDoc()["bandId"]).toBeNull(); // cleared → tips flow via pendingTips again
  });

  it("a foreign owner claiming WITH bandId re-establishes the route under their own account", async () => {
    seedOwnedJar({ bandId: BAND });

    await claimJarHandler(
      signedIn(OTHER_OWNER, { jarId: JAR_ID, secret: SECRET, owned: true, bandId: "acc_new_band" }),
    );

    expect(jarDoc()["ownerUid"]).toBe(OTHER_OWNER);
    expect(jarDoc()["bandId"]).toBe("acc_new_band");
  });

  it("a reader (non-owned) claim joins readerUids and touches neither ownerUid nor bandId", async () => {
    // The anonymous-transport claim every attach performs: the owner's
    // route must survive any number of them.
    seedOwnedJar({ bandId: BAND });

    await claimJarHandler(signedIn("uid_reader", { jarId: JAR_ID, secret: SECRET }));

    expect(jarDoc()["readerUids"]).toEqual([OWNER, "uid_reader"]);
    expect(jarDoc()["ownerUid"]).toBe(OWNER);
    expect(jarDoc()["bandId"]).toBe(BAND);
  });

  it("an unowned jar claimed by a reader stays routeless — local jars never acquire a route", async () => {
    seedOwnedJar({ ownerUid: null, readerUids: [] });

    await claimJarHandler(signedIn("uid_anon", { jarId: JAR_ID, secret: SECRET }));

    expect(jarDoc()["ownerUid"]).toBeNull();
    expect("bandId" in jarDoc()).toBe(false);
  });
});

describe("setJarRequests quota", () => {
  it("spends the per-uid jar-requests bucket at 720/hour", async () => {
    seedOwnedJar();

    await setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true }, nowSec()));

    expect(bumpQuota).toHaveBeenCalledTimes(1);
    const [, key, , limit] = bumpQuota.mock.calls[0]!;
    expect(key).toBe(`jar-requests-${OWNER}`);
    expect(limit).toBe(720);
  });

  it("over quota is resource-exhausted and writes nothing", async () => {
    seedOwnedJar();
    bumpQuota.mockResolvedValue(false);

    await expect(
      setJarRequestsHandler(signedIn(OWNER, { jarId: JAR_ID, open: true }, nowSec())),
    ).rejects.toMatchObject({ code: "resource-exhausted" });

    expect(live()).toBeUndefined();
  });
});
