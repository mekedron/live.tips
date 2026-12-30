/// Transactions on documents that many write at the same moment.

import type {
  DocumentData,
  DocumentSnapshot,
  Firestore,
  Precondition,
  Transaction,
} from "firebase-admin/firestore";

/** What Firestore answers when somebody else was faster (NOT_FOUND,
 * ALREADY_EXISTS, FAILED_PRECONDITION, ABORTED), and what its library repeats
 * by itself (CANCELLED, UNKNOWN, DEADLINE_EXCEEDED, RESOURCE_EXHAUSTED,
 * INTERNAL, UNAVAILABLE, UNAUTHENTICATED). */
const REPEATABLE = new Set<unknown>([5, 6, 9, 10, 1, 2, 4, 8, 13, 14, 16]);

const mayRepeat = (e: unknown): boolean =>
  e instanceof Error
  && (REPEATABLE.has((e as { code?: unknown }).code) || /transaction (has expired|is invalid or closed)/i.test(e.message));

/** After this, no further attempt starts. */
const REPEAT_FOR_MS = 15_000;

/**
 * A transaction for a document that many change at the same moment, such as the
 * tip page while a room full of fans pays.
 *
 * A document read through `tx` is locked until the end. When several requests
 * have read the page like that, each waits for the others before it may write,
 * and Firestore can only let them time out. So [step] reads the busy documents
 * WITHOUT `tx` and names their version in the write ([unchanged]). Nobody waits
 * then: one write goes through, the others hear at once that they were
 * overtaken and start again with the new numbers.
 */
export async function transactOnBusy<T>(firestore: Firestore, step: (tx: Transaction) => Promise<T>): Promise<T> {
  const until = Date.now() + REPEAT_FOR_MS;
  for (let attempt = 1; ; attempt++) {
    try {
      return await firestore.runTransaction(step, { maxAttempts: 1 });
    } catch (e) {
      if (!mayRepeat(e) || Date.now() >= until) throw e;
    }
    // Not all again at the same moment.
    await new Promise((resolve) => setTimeout(resolve, Math.random() * Math.min(20 * 2 ** attempt, 500)));
  }
}

/** The write only counts when the document is still as [snap] has it. */
export const unchanged = (snap: DocumentSnapshot): Precondition => ({ lastUpdateTime: snap.updateTime! });

/** Stores all of [data] in a document read without `tx`, unless it changed. */
export function replaceUnchanged(tx: Transaction, snap: DocumentSnapshot, data: DocumentData): void {
  if (snap.exists) tx.update(snap.ref, data, unchanged(snap));
  else tx.create(snap.ref, data);
}
