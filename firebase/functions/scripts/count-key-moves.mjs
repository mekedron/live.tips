// How far the move of the Stripe keys to the artists' devices has come. Reads
// only, and prints totals only. See README.md, "Leaving key custody".
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) node scripts/count-key-moves.mjs
import { blockers, connections, isStale, readableKeys } from "./google-rest.mjs";

const all = await connections();
const count = (list, test) => list.filter(test).length;
for (const [mode, livemode] of [["live", true], ["test", false]]) {
  const bands = all.filter((c) => c.attached && (c.livemode === true) === livemode);
  console.log(
    `${mode} mode: moved: ${count(bands, (c) => c.moved)}, ` +
    `of them reached by Stripe: ${count(bands, (c) => c.moved && c.verifiedAtMs !== undefined)}, ` +
    `not reached for over a day: ${count(bands, isStale)}; ` +
    `not moved: ${count(bands, (c) => !c.moved)}`,
  );
}
console.log(`connections that belong to no band: ${count(all, (c) => !c.attached)}`);
console.log(blockers(all));
console.log(`keys outside a connection (secrets/v1): ${(await readableKeys()).length}`);
