/// scrubOldTips: fan text goes at 24 months and not a day earlier, the books
/// stay, and the run always reaches the docs that are due.

import { beforeEach, describe, expect, it, vi } from "vitest";
import { docs, fakeDb, reads, resetDocs } from "./fake-firestore";
import { FRONTIER_PAGES, PAGE, RECHECK_PAGES, SESSION_PAGE, monthsBefore, runRetention, scrubSessionDoc } from "../src/retention";

const NOW = Date.UTC(2028, 11, 22, 4);
const CUTOFF = Date.UTC(2026, 11, 22, 4);
const BAND = "users/u/bands/b";
const run = (now = NOW) => runRetention(fakeDb as never, now);

const tip = (createdAt: number, over: Record<string, unknown> = {}) => ({
  id: "t", amountMinor: 500, currency: "eur", createdAt, name: "Ada", message: "hi", songId: "s1", songTitle: "Wonderwall", updatedAtMs: createdAt, ...over,
});
const books = (createdAt: number) => {
  const { name: _n, message: _m, ...rest } = tip(createdAt);
  return rest;
};

beforeEach(() => {
  resetDocs();
  vi.spyOn(console, "log").mockImplementation(() => {});
  vi.spyOn(console, "error").mockImplementation(() => {});
});

describe("the cutoff", () => {
  it("is calendar months, and never later than promised when the day does not exist", () => {
    expect(monthsBefore(NOW, 24)).toBe(CUTOFF);
    expect(monthsBefore(Date.UTC(2028, 1, 29), 24)).toBe(Date.UTC(2026, 1, 28));
    expect(monthsBefore(Date.UTC(2027, 2, 31), 1)).toBe(Date.UTC(2027, 1, 28));
    expect(monthsBefore(Date.UTC(2027, 0, 15), 1)).toBe(Date.UTC(2026, 11, 15));
  });
});

describe("tips", () => {
  it.each(["sessions/s/tips", "relayTips"])("%s: name and message go past 24 months, everything else stays", async (where) => {
    docs.set(`${BAND}/${where}/old`, tip(CUTOFF - 1));
    docs.set(`${BAND}/${where}/exactly`, tip(CUTOFF));
    docs.set(`${BAND}/${where}/new`, tip(NOW));
    await run();
    expect(docs.get(`${BAND}/${where}/old`)).toEqual(books(CUTOFF - 1));
    expect(docs.get(`${BAND}/${where}/exactly`)).toEqual(tip(CUTOFF));
    expect(docs.get(`${BAND}/${where}/new`)).toEqual(tip(NOW));
  });

  it("removes a message without a name, and leaves a nameless tip unwritten", async () => {
    const nameless = books(1);
    docs.set(`${BAND}/relayTips/a`, { ...books(1), message: "hi" });
    docs.set(`${BAND}/relayTips/b`, nameless);
    await run();
    expect(docs.get(`${BAND}/relayTips/a`)).toEqual(books(1));
    expect(docs.get(`${BAND}/relayTips/b`)).toBe(nameless); // the same object: no write
  });

  it("touches only an account's own history, whatever else shares the name", async () => {
    docs.set("elsewhere/x/tips/t", tip(1));
    await run();
    expect(docs.get("elsewhere/x/tips/t")).toEqual(tip(1));
  });
});

describe("the tips array of a session doc", () => {
  it("is scrubbed tip by tip: a set across the cutoff keeps its newer names until their time", async () => {
    docs.set(`${BAND}/sessions/s`, { id: "s", startedAt: CUTOFF - 10, bankedMinor: 7, tips: [tip(CUTOFF - 5), tip(CUTOFF + 5)] });
    await run();
    expect(docs.get(`${BAND}/sessions/s`)).toEqual({
      id: "s", startedAt: CUTOFF - 10, bankedMinor: 7, tips: [books(CUTOFF - 5), tip(CUTOFF + 5)],
    });
    await run(NOW + 86_400_000); // behind the frontier by now: the recheck's job
    expect(docs.get(`${BAND}/sessions/s`)!["tips"]).toEqual([books(CUTOFF - 5), books(CUTOFF + 5)]);
  });

  it("leaves a newer session, an empty skeleton and malformed entries alone", async () => {
    const newer = { startedAt: CUTOFF, tips: [tip(CUTOFF)] };
    docs.set(`${BAND}/sessions/new`, newer);
    await run();
    expect(docs.get(`${BAND}/sessions/new`)).toBe(newer);
    expect(scrubSessionDoc({ tips: [] }, CUTOFF)).toBeNull();
    expect(scrubSessionDoc({}, CUTOFF)).toBeNull();
    expect(scrubSessionDoc({ tips: [null, "x", { name: "no date" }] }, CUTOFF)).toBeNull();
  });

  it("does not overwrite a doc that changed after it was read", async () => {
    docs.set(`${BAND}/sessions/s`, { startedAt: 1, tips: [tip(1)] });
    const late = { startedAt: 1, tips: [tip(1), tip(2)] };
    const bulk = vi.spyOn(fakeDb, "bulkWriter").mockImplementationOnce(() => {
      bulk.mockRestore();
      docs.set(`${BAND}/sessions/s`, late);
      return fakeDb.bulkWriter();
    });
    // The recheck of the same run reads it afresh and loses nothing.
    await run();
    expect(docs.get(`${BAND}/sessions/s`)!["tips"]).toEqual([books(1), books(2)]);
  });
});

