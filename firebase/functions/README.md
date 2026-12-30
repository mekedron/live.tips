# live.tips relay — Firebase Cloud Functions

The relay: 2nd-gen Cloud Functions (europe-west1, Node 20) + Firestore. It
replaces the Cloudflare Worker relay this project used to run (`worker/`, now
deleted) and keeps its validation, deep-link composition, SSR tip page, rate
caps, dedupe, and privacy invariants; the Worker's Durable Object storage
became the Firestore model below.

It also receives the card tips of signed-in artists. **No function here takes,
reads or uses a Stripe key**: it stays on the artist's devices, and nothing in
`src` calls Stripe. The server keeps one secret per connected band, the signing
secret of its webhook. See
[Card tips of signed-in artists](#card-tips-of-signed-in-artists).

## See it as a fan

The app shows artists their tip page without sending anything. That page is
`src/tip-page.ts` itself, bundled with `fan-view/entry.js` into the one file
`app/assets/fan_view/index.html`. **After a change of the tip page run
`npm run build:fan-view` and commit the file**; `test/fan-view.test.ts` fails
while it is an older one.

The page gets no address to pay at, only which methods there are. `entry.js`
says what else keeps it from sending.

## Data model

```
jars/{jarId}                     profile, ownerUid (null unless claimed with
                                 {owned: true}), readerUids[≤5], createdAtMs,
                                 lastSeenDay, tipsDay/tipsToday/tipsTotal,
                                 expiresAt (last activity + 90d)
jars/{jarId}/private/auth        { secretHash }           — server-only
jars/{jarId}/private/rate        minute/hour counters + hashed 60s dedupe sigs
jars/{jarId}/pendingTips/{uuid}  undelivered tips, expiresAt = tsMs + 1h
rateLimits/{key}                 quota buckets (salted IP hashes, uid days)
users/{uid}/devices/{deviceId}   app-written device registry (name, platform,
                                 model?, createdAtMs, lastSeenAtMs); the
                                 revoked/revokedAtMs fields are function-only
                                 (rules pin them; create must say revoked:false)
users/{uid}/private/security     { sessionsValidAfterMs } — function-written
                                 revocation watermark; rules gate all of
                                 users/** on auth_time·1000 ≥ watermark
linkCodes/{codeId}               QR add-device handshake (top-level: the
                                 redeeming device is unauthenticated); uid,
                                 status pending→claimed→confirmed→used |
                                 expired, attempts, requester?, redeemNonceHash,
                                 expiresAt = createdAtMs + 2 min
stripeConnections/{connectionId} one connected band: uid, bandId, state,
                                 livemode, webhookEndpointId, webhookSecret
                                 (ENVELOPE, see The signing secret),
                                 paymentLinkId, requestLinks, createdAtMs.
                                 connectionId is 128-bit random and doubles as
                                 the webhook URL token. Server-only for EVERY
                                 principal, the owner included — rules grant
                                 nothing, explicitly.
                                 Without `state` the band has not moved its key
                                 to the artist's devices yet; `key` is then a
                                 sealed Stripe key no code can use, until
                                 delete-stored-keys.mjs removes it
users/{uid}/bands/{bandId}/      server-written: where a Stripe tip of such a
  stripeLedger/{cs_…|ch_…}       band was stored ({place, sessionId?,
                                 storedAtMs}). No fan data, no expiry
users/{uid}/keyTransfers/{id}    a sealed Stripe key on its way between two of
                                 the artist's devices ({deviceId, bandId,
                                 createdAt, sealed?}); rules serve it for 5 min
users/{uid}/private/stripe       { connections: {bandId: connectionId} } —
                                 server-only pointer (NOT client-readable:
                                 rules now open private/security alone)
users/{uid}/bands/{bandId}/      webhook-fed tip queue, doc id = the Stripe
  stripeTips/{cs_…|ch_…}         object id; tsMs, method:"stripe",
                                 amountMinor, currency, name, message,
                                 inPerson, livemode, paymentIntentId?,
                                 expiresAt = arrival + 1h. Owner-readable and
                                 owner-deletable (delivery IS deletion, like
                                 pendingTips); created by the webhook
accountDeletions/{uid}           server-only: a deletion of the account that is
                                 under way (its stages), and for about two
                                 hours after it only {uid, completedAtMs}. See
                                 Deleting an account
retentionState/{collection}      server-only: how far the 24-month scrub has
                                 walked (frontier and recheck, {value, path})
```

## Functions

- `tip` (https) — GET `/t/:jarId` SSR page, GET `/t/:jarId/queue`, POST
  `/t/:jarId/tips`. Routed by the Hosting rewrite on **tip.live.tips**.
  - `queue` keeps an open page right: it answers with the song queue and the
    current `offer` (prices, currency, links), the same data the page is rendered
    from. A page asks when the fan returns to it and right before a card payment.
    Once song requests have been open on it, it also asks every 15 s. Requests
    that open later appear with the next answer; until then a page does not ask by
    itself, because every question is a database read. A changed price or currency is shown
    first and needs a second tap; a changed link alone is used silently. When no
    answer comes within 4 s, the payment goes on with the link the page has: a
    Stripe link never changes its price, so the worst case is a link that is off.
    A page that fails to take an answer over stops the payment and asks for a
    reload. A page that was opened with card alone has no form, so it offers
    nothing that needs one; when the card goes away, its button reloads it. A song that was played or skipped meanwhile is not paid for either.
  - `tips` takes what the page showed as `shownCurrency` and, for a song,
    `shownAmountMinor`. Another price is refused with 409 `price_changed` and the
    current offer, before Turnstile. Both fields are optional, for pages that were
    opened before they existed.
- Callables: `createJar`, `claimJar`, `updateJarProfile`, `deleteJar`,
  `rotateJarSecret`, `jarSeen`. All require Firebase Auth (anonymous ok);
  update/delete/seen accept owner-uid OR the jar secret.
- Device linking (QR handshake, see `src/linkcodes.ts` for the lifecycle):
  `createLinkCode` (auth, NON-anonymous) → `{code, expiresAtMs}`;
  `redeemLinkCode {code, deviceName, devicePlatform}` (no auth, IP-limited)
  → `{nonce}`; `confirmLinkCode {code}` (auth, owner — the anti-phishing
  tap); `collectLinkToken {code, nonce}` (no auth, polled) → `{pending:true}`
  until confirmed, then `{token}` (single-use custom token).
- Revocation: `revokeDevice {deviceId}` (cooperative flag only) and
  `revokeAllOtherDevices {currentDeviceId}` (watermark + device flags in one
  write, then `revokeRefreshTokens`) → `{revokedCount, token, unfinished}`. The
  caller's session ends, too, so it signs in again with `token`. When the
  devices cannot be listed or marked within three seconds each, the watermark is
  written alone and the flags get a second try. A step that fails or hangs never
  costs the caller its token: `unfinished` is true then, and calling again
  finishes the job.
- `accountExists {uid, deviceId}` (no auth, IP-limited) → `{exists, signedOut}`.
  `signedOut` is true only when the account's entry of that device says
  `revoked: true`: a device whose session was ended cannot read it itself, and
  removes its Stripe keys on this answer. See also Deleting an account.
- Cloud Stripe (signed-in accounts only, see the dedicated section):
  `stripeHookReserve`, `stripeHookActivate`, `stripeLinksSync`,
  `stripeCatchUp`, `stripeWebhookAddress`, `stripeDisconnect` (callables) and
  `stripeWebhook` (https, POST `/stripe/webhook/:connectionId` via the Hosting
  rewrite).
- `settleSet {bandId, sessionId, deviceNowMs}` (auth, guests too) → `{ok, more}`,
  see Tips that came while the device was offline.
- Scheduled: `sweepPendingTips` (10 min — fan text at rest ≤ ~70 min; also
  sweeps the cloud accounts' expired `stripeTips`), `expireJars` (daily;
  unowned jars past expiresAt), `sweepRateLimits` (hourly), `sweepLinkCodes`
  (hourly; link codes past expiresAt), `scrubOldTips` (daily, see Retention).
- Triggers: `bandDeleted` (see Deleting a band), `bandSecretsWritten` (see
  Disconnecting), `sendTipPush`.

## Tips that came while the device was offline

The server puts a tip into the set that `live/current` names as running, and
otherwise into `relayTips` with `unassignedAtMs`, its time of payment. That mark
means "no set yet". The app's own copies in `relayTips` do not have it.

When the app is back online it calls `settleSet` (`src/set-settle.ts`). The
start and end in the set's document decide, moved to the server's clock by
`deviceNowMs` (a difference under 5 s is ignored):

1. A set with an end that `live/current` still names as running is ended there.
2. A marked tip paid during the set moves into it and loses the mark. A set
   without an end adopts only while it runs.
3. A tip that an ended set holds and does not list goes into its list.
4. The same, but paid after the end: it moves to `relayTips` with the mark, and
   the next set can adopt it.

An end does not count while another device plays on: a device that was offline
stopped the set, and the lease in `live/current` was renewed more than 30 s
after that end (`stillPlays`). Then the set is treated as running.

A card tip that Stripe or the app reports again gets steps 3 and 4 at once, in
`storeStripeTip`.

Each tip moves in one transaction that checks where it is, so a failure leaves
it in one place and a second call changes nothing. One call moves up to 300
tips; `more` asks for another. Card tips take their time of payment from
`stripeLedger` or `processedEvents` (`paidAtMs`), because the tip itself says
when its checkout was opened. Refusals have a reason: `no-band`, `no-set`,
`account-deleted`. `unavailable` means try again.

## What the tip page tells a fan

The text follows the jar's route (`isRouted`, `src/store.ts`). A jar with both
`ownerUid` and `bandId` is **routed**: tips go into the artist's permanent
history, and the footer says that name and message are removed after 24 months.
Any other jar uses the `pendingTips` queue, and the footer says the tip waits
about an hour and is deleted. The details form repeats, next to its submit
button, that name and message are optional and may be shown on screen. A fan who
pays by card never sees that form, so the footer has to say it too.

A page with cards alone has the amounts and no form: the payment goes straight
to Stripe, which asks for name and message. Its footer does not speak of a tip
that waits with us. A page without any method shows one line and no word about
a tip. `updateJarProfile` accepts such a page, for example after the artist
disconnected Stripe. `createJar` refuses it.

## Card tips carry the nickname or nothing

Stripe also sends `customer_details.name`, the payer's legal name. It is never
used: `tipFromEvent` leaves a tip without a nickname nameless.

## Deleting a band

The app deletes the band's sessions, tips, secrets and doc. `bandDeleted`
(`src/band-delete.ts`) then removes what is left: the tip page, the Stripe
connection, anything still under the band's path, and its bell-feed entries. It
acts only while the band doc is absent, so a band that was written again under
the same id keeps its data.

The band's webhook and payment links at Stripe are the app's to remove, before
it deletes the band. The server cannot reach them.

## Deleting an account

`deleteAccount` (`src/account.ts`) erases the bands, their pages and Stripe
connections, everything else under `users/{uid}`, and the sign-in last.
`accountDeletions/{uid}` stands from the beginning. While it does, the rules
take no create or update under `users/{uid}`, and `createJar` refuses the
account: another device may still hold a valid token for up to an hour. After
the deletion the note keeps only the uid and the time. The hourly
`sweepAccountDeletions` runs every stage once more when the note is two hours
old, and then deletes it.

The artist's other devices leave the account by themselves. A deleted user and
an ended session look the same to the Firebase SDKs, so they ask
`accountExists`. It answers `false` only when the sign-in service says that it
has no such user and the account's document is gone too. Every other failure is
an error, never `false`: a device removes its Stripe key on `false`. It
needs no sign-in, because the account that asks has none any more, and a uid
cannot be guessed.

## Retention: names and messages go after 24 months

`scrubOldTips` (`src/retention.ts`) removes `name` and `message` from
`sessions/{id}/tips`, from `relayTips`, and from the `tips` array inside session
docs. Amount, song and time stay. Bell-feed entries of that age are deleted.

A run is bounded, and keeps two cursors per collection. `frontier` only moves
forward and is walked first, so docs that have just come of age are never held
up by finished ones. `recheck` circles over the older docs, for history that
arrives late from an uploaded local profile.

It needs the collection-group indexes in `firestore.indexes.json`. An entry in
`fieldOverrides` replaces a field's automatic indexes, so each one also lists
the collection-scope indexes that the app's own queries use.

## The QR flow

One ceremony, and the venue tablet uses it too: the **signed-in** device shows
the QR, the new device scans it, the signed-in device taps confirm. The QR
carries the codeId and nothing else; the token is collectable only by the
device holding the redeem nonce, which is minted at redeem time and never
appeared in the QR.

So a photographed QR is useless twice over: redeeming it only parks the code in
`claimed` until the owner taps confirm on the signed-in device, and collecting
the token needs the nonce, which only the first redeemer ever saw. A caller
holding the codeId alone cannot even tell how far the handshake has got —
`collectLinkToken` checks the nonce BEFORE the status, so every nonce-less
caller gets the same refusal (issue #19a). Five wrong nonces force-expire the
code: a leaked codeId buys 5 guesses at a 128-bit secret.

A `loginRequests` mirror flow (the tablet shows the QR, the artist's phone
approves) once existed and was deleted in the #22 cleanup — it had no callers
after the venue tablet was routed through `redeemLinkCode`. It is recoverable
from git history if a guest-account second-screen route is ever wanted.

## Card tips of signed-in artists

The key stays on the artist's devices and the app calls Stripe itself. The
server hands out a webhook address, keeps the signing secret and stores the
tips (`src/stripe-hook.ts`, `src/stripe-ledger.ts`). Guests get none of this,
and the local mode without an account touches none of these functions.
A refusal carries `details.reason`.

1. `stripeHookReserve {bandId}` → `{connectionId, url, replaces, active}`. The
   reservation lasts 15 minutes. `active` is the band's webhook connection now,
   for an app that lost the answer to its activation.
2. The app creates the endpoint at Stripe for `url`.
3. `stripeHookActivate {bandId, connectionId, replaces, endpointId,
   signingSecret, livemode, keyHint, paymentLinkId, requestLinks,
   sharesAccountWith}` → `{ok, connectionId, replacedEndpointId, ledgerBuilt}`.
   One transaction switches the band and deletes the previous connection, a
   stored key included. Repeating the call gives the same answer. If the band
   was connected elsewhere meanwhile: `aborted`, reason `replaced`.
4. The first signed delivery, tip or not, sets `verifiedAtMs` on the
   connection and in the band's `stripeConnection`.
5. `stripeLinksSync {bandId, paymentLinkId, requestLinks}` → `{ok}` adds links
   before a fan can pay through them. Nothing is ever removed.
6. `stripeCatchUp {bandId, tips}` → `{ok, ledgerBuilt, results: [{id,
   status}]}` takes up to 100 tips the device read from Stripe. `waiting` means
   not stored yet, send it again.

A band that connected before the key moved to the devices has a connection
without `state`. The webhook of such a connection, if it has one, goes on
bringing tips. Without a webhook the band gets no card tips until the artist
opens the new app and moves the key.

**One tip, one copy.** Every tip of a moved band goes through `storeStripeTip`.
It writes the tip and its ledger entry in one transaction, skips a tip that has
an entry and never overwrites a stored one. The tip goes into the set that ran
when it was PAID, otherwise into the archive. A set that has ended keeps its
tips in its own document too, because that is what the app reads. A tip older
than 10 minutes makes no push. The first activation enters the band's older
tips into the ledger; if it does not finish, the next `stripeCatchUp` goes on,
and past tips wait until then. If this code is ever reverted and released again,
raise `LEDGER_VERSION`: tips stored in between are missing from the ledgers.

**Card-reader taps** name no band, and Stripe reports them to every band on the
account. `sharesAccountWith` puts those bands under one `accountTag`, and
`chooseTapBand` picks the one that played, or played last, or connected first.

### Disconnecting

`stripeDisconnect {bandId, connectionId?}` → `{ok, strandedEndpoints}` deletes
the connection, the pointer and the status on the band. It is idempotent and
works for both kinds of connection. The app names the connection it means in
`connectionId`. If the band has another one by now, nothing is touched:
`aborted`, reason `replaced`. Without `connectionId`, as older apps call it, the
current connection goes. The app removes the webhook and deactivates the tip link at
Stripe before it calls, because only the app has the key. `strandedEndpoints`
names the endpoint that was registered; an app that removed it ignores that.
`deleteAccount` answers with the same list. A device without the key, and an app
build from before the move, leave the webhook and the tip link at Stripe. A
payment through that link still reaches the artist, and no tip is shown.

`stripeWebhookAddress {bandId}` → `{webhook: {endpointId, url} | null}` changes
nothing. The app asks it before it disconnects or deletes a band that has not
moved, because only the server knows that webhook, and shows the artist `url`:
Stripe's list of webhooks shows addresses and no ids. Without an answer the app
does not go on.

The oldest app builds do not call `stripeDisconnect`. They leave
`stripeKeyDeletedAtMs` in `users/{uid}/bands/{bandId}/secrets/v1`, and
`bandSecretsWritten` (`src/stripe-disconnect.ts`) then removes the connection of
a band that has not moved. It never touches a moved band, and it does nothing
about a readable `stripeKey` in that doc: `firestore.rules` lets no new one in,
and `delete-stored-keys.mjs` removes the old ones.

### The signing secret: envelope encryption with Cloud KMS

A webhook signing secret is **never stored in plaintext**. It is sealed with a
fresh one-shot AES-256-GCM data key, and only that DEK goes to Cloud KMS to be
wrapped (`src/stripe-crypto.ts`). Firestore holds `{wrapped DEK, IV,
ciphertext+tag}` — **a Firestore dump alone is worthless**; opening it requires
a `cryptoKeys.decrypt` call that only the functions' service account is allowed
to make.

One-time setup (owner, `gcloud`), before first deploy of these functions:

```sh
gcloud services enable cloudkms.googleapis.com --project=livetips-app

gcloud kms keyrings create livetips \
  --location=europe-west1 --project=livetips-app

gcloud kms keys create stripe-secrets \
  --keyring=livetips --location=europe-west1 --project=livetips-app \
  --purpose=encryption \
  --rotation-period=90d \
  --next-rotation-time=$(date -u -v+90d +%Y-%m-%dT%H:%M:%SZ)
```

(KMS key rotation re-keys future wraps automatically; old envelopes keep
decrypting because KMS retains prior key versions, until
`retire-key-version.mjs` destroys them.)

IAM — grant the functions' runtime service account encrypt/decrypt on that
key and nothing wider (2nd-gen functions run as the Compute Engine default
service account unless configured otherwise; check with
`gcloud functions describe stripeWebhook --region=europe-west1 --format='value(serviceConfig.serviceAccountEmail)'`):

```sh
PROJECT_NUMBER=$(gcloud projects describe livetips-app --format='value(projectNumber)')
gcloud kms keys add-iam-policy-binding stripe-secrets \
  --keyring=livetips --location=europe-west1 --project=livetips-app \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role=roles/cloudkms.cryptoKeyEncrypterDecrypter
```

The key resource is resolved at runtime as
`projects/$GCLOUD_PROJECT/locations/europe-west1/keyRings/livetips/cryptoKeys/stripe-secrets`;
override with the `KMS_KEY_RESOURCE` string param if it ever lives elsewhere.
If KMS is unreachable or unconfigured, activation and the webhook **fail
closed** (`internal` / 500), and nothing is stored or used unencrypted.

### The webhook pipeline, precisely

- **Signature is the auth.** Every request must carry a valid
  `Stripe-Signature` (HMAC-SHA256 over the raw bytes, ±5 min tolerance,
  timing-safe compare — `src/stripe-events.ts`) keyed by *that connection's*
  signing secret. Unverifiable → 400, logged loudly by connectionId, and
  nothing is touched.
- **Filter.** Only `checkout.session.completed` /
  `checkout.session.async_payment_succeeded` for **the band's own payment
  link** with `payment_status == "paid"`, and `charge.succeeded` where
  `payment_method_details.type == "card_present"`, become tips. An artist
  may run other business through the same Stripe account: everything else is
  answered 200 and **not stored** — the privacy policy states this filter.
  The card-present check is the same double-count guard the app's poller
  has always had (a QR checkout also emits `charge.succeeded`).
- **Idempotent by object id.** The queue doc id is the Stripe object id
  (`cs_…`/`ch_…`); `create()` refuses overwrites, so Stripe retries, re-sent
  events, and the completed/async pair for one session all collapse into one
  write (ALREADY_EXISTS → 200). The app's session model dedupes by the same
  id, which also absorbs a redelivery after the doc was consumed.
- **Bounded.** Per-uid quota (600 tips/h across bands; over it → 429 so
  Stripe retries into a later bucket — delayed, not lost) and a 60-doc
  per-band queue cap (oldest goes; a swept QR tip is still in History).
  Undelivered docs expire after 1 h via `sweepPendingTips`.
- **Fast 2xx.** The whole handler is one signature check, one mapping, one
  small batch — far inside Stripe's 20 s timeout.

### What a full compromise of this backend would allow

- **Could:** read the tips stored here (nicknames, messages, amounts), watch new
  ones arrive, and invent tips, because it holds the signing secrets.
- **Could NOT:** call Stripe for an artist, change a payment link or see anything
  else on their Stripe account. A signing secret opens nothing at Stripe.

This is true once `delete-stored-keys.mjs` has finished. Until then the database
still holds the sealed keys of the bands that have not moved, and whoever can
use the KMS key can open them.

### Leaving key custody

The scripts for the way out. They run on the machine of whoever does the step,
with that person's `gcloud` token, print totals only, and change nothing without
`--apply`. Every one can be run again after it stopped halfway.

```sh
export ACCESS_TOKEN=$(gcloud auth print-access-token)
node scripts/count-key-moves.mjs                             # only reads
node scripts/remind-key-move.mjs --until 2027-01-14          # count only
node scripts/remind-key-move.mjs --until 2027-01-14 --apply  # send
node scripts/delete-stored-keys.mjs                          # count only
node scripts/delete-stored-keys.mjs --apply --limit 1        # one, then look
node scripts/delete-stored-keys.mjs --apply                  # the rest
npm run build                                                # for the next one
node scripts/retire-key-version.mjs --keys-deleted-at <time>          # look
node scripts/retire-key-version.mjs --keys-deleted-at <time> --apply  # twice
```

- `count-key-moves.mjs` counts bands, live and test mode apart: with the key on
  the artist's devices, those of them Stripe has reached, those it has not
  reached for over a day, and those with the key still here. A new band that
  connected without ever storing a key here counts as moved. A guest who moved
  counts nowhere: a guest's band has no connection afterwards. The line "moved,
  but not reached by Stripe for over a day" is what stops the deletion of the
  stored keys, connections without a band included.
- `remind-key-move.mjs` sends one push to every account that still has a band
  with its key here, on each device with push switched on. A guest gets none, as
  the terms say: the script asks Firebase Auth for the sign-in methods and stops
  when it gets no answer. `--until` is the last day the app shows. `users/{uid}/private/keyMoveReminder` marks an account as
  reminded, so a second run skips it. The switches for tips and song requests do
  not matter here, the device's own push switch does. An account that moves while
  the script runs gets nothing, and a device that several entries or accounts
  name gets one push. It can get a second one in a later run when it belongs to
  two accounts and the first one has moved by then, because the other still has
  to. A push that Google could not deliver may still arrive until the last day ends.

- `delete-stored-keys.mjs` deletes every sealed key in `stripeConnections` and
  every readable one in `secrets/v1`. The connections stay, with their links and
  webhooks. **Run it only after the functions without `stripeProxy` are live**:
  before that, artists who have not moved still use these keys, and the script
  cannot check it. It refuses while a moved connection older than a day has never
  been reached by Stripe, and prints how many there are. It skips a `secrets/v1`
  that changed while it ran, and then says "not finished". When nothing is left
  it prints the time the next script asks for. **There is no way back**: an artist who had not moved connects again
  with a new key.
- `retire-key-version.mjs` makes the sealed keys unreadable wherever a copy may
  be, a backup included. It refuses while a key is still stored, before seven
  days have passed since the deletion, and when a signing secret does not open.
  The first run with `--apply` makes a new KMS key version and seals every
  signing secret again with it. A later one, at least a day after, opens every
  secret with the new version and only then schedules the old versions for
  destruction. Whoever runs it needs `roles/cloudkms.admin` and
  `roles/cloudkms.cryptoKeyEncrypterDecrypter` on the key. The way back, until
  the time it prints:

  ```sh
  gcloud kms keys versions restore <n> --key=stripe-secrets \
    --keyring=livetips --location=europe-west1 --project=livetips-app
  gcloud kms keys versions enable <n> --key=stripe-secrets \
    --keyring=livetips --location=europe-west1 --project=livetips-app
  ```

  A restored version is disabled, so it needs the second command too.

The tests run these scripts against the Firestore emulator and a stand-in for
KMS and FCM (`test-emulator/scripts.test.ts`). They do not prove the permissions
of the person who runs them, nor the timing and exact answers of the real KMS.

## Secrets (required — handlers fail closed when unset)

```sh
firebase functions:secrets:set TURNSTILE_SECRET   # Turnstile server key
firebase functions:secrets:set IP_HASH_SALT      # e.g. `openssl rand -base64 32`
```

Without `IP_HASH_SALT`, jar creation, tip POSTs and both QR flows' IP-quota'd
callables answer 500/internal rather than store an unsalted (brute-forceable)
digest of a visitor's IP. Without
`TURNSTILE_SECRET`, every tip verification fails (403). The public sitekey is
the `TURNSTILE_SITE_KEY` string param (default committed in `src/params.ts`).

The cloud-Stripe surface adds two non-secret **string params** (defaults are
right for production; override for emulators/staging):

- `KMS_KEY_RESOURCE` — the KMS key wrapping the DEKs (default derived from
  the project, see The signing secret above). The signing secrets are NOT
  function secrets: they are per-band data, envelope-encrypted in Firestore.
- `STRIPE_WEBHOOK_BASE` — where registered endpoints point (default
  `https://tip.live.tips/stripe/webhook`; the Hosting rewrite routes it to
  the `stripeWebhook` function).

## Firestore TTL policies (recommended)

The scheduled sweeps already delete expired docs, but Firestore TTL policies
are a free backstop. They cannot be declared in firebase.json — set them once
per collection group with gcloud (or Console → Firestore → TTL):

```sh
gcloud firestore fields ttl-policies update expiresAt \
  --collection-group=pendingTips --project=livetips-app
gcloud firestore fields ttl-policies update expiresAt \
  --collection-group=rateLimits --project=livetips-app
gcloud firestore fields ttl-policies update expiresAt \
  --collection-group=linkCodes --project=livetips-app
gcloud firestore fields ttl-policies update expiresAt \
  --collection-group=stripeTips --project=livetips-app
```

Do NOT add a TTL policy on `jars.expiresAt`: TTL deletes are unconditional,
but account-owned jars (ownerUid != null) must outlive their expiresAt — only
the `expireJars` sweep checks that, and TTL also would not delete the private/
pendingTips subcollections.

Note: TTL deletes lag up to ~24h; the 10-minute sweep is what actually holds
the "fan text at rest ≤ ~70 min" privacy invariant.

## Hosting / DNS

Hosting serves `firebase/hosting-public/` (a stub that redirects to
https://live.tips) plus the `/t/**` rewrite to the `tip` function. The main
site stays on GitHub Pages at the apex; tip pages move to **tip.live.tips**.

Cutover (later — deploys are wired, DNS is not):

1. Cloudflare DNS: `CNAME tip → livetips-app.web.app`, proxy **OFF** (grey
   cloud — Firebase must terminate TLS to provision its certificate).
2. Firebase console → Hosting → Add custom domain `tip.live.tips`.

## Develop

```sh
cd firebase/functions
npm install
npm run build   # tsc
npm test        # vitest, pure logic only (no emulator)
```

### Emulators

They need Java (used here: 25) and
`npm ci` in `firebase/rules-test`, which brings the Firebase CLI. If the
functions emulator fails with "socket hang up", set `TMPDIR=/tmp`.

```sh
npm run test:emulator   # test-emulator/: the webhook scenarios, about a minute
npm run emulator        # auth, firestore and functions, to try things
```

On other ports, pass a copy of `firebase.json` with `--config` and the functions
port as `FUNCTIONS_PORT`. The tests run the project `demo-livetips-test`, the
other one `demo-livetips`. There is no Cloud KMS in the emulator, so
a demo project seals with a throwaway key from the source (`src/kms.ts`,
`isLocalDemo`). That needs the emulator AND a project called `demo-…`; the
deployed functions have neither, and `test/kms.test.ts` pins it.

**Before you connect Stripe in the emulator,** open a tunnel to port 5001 and put
its address into `.env.local`, which git ignores and only the emulator reads.
Then restart the emulator:

```sh
cloudflared tunnel --url http://127.0.0.1:5001
echo 'STRIPE_WEBHOOK_BASE=https://<tunnel>/demo-livetips/europe-west1/stripeWebhook/stripe/webhook' > .env.local
```

Without it the emulator would take the live address from `.env`, and Stripe
would report your test payments to production. `stripeHookReserve` refuses that
with reason `live-webhook-base`. The app only says that it did not work; the
emulator's log names the file.

## Deploy

A merge to `main` that touches `firebase/**` deploys the rules, indexes,
functions and Hosting (`.github/workflows/firebase.yml`). The workflow signs in
to Google as `github-actions-deploy` without a stored key. That account can only
do what a deploy of the present kinds of functions needs. An owner grants these
by hand, before the merge that needs them:

- **A new secret:** give the functions' runtime account
  `roles/secretmanager.secretAccessor` on it, and the deploy account
  `roles/secretmanager.viewer`.
- **A trigger from a new Google service:** the project roles that the Firebase
  CLI names when it refuses to deploy.
- **A Google API that is not enabled yet:** enable it.

The Firebase CLI is pinned in `firebase/deploy-tools`. To update it, change the
version there, run `npm install --package-lock-only --ignore-scripts` and commit
both files.

## Deliberate deviations from the old Worker

- No WebSockets: the artist's app reads `pendingTips` via Firestore listeners
  and deletes docs on display (delivery IS deletion). POST /tips therefore
  can't know `delivered` synchronously and always answers `{redirectUrl,
  queued}` (`queued: false` only for a 60s-window duplicate).
- The per-doc DO alarm becomes the three scheduled sweeps; an unowned jar past
  `expiresAt` is treated as gone by the tip endpoint even before the daily
  sweep removes it.
- The edge burst limiter (12 tips/min/IP) becomes an hourly Firestore bucket
  (120/h/IP, salted hash); per-jar 6/min + 60/h caps are unchanged.
- Jar creation quotas: 20/hour per IP (as before) plus 20/day per uid.
- Receiving a tip extends the jar's `expiresAt`; in the worker only artist
  activity did. (A jar taking tips is not inactive.)
