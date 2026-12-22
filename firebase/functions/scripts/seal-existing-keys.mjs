// Asks bandSecretsWritten to seal the Stripe keys still stored in plaintext,
// by touching their docs. Never reads a key: the queries select names only.
// Prints counts only. Without --apply it changes nothing. See README.md.
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) \
//     node scripts/seal-existing-keys.mjs [--apply] [--limit N]
const args = process.argv.slice(2);
const apply = args.includes("--apply");
const at = args.indexOf("--limit");
const limit = at === -1 ? Infinity : Number(args[at + 1]);
if (!(limit > 0)) throw new Error("--limit needs a positive number");

const project = process.env.PROJECT_ID ?? "livetips-app";
const emulator = process.env.FIRESTORE_EMULATOR_HOST;
const token = emulator ? "owner" : process.env.ACCESS_TOKEN;
if (!token) throw new Error("ACCESS_TOKEN is not set, see the top of this file");
const api = `${emulator ? `http://${emulator}` : "https://firestore.googleapis.com"}/v1/`;
const root = `projects/${project}/databases/(default)/documents`;

async function call(method, path, body) {
  const res = await fetch(api + path, {
    method,
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(30_000),
  });
  // The status alone: a Firestore error message can carry a doc path.
  if (!res.ok) throw new Error(`Firestore answered ${res.status}`);
  return res.json();
}

/** Doc names only: `__name__` is the whole projection. */
async function names(parent, query) {
  const rows = await call("POST", `${parent}:runQuery`, {
    structuredQuery: { ...query, select: { fields: [{ fieldPath: "__name__" }] } },
  });
  return rows.flatMap((r) => (r.document ? [r.document.name] : []));
}

/** The secrets docs that still hold a readable key. */
async function plaintext() {
  const bands = await names(root, { from: [{ collectionId: "bands", allDescendants: true }] });
  const found = [];
  for (let i = 0; i < bands.length; i += 10) {
    const hits = await Promise.all(
      bands.slice(i, i + 10).map((band) =>
        names(band, {
          from: [{ collectionId: "secrets" }],
          where: {
            fieldFilter: { field: { fieldPath: "stripeKey" }, op: "GREATER_THAN", value: { stringValue: "" } },
          },
        }),
      ),
    );
    found.push(...hits.flat());
  }
  return { bands: bands.length, found };
}

const before = await plaintext();
console.log(`bands: ${before.bands}, plaintext keys: ${before.found.length}`);
if (apply && before.found.length > 0) {
  const batch = before.found.slice(0, limit);
  for (const name of batch) {
    await call("PATCH", `${name}?updateMask.fieldPaths=sealRequestedAtMs&mask.fieldPaths=sealRequestedAtMs&currentDocument.exists=true`, {
      fields: { sealRequestedAtMs: { integerValue: String(Date.now()) } },
    });
  }
  console.log(`asked to seal: ${batch.length}; waiting`);
  const asked = new Set(batch);
  let left = asked.size;
  for (let i = 0; i < 12 && left > 0; i++) {
    await new Promise((r) => setTimeout(r, 5000));
    left = (await plaintext()).found.filter((name) => asked.has(name)).length;
  }
  console.log(`sealed: ${asked.size - left}, not sealed: ${left}`);
  if (left > 0) process.exitCode = 1;
}
