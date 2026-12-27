---
title: How live.tips handles money (it doesn't)
description: There is no live.tips balance, no payout schedule, and no cut. Here is the architecture that makes those three claims boring instead of brave.
---

Any tip jar can put "0% fee" on its landing page. The interesting question is
what the software would have to do to *start* taking a cut, and how much of it
you would be able to see.

For live.tips the answer is: it would have to be rebuilt. That is not a promise
about our intentions, it is a description of where the money goes.

## Money never passes through us

When a fan taps a card amount, the payment is created against **your** Stripe
account, settles into **your** Stripe balance, and is paid out on **your** Stripe
schedule. The only fee is Stripe's own standard processing fee, which Stripe charges
you directly, exactly as it would if you had integrated Stripe yourself.

There is no balance on our side because no money ever reaches us. We could not
skim a percentage without first building the thing that holds the money — and there
is no such thing.

That is true whether or not you sign in. What signing in changes is the *data*
path, not the money path, and the next two sections are honest about exactly how.

## Your keys, and where they live

Setup asks for a *restricted* Stripe API key, not a live secret key — we refuse those
outright. Restricted means the key can do only a few things: create the pay-what-you-want
tip link, read the payments in your account and, if you sign in with Apple or Google, set
up Stripe's reports to us. It cannot read your balance, trigger payouts, issue refunds, or
move money. It *can* read payment records, and those include what Stripe knows about the
payer, such as a name or an email address. If it leaked tomorrow, someone could make tip
links in your account and read those records until you revoked the key. That is worth
protecting.

**The key you connect stays on your own devices, signed in or not.** It sits in the device's own
keychain, and the app uses it only to talk to `api.stripe.com` over TLS. In the browser version
there is no keychain: the key sits in that browser's own storage, which is weaker protection, so
use it only on a device you trust. As long as you use only Stripe and no account, no live.tips
server sees your key or your tips. The app does fetch public exchange rates and load Google's
Firebase software, and neither is given a key or a tip.

**When you sign in, the key still stays with you.** The tablet on stage gets it only if
you put it there: you paste it, or you scan a code and the key travels between your two
devices encrypted. It passes through our server on the way, and we cannot open it. If you
sign in with Apple or Google, we get a *signing secret* from Stripe instead. It proves
that a report of a payment really came from Stripe, and it opens nothing in your account.
We keep it encrypted. Say the rest plainly: signing in puts a live.tips server in the path
between Stripe and your tip history. Never the money — the data.

**Earlier versions did it differently.** They moved a signed-in artist's key to our server.
If you connected Stripe that way, the key is still there, encrypted (a per-secret AES-256
key, itself wrapped by Google Cloud KMS), and our functions use it only to talk to Stripe on
your behalf. It goes when you connect a new key in the current app. The app will ask you to,
and it will show the day after which we delete the keys that are left.

## The servers, and what they cannot do

There are two, and both are minimal.

**The relay** exists because Revolut, MobilePay and Monzo cannot be driven from a
browser the way Stripe can. It is used even if you have no account. Enabling them turns on a handful of Firebase functions serving
your tip page at `tip.live.tips`. It stores your public tip-page profile — the
display name and the payment handles you chose to publish — and, for a page with no
account behind it, keeps no tip history: a tip waits only until your stage device
shows it, and anything nobody came back for is swept within about 70 minutes. It sees no
money and self-deletes after 90 days of inactivity. If you only use Stripe and never
sign in, the relay never sees a tip.

**The Stripe side** exists only once you sign in with Apple or Google. Stripe reports the
payments on your account to an address of ours, so your tips reach all your devices, the
ones between sets too. That includes payments that are not tips: we read those reports to
tell them apart and store nothing of them. Payments on a card reader all count as tips. It
is a copy of an event, not a copy of the money. It cannot move a cent. (A guest account
has no such address: its device asks Stripe itself and saves the tips in the account.)

Neither server can take a cut, because neither is anywhere near the money. The most
either can do is fail — and a Stripe-only, no-account setup depends on neither.

## The account you do not have to make

The app still boots into a device-local profile, which is what it always was: your
tip jar, your key and your tip history live on the device. (Switch on Revolut,
MobilePay or Monzo, and the relay above holds your tip page too.) There is nothing to
sign up for.

Signing in — with Apple, with Google, or as a guest — is now possible, and it exists for one
reason: a second device. If the tablet on stage and the phone in your pocket are to show the
same night, something has to sit between them, and that something is Firestore, Google's
database. Your bands, settings and tip history — fan names and messages included — live there.
The Stripe key you connect does not. No other user can read your corner of it. As the operator
we technically can, and we use that access only to run, secure and repair the service. Names and
messages are removed after 24 months. The sign-in itself, Firebase Authentication, is processed
in the United States.

That is a real change to the privacy story and it deserves saying plainly rather than
being discovered: with no account and only Stripe, no live.tips server sees a tip;
with an account, ours stores them. The [Privacy Policy](/privacy/) has the full list.
It is the price of the second device, and it is yours to pay or refuse. What it never touches is the money — an
account moves your data, not your balance, and there is still no cut.

## Why you should not take our word for it

All of the above is checkable. The codebase is MIT-licensed and public, and the
site is a static build deployed by GitHub Actions to GitHub Pages — no hidden
infrastructure, nothing compiled behind a door. Open the network tab during a
demo tip and read the requests.

That is the actual product claim. Not that you should trust us, but that you can
check.
