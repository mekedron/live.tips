// The one push to artists whose Stripe key is still on the server: it names the
// last day to move it. Without --apply it sends and writes nothing. Prints
// totals only. See README.md, "Leaving key custody".
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) \
//     node scripts/remind-key-move.mjs --until YYYY-MM-DD [--apply] [--limit N]
//
// --until is the end date the app's card shows. --limit counts accounts.
//
// An account is reminded once: the marker is written before the push, so a run
// that dies in between leaves an account without the reminder, never with two.
// It is taken back only when Google refused every one of the account's devices.
import { DAY_MS, GoogleError, connections, documents, each, fieldsOf, google, now, options, project, query, read } from "./google-rest.mjs";
import { reminder } from "./key-move-reminder.mjs";

const { apply, limit, until } = options({ until: { type: "string" } });
const lastDay = /^\d{4}-\d\d-\d\d$/.test(until ?? "") ? Date.parse(`${until}T00:00:00Z`) : NaN;
const secondsLeft = Math.floor((lastDay + DAY_MS - now()) / 1000);
if (!(secondsLeft > 0 && secondsLeft < 28 * 86_400)) {
  throw new Error("--until needs the last day of the move as YYYY-MM-DD, at most four weeks ahead");
}

const marker = (uid) => `${documents}/users/${uid}/private/keyMoveReminder`;

/** The devices with push switched on, by the rules of src/notifications.ts. */
async function devicesOf(uid) {
  const found = await query(`${documents}/users/${uid}`, { from: [{ collectionId: "devices" }] },
    ["revoked", "pushEnabled", "fcmToken", "locale"]);
  return found.map(fieldsOf)
    .filter((d) => d.revoked !== true && d.pushEnabled !== false && typeof d.fcmToken === "string" && d.fcmToken !== "");
}

/** True: delivered to Google. False: refused, nothing was sent. Null: no clear
 * answer, so it may have been sent. */
async function push(device) {
  const link = "https://live.tips/app/";
  try {
    await google("fcm", "POST", `projects/${project}/messages:send`, { message: {
      token: device.fcmToken,
      notification: reminder(typeof device.locale === "string" ? device.locale : "en", lastDay),
      data: { kind: "keyMove" },
      webpush: {
        headers: { TTL: String(secondsLeft), Urgency: "high" },
        fcm_options: { link },
        notification: { icon: "https://live.tips/app/icons/Icon-192.png", tag: "livetips-key-move" },
      },
      android: { ttl: `${secondsLeft}s`, notification: { channel_id: "tips" } },
      apns: { headers: { "apns-expiration": String(lastDay / 1000 + 86_400) }, payload: { aps: { sound: "default" } } },
    } });
    return true;
  } catch (e) {
    return e instanceof GoogleError && e.status < 500 ? false : null;
  }
}

const unmoved = [...new Set((await connections()).filter((c) => c.attached && !c.moved).map((c) => c.uid))];
const accounts = await each(unmoved, async (uid) => ({
  uid, devices: await devicesOf(uid),
  reminded: (await read(marker(uid))) !== null,
}));
const open = accounts.filter((a) => !a.reminded && a.devices.length > 0);
console.log(
  `accounts with a key on the server: ${accounts.length}, reminded before: ${accounts.filter((a) => a.reminded).length}, ` +
  `without push: ${accounts.filter((a) => !a.reminded && a.devices.length === 0).length}, ` +
  `to remind: ${open.length} on ${open.flatMap((a) => a.devices).length} devices`,
);

if (apply) {
  const totals = { reminded: 0, unclear: 0, refused: 0, elsewhere: 0 };
  for (const { uid, devices } of open.slice(0, limit)) {
    try {
      await google("firestore", "POST", `${documents}/users/${uid}/private?documentId=keyMoveReminder&mask.fieldPaths=__name__`, {
        fields: { startedAtMs: { integerValue: String(now()) } },
      });
    } catch (e) {
      if (!(e instanceof GoogleError && e.status === 409)) throw e;
      totals.elsewhere++; // another run took this account since the count above
      continue;
    }
    const sent = await each(devices, push);
    if (sent.includes(true)) totals.reminded++;
    else if (sent.includes(null)) totals.unclear++;
    else {
      totals.refused++;
      await google("firestore", "DELETE", marker(uid));
    }
  }
  console.log(
    `reminded: ${totals.reminded}, refused by Google (a new run tries again): ${totals.refused}, ` +
    `no clear answer (not tried again): ${totals.unclear}, taken by another run: ${totals.elsewhere}`,
  );
  if (totals.refused + totals.unclear > 0) process.exitCode = 1;
}
