/// The in-memory Firestore behind the custody tests: docs, merges that
/// understand FieldValue.delete(), and transactions that serialize the way the
/// real ones do (a body sees what the previous one committed, and its own
/// writes land together at the end, or it runs again when a document it read was
/// changed meanwhile). Queries, collection groups, batches and
/// the bulk writer work over the same docs for the triggers and the sweeps.

import { FieldPath, FieldValue } from "firebase-admin/firestore";

type Data = Record<string, unknown>;
type SetOptions = { merge?: boolean; mergeFields?: string[] };

/** path → doc data. Reset per test with resetDocs(). */
export const docs = new Map<string, Data>();

const DELETE = FieldValue.delete();
const isDelete = (v: unknown): boolean => v instanceof FieldValue && v.isEqual(DELETE);
// Plain objects only: a Timestamp or a FieldValue is a value, not a map.
const isMap = (v: unknown): v is Data =>
  typeof v === "object" && v !== null && Object.getPrototypeOf(v) === Object.prototype;

const copy = (v: unknown): unknown =>
  Array.isArray(v) ? v.map(copy) : isMap(v) ? Object.fromEntries(Object.entries(v).map(([k, x]) => [k, copy(x)])) : v;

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
    data: () => (data === undefined ? undefined : (copy(data) as Data)),
    get: (field: string) => copy(data?.[field]),
  };
}

/** Every page a query returned, as paths: what a sweep really read. */
export const reads: string[][] = [];

type Order = string | FieldPath;
interface QueryState {
  match: (path: string) => boolean;
  filters: { field: string; op: string; value: unknown }[];
  orders: Order[];
  /** Firestore turns the documentId() tie-break around with the last order. */
  descending: boolean;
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
    orderBy: (order: Order, direction?: "asc" | "desc") =>
      query({ ...q, orders: [...q.orders, order], descending: direction === "desc" }),
    startAfter: (...values: unknown[]) => query({ ...q, after: values.map(pathOf) }),
    limit: (cap: number) => query({ ...q, cap }),
    // Only the ids are wanted. More than was asked for does no harm.
    select: () => query(q),
    get: async () => {
      const key = (path: string) => q.orders.map((order) => fieldOf(path, order));
      const hits = [...docs.keys()]
        .filter(q.match)
        .filter((path) => q.filters.every(({ field, op, value }) => {
          const actual = docs.get(path)![field];
          if (op === "==") return actual === value;
          // Firestore compares within one type only.
          if (op === "<=") return typeof actual === typeof value && (actual as number) <= (value as number);
          if (op === ">=") return typeof actual === typeof value && (actual as number) >= (value as number);
          if (op === ">") return typeof actual === typeof value && (actual as number) > (value as number);
          if (op === "<") return typeof actual === typeof value && (actual as number) < (value as number);
          throw new Error(`unsupported operator ${op}`);
        }))
        .filter((path) => q.after === null || compare(key(path), q.after) > 0)
        // A doc without the field a query orders by is not in its result.
        .filter((path) => key(path).every((v) => v !== undefined))
        .sort((a, b) => compare(key(a), key(b)) * (q.descending ? -1 : 1))
        .slice(0, q.cap);
      reads.push(hits);
      return { docs: hits.map(snap), empty: hits.length === 0, size: hits.length };
    },
  };
}

const everything = { filters: [], orders: [], descending: false, after: null, cap: Infinity };
const parentOf = (path: string) => path.slice(0, path.lastIndexOf("/"));

const ops = {
  create(path: string, data: Data) {
    if (docs.has(path)) throw Object.assign(new Error(`create on existing ${path}`), { code: 6 });
    docs.set(path, { ...data });
  },
  set(path: string, data: Data, opts?: SetOptions) {
    if (opts?.mergeFields !== undefined) {
      // Each named field is replaced as a whole, a map too, and no other is touched.
      const next = { ...docs.get(path) };
      for (const field of opts.mergeFields) {
        if (!(field in data)) throw new Error(`mergeFields names ${field}, which has no value`);
        if (isDelete(data[field])) delete next[field];
        else next[field] = copy(data[field]);
      }
      docs.set(path, next);
      return;
    }
    docs.set(path, merged(opts?.merge ? docs.get(path) ?? {} : {}, data));
  },
  update(path: string, data: Data, precondition?: { lastUpdateTime?: unknown }) {
    const existing = docs.get(path);
    if (existing === undefined) throw Object.assign(new Error(`update on missing ${path}`), { code: 5 });
    if (precondition !== undefined && precondition.lastUpdateTime !== existing) {
      throw Object.assign(new Error(`${path} changed since it was read`), { code: 9 });
    }
    // A dotted key is a path into a map; any other value replaces the field.
    const next = copy(existing) as Data;
    for (const [key, value] of Object.entries(data)) {
      const parts = key.split(".");
      const last = parts.pop()!;
      let into = next;
      for (const part of parts) into = (into[part] = isMap(into[part]) ? into[part] : {}) as Data;
      if (isDelete(value)) delete into[last];
      else into[last] = value;
    }
    docs.set(path, next);
  },
  delete(path: string) {
    docs.delete(path);
  },
};

