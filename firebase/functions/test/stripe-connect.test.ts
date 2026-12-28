/// stripeConnect refuses every key: the message an older app shows, and
/// nothing kept, sent or logged. A stored key is not touched by it.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { docs, resetDocs } from "./fake-firestore";

vi.mock("../src/store", async (original) => {
  const { fakeDb } = await import("./fake-firestore");
  return { ...(await original<object>()), db: () => fakeDb };
});

import { stripeConnectHandler } from "../src/stripe-connect";

// Assembled, never written whole (see stripe-api.test.ts).
const key = (mode: string) => `rk_${mode}_51${"Refused"}BCDEFGHJKLMNPQRSTUVWXYZ0123`;
const UID = "uid_artist";
const BAND = "acc_m3k9zq1a2b3c";
const fetchSpy = vi.fn();

const connect = (data: unknown, provider = "google.com") => stripeConnectHandler({
  auth: { uid: UID, token: { auth_time: Date.now() / 1000, firebase: { sign_in_provider: provider } } }, data,
} as never);

beforeEach(() => {
  resetDocs();
  fetchSpy.mockClear();
  vi.stubGlobal("fetch", fetchSpy);
  docs.set(`users/${UID}/bands/${BAND}`, { name: "The Midnight Foxes" });
  docs.set("stripeConnections/stored", { uid: UID, bandId: BAND, key: "sealed" });
});

describe("stripeConnect", () => {
  it.each([
    ["a live key", { bandId: BAND, key: key("live") }, "google.com"],
    ["a test key", { bandId: BAND, key: key("test") }, "google.com"],
    ["a guest's key", { bandId: BAND, key: key("live") }, "anonymous"],
    ["a replaced key", { bandId: BAND, key: key("live"), paymentLinkId: "plink_1", retirePreviousLink: true }, "google.com"],
    ["nothing", undefined, "google.com"],
  ])("refuses %s and keeps nothing (scenario 31)", async (_name, data, provider) => {
    const logs = (["log", "warn", "error"] as const).map((level) => vi.spyOn(console, level));
    const before = JSON.stringify([...docs]);
    await expect(connect(data, provider)).rejects.toMatchObject({
      code: "failed-precondition", message: "This version of live.tips is too old to connect Stripe. Reload the page and try again.", details: { reason: "update-app" },
    });
    expect(JSON.stringify([...docs])).toBe(before);
    expect(fetchSpy).not.toHaveBeenCalled();
    for (const log of logs) expect(log).not.toHaveBeenCalled();
  });

  it("asks for a sign-in first", async () => {
    await expect(stripeConnectHandler({ data: {} } as never)).rejects.toMatchObject({ code: "unauthenticated" });
  });
});
