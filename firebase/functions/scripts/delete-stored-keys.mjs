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
// Every key is a write of its own, so a run that stops halfway leaves the rest
// for the next one.
import { connections, each, isStale, now, options, patch, readableKeys, sealedKeys } from "./google-rest.mjs";

const { apply, limit } = options();

const all = await connections();
const stale = all.filter(isStale).length;
const sealed = await sealedKeys();
const readable = await readableKeys();
console.log(`connections: ${all.length}, moved: ${all.filter((c) => c.moved).length}, moved but not reached by Stripe for over a day: ${stale}`);
console.log(`stored keys: ${sealed.length} sealed, ${readable.length} readable`);

if (stale > 0) {
  console.log("not allowed: Stripe has to reach every moved connection first");
  if (apply) process.exitCode = 1;
} else if (apply) {
  const keys = [
    // The tombstone goes with the key. Alone it would mean "disconnected" to
    // bandSecretsWritten, which would then remove the whole connection.
    ...readable.map((name) => [name, ["stripeKey", "stripeKeyDeletedAtMs"]]),
    ...sealed.map((name) => [name, ["key"]]),
  ];
  // A document that is gone by now took its key with it.
  await each(keys.slice(0, limit), ([name, fields]) => patch(name, fields));
  const left = (await sealedKeys()).length + (await readableKeys()).length;
  console.log(`handled: ${Math.min(keys.length, limit)}, still stored: ${left}`);
  if (left === 0) console.log(`no key is stored any more. For retire-key-version.mjs: --keys-deleted-at ${new Date(now()).toISOString()}`);
  else if (keys.length <= limit) process.exitCode = 1;
}