interface Ref {
  path: string;
  collection: (name: string) => { doc: (id: string) => Ref };
  get: () => Promise<ReturnType<typeof snap>>;
  set: (data: Data, opts?: SetOptions) => Promise<void>;
  create: (data: Data) => Promise<void>;
  update: (data: Data) => Promise<void>;
  delete: () => Promise<void>;
  listCollections: () => Promise<{ path: string }[]>;
}

const col = (path: string) => ({
  path,
  doc: (id: string) => ref(`${path}/${id}`),
  ...query({ ...everything, match: (p) => parentOf(p) === path }),
  // Names a document that is gone but still has something below it, too.
  listDocuments: async () => {
    const ids = [...docs.keys()].filter((p) => p.startsWith(`${path}/`)).map((p) => p.slice(path.length + 1).split("/")[0]!);
    return [...new Set(ids)].map((id) => ({ ...ref(`${path}/${id}`), id }));
  },
});

export function ref(path: string): Ref {
  return {
    path,
    collection: (name) => col(`${path}/${name}`),
    get: async () => snap(path),
    set: async (data, opts) => ops.set(path, data, opts),
    create: async (data) => ops.create(path, data),
    update: async (data) => ops.update(path, data),
    delete: async () => ops.delete(path),
    listCollections: async () => {
      const names = [...docs.keys()].filter((p) => p.startsWith(`${path}/`)).map((p) => p.slice(path.length + 1).split("/")[0]!);
      return [...new Set(names)].map((name) => col(`${path}/${name}`));
    },
  };
}

let txChain: Promise<unknown> = Promise.resolve();

/** Runs once, after the next read of a transaction: what lands in the middle of it. */
let meanwhile: (() => Promise<unknown>) | null = null;
export function duringNextTransaction(work: () => Promise<unknown>): void {
  meanwhile = work;
}

export const fakeDb = {
  collection: col,
  doc: ref,
  getAll: async (...refs: Ref[]) => refs.map((r) => snap(r.path)),
  collectionGroup: (name: string) =>
    query({ ...everything, match: (p) => parentOf(p).slice(parentOf(p).lastIndexOf("/") + 1) === name }),
  recursiveDelete: async (r: { path: string }) => {
    for (const path of [...docs.keys()]) if (path === r.path || path.startsWith(`${r.path}/`)) docs.delete(path);
  },
  batch: () => {
    const writes: (() => void)[] = [];
    return {
      set: (r: Ref, d: Data, o?: SetOptions) => writes.push(() => ops.set(r.path, d, o)),
      update: (r: Ref, d: Data) => writes.push(() => ops.update(r.path, d)),
      delete: (r: Ref) => writes.push(() => ops.delete(r.path)),
      commit: async () => { for (const write of writes) write(); },
    };
  },
  bulkWriter: () => ({
    create: async (r: Ref, data: Data) => ops.create(r.path, data),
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
      for (let attempt = 0; attempt < 5; attempt++) {
        const writes: (() => void)[] = [];
        const seen = new Map<string, Data | undefined>();
        const read = () => {
          // The Admin SDK refuses this for real; a fake that allowed it would
          // hide a transaction that can never commit.
          if (writes.length > 0) throw new Error("transaction reads must come before writes");
        };
        const readDocs = async (refs: Ref[]) => {
          read();
          const snaps = refs.map((r) => snap(r.path));
          for (const r of refs) if (!seen.has(r.path)) seen.set(r.path, docs.get(r.path));
          const work = meanwhile;
          meanwhile = null;
          await work?.();
          return snaps;
        };
        const result = await fn({
          // A query brings its own get(); a doc reference is read by path.
          get: async (r: Ref) => {
            if ("where" in r && !("set" in r)) { read(); return r.get(); }
            return (await readDocs([r]))[0];
          },
          getAll: async (...refs: Ref[]) => readDocs(refs),
          create: (r: Ref, d: Data) => writes.push(() => ops.create(r.path, d)),
          set: (r: Ref, d: Data, o?: SetOptions) => writes.push(() => ops.set(r.path, d, o)),
          update: (r: Ref, d: Data, p?: { lastUpdateTime?: unknown }) => writes.push(() => ops.update(r.path, d, p)),
          delete: (r: Ref) => writes.push(() => ops.delete(r.path)),
        });
        // Every write puts a new object in the map, see updateTime.
        if ([...seen].some(([path, data]) => docs.get(path) !== data)) continue;
        const before = new Map(docs);
        try {
          for (const write of writes) write();
        } catch (e) {
          // All of them or none.
          docs.clear();
          for (const [path, data] of before) docs.set(path, data);
          throw e;
        }
        return result;
      }
      throw Object.assign(new Error("too much contention"), { code: 10 });
    });
    txChain = run.catch(() => undefined);
    return run;
  },
};

export function resetDocs(): void {
  docs.clear();
  reads.length = 0;
  meanwhile = null;
  txChain = Promise.resolve();
}