describe("the bell feed", () => {
  it("drops entries past 24 months and keeps the rest", async () => {
    for (let i = 0; i < PAGE + 5; i++) docs.set(`users/u/notifications/old${i}`, { createdAtMs: CUTOFF - 1, name: "Ada" });
    docs.set("users/u/notifications/exactly", { createdAtMs: CUTOFF, name: "Ada" });
    await run();
    expect([...docs.keys()].filter((p) => p.includes("/notifications/"))).toEqual(["users/u/notifications/exactly"]);
  });
});

describe("the cursors", () => {
  const named = () => [...docs].filter(([p, d]) => p.includes("/relayTips/") && "name" in d).length;
  const pad = (i: number) => String(i).padStart(6, "0");

  it("bounds a run, resumes the next day, and pages through docs with one timestamp", async () => {
    const total = (FRONTIER_PAGES + 2) * PAGE;
    for (let i = 0; i < total; i++) docs.set(`${BAND}/relayTips/${pad(i)}`, tip(1));
    await run();
    expect(named()).toBe(2 * PAGE);
    await run();
    expect(named()).toBe(0);
  });

  it("a mountain of finished docs never delays the ones due today", async () => {
    // More finished docs than both budgets of one run together.
    const finished = (FRONTIER_PAGES + RECHECK_PAGES + 1) * PAGE;
    for (let i = 0; i < finished; i++) docs.set(`${BAND}/relayTips/${pad(i)}`, books(1));
    await run();
    await run();
    docs.set(`${BAND}/relayTips/due`, tip(CUTOFF + 1));
    reads.length = 0;
    await run(NOW + 86_400_000);
    expect(docs.get(`${BAND}/relayTips/due`)).toEqual(books(CUTOFF + 1));
    expect(reads.flat().filter((p) => p.includes("/relayTips/")).length).toBeLessThanOrEqual((RECHECK_PAGES + 1) * PAGE);
  });

  it("text that appears behind the frontier, from an uploaded local profile, is found", async () => {
    docs.set(`${BAND}/relayTips/a`, tip(CUTOFF - 1));
    await run();
    docs.set(`${BAND}/relayTips/uploaded`, tip(5));
    docs.set(`${BAND}/sessions/uploaded`, { startedAt: 5, tips: [tip(6)] });
    await run();
    expect(docs.get(`${BAND}/relayTips/uploaded`)).toEqual(books(5));
    expect(docs.get(`${BAND}/sessions/uploaded`)!["tips"]).toEqual([books(6)]);
  });

  it("sessions go in smaller pages", async () => {
    for (let i = 0; i < SESSION_PAGE + 1; i++) docs.set(`${BAND}/sessions/${pad(i)}`, { startedAt: 1, tips: [tip(1)] });
    await run();
    expect(Math.max(...reads.filter((r) => r[0]?.includes("/sessions/")).map((r) => r.length))).toBe(SESSION_PAGE);
  });

  it("one failing collection fails the run, but does not hold up the others", async () => {
    docs.set(`${BAND}/relayTips/a`, tip(1));
    const real = fakeDb.collectionGroup;
    const group = vi.spyOn(fakeDb, "collectionGroup").mockImplementation((name) => {
      if (name === "tips") throw new Error("index is building");
      return real(name);
    });
    await expect(run()).rejects.toThrow("tips");
    group.mockRestore();
    expect(docs.get(`${BAND}/relayTips/a`)).toEqual(books(1));
  });
});
