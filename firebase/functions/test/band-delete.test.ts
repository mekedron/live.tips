/// bandDeleted, beside the trigger that runs for the same deletion
/// (bandSecretsWritten). What must hold: nothing of a deleted band stays, in
/// whichever order the two run; a band that exists again loses nothing; and
/// nobody else's page can be taken down by naming it.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { sealSecret } from "../src/stripe-crypto";
import { docs, resetDocs } from "./fake-firestore";

const { testWrapper } = vi.hoisted(() => ({
  testWrapper: {
    kmsKeyName: "projects/test/locations/x/keyRings/r/cryptoKeys/k",
    wrap: async (dek: Buffer) => Buffer.from(dek),
    unwrap: async (wrapped: Buffer) => Buffer.from(wrapped),
  },
}));
vi.mock("../src/kms", () => ({ kmsKeyWrapper: () => testWrapper }));
vi.mock("firebase-functions/params", () => ({
  defineString: (_name: string, opts?: { default?: string }) => ({ value: () => opts?.default ?? "" }),
  defineSecret: () => ({ value: () => "" }),
}));
vi.mock("../src/store", async (importOriginal) => {
  const { fakeDb: db } = await import("./fake-firestore");
  return { ...(await importOriginal<typeof import("../src/store")>()), db: () => db };
});

import { bandDeletedHandler } from "../src/band-delete";
import { bandSecretsWrittenHandler } from "../src/stripe-custody";

