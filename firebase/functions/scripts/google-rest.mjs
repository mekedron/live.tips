// What the maintenance scripts beside this file share: Google's REST APIs with
// the token of the person who runs the script, and the questions they all ask
// about Stripe connections.
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) node scripts/<name>.mjs
//
// Nothing here prints a document, an id or a value. Errors carry Google's status
// alone, because its messages can quote a path.
//
// With FIRESTORE_EMULATOR_HOST set, everything is local: Firestore is the
// emulator, the other APIs are the fake at FAKE_GOOGLE_ORIGIN, and
// FAKE_CLOCK_AHEAD_MS moves the clock. Without it, both of these are ignored.

import { parseArgs } from "node:util";

const emulator = process.env.FIRESTORE_EMULATOR_HOST;
export const project = process.env.PROJECT_ID ?? "livetips-app";
const token = emulator ? "owner" : process.env.ACCESS_TOKEN;
export const documents = `projects/${project}/databases/(default)/documents`;

export const DAY_MS = 24 * 3_600_000;
export const now = () => Date.now() + (emulator ? Number(process.env.FAKE_CLOCK_AHEAD_MS ?? 0) : 0);

/** --apply, --limit N and the script's own options. Anything else is refused:
 * a mistyped --aply must not look like a finished run. */
export function options(own = {}) {
  const { values } = parseArgs({
    options: { apply: { type: "boolean", default: false }, limit: { type: "string" }, ...own },
  });
  const limit = values.limit === undefined ? Infinity : Number(values.limit);
  if (!(limit > 0)) throw new Error("--limit needs a positive number");
  return { ...values, limit };
}

export class GoogleError extends Error {
  constructor(service, status, reason) {
    super(`${service} answered ${status} ${reason}`);
    this.status = status;
    this.reason = reason;
  }
}

/** One call. An answer other than 2xx throws GoogleError; no answer at all
 * throws something else, and then nobody knows whether it was carried out. */
export async function google(service, method, path, body) {
  if (!token) throw new Error("ACCESS_TOKEN is not set, see scripts/google-rest.mjs");
  let origin = `https://${service}.googleapis.com`;
  if (emulator) origin = service === "firestore" ? `http://${emulator}` : process.env.FAKE_GOOGLE_ORIGIN;
  if (!origin) throw new Error(`the emulator has no ${service}: set FAKE_GOOGLE_ORIGIN`);
  const res = await fetch(`${origin}/v1/${path}`, {
    method,
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json", "x-goog-user-project": project },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(30_000),
  });
  if (!res.ok) {
    const reason = (await res.json().catch(() => null))?.error?.status;
    throw new GoogleError(service, res.status, /^[A-Z_]+$/.test(reason) ? reason : "");
  }
  return res.json();
}

/** Runs [work] over [items], ten at a time. */
export async function each(items, work) {
  const results = [];
  for (let i = 0; i < items.length; i += 10) results.push(...(await Promise.all(items.slice(i, i + 10).map(work))));
  return results;
}

// ---------------------------------------------------------------------------
// Firestore

function plain(value) {
  if (value === undefined || "nullValue" in value) return null;
  if ("integerValue" in value) return Number(value.integerValue);
  if ("mapValue" in value) return fieldsOf(value.mapValue);
  return Object.values(value)[0];
}
export function fieldsOf({ fields = {} }) {
  return Object.fromEntries(Object.entries(fields).map(([name, value]) => [name, plain(value)]));
}

/** The documents a query finds, with [fields] and nothing else of them. All of
 * them or an error: the answer is a stream, and one that breaks off can carry
 * the error in a row of its own after a 200. */
export async function query(parent, structuredQuery, fields = ["__name__"]) {
  const rows = await google("firestore", "POST", `${parent}:runQuery`, {
    structuredQuery: { ...structuredQuery, select: { fields: fields.map((fieldPath) => ({ fieldPath })) } },
  });
  const broken = rows.find((row) => row.error !== undefined);
  if (broken !== undefined) throw new GoogleError("firestore", Number(broken.error.code));
  return rows.flatMap((row) => (row.document ? [row.document] : []));
}

/** [fields] of one document, or null when there is none. */
export async function read(name, fields = ["__name__"]) {
  const mask = new URLSearchParams(fields.map((field) => ["mask.fieldPaths", field]));
  try {
    return fieldsOf(await google("firestore", "GET", `${name}?${mask}`));
  } catch (e) {
    if (e instanceof GoogleError && e.status === 404) return null;
    throw e;
  }
}

