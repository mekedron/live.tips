/// scrubOldTips — fan names and messages leave the tip history after 24
/// months. The amount, the song and the time stay: they are the artist's books,
/// and they name nobody. The privacy policy and the DPA promise this.
///
/// A fan's text rests in three places of an account, and all three are walked:
///
///   …/bands/{bandId}/sessions/{id}/tips/{tipId}   createdAt   (ms)
///   …/bands/{bandId}/relayTips/{tipId}            createdAt   (ms)
///   …/bands/{bandId}/sessions/{id}                startedAt   (ms), whose
///       `tips` array repeats every tip of a finished set (LiveSession.toJson)
///       and is all there is for a set uploaded from a local profile.
///
/// The bell feed (createdAtMs) repeats names too; its old entries are deleted.
///
/// THE CURSORS. A scrubbed doc still matches "older than 24 months", so a run
/// that started from the oldest doc every day would spend its whole budget on
/// finished work and never reach the docs that turned 24 months old today.
/// Each collection keeps two positions:
///
///   frontier  moves forward only, and is walked first. New work is always
///             right behind it, so nothing can starve it.
///   recheck   circles over everything behind the frontier with its own
///             budget. It exists for text that appears BEHIND the frontier: a
///             local profile with years of history moved into an account, or a
///             set that began just before the cutoff and ended after it.
///
/// Log hygiene: counts only.

import {
  FieldPath,
  FieldValue,
  type DocumentReference,
  type Firestore,
  type QueryDocumentSnapshot,
} from "firebase-admin/firestore";
import { db } from "./store";

export const RETENTION_MONTHS = 24;

/** Docs per page, and pages per collection per run. A session doc carries its
 * whole set and may be large, so few of them are held in memory at once. */
export const PAGE = 300;
export const SESSION_PAGE = 50;
export const FRONTIER_PAGES = 30;
export const RECHECK_PAGES = 10;

/**
 * [months] calendar months before [nowMs], in UTC. A day the target month does
 * not have becomes its last day, so the cutoff is never later than promised
 * and nothing is removed early.
 */
export function monthsBefore(nowMs: number, months: number): number {
  const date = new Date(nowMs);
  const day = date.getUTCDate();
  date.setUTCDate(1);
  date.setUTCMonth(date.getUTCMonth() - months);
  const lastDay = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + 1, 0)).getUTCDate();
  date.setUTCDate(Math.min(day, lastDay));
  return date.getTime();
}

type Data = Record<string, unknown>;

/** The update that removes a tip doc's fan text; null when it has none. */
export function scrubTipDoc(data: Data): Data | null {
  if (!("name" in data) && !("message" in data)) return null;
  return { name: FieldValue.delete(), message: FieldValue.delete() };
}

/**
 * The same for a session doc's `tips` array. Judged tip by tip: a set can
 * cross the cutoff, and its newer tips keep their text until their own time
 * comes. Entries that are not a tip as we know it are passed through.
 */
export function scrubSessionDoc(data: Data, cutoffMs: number): Data | null {
  const tips = data["tips"];
  if (!Array.isArray(tips)) return null;
  let changed = false;
  const scrubbed = tips.map((tip: unknown) => {
    if (typeof tip !== "object" || tip === null || Array.isArray(tip)) return tip;
    const { name, message, ...rest } = tip as Data;
    const createdAt = rest["createdAt"];
    if (name === undefined && message === undefined) return tip;
    if (typeof createdAt !== "number" || createdAt >= cutoffMs) return tip;
    changed = true;
    return rest;
  });
  return changed ? { tips: scrubbed } : null;
}

interface Target {
  collection: "tips" | "relayTips" | "sessions";
  orderBy: string;
  /** Path segments of the real thing: a collection group matches by name
   * alone, and only an account's own history may be edited. */
  depth: number;
  page: number;
  scrub: (data: Data, cutoffMs: number) => Data | null;
}

const TARGETS: Target[] = [
  { collection: "tips", orderBy: "createdAt", depth: 8, page: PAGE, scrub: scrubTipDoc },
  { collection: "relayTips", orderBy: "createdAt", depth: 6, page: PAGE, scrub: scrubTipDoc },
  { collection: "sessions", orderBy: "startedAt", depth: 6, page: SESSION_PAGE, scrub: scrubSessionDoc },
];

/** The last doc visited, in (orderBy value, path) order. */
interface Position {
  value: number;
  path: string;
}

interface RetentionState {
  frontier?: Position | null;
  recheck?: Position | null;
}

/** retentionState/{collection}: server-only, like every other ledger. */
export function retentionStateRef(firestore: Firestore, collection: string): DocumentReference {
  return firestore.collection("retentionState").doc(collection);
}

/**
 * Up to [pages] pages of docs older than the cutoff, from [from] on. [save] is
 * called after each page, so a run that dies resumes there. Returns how many
 * docs were changed, and whether the end was reached.
 */
