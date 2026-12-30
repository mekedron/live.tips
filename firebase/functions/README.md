# live.tips relay — Firebase Cloud Functions

The relay: 2nd-gen Cloud Functions (europe-west1, Node 20) + Firestore. It
replaces the Cloudflare Worker relay this project used to run (`worker/`, now
deleted) and keeps its validation, deep-link composition, SSR tip page, rate
caps, dedupe, and privacy invariants; the Worker's Durable Object storage
became the Firestore model below.

It also receives **card tips from Stripe's webhook** for signed-in accounts. The
artist's Stripe key stays on the artist's devices, and the server keeps only the
webhook's signing secret: see [Connections without a key](#connections-without-a-key).
For bands that connected in an earlier version of the app it is still the
**key-custody backend**: their key lives here (encrypted, see below), and the app
reaches Stripe through `stripeProxy`. See
[Cloud Stripe](#cloud-stripe-key-custody-webhook-tips-and-the-proxy) — and
read [What changed in the trust model](#what-changed-in-the-trust-model-read-this)
before touching any of it.

## Data model

```
jars/{jarId}                     profile, ownerUid (null unless claimed with
                                 {owned: true}), readerUids[≤5], createdAtMs,
                                 lastSeenDay, tipsDay/tipsToday/tipsTotal,
                                 expiresAt (last activity + 90d), ownerSinceMs
                                 (only after a change of account)
jars/{jarId}/private/auth        { secretHash }           — server-only
jars/{jarId}/private/rate        minute/hour counters + hashed 60s dedupe sigs
jars/{jarId}/pendingTips/{uuid}  undelivered tips, expiresAt = tsMs + 1h
rateLimits/{key}                 quota buckets (salted IP hashes, uid days)
users/{uid}/devices/{deviceId}   app-written device registry (name, platform,
                                 model?, createdAtMs, lastSeenAtMs); the
                                 revoked/revokedAtMs fields are function-only
                                 (rules pin them; create must say revoked:false)
users/{uid}/private/security     { sessionsValidAfterMs, seenRequiredAfterMs,
                                 signInMethods?: {google?, apple?: {id,
                                 sinceMs}} }
                                 — function-written revocation watermark;
                                 rules gate all of users/** on
                                 auth_time·1000 ≥ watermark. The second field
                                 is equal to the first: the tokens made since
                                 then carry seenValidAfterMs, see Callables.
                                 signInMethods: the kept Google and Apple
                                 accounts, missing until the artist chose them
linkCodes/{codeId}               QR add-device handshake (top-level: the
                                 redeeming device is unauthenticated); uid,
                                 status pending→claimed→confirmed→used |
                                 expired, attempts, requester?, redeemNonceHash,
                                 expiresAt = createdAtMs + 2 min
stripeConnections/{connectionId} one connected band's Stripe custody doc:
                                 uid, bandId, key (ENVELOPE — see Cloud
                                 Stripe), livemode, webhookEndpointId,
                                 webhookSecret (envelope), paymentLinkId,
                                 createdAtMs. connectionId is 128-bit random
                                 and doubles as the webhook URL token.
                                 Server-only for EVERY principal, the owner
                                 included — rules grant nothing, explicitly
                                 A connection made by stripeHookActivate has
                                 state "active" and NO key: see Connections
                                 without a key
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
  update/delete/seen accept owner-uid OR the jar secret. `createJar` and
  `claimJar` with `owned: true` ask `requireFreshSession`, like the owner path of the
  others. An owner's `claimJar` also moves what waits in `pendingTips` into the
  account (`src/waiting-tips.ts`), on every call, once the artist has accepted the
  terms of 30 December 2026 (`users/{uid}.termsAcceptance`): into the running set when
  it was paid since its start, otherwise into `relayTips` with `unassignedAtMs`.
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
  finishes the job. With `methods: {keep: [{kind, id}], remove: [{kind, id}]}` the same
  write replaces the list `signInMethods` with what is kept. Everything else that is
  linked at Firebase is unlinked, whatever its kind, and named in `removed`. Then the
  account's email becomes one of a kept account, unless it is one already, the sessions are ended once more, and
  a last look at Firebase decides about `unfinished`. Refused before anything is
  written: a kept account that is not linked like that (`methods-changed`), and an
  account that would be left without one (`no-method-left`). Only an account without a
  list and without an email passes as a guest. Without `methods` the list and the
  linked accounts stay as they are.
- The list of sign-in methods (`src/sign-in-methods.ts`): an account with
  `signInMethods` takes a session straight from Google or Apple only with the listed
  id and an `auth_time` not before `sinceMs`. Our own tokens are judged by the
  watermark alone, everything else is refused. The rules ask the same, and a callable
  answers `unauthenticated` with `details.reason: "method-off"`.
  `keepSignInMethod {kind, id}` → `{listed}` lists the account that the artist is
  about to link or has just linked; without a list it does nothing.
  `removeSignInMethod {kind, forReplacement?, newId?}` takes one off and unlinks it,
  but not the last one that opens the account, unless it is being replaced. Both
  refuse the kind the calling session signed in with (`own-session`) and an account
  that opens another live.tips account (`in-use`).
- `readmitDevice {deviceId}` (auth) → `{signedOut}`: may a device that is marked
  `revoked: true` stay? `false` clears the mark. It takes a sign-in with Google or
  Apple that is newer than the mark and than the last `revokeAllOtherDevices`. For
  the web app `mintSessionToken` notes provider and time of the sign-in in the
  token (`signedInWith`, `signedInAtS`). Guests and devices that came in by "Add
  device" have no such sign-in and get `true`. A device without a mark gets `false`,
  as long as its session was not ended.
- Custom tokens come from `mintSessionToken`, `collectLinkToken` and
  `revokeAllOtherDevices`, all through `mintToken` (`src/devices.ts`). Each carries
  `seenValidAfterMs`: the account's `sessionsValidAfterMs` that the server saw when it
  made the token, 0 when there was none.
- Every callable that works for an account asks `requireFreshSession`. What a caller
  may do with a jar's secret alone does not ask it. After a `revokeAllOtherDevices`
  a session needs an `auth_time` and a `seenValidAfterMs` that are not older. Sessions
  straight from Google, Apple or a guest's sign-in have no `seenValidAfterMs` and need
  none, and neither does any session while `seenRequiredAfterMs` is not equal to
  `sessionsValidAfterMs`.
- `accountExists {uid, deviceId}` (no auth, IP-limited) → `{exists, signedOut}`.
  `signedOut` is true only when the account's entry of that device says
  `revoked: true`: a device whose session was ended cannot read it itself, and
  removes its Stripe keys on this answer. See also Deleting an account.
- Cloud Stripe (signed-in accounts only, see the dedicated section):
  `stripeConnect`, `stripeProxy`, `stripeDisconnect` (callables),
  `stripeHookReserve`, `stripeHookActivate`, `stripeLinksSync`,
  `stripeCatchUp` (callables, see Connections without a key) and
  `stripeWebhook` (https, POST `/stripe/webhook/:connectionId` via the
  Hosting rewrite).
- `settleSet {bandId, sessionId, deviceNowMs}` (auth, guests too) → `{ok, more}`,
  see Tips that came while the device was offline.
- Scheduled: `sweepPendingTips` (10 min — fan text at rest ≤ ~70 min; also
  sweeps the cloud accounts' expired `stripeTips`), `expireJars` (daily;
  unowned jars past expiresAt), `sweepRateLimits` (hourly), `sweepLinkCodes`
  (hourly; link codes past expiresAt), `scrubOldTips` (daily, see Retention).
- Triggers: `bandDeleted` (see Deleting a band), `bandSecretsWritten` (see Keys
  that were synced in plaintext), `sendTipPush`.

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
about an hour and is deleted, unless the page moves into an account. The details form repeats, next to its submit
button, that name and message are optional and may be shown on screen. A fan who
pays by card never sees that form, so the footer has to say it too.

## Card tips carry the nickname or nothing

Stripe also sends `customer_details.name`, the payer's legal name. It is never
used: `tipFromEvent` leaves a tip without a nickname nameless, and `stripeProxy`
sends `customer_details: { name: null }`. The key stays, because app builds in
the field parse it and would put that name on stage.

## Deleting a band

The app deletes the band's sessions, tips, secrets and doc. `bandDeleted`
(`src/band-delete.ts`) then removes what is left: the tip page, the Stripe
connection, anything still under the band's path, and its bell-feed entries. It
acts only while the band doc is absent, so a band that was written again under
the same id keeps its data.

`bandSecretsWritten` runs for the same deletion. Either may come first, and the
Stripe key is gone after the first teardown, so both deactivate the main tip
link when the band no longer exists. Removing or replacing only the key leaves
the link active. Song-request links are not deactivated by either.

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

## Cloud Stripe (key custody, webhook tips, and the proxy)

For a **cloud account** (guests included) that connected before the key moved to
the artist's devices, this server holds the Stripe restricted key and calls
Stripe with it:

1. `stripeConnect` **refuses every key** with `failed-precondition`, reason
   `update-app` and the text "This version of live.tips is too old to connect
   Stripe. Reload the page and try again.", which an older app shows as it is. The keys stored before keep working until their band
   moves (see Connections without a key), so their number only falls. Such a
   band has `stripeConnection {livemode, keyHint, connectedAtMs}` on its doc,
   the only trace of the key a client can read.
2. A running set **polls** `stripeProxy listEvents`. With a webhook, Stripe
   also pushes each tip to `stripeWebhook`; both use the Stripe object id, so
   a tip seen twice counts once.
3. `stripeProxy {bandId, op, params?}` covers the handful of non-realtime
   calls the app still needs — a **strict allowlist** (`src/stripe-ops.ts`),
   not a passthrough. The operations mirror the app's `StripeRequests`:
   `checkKey`, `createTipJar`,
   `updateTipJarDetails`, `deactivatePaymentLink`, the song-link trio,
   `listEvents`, `listTips`, `listTaps`.

   `listTips` and `listTaps` are the **reconciliation pair**, and they exist
   because the webhook is a delivery mechanism, not a guarantee: Stripe can
   be late, our function can be down, an artist can disable or delete the
   endpoint in their own dashboard. Both take an optional
   `createdAfterMs` window ("everything since the set started", floored to
   Stripe's whole-second `created[gte]`) plus the usual
   `startingAfter`/`limit` paging, so the app can ask "what did this account
   actually take in since T" on live-session start/resume and periodically
   as a safety net. `listTips` re-reads the QR checkouts; `listTaps`
   (`GET /v1/charges`, filtered server-side to succeeded+paid
   **card-present** charges) is the one that MUST exist: an in-person tap
   appears in no other list, so without it a dropped webhook loses that tip
   from History permanently. The card-present filter is the same
   double-count guard as the webhook's (a QR checkout also produces a
   charge, card-NOT-present), and the sanitizer strips the payer before
   anything goes to a device — above all `billing_details.name`, the
   cardholder read off the chip: a tap is anonymous on stage by design.
   Both return `{…, hasMore, nextCursor}` where `nextCursor` is the last
   RAW item's id — a page can sanitize to nothing (a busy QR night is a
   page of card-not-present charges) and the loop must still advance.
4. `stripeDisconnect {bandId, connectionId?, deactivateLink?}` deletes the webhook endpoint
   from the artist's dashboard (best effort — a revoked key must not strand
   our cleanup), optionally deactivates the payment link, and deletes the
   ciphertext and pointer. Idempotent.

**The local, no-account mode is UNCHANGED and none of this touches it**: its
key stays in the device keychain, its calls go straight to `api.stripe.com`,
and its polling loop is untouched. "No live.tips server between you and
Stripe" remains literally true for that mode — nothing in these functions can
even be addressed without a Firebase uid and a stored connection.

### Key custody: envelope encryption with Cloud KMS

The restricted key and the webhook signing secret are **never stored in
plaintext**. Each is sealed with a fresh one-shot AES-256-GCM data key, and
only that DEK goes to Cloud KMS to be wrapped (`src/stripe-crypto.ts`).
Firestore holds `{wrapped DEK, IV, ciphertext+tag}` — **a Firestore dump
alone is worthless**; reading a key back requires a `cryptoKeys.decrypt`
call that only the functions' service account is allowed to make. KMS never
sees a Stripe key; Firestore never sees a usable one.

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
decrypting because KMS retains prior key versions. Envelopes record the key
resource in `kmsKeyName` so a manual re-wrap migration is possible later.)

IAM — grant the functions' runtime service account encrypt/decrypt on that
key and nothing wider (2nd-gen functions run as the Compute Engine default
service account unless configured otherwise; check with
`gcloud functions describe stripeConnect --region=europe-west1 --format='value(serviceConfig.serviceAccountEmail)'`):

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
If KMS is unreachable or unconfigured, every custody path **fails closed**
(`internal` / 500) — nothing is ever stored or used unencrypted.

### Permissions of a stored key

What the create-key form asked for, and `stripeProxy checkKey` probes:

| Resource               | Permission | Why                                            |
| ---------------------- | ---------- | ---------------------------------------------- |
| Checkout Sessions      | **Read**   | History (`listTips`)                           |
| Events                 | **Read**   | the live feed of a running set (`listEvents`)  |
| Charges                | **Read**   | in-person tap tips (payloads + `listTaps`)     |
| Payment Links          | **Write**  | create / edit / deactivate the tip link        |
| Products               | **Write**  | the "Tip" product                              |
| Prices                 | **Write**  | the pay-what-you-want price                    |

**Webhook Endpoints — Write is optional.** A connection whose key had it got a
webhook, so tips between sets arrive too; the others work through the app's
poll, and a card tip between sets then raises no notification. Nothing the key
can do moves money: no refunds, no payouts, no transfers, no balance.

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

### What changed in the trust model (read this)

Bluntly: **for a signed-in cloud account, live.tips is now IN the Stripe
path** of the tips. With no account and only Stripe, no live.tips server sits
between the artist and Stripe. The Stripe key stays on the artist's devices in
both modes. For an account this backend holds the signing secret of the
webhook, and keys connected in earlier versions of the app until those are
replaced or deleted. It signs Stripe requests only with such an earlier key.

What a full compromise of this backend (code + KMS decrypt rights) would
allow, and would not:

- **Could:** read connected artists' tip/checkout data (names, messages,
  amounts); create or deactivate payment links, products and prices on their
  accounts; register or delete webhook endpoints; watch tips arrive.
  Payment links it created would still pay **the artist** — the key grants
  no way to redirect funds.
- **Could NOT:** move money out (no refunds, payouts, transfers, balance or
  account permissions on the key); see full card numbers (Stripe never
  exposes them to any key); touch local-mode artists at all (their keys are
  not here); read the keys from a Firestore dump alone (envelope + KMS) or
  from logs (never logged).

The blast radius is bounded by the restricted key's own permission list —
and no `sk_` key was ever taken.

### Connections without a key

The key stays on the artist's devices and the app calls Stripe itself. The
server hands out a webhook address, keeps the signing secret and stores the
tips (`src/stripe-hook.ts`, `src/stripe-ledger.ts`). Guests get none of this.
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

`stripeDisconnect` returns `strandedEndpoints`: endpoints that are still
registered at Stripe, because the server has no key to remove them with. The
app names the connection it means in `connectionId`. If the band has another
one by now, nothing is touched: `aborted`, reason `replaced`. Without
`connectionId`, as older apps call it, the current connection goes.
`stripeProxy` answers `listEvents` and `listTips` of such a band with nothing
and refuses the rest with reason `update-app`, and so does `stripeConnect`.

**One tip, one copy.** Every tip of such a band goes through `storeStripeTip`.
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

### Leaving key custody

The scripts for the way out. They run on the machine of whoever does the step,
with that person's `gcloud` token, print totals only, and change nothing without
`--apply`.

```sh
export ACCESS_TOKEN=$(gcloud auth print-access-token)
node scripts/count-key-moves.mjs                             # only reads
node scripts/remind-key-move.mjs --until 2027-01-14          # count only
node scripts/remind-key-move.mjs --until 2027-01-14 --apply  # send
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

### Keys that were synced in plaintext

The app used to keep the key readable in
`users/{uid}/bands/{bandId}/secrets/v1.stripeKey`. `bandSecretsWritten`
(`src/stripe-custody.ts`) runs on every write to that doc and seals whatever
key it finds, removing the plaintext in the same transaction, after checking
that the sealed copy opens. It calls Stripe for nothing. Existing docs are
migrated by touching them; the script never reads a key and prints no ids:

```sh
export ACCESS_TOKEN=$(gcloud auth print-access-token)
node scripts/seal-existing-keys.mjs                      # count only
node scripts/seal-existing-keys.mjs --apply --limit 1    # one, then look
node scripts/seal-existing-keys.mjs --apply              # the rest
```

`firestore.rules` refuses a new plaintext key, so this can only find old ones.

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
  the project, see Cloud Stripe above). The Stripe keys themselves are NOT
  function secrets: they are per-artist data, envelope-encrypted in Firestore.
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
npm run test:emulator   # test-emulator/: webhooks, the way back for a signed-out device, about a minute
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
