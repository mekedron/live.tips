/// The in-memory Firestore behind the custody tests: docs, merges that
/// understand FieldValue.delete(), and transactions that serialize the way the
/// real ones do (a body sees what the previous one committed, and its own
/// writes land together at the end). Queries, collection groups, batches and
/// the bulk writer work over the same docs for the triggers and the sweeps.

import { FieldPath, FieldValue } from "firebase-admin/firestore";

type Data = Record<string, unknown>;

/** path → doc data. Reset per test with resetDocs(). */
export const docs = new Map<string, Data>();

const DELETE = FieldValue.delete();
const isDelete = (v: unknown): boolean => v instanceof FieldValue && v.isEqual(DELETE);
const isMap = (v: unknown): v is Data =>
  typeof v === "object" && v !== null && !Array.isArray(v) && !(v instanceof FieldValue);

function merged(into: Data, patch: Data): Data {
  const out = { ...into };
  for (const [k, v] of Object.entries(patch)) {
    if (isDelete(v)) delete out[k];
    else if (isMap(v)) out[k] = merged(isMap(out[k]) ? (out[k] as Data) : {}, v);
    else out[k] = v;
  }
  return out;
}

function snap(path: string) {
  const data = docs.get(path);
  return {
    exists: data !== undefined,
    id: path.slice(path.lastIndexOf("/") + 1),
    ref: ref(path),
    // Every write puts a new object in the map, so its identity is a version.
    updateTime: data,
    data: () => (data === undefined ? undefined : structuredClone(data)),
    get: (field: string) => data?.[field],
  };
}

/** Every page a query returned, as paths: what a sweep really read. */
export const reads: string[][] = [];

type Order = string | FieldPath;
interface QueryState {
  match: (path: string) => boolean;
  filters: { field: string; op: string; value: unknown }[];
  orders: Order[];
  after: unknown[] | null;
  cap: number;
}

function fieldOf(path: string, order: Order): unknown {
  return typeof order === "string" ? docs.get(path)![order] : path;
}
const pathOf = (v: unknown): unknown => (typeof v === "object" && v !== null && "path" in v ? v.path : v);

function compare(a: unknown[], b: unknown[]): number {
  for (let i = 0; i < b.length; i++) {
    const [x, y] = [a[i] as string, b[i] as string];
    if (x < y) return -1;
    if (x > y) return 1;
  }
  return 0;
}

function query(q: QueryState) {
  return {
    where: (field: string, op: string, value: unknown) => query({ ...q, filters: [...q.filters, { field, op, value }] }),
    orderBy: (order: Order) => query({ ...q, orders: [...q.orders, order] }),
    startAfter: (...values: unknown[]) => query({ ...q, after: values.map(pathOf) }),
    limit: (cap: number) => query({ ...q, cap }),
    get: async () => {
      const key = (path: string) => q.orders.map((order) => fieldOf(path, order));
      const hits = [...docs.keys()]
        .filter(q.match)
        .filter((path) => q.filters.every(({ field, op, value }) => {
          const actual = docs.get(path)![field];
          if (op === "==") return actual === value;
          // Firestore compares within one type only.
          if (op === "<") return typeof actual === typeof value && (actual as number) < (value as number);
          throw new Error(`unsupported operator ${op}`);
        }))
        .filter((path) => q.after === null || compare(key(path), q.after) > 0)
        .sort((a, b) => compare(key(a), key(b)))
        .slice(0, q.cap);
      reads.push(hits);
      return { docs: hits.map(snap), empty: hits.length === 0, size: hits.length };
    },
  };
}

const everything = { filters: [], orders: [], after: null, cap: Infinity };
const parentOf = (path: string) => path.slice(0, path.lastIndexOf("/"));