const UID = "uid_artist";
const BAND = "acc_gone";
const KEPT = "acc_kept";
const JAR = "j".repeat(24);
const KEPT_JAR = "k".repeat(24);
const CONN = "c".repeat(24);
const BAND_PATH = `users/${UID}/bands/${BAND}`;
const POINTER = `users/${UID}/private/stripe`;
const KEY = `rk_live_51${"First"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;

let stripe: string[] = [];
/** Runs once, during the first Stripe call. */
let duringStripe: (() => void) | null = null;

const params = { uid: UID, bandId: BAND };
/** The band doc as the event carries it; the app has deleted it by then. */
function deleteBand() {
  const data = docs.get(BAND_PATH) ?? {};
  docs.delete(BAND_PATH);
  docs.delete(`${BAND_PATH}/secrets/v1`);
  return { params, data: { get: (field: string) => data[field] } } as never;
}
const secretsWritten = () => bandSecretsWrittenHandler({ params: { ...params, docId: "v1" } } as never);
const under = (prefix: string) => [...docs.keys()].filter((p) => p.startsWith(prefix));

beforeEach(async () => {
  resetDocs();
  stripe = [];
  duringStripe = null;
  vi.spyOn(console, "log").mockImplementation(() => {});
  vi.spyOn(console, "warn").mockImplementation(() => {});
  vi.stubGlobal("fetch", async (url: string, init?: RequestInit) => {
    stripe.push(`${init?.method} ${String(url).replace("https://api.stripe.com/v1/", "")} ${String(init?.body ?? "")}`.trim());
    duringStripe?.();
    duringStripe = null;
    return new Response("{}", { status: 200 });
  });

  docs.set(`users/${UID}`, { name: "Casey" });
  docs.set(BAND_PATH, { name: "Gone", relayJar: { jarId: JAR } });
  docs.set(`${BAND_PATH}/secrets/v1`, { relaySecret: "s" });
  docs.set(`users/${UID}/bands/${KEPT}`, { name: "Kept", relayJar: { jarId: KEPT_JAR } });
  docs.set(`users/${UID}/bands/${KEPT}/relayTips/t`, { name: "Ada" });
  docs.set(`users/${UID}/notifications/n1`, { bandId: BAND, name: "Ada" });
  docs.set(`users/${UID}/notifications/n2`, { bandId: KEPT, name: "Bo" });
  docs.set("users/uid_other/notifications/n3", { bandId: BAND });
  docs.set(`jars/${JAR}`, { ownerUid: UID, bandId: BAND, readerUids: [UID] });
  docs.set(`jars/${JAR}/private/auth`, { secretHash: "x" });
  docs.set(`jars/${JAR}/pendingTips/p`, { name: "Ada" });
  docs.set(`jars/${KEPT_JAR}`, { ownerUid: UID, bandId: KEPT, readerUids: [UID] });
  docs.set(POINTER, { connections: { [BAND]: CONN, [KEPT]: "x".repeat(24) } });
  docs.set(`stripeConnections/${CONN}`, {
    uid: UID, bandId: BAND, livemode: true, createdAtMs: 1,
    key: await sealSecret(KEY, testWrapper),
    webhookEndpointId: "we_1", webhookSecret: await sealSecret("whsec", testWrapper),
    paymentLinkId: "plink_1Jar",
  });
});

function expectBandGone() {
  expect(under(`jars/${JAR}`)).toEqual([]);
  expect(under(BAND_PATH)).toEqual([]);
  expect(under("stripeConnections/")).toEqual([]);
  expect(docs.get(POINTER)).toEqual({ connections: { [KEPT]: "x".repeat(24) } });
  expect(stripe).toContain("DELETE webhook_endpoints/we_1");
  expect(stripe).toContain("POST payment_links/plink_1Jar active=false");
}

describe("a deleted band", () => {
  it("takes its tip page, its leftovers, its bell entries and its Stripe connection, and nothing else's", async () => {
    const event = deleteBand();
    docs.set(`${BAND_PATH}/sessions/s/tips/t`, { name: "Ada" }); // the session doc itself is gone
    docs.set(`${BAND_PATH}/relayTips/t`, { name: "Ada" });
    await bandDeletedHandler(event);

    expectBandGone();
    expect(under(`users/${UID}/notifications/`)).toEqual([`users/${UID}/notifications/n2`]);
    expect(docs.has("users/uid_other/notifications/n3")).toBe(true);
    expect(docs.has(`jars/${KEPT_JAR}`)).toBe(true);
    expect(docs.has(`users/${UID}/bands/${KEPT}/relayTips/t`)).toBe(true);
  });

  it.each([
    ["bandDeleted first", async (e: never) => { await bandDeletedHandler(e); await secretsWritten(); }],
    ["bandSecretsWritten first", async (e: never) => { await secretsWritten(); await bandDeletedHandler(e); }],
    ["both at once", async (e: never) => { await Promise.all([secretsWritten(), bandDeletedHandler(e)]); }],
  ])("loses its tip link while the key still exists: %s", async (_name, run) => {
    await run(deleteBand());
    expectBandGone();
  });

  it("a second delivery finds nothing to do", async () => {
    const event = deleteBand();
    await bandDeletedHandler(event);
    const before = JSON.stringify([...docs]);
    const calls = stripe.length;
    await bandDeletedHandler(event);
    expect(JSON.stringify([...docs])).toBe(before);
    expect(stripe).toHaveLength(calls);
  });

  it("deletes more bell entries than one batch holds", async () => {
    for (let i = 0; i < 600; i++) docs.set(`users/${UID}/notifications/x${i}`, { bandId: BAND });
    await bandDeletedHandler(deleteBand());
    expect(under(`users/${UID}/notifications/`)).toEqual([`users/${UID}/notifications/n2`]);
  });

  it("after deleteAccount: nothing is created for an account that is gone", async () => {
    const event = deleteBand();
    for (const path of under(`users/${UID}`)) docs.delete(path);
    for (const path of under("jars/")) docs.delete(path);
    await bandDeletedHandler(event); // the connection is still there: the two ran side by side
    await secretsWritten();
    expect(under(`users/${UID}`)).toEqual([]);
    expect(under("stripeConnections/")).toEqual([]);
  });
});

describe("a band that exists again", () => {
  it("loses nothing to a late event", async () => {
    const event = deleteBand();
    docs.set(BAND_PATH, { name: "Back", relayJar: { jarId: JAR } });
    docs.set(`${BAND_PATH}/relayTips/t`, { name: "Ada" });
    const before = JSON.stringify([...docs]);
    await bandDeletedHandler(event);
    expect(JSON.stringify([...docs])).toBe(before);
    expect(stripe).toEqual([]);
  });

  it("recreated half-way through keeps what it has from then on", async () => {
    const event = deleteBand();
    duringStripe = () => {
      docs.set(BAND_PATH, { name: "Back" });
      docs.set(`${BAND_PATH}/relayTips/new`, { name: "Ada" });
    };
    await bandDeletedHandler(event);
    expect(docs.get(BAND_PATH)).toMatchObject({ name: "Back" });
    expect(docs.has(`${BAND_PATH}/relayTips/new`)).toBe(true);
    expect(docs.has(`users/${UID}/notifications/n1`)).toBe(true);
  });
});

describe("the jar named by the deleted doc", () => {
  const run = async (jar: Record<string, unknown>) => {
    docs.set(`jars/${JAR}`, jar);
    await bandDeletedHandler(deleteBand());
    return docs.has(`jars/${JAR}`);
  };

  it("goes when it is a guest's, or was claimed without a band", async () => {
    expect(await run({ ownerUid: null, readerUids: ["uid_transport", UID] })).toBe(false);
    docs.set(BAND_PATH, { relayJar: { jarId: JAR } });
    expect(await run({ ownerUid: UID, readerUids: [UID] })).toBe(false);
  });

  it("stays when it belongs to somebody else: a jarId is public, and the band doc is client-written", async () => {
    expect(await run({ ownerUid: "uid_victim", bandId: "acc_v", readerUids: ["uid_victim"] })).toBe(true);
    docs.set(BAND_PATH, { relayJar: { jarId: JAR } });
    expect(await run({ ownerUid: null, readerUids: ["uid_victim"] })).toBe(true);
  });

  it("stays when it is routed to another band of the same account", async () => {
    expect(await run({ ownerUid: UID, bandId: KEPT, readerUids: [UID] })).toBe(true);
  });
});
