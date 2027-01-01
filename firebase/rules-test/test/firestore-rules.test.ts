/**
 * The Firestore rules perimeter (issue #60).
 *
 * The Flutter app talks to Firestore directly, so `firebase/firestore.rules`
 * is the ENTIRE authorization boundary. The Flutter and functions suites run
 * on fake_cloud_firestore, which enforces no rules — so a rule that opens a
 * door ships green. This suite loads the REAL rules file against the Firestore
 * emulator and proves the perimeter, denial by denial.
 *
 * The value is in the denials: `assertFails` is the guard, `assertSucceeds`
 * only proves the door the owner needs is not welded shut. When you edit
 * firestore.rules, this is the net that catches a regression before CI's
 * `--force` deploy ships it.
 *
 * Run:  cd firebase/rules-test && npm test
 */
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestContext,
  type RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch,
  type Firestore,
} from "firebase/firestore";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";

// The two artists whose separation is the whole game. UID_A owns everything
// seeded below; UID_B is a different signed-in artist — every one of B's
// reaches into A's tree must fail.
const UID_A = "artist_a";
const UID_B = "artist_b";
// The anonymous uid the relay signs in as for a no-account artist. It is a
// real (authenticated) principal, but only ever a jar reader.
const UID_RELAY = "relay_anon_uid";

// Paths under A's tree. Kept as constants so the subcollection coverage is
// legible at a glance — the classic miss is guarding the parent and forgetting
// a child, so every subtree the rules name explicitly is listed here.
const A_ROOT = `users/${UID_A}`;
const A_BAND = `users/${UID_A}/bands/band1`;
const A_BAND_SECRET = `users/${UID_A}/bands/band1/secrets/v1`;
const A_SESSION_TIP = `users/${UID_A}/bands/band1/sessions/sess1/tips/tip1`;
const A_RELAY_TIP = `users/${UID_A}/bands/band1/relayTips/rt1`;
const A_STRIPE_TIP = `users/${UID_A}/bands/band1/stripeTips/st1`;
const A_SETTINGS = `users/${UID_A}/settings/app`;
const A_LIVE = `users/${UID_A}/live/current`;
const A_DEVICE = `users/${UID_A}/devices/dev1`;
const A_NOTIFICATION = `users/${UID_A}/notifications/n1`;
const A_PRIVATE_SECURITY = `users/${UID_A}/private/security`;
const A_PRIVATE_STRIPE = `users/${UID_A}/private/stripe`;
const A_KEY_TRANSFER = `users/${UID_A}/keyTransfers/0123456789abcdef0123456789abcdef`;

// Top-level collections.
const JAR = "jars/jar1";
const JAR_PENDING_TIP = "jars/jar1/pendingTips/pt1";
const JAR_PRIVATE = "jars/jar1/private/auth";
const LINK_CODE = "linkCodes/lc1";
const RATE_LIMIT = "rateLimits/salted-hash";
const ACCOUNT_DELETION = `accountDeletions/${UID_A}`;
const STRIPE_CONNECTION = "stripeConnections/conn1";
const PROCESSED_EVENT = "processedEvents/evt_1";
const RETENTION_STATE = "retentionState/tips";

let testEnv: RulesTestEnvironment;

/** A signed-in artist context, optionally with a chosen auth_time (seconds). */
function authed(uid: string, authTimeSec?: number): Firestore {
  const ctx: RulesTestContext =
    authTimeSec === undefined
      ? testEnv.authenticatedContext(uid)
      : testEnv.authenticatedContext(uid, { auth_time: authTimeSec });
  // rules-unit-testing declares firestore() as the compat type but returns a
  // modular Firestore at runtime (its own docs pass it to modular doc()/get()).
  return ctx.firestore() as unknown as Firestore;
}

/** An unauthenticated (no request.auth) context. */
function anon(): Firestore {
  return testEnv.unauthenticatedContext().firestore() as unknown as Firestore;
}

/** Seed a document past the rules (the server's job in production). */
async function seed(path: string, data: Record<string, unknown>): Promise<void> {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), path), data);
  });
}

beforeAll(async () => {
  const host = process.env.FIRESTORE_EMULATOR_HOST ?? "127.0.0.1:8080";
  const [hostname, port] = host.split(":");
  testEnv = await initializeTestEnvironment({
    projectId: "demo-livetips-rules",
    firestore: {
      // Load the REAL perimeter, not a copy. This path is the whole point.
      rules: readFileSync(resolve(process.cwd(), "../firestore.rules"), "utf8"),
      host: hostname,
      port: Number(port),
    },
  });
});

