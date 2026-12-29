// D2 of the plan: deletes every Stripe key that is still on the server, for
// good. Without --apply it changes nothing. Prints totals only. See README.md,
// "Leaving key custody", for when it may run.
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) \
//     node scripts/delete-stored-keys.mjs [--apply] [--limit N]
//
// Each connection document stays, with its links and its webhook: tips go on
// arriving where a webhook exists, and a late payment through an old song link
// still counts after the artist connects again.
//
// Only once the functions without stripeProxy are live: until then a deleted key
// is still in use. This script cannot check that.
//
// Every key is a write of its own, so a run that stops halfway leaves the rest
// for the next one.
import { blockers, connections, each, isStale, now, options, patch, readableKeys, sealedKeys } from "./google-rest.mjs";

const { apply, limit } = options();

const all = await connections();
const sealed = await sealedKeys();
const readable = await readableKeys();
console.log(`connections: ${all.length}, moved: ${all.filter((c) => c.moved).length}`);
console.log(blockers(all));
console.log(`stored keys: ${sealed.length} sealed, ${readable.length} readable`);

if (all.some(isStale)) {
  console.log("not allowed: Stripe has to reach every moved connection first");
  if (apply) process.exitCode = 1;
} else if (apply) {
  const keys = [
    // The tombstone goes with the key. Alone it would mean "disconnected" to
    // bandSecretsWritten, which would then remove the whole connection.
    // Only as it was listed: a tombstone written since then is a disconnect that
    // still has to reach the trigger.
    ...readable.map((doc) => [doc.name, ["stripeKey", "stripeKeyDeletedAtMs"], doc.updateTime]),
    ...sealed.map((name) => [name, ["key"]]),
  ];
  const done = await each(keys.slice(0, limit), ([name, fields, listedAt]) => patch(name, fields, {}, listedAt));
  // Counted again, not calculated: a document that was skipped may still hold
  // its key, and one that is gone took it along.
  const left = (await sealedKeys()).length + (await readableKeys()).length;
  console.log(`deleted: ${done.filter(Boolean).length}, skipped because the document changed or went away: ${done.filter((ok) => !ok).length}, still stored: ${left}`);
  if (left === 0) console.log(`no key is stored any more. For retire-key-version.mjs: --keys-deleted-at ${new Date(now()).toISOString()}`);
  else if (keys.length <= limit) {
    console.log("not finished: run this again");
    process.exitCode = 1;
  }
}
