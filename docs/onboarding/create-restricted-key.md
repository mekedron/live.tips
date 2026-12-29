# Take cards with your Stripe account

To take cards, Apple Pay and Google Pay you need a Stripe account and a key from it. You
create the key once, copy it and paste it into the app. It takes about two minutes, and one
phone is enough.

The key can do only what is listed [below](#creating-the-key-by-hand). It cannot move your
money, make refunds, or see your balance and payouts.

The key stays on your own devices. Only Stripe gets it. We never see it.

You can also start with Revolut, MobilePay or Monzo, where your country offers it, and add
cards later.

## Before you start

- You need a Stripe account that can receive payments. It is free. If you have none, tap
  **I have no Stripe account yet** in the app, and it shows you the way. Have your ID and your
  bank account number ready. Stripe takes its usual fee from every tip.
- Create the key on the phone where you use live.tips. Then you only copy and paste.
- To try everything without real money first, use Stripe's test account. See
  [Test mode](#test-mode-rehearsal) at the end.

## Step 1 — Open Stripe from the app

Choose **Cards, Apple Pay, Google Pay**. The app may offer to save your profile first. With
Apple or Google you then see card tips on every phone you use. Without it they show only on
this phone.

On the page *Get a key from Stripe*, tap **Open Stripe** and sign in to the account that
should receive the tips. Stripe opens a form with everything already filled in.

## Step 2 — Create the key

Tap **Create key**. You do not need to change anything. If a cookie notice is in the way,
close it first. Stripe may send you a code to check that it is you.

## Step 3 — Copy the key into the app

Tap **Copy and close** right away: Stripe shows a key only once. If you lost it, create
another one. The old one does no harm.

Go back to live.tips and tap **Paste the key**. Your phone may ask for permission: tap
**Paste** on an iPhone, **Allow** on Android. If the app shows a field instead, hold your
finger on it, tap **Paste**, then **Connect**. When you read "Cards work now", you are done.

Is your Stripe account open only on another device? Create the key there and bring it over
with AirDrop, a password manager or a shared clipboard. Do not send it by email or chat.

## Several devices

If you saved your profile with Apple or Google, card tips show on all your signed-in phones and
tablets. They do not need the key for that. Did you connect cards before you saved your profile?
Then create a new key once, when the app asks for it. A guest account sees card tips only through a device
that has the key.

A device needs the key when you want to change song prices or your tip page there. Open
Settings, then Stripe. The app offers two ways:

- **Get the key from my other phone.** One phone shows a code, the other scans it. The key is
  locked on the way, and we cannot open it.
- **Create a new key at Stripe.** For this you need only the phone in your hand.

A shared tablet in a bar or club never gets your key.

## What the app does with the key

- It keeps the key on this device, in the safe storage of the phone, tablet or computer. In a
  browser there is no such storage, and the key is protected less well. Use a device you trust.
- It can see the payments in your Stripe account, with what Stripe knows about who paid.
- It creates a product, a price and a payment link in your account. They carry the note
  `managed_by: live.tips`.
- If you are signed in with Apple or Google, it also asks Stripe to tell live.tips about the
  payments in your account. You find this in Stripe on the page "Webhooks". We read each message
  to see whether it is a tip. We keep your tips, and nothing of the other payments. The
  [privacy policy](https://live.tips/privacy/) says exactly what.

**How to stop.** Open Settings, then Stripe, and tap **Disconnect Stripe**. Then open your keys
in Stripe, tap the three dots next to "live.tips" and choose **Expire key**. Do it in this order:
if you are signed in with Apple or Google and only delete the key, Stripe goes on telling
live.tips about your payments. Your money and your Stripe account stay as they are.

If you used live.tips with an account before, we may still keep an older key for you. The
app asks you to create a new one, and then we delete the old one.

## Tips you tap in person

Not everyone will scan the QR. Someone walks up with a card and wants to give you a fiver:
take it with **Tap to Pay** in the Stripe Dashboard app (your phone *is* the reader) or
with a Stripe Terminal reader, into this same Stripe account. The tip lands in the jar on
stage within a few seconds and counts toward tonight's goal, exactly like a QR tip.

live.tips does not drive the reader and never asks for the permission to. It only
*watches* your account, as it does for QR tips.

Two things to know:

- **In-person tips are anonymous.** The tap collects an amount and nothing else, so the
  stage shows the tip as *Anonymous*, with a small **in person** badge. It is a confirmed
  Stripe payment, so there is nothing for you to check.
- **Use a Stripe account only for tips.** ⚠️ Nothing about a tap says that it is a tip. So
  live.tips treats **every card-reader payment in this account as a tip**. If you also sell
  merch on a card reader through the same account, that T-shirt sale lands in the tip jar
  on stage. Sales from before you connected can appear in your history too. Keep a separate
  Stripe account for anything you sell, and connect only the one for tips.

If you never take payments in person, nothing changes for you.

## Troubleshooting

- **"This is not the key from Stripe."** The app got some other text. In Stripe, tap **Create
  key**, then **Copy and close**, and paste again.
- **"This is a different key from Stripe."** Stripe has several kinds of keys. One of them can do
  everything in your account, so live.tips does not take it. Tap **Open Stripe again** and use the
  key from the page that opens.
- **"With this key we cannot show your tips."** Something on Stripe's page was changed. Create a
  new key and change nothing there, just tap **Create key**. **What is missing?** shows the
  details.
- **"This key is from another Stripe account."** Sign in to the account you used before and create
  the key there. If you want to change accounts, tap **Use this Stripe account from now on**, when
  the app offers it.
- **No tips arrive.** Check the internet connection of the device, and that the tip was
  paid through *your* QR code or on your card reader. Refunded and unpaid payments do not
  appear.
- **Tips from the card reader do not arrive.** The key may not be allowed to see them. Create a
  new key: Settings, then Stripe, then **Create a new key**.

## Test mode (rehearsal)

Everything works the same in Stripe's test account, which Stripe calls a **sandbox**:

1. In Stripe, open the account menu and switch to a **sandbox**.
2. Create the key there [by hand](#creating-the-key-by-hand).
3. Go back to live.tips. **Paste the key** shows only after you tapped **Open Stripe** there, so
   tap that first, then come back and paste. While the key is connected, the app shows
   "TEST MODE".
4. Scan your QR code and "pay" with Stripe's test card: `4242 4242 4242 4242`, any future
   date, any security code.

Tips appear like real ones, and no money moves. When you are ready for the real thing,
disconnect Stripe in Settings, then Stripe, and create a key in your real account.

## Security FAQ

**Why do I not just sign in with Stripe?** Then live.tips itself would hold access to your
Stripe account. With a key that you create yourself, only your own devices have it, and you
decide what it may do.

**What can happen if my device is stolen?** The thief could read the payments in your
account, including names and email addresses of the payers, and create payment links. They
could *not* move money, make refunds, change payouts or see full card numbers. Do this:

1. Delete the key in Stripe from any browser, and it stops working.
2. If you saved your profile, sign the lost device out: open Settings, then Security on another
   device.
3. Look for payment links you do not know, on the page "Payment Links" in Stripe. live.tips made
   the link "Tips — your name", which is behind your QR code, and one link "Request — song title"
   for each song that fans can request. Leave those on. To switch off a link that is not yours,
   tap it, tap the three dots, then "Deactivate", and confirm.
4. Did you sign in with Apple or Google? Then the key could also make Stripe tell somebody else
   about your payments, and that goes on after the key is deleted. Open the page "Webhooks" in
   Stripe, open each line and scroll down to its full address. Entries that start with
   `https://tip.live.tips/` are live.tips: leave them. Delete an entry that neither you nor
   another service you use has made: tap the three dots next to "Edit destination", then "Delete",
   and confirm.

**Why does the app need "Write" for payment links, products and prices?** To create the link
behind your QR code, and to make new links when you change your currency or your song prices. These
permissions create things to pay for. They do not move money.

## Creating the key by hand

You need this only when the form does not open, or for a sandbox.

1. Open [dashboard.stripe.com/apikeys](https://dashboard.stripe.com/apikeys) and sign in to
   the account that should receive the tips. For a sandbox, open
   [dashboard.stripe.com/test/apikeys](https://dashboard.stripe.com/test/apikeys).
2. Choose **Create secret key**. If Stripe asks how you will use the key, choose **Sharing
   with a third-party service**. Enter `live.tips` as the vendor name and
   `https://live.tips` as the URL.
3. Set the permissions yourself instead of taking one of Stripe's templates: they allow
   more than live.tips needs. Never choose full access.
4. Set these rows, and leave **everything else on "None"**. The names are the ones on Stripe's
   page:

   | Permission in Stripe | Set it to | Why the app needs it |
   | --- | --- | --- |
   | **Checkout Sessions** | Read | See the tips fans pay online |
   | **Events** | Read | Notice new tips during a set |
   | **Charges and Refunds** | Read | See tips you take with a card reader or your phone |
   | **Payment Links** | Write | Create the link your fans pay through |
   | **Products** | Write | Create the "Tips" product behind that link |
   | **Prices** | Write | Let fans choose the amount |
   | **Webhook Endpoints, Event Destinations** | Write | Only if you sign in with Apple or Google: let Stripe tell live.tips about your card tips |

5. Choose **Create key** and go on with [step 3](#step-3--copy-the-key-into-the-app).

So there are **seven** permissions if you are signed in to live.tips with Apple or Google,
and **six** if you use a guest account or no account.

Leave *Charges and Refunds* on **Read**, never Write. With Read the app sees payments, but
it cannot charge or refund anybody.

Stripe changes this page from time to time, so a button may have another name for you. The
permissions are what counts.
