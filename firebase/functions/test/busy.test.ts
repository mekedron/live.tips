/// Which failures a write to a busy document repeats, and for how long.

import type { Firestore } from "firebase-admin/firestore";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { transactOnBusy } from "../src/busy";
import { bumpQuota } from "../src/store";
import { docs, fakeDb, resetDocs } from "./fake-firestore";

const failure = (code: number | string | undefined, message = "x") => Object.assign(new Error(message), { code });
const run = vi.fn<(body: unknown, options: unknown) => Promise<unknown>>();
const store = () => transactOnBusy({ runTransaction: run } as unknown as Firestore, async () => "stored");

beforeEach(() => { vi.useFakeTimers(); run.mockReset(); resetDocs(); });
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); });

it.each([
  ["overtaken", failure(9)],
  ["created meanwhile", failure(6)],
  ["deleted meanwhile", failure(5)],
  ["a lock timed out", failure(10, "Transaction lock timeout.")],
  ["closed by Firestore", failure(3, "3 INVALID_ARGUMENT: Transaction is invalid or closed.")],
  ["not reachable", failure(14)],
])("%s: tries again", async (_, error) => {
  run.mockRejectedValueOnce(error).mockRejectedValueOnce(error).mockResolvedValue("stored");
  const done = store();
  await vi.runAllTimersAsync();
  expect(await done).toBe("stored");
  expect(run).toHaveBeenCalledTimes(3);
  // Its own repeats wait a second and longer.
  expect(run.mock.calls[0]![1]).toEqual({ maxAttempts: 1 });
});

it.each([
  ["a refusal of our own", failure("not-found")],
  ["a request that is wrong", failure(3, "3 INVALID_ARGUMENT: bad path")],
  ["a mistake in the code", new TypeError("x is undefined")],
])("%s: is not repeated", async (_, error) => {
  run.mockRejectedValue(error);
  await expect(store()).rejects.toBe(error);
  expect(run).toHaveBeenCalledTimes(1);
});

it("stops after 15 seconds, with the last failure", async () => {
  run.mockRejectedValue(failure(10));
  const started = Date.now();
  const done = expect(store()).rejects.toMatchObject({ code: 10 });
  await vi.runAllTimersAsync();
  await done;
  expect(Date.now() - started).toBeGreaterThanOrEqual(15_000);
  expect(Date.now() - started).toBeLessThan(16_000);
});

it("fans behind one Wi-Fi: a quota that another one used meanwhile counts both, and keeps its limit", async () => {
  vi.useRealTimers();
  const { runTransaction } = fakeDb;
  vi.spyOn(fakeDb, "runTransaction").mockImplementationOnce((body) => runTransaction(async (tx) => {
    const result = await body(tx);
    docs.set("rateLimits/wifi", { hourBucket: 7, count: 1 });
    return result;
  }));
  const bump = () => bumpQuota(fakeDb as unknown as Firestore, "wifi", 7, 3, 1000);
  expect(await bump()).toBe(true);
  expect(docs.get("rateLimits/wifi")).toMatchObject({ count: 2 });
  expect([await bump(), await bump()]).toEqual([true, false]);
});
