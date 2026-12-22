// Asks bandSecretsWritten to seal the Stripe keys still stored in plaintext,
// by touching their docs. Never reads a key: the queries select no fields.
// Prints counts only. Without --apply it changes nothing. See README.md.
//
//   node scripts/seal-existing-keys.mjs [--apply] [--limit N]
import { applicationDefault, initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";

const args = process.argv.slice(2);
const apply = args.includes("--apply");
const at = args.indexOf("--limit");
const limit = at === -1 ? Infinity : Number(args[at + 1]);
if (!(limit > 0)) throw new Error("--limit needs a positive number");

initializeApp({ credential: applicationDefault(), projectId: process.env.PROJECT_ID ?? "livetips-app" });
const db = getFirestore();

/** The secrets docs that still hold a readable key. */
async function plaintext() {
  const bands = await db.collectionGroup("bands").select().get();
  const found = [];
  for (const band of bands.docs) {
    const hits = await band.ref.collection("secrets").where("stripeKey", ">", "").select().get();
    found.push(...hits.docs.map((d) => d.ref));
  }
  return found;
}

const before = await plaintext();
console.log(`plaintext keys: ${before.length}`);
if (apply && before.length > 0) {
  const batch = before.slice(0, limit);
  for (const ref of batch) await ref.update({ sealRequestedAtMs: Date.now() });
  console.log(`asked to seal: ${batch.length}; waiting`);
  const asked = new Set(batch.map((r) => r.path));
  let left = asked.size;
  for (let i = 0; i < 24 && left > 0; i++) {
    await new Promise((r) => setTimeout(r, 5000));
    left = (await plaintext()).filter((r) => asked.has(r.path)).length;
  }
  console.log(`sealed: ${asked.size - left}, not sealed: ${left}`);
  if (left > 0) process.exitCode = 1;
}
