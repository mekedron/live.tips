// The one push to artists whose Stripe key is still on the server: it names the
// last day to move it. Without --apply it sends and writes nothing. Prints
// totals only. See README.md, "Leaving key custody".
//
//   ACCESS_TOKEN=$(gcloud auth print-access-token) \
//     node scripts/remind-key-move.mjs --until YYYY-MM-DD [--apply] [--limit N]
//
// --until is the last day the app's card shows. --limit counts accounts.
//
// A guest gets none: the terms and the privacy policy promise that, and an
// older app can have registered a guest's device anyway.
//
// An account is reminded once: the marker is written before the push, so a run
// that dies in between leaves an account without the reminder, never with two.
// It is taken back only when Google refused every one of the account's devices.
// A device that several entries or accounts name gets one push, with one
// exception: when the account it was reminded for has moved, a later run reminds
// it for another account that has not.
import { DAY_MS, GoogleError, connections, documents, each, fieldsOf, google, now, options, project, query, read } from "./google-rest.mjs";
import { reminder } from "./key-move-reminder.mjs";

const { apply, limit, until } = options({ until: { type: "string" } });
const lastDay = /^\d{4}-\d\d-\d\d$/.test(until ?? "") ? Date.parse(`${until}T00:00:00Z`) : NaN;
const secondsLeft = Math.floor((lastDay + DAY_MS - now()) / 1000);
if (!(secondsLeft > 0 && secondsLeft < 28 * 86_400)) {
  throw new Error("--until needs the last day of the move as YYYY-MM-DD, at most four weeks ahead");
}

const marker = (uid) => `${documents}/users/${uid}/private/keyMoveReminder`;

/** Those of [uids] that get pushes at all, by the rule of accountGetsPush in
 * src/notifications.ts: Apple or Google is linked. An error stops the run. */
async function withoutGuests(uids) {
  const linked = new Set();
  for (let i = 0; i < uids.length; i += 100) {
    const { users = [] } = await google("identitytoolkit", "POST", `projects/${project}/accounts:lookup`, { localId: uids.slice(i, i + 100) });
    for (const { localId, providerUserInfo = [] } of users) {
      if (providerUserInfo.some((p) => p.providerId === "apple.com" || p.providerId === "google.com")) linked.add(localId);
    }
  }
  return uids.filter((uid) => linked.has(uid));
}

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

const unmovedOf = (list) => [...new Set(list.filter((c) => c.attached && !c.moved).map((c) => c.uid))];
/** The devices whose token is not in [reached], each token once. */
const fresh = (devices, reached) => [...new Map(devices.map((d) => [d.fcmToken, d])).values()].filter((d) => !reached.has(d.fcmToken));

const unmoved = unmovedOf(await connections());
const artists = await withoutGuests(unmoved);
const accounts = await each(artists, async (uid) => ({
  uid, devices: await devicesOf(uid),
  reminded: (await read(marker(uid))) !== null,
}));
const reached = new Set(accounts.filter((a) => a.reminded).flatMap((a) => a.devices.map((d) => d.fcmToken)));
const open = [];
const planned = new Set(reached);
for (const account of accounts.filter((a) => !a.reminded && a.devices.length > 0)) {
  const devices = fresh(account.devices, planned);
  for (const d of devices) planned.add(d.fcmToken);
  if (devices.length > 0) open.push(account);
}
const withoutPush = accounts.filter((a) => !a.reminded && a.devices.length === 0).length;
const reminded = accounts.filter((a) => a.reminded).length;
console.log(
  `accounts with a key on the server: ${unmoved.length}, guests: ${unmoved.length - accounts.length}, reminded before: ${reminded}, without push: ${withoutPush}, ` +
  `reached through another account: ${accounts.length - reminded - withoutPush - open.length}, ` +
  `to remind: ${open.length} on ${planned.size - reached.size} devices`,
);

if (apply) {
  const totals = { reminded: 0, unclear: 0, refused: 0, elsewhere: 0, moved: 0 };
  for (const { uid, devices: all } of open.slice(0, limit)) {
    // The list is from the start of the run, and artists go on moving.
    if (unmovedOf(await connections(uid)).length === 0) {
      totals.moved++;
      continue;
    }
    const devices = fresh(all, reached);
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
    devices.forEach((d, i) => { if (sent[i] !== false) reached.add(d.fcmToken); });
    if (sent.includes(true)) totals.reminded++;
    else if (sent.includes(null)) totals.unclear++;
    else {
      totals.refused++;
      await google("firestore", "DELETE", marker(uid));
    }
  }
  console.log(
    `reminded: ${totals.reminded}, refused by Google (a new run tries again): ${totals.refused}, ` +
    `no clear answer (not tried again): ${totals.unclear}, taken by another run: ${totals.elsewhere}, ` +
    `moved during the run: ${totals.moved}`,
  );
  if (totals.refused + totals.unclear > 0) process.exitCode = 1;
}
