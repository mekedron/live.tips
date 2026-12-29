// D3 of the plan: a new version of the KMS key, the signing secrets sealed again
// with it, and the old version scheduled for destruction. After that no sealed
// Stripe key can be opened, wherever a copy of it may be. Without --apply it
// changes nothing. Prints totals only. See README.md, "Leaving key custody".
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) \
//     node scripts/retire-key-version.mjs --keys-deleted-at <time> [--apply]
//
// <time> is what delete-stored-keys.mjs printed at the end. The version in use
// has to be younger than that, so that it never sealed a Stripe key.
//
// It takes two runs with --apply, a day apart. The first makes the new version
// and seals with it. KMS can take hours until every function uses a new primary
// version (cloud.google.com/kms/docs/consistency), so only a later run, which
// opens every signing secret with the new version once more, may destroy the
// old one. Every step can be repeated after a stop.
//
// Needs `npm run build` first: it seals with the functions' own code.
import { openSecret, sealVerified } from "../lib/stripe-crypto.js";
import { DAY_MS, GoogleError, documents, each, google, now, options, patch, project, query, readableKeys, sealedKeys } from "./google-rest.mjs";

const { apply, "keys-deleted-at": when } = options({ "keys-deleted-at": { type: "string" } });
const keysDeletedAt = /^\d{4}-\d\d-\d\dT.*Z$/.test(when ?? "") ? Date.parse(when) : NaN;
if (!(keysDeletedAt <= now())) throw new Error("--keys-deleted-at needs the time delete-stored-keys.mjs printed");

// The key of src/kms.ts.
const key = process.env.KMS_KEY_RESOURCE ||
  `projects/${project}/locations/europe-west1/keyRings/livetips/cryptoKeys/stripe-secrets`;
const kms = (method, path, body) => google("cloudkms", method, path, body);
const isOld = (version) => Date.parse(version.createTime) <= keysDeletedAt;

/** Seals with exactly [version] and opens with whichever one sealed. */
const wrapper = (version, onOpen = () => {}) => ({
  kmsKeyName: key,
  wrap: async (dek) =>
    Buffer.from((await kms("POST", `${version}:encrypt`, { plaintext: dek.toString("base64") })).ciphertext, "base64"),
  unwrap: async (wrapped) => {
    const answer = await kms("POST", `${key}:decrypt`, { ciphertext: wrapped.toString("base64") });
    onOpen(answer.usedPrimary === true);
    return Buffer.from(answer.plaintext, "base64");
  },
});

/** Reads and opens every signing secret there is now. */
async function signingSecrets() {
  const found = await query(documents, { from: [{ collectionId: "stripeConnections" }] }, ["webhookSecret"]);
  const holders = found.filter((doc) => doc.fields?.webhookSecret !== undefined && !("nullValue" in doc.fields.webhookSecret));
  return each(holders, async (doc) => {
    const { fields = {} } = doc.fields.webhookSecret.mapValue ?? {};
    const envelope = Object.fromEntries(Object.entries(fields).map(([name, value]) => [name, name === "v" ? Number(value.integerValue) : value.stringValue]));
    let byPrimary = false;
    try {
      const secret = await openSecret(envelope, wrapper(key, (used) => { byPrimary = used; }));
      return { doc, secret, byPrimary };
    } catch (e) {
      // 400 is about this secret. Anything else, a missing permission above
      // all, is about the whole run.
      if (e instanceof GoogleError && e.status !== 400) throw e;
      return { doc, secret: null, byPrimary: false };
    }
  });
}
const report = (secrets) => console.log(
  `signing secrets: ${secrets.length}, opened with the version in use: ${secrets.filter((s) => s.secret !== null && s.byPrimary).length}, ` +
  `with another one: ${secrets.filter((s) => s.secret !== null && !s.byPrimary).length}, not opened: ${secrets.filter((s) => s.secret === null).length}`,
);
const refuse = (reason) => {
  console.log(`not allowed: ${reason}`);
  if (apply) process.exitCode = 1;
};

const stored = (await sealedKeys()).length + (await readableKeys()).length;
let { primary } = await kms("GET", key);
const versions = [];
for (let page = ""; ;) {
  const answer = await kms("GET", `${key}/cryptoKeyVersions?pageSize=100&pageToken=${encodeURIComponent(page)}`);
  versions.push(...(answer.cryptoKeyVersions ?? []));
  if (!(page = answer.nextPageToken ?? "")) break;
}
const old = versions.filter((v) => isOld(v) && ["ENABLED", "DISABLED"].includes(v.state));
let secrets = await signingSecrets();
console.log(`stored Stripe keys: ${stored}, old key versions not destroyed: ${old.length}, version in use: ${isOld(primary) ? "old" : "new"}`);
report(secrets);

if (stored > 0) refuse("delete-stored-keys.mjs has to finish first");
else if (now() < keysDeletedAt + 7 * DAY_MS) refuse("seven days have to pass after the keys were deleted");
else if (secrets.some((s) => s.secret === null)) refuse("a signing secret does not open, and it may need an old version");
else if (old.length === 0) console.log("nothing left to do");
else if (apply) {
  if (isOld(primary)) {
    // Always a fresh one, also when a run that died left one behind: its age is
    // then the time since it came into use.
    primary = await kms("POST", `${key}/cryptoKeyVersions`, {});
    await kms("POST", `${key}:updatePrimaryVersion`, { cryptoKeyVersionId: primary.name.slice(primary.name.lastIndexOf("/") + 1) });
    secrets = secrets.map((s) => ({ ...s, byPrimary: false }));
    console.log("made a new key version");
  }

  const again = secrets.filter((s) => !s.byPrimary);
  const saved = await each(again, async ({ doc, secret }) => {
    const e = await sealVerified(secret, wrapper(primary.name));
    const fields = Object.fromEntries(Object.entries(e).map(([name, value]) =>
      [name, typeof value === "number" ? { integerValue: String(value) } : { stringValue: value }]));
    // Not when the document was written meanwhile: the next run looks again.
    return patch(doc.name, ["webhookSecret"], { webhookSecret: { mapValue: { fields } } }, doc.updateTime);
  });
  if (again.length > 0) console.log(`sealed again: ${saved.filter(Boolean).length} of ${again.length}`);

  const readyAt = Date.parse(primary.createTime) + DAY_MS;
  if (now() < readyAt) {
    console.log(`the old version stays for now. Run this again after ${new Date(readyAt).toISOString()}`);
  } else {
    secrets = await signingSecrets();
    report(secrets);
    if (secrets.some((s) => s.secret === null || !s.byPrimary)) {
      refuse("a signing secret still needs an old version. Run this again");
    } else {
      const dates = [];
      for (const version of old) dates.push((await kms("POST", `${version.name}:destroy`, {})).destroyTime);
      console.log(`old key versions scheduled for destruction: ${dates.length}. They can be restored until ${dates.sort()[0]}`);
    }
  }
}
