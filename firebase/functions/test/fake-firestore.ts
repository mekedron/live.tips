/// The in-memory Firestore behind the custody tests: docs, merges that
/// understand FieldValue.delete(), and transactions that serialize the way the
/// real ones do (a body sees what the previous one committed, and its own
/// writes land together at the end).

import { FieldValue } from "firebase-admin/firestore";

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
  return { exists: data !== undefined, data: () => (data === undefined ? undefined : structuredClone(data)) };
}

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
}

const col = (path: string) => ({ doc: (id: string) => ref(`${path}/${id}`) });

export function ref(path: string): Ref {
  return {
    path,
    collection: (name) => col(`${path}/${name}`),
    get: async () => snap(path),
    set: async (data, opts) => ops.set(path, data, opts),
    update: async (data) => ops.update(path, data),
    delete: async () => ops.delete(path),
  };
}

let txChain: Promise<unknown> = Promise.resolve();

export const fakeDb = {
  collection: col,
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
  txChain = Promise.resolve();
}
