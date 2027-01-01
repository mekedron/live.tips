# Architecture

One Flutter app, serverless by default. With **no account** (the default) the artist's device
talks straight to `api.stripe.com` with a restricted key created by the artist — no live.tips
backend sees the key or the tips. An **optional connected mode** adds Revolut/MobilePay via a
minimal relay (`firebase/`, `tip.live.tips`); it is described in [Optional
relay](#optional-relay-firebasetiplivetips) below and keeps no tip history for a no-account jar.
An **optional account** (Firebase Auth) syncs bands, settings and history across an artist's
devices and lets several of them watch one live session — see
[Accounts](#accounts-optional-and-what-signing-in-changes). The Stripe key stays on the artist's
devices there too: signing in adds a **webhook**, so that Stripe reports tips to a server that
holds only the webhook's signing secret, and it makes push notifications available. The details
are in [Signing in changes the ingestion path, not where the key
lives](#signing-in-changes-the-ingestion-path-not-where-the-key-lives). Without an account and
with only Stripe, the key and the tips stay between the device and Stripe. This document
explains the moving parts and the reasoning.

## The core loop: polling instead of webhooks

> **This section describes the no-account (device-local) path.** A tablet on a stage has no
> public HTTPS endpoint, so a no-account setup polls Stripe from the device. A guest account
> does the same. **For any other account Stripe pushes tips to a webhook on our server**, and a
> leading device that holds the key polls as well, so a broken webhook does not silence the
> stage. See [Signing in changes the ingestion path, not where the key
> lives](#signing-in-changes-the-ingestion-path-not-where-the-key-lives). The event-shape and
> dedupe reasoning below is identical on both paths.

Webhooks need a public HTTPS endpoint — a tablet on a stage doesn't have one.
Stripe recommends webhooks and does **not** document polling as a sanctioned
alternative; `/v1/events` is a documented endpoint that we poll deliberately,
accepting the trade-off, which is what `StripeTipSource` does during a live
session for a no-account jar:

Two limits this buys us, and they set the poll interval:

- `/v1/events` only lists events **going back 30 days** — fine for a live set,
  useless as a tip ledger. Without an account, tip history lives on the device.
- Stripe allows roughly **500 read requests per transaction** over a rolling
  30 days, with a floor of **10,000 reads/month**. A 4-second poll across a
  3-hour set is ~2,700 reads, so a busy month of long sets on a quiet account can
  approach the floor. This is why the default interval is 4 s and not 1 s.

1. **Prime:** fetch the newest event id of the polled types → that's the cursor.
   Without one, polls read everything with `created[gte] = session start − 60 s`
   (device clocks drift), paging back with `starting_after`. That is the case
   when the account has no events, when the newest one is from after
   the start, and when Stripe could not be asked.
2. **Tick (every 2–15 s, configurable):** `GET /v1/events?types[]=…&
   ending_before=<cursor>` returns only events newer than the cursor.
   Advance the cursor, keep paging while `has_more`.
3. **Filter:** see the two observed paths below.
4. Each new tip updates the session total/progress and triggers confetti.

Tips are de-duplicated by id at the source *and* in the session model
(belt and suspenders — the model survives restarts).

### Two observed paths, and why they can't collide

live.tips never *takes* a payment. It watches the artist's account and
recognizes tips in it. Two kinds arrive:

| | Event | Object | Id | Tipper |
| --- | --- | --- | --- | --- |
| **Online (QR)** | `checkout.session.completed`, `checkout.session.async_payment_succeeded` | Checkout Session | `cs_…` | name + message, if they typed them |
| **In person (tap)** | `charge.succeeded` | Charge | `ch_…` | none — anonymous |

- **Online.** Keep sessions where `payment_link == our link` and
  `payment_status == "paid"`. Both event types can fire for one payment; the id
  is the same, so the dedupe absorbs it.
- **In person.** The artist takes a contactless tap into the same Stripe
  account — Tap to Pay in Stripe's own Dashboard app, or a Terminal reader.
  live.tips does not drive the reader and knows nothing about it; it just sees
  the Charge. Keep charges where
  **`payment_method_details.type == "card_present"`** (plus `status ==
  "succeeded"` and `paid == true`).

That `card_present` check is load-bearing. **A Checkout Session payment also
emits `charge.succeeded`** — so accepting charges without it would count every
QR tip twice, once as `cs_…` and once as `ch_…`, under two ids that no
de-duplication can tie together. The card in a reader is card-*present*; a card
typed into a Checkout page is not. That single field is the whole guard, and
`tip_source_test.dart` pins it.

We watch the **Charge**, not the PaymentIntent: the Charge is the object that
carries `payment_method_details` (the discriminator) together with the settled
`amount` and `currency`. A PaymentIntent carries neither — its payment-method
detail hangs off `latest_charge`, unexpanded in the event payload — so
`payment_intent.succeeded` would cost an extra API call per tip and an extra
read scope. See <https://docs.stripe.com/api/charges/object>.

> **The assumption in-person tips rest on: the artist's Stripe account is
> dedicated to tips.** A tap has no payment link, no product, nothing of ours
> on it — we cannot narrow it to "a live.tips tip" the way we narrow a Checkout
> Session to our link. So live.tips treats *any* card-present payment in the
> account as a tip. Sell merch on a card reader through the same account and
> the merch sale drops into the jar. This is stated in the onboarding doc as
> well; if it ever stops being true, the in-person path needs a real
> discriminator (a dedicated Terminal location, or metadata on the charge).

Event payloads embed the full object, including `amount_total` /
`amount`, `currency`, `customer_details`, and our two custom fields
(`nickname`, `message`) — no follow-up API calls needed. This whole pipeline
(restricted key → link → real card payment → polled event with custom fields)
is verified end-to-end against a Stripe sandbox.

Full tip history doesn't use events (30-day API retention); it pages
`GET /v1/checkout/sessions?payment_link=…&status=complete` instead. Note that
in-person taps are *not* Checkout Sessions, so they don't appear in that list:
they live in the session record they arrived in (History → Sessions), or in the
general list when that set was discarded, and, of course, in the artist's own
Stripe dashboard.

Failure handling: 401 → "key revoked" message; 429 → skip a few ticks;
network errors → keep retrying and show a status dot. The poller never
crashes a session.

## The tip jar

Created once in the artist's account, all tagged `metadata[managed_by]=live.tips`:

- **Product** "Tips — <artist>"
- **Price** with `custom_unit_amount[enabled]=true` (pay what you want)
- **Payment Link** with `submit_type=pay`, two optional custom text fields
  (nickname, message), and a custom thank-you confirmation

`submit_type` is load-bearing and it is not cosmetic: it also picks the checkout
**hostname**. `donate` — which this used to send — puts the link on
`donate.stripe.com` behind a "Donate" button, i.e. every artist's printed QR code
told them, and Stripe, that they were collecting donations. They are not. A tip
is paid for a service rendered (the performance); a donation is tied to a
charitable purpose. Stripe treats those as different businesses, and charitable
fundraising is approval-gated — *prohibited* outside AU/CA/GB/US, which is most
of where live.tips artists are. Sending `pay` keeps the link on
`checkout.stripe.com` and stops the app priming its own users into a category
that gets them refused. See [tips, not donations](onboarding/tips-not-donations.md).

The link URL is rendered as a QR code — on the home screen, fullscreen for
printing, and on the live screen's side panel so the audience can scan straight
from the stage display.

## Bands (multi-account)

One artist, several acts: a solo set tonight, the band on Friday — each with
its own links, so nothing gets re-generated or renamed between gigs. A
**band** owns everything payment- and identity-shaped: the Stripe restricted
key + tip jar, the relay jar (Revolut/MobilePay), QR mode, last goal, poster
wording, session history, the relay-tip archive, and the resumable session.
Device-wide preferences (theme, stage look, poll cadence) stay shared.

Mechanically: a registry (`accounts_v1`: `{activeId, accounts:[{id,name,…}]}`)
plus per-band namespacing — every per-band SharedPreferences key and keychain
entry is suffixed with the band's account id (`tip_jar_v1_<id>`,
`stripe_api_key_<id>`, …). `AppState` carries the active band; `RootGate`
keys its subtree by account id so a switch remounts every screen. Switching
loads the target band's secrets from the keychain at runtime; it is refused
while a live session runs (a session is bound to its band's key and relay
jar — the controller additionally snapshots the account id at start so
its writes can't leak across bands). The relay keepalive pings **every**
band's jar, not just the active one, so idle tip pages never hit the
90-day expiry. Removing a band deletes its data + secrets (a best-effort
`deleteJar` included); secrets that survive a locked keychain are
tombstoned and wiped on a later boot.

Migration from the single-band layout is crash-safe and two-phase: the prefs
phase copies the legacy blobs into namespaced keys (type-aware, byte-
identical, under an id persisted *before* anything moves), lifts the
band-scoped fields out of `settings_v1`, commits by writing the registry,
and only then deletes the legacy keys. The keychain phase is retried each
boot until it succeeds (a locked keychain just means booting signed-out
once, exactly like today) and adopts secrets surviving an app reinstall.
Legacy keys written by a downgraded build are swept into a fresh band on
the next boot instead of being ignored.

The switcher lives where the band name shows: the name on Home (and a chip
on the side rail, welcome, and jar-setup screens) opens a sheet listing
every band with its configured methods, plus "Add a band" — which creates
an empty active band and runs the normal onboarding, since every screen
already reads "the active band". Abandoned, never-configured bands are
garbage-collected on switch-away. A band counts as used, and stays, when it has
a payment method, history or saved band settings (the songs are in there), or
when it once had a payment method. That last one is a mark each disconnect
leaves: `had_payment_method_v1_<id>` on a device without an account, and the
`stripeKeyDeletedAtMs` / `relaySecretDeletedAtMs` fields of the band's
`secrets/v1` in an account. A band that moves from the device into an account
takes its mark along as `hadPaymentMethod` on the band doc.

## Accounts (optional), and what signing in changes

A band is a gig identity; an **account** is a person, and it owns bands.
Accounts are optional and off by default: the app still boots into the **local
profile**, which is exactly what it always was — SharedPreferences plus the
keychain, no uid, no live.tips backend at all. Everything in this section
happens only when the artist deliberately signs in.

Four ways to be, three of them Firebase Auth:

- **No account** — the default, device-local, unchanged.
- **Apple** or **Google**.
- **Guest** — an *explicit* anonymous account. It syncs and can be revoked, but
  there is nothing to recover it with if the device is lost.

Sign-in flows that hand the artist to Google or Apple bounce through Firebase
Auth's OAuth handler, and the artist reads that domain in the popup's address
bar — so it is **`auth.live.tips`**, not `livetips-app.firebaseapp.com`. It is a
custom domain on the same Hosting site as `tip.live.tips`, and Hosting serves the
reserved `/__/auth/*` handler on every custom domain attached to a site. The web
SDK takes the domain from `FirebaseOptions.authDomain`; the Android/Apple SDKs
ignore that field and read `FirebaseAuth.customAuthDomain` instead (which is what
Sign in with Apple *on Android* rides, having no native sheet). Both are set in
`data/firebase/auth_domain.dart` and applied at boot in `main.dart` — deliberately
not in the generated `firebase_options.dart`, which `flutterfire configure`
would overwrite. `livetips-app.firebaseapp.com` stays authorized as a fallback.

That last one collides with something: the relay *also* signs in anonymously,
purely as a transport credential (see [Optional relay](#optional-relay-firebasetiplivetips)),
so "is this Firebase user anonymous?" cannot be the question that decides
whether the artist has an account. The **accounts directory** — the device-local
list of profiles this device knows (`AccountsDirectory`, in prefs) — is the
discriminator instead: a uid is an account **iff the directory says so**, and
the only thing that puts one there is `AuthController._run`, i.e. a sign-in the
artist actually asked for. A relay transport uid is a Firebase user like any
other and still never reaches the switcher, the repository selection, or the
device list.

**The Firebase keys are limited in Google Cloud.** They are public by design: every
browser and every app gets one. So each key works only with the five services the
app calls: Identity Toolkit, Secure Token, Firestore, Firebase Installations and
FCM Registration. The browser key also works only from `live.tips`,
`auth.live.tips`, `livetips-app.firebaseapp.com` and `localhost` (any port, but
not `127.0.0.1`), and the Apple key only in `com.mekedron.LiveTips`. **Add a new
web address or a new Firebase service to the key first, or Google refuses it.**
The limits live in the project `livetips-app` under "APIs & Services", then
"Credentials", not in this repository.

The Android key is not tied to the app. Before anyone ties it, test Sign in with
Apple on Android: it runs in a browser page, which does not say which app opened
it, so Google would probably refuse it.

### What syncs, and what deliberately does not

`AccountDataRepository` is the seam: one contract, two implementations —
`LocalStoreRepository` (prefs + keychain, unchanged) and `FirestoreRepository`
(`users/{uid}/**`). The contract's reads are **synchronous** and Firestore has
no synchronous reads, so every non-secret read is served from an in-memory
mirror fed by snapshot listeners: writes update the mirror *before* the network
ack (a read-back right after a write must see the new value, exactly like
prefs), and offline persistence means the first snapshot after a restart
arrives from cache. Another device's edit lands as a mirror update plus an
`onChanged` nudge, which is how it reaches the UI.

Firestore ends a listener for good when the rules refuse it, also when that lasts only for a moment.
"Sign out everywhere else" does that to the device that taps it: a change that arrives before its
new session ends the listener. So the listeners of the mirrors, of `live/current`, of the bell, of the
devices and of the sign-in methods go through `LastingListeners`. One that ended begins again when the account shows a new session on this device
(`newSessionsProvider`), and only then, so a device that is really signed out does not keep trying.
Another tab of the same browser hears of the new session from Firebase.

Synced under the account: the band list, each band's Stripe tip jar and relay
jar, band settings, app settings, session history, the relay-tip archive, and
the song-request library. Deliberately **not** synced, in every implementation:
which band is active (what a device is looking at is a device's business) and the
in-flight session crash snapshot (two devices' half-finished sets must never
overwrite each other). Both stay in prefs.

The **relay jar secret** stays keychain-first: it lives under the account (hashed
in the relay's own `jars/{jarId}/private/auth`, and mirrored to the device
keychain for the fast path) so any device can serve the tip page offline. The
**Stripe restricted key does not sync at all** — it stays on the devices the artist put it on, next.

### Signing in changes the ingestion path, not where the key lives

- **The key stays on the device.** The app saves it under `stripe_device_key_<bandId>` in the
  keychain (on the web, in browser storage) and calls `api.stripe.com` itself. No callable takes
  it. A device's registry entry lists the bands it holds a key for, so the app can say where the
  key is.
- **The webhook.** For an account that is not a guest, the app registers an endpoint in the
  artist's Stripe account that points at `tip.live.tips/stripe/webhook/{connectionId}`:
  `stripeHookReserve` hands out the address, the app creates the endpoint, `stripeHookActivate`
  stores the signing secret. A guest gets no endpoint, because nobody could come back to remove
  it: a guest's device polls and writes its own tips, like a local profile.
- **Terms before the webhook.** `StripeConnector` creates no endpoint before the server has the
  artist's acceptance of the current terms (`kTermsVersion`). Where a button connects the key, the
  line beside it makes the press the acceptance. Where there is none (a guest adds a sign-in, a
  local profile is uploaded, a repair), it waits until the artist accepts the notice.
- **What the server keeps.** `stripeConnections/{connectionId}` holds the signing secret, sealed
  with envelope encryption — a per-secret AES-256-GCM data key wrapped by **Cloud KMS**
  (`europe-west1`, key ring `livetips/stripe-secrets`) — with the endpoint's id, the ids of the
  tip and song links, and a tag shared by the artist's bands on one Stripe account. The rules deny
  that doc to **every** principal, the owning artist included. The band doc carries a non-secret
  `stripeConnection {livemode, keyHint, connectedAtMs, custody: "device", connectionId,
  endpointId, verifiedAtMs}`.
- **Links are reported before they are used.** The app tells the server about every new tip or song
  link (`stripeLinksSync`) before a fan can see it. A connection that another device makes at that
  moment can still lack the link. So every device, whenever it checks the open band, compares the
  band's links with what it knows to be reported, and reports what is missing. The next catch-up
  goes back to the time when all links were last known, or to the start of the band.
- **An old link goes off last.** When another tip or song link takes its place, the band's record
  comes first, then the fan page, and the old link goes off at Stripe only after both. Until then the
  device notes it (`replacedLinks` in `StripeDeviceState`). It asks the account's database and tells
  the fan page again before it switches the link off, also after a restart. While it cannot be sure,
  or once the device is signed out, both links stay on. The page never shows a card link beside a
  price that the link does not charge. When Stripe does not answer the switch-off, the app waits five
  minutes or for its next start before it asks again, because other changes wait in the same line.
  Only the device that replaced a link knows of it. So when another device disconnects the band or
  moves it to another Stripe account, this one switches its noted links off with the key it still has,
  as soon as it learns of it or at its next start, and at the latest before the artist removes that
  key. What the key cannot do goes into the list "Clean up in Stripe".
- **A key of another Stripe account takes no link along.** The songs lose their links and get new ones
  in the new account. What the band has in the old one is saved on the device before the new key takes
  the old one's place, because only the old key can switch it off there. The fan page comes first. In
  an account, a connect stops when live.tips does not answer, and the next check goes on with it: the
  old key stays until then. When another device disconnects or deletes the band meanwhile, that stands,
  and the old links go off with the old key, or into the list. Without an account the new key is saved all the same. The old links then
  stay on, and the list opens once the page has the new links, or after a day at the latest. A fan page
  that is gone or refuses the change holds nothing up. The first setup works the same way for a band
  that has links and lost its key.
- **A song link is reported only with proof.** During a move to another Stripe account the band has
  the new connection before the new song links. The server never forgets a song link and has room
  for 200. So a device reports one only when its key sees both the connection's webhook and the link
  at Stripe. It reads the account's links as a list, and asks one by one for those that many other
  links hide. What it found is reported even when Stripe fails for the rest. The tip link needs no
  key.
- **Not every report is a tip.** Stripe reports every completed checkout and every successful charge
  on the account. `tipFromEvent` keeps checkouts through the band's own links and card-present
  charges. Everything else is answered 200 and not stored, and not logged with its contents.
- **One writer, one copy.** The webhook, the leading device's poll and the catch-up of earlier tips
  (`stripeCatchUp`) all end in `storeStripeTip`. It writes the tip and an entry in the band's
  `stripeLedger` in one transaction and skips a tip that has an entry. The tip goes into the set
  that ran when it was **paid**, otherwise into the band's `relayTips` archive.
- **A tip can arrive before the server knows its set.** Then it waits in `relayTips` with the mark
  `unassignedAtMs`, and `settleSet` moves it into the set that ran when it was paid. This covers
  tips from the fan page, too.
- **A device without the key** runs sets, shows tips and history, and cannot change anything at
  Stripe. A venue device never gets a key.
- **Moving the key.** One signed-in device shows a code, the other scans it. The code holds a random
  32-byte secret that never reaches the server. The key travels through
  `users/{uid}/keyTransfers/{id}`, encrypted with AES-256-GCM under a key derived from that secret
  (HKDF-SHA256) and bound to the account and the transfer. The rules serve the doc for five minutes,
  to the owner only, and a sweep every ten minutes removes what is left.

**Keys connected in an earlier version.** Those versions gave the server the key itself, guests
included. Such a band has no `custody` in its `stripeConnection`. Its key is sealed in
`stripeConnections/*` like a signing secret, is opened only inside Cloud Functions and is never
handed back to a device. The app reaches Stripe for it through the strict-allowlist `stripeProxy`
callable. A key that a still older version wrote in plaintext is sealed on sight by
`bandSecretsWritten`. When the artist connects a new key, `stripeHookActivate` deletes the old
connection, sealed key included, in the same transaction; for a guest the app calls
`stripeDisconnect`. Keys that are left when the time for the move ends are deleted.

The **relay** money path converges on the same router: for a **cloud** jar
(carrying `ownerUid` + `bandId`) a Revolut/MobilePay/Monzo tip is written directly
into the account too, with **no consume-once queue and no one-hour TTL** — those
collections are the artist's own history, kept as long as the band, with fan names and
messages removed after 24 months. The
`pendingTips` delivery queue described under [Optional relay](#optional-relay-firebasetiplivetips)
is now taken **only** for a jar without a complete route — i.e. no-account jars
(forever) and cloud jars until a claim installs the route. The app claims every page of
the open account when it opens and right after a page is created (`RelayKeepalive`), and a
live set claims its own again. A page whose profile is still on the device waits until
the move into the account is finished. Tips that wait in the queue at that moment come along: the
claim moves them into the account in its own transaction, with the ids the app gives them and
without a notification (`waiting-tips.ts`). A page that comes from another account brings none.
Only for an artist who has accepted the terms of 30 December 2026 or later
(`users/{uid}.termsAcceptance`, read in the same transaction): for anyone else the tips stay in
the queue until the sweep, or until a claim after the acceptance.

**Signing in changes the privacy story, and the change deserves to be said out loud.** In a
Stripe-only local profile no live.tips server sees tips, fan names, fan messages or the Stripe
key; the key is sent only to Stripe. (On the web there is no keychain, so the key sits in
browser storage, signed in or not.) In a signed-in account the server sees the tips — a night's
tips (messages included) are stored in Firestore under the artist's own uid, and Stripe reports
the account's other payments to the webhook, which discards them. It does not see the key. No
other account can read any of it: the rules grant `users/{uid}/**` to that uid alone, and
`stripeConnections/*` to nobody, so cross-account reads (URL-guessing included) are denied by
the rules. The operator has technical access to the database. Fan names and messages are removed
after 24 months. "No live.tips server sees a tip" holds only for a Stripe-only local profile.
That is the price of the second device, and it is the artist's to pay or refuse.

## Sessions & persistence

`LiveSessionController` (Riverpod `Notifier`) owns the active session: polling
timer, tips, editable goal, stage lock. Every mutation persists the
session + event cursor to `SharedPreferences`, so a crash or app restart can
**resume** the session — and the stored cursor means tips made while the
app was dead are still collected. Completed sessions are archived locally and
shown in History → Sessions.

Secrets live elsewhere: the API key and the (salted SHA-256) PIN go in the
platform keychain/keystore via `flutter_secure_storage`.

```
lib/
├── core/        # money/currency helpers, theme, onboarding constants
├── domain/      # Tip, LiveSession, TipJar, BandAccount, BandSettings,
│                # AppSettings, StageSettings, JarTipAttribution (pure Dart)
├── data/        # StripeClient (REST), StripeRequests (typed ops),
│                # TipSource (stripe poller + demo), stores, migrations
├── state/       # Riverpod providers, LiveSessionController
├── features/    # onboarding / setup / home / live / lock / history / settings
│                # live/stage/ = the stage visualizations (see below)
└── widgets/     # QR blocks, tip tiles, banners, band switcher
```

## Live sessions across devices

Only for signed-in accounts: the local profile keeps its sessions device-local
through `LocalSessionCoordinator`, exactly as before. `CloudSessionCoordinator`
implements the same `SessionCoordinator` seam over Firestore.

**One live session per account, and it is structural rather than policed.** The
coordination doc sits at a *fixed* path — `users/{uid}/live/current` — so two
"Go live" taps contend on the same document and the claim transaction lets
exactly one through. The loser is told which band is already live, and the shell
shows "Live session running in {band}" with a Join button instead.

> **Tip ingestion for a cloud jar goes through the server.** Webhook tips and relay tips are
> written straight into the account (see [Signing in changes the ingestion path, not where the
> key lives](#signing-in-changes-the-ingestion-path-not-where-the-key-lives)), and a leader that
> holds the key polls Stripe and hands what it finds to `stripeCatchUp`. The shared object id
> keeps the two from double counting. A guest's leader writes its Stripe tips itself. For a band
> whose key the server still holds, the leader polls through `stripeProxy`. The server writes
> into the same `sessions/{sessionId}/tips` subcollection the devices listen to, and it reads
> the leader lease to decide *live session vs. archive*. What the leader still owns is
> coordination and publishing the fan-page request-queue aggregate; presentation ("shown",
> confetti) is device-local. A jar that predates this — or a no-account jar — still ingests
> through a polling/relay **leader** exactly as below.

Two roles:

- The **leader** (the device that started, or resumed, the session) coordinates
  the set and, for a jar not yet on the server-direct path, runs the Stripe poll
  and the relay listener and writes every fresh tip to
  `users/{uid}/bands/{bandId}/sessions/{sessionId}/tips/{tipId}` — doc id = tip id,
  and Stripe and relay ids are both stable, so redeliveries and racing writers
  (a device or the server webhook) overwrite instead of duplicating.
- **Every** device, the leader included, *ingests* only from a listener on that
  subcollection. One code path, identical ordering everywhere, whether the writer
  was a device or the server. The leader's own tips come back through Firestore's
  latency-compensated local echo, so nothing is delayed, and the dedupe-by-id makes
  the echo free.

The leader holds a **lease**: `leaderLeaseUntilMs = now + 45 s`, stamped on every poll tick —
and stamped *before* the poll, so a failing Stripe call still keeps the lease. (An outage must
not hand leadership around for nobody's benefit.) A follower that sees the lease stale by more
than two minutes may take over, in another transaction, and backfills the session window in case
the dead leader died holding unpublished tips. A device that the account still names as the leader
does not wait for that: after a reload and "Join" it leads again at once, and tells the fan page
what the account says by then. The tabs of a browser share the id of the device, so one of them
leads only while no other tab holds the browser's lock for the set (`one_tab.dart`). For a band with a webhook it needs no Stripe key,
because the server delivers the tips. For a guest's band it needs one to poll with. A zombie
leader waking from a long sleep keeps polling harmlessly: its writes are idempotent and its stop
still flips the same doc.

Firestore ends a listener for good when the rules refuse it, also when that lasts only for a
moment. So after each transaction on `live/current` that goes through, a device listens again to
what it no longer hears.
While the account refuses it, it does not listen anew. Tips that come again count once, by their id.

The song requests of the running set are in `live/current.requests`. The switch in the settings is
saved with the band's songs only, with the time of the tap (`songRequests.switchedAtMs`), and
Firestore keeps that write until the connection is back. The devices in the set hear of it and take
it over when it is newer than the last press in the set (`requests.openAtMs`). So the last tap wins,
whichever arrives first, and an edit of the songs does not end a pause. The times come from the
devices' own clocks. An app that does not know the two fields ignores them: its set does not hear of
the switch, and its own presses count in the order they arrive.

Stop belongs to the stopping device: it flips `active: false` — but only if the
doc still names *its* session, because a stale-lease successor's night is not
its to end — and finalizes `sessions/{sessionId}` with the full assembled set.
That finalized doc **is** the history entry, which is exactly why stop must not
also append through the repository: the night would be archived twice. Every
other device watches the doc go inactive, tears down, and drops its snapshot.

### Without internet

A set starts, runs and stops without the server, and is put right when it is back.

- **Every change to `live/current` is a transaction** with one attempt and 5 s that writes only
  while the doc names this device's set as running. A plain write would wait in Firestore's queue
  and land in whatever set runs by then. An edit that did not go through goes with a later one.
- **"Go live"** opens the stage after 5 s at the latest, with "Connection trouble", and tries the
  claim again on every poll tick. Only a missing connection opens the stage. A refusal does not.
  The claim installs the set's own doc in the same transaction, so a set without a doc is one the
  account never heard of. When another set runs by then, this one ends where that one began.
  Except when that one was stopped or discarded here and still waits for a sign of life from the
  device that led it: then this set goes on, and tries the claim again until that is known.
- **"Stop"** first writes a `StoppedSet` into the device's storage. `SetSettler`
  (`app/lib/state/set_settler.dart`) works through them right after a stop, at the start of the
  app, before "Go live" and every 30 s: it ends the set, writes the final list, calls `settleSet`
  and deletes the record. When a try took longer than 5 s, the next one gets 25 s: on a slow
  connection the reads of one transaction take that long. A set that plays on elsewhere is left alone. When another device
  leads it, its lease may be from before that one was closed. So the record waits until a device in the
  set renews its time or the time of all has run out, as for a discard below. A set of
  the same band that was begun and stopped here meanwhile gets its end and list at once, and its record
  waits, too: until the older set is over, the server keeps the tips of both in that one. After that
  `settleSet` is called for the newer set once more. An end that is already
  there stays, unless this device led the set until its own later stop. A stop for a sign-out
  leaves no record, and `forgetAccountBands` deletes those that wait.
- **History on the device that stopped the set** shows it as the stop left it, also while the account
  still calls it running (`FirestoreRepository.readSessionHistory`). A tip sent after the stop is
  listed on its own until the server has moved it. Other devices show the end once it is in the
  account.
- **"Discard it" and "Discard & start new"** leave a `StoppedSet` with `discarded`, and `SetSettler`
  works through it like a stop, so it survives a restart. The set ends in `live/current`, its tips
  move to `relayTips`, and the page stops taking song requests. A tip paid after the discard gets the
  mark `unassignedAtMs` there, so the next set can take it. The set's document is replaced by a
  marker (`{id, discarded, updatedAtMs}`) that stays. It has no `startedAt`, so no list of sets finds
  it, and a device that comes back with a copy of the set does not bring the set back. A set that
  has an end already stays in the history. One that another tab plays goes on there.
- **Discarding while other devices were in the set.** A device that only joined shows that it is there
  in `live/current.watchers`, renewed like the lease. The discarding device takes itself out, and when
  it led, the device that was there last becomes the leader. Then the record waits. When another
  device renews its time, the set goes on there and the record goes. When the time of all has run
  out, about three minutes after the last renewal, the set is discarded as above. A leader that was
  cut off meanwhile hears of it by `live/current.discarded`, and its tips go to `relayTips`, too.
  While the record of a stop or a discard waits like this, the bar with "Join" stays
  (`leftSetsProvider`). Joining first takes the stop or discard back (`SetSettler.takeBack`): it
  writes this device into `live/current`, so that a try that is on its way fails, and then deletes
  the record. Without an answer from the account the record stands and the set is not joined.
  A set without an account is discarded on the device in the same way, without a marker.
- **Card tips nobody saw.** Without a webhook only the app asks Stripe, and a set can be stopped
  before the internet is back. So once such a set is finished in the account, `SetSettler` reads
  Stripe once more for the time of the set, with the key of the set's own band and the links in the
  record (`stoppedSetCardsProvider`). It adds a tip by its time of payment, and only one that is in
  no other set and not in the general list. `settleSet` then completes the list. The record waits
  while Stripe cannot be reached, and goes when the key is gone or refused. While a record waits,
  the band's next set leaves tips paid during it alone.
- **The tip page** stops taking song requests at "Stop". When that word does not get through, a
  `PageToClose` waits in the device's storage, also for a set without an account, and `SetSettler`
  repeats the close (`app/lib/state/tip_page_closer.dart`) at the same moments as above. It does not
  wait for the set, nor the set for it. Each try looks up which page the band has now, and in an
  account asks the server whether a set of the band runs on another device: then it keeps silent. A
  leader that is signed out from elsewhere cannot end its set any more. If another device was in the
  set when it last heard of it (`othersThere`), it leaves the page open and the record waits. A
  page that is gone counts as closed. After 12 hours the server has closed the page by itself, and
  the record goes. The close names its set (`closeOf`), so the server ignores it when a newer set of
  the account has the page. A page without an account knows no names of sets. There the first word of
  a new set deletes the record, and is said once more after a late close that was already on its way.
- **Back online**, the leader calls `settleSet` after its next confirmed lease.
- **The status** follows Firestore's `isFromCache` and, for the leader, two failed renewals of the
  lease in a row: Firestore alone does not notice a connection that only went silent for a minute
  and more.
  A set without an account has no lease. There `FirestoreRedialer` asks Firestore's server for any
  answer 12 seconds after the last one, so less than 300 times an hour. Each question reads no
  document and may take 8 seconds, because a slow connection is not a lost one. Two in a row without
  an answer show the warning, 28 seconds after the connection went silent at the latest. Then only
  an answer ends it, not a snapshot: Firestore may not have noticed the outage at all.
- **The return** (`FirestoreRedialer`, also for a set without an account). After a long outage
  Firestore can wait for minutes before it tries again: its own wait grows to 90 seconds, and on a
  phone that of the connection below it to about two and a half minutes. While the status says that
  the connection is gone, the app asks Firestore's server for any answer every 3 seconds, and has
  Firestore connect again when one comes. If Firestore stays away nevertheless, the pause between two
  such redials grows from 5 seconds to a minute, so that none cuts off the one before it. A new outage
  starts small again. In a healthy set with an account it does nothing. Firestore's
  own off and on keeps the connection below it, and with it that second wait. So the iPhone redials
  through `AppDelegate.swift`, and Android first ends that wait in `ReconnectableChannels.kt`.
  A leader that lost its lease renewals counts as back only when one goes through, not when
  Firestore answers again: every redial makes it answer again.
  Firestore also answers from the cache when nothing is wrong: once after each redial, and on Android
  from 15 seconds after the app left the screen until the server is heard again after the return. So a
  loss that comes up while the app is hidden, or within 8 seconds after it was opened or redialed, is
  shown only if the server is not back when those 8 seconds are over.
  After an update of Firestore or gRPC, repeat the Android test: cut the servers for five minutes
  without airplane mode. If the update builds connections in another way, nothing else warns that
  Android is slow again.
- **History** shows an ended set from its list only. A set without an end is read from its `tips`
  collection. `settleSet` keeps the list complete.

### Leaving an account

On iPhone and Android, Firestore keeps a copy of what it read in the app's files, one per account,
with fans' names in it. The web keeps none.

- **A sign-out** waits up to 5 s for changes the server does not have yet, and in the same 5 s
  `SetSettler.finish` finishes the sets that were stopped here. Then
  `AccountSessions.remove` stops that account's Firestore, ends the session, deletes the copy and
  closes its Firebase app. A deleted or revoked account goes the same way without the wait. The
  artist may open another account during the wait: the sign-out ends the account it was started for.
- **Fans' names go first.** The app deletes its own records of the account's sets, and writes the
  notes below, before it stops Firestore. A full storage loses the note, never the deletion.
- **No transaction may be open when Firestore stops.** On iPhone a transaction that asks for a
  document after that crashes the app, and the plugin's native side goes on trying after the app's
  own time limit. So `transact` starts no read once its caller has given up or the copy is being
  stopped (`stopWithoutTransactions`), and during a sign-out `SetSettler` first asks the server over
  plain HTTP. Without an answer it starts nothing.
- **The Firebase app closes last.** A transaction without an answer stays in the plugin for up to
  30 s, and its last word names the app, which crashes an iPhone when the app was deleted
  meanwhile. So `AccountSessions` deletes the app when `transactionsUnderWay` is through. The session
  and the stored copy are gone long before that.
- **A stopped set that was not finished in time** leaves a `StoppedSetNote`: account, band and set
  IDs, start, end, and whether this device led. Nothing about fans, songs or the band. The next
  sign-in to that account on this device ends the set by the same rules as a record, but writes only
  the end. `settleSet` completes the list from the set's `tips` collection. A card tip that only
  this device knew stays out of the set, and Stripe has it. Without a note, another device shows the
  set as live until its lease runs out, and the next set or the first device's next sign-in ends it.
  A venue device, a guest and a deleted or revoked account leave no note.
- **A tip page that still takes song requests** is closed in the same 5 s. Otherwise its
  `PageToClose` stays under the same rules as a note: account, band and set IDs and the end, but
  neither the page nor its secret. So only the next sign-in to that account on this device can close
  the page. Until then, and always after a guest or on a venue device, the 12 hours close it.
- **What could not be deleted** stays on a list in the device's storage. It never holds up the
  sign-out, and `clearLeftCopies` tries again at the next start. A device without that list has
  never cleared anything, so its first start clears every copy that no signed-in account uses.
- **A session that fails to open at the start** has not ended. It keeps its slot and its copy, with
  the changes the server does not have, and the next start tries again. The copy goes when the
  artist signs in to that account anew, or removes it.
- **A session that ended by itself**, for example after "Sign out everywhere else" on another device,
  stays until the next start or the next sign-in to that account: `commit` puts the new session in its
  place and deletes the old copy, with the changes the server never got. The app hears of the end only
  when it renews the sign-in, up to an hour later, so `commit` asks the server before it keeps a
  session. Only the server's clear word ends one: no internet, no answer within 5 s and any other
  error do not. Once the app knows, the account sheet says so, a tap signs in again, and it
  does not count for the limit of five accounts.
- **The default app** also carries guest tips. Stopping its Firestore ends listeners without a word,
  so a tip feed that is open listens again (`defaultCleared`).

## Devices, revocation, and adding one by QR

Settings → Security lists the account's devices (`users/{uid}/devices/{deviceId}`).
The app writes its own row — name, platform, model, timestamps — but `revoked` /
`revokedAtMs` are function-owned and pinned by the rules, and clients may not
delete a device row at all: delete-and-recreate would launder a revocation away.

An ordinary sign-out leaves the row and marks it with `signedOut`
(`DeviceRegistry.leave`), and the list hides it. Only a registration removes the
mark: the next sign-in, or `undoLeave` for an account that still has its session
here. That runs at the end of every sign-out, at the start of the app and when it
comes back to the front, because a sign-out can fail or be cut short. "Last seen" does not, and nothing registers the device while the
sign-out is under way. The mark is the device's own word, so it protects nothing:
`revoked` is separate, and "Sign out everywhere else" covers marked rows as well.
A device that signs out without internet cannot leave the mark and stays in the
list.

The same write switches the notifications off (`pushEnabled: false`), deletes the
push token and remembers in `pushAfterSignIn` that they were on. The server does not
read that field. The registration after the next sign-in, at a start of the app or
after a sign-out that failed puts the choice back and removes the field. The app
watches its row (`PushTokenGuard`): when that comes to say "on" without a token, the
app asks for one, whatever brought the row there. It does not when the server has just
removed a dead token, because the phone may hand out the same one again. That waits
for the next start or return to the front, and so does a token that could not be
stored after three more tries. A tab that was open all the time does not put
the choice back (`ReturningAccounts`). Neither does a device that was signed out from
another one (`revoked`), until the server lets it in again. The switch in Settings removes the field, too. An entry from
before `pushEnabled` counts as on when it has a token. A venue device remembers no
choice, brings none back and never gets a token. A wipe (`DeviceKindNotifier.wipeDevice`)
gives the device a new id at once, so the next sign-in makes a new row and the old one,
with the choice in it, is never used again.

The tabs of a browser share the storage, but each keeps in memory what it read at its start
(`OtherTabs`). A tab that signs out or wipes the device holds a browser lock until it is through.
Meanwhile no other tab writes the device entry, and one that is just starting waits, 10 seconds at
most. The browser frees the lock when the tab is closed or crashes, so a sign-out that was cut short
still brings the device back. Afterwards the other tabs load the page again (`OtherTabsGuard`), one
that slept as soon as it wakes up. A tab that has another account open, or none, waits until no set
runs, no page is open on top and the first page is not the setup of the tip link: a form or the
summary of a set would be lost. Until then it writes no entry for the account that is signed out. A
tab without an account follows a sign-in in the same way. A tab that has the account open follows a
new sign-in to it at once, because its own session is the old one. In a browser without such locks, a tab
that starts during a sign-out still switches the notifications on again. The phone apps have no
tabs.

Revocation comes in two strengths, and it is worth being clear which is which:

- **Revoke a device** is *cooperative*. It sets the flag; the device watches its
  own doc, and when the server shows it the flag, it removes the account's Stripe
  keys and signs itself out, unless the artist has signed in on it again since. A
  device that never comes back online never finds
  out, and keeps the key.
- **Sign out everywhere else** is the real kill switch. `revokeAllOtherDevices`
  stamps a watermark at `users/{uid}/private/security.sessionsValidAfterMs` and
  calls Firebase's `revokeRefreshTokens`. Every rule under `users/**`, and the
  rules of the account's own tip pages, compare the caller's session against that
  watermark, so an ID token minted before the revocation loses all of it
  **immediately**, rather than after the ≤1 h of cryptographic validity it has
  left. Two things must not be older than the watermark: `auth_time`, and
  `seenValidAfterMs`, the watermark that the server put into the custom token the
  session was made from. A session straight from Google, Apple or a guest's
  sign-in has no such field and needs none. The callables make the same check
  (`sessionHolds` in `devices.ts` and in `firestore.rules`). A reader of a tip page
  came in with the page's secret, so no account is asked. Accounts that never
  revoked have no security doc and short-circuit on `exists()`. The caller's own
  session dies with the rest — so the callable mints it a custom token *after*
  the revoke and returns it, and the calling device signs straight back in with
  that. No provider round-trip at the one moment the account's credentials are
  down, which is also why a **guest account** may pull this switch.

  No step after the watermark may keep that token back: without it the caller is
  locked out, and a guest for good. Each step has three seconds. When one fails,
  the answer says `unfinished`. The app signs in with the token first and then
  asks the artist to tap the button again. `SignOutOthers`
  (`app/lib/state/sign_out_others.dart`) does it, not the page with the button:
  the artist may leave the page or open another account during the wait, and the
  token still goes to the account that tapped. A result that the page cannot
  show appears above whatever page is open, as soon as that account is.

  Before the switch the app shows the Google and Apple accounts that are linked, and
  the artist says which are theirs. The server keeps those as a list next to the
  watermark (`signInMethods`, see `firebase/functions/README.md`) and unlinks the
  others. From then on a session straight from Google or Apple opens the account only
  when its id is on the list.
  An account without a list, because its artist never answered, is not asked.
  Linking therefore tells the server the id (`keepSignInMethod`), from the artist's
  own sign-in there.
  An artist with no account of their own on the list chooses one first; a note on the
  device (`SignOutNote`) brings them back to it after an interruption, and until then
  no sign-out is sent.

  The flags of the other devices are set in the same write as the watermark.
  Those devices can no longer read them, so they ask the server instead: see
  "When this device was signed out from another one" below. The switch ends the
  sessions of a hostile device, too, but it cannot take a key from one, nor from
  a device that stays offline.

Adding a device is a QR handshake, and the load-bearing part is that the
already-signed-in device must **confirm** it. The signed-in device displays
`https://tip.live.tips/link#c=<code>`. The new device is unauthenticated — which
is why `linkCodes/{codeId}` is a top-level collection and why redeeming is
IP-quota'd — so it redeems the code, names itself, and then polls. Nothing has
been minted yet: the signed-in device sees the requester's name appear and must
tap to confirm, and only then does `collectLinkToken` return a single-use custom
token. Codes are single-use, attempt-capped, and expire in two minutes. Without
that confirm tap a code shoulder-surfed off a screen would be a silent account
takeover; with it, it is a request the artist can refuse.

### When this device was signed out from another one

"Revoke" and "Sign out everywhere else" both cost the device its Stripe keys.
`DeletedAccounts` (`app/lib/state/deleted_accounts.dart`) removes them, for the
open account and for every other one the device knows or holds a key of. Two
things count, and both are the server's word about this very device: its own
entry with `revoked: true`, read from the server and not from the cache, or
`signedOut: true` from the `accountExists` callable, which reads the same entry
for a device whose session is dead. A refused read, an ended session, a missing
entry and the watermark prove nothing: the device that signs out the others also
has a dead session for a moment. They are a reason to ask, at once and three
more times within the next minute, then with every heartbeat.

The keys go first, and nothing else of the account. Then the app asks the server
with the session it has: may this device stay? `readmitDevice` says yes when the
artist has signed in on it with Google or Apple since, and lifts the flag. Then
only the keys are gone: the session, a running set and the profiles stay, the
artist sees no message, and the notifications come back if they were on. So one
new sign-in is enough, and it does not matter whether the app hears of the flag
before or after it. No session, a key that could not be removed, a no, an error
or 10 seconds without an answer all mean that the device leaves.

It leaves in this order. The running set gets 20 seconds to be saved, because the
server may refuse that or never answer. Then the session ends, the data of the
account goes, the account leaves the switcher, and the pages above the first one
close. The message about it appears only when the account was the open one. When
the key storage is locked, the removal is finished at the next start. Until then
the app does not use the key, and only a new key that was saved cancels the
removal.

A sign-out is about one session. When the artist signs in again while it is under
way, also in another tab of the browser, the new session and what it has saved
stay, and the app asks the server again, for that session. A second word of the
server during a sign-out is handled after it. On a venue's tablet the account goes
in every case. A sign-in keeps an old session that the server still accepts, so
after "Revoke" on a device that has not heard of it yet, a sign-in there ends with
that session, and the next one works.

A code from "Add device" lifts the flag, too, so a device with a key asks before it
uses one. It waits for a question or a sign-out that is under way, whose end
must not meet the new session. Without an answer it does not use the code. The
page that takes the code (`CodeEntryRoute`) stays open while the pages beneath
it close.

### When the account was deleted on another device

`DeletedAccounts` (`app/lib/state/deleted_accounts.dart`) leaves such an account,
ends its set and removes its Stripe keys. It covers every account the device
knows or holds a key of, also one that is not open or whose session has ended.
A removed key cannot be brought back, so only one thing counts: the server's
clear `exists: false` from the `accountExists` callable. No network, a refused
read, an ended session and a missing function are at most a reason to ask again.
It asks at the start, on resume, with the heartbeat (once an hour for an account
that is there), and at once when the server no longer has this device's entry.
On the server side see "Deleting an account" in `firebase/functions/README.md`.

The Firebase project does not let a user delete their own sign-in. The server is
the only place that does. Sign-in with email and password is switched off in the
project and stays off.

A **profile** that was deleted elsewhere takes its key with it, too. There the
proof is a read of the profiles from the server, followed by a write that the
server takes. It takes none while the whole account is being deleted.

An upload that was cut off can leave one profile, and its one key, with two
accounts or with the profile that has no account. The key then stays for the
other one, under the name it is looked for there. When the account was the open
one, the pages above the first one close, and a key that is being saved at that
moment is not kept.

The account and the profile without an account each keep their own copy of the
key until one of them goes, by a sign-out or by the end of the upload. Then the
newer key stays. For that the keychain has a note beside the keys that says what
the artist did last and nothing of the key (`LastKeyChange` in
`secure_store.dart`). A removal in the profile without an account never counts
for the account's copy: that one stays there, and does not come back to the
profile after a sign-out. Without a note, the copy of the place that stays is
kept.

Both copies use the same live.tips page and the same links at Stripe. The
account can change them from another device, so the profile without an account
reads the page before it changes it, and touches only links of its own there
(`shared_tip_page.dart`). Where one of these leaves the page, the link that the
account is known to have takes its place, unless Stripe says that it is off. It
needs no more than the read access that `claimJar` gives.

Prices on the page are numbers in its currency, and the two copies can have
different ones. So one rule covers every change of the page's currency, by either
copy on this device: all songs come off first, then the link and the currency
change, and then only songs whose price and card link are in the new currency
return. A lost message can leave songs missing, but never a wrong price. The
account on another device does not know of the copy without an account, so its
messages do not follow the rule.

## Push notifications (signed-in accounts, opt-in)

Push exists for one case: a tip or song request that lands **while no set is
running** — the artist isn't watching the stage, so tell them. A tip that arrives
during a live set pushes nothing.

- **Chokepoint.** `recordTipNotification` (`notifications.ts`) is called from both
  money paths (`tip.ts`, `stripe-webhook.ts`) and fires **only when the routed tip
  is not live**. It appends `users/{uid}/notifications/{tipId}` — a
  server-written-only bell feed capped at 100 entries, holding kind, band, amount,
  currency, and the fan's name / song title if present.
- **Fan-out.** An `onDocumentCreated` trigger reads the account's device rows,
  localizes the message per device (`push-strings.ts`, 20 languages, keyed on the
  device's stored `locale`), and sends via **Firebase Cloud Messaging**. Dead
  tokens (`registration-token-not-registered`) are pruned from the device doc on
  send.
- **Tokens** live on `users/{uid}/devices/{deviceId}.fcmToken` (+ `fcmTokenAtMs`,
  `locale`), written only after the user enables notifications on that device and
  the OS grants permission. Sign-out, revocation, and toggling off all delete the
  field. `pushEnabled` beside it is the artist's choice; a sign-out remembers it
  for the next sign-in (see "Devices"). A no-account device never registers one. The app offers a
  guest account no switch, and both senders (`sendTipPush`, `sendTestPush`) ask Firebase Auth for Apple
  or Google before they send, so a guest never gets a push.
- **Web** registers `firebase-messaging-sw.js` at the **origin root** (the FCM SDK
  ignores the `/app/` base href), which `pages.yml` copies to `_site/`. The SW
  pulls the Firebase messaging SDK from `gstatic.com` on first use. iOS/macOS/
  Android native blocks are wired but inert until the APNs auth key is uploaded.
- **Read state** is a watermark in `users/{uid}/settings/notifications`
  (`markAllRead(newestSeenMs:)` — the newest entry *shown*, not device-now, or the
  badge never clears); per-type opt-out flags live there too (absent = send).

## The stage (live-screen visualization)

The live screen renders through one seam — `JarStageView` — with three
user-selectable styles (`AppSettings.stage`, settings → "Stage look"):

- **classic** — the original numbers-first screen (native, works everywhere;
  also the terminal fallback).
- **jar2d / jar3d** — a glass vessel that fills toward its own CAPACITY (a
  money amount: the vessel's rating, a per-venue override, or the goal
  itself under the Auto vessel) and, when full, retires onto a growing
  trophy pyramid on a wooden riser while a fresh vessel takes its place.
  Coin jars spread their capacity across the interior plus an overflow
  mound around the glass; the beer glass (a real Blender-modeled pint baked
  into the bundle) fills with lager or stout — shader-clipped liquid, foam
  head, rising bubbles. Both are renderers inside ONE embedded JS "stage
  library" (`/renderer` at the repo root, built into `app/assets/stage/` —
  see `renderer/README.md`), hosted in a `webview_flutter` WebView and
  driven exclusively over a JSON bridge (`renderer/PROTOCOL.md`, v2).
  jar3d is three.js, with the vessels and scenes of `JarVessel` and
  `JarScene`; jar2d is a lightweight Canvas twin for weak tablets (coin jars
  only).

A save of the settings or of the band sends only the fields that the artist
changed (`FirestoreRepository.saveSettings`, `BandSettings.changesFrom`). Without
internet it arrives late, and the rest may have been changed on another device
since. The first save sends what differs from the usual settings. A list, such as
the songs, is one field.

The stage choices live in two documents. `users/{uid}/settings/app` is read by
every app version, and older ones replace it as a whole, so it holds only names
that all of them know. A newer scene or vessel is written there as its `standIn`, and its
real name goes into `settings/stageLook` (`StageLook`) together with that
stand-in. The real name counts only while the stand-in is still in `app`: when
an older app picks something else, that pick wins. A vessel and its stand-in
hold the same amount, so all devices count the same. One listener reads both
documents, and nothing is written before both are known. A new name picked
before that waits on the device (`HeldSettings`), also over a restart. Every
settings change is a function applied to the newest settings, because the ones on
the screen can be old, above all during a set.

During a set the look follows the other devices at once: scene, vessel with its
amount, drink, colours, gold coins and banknotes. Style, quality and sounds wait
for the end of the set, because a weak tablet or a silent phone must not change
in the middle of a song. The device that picks a vessel may not be in the set, so
every device in it answers a new vessel with its size (`matchVessel`). The size
goes the way of every change of a running set (`_write`) and is worked out only
when it is sent: from the vessel the device shows then, and from its own goal if
that is still to be sent, otherwise from the one in `live/current`. So a device
that was away sends no old size, and it writes nothing to another set or to one
that has ended. A size that comes from another device is never answered. The
width of the QR panel belongs to the device (`rail_width_v1`). The one in `settings/app` stays for older apps and is
where a new device starts.

Money truth never leaves Dart. The GOAL is informational — it drives the
HUD progress line and the host-commanded `celebrate` moment, never the
fill. `LiveSession` banks rollovers **eagerly** against `capacityMinor`
(`bankedMinor`/`bankedJars`: every full capacity in the current vessel
retires immediately and persists; capacity is seeded from stage settings at
go-live and syncs across devices like the goal), and each tip is attributed
at receipt (`JarTipAttribution`: capacity-relative fill delta, absolute
fill after, rollovers, plus a goal-relative delta for HUD "big tip"
treatments) — the renderer only choreographs what it is told, so a WebView
crash can never lose or invent a cent. A vessel's size is a number of
euros, and `likeEuros` turns it into the set's currency with the usual small tip
as the measure: a beer mug holds 100 euros, 40,000 forint or 10,000 yen. A
running set keeps the size it has until the vessel, its amount or the goal under
"Auto" changes, so a set that an older app started is not counted anew. A device that joins or resumes a set
compares the size in the account (`isOlderSize`), not its own copy, which can be
out of date. It does so once the server has confirmed the settings (`whenSettingsConfirmed`).

All devices of a set show the same number of full vessels. `live/current` holds the
size and what was full when the vessel became that size (`VesselCount`: `bankedMinor`,
`bankedJars`, and in `bankedSizeMinor` the size they belong to). Every device counts
on from there, so neither a missed size nor the order of the tips matters. Whoever
changes the size writes them in the same transaction, after reading the set's tips
from the server: a device that was away would otherwise count too few. While it cannot
read them, its size and goal wait, and everything else goes out. The stage where a
vessel is picked counts it at once, so it can have full ones of a size that was never
sent. The transaction then keeps the higher of the two counts, the account's or that
stage's. An older app changes the size alone. Then
`bankedSizeMinor` does not fit any more, and the first new device writes what was full.

All HUD text (session total, goal
progress, trophy line) is native Flutter on top of the WebView.

Runtime resilience lives in `stage_resolver.dart` + `web_stage.dart`: a
handshake (`hello → init → ready`) with an 8-second deadline, a perf heartbeat
watchdog, one silent reload, then graceful fallback jar3d → jar2d → classic —
the persisted preference is never mutated by a fallback. The watchdog counts only
the time the app runs, so a sleeping device does not look like a silent stage. The
reload is available again after the app was away or the device slept, and after the
stage has run for five minutes.

The web app keeps the stage's files itself (`stage_files.dart`), because a browser forgets
them after minutes and a set may start without internet. Once Home is on the screen it loads
`stage.js` and the files of the chosen scene and vessel, and it follows a change
of the look. The copies live in memory until the app is closed. Each one is checked against
its version in `stage_version.g.dart`, so a stage of another build is never kept. The
small page around them is part of the app (`kStagePage`): Cloudflare writes scripts of its
own into every page of live.tips, so the server's page never matches a version. The stage
opens from the copies when they are there. When a set started before they were, the classic
stage shows, and the jar comes back without a message as soon as the files are here. A
device that has the files and still cannot show the jar keeps the classic stage.

## Stage lock — honest threat model

The lock blocks *casual* interference: a full-screen tap-swallowing overlay
that only yields to Face ID / Touch ID / device passcode (`local_auth`,
`biometricOnly: false`) or the in-app PIN fallback. It cannot block the OS
home gesture — no app can. For a sealed kiosk, pair it with **iOS Guided
Access** or **Android app pinning**; the README and in-app copy say the same
thing. The screen stays awake while the stage is open, via `wakelock_plus`
(`core/screen_awake.dart`). In the web app the package needs a file from the server. Home
loads it, so that a set can start without internet, and it is asked for until it is here. A
browser lets the screen go when the artist leaves the tab, so the stage asks again when it is
back. Safari allows the first request only for seconds after a tap, and a start may wait longer
for the account. So "Go live" and the other buttons that open the stage ask at the tap itself
(`ScreenAwake.during`). After a refusal the app asks again at the next tap, also at one on the
3D stage.

## Security posture

- Restricted key, least privilege (6 permissions, three of them read-only; a signed-in
  artist who is not a guest adds a seventh, Webhook Endpoints, Event Destinations: Write),
  verified per-permission at connect time with clear errors. Nothing the key can do moves money: no
  refunds, no balance, no payouts. It can read payment records, payer details included.
- `sk_live_…` keys are refused outright; test keys get a loud banner.
- No analytics SDK, no ad tech, no crash reporter in the app. The website and the page
  hosting the web app carry Cloudflare Web Analytics (cookie-free, injected at the edge).
  In Stripe-only mode on the local
  profile the app calls `api.stripe.com` and Stripe's own checkout page, fetches public
  exchange rates, and loads the Firebase SDK (on the web, from `gstatic.com`); connected mode adds the relay, and a signed-in account
  adds Firebase Auth + Firestore, the Stripe webhook (with its signing secret under Cloud
  KMS), and — if turned on — Firebase Cloud Messaging for push (see below).
- Signing in moves data off the device on purpose: an account's bands, settings and tip history
  (fan names and messages included) live in Firestore under its own uid, readable by no other
  user, though the operator has technical access. The **Stripe key does not move**: it stays on
  the artist's devices. `stripeConnections/*`, denied to every client, holds the KMS-sealed
  signing secrets, and the keys of artists who connected in an earlier version and have not
  moved. Only the server functions can open them. A Stripe-only local profile stores all of it
  on the device.
- Pinned `Stripe-Version: 2024-06-20` so parsing is stable regardless of the
  account's default API version.

## Optional relay (`firebase/`, tip.live.tips)

Revolut and MobilePay Box have no API to confirm a payment, so tips through
them cannot be verified — but artists still want to accept them. The relay is
the smallest server that makes this possible: Cloud Functions (2nd gen, Node
20, `europe-west1`) over Firestore, with the fan page on Firebase Hosting.

- **One `jars/{jarId}` document** holds ~1 KB of plain text: artist name,
  message, currency, and validated payment *atoms* (a Stripe payment-link code,
  a Revolut username, a MobilePay box UUID — never free-form URLs). The
  device's secret lives beside it as a SHA-256 hash under `private/auth`,
  never the secret itself, and is compared in constant time.
- The QR points to `tip.live.tips/t/<jarId>` — a page rendered by the `tip`
  function (a Hosting rewrite of `/t/**`) offering the enabled methods.
  Revolut/MobilePay show a Turnstile-gated form (amount, name, message).
  Submitting writes the tip to the jar and redirects the fan to the payment
  deep link. Fans never touch Firestore from the browser.
- **Delivery is deletion — for a no-account jar.** A tip on an unrouted jar is
  written to `jars/{jarId}/pendingTips/{id}` and the artist's device listens to
  that collection; showing a tip means deleting its document, and that delete is
  the only acknowledgement there is. The device emits the tip *before* it deletes,
  so a crash in between redelivers rather than loses — the app dedupes by document
  id. The queue is bounded (`MAX_PENDING`) and swept after `PENDING_TTL_MS` = 1 h
  whether or not anyone came back for it. For a no-account jar this queue is the
  *only* place fan-written text is stored server-side, and nothing in it is a tip history: it is
  a delivery buffer that empties itself, into the account when the jar moves into one. **A cloud jar skips the queue entirely** — the server
  writes the tip straight into the account's own kept history (see [Signing in changes the
  ingestion path, not where the key
  lives](#signing-in-changes-the-ingestion-path-not-where-the-key-lives)), which is fan-written
  text at rest for up to 24 months, under the artist's uid.
- Jar lifecycle runs through six callables — `createJar`, `claimJar`,
  `updateJarProfile`, `rotateJarSecret`, `jarSeen`, `deleteJar`. The secret
  remains the root credential; `claimJar` exchanges it for read access by
  adding the caller's uid to the jar's `readerUids`, which is what the Firestore
  rules check. `rotateJarSecret` empties that list, so every other device must
  re-claim with the new secret or stay out.
- **Every caller is signed in, and most of them are nobody.** The callables and
  the rules need a uid, but a local-profile artist has no account — so the app
  signs in anonymously purely as a *transport credential*
  (`RelayAuth.ensureRelayUid`). That uid never enters the accounts directory,
  the switcher, or the cloud repository: it exists to be authorized and nothing
  else. A jar's `ownerUid` is always an account: Apple, Google or guest. The accounts
  directory tells a guest's uid from the transport one (`RelayAuth.ownsJars`).
- The app treats relayed tips as **unverified**: they count toward the session
  with a visible badge, never get the "big tipper" treatment, and History
  labels them as reported-not-confirmed.
- Lifecycle: the device calls `jarSeen` at most once a day; a scheduled sweep
  deletes everything 90 days after the last activity (`EXPIRE_DAYS`), and an
  expired jar is treated as gone the moment it lapses, before the sweep reaches
  it. Deleting or regenerating the link wipes it immediately.
- Abuse controls: strict validation and length caps on every field, per-IP
  (salted-hash) and per-uid quotas, duplicate suppression, and Turnstile on the
  tip form. The Firestore rules are default-deny: no client writes a jar, ever;
  the artist's devices may only read and delete their own pending tips.
- The live session keeps two independent channels: the unchanged Stripe poller
  and the Firestore listener. Relay failures degrade to Stripe-only with a
  status pill; they never block a session. Returning to the foreground
  re-attaches the listener at once (`FirestoreTipChannel.reconnectNow`) rather
  than waiting out a backoff on a stream the OS has not yet admitted is dead.
- Health is a contract: a jar that is gone (`not-found`) or a secret that no
  longer works (`unauthenticated` / `permission-denied`, from the claim or from
  the listener) is **terminal** — no retry can fix it and the artist is sent to
  re-link. Everything else, including an unreachable backend, is transient and
  retried with backoff.

## Testing

- Unit: money formatting/parsing (incl. zero-decimal currencies), checkout
  session parsing (custom fields, fallbacks), session accounting (dedupe,
  progress, JSON round-trip), poller cursor semantics (`ending_before`
  advancement, resume cursor, filtering) against a fake `StripeRequests`.
- Widget: boot → demo mode → home smoke test.
- Integration (`flutter drive`): full demo session on a simulator — start,
  tips arrive, stop, summary — with screenshots.

## Platform notes

- **Android:** `MainActivity` extends `FlutterFragmentActivity` (required by
  `local_auth`), `INTERNET` + `USE_BIOMETRIC` permissions.
- **iOS:** `NSFaceIDUsageDescription` for the stage lock.
- **macOS:** `com.apple.security.network.client` entitlement in debug and
  release.
- `scripts/run.sh iphone|ipad|mac|android` launches the debug build on the
  most recently used simulator/emulator of that type.
- `scripts/sim.sh iphone|ipad` boots a bare simulator with no app installed —
  one dedicated, long-lived device per kind ("LiveTips iPhone"/"LiveTips iPad")
  so its Safari state survives between runs. For testing production from a real
  iOS Safari; add `--url`, `--restart` or `--reset`.

<!-- throwaway check -->