afterAll(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

describe("cross-account isolation: artist B is locked out of artist A's tree", () => {
  it("denies B read on every A subtree the rules name (parent AND children)", async () => {
    const db = authed(UID_B);
    // Every path A's rules match explicitly — a rule that guards the parent
    // and forgets a subcollection would let one of these through.
    for (const path of [
      A_ROOT,
      A_BAND,
      A_BAND_SECRET,
      A_SESSION_TIP,
      A_RELAY_TIP,
      A_STRIPE_TIP,
      A_SETTINGS,
      A_LIVE,
      A_DEVICE,
      A_NOTIFICATION,
      A_PRIVATE_SECURITY,
      A_PRIVATE_STRIPE,
      A_KEY_TRANSFER,
    ]) {
      await assertFails(getDoc(doc(db, path)));
    }
  });

  it("denies B write on every A subtree", async () => {
    const db = authed(UID_B);
    for (const path of [
      A_ROOT,
      A_BAND,
      A_BAND_SECRET,
      A_SESSION_TIP,
      A_RELAY_TIP,
      A_STRIPE_TIP,
      A_SETTINGS,
      A_LIVE,
      A_NOTIFICATION,
      A_PRIVATE_SECURITY,
      A_PRIVATE_STRIPE,
      A_KEY_TRANSFER,
    ]) {
      await assertFails(setDoc(doc(db, path), { hijacked: true }));
    }
  });

  it("denies B the deeply-nested band doc (the recursive-wildcard OR-trap ward)", async () => {
    const db = authed(UID_B);
    const deep = `users/${UID_A}/bands/band1/sessions/s/tips/t/anything/x/more/y`;
    await assertFails(getDoc(doc(db, deep)));
    await assertFails(setDoc(doc(db, deep), { x: 1 }));
  });
});

describe("owner access: A's own doors are open (not welded shut)", () => {
  it("refuses a plaintext Stripe key from its own owner, without blocking the rest of the doc", async () => {
    const secrets = doc(authed(UID_A), A_BAND_SECRET);
    await assertFails(setDoc(secrets, { stripeKey: "k1", relaySecret: "r" }));
    await assertSucceeds(setDoc(secrets, { relaySecret: "r" }));
    await assertFails(setDoc(secrets, { stripeKey: "k1" }, { merge: true }));

    // A key from before, not sealed yet: the neighbours stay writable, the key
    // may be removed (an old build's disconnect), but not replaced.
    await seed(A_BAND_SECRET, { stripeKey: "k1", relaySecret: "r" });
    await assertSucceeds(setDoc(secrets, { relaySecret: "r2" }, { merge: true }));
    await assertFails(setDoc(secrets, { stripeKey: "k2" }, { merge: true }));
    await assertSucceeds(
      setDoc(secrets, { stripeKey: deleteField(), stripeKeyDeletedAtMs: 1 }, { merge: true }),
    );
  });

  it("accepts the country of a profile and the choice of the new flow", async () => {
    const db = authed(UID_A);
    await assertSucceeds(
      setDoc(doc(db, A_BAND), { name: "Foxes", createdAtMs: 1, country: "FI" }, { merge: true }),
    );
    await assertSucceeds(
      setDoc(doc(db, `users/${UID_A}/settings/flow`), { flow: "new" }, { merge: true }),
    );
    await assertFails(getDoc(doc(authed(UID_B), `users/${UID_A}/settings/flow`)));
  });

  it("lets A read and write its own profile, bands, settings and live doc", async () => {
    const db = authed(UID_A);
    await assertSucceeds(setDoc(doc(db, A_ROOT), { displayName: "A" }));
    await assertSucceeds(getDoc(doc(db, A_ROOT)));
    await assertSucceeds(setDoc(doc(db, A_BAND), { name: "band" }));
    await assertSucceeds(getDoc(doc(db, A_BAND)));
    await assertSucceeds(setDoc(doc(db, A_BAND_SECRET), { hash: "x" }));
    await assertSucceeds(setDoc(doc(db, A_SETTINGS), { theme: "dark" }));
    await assertSucceeds(setDoc(doc(db, A_LIVE), { running: true }));
  });

  it("lets A read its own revocation watermark (private/security) but never write it", async () => {
    const db = authed(UID_A);
    // Read is granted to the owner — they may see when their sessions were cut.
    await assertSucceeds(getDoc(doc(db, A_PRIVATE_SECURITY)));
    // Write is `if false` for EVERYONE, the owner included: the watermark is
    // function-owned, or a stolen phone could launder its own revocation away.
    await assertFails(setDoc(doc(db, A_PRIVATE_SECURITY), { sessionsValidAfterMs: 0 }));
  });

  it("denies A its own private/stripe pointer (only private/security is readable)", async () => {
    const db = authed(UID_A);
    // The rules deliberately dropped the {document=**} read grant under
    // private/ — anything but private/security falls to default deny, so the
    // Stripe custody path has no client edge, the owner's included.
    await assertFails(getDoc(doc(db, A_PRIVATE_STRIPE)));
    await assertFails(setDoc(doc(db, A_PRIVATE_STRIPE), { anything: true }));
  });
});

describe("client-writable tips: only the owner, only onto their own tree", () => {
  it("lets A create tips/relayTips/stripeTips under its own band", async () => {
    const db = authed(UID_A);
    await assertSucceeds(setDoc(doc(db, A_SESSION_TIP), { amount: 500 }));
    await assertSucceeds(setDoc(doc(db, A_RELAY_TIP), { amount: 500 }));
    await assertSucceeds(setDoc(doc(db, A_STRIPE_TIP), { amount: 500 }));
  });

  it("denies B creating a tip on A's tree (no fake-tip injection cross-account)", async () => {
    const db = authed(UID_B);
    await assertFails(setDoc(doc(db, A_SESSION_TIP), { amount: 500 }));
    await assertFails(setDoc(doc(db, A_RELAY_TIP), { amount: 500 }));
    await assertFails(setDoc(doc(db, A_STRIPE_TIP), { amount: 500 }));
  });
});

describe("anonymous and unauthenticated callers are denied", () => {
  it("denies an unauthenticated caller A's tree and every top-level collection", async () => {
    const db = anon();
    for (const path of [A_ROOT, A_BAND, A_DEVICE, A_PRIVATE_SECURITY, JAR, LINK_CODE]) {
      await assertFails(getDoc(doc(db, path)));
    }
    await assertFails(setDoc(doc(db, A_ROOT), { x: 1 }));
  });

  it("denies the relay's anonymous uid any A-tree access (it is only a jar reader)", async () => {
    const db = authed(UID_RELAY);
    await assertFails(getDoc(doc(db, A_ROOT)));
    await assertFails(getDoc(doc(db, A_BAND)));
    await assertFails(getDoc(doc(db, A_DEVICE)));
  });
});

describe("jars: fake-tip injection is impossible from a client", () => {
  beforeEach(async () => {
    await seed(JAR, { ownerUid: UID_A, readerUids: [UID_RELAY] });
    await seed(JAR_PENDING_TIP, { amount: 500 });
    await seed(JAR_PRIVATE, { secretHash: "x" });
  });

  it("reads the jar for the owner and linked readers, denies everyone else", async () => {
    await assertSucceeds(getDoc(doc(authed(UID_A), JAR))); // owner
    await assertSucceeds(getDoc(doc(authed(UID_RELAY), JAR))); // linked reader
    await assertFails(getDoc(doc(authed(UID_B), JAR))); // stranger
    await assertFails(getDoc(doc(anon(), JAR))); // unauthenticated
  });

  it("denies ALL client writes to a jar (write is `if false`), owner included", async () => {
    await assertFails(setDoc(doc(authed(UID_A), JAR), { ownerUid: UID_A, readerUids: [] }));
    await assertFails(setDoc(doc(authed(UID_B), JAR), { ownerUid: UID_B }));
    await assertFails(updateDoc(doc(authed(UID_A), JAR), { readerUids: [UID_B] }));
  });

  it("denies pendingTips create and update to every client (only the tip function stages)", async () => {
    // create: a client forging a $500 tip into someone's jar.
    await assertFails(setDoc(doc(authed(UID_A), "jars/jar1/pendingTips/forged"), { amount: 500 }));
    await assertFails(setDoc(doc(authed(UID_RELAY), "jars/jar1/pendingTips/forged"), { amount: 500 }));
    await assertFails(setDoc(doc(authed(UID_B), "jars/jar1/pendingTips/forged"), { amount: 500 }));
    // update: editing a staged tip in place.
    await assertFails(updateDoc(doc(authed(UID_A), JAR_PENDING_TIP), { amount: 999999 }));
  });

  it("lets owner and reader read+delete a pending tip (delivery IS deletion), denies strangers", async () => {
    await assertSucceeds(getDoc(doc(authed(UID_A), JAR_PENDING_TIP)));
    await assertSucceeds(getDoc(doc(authed(UID_RELAY), JAR_PENDING_TIP)));
    await assertFails(getDoc(doc(authed(UID_B), JAR_PENDING_TIP)));
    await assertFails(getDoc(doc(anon(), JAR_PENDING_TIP)));
    // A stranger cannot delete a tip out from under the artist.
    await assertFails(deleteDoc(doc(authed(UID_B), JAR_PENDING_TIP)));
    // The owner clears it once shown.
    await assertSucceeds(deleteDoc(doc(authed(UID_A), JAR_PENDING_TIP)));
  });

  it("denies jars/*/private/* (secret hash + rate state) to every principal, owner included", async () => {
    for (const db of [authed(UID_A), authed(UID_RELAY), authed(UID_B), anon()]) {
      await assertFails(getDoc(doc(db, JAR_PRIVATE)));
      await assertFails(setDoc(doc(db, JAR_PRIVATE), { secretHash: "y" }));
    }
  });
});

describe("devices: the kill switch's teeth cannot be laundered", () => {
  it("lets a create declare revoked:false with no revokedAtMs", async () => {
    const db = authed(UID_A);
    await assertSucceeds(
      setDoc(doc(db, "users/artist_a/devices/new"), {
        name: "iPhone",
        revoked: false,
        createdAtMs: 1,
      }),
    );
  });

  it("denies a create that tries to be born revoked:true or to carry revokedAtMs", async () => {
    const db = authed(UID_A);
    await assertFails(
      setDoc(doc(db, "users/artist_a/devices/evil1"), { name: "x", revoked: true }),
    );
    await assertFails(
      setDoc(doc(db, "users/artist_a/devices/evil2"), {
        name: "x",
        revoked: false,
        revokedAtMs: 123,
      }),
    );
    // A create that omits `revoked` entirely fails the `revoked == false` pin.
    await assertFails(setDoc(doc(db, "users/artist_a/devices/evil3"), { name: "x" }));
  });

  it("lets an update touch benign fields but change neither revoked nor revokedAtMs", async () => {
    await seed(A_DEVICE, { name: "old", revoked: false, createdAtMs: 1 });
    const db = authed(UID_A);
    await assertSucceeds(updateDoc(doc(db, A_DEVICE), { name: "renamed", lastSeenAtMs: 2 }));
  });

  it("lets the app register and drop its push token (fcmToken is a benign field)", async () => {
    await seed(A_DEVICE, { name: "d", revoked: false, createdAtMs: 1 });
    const db = authed(UID_A);
    await assertSucceeds(
      updateDoc(doc(db, A_DEVICE), { fcmToken: "tok", fcmTokenAtMs: 2, locale: "de" }),
    );
    await assertSucceeds(updateDoc(doc(db, A_DEVICE), { fcmToken: deleteField(), fcmTokenAtMs: deleteField() }));
    // But the token write cannot smuggle a revocation flip along.
    await assertFails(updateDoc(doc(db, A_DEVICE), { fcmToken: "tok2", revoked: true }));
  });

  it("lets the app say that it signed out and take it back, which readmits no revoked device", async () => {
    await seed(A_DEVICE, { name: "d", revoked: false, createdAtMs: 1 });
    const db = authed(UID_A);
    await assertSucceeds(updateDoc(doc(db, A_DEVICE), { signedOut: true }));
    await assertSucceeds(updateDoc(doc(db, A_DEVICE), { signedOut: deleteField() }));
    await seed(A_DEVICE, { name: "d", revoked: true, revokedAtMs: 3, signedOut: true });
    await assertFails(updateDoc(doc(db, A_DEVICE), { signedOut: deleteField(), revoked: false }));
  });

  it("denies an update that flips revoked or stamps revokedAtMs (self-unrevoke)", async () => {
    await seed(A_DEVICE, { name: "old", revoked: false, createdAtMs: 1 });
    const db = authed(UID_A);
    await assertFails(updateDoc(doc(db, A_DEVICE), { revoked: true }));
    await assertFails(updateDoc(doc(db, A_DEVICE), { revokedAtMs: 999 }));
  });

  it("denies a revoked device laundering itself back to false via update", async () => {
    // A stolen phone that revokeAllOtherDevices marked revoked:true must not be
    // able to write itself back to false.
    await seed(A_DEVICE, { name: "stolen", revoked: true, revokedAtMs: 100, createdAtMs: 1 });
    const db = authed(UID_A);
    await assertFails(updateDoc(doc(db, A_DEVICE), { revoked: false }));
    await assertFails(updateDoc(doc(db, A_DEVICE), { revoked: false, revokedAtMs: null }));
  });

  it("denies client delete (no delete-and-recreate to shed a revocation)", async () => {
    await seed(A_DEVICE, { name: "d", revoked: true, revokedAtMs: 100, createdAtMs: 1 });
    await assertFails(deleteDoc(doc(authed(UID_A), A_DEVICE)));
  });
});

describe("notifications: the server appends, the owner may clear", () => {
  it("lets A read and DELETE its own feed entries (the trash + clear-all)", async () => {
    await seed(A_NOTIFICATION, { kind: "tip", amountMinor: 500, createdAtMs: 1 });
    await assertSucceeds(getDoc(doc(authed(UID_A), A_NOTIFICATION)));
    await assertSucceeds(deleteDoc(doc(authed(UID_A), A_NOTIFICATION)));
  });

  it("denies every client create/edit, A's included — no ringing one's own bell", async () => {
    await seed(A_NOTIFICATION, { kind: "tip", amountMinor: 500, createdAtMs: 1 });
    await assertFails(setDoc(doc(authed(UID_A), `users/${UID_A}/notifications/forged`), { kind: "tip" }));
    await assertFails(updateDoc(doc(authed(UID_A), A_NOTIFICATION), { amountMinor: 999 }));
  });

  it("denies B and anonymous principals A's feed entirely, deletes included", async () => {
    await seed(A_NOTIFICATION, { kind: "tip", amountMinor: 500, createdAtMs: 1 });
    await assertFails(getDoc(doc(authed(UID_B), A_NOTIFICATION)));
    await assertFails(getDoc(doc(anon(), A_NOTIFICATION)));
    await assertFails(deleteDoc(doc(authed(UID_B), A_NOTIFICATION)));
  });
});

describe("revocation watermark: an ID token minted before the cut loses the subtree", () => {
  const WATERMARK_MS = 2_000_000_000_000; // some instant
  const BEFORE_SEC = 1_000_000_000; // *1000 = 1e12 ms  < watermark
  const AFTER_SEC = 3_000_000_000; // *1000 = 3e12 ms  >= watermark

  it("allows the owner's subtree when there is NO security doc (short-circuit on exists())", async () => {
    // No watermark seeded → notRevoked short-circuits true.
    await assertSucceeds(getDoc(doc(authed(UID_A, BEFORE_SEC), A_ROOT)));
  });

  it("denies the whole subtree for a token minted before the watermark", async () => {
    await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: WATERMARK_MS });
    const stale = authed(UID_A, BEFORE_SEC);
    await assertFails(getDoc(doc(stale, A_ROOT)));
    await assertFails(getDoc(doc(stale, A_BAND)));
    await assertFails(setDoc(doc(stale, A_SETTINGS), { theme: "x" }));
    await assertFails(getDoc(doc(stale, A_DEVICE)));
  });

  it("allows the subtree for a token minted at/after the watermark", async () => {
    await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: WATERMARK_MS });
    const fresh = authed(UID_A, AFTER_SEC);
    await assertSucceeds(getDoc(doc(fresh, A_ROOT)));
    await assertSucceeds(getDoc(doc(fresh, A_BAND)));
  });
});