const ops = {
  create(path: string, data: Data) {
    if (docs.has(path)) throw new Error(`create on existing ${path}`);
    docs.set(path, { ...data });
  },
  set(path: string, data: Data, opts?: { merge?: boolean }) {
    docs.set(path, merged(opts?.merge ? docs.get(path) ?? {} : {}, data));
  },
  update(path: string, data: Data) {
    const existing = docs.get(path);
    if (existing === undefined) throw new Error(`update on missing ${path}`);
    docs.set(path, { ...existing, ...data });
  },
  delete(path: string) {
    docs.delete(path);
  },
};

interface Ref {
  path: string;
  collection: (name: string) => { doc: (id: string) => Ref };
  get: () => Promise<ReturnType<typeof snap>>;
  set: (data: Data, opts?: { merge?: boolean }) => Promise<void>;
  update: (data: Data) => Promise<void>;
  delete: () => Promise<void>;
  listCollections: () => Promise<{ path: string }[]>;
}

const col = (path: string) => ({
  path,
  doc: (id: string) => ref(`${path}/${id}`),
  ...query({ ...everything, match: (p) => parentOf(p) === path }),
});

export function ref(path: string): Ref {
  return {
    path,
    collection: (name) => col(`${path}/${name}`),
    get: async () => snap(path),
    set: async (data, opts) => ops.set(path, data, opts),
    update: async (data) => ops.update(path, data),
    delete: async () => ops.delete(path),
    listCollections: async () => {
      const names = [...docs.keys()].filter((p) => p.startsWith(`${path}/`)).map((p) => p.slice(path.length + 1).split("/")[0]!);
      return [...new Set(names)].map((name) => col(`${path}/${name}`));
    },
  };
}

let txChain: Promise<unknown> = Promise.resolve();

export const fakeDb = {
  collection: col,
  doc: ref,
  collectionGroup: (name: string) =>
    query({ ...everything, match: (p) => parentOf(p).slice(parentOf(p).lastIndexOf("/") + 1) === name }),
  recursiveDelete: async (r: { path: string }) => {
    for (const path of [...docs.keys()]) if (path === r.path || path.startsWith(`${r.path}/`)) docs.delete(path);
  },
  batch: () => {
    const writes: (() => void)[] = [];
    return {
      delete: (r: Ref) => writes.push(() => ops.delete(r.path)),
      commit: async () => { for (const write of writes) write(); },
    };
  },
  bulkWriter: () => ({
    update: async (r: Ref, data: Data, precondition?: { lastUpdateTime?: unknown }) => {
      await Promise.resolve(); // not at once: a page's writes land after it was read
      const current = docs.get(r.path);
      if (current === undefined) throw Object.assign(new Error("NOT_FOUND"), { code: 5 });
      if (precondition?.lastUpdateTime !== current) throw Object.assign(new Error("FAILED_PRECONDITION"), { code: 9 });
      docs.set(r.path, merged(current, data));
    },
    close: async () => {},
  }),
  runTransaction<T>(fn: (tx: unknown) => Promise<T>): Promise<T> {
    const run = txChain.then(async () => {
      const writes: (() => void)[] = [];
      const read = () => {
        // The Admin SDK refuses this for real; a fake that allowed it would
        // hide a transaction that can never commit.
        if (writes.length > 0) throw new Error("transaction reads must come before writes");
      };
      const result = await fn({
        get: async (r: Ref) => { read(); return snap(r.path); },
        create: (r: Ref, d: Data) => writes.push(() => ops.create(r.path, d)),
        set: (r: Ref, d: Data, o?: { merge?: boolean }) => writes.push(() => ops.set(r.path, d, o)),
        update: (r: Ref, d: Data) => writes.push(() => ops.update(r.path, d)),
        delete: (r: Ref) => writes.push(() => ops.delete(r.path)),
      });
      for (const write of writes) write();
      return result;
    });
    txChain = run.catch(() => undefined);
    return run;
  },
};

export function resetDocs(): void {
  docs.clear();
  reads.length = 0;
  txChain = Promise.resolve();
}
