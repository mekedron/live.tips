---
title: Privacy Policy
description: live.tips sets no cookies of its own, has no ads and no cross-site tracking, only basic cookie-free visit statistics, and works with no account at all. If you choose to sign in, here is exactly what gets stored, where, by whom, and for how long.
updated: 2026-12-30
updated_label: Last updated 30 December 2026
---

live.tips is an open-source tip jar for performers. It is run by **Nikita Rabykin**, an
individual developer in Finland, not a company. If anything below matters to you, write to
**[contact@live.tips](mailto:contact@live.tips)** — that address reaches a person.

This policy is honest about the parts that are boring. We would rather say "we keep your
name for as long as you keep the band" than claim we keep nothing and be wrong.

## The short version

- **An account is optional.** The app works with no account at all, and that is still the
  default. If you want your bands and your history on a second device, you can sign in —
  and then some of it is stored on a server, and more of it than before. Which is which is
  set out below.
- **We set no cookies.** Cloudflare, which protects the site, may set a strictly necessary
  security cookie. Stripe's own payment pages use Stripe's cookies.
- **Basic visit statistics, and nothing more.** We use Cloudflare Web Analytics to see
  roughly how many people visit. It sets no cookies and does not follow you to other
  sites. There are no ads.
- **If you sign in, we can see your email address.** With Sign in with Apple you can hide
  it. We use it only to write to you about the service itself, never for marketing.
- **We never touch your money.** Tips go straight from the fan to the artist's own
  Stripe, Revolut, MobilePay or Monzo account. There is no live.tips balance, ever.
- **With no account and only Stripe, your key and your tips never reach a live.tips server.**
  If you sign in, your tips pass through us, so we can put them on your other devices. That is
  the honest cost of signing in, and it is set out in full below.
- **A Stripe key you connect in the current app stays on your devices,** signed in or not. Our
  server cannot read it. Keys that signed-in artists connected in an earlier version are
  still on our server, encrypted, until the artist moves or we delete them. See *Stripe keys we
  still hold*.
- **Push notifications are new, optional, and only for signed-in accounts.** Nothing is
  pushed to a device that never turned them on, and a no-account device is never sent one
  at all.
- The servers we run are on Google's Firebase. They exist if an artist switches on
  Revolut, MobilePay or Monzo — or if they sign in. Sign-in itself (Firebase Authentication)
  is processed in the **United States**.

## Who is responsible for what

- **We are the controller** (the one who decides why and how data is used) for accounts and
  devices, for security and anti-abuse, for visit statistics, and for emails about the service.
- **The artist is the controller for their fans' tips**: the names, messages, amounts and song
  requests. The same goes for the other payments that Stripe reports to us from the artist's
  account. We handle both for the artist, as their processor, under our
  [Data Processing Agreement](/dpa/). If you are a fan, or paid the artist for something else, the
  artist is the one who answers for your data. You can contact the artist or us; we pass on what
  concerns the artist and help them answer.

## This website

The site is static and hosted on **GitHub Pages**. As the host, GitHub receives the IP
address and browser user-agent of everyone who loads a page — this is ordinary web
server logging, it happens before any of our code runs, and we cannot switch it off.
GitHub processes it under its own
[privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement).
We do not read those logs and GitHub does not show them to us.

The site is delivered through **Cloudflare**, which therefore also sees the IP address and
browser user-agent of every request, and filters out malicious traffic. To tell people from
bots, Cloudflare may run a small check in your browser and set a **strictly necessary security
cookie** (such as `cf_clearance` or `__cf_bm`). We cannot read anything about you from it.

Beyond Cloudflare's own scripts for security and speed, these pages load **one thing from
anyone else**: the small Cloudflare Web Analytics script described below. Fonts, icons and images are served from
live.tips itself. There is no Google Analytics, no tag manager, no advertising pixel, no
embedded widget.

### Visit statistics

