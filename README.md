# live.tips

**An open-source live tip jar for performers.** Cash is gone — the applause isn't.

Musicians, buskers, and street artists put one QR code on stage. Fans scan it, pick an
amount, leave a name and a message. With Stripe — the recommended default — tips land
**directly in the artist's own Stripe account**, with no platform, no middleman, and no
extra cut. With **no account** (the default) and only Stripe, no live.tips server sees the
key or the tips. **Signing in** sends the tips through a server so they can reach a second
device, while the Stripe key stays on the artist's own devices
(see [Accounts](#accounts-optional)). Either way live.tips never touches the
money. The artist's tablet or phone shows every tip live, with a goal progress bar, the
latest message, and confetti.

Artists can optionally also accept **Revolut** and **MobilePay Box** tips. Those two
have no API to confirm a payment, so they route through a tiny open-source relay
([`firebase/`](firebase/), `tip.live.tips`) that forwards tip notifications to the
artist's device and **never touches money**. For a tip page with no account it keeps no
tip history. MobilePay Box and personal Revolut and Monzo accounts are for private use, not
business: an artist who performs for income uses a business product, or takes MobilePay
through Stripe. Tips from these
methods are shown as *unverified* because live.tips cannot confirm they were actually
paid. A Stripe-only setup **with no account** sends no key and no tip to a live.tips server —
see [Connected mode](#connected-mode-revolut--mobilepay) below.

An **account is optional too.** The default is still a device-local profile, and it
still keeps the key and the history on the device. Signing in buys one thing: the same bands,
settings and history on a second device, and a live session several devices can watch
at once — see [Accounts](#accounts-optional) below.

## How it works

- The artist creates a **restricted API key** in their own Stripe dashboard
  and pastes it into the app. It takes two minutes: the app opens Stripe's form already
  filled in ([guide](docs/onboarding/create-restricted-key.md)). The key is stored in the
  device keychain (in the browser version, in that browser's own storage) and the app uses
  it only to talk to `api.stripe.com`, with or without an account.
- The app creates a **Product + pay-what-you-want Price + Payment Link** in the
  artist's account. The Payment Link URL becomes their QR code — print it, tape it to
  the guitar case, put it on the merch table.
- During a **live session**, tips show in real time against tonight's goal, which can be
  edited mid-set. **With no account**, the app polls Stripe's
  [`/v1/events`](https://docs.stripe.com/api/events) endpoint directly from the device —
  a tablet on a stage has no public HTTPS endpoint to receive a webhook, so this polls a
  documented endpoint instead. **Once the artist signs in with Apple or Google**, the app also registers a
  webhook in the artist's Stripe account. Stripe then reports tips to our server, which
  holds the webhook's signing secret and not the key, so tips reach every signed-in
  device and arrive between sets too. A guest account has no webhook and polls. See
  [architecture notes](docs/architecture.md).
- **Stage lock** blocks the screen from casual tampering while the device sits on
  stage; unlocking uses Face ID / Touch ID / device passcode, with an in-app PIN as
  fallback.
- Refunds, payouts, and disputes stay where they belong: in the artist's own Stripe
  dashboard.

These are **tips for a performance, not charitable donations** — Stripe treats those
as two different businesses, and only one of them is you. Artists should describe
their Stripe account as live performance, not fundraising: see
[tips, not donations](docs/onboarding/tips-not-donations.md).

## Connected mode (Revolut & MobilePay)

Stripe is the default and needs no server. Artists who also want to accept **Revolut**
or **MobilePay Box** tips can opt in during onboarding. Because those services offer no
way to confirm a payment, this mode uses a minimal relay ([`firebase/`](firebase/):
Cloud Functions + Firestore, with the fan page at `tip.live.tips`):

- The QR code points to a small hosted page (`tip.live.tips/t/<id>`) that offers every
  method the artist enabled. Card / Apple Pay / Google Pay still go straight to the
  artist's Stripe link; Revolut and MobilePay open a short form (amount, name, message).
- Submitting the form queues the tip for the artist's device and redirects the fan to
  the Revolut/MobilePay deep link. The artist's app listens for it and **deletes it as
  it shows it** — that delete is the delivery receipt. For a page with no account the
  relay keeps **no tip history**, and the artist's profile (name, message, payment handles,
  all plain text) self-deletes after 90 days of inactivity.
- A device that is away — phone locked, artist checking their MobilePay app, walked
  out of signal — would otherwise miss the tip entirely, since the fan has already
  paid by then. So an undelivered tip waits in its jar for **up to one hour**, is
  handed over the moment the artist's screen comes back, and is deleted unseen if it
  never does. For a page with no account, that is the relay's only storage of fan-written
  text. A page that belongs to an account skips the queue: its tips are written into that
  account's history. When a page moves into an account, the tips that still wait move there,
  too, once the artist has accepted the terms that say so.
- Revolut/MobilePay tips are shown as **unverified**: they appear the moment a fan
  submits the form, whether or not the payment completes. The artist reconciles against
  their own Revolut/MobilePay app.
- If the relay is unreachable, the app falls back to Stripe-only automatically. Without
  an account the tip history is kept on the device; with one it is stored on the server.
  Stripe is recommended because it is the only method with a real payment record.

## Accounts (optional)

The app boots into a **local profile** — no sign-in, and with only Stripe no key and no tip
reaches a live.tips server.
An artist who wants a second device can sign in with **Apple**, **Google**, or as a
**guest** (an anonymous account: it syncs, but nothing recovers it if the device is
lost). An account owns the artist's **bands** — the per-gig profiles, each with its own
Stripe key, tip jar and QR code.

- **What syncs:** bands, settings, and tip + session history. The relay jar secret is
  kept under the account (hashed) so any device can serve the tip page.
- **What does not sync: the Stripe restricted key.** It stays on the devices the artist
  put it on. To use it on another device, the artist pastes it there or moves it by
  scanning a code: it travels end-to-end encrypted, for minutes, and the server cannot
  open it. A device without the key still runs sets and shows tips. A venue device never
  gets a key.
- **What the server keeps instead:** the webhook's signing secret, envelope-encrypted (a
  per-secret AES-256 key wrapped by Cloud KMS) in a `stripeConnections/*` doc no client
  can read, with the ids of the tip links that make a payment a tip. The signing secret
  proves that a report comes from Stripe. It opens nothing in the Stripe account.
- **Keys from earlier versions.** Earlier versions moved a signed-in artist's key to the
  server. Such a key stays there, encrypted the same way and used only to reach that
  artist's Stripe account, until the artist connects a new key or the time for that ends.
  Then it is deleted. The server takes no new key: an app that was not updated asks the
  artist to update it.
- **One live session per account**, enforced by a single Firestore doc rather than by
  policy. Every device joins from a "Live session running in <band>" banner and follows
  the same tip feed — fed by the server webhook, and by the
  device running the set if it holds the key.
- **Devices** are listed in Settings → Security: revoke one, or sign out everywhere
  else. A new device is added by scanning a QR — and the signed-in device has to
  confirm the request before anything is issued.
- **Push notifications** are available to signed-in accounts, per device and off until
  turned on: a tip or song request that lands while no set is running is delivered via
  Firebase Cloud Messaging. Guests and no-account devices get none.
- **The trade-off, stated plainly:** a signed-in account's tips (names and messages
  included) are stored in Firestore under the artist's own uid. No other
  account can read them; the operator technically can. They are kept as long as the band,
  except that fan names and messages are removed after 24 months. The local profile stores
  them only on the device. With an Apple or Google account, Stripe's webhook also reports the artist's other payments; the
  server reads them to tell them apart and stores nothing of them. Card-reader payments all
  count as tips. Syncing is opt-in for exactly that reason.

See [architecture notes](docs/architecture.md) for how any of this holds together.

## Repository layout

| Path | What it is |
| --- | --- |
| [`app/`](app/) | Flutter app (iPhone, iPad, Android phone/tablet, macOS, web; Windows/Linux scaffolded) |
| [`firebase/`](firebase/) | Cloud Functions + Firestore relay for optional Revolut/MobilePay tips, and the fan page (`tip.live.tips`) |
| [`docs/`](docs/) | Onboarding guide, architecture notes |
| [`docs/stripe-app-plan.md`](docs/stripe-app-plan.md) | Plan for the phase-2 Stripe App Marketplace companion |
| [`stripe-app/`](stripe-app/) | The future Stripe Apps (marketplace) companion — not started |

## Quick start (development)

```bash
cd app
flutter pub get
flutter run            # pick a device; try "Try the demo" — no Stripe account needed
flutter test           # unit + widget tests
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/demo_flow_test.dart   # e2e demo flow with screenshots
```

The iPhone, iPad and Mac apps need Xcode and [CocoaPods](https://cocoapods.org/) to build.
Install CocoaPods once with Homebrew: `brew install cocoapods`. `pod --version` shows that it
is there. A copy that runs on the old Ruby of macOS rewrites `app/ios/Podfile.lock`.

The **demo mode** on the welcome screen simulates a live session with generated
tips — useful for UI work and for trying the app before connecting Stripe.

## Security model

- **Bring your own key, keep your own key.** The restricted key stays on the artist's
  devices (keychain/keystore; in the browser version, that browser's own storage, which is
  weaker) and is used only against `api.stripe.com` over TLS. The server cannot read it.
  It still holds keys that signed-in artists connected in earlier versions, sealed under
  Cloud KMS, until they are replaced or deleted (see [Accounts](#accounts-optional)).
- **Least privilege.** The key needs only: Checkout Sessions *Read*, Events *Read*,
  Charges and Refunds *Read* (to see in-person taps), Payment Links *Write*, Products
  *Write*, Prices *Write*. For a signed-in artist who is not a guest, also Webhook
  Endpoints, Event Destinations *Write*, so the app can register the webhook. It can read
  every payment record in the account, payer details included. It cannot move money, issue
  refunds, or see balances or payouts.
- **Live secret keys are refused.** The app rejects `sk_live_…` keys outright and
  says which key to paste instead.
- **Test mode is loud.** Sandbox/test keys get a permanent orange banner.
- Stage lock is honest about its limits: it stops casual taps, not theft. For a
  sealed kiosk, combine it with iOS Guided Access or Android app pinning
  (see [architecture notes](docs/architecture.md)).

## Status

MVP under active development. Roadmap highlights:

- [ ] Stripe App Marketplace companion for one-click onboarding ([plan](docs/stripe-app-plan.md))
- [ ] Create-key deep link with pre-selected permissions
- [ ] Windows build
- [ ] Optional sounds / external display mode for the live screen

## Legal

The hosted service is covered by the [Terms of Use](https://live.tips/terms/), the
[Privacy Policy](https://live.tips/privacy/) and the
[Data Processing Agreement](https://live.tips/dpa/).

live.tips is an independent project. It is not affiliated with or endorsed by Stripe,
Revolut, Vipps MobilePay, Monzo, Apple or Google.

## License

[MIT](LICENSE)