describe("the session's own fields against the account's watermark", () => {
  const PRESSED = 2_000_000_000_000;
  const NEW_SEC = 3_000_000_000;
  const OLD_SEC = 1_000_000_000;
  const TRANSFER = `users/${UID_A}/keyTransfers/abcdefghijklmnopqrstuvwx`;

  /** A's session: a new auth_time and [provider], plus [claims]. */
  function session(claims: Record<string, unknown> = {}, provider?: string): Firestore {
    return testEnv.authenticatedContext(UID_A, {
      auth_time: NEW_SEC,
      ...(provider === undefined ? {} : { firebase: { sign_in_provider: provider } }),
      ...claims,
    } as never).firestore() as unknown as Firestore;
  }

  /** What an owner reads and deletes, and what an owner writes. */
  async function everything(db: Firestore, expected: typeof assertFails | typeof assertSucceeds) {
    for (const path of [
      A_ROOT, A_BAND, A_BAND_SECRET, A_SESSION_TIP, A_RELAY_TIP, A_STRIPE_TIP, A_SETTINGS, A_LIVE, A_DEVICE,
      A_NOTIFICATION, A_KEY_TRANSFER, A_PRIVATE_SECURITY, LINK_CODE, JAR, JAR_PENDING_TIP,
    ]) {
      await expected(getDoc(doc(db, path)));
    }
    await expected(getDocs(collection(db, "jars/jar1/pendingTips")));
    await expected(setDoc(doc(db, A_SETTINGS), { theme: "x" }));
    await expected(setDoc(doc(db, A_LIVE), { active: true }));
    await expected(updateDoc(doc(db, A_DEVICE), { name: "renamed" }));
    await expected(setDoc(doc(db, TRANSFER), { deviceId: "dev1", bandId: "band1", createdAt: serverTimestamp() }));
    for (const path of [A_NOTIFICATION, A_BAND, JAR_PENDING_TIP]) await expected(deleteDoc(doc(db, path)));
  }
  const refused = (db: Firestore) => everything(db, assertFails);
  const allowed = (db: Firestore) => everything(db, assertSucceeds);

  beforeEach(async () => {
    for (const path of [A_ROOT, A_BAND, A_BAND_SECRET, A_SESSION_TIP, A_RELAY_TIP, A_STRIPE_TIP, A_SETTINGS, A_LIVE, A_NOTIFICATION]) {
      await seed(path, { a: 1 });
    }
    await seed(A_DEVICE, { name: "d", revoked: false, createdAtMs: 1 });
    await seed(A_KEY_TRANSFER, { deviceId: "dev1", bandId: "band1", createdAt: Timestamp.now() });
    await seed(LINK_CODE, { uid: UID_A, status: "pending" });
    // An owner is in readerUids, too, as createJar leaves it.
    await seed(JAR, { ownerUid: UID_A, readerUids: [UID_A, UID_RELAY] });
    await seed(JAR_PENDING_TIP, { amount: 500 });
    await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: PRESSED, seenRequiredAfterMs: PRESSED });
  });

  for (const [name, seenValidAfterMs] of [["equal to", PRESSED], ["higher than", PRESSED + 1]] as const) {
    it(`allows a number ${name} the account's`, () => allowed(session({ seenValidAfterMs })));
  }

  for (const [name, seenValidAfterMs] of [
    ["a number older than the account's", PRESSED - 1], ["0", 0], ["a text", String(PRESSED)], ["true", true],
  ] as const) {
    it(`denies ${name}, whatever the provider`, async () => {
      for (const provider of ["custom", "google.com", "anonymous"]) await refused(session({ seenValidAfterMs }, provider));
    });
  }

  it("denies an old auth_time with the account's number", () =>
    refused(session({ seenValidAfterMs: PRESSED, auth_time: OLD_SEC })));

  for (const provider of ["google.com", "apple.com", "anonymous"]) {
    it(`allows a session without a number from ${provider}`, () => allowed(session({}, provider)));
    it(`denies it with an old auth_time: ${provider}`, () => refused(session({ auth_time: OLD_SEC }, provider)));
  }

  for (const provider of ["custom", "password"]) {
    it(`denies a session without a number from ${provider}`, () => refused(session({}, provider)));

    for (const [name, other] of [["no", {}], ["an older", { seenRequiredAfterMs: PRESSED - 5000 }]] as const) {
      it(`allows it when the account has ${name} seenRequiredAfterMs: ${provider}`, async () => {
        await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: PRESSED, ...other });
        await allowed(session({}, provider));
      });
      it(`denies it with an old auth_time when the account has ${name} seenRequiredAfterMs: ${provider}`, async () => {
        await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: PRESSED, ...other });
        await refused(session({ auth_time: OLD_SEC }, provider));
      });
    }
  }

  for (const [name, claims] of [["with a number", { seenValidAfterMs: 0 }], ["without one", {}]] as const) {
    it(`allows a session ${name} on an account without a watermark`, async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await deleteDoc(doc(ctx.firestore(), A_PRIVATE_SECURITY));
      });
      await allowed(session(claims));
    });
  }

  describe("on an account with a list of sign-in methods", () => {
    const listed = (signInMethods: object, seenRequiredAfterMs = PRESSED) =>
      seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: PRESSED, seenRequiredAfterMs, signInMethods });
    const by = (provider: string, identities?: object, claims = {}) =>
      session({ firebase: { sign_in_provider: provider, ...(identities && { identities }) }, ...claims });
    const GOOGLE = { "google.com": ["g-1"] };
    const APPLE = { "apple.com": ["a-1"] };

    beforeEach(() => listed({ google: { id: "g-1", sinceMs: NEW_SEC * 1000 } }));

    it("allows the kept account from the second it was kept", () => allowed(by("google.com", GOOGLE)));
    it("allows a kept Apple account", async () => {
      await listed({ apple: { id: "a-1", sinceMs: PRESSED } });
      await allowed(by("apple.com", APPLE));
    });
    it("allows a session of our server, whatever is linked, also with an empty list", async () => {
      await allowed(by("custom", { "google.com": ["g-2"] }, { seenValidAfterMs: PRESSED }));
    });
    it("allows a session of our server with an empty list", async () => {
      await listed({});
      await allowed(by("custom", undefined, { seenValidAfterMs: PRESSED }));
    });

    for (const [name, provider, identities, claims] of [
      ["another id", "google.com", { "google.com": ["g-2"] }, {}],
      ["no id of its kind", "google.com", APPLE, {}],
      ["an empty list of ids", "google.com", { "google.com": [] }, {}],
      ["no ids", "google.com", undefined, {}],
      ["a kind that is not on the list", "apple.com", { ...GOOGLE, ...APPLE }, {}],
      ["the kept id, signed in before it was kept", "google.com", GOOGLE, { auth_time: NEW_SEC - 1 }],
      ["a guest", "anonymous", {}, {}],
      ["a password", "password", {}, {}],
      ["a password with the kept id", "password", GOOGLE, {}],
    ] as const) {
      it(`denies ${name}`, async () => {
        await listed({ google: { id: "g-1", sinceMs: NEW_SEC * 1000 } }, 0);
        await refused(by(provider, identities, claims));
      });
    }

    for (const [name, methods] of [
      ["only Apple", { apple: { id: "a-1", sinceMs: PRESSED } }],
      ["another Google", { google: { id: "g-1", sinceMs: PRESSED } }],
      ["Apple and another Google", { apple: { id: "a-1", sinceMs: PRESSED }, google: { id: "g-1", sinceMs: PRESSED } }],
    ] as const) {
      it(`denies a new sign-in with a Google account that is not on the list: it has ${name}`, async () => {
        await listed(methods);
        await refused(by("google.com", { "google.com": ["g-2"], ...APPLE }, { auth_time: NEW_SEC + 60 }));
      });
    }
    it("allows the same sign-in on an account without a list", async () => {
      await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: PRESSED, seenRequiredAfterMs: PRESSED });
      await allowed(by("google.com", { "google.com": ["g-2"], ...APPLE }, { auth_time: NEW_SEC + 60 }));
    });

    it("denies every Google and Apple account when the list is empty", async () => {
      await listed({});
      await refused(by("google.com", GOOGLE));
      await refused(by("apple.com", APPLE));
    });
    it("still asks a session of our server for its number", () =>
      refused(by("custom", GOOGLE, { seenValidAfterMs: PRESSED - 1 })));
  });

  it("asks no account for a reader of a tip page: a page without an owner, or of somebody else", async () => {
    for (const page of [{ ownerUid: null }, {}, { ownerUid: UID_B }]) {
      await seed(JAR, { ...page, readerUids: [UID_A] });
      await seed(JAR_PENDING_TIP, { amount: 500 });
      const db = session({ seenValidAfterMs: 0, auth_time: OLD_SEC });
      await assertSucceeds(getDoc(doc(db, JAR)));
      await assertSucceeds(getDoc(doc(db, JAR_PENDING_TIP)));
      await assertSucceeds(getDocs(collection(db, "jars/jar1/pendingTips")));
      await assertSucceeds(deleteDoc(doc(db, JAR_PENDING_TIP)));
    }
  });

  it("denies a tip page to somebody who is neither its owner nor a reader", async () => {
    await seed(JAR, { ownerUid: null, readerUids: [UID_RELAY] });
    await assertFails(getDoc(doc(session({ seenValidAfterMs: PRESSED }), JAR)));
    await assertFails(getDoc(doc(session({ seenValidAfterMs: PRESSED }), JAR_PENDING_TIP)));
  });
});