We use **Cloudflare Web Analytics** because we want to know whether anyone uses this
project at all. It runs on this website and in the **browser version** of the app, which
is served from the same address. It tells us, in totals: how many visits there were, which
pages were opened, which site a visit came from, the country, the type of browser, system
and device, and how fast the pages loaded. The tip pages that fans open at
`tip.live.tips` do not carry it.

It sets no cookies, stores nothing in your browser, and does not track you across other
websites. We do not connect these statistics to your account, and they never include your
tips, your Stripe key or anything you type. If you would rather not be counted, a content
blocker that blocks `cloudflareinsights.com` stops it, and everything keeps working.

These website pages store **two values in your browser's `localStorage`**, both set by you, both
readable only from this address, and neither ever sent anywhere (the browser version of the app
stores more; see *Mode one*):

| Key | What it remembers |
| --- | --- |
| `lt-landing-theme` | whether you chose light, dark or automatic colours |
| `lt-langbar-dismissed` | that you closed the "also available in your language" banner |

Clearing your browser storage deletes them. They are not cookies, they are not shared,
and they identify nobody.

## The app has two modes, and the difference is the whole story

Everything below turns on one question: **have you signed in?**

### Mode one — no account. Still the default, still unchanged.

The app runs **on the artist's own device**, and everything it knows lives there:

- The **Stripe restricted key** is stored in the device keychain (iOS/macOS Keychain,
  Android Keystore) and is only ever sent to `api.stripe.com`. **In the browser version there is
  no keychain:** the key is kept in that browser's own storage, which is weaker protection. Use
  the browser version only on a device you trust, and prefer an installed app where you can.
- **Tip history, session history, the goal, the song-request list, and app settings** are
  stored in local device storage. This includes the names and messages that fans attach to
  their tips.
- **Remove your profiles in the app before you uninstall it.** On Apple devices the key can
  stay in the keychain after an uninstall, and on Android your own Google backup may include
  the app's data. You can also revoke the key in Stripe at any time. There is no cloud backup
  on our side.

**With Stripe only, we never receive any of this.** If you switch on Revolut, MobilePay or Monzo,
a tip page is created on our server, see *The relay*. The app itself ships with no analytics SDK, no crash
reporter and no advertising code — none, not disabled ones. The one addition is in the
**browser version**, where the page that loads the app carries the visit statistics
described under *This website*. (Push notifications exist, but they are
a signed-in feature and off until you turn them on — see *Mode two*. A no-account device
is never sent one.)

Three clarifications, so that this stays exactly true:

