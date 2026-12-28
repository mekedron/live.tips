# Connect your Stripe account to live.tips

live.tips works with a key that you create in your own Stripe account. You create it
once, copy it and paste it into the app. It takes about two minutes, and one phone is
enough.

It is a *restricted* key. It can do only what the permissions listed
[below](#creating-the-key-by-hand) allow. It cannot move money, make refunds, or see your
balance and payouts.

The key stays on your own devices. The app sends it only to Stripe, never to live.tips.

## Before you start

- You need a Stripe account that can receive payments
  ([stripe.com](https://stripe.com)). It is free to create. Stripe takes its usual fee
  from every tip.
- Create the key on the device where you use live.tips. Then you only copy and paste.
- To try everything without real money first, use a Stripe **sandbox**. See
  [Test mode](#test-mode-rehearsal) at the end.

## Step 1 — Open Stripe from the app

On the app's *Connect Stripe* screen, tap **Open Stripe** and sign in to the account that
should receive the tips. Stripe opens a form with the name and all permissions already
filled in.

## Step 2 — Create the key

Tap **Create key**. You do not need to change anything. Stripe may send you a code to check
that it is you.

## Step 3 — Copy the key into the app

Copy the key. It starts with `rk_live_…`. Do this right away: Stripe does not show a live
key a second time. If you lost it, create another one.

Go back to live.tips, paste the key and tap **Connect**. The app checks every permission
and names the one that is missing.

If you created the key on another device, bring it over with AirDrop, a password manager
or a shared clipboard. Do not send it by email or chat.

## Several devices

You need the key only once. On another device that is signed in to the same live.tips
account, open Settings → Stripe and choose **Get the Stripe key**. One device shows a
code, the other scans it. The key travels encrypted, and live.tips cannot read it.

Without this, tips that Stripe reports to live.tips still arrive on all your signed-in
devices. A device needs the key to change your tip link or your song prices. With a guest
account, card tips arrive only through a device that has the key.

## What the app does with the key

- It keeps the key on this device, in the secure storage of the phone, tablet or computer.
  In a browser there is no such storage: the key sits in the browser's own storage, which
  protects it less well. Use it only on a device you trust.
- It can read the payment records in your account, including the payer details Stripe keeps
  with them.
- When you connect, it creates a product, a price and a payment link in your account. They
  carry the note `managed_by: live.tips`.
- If you are signed in with Apple or Google, it also creates a webhook. That is Stripe's
  word for an address it reports payments to. Stripe then tells live.tips about every new
  payment in your account, and live.tips keeps only your tips. The
  [privacy policy](https://live.tips/privacy/) says exactly what.
- You can delete the key in Stripe at any time: open the **⋯** menu next to it and choose
  **Expire key**. Your money and your Stripe account are not affected. If you are signed in
  with Apple or Google, card tips still arrive, because Stripe reports them itself. To
  stop that too, disconnect Stripe in the app **before** you delete the key.

If you used live.tips with an account before, we may still keep an older key for you. The
app will ask you to create a new one, and then we delete the old one.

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
  Stripe payment, so it is *not* marked "unverified".
- **Use a Stripe account only for tips.** ⚠️ Nothing about a tap says that it is a tip. So
  live.tips treats **every card-reader payment in this account as a tip**. If you also sell
  merch on a card reader through the same account, that T-shirt sale lands in the tip jar
  on stage. Sales from before you connected can appear in your history too. Keep a separate
  Stripe account for anything you sell, and connect only the one for tips.

If you never take payments in person, nothing changes for you.

## Troubleshooting

- **"This key does not allow everything the app needs."** The app names the missing
  permission. Tap **Create a new key in Stripe**, or **Open Stripe** when you do not see that
  button, and change nothing on Stripe's page. Then paste the new key.
- **"This key can do everything in your Stripe account …"** You pasted `sk_live_…`. The app
  refuses it. Paste the key you get after tapping **Create key** in step 2.
- **"This is a different key from your Stripe account."** `pk_…` keys are for websites.
  Paste the key you get after tapping **Create key** in step 2.
- **"This does not look like the whole key."** Copy the key in Stripe again. If Stripe no
  longer shows it, create another one.
- **No tips arrive.** Check the internet connection of the device, and that the tip was
  paid through *your* tip link or on your card reader. Refunded and unpaid payments do not
  appear.
- **Tips from the card reader do not arrive.** The key is missing **Charges and Refunds:
  Read**. Create a new key from the app and paste it there.

## Test mode (rehearsal)

Everything works the same in a Stripe sandbox:

1. In the Stripe dashboard, open the account menu and switch to a **sandbox**.
2. Create the key there [by hand](#creating-the-key-by-hand). It starts with `rk_test_…`.
3. Paste it into the app and tap **Connect**. The app says "Test key: no real money".
4. Scan your QR code and "pay" with Stripe's test card: `4242 4242 4242 4242`, any future
   date, any security code.

Tips appear like real ones, and no money moves. When you are ready for the real thing,
disconnect Stripe in Settings → Stripe and connect an `rk_live_…` key.

## Security FAQ

**Why do I not just sign in with Stripe?** Then live.tips would hold access to your Stripe
account on its server. With a key that you create yourself, only your own devices have it,
and you decide what it may do.

**What can happen if my device is stolen?** The thief could read the payments in your
account, including names and email addresses of the payers, and create payment links. They
could *not* move money, make refunds, change payouts or see full card numbers. Delete the
key in Stripe from any browser, and it stops working. If you use an account, also sign the
device out: Settings → Security on another device.

**Why does the app need "Write" for payment links, products and prices?** To create your
tip link, and to make new links when you change your currency or your song prices. These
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
4. Set these rows, and leave **everything else on "None"**:

   | Permission in Stripe | Set it to | Why the app needs it |
   | --- | --- | --- |
   | **Checkout Sessions** | Read | See the tips fans pay online |
   | **Events** | Read | Notice new tips during a set |
   | **Charges and Refunds** | Read | See tips you take with a card reader or your phone |
   | **Payment Links** | Write | Create the link your fans pay through |
   | **Products** | Write | Create the "Tips" product behind that link |
   | **Prices** | Write | Let fans choose the amount |
   | **Webhook Endpoints, Event Destinations** | Write | Only if you sign in with Apple or Google: let Stripe report your card tips to live.tips |

5. Choose **Create key** and go on with [step 3](#step-3--copy-the-key-into-the-app).

So there are **seven** permissions if you are signed in to live.tips with Apple or Google,
and **six** if you use a guest account or no account.

Leave *Charges and Refunds* on **Read**, never Write. With Read the app sees payments, but
it cannot charge or refund anybody.

Stripe changes this page from time to time, so a button may have another name for you. The
permissions are what counts.