describe("list vs get: single-document rules do not permit an open query", () => {
  beforeEach(async () => {
    await seed(JAR, { ownerUid: UID_A, readerUids: [] });
    await seed(LINK_CODE, { uid: UID_A, status: "pending" });
  });

  it("denies an unconstrained list where the rule means a single-doc read", async () => {
    const db = authed(UID_A);
    // jars.read is gated on resource.data — you may fetch a jar you own, never
    // enumerate the collection.
    await assertFails(getDocs(collection(db, "jars")));
    // linkCodes.read is gated on resource.data.uid — same story.
    await assertFails(getDocs(collection(db, "linkCodes")));
  });

  it("allows a get of a link code you own, denies a stranger and all writes", async () => {
    await assertSucceeds(getDoc(doc(authed(UID_A), LINK_CODE)));
    await assertFails(getDoc(doc(authed(UID_B), LINK_CODE)));
    await assertFails(getDoc(doc(anon(), LINK_CODE)));
    await assertFails(setDoc(doc(authed(UID_A), LINK_CODE), { uid: UID_A, status: "hijack" }));
  });
});

describe("keyTransfers: a sealed key passes between two devices of one account", () => {
  const request = () => ({ deviceId: "tablet_1", bandId: "band1", createdAt: serverTimestamp() });
  const SEALED = "q83vEjRWeJCrze8SNFZ4kKvN7xI0VniQq83vEjRWeJA=";
  const minutesAgo = (minutes: number) => Timestamp.fromMillis(Date.now() - minutes * 60_000);

  it("lets A's devices request, seal once, read and delete", async () => {
    const ref = doc(authed(UID_A), A_KEY_TRANSFER);
    await assertSucceeds(setDoc(ref, request()));
    await assertSucceeds(updateDoc(ref, { sealed: SEALED }));
    await assertSucceeds(getDoc(ref));
    await assertFails(updateDoc(ref, { sealed: SEALED.replace("q", "r") }));
    await assertSucceeds(deleteDoc(ref));
    // The other device is still listening when the document goes.
    await assertSucceeds(getDoc(ref));
  });

  it("denies everyone else, and A itself a list of them", async () => {
    await seed(A_KEY_TRANSFER, { deviceId: "tablet_1", bandId: "band1", createdAt: Timestamp.now(), sealed: SEALED });
    for (const db of [authed(UID_B), authed(UID_RELAY), anon()]) {
      const ref = doc(db, A_KEY_TRANSFER);
      await assertFails(getDoc(ref));
      await assertFails(setDoc(ref, request()));
      await assertFails(updateDoc(ref, { sealed: SEALED }));
      await assertFails(deleteDoc(ref));
    }
    await assertFails(getDocs(collection(authed(UID_A), `users/${UID_A}/keyTransfers`)));
  });

  it("denies a request with extra or missing fields, or a time of its own", async () => {
    const ref = doc(authed(UID_A), A_KEY_TRANSFER);
    await assertFails(setDoc(ref, { ...request(), note: "x" }));
    await assertFails(setDoc(ref, { ...request(), sealed: SEALED }));
    await assertFails(setDoc(ref, { deviceId: "tablet_1", createdAt: serverTimestamp() }));
    await assertFails(setDoc(ref, { ...request(), createdAt: Timestamp.fromMillis(Date.now() + 3_600_000) }));
    await assertFails(setDoc(doc(authed(UID_A), `users/${UID_A}/keyTransfers/short`), request()));
  });

  it("denies an answer that changes the request, adds a field or is a readable key", async () => {
    await seed(A_KEY_TRANSFER, { deviceId: "tablet_1", bandId: "band1", createdAt: Timestamp.now() });
    const ref = doc(authed(UID_A), A_KEY_TRANSFER);
    await assertFails(updateDoc(ref, { sealed: SEALED, deviceId: "tablet_2" }));
    await assertFails(updateDoc(ref, { sealed: SEALED, key: "x" }));
    await assertFails(updateDoc(ref, { sealed: `rk_${"test"}_${"A1b2".repeat(20)}` }));
    await assertSucceeds(updateDoc(ref, { sealed: SEALED }));
  });

  it("stops serving after five minutes", async () => {
    await seed(A_KEY_TRANSFER, { deviceId: "tablet_1", bandId: "band1", createdAt: minutesAgo(4) });
    const ref = doc(authed(UID_A), A_KEY_TRANSFER);
    await assertSucceeds(getDoc(ref));
    await seed(A_KEY_TRANSFER, { deviceId: "tablet_1", bandId: "band1", createdAt: minutesAgo(6) });
    await assertFails(getDoc(ref));
    await assertFails(updateDoc(ref, { sealed: SEALED }));
    await assertSucceeds(deleteDoc(ref));
  });

  it("denies a session from before the revocation watermark", async () => {
    await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: Date.now() });
    await assertFails(setDoc(doc(authed(UID_A, 1_000), A_KEY_TRANSFER), request()));
  });
});

