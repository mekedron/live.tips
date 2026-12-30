---
title: Terms of Use
description: live.tips is free, open-source software. We are not a payment provider, we never hold your money, and we make no promises about tips we cannot see. The details, in plain words.
updated: 2026-12-30
updated_label: Last updated 30 December 2026
---

These terms cover the live.tips app, this website, the optional live.tips **account**, and
the optional relay behind the tip pages at `tip.live.tips`. live.tips is run by **Nikita
Rabykin**, an individual developer — not a company, not a team — and is released as free
and open-source software under the
[MIT licence](https://github.com/mekedron/live.tips/blob/main/LICENSE).

You accept these terms when you create an account or a tip page, or when you connect a Stripe
key to your account and the app says beside the button that you accept them by continuing. If
you do not accept them, do not do any of these. The rules for fans, the limits on our liability and the rules on content
apply to everyone who uses the hosted service.

If you perform with live.tips, you must be **at least 18**, or have the consent of your parent
or guardian.

live.tips is an **independent project**. It is not affiliated with, endorsed by or sponsored
by Stripe, Revolut, Vipps MobilePay, Monzo, Apple, Google or Cloudflare. Their names and
trademarks belong to their owners and are used here only to identify their services.

## What live.tips is

live.tips is **software you run yourself**. It turns your own Stripe (or Revolut,
MobilePay, Monzo) account into a live tip jar with a QR code and a screen that fills up
as fans tip.

## What live.tips is not

**We are not a payment service, a bank, an escrow, or a party to your transactions.** We
never hold, route, or touch anyone's money. A tip travels directly from the fan to the
artist's own payment account. There is no live.tips balance in the middle, because there
is no live.tips balance at all.

This means, concretely:

- We take **no commission** and charge **no fee**. There is nothing to pay us.
- We **cannot refund a tip**, because we never had it. Refunds belong to the artist and
  their payment provider.
- We **cannot freeze, reverse, or recover** any payment. If an artist is signed in, our
  server can read and store **records** of their tips, but never the money itself.
- Your relationship for the money itself is with **Stripe, Revolut, MobilePay or Monzo**,
  under their terms — not with us.

## Tips are payments for a performance

Tips collected through live.tips are **voluntary payments to an artist for their live
performance**. They are **not charitable donations**, and live.tips is not a fundraising
platform. Artists must describe their business to their payment provider accordingly —
Stripe, in particular, treats performance and fundraising as different things, and only
one of them is you.

## Accounts

An account is **optional**, and there is still nothing you have to sign up for. The app
works with no account at all — that is the default, everything stays on your device, and
no live.tips server is involved as long as you use only Stripe.

If you want your bands, settings and history on more than one device, you can sign in
with **Apple**, with **Google**, or as an anonymous **guest**. An account is a place to
keep *your own* data, on **Firebase** (Google). No other user can read it. As the operator, we
have technical access to the systems that store it, and use it only to run the service.
What it holds — and what signing in changes about your privacy — is set out in the
Privacy Policy, which is worth reading before you sign in.

If you have an account:

- **It is yours to look after.** Anyone who can sign in as you can see everything in it.
  Keep your sign-in method secure, and use **Settings → Security** to review your devices,
  revoke one, or sign out everywhere else.
- **A guest account cannot be recovered.** It has no email and no password. Lose every
  device signed into it and its data is gone — that is the trade for signing in without
  giving us anything. Use Apple or Google if that matters to you.
- **You are responsible for what is in it** — your band names, your public messages, and
  anything else you put there.
- **Adding a device needs your confirmation** on a device that is already signed in. Do
  not confirm a device you did not ask for, and do not let someone photograph the QR code
  and then tap confirm anyway.
- **Push notifications are optional.** A signed-in account may turn on push notifications,
  per device, to hear about tips and song requests that arrive while no set is running.
  They are off until you turn them on and can be turned off again at any time; a guest
  account and a no-account device get none.
- **We may suspend or delete an account** — see *Ending it*, below.

## If you are an artist

You are responsible for:

- **Your own payment account** — keeping it in good standing, following your provider's
  rules, and using an account type that those rules allow for performing. **Personal Revolut
  and Monzo accounts and MobilePay Box are for private use, not for business.** If you perform
  for income, use a business product or take the payment through Stripe. Your provider may
  restrict an account that breaks its terms.
- **Your taxes.** Tips may be taxable income, and finding out and declaring what you owe is
  your responsibility. We issue no tax documents and do not currently report tips to tax
  authorities. If you use live.tips without an account and only with Stripe, we never receive
  your tip amounts. If you sign in, our server stores your tip history, amounts included. We
  disclose data to an authority only where the law requires it.
- **Your own records.** live.tips is not an accounting system. Your payment provider's records
  are the ones that count; keep your own copy of anything you need.
- **Refunds, disputes and chargebacks**, which you handle in your own payment dashboard.
- **The law where you perform** — busking permits, venue rules, and anything else local. In
  some countries, collecting money without giving anything in return needs a permit.
- **What you publish.** Your artist name and message appear on a public tip page; keep
  them lawful and your own.
- **Your Stripe key.** It is a restricted key you created yourself. **A key you connect in the
  current app lives only on your own devices**, with or without an account. Our server cannot
  read it, even when you move it between your devices. The app uses it to create and manage your
  tip links and to read your tip records. If you sign in with Apple or Google, the app also uses
  it to register a webhook, and you authorise us to receive the payment reports that Stripe then
  sends, to keep the webhook's signing secret, and to store the tips. Grant only the permissions
  the app lists. Under Stripe's terms you remain responsible for your Stripe account: treat a
  device that holds the key as you would treat cash, move the key only to a device that is
  yours, and delete the key in your Stripe dashboard if a device goes missing. We hold no copy
  that we can open, and cannot give you a lost key back.
- **A Stripe key from an earlier version of the app.** If you connected Stripe while signed
  in to an earlier version of the app, our server keeps that key, encrypted, until 15
  January 2027 at the latest, and uses it only to reach your Stripe account for you, as you
  authorised. This ends sooner when you connect a new key in the current app: we then delete
  our copy. The app will ask you to do so. **The last day for this is 14 January 2027**, the
  same day for everyone, even if you open the app later. **On 15 January 2027 we delete the
  keys that are left**, and card tips may stop arriving in the app until you connect a new
  key. Your money is not affected.
- **If a secret is exposed.** If we learn that a Stripe key or a signing secret we hold may have been
  exposed, we will tell you without undue delay.
- **Your bands, and the fan messages you put on screen.** A name and a message are shown
  to a room full of people, and what you show there is your responsibility. live.tips does not
  check it before it appears.
- **Your fans' personal data.** When fans leave a name or a message, you decide why it is
  collected and shown, and we handle it for you. The
  [Data Processing Agreement](/dpa/) is part of these terms and applies whenever your fans'
  data passes through our server.

## If you are a fan

- Tipping is **voluntary** and, once sent, a tip is generally **final** — a live tip is
  not a purchase with a right of return.
- If something went wrong with a payment, take it up with **the artist** or with the
  payment provider that processed it. We may hold a record of the tip for the artist, but we
  never hold the money and have no power over the payment.
- Please keep the name and message you attach lawful and civil. They are shown on a
  screen, on stage, in front of a room full of people.
- **A song request is a tip, not an order.** If the artist has turned song requests on, you
  can tip toward a song — but the money is a voluntary tip like any other, and paying, or
  paying the most, **does not guarantee** the song is played. That is the artist's call.

## Unverified tips — read this one

Revolut, MobilePay and Monzo give an app **no way to confirm that a payment actually
happened**. A tip sent through those methods appears on the artist's screen **the moment
the fan submits the form** — whether or not they then go through with the payment.

live.tips labels these tips **unverified**, and they mean exactly that: *someone said
they paid.* They are a stage effect, not a receipt.

**Never treat an unverified tip as proof of payment.** Artists must reconcile against
their own Revolut, MobilePay or Monzo app. Stripe tips are the only ones live.tips can
actually confirm, which is why Stripe is the recommended method.

## The relay and the tip pages

Tip pages live at `tip.live.tips`, served by a small relay we run on Firebase. It is
offered **free of charge, as a courtesy, with no guarantee of any kind**. It is
best-effort: it may be rate-limited, it may be unavailable, and tips may be delayed or
lost. How long a tip is kept depends on whether the artist is signed in: for a **tip page
with no account behind it**, the relay deliberately keeps nothing that would let anyone
recover a tip afterwards — a delivered one is deleted the instant the artist's screen shows
it, and an undelivered one is cleared within about 70 minutes.
There is one exception: if the artist moves the tip page into an account in that time, the
waiting tips move into that account's history. There, names and messages are removed after
24 months.
For a **signed-in account**, the tip
is written into that artist's own history and kept as long as the band, except that names and
messages are removed after 24 months. The Privacy Policy sets
out both cases in full.

- A tip page with **no account behind it is deleted after 90 days of inactivity**.
- We may **rate-limit, block, or delete a tip page** for the reasons and in the way set out
  in *Content, reports and restrictions*, below.
- We may **change or shut the relay down entirely**. If we ever do, Stripe-only setups
  without an account will keep working, because they never depended on us.

You must not use the relay, a tip page or an account to impersonate someone, to commit
fraud, to publish illegal or abusive content, to raise money for a charity, a cause or a
campaign, to get around the rate limits or the anti-bot check, or to attack the service.

## Content, reports and restrictions

**Report something.** If a tip page or anything else we host looks illegal or breaks these
terms, use **Report this page** on the page itself or write to
**[contact@live.tips](mailto:contact@live.tips)**. Tell us the address of the page, what is
wrong and why, your name and email, and confirm that your report is accurate as far as you
know. We confirm that we received it and tell you what we decided.

**What we may do.** We may restrict or remove a page, content or an account that is illegal,
breaks these terms, or endangers the service or other people. A person decides, case by case.
The only automated tools are technical ones: rate limits and the anti-bot check.

**What you get from us.** Where we have your contact details, we tell you what we did, why, and
how to contest it, no later than when the restriction starts. Reply to that message, or write
to the same address, and we will look at the decision again. You can always go to court.

**Contact point.** [contact@live.tips](mailto:contact@live.tips) is also the contact point for
users and for authorities under the EU Digital Services Act. You can write in English or
Finnish. The operator is Nikita Rabykin, Finland.

## Ending it

- **You** can stop at any time: sign out, remove a band, delete a tip page, or uninstall
  the app. The Privacy Policy says exactly what each of those deletes. You can also delete
  the whole account in the app, or write to
  **[contact@live.tips](mailto:contact@live.tips)** and we will do it.
- **We** may suspend, revoke or delete an account, a tip page, or access to the service
  where it is used for any of the things listed above, or where letting it run would put
  the service or other people at risk. *Content, reports and restrictions* says how.
- If the hosted service is ever shut down, we will say so on this site. Nothing of value
  is locked inside it: the money is already in your own payment account, the app is open
  source, and a Stripe-only setup without an account never needed us at all.

## No warranty

live.tips is provided **"as is", without warranty of any kind**, express or implied,
including any warranty of merchantability, fitness for a particular purpose, or
non-infringement. This is the standard MIT position, and it is meant literally.

We do not promise that the software is free of bugs, that the app will show every tip,
that your account will sync, that the relay will be reachable during your set, or that
any third-party service will behave.

## Liability

live.tips is free of charge. **To the extent the law allows, we are not liable** for loss or
damage arising from your use of it. That includes missed, delayed, duplicated or undelivered
tips; tips shown as unverified that were never paid; data that failed to sync, or that went
with an account you could not recover; lost income; a device that failed on stage; the acts,
outages or decisions of Stripe, Revolut, MobilePay, Monzo, Google, Apple, Cloudflare or GitHub;
and anything you lost because you relied on a number on a screen.

If we are liable all the same, our total liability to you is limited to **EUR 100**.

Neither of those limits applies to:

- **intent or gross negligence**, or fraud;
- **death or personal injury**;
- your rights under **data protection law**;
- **mandatory product liability**, or anything else that cannot lawfully be limited.

If you are a **consumer**, you keep every **mandatory right your local law gives you**. Nothing
here takes those away.

## The software is yours

live.tips is MIT-licensed. You may **read, fork, modify, self-host, and run it yourself**
— including the relay. If you do not like how we operate the service, the honest answer
open source gives you is: run your own. The source is at
[github.com/mekedron/live.tips](https://github.com/mekedron/live.tips).

Nothing in these terms restricts the rights the MIT licence grants you over the code
itself; these terms govern the **hosted service** — this website, the accounts, and the
relay we run.

## Changes

We may change these terms when the law, security or the service itself requires it, or to
correct and clarify them. **We tell you in the app**: when you open it, a notice says what
changed and from when. We do not send individual emails about changes, unless the law requires
another form of notice.

A change applies to you **one month after the app first shows you the notice**, or when you
accept it, if that is sooner. Until then the version you had before applies. A change can
apply sooner only if the law or an urgent security risk requires it. Closing the notice is not
acceptance. If you do not agree, stop using the service and delete your account; it is free,
and you can do it at any time.

Two kinds of change apply **only if you accept them**: a change that is substantially to your
disadvantage, and a change to the [Data Processing Agreement](/dpa/), except for the list of
companies we use, which follows its own rule there.

This version applies at once to anyone who starts using the service or accepts it. Every past
version is in the public git history, so you can see precisely what changed and when.

## Law and disputes

Finnish law applies to these terms, and disputes go to the Finnish courts. If you are a
**consumer**, you keep the mandatory protection of the country where you live, and any right you
have to bring or defend a case in its courts.

If one of these terms turns out to be invalid, the rest stay in force.

## Contact

**[contact@live.tips](mailto:contact@live.tips)** — a real person reads it.

## Language

These terms are published in every language the site supports, as a convenience. If a
translation and the English version disagree, **the English version is the original**. If you are
a consumer and relied on a translation, the difference is not used against you.