/**
 * Changes [fields] of a document; those without a value go away. False when the
 * document is gone or, with [updateTime], was written since that moment.
 */
export async function patch(name, fields, values = {}, updateTime) {
  const write = {
    update: { name, fields: values },
    updateMask: { fieldPaths: fields },
    // Without a condition, a document that is gone would come back.
    currentDocument: updateTime === undefined ? { exists: true } : { updateTime },
  };
  try {
    // Not a PATCH: the emulator misreads an updateTime in the address.
    await google("firestore", "POST", `${documents}:commit`, { writes: [write] });
    return true;
  } catch (e) {
    if (e instanceof GoogleError && ["NOT_FOUND", "FAILED_PRECONDITION"].includes(e.reason)) return false;
    throw e;
  }
}

// ---------------------------------------------------------------------------
// Stripe connections (src/stripe-store.ts has their shape)

/**
 * Every connection of a band, of one account with [uid], reservations left out.
 *  moved      the key lives on the artist's devices
 *  attached   the account's pointer names it. The others belong to no band any
 *             more, and no app can show or move them.
 */
export async function connections(uid) {
  const where = { fieldFilter: { field: { fieldPath: "uid" }, op: "EQUAL", value: { stringValue: uid } } };
  const found = await query(documents, { from: [{ collectionId: "stripeConnections" }], ...(uid === undefined ? {} : { where }) },
    ["uid", "bandId", "state", "livemode", "verifiedAtMs"]);
  const list = found.map((doc) => ({
    id: doc.name.slice(doc.name.lastIndexOf("/") + 1),
    // The document is created by the reservation, minutes before the artist's
    // connection is active. Its own createdAtMs can be older: a repaired or
    // moved connection keeps the date of the one before.
    createdMs: Date.parse(doc.createTime),
    ...fieldsOf(doc),
  })).filter((c) => c.state !== "pending");

  const pointers = new Map();
  await each([...new Set(list.map((c) => c.uid))], async (uid) => {
    pointers.set(uid, (await read(`${documents}/users/${uid}/private/stripe`, ["connections"]))?.connections ?? {});
  });
  return list.map((c) => ({ ...c, moved: c.state === "active", attached: pointers.get(c.uid)[c.bandId] === c.id }));
}

/** Stripe has not reached this connection a day after it was made. */
export const isStale = (c) => c.moved && c.verifiedAtMs === undefined && now() - c.createdMs > DAY_MS;

/** What keeps the stored keys from being deleted, in totals. The script that
 * counts and the one that deletes both print it, so they cannot disagree. */
export function blockers(all) {
  const stale = all.filter(isStale);
  const of = (livemode, attached) => stale.filter((c) => (c.livemode === true) === livemode && c.attached === attached).length;
  return "moved, but not reached by Stripe for over a day: " +
    `live mode: ${of(true, true)}, and ${of(true, false)} without a band; test mode: ${of(false, true)}, and ${of(false, false)} without a band`;
}

/**
 * The names of the secrets/v1 documents that hold a stripeKey of any kind, a
 * value that is no key included. Never reads one: ordering by a field finds the
 * documents that have it, and only their names are asked for. Starts from the
 * documents themselves, so one whose band is gone is found as well.
 */
export async function readableKeys() {
  const secrets = await query(documents, { from: [{ collectionId: "secrets", allDescendants: true }] });
  const parents = secrets.map((doc) => doc.name).filter((name) => /\/users\/[^/]+\/bands\/[^/]+\/secrets\/v1$/.test(name))
    .map((name) => name.slice(0, -"/secrets/v1".length));
  const hits = await each(parents, (band) => query(band, {
    from: [{ collectionId: "secrets" }], orderBy: [{ field: { fieldPath: "stripeKey" } }],
  }));
  return hits.flat().map((doc) => doc.name).filter((name) => name.endsWith("/secrets/v1"));
}

/** The names of the connections that still hold a stored key, whatever is in
 * the field. It is sealed, and nothing of it is kept. */
export async function sealedKeys() {
  const found = await query(documents, { from: [{ collectionId: "stripeConnections" }] }, ["key"]);
  return found.filter((doc) => doc.fields !== undefined && "key" in doc.fields).map((doc) => doc.name);
}