describe("server-owned collections are unwritable (and unreadable) by clients", () => {
  const serverOnly = [
    RATE_LIMIT,
    ACCOUNT_DELETION,
    STRIPE_CONNECTION,
    PROCESSED_EVENT,
    RETENTION_STATE,
  ];

  it("denies read and write to rateLimits, accountDeletions, stripeConnections, processedEvents, retentionState", async () => {
    for (const path of serverOnly) {
      // Seed each so the read is a real doc, not an absent one.
      await seed(path, { server: true });
    }
    // Every client principal, including the artist named by accountDeletions/A.
    for (const db of [authed(UID_A), authed(UID_B), anon()]) {
      for (const path of serverOnly) {
        await assertFails(getDoc(doc(db, path)));
        await assertFails(setDoc(doc(db, path), { forged: true }));
      }
    }
  });

  it("denies stripeConnections to the owning artist too (key custody: no client edge, ever)", async () => {
    await seed(STRIPE_CONNECTION, { uid: UID_A, kmsBlob: "wrapped" });
    // Even a doc that names A is closed to A — the KMS-wrapped key never returns
    // to a device.
    await assertFails(getDoc(doc(authed(UID_A), STRIPE_CONNECTION)));
    await assertFails(setDoc(doc(authed(UID_A), STRIPE_CONNECTION), { kmsBlob: "y" }));
  });

  it("denies the catch-all: an unlisted collection is closed to everyone", async () => {
    await seed("someFutureThing/x", { a: 1 });
    await assertFails(getDoc(doc(authed(UID_A), "someFutureThing/x")));
    await assertFails(setDoc(doc(authed(UID_A), "someFutureThing/x"), { a: 2 }));
  });
});