- The app fetches **currency exchange rates** once a day from public rate APIs
  (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`). These are plain
  requests for a public list of rates. They carry no information about you, the artist
  or any tip — but, like any web request, they do reveal your IP address to those
  services.
- If you use the **browser version** of the app, your browser downloads it from our
  static host, and the visit statistics apply (see *This website* above).
- The app includes Google's **Firebase** software, which starts with the app even if you never
  sign in. The browser version loads that software, and the engine that draws the app, from
  Google's servers (`gstatic.com`), so Google sees your IP address. It is given no tips and no
  Stripe key.

### Mode two — you signed in. Then some data leaves the device, on purpose.

Signing in is a deliberate act. Nothing signs you in for you, and nothing about the app
stops working if you never do. You sign in because you want a second device: the phone in
your pocket and the tablet on stage showing the same night, the same bands, the same
history.

That only works if a server holds them. **So it does, and that is the honest cost of the
second device.**

The server is **Firebase**, which is Google. There are three ways to have an account:

- **Sign in with Apple** or **Sign in with Google** — Firebase Auth receives whatever the
  provider hands over: a user id (uid) and, usually, an email address and a name. (With
  Apple you may hide your email; Apple then gives us a relay address instead, and it hands
  over your name only the very first time you sign in.)
- **A guest account** — an anonymous account with no email and no name. It syncs and it
  can be revoked, but there is nothing to recover it with if you lose the device. It is a
  uid and nothing more. Card tips work differently for a guest, see *Your Stripe key when you
  sign in*, and a guest account gets no push notifications.

**We can see that email address and name.** They appear in our Firebase console, in the
list of accounts. We use them to run your account and, rarely, to write to you about the
service itself: a problem that affects you, an important change, or a question about
whether the service should continue. We do not send marketing or newsletters, and we do
not give the address to anyone except the companies that carry the message for us (see
*Who processes what*). If you do not want such emails, say so in a reply and we will stop.

Once you are signed in, the account gets its own private corner of Google's **Cloud
Firestore** database, at `users/<your uid>/`. The security rules grant that corner to
that uid **and to nobody else** — no other account can read it, URL-guessing included.
Inside it:

| What | Why it is there |
| --- | --- |
| Your **bands** — names, the country you get paid in, tip-jar and payment-method settings, poster wording, goals, and your **song-request list** | so a band exists on every device you sign in on |
| The **state of each band's Stripe connection** — test or live, the kind and the last four characters of the key (`rk_live_…wxyz`), when you connected, our id for the connection, Stripe's id for the webhook, and when Stripe first reached us | so every device can show whether card tips are connected |
| A **list of stored card tips** — Stripe's id of each tip, where in your history it is, and when we stored it, with no names and no messages | so a tip that is reported twice is stored once |
| **App settings**, including your notification preferences | so a device you add is already set up |
| **Session records and tip history** — including **the names and the messages fans attach to their tips**, and any **song a fan requested** | because that history is exactly what you asked to see on the other device |
| The **live session** running right now | so a second screen can join tonight's set |
| Your **devices** — the name each one gives itself ("Nikita's iPhone"), its platform and model, its interface language, whether it is a venue device, for which bands it holds a Stripe key and the last four characters of that key, whether it can scan a code, the id of the last key move to it, when it was first and last seen, and (if you turned notifications on) a **push token** | so Settings → Security can list them, so the app can tell you where your key is, so it can move the key to another device, so a notification reaches the right device in the right language, and so you can revoke one |
| A small **profile document** — the account name you chose, which provider you used, which version of the terms you accepted, in which language and when, and when the app first showed you a change to them | so the account switcher can label it, and so we can tell which terms apply to you |
| The **sign-in methods you kept** the last time you chose them in "Sign out everywhere else" — the id Google or Apple gave your account, and since when it counts | so that only these can open your account |
| A **bell feed** — a capped list of recent tips and song requests that arrived while no set was running | so you can catch up on what you missed |

Now the important part, plainly: **with no account and only Stripe, a fan's name and message
never reach our server. With an account, they are stored on Google's servers under the
artist's uid, as part of that artist's own synced history**, and — as the next
sections explain — **it is now mostly our server that writes them there.** No other account can
read them, and nothing is derived from them. As the operator we have technical access to the
database, and we use it only to run, secure and repair the service. The names and messages are
removed after **24 months**; the amounts stay as long as the band does.

Signing out puts the device back into the local mode. It does not delete the account's
data — see *Deleting things*, below.

#### Your Stripe key when you sign in

**A key you connect in the current app stays on your devices.** The app saves it on the device
where you paste it and uses it only to talk to Stripe. Our server cannot read it or use it. The key
passes through our server only if you move it to another device, and then it is encrypted and we
cannot open it. This holds with an account, as a guest and without an account.

- **In an installed app** the key is in the device keychain.
- **In a browser, a signed-in artist's key is now in that browser's own storage too.** That is
  weaker protection than a keychain: a harmful script on our page could read it. Use the browser
  version only on a device you trust, and prefer an installed app where you can.
- **Another device gets the key only if you put it there,** by pasting it or by moving it, see
  below. A device without the key still runs sets and shows your tips.
- **A venue device never gets a key.**

#### What we keep instead of the key

If you are signed in with Apple or Google, the app sets up a **webhook** in your Stripe account,
so that card tips reach all your devices. That is an address on our server to which Stripe
reports payments. For each band we keep:

- the webhook's **signing secret**. It proves that a report really comes from Stripe. It gives no
  access to your Stripe account. We store it encrypted (a per-secret AES-256 key, itself wrapped
  by Google Cloud KMS);
- the **ids** of your account, the band, the webhook and the webhook it replaced, and whether it is
  in test or live mode;
- the ids of your **tip link** and your **song-request links**, earlier ones included, with the
  song titles, so we can recognise a tip;
- a random **mark** that shows which of your bands share one Stripe account, so a card-reader
  payment is counted once;
- **when** you connected, when Stripe first reached us, and how far we have got in listing your
  older tips.

No account can read this record, not even yours. The parts your app needs are in the table above.
The record goes when you disconnect Stripe, remove the band or delete the account.

**A guest account has no webhook, and once a guest's key is only on their device, we keep no such
record for it.** Card tips arrive only while
the app is open on the device that holds the key. That device asks Stripe itself and saves the
tips in the guest's account. The same applies to a signed-in artist whose key does not allow
webhooks, until they create a new one.

#### What Stripe reports to us, also when it is not a tip

A webhook cannot be limited to tips. **Stripe reports every completed checkout and every successful
payment on your Stripe account to us,** also those that have nothing to do with live.tips. Such a
report can contain what Stripe knows about the payer, such as a name, an email address, an amount
and the last digits of a card.

Our server reads each report to tell whether it is a tip. **A tip** is a payment through one of
your live.tips links, or a payment on a card reader. Card-reader payments carry nothing that tells
a tip from a sale, so **every one of them counts as a tip**, without a name. When the app first
catches up on earlier tips, it looks back at most to two days before you created the band, so
card-reader sales from before you connected Stripe can appear as tips too. If you also sell things
with a card reader, use a separate Stripe account for that.

**Of everything else we store nothing:** no name, no amount, no copy of the report, and no log entry
with its contents.

While you connect, Stripe also reports a change to your payment link. The app makes that change to
test the connection, and the report holds nothing about a payer.

#### Moving the key to another device

You can move the key between two devices that are signed in to your account. One shows a code, the
other scans it. **The key passes through our server encrypted, and we cannot open it:** what opens
it is only in the code on the screen, and that never reaches us. While the move is open we also
hold the ids of the band and of the device that asked. The encrypted key can be fetched for five
minutes, and only from your account. The record is deleted when the other device has the key,
otherwise within about 15 minutes.

#### Stripe keys we still hold

Earlier versions of the app moved a signed-in artist's or a guest's key to our server. If
you connected Stripe that way, this applies until you move, and until 15 January 2027 at the
latest:

- **The key is still on our server,** encrypted in the same way as the signing secret. No account
  can read it back, not even yours. Our server can decrypt it.
- **We use it only to reach Stripe for you:** to create and change your tip links and song-request
  links, to read your tips, and to manage a webhook where the key allows one. Your app reaches
  Stripe through our server for this.
- **With the key we keep** the ids of your account and the band, and your tip link and song-request
  links with the song titles. If the key allowed a webhook, we also keep its id and signing secret.
- **When we read your tips, our server also comes across the other payments on your Stripe
  account.** We store nothing of them.
- **Our server takes no new keys.** An earlier version of the app can no longer connect one.
  Reload the page or update the app to connect Stripe; the new key then stays on your device.

**How it ends.** The app will ask you to create a new key in Stripe, which then stays on
your device. **The last day for this is 14 January 2027**, the same day for everyone. **As
soon as your new key is connected, we delete our copy of the old one.** Delete the old key
in Stripe as well; the app shows you which one it is.

**If you do not move in time, we delete the stored key on 15 January 2027.** Until it is
deleted, the key stays encrypted, and we use it only as described above. Fans can still pay
you, but card tips may no longer arrive in the app until you connect a new key. We keep the
band's record of tip links, without the key, so that your links are still recognised when
you come back.

#### What signing in changes

Said without euphemism: **for a signed-in account there is a live.tips server in the path
between Stripe and your history.** We still never touch the money — a card tip is
created against your Stripe account, settles into your Stripe balance, and is paid out on
your Stripe schedule. What signing in changes is the *data* path, not the *money*
path. If you never sign in, none of this applies and the app still talks straight to
`api.stripe.com` and to nobody else.

#### Adding a device by QR code

To add a device you show a QR code from a device that is already signed in. The code is
random, **single-use, and expires in two minutes**, and the new device gets nothing until
you tap *confirm* on the old one. While that handshake is open we hold the code, the name
the new device gave itself, and its platform — and the record is deleted when it expires.
A photographed QR code is useless without your confirming tap. Adding a device never gives it your
Stripe key.

## Song requests

A band can turn on **song requests**: fans then pick a song from the artist's list and,
optionally, pay to bump it up the queue. A request is just a tip that also carries **which
song** was asked for — so the same name and message a fan may attach to a tip apply here
too, and it is stored and retained exactly like any other tip (below). The public queue a
fan sees shows only **totals per song** — how much a song has drawn and where it sits — and
carries **no fan names**. With no account, the whole song-request list and its history live
only on the device.

## Push notifications

When you are signed in, the app can send you a **push notification** — but only if you turn
it on, per device, and only after your device's operating system grants permission. It
exists for one thing: a tip or a song request that lands **while you are not running a
set**, so you hear about the tip you would otherwise have missed. A tip that arrives while
your stage is live sends nothing — you are already watching it.

There is one exception. If our server still holds your Stripe key, we also send you **one**
reminder, before the last day for creating a new key that stays on your device. It goes to
each device where you turned notifications on. We note in your account when we sent it, so
that you do not get it twice. The note is deleted with your account.

- To deliver a push, Google's **Firebase Cloud Messaging (FCM)** needs a **push token** for
  the device. On Apple devices the message also passes through Apple. We store the token, and the device's interface language, on the device's
  own record under your account, and it is deleted the moment you turn notifications off,
  revoke the device, or sign out. Dead tokens are pruned automatically.
- The notification itself says what arrived — an amount, and a fan's name or song title if
  they left one. The same short list is kept in your account's **bell feed**, capped at the
  most recent hundred entries, so you can scroll back through what came in while you were
  away.
- On the web, delivering a push requires a small **service worker** at the site root and
  the Firebase messaging SDK, which your browser fetches from Google (`gstatic.com`) the
  first time. Web push is then carried by your browser's own push service (for Chrome, that
  is Google's). No push token is stored with us unless you turned notifications on.
- **A guest account and a no-account device get no pushes**, because a push needs an account
  we can deliver to and a token you chose to give.

## Where all this physically lives

Cloud Firestore, our Cloud Functions and the Cloud KMS key that protects the secrets above are
hosted in the **European Union** — the database in Google's `eur3` multi-region, the functions
and the key ring in `europe-west1`.

**Firebase Authentication runs in the United States.** If you sign in, your user id and, unless
you are a guest, your email address and name are processed there. Firebase Cloud Messaging, which
carries push notifications, may process data anywhere Google has facilities. Resend, which
carries our email, stores its data in the United States. Cloudflare and GitHub work through
servers around the world.

These transfers rely on the **EU–US Data Privacy Framework** where the company is certified, and
otherwise on the European Commission's **standard contractual clauses** in that company's data
processing terms. Write to us if you want to know where to read them.

Google acts as our
processor under the
[Firebase privacy and security terms](https://firebase.google.com/support/privacy) and
its own [privacy policy](https://policies.google.com/privacy). Like any large provider,
Google may involve infrastructure outside the EU for support and security; that is
governed by those terms, not by us. Push notifications, once handed to Firebase Cloud
Messaging and your browser or phone's push service, travel over those companies'
infrastructure to reach your device.

## Stripe

When a fan pays by card, they are on **Stripe's** checkout page, not ours. Stripe
collects and processes their payment data as an independent controller under the
[Stripe Privacy Policy](https://stripe.com/privacy). We never see card numbers.

The app treats card-reader payments taken on the same Stripe account as tips too, so those
payments, without a name, appear in the artist's history.

How your tips reach you depends on the mode:

- **With no account**, the artist's app reads their own tips from Stripe using the artist's
  own restricted key — straight from the device to `api.stripe.com`. **There is no
  live.tips server in that path.**
- **When signed in with Apple or Google**, Stripe reports payments to our server, and we save the tips in that artist's
  own Firestore history. A device that holds the key also reads tips from Stripe itself, during a
  set and to catch up on earlier ones, and sends them to our server, which stores each tip once.
  **In this mode there is a live.tips server in the path** — for the tip data, never for the
  money. A fan's name and message, if they left one, travel with the tip into that artist's
  own history and stop there. With each tip we keep Stripe's reference of the payment.
- **As a guest**, the device reads the tips straight from Stripe and saves them in the guest's own
  Firestore history.
- **While we still hold an earlier key**, the app reads tips from Stripe through our server.

## The relay — only if Revolut, MobilePay or Monzo are switched on

Stripe-only setups with no account never touch this.

Revolut, MobilePay and Monzo offer no way for an app to confirm that a payment happened,
so those tips are routed through a small open-source relay we run on **Firebase** — Cloud
Functions and Firestore in `europe-west1`, with the fan's tip page served from
**`tip.live.tips/t/<id>`**. It never touches money. To let your device manage the page, the app
creates an **anonymous user id** in Firebase Authentication, with no name and no email. Here is
everything it handles.

### What the artist stores

Creating a tip page stores the artist's **display name, their public message, their
currency, the payment handles they chose to publish** (their Stripe payment link, Revolut
username, MobilePay Box ID, Monzo username), and, if song requests are on, **their public
song list and its per-song prices**. All of it is information the artist is deliberately
publishing to fans anyway.

- **Retention: a tip page with no account behind it is deleted automatically after 90
  days of inactivity.** A tip page that belongs to a signed-in account lives as long as
  the band it belongs to.
- The artist can delete it **immediately** from the app, at any time.
- No email address, no password, no legal name, no bank details are collected here.
- The page's secret is stored **only as a hash**. We could not tell you the secret if you
  asked; we can only check one.

### What a fan sends

The tip form asks for an **amount**, and optionally a **name** and a **message** — and, for
a song request, which song. That is the whole form. No email, no phone number, no account. You
can tip without a name or a message; nothing happens if you leave them out. Both may be shown on
a screen in front of an audience, so please do not write anything sensitive about yourself or
anyone else.

Where that fan-written text goes, and for how long, depends on whether the artist is
signed in:

- **If the tip page has no account behind it**, the tip is written to a **delivery queue** —
  a single document that exists to be handed to the artist's screen. When the screen shows
  the tip, **the artist's device deletes that document.** Deletion *is* the acknowledgement.
  If the artist's screen is offline — phone locked, no signal — the tip **waits in that
  queue for about one hour**, so it is not simply lost, and goes over the moment the screen
  reconnects. If nobody reconnects, it is **deleted unseen**, swept on a schedule. For a
  no-account artist, **that queue is the only place fan-written text is stored on our server,
  and it is cleared within about 70 minutes.**
  There is one exception: if the artist moves the tip page into an account in that time, the
  waiting tips move into that account's history. There, names and messages are removed after
  24 months.
  To spot double taps we also keep a one-way
  fingerprint of a tip until the next tip arrives or the page is deleted.
- **If the tip page belongs to a signed-in account**, there is no queue. Our server writes
  the tip **straight into that artist's own history** under their uid — into tonight's
  session if a set is running, or into the band's own archive if not. There it stays **as
  long as the band does**, except that **your name and message are removed after 24 months**.
  Card tips are kept in the same history. The artist's payment provider keeps its own records.
- Your name and message are also placed into the **payment note** that opens in Revolut,
  MobilePay or Monzo — that is how the artist knows who tipped. Those companies then
  process it under their own privacy policies.
- The relay keeps **no cross-artist tip ledger**. It cannot show you, us, or anyone else a
  list of who tipped whom across artists.

### IP addresses and anti-abuse

An open form that anyone can post to needs some protection from bots, so:

- Your IP address is sent to **Cloudflare Turnstile** — an anti-bot check that runs on the
  tip page — to verify you are not a bot. Turnstile is Cloudflare's product, and it is
  used instead of a CAPTCHA that profiles you. The relay itself runs on Firebase. See the
  [Cloudflare Privacy Policy](https://www.cloudflare.com/privacypolicy/).
- Your IP is also used to **rate-limit** requests — posting a tip, creating a tip page,
  redeeming an add-a-device code. What we store for that is a **salted cryptographic hash
  of the IP**, never the IP itself, for about **three hours**, and then it is deleted. The
  salt is a server secret: without it the code refuses to store anything at all, rather
  than keep a hash that could be reversed.
- **Google's operational logs** record the technical details of requests to the relay —
  URL, timing, status — for a limited time. Our code logs no names, no messages, no secrets and
  no headers; a few entries carry an account's or a device's internal id. Google acts as our processor.

### Counters

The relay counts **how many tips** a given tip page has relayed, so we can spot abuse and
know whether the thing is used at all. It is a number. It contains no fan data.

## Who processes what

| Who | What they get | Why |
| --- | --- | --- |
| **Google (Firebase)** | Accounts, a signed-in artist's synced data, the encrypted signing secret, a Stripe key we still hold (encrypted), a key on its way between two devices (encrypted, and we cannot open it), the reports Stripe sends us, the relay, push tokens and delivery, server logs | The optional account, the optional relay, and push notifications |
| **Google Cloud KMS** | The keys that wrap a signing secret or a Stripe key we still hold (never the secret in the clear) | Keeping them unreadable at rest |
| **Apple** | Your sign-in, if you use Sign in with Apple, and push notifications on Apple devices | Sign-in and push |
| **Exchange-rate services** (`frankfurter.dev`, `open.er-api.com`, `currency-api.pages.dev`) | The IP address of the device asking for the day's rates | Showing amounts in one currency |
| **Stripe** | The fan's payment data, as an independent controller; the requests the app makes with the artist's key, straight from the device; and, while we still hold an earlier key, the requests our server makes with it | Card tips |
| **Cloudflare** | The IP and user-agent of anyone loading this website; the visit statistics described above; and the fan's IP, for the Turnstile check on the tip page. And our DNS. | Delivering and protecting the website, counting visits, keeping bots off the tip form |
| **Resend** | The email address, name and text of a message we send to a signed-in user | Sending email from live.tips |
| **GitHub** | The IP and user-agent of anyone loading this website | Hosting the website |
| **Your browser / phone push service** (e.g. Google's for Chrome) | A push token and the notification content, if you turned notifications on | Delivering push notifications |
| **Revolut / MobilePay / Monzo** | Whatever the fan does in their own app, the payment note included | Those payment methods |

We sell nothing to anyone, and there is nobody else on that list.

## Legal basis, if you need one (GDPR)

- Running an account you asked for, syncing your own data to your own devices, connecting your
  Stripe account, passing an encrypted key between your devices, holding an earlier Stripe key
  until you move, running the relay for an artist who switched it on, and sending a push you turned
  on: **performance of a contract** with the artist, Article 6(1)(b).
- For fans' tips, and for the other payments we see on an artist's Stripe account, the artist
  decides and we act for the artist. The legal basis is therefore the artist's: normally
  **legitimate interest**, Article 6(1)(f), in seeing and recording the tips they receive and in
  finding them among their payments. Name and message are optional, and you can object. Of payments
  that are not tips we store nothing.
- Rate limiting, Turnstile, hashed-IP quotas and device revocation: **legitimate
  interest**, Article 6(1)(f), in keeping a free, open service from being destroyed by bots and fraud, and
  in keeping artists' accounts secure.
- Server logs: **legitimate interest** in operating and securing the service.
- Visit statistics, and occasional emails about the service itself: **legitimate interest**
  in knowing whether the project is used and in telling its users what affects them. You can
  object to either at any time.

You are not obliged to give us any data. Without an account we simply cannot offer sync, and
without a Stripe key on one of your devices the app cannot connect card tips. We make no
decisions about you by automated means that have legal or similarly significant effects.

## Deleting things

This matters more than any promise we could make about it, so here is exactly what exists
today.

- **Your Stripe key**: signing out deletes it from that device. Disconnecting Stripe in the app
  deletes it from the device you do it on; your other devices keep their copy until you remove it
  there or sign out. Only deleting the key in Stripe ends it everywhere.
- **The webhook**: when you disconnect Stripe, remove a band or delete your account on a device
  that holds the key, the app removes the webhook from your Stripe account. While we
  still hold an earlier key, our server does this instead. Without a key neither can, and the app
  tells you what is left in Stripe for you to delete. We delete our side
  either way, and turn away anything Stripe still sends.
- **No account**: remove your profiles in the app, then uninstall it. If you had a tip page, delete
  it first; otherwise it is deleted after 90 days of inactivity.
- **A band**: removing a band in the app deletes that band's cloud data — its settings, its
  signing secret, a Stripe key we still hold, its sessions, its tip history, its tip page and
  its entries in the bell feed — along with the copy on the device. This finishes shortly after
  you remove it.
- **A tip page**: delete or regenerate it in the app and it is wiped from the relay at
  once, any pending tips included.
- **Push notifications**: turn them off on a device and its push token is deleted. The bell
  feed clears with the band or the account.
- **A device**: Settings → Security lists your devices. You can revoke one, or sign out
  everywhere else. Signing out everywhere else ends the other sessions; a single revoked device
  is signed out when it is next online, and its Stripe key is deleted then. A stolen device may
  keep the key, so delete that key in Stripe as well.
- **Your whole account**: the app deletes it, from your account's sign-in settings, along
  with every band, tip page, history and device under it, the signing secrets and any Stripe key
  we still hold. Your other devices then leave the account by themselves and delete its Stripe
  keys: an open one shortly after, a closed or offline one when you next open it with a connection.
  If you cannot get into the app, write to
  **[contact@live.tips](mailto:contact@live.tips)** and we will do it by hand.
- **What stays for a while**: technical records needed to finish the deletion, to keep your
  other devices from writing into a deleted account, and to ignore repeated messages from Stripe,
  for a few days, and any database backups until they expire.
  Products, prices, song-request links and payments in the artist's own Stripe account belong to
  the artist and stay there; the artist can switch the links off in Stripe.
- **Unused accounts**: we do not delete an account automatically because it is not used. Delete
  it yourself, or ask us to.

## If something goes wrong

If personal data we hold is exposed in a way that puts people at risk, we report it to the
Finnish data protection authority within 72 hours of learning of it, and we tell the people and
the artists concerned without undue delay.

## Your rights

You can ask us to:

- give you **a copy** of what we hold about you, or **correct** it;
- **delete** it;
- **restrict** how we use it while a question is being settled;
- hand over the data you gave us in a common format, so that you can **move it elsewhere**;
- stop, where we rely on legitimate interest: you have the **right to object**.

Write to **[contact@live.tips](mailto:contact@live.tips)**. It is free, and we answer **within
one month**. We may ask for something that shows the data is yours.

You can also complain to the data protection authority where you live. In Finland that is the
**Office of the Data Protection Ombudsman**, [tietosuoja.fi](https://tietosuoja.fi/en/),
P.O. Box 800, 00531 Helsinki, tietosuoja@om.fi.

In practice, most of it is already in your hands: an artist can delete a tip page or a
band from the app at any time, undelivered fan tips on a no-account page are cleared within
about an hour,
unless the page is moved into an account first, and if you use only Stripe and never sign in, we never had your tips at all.

## Children

live.tips is not directed at children. A tip page is open to anyone, so if a child has left a
name or a message, write to us and we will help remove it.

## Changes

We will update this page when the software changes. If a change matters to you, the app tells you
when you open it, before the change takes effect where we can. We do not send individual emails
about it, unless the law requires us to. Because the whole project is open
source, **every past version of this policy is in the public git history** — you can
diff exactly what changed and when.

## Language

This policy is published in every language the site supports, as a convenience. If a
translation and the English version disagree, **the English version is the original**, but the
difference is never used to reduce your rights.