async function walk(
  firestore: Firestore,
  target: Target,
  cutoffMs: number,
  from: Position | null,
  pages: number,
  save: (position: Position) => Promise<unknown>,
): Promise<{ changed: number; atEnd: boolean }> {
  let position = from;
  let changed = 0;
  for (let i = 0; i < pages; i++) {
    let query = firestore.collectionGroup(target.collection)
      .where(target.orderBy, "<", cutoffMs)
      .orderBy(target.orderBy)
      .orderBy(FieldPath.documentId());
    if (position !== null) query = query.startAfter(position.value, firestore.doc(position.path));
    const page = await query.limit(target.page).get();
    if (page.empty) return { changed, atEnd: true };

    changed += await scrubPage(firestore, target, page.docs, cutoffMs);

    const last = page.docs[page.docs.length - 1]!;
    position = { value: last.get(target.orderBy) as number, path: last.ref.path };
    await save(position);
    if (page.size < target.page) return { changed, atEnd: true };
  }
  return { changed, atEnd: false };
}

/**
 * Each update holds only while the doc is still the one that was read: the
 * `tips` array is written back whole, and a tip added meanwhile would be lost
 * with it. A doc that changed or went away is left to the recheck.
 */
async function scrubPage(
  firestore: Firestore,
  target: Target,
  docs: QueryDocumentSnapshot[],
  cutoffMs: number,
): Promise<number> {
  const writer = firestore.bulkWriter();
  let changed = 0;
  const writes: Promise<void>[] = [];
  for (const doc of docs) {
    const segments = doc.ref.path.split("/");
    if (segments.length !== target.depth || segments[0] !== "users" || segments[2] !== "bands") continue;
    const update = target.scrub(doc.data(), cutoffMs);
    if (update === null) continue;
    writes.push(
      writer.update(doc.ref, update, { lastUpdateTime: doc.updateTime }).then(
        () => { changed++; },
        (e: { code?: number }) => {
          if (e.code !== 5 /* NOT_FOUND */ && e.code !== 9 /* FAILED_PRECONDITION */) throw e;
        },
      ),
    );
  }
  // close() first: it flushes, and the promises above settle only then.
  await Promise.all([writer.close(), ...writes]);
  return changed;
}

async function scrubCollection(firestore: Firestore, target: Target, cutoffMs: number): Promise<number> {
  const ref = retentionStateRef(firestore, target.collection);
  const state = ((await ref.get()).data() ?? {}) as RetentionState;

  const ahead = await walk(
    firestore, target, cutoffMs, state.frontier ?? null, FRONTIER_PAGES,
    (frontier) => ref.set({ frontier }, { merge: true }),
  );
  const behind = await walk(
    firestore, target, cutoffMs, state.recheck ?? null, RECHECK_PAGES,
    (recheck) => ref.set({ recheck }, { merge: true }),
  );
  if (behind.atEnd) await ref.set({ recheck: null }, { merge: true });
  return ahead.changed + behind.changed;
}

/** Deleting shrinks the result, so this one needs no cursor. */
async function deleteOldNotifications(firestore: Firestore, cutoffMs: number): Promise<number> {
  let deleted = 0;
  for (let i = 0; i < FRONTIER_PAGES; i++) {
    const page = await firestore.collectionGroup("notifications")
      .where("createdAtMs", "<", cutoffMs)
      .orderBy("createdAtMs")
      .limit(PAGE)
      .get();
    if (page.empty) break;
    const batch = firestore.batch();
    for (const doc of page.docs) batch.delete(doc.ref);
    await batch.commit();
    deleted += page.size;
    if (page.size < PAGE) break;
  }
  return deleted;
}

/**
 * The daily run. One collection failing (an index still building, say) does
 * not hold up the others, but the run as a whole fails so that it is seen.
 */
export async function runRetention(firestore: Firestore, nowMs: number): Promise<void> {
  const cutoffMs = monthsBefore(nowMs, RETENTION_MONTHS);
  const failed: string[] = [];
  const step = async (name: string, run: () => Promise<number>) => {
    try {
      const count = await run();
      if (count > 0) console.log(`scrubOldTips: ${name}: ${count}`);
    } catch (e) {
      failed.push(name);
      console.error(`scrubOldTips: ${name} failed`, e instanceof Error ? e.message : "");
    }
  };
  for (const target of TARGETS) {
    await step(target.collection, () => scrubCollection(firestore, target, cutoffMs));
  }
  await step("notifications", () => deleteOldNotifications(firestore, cutoffMs));
  if (failed.length > 0) throw new Error(`scrubOldTips: failed for ${failed.join(", ")}`);
}

export async function scrubOldTipsHandler(): Promise<void> {
  await runRetention(db(), Date.now());
}