describe("a deleted account: nothing is written back into it", () => {
  // What the devices of the artist write on their own or by a tap, all with a
  // token that is still valid.
  const WRITES: [string, Record<string, unknown>][] = [
    [A_ROOT, { authProvider: "google" }],
    [A_BAND, { name: "New profile" }],
    [A_BAND_SECRET, { relaySecret: "r" }],
    [A_SESSION_TIP, { amount: 500 }],
    [A_RELAY_TIP, { amount: 500 }],
    [A_SETTINGS, { theme: "dark" }],
    [A_LIVE, { active: true }],
    [A_DEVICE, { name: "Casey's laptop", revoked: false, createdAtMs: 1 }],
    [`users/${UID_A}/keyTransfers/abcdefghijklmnopqrstuvwx`,
      { deviceId: "dev1", bandId: "band1", createdAt: serverTimestamp() }],
  ];

  for (const [when, ledger] of [
    ["while the deletion runs", { uid: UID_A, requestedAtMs: 1, done: [], attempts: 0 }],
    ["after it", { uid: UID_A, completedAtMs: 1 }],
  ] as const) {
    it(`refuses every new document ${when}`, async () => {
      await testEnv.clearFirestore();
      const db = authed(UID_A);
      for (const [path, data] of WRITES) await assertSucceeds(setDoc(doc(db, path), data));
      await testEnv.clearFirestore();
      await seed(ACCOUNT_DELETION, ledger);
      for (const [path, data] of WRITES) await assertFails(setDoc(doc(db, path), data));
    });

    it(`refuses changes ${when}, and still lets the owner read and delete`, async () => {
      await seed(ACCOUNT_DELETION, ledger);
      for (const path of [A_ROOT, A_BAND, A_BAND_SECRET, A_SETTINGS, A_LIVE, A_DEVICE]) {
        await seed(path, { name: "old", revoked: false });
        await assertFails(updateDoc(doc(authed(UID_A), path), { name: "new" }));
        await assertSucceeds(getDoc(doc(authed(UID_A), path)));
      }
      await assertSucceeds(deleteDoc(doc(authed(UID_A), A_BAND)));
    });
  }

  it("is about that account only", async () => {
    await seed(ACCOUNT_DELETION, { uid: UID_A, completedAtMs: 1 });
    await assertSucceeds(setDoc(doc(authed(UID_B), `users/${UID_B}/bands/b`), { name: "B" }));
  });

  it("a batch as large as the app's own stays inside the limits of the rules", async () => {
    const db = authed(UID_A);
    await seed(A_PRIVATE_SECURITY, { sessionsValidAfterMs: 0, seenRequiredAfterMs: 1 });
    const batch = writeBatch(db);
    for (let i = 0; i < 400; i++) batch.set(doc(db, `${A_BAND}/relayTips/t${i}`), { amount: i });
    await assertSucceeds(batch.commit());
  });
});
