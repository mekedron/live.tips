/// The pages of the Stripe dashboard the app opens, first of all the filled-in
/// form for the restricted key. docs/onboarding describes the same key.
///
/// The slugs of the permissions in the form's URL were verified against the
/// live dashboard on 2026-07-03 (see docs/onboarding). "Prices" is internally
/// called `plan_write`: Stripe's error messages and the `rak_plan_write` slug
/// both use the legacy "plan" name.
library;

/// The pages of the artist's Stripe dashboard where keys, webhooks and links
/// are managed. What was made in test mode is shown under `/test/` only.
String apiKeysDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('apikeys', livemode: livemode);
String webhooksDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('webhooks', livemode: livemode);
String paymentLinksDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('payment-links', livemode: livemode);


/// One link or webhook, where the artist can switch it off or delete it.
String paymentLinkDashboardUrl(String id, {required bool livemode}) =>
    stripeDashboardPage('payment-links/$id', livemode: livemode);
String webhookDashboardUrl(String id, {required bool livemode}) =>
    stripeDashboardPage('webhooks/$id', livemode: livemode);

/// The payment links whose names start with "Request —". Stripe does not
/// document the search in the address; without it the page lists all links.
String songLinksDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('payment-links?search=Request', livemode: livemode);

String stripeDashboardPage(String page, {required bool livemode}) =>
    'https://dashboard.stripe.com/${livemode ? '' : 'test/'}$page';

/// Where Stripe reports a band's tips to: this and the connection's id.
const _kWebhookBase = 'https://tip.live.tips/stripe/webhook';

String stripeWebhookUrl(String connectionId) => '$_kWebhookBase/$connectionId';

/// Opens the dashboard's "create restricted key" form with the key name and
/// exactly the permissions of [kCreateKeyUrl] pre-selected. The artist still
/// reviews everything and clicks "Create key" in their own dashboard — we never
/// see the account. (Slugs verified by creating a key from this URL and
/// exercising it against the API.)
///
/// An unknown slug is ignored by the form rather than rejected, so a wrong one
/// fails quietly: the row simply arrives unticked, and the app's permission
/// check then names the missing row. That is the safety net behind
/// `rak_charge_read` — re-verify it in the dashboard the next time you open
/// this form.
///
/// [webhook] is for the key of an artist with an account: the app creates the
/// webhook through which Stripe reports tips to live.tips. A guest or a profile
/// without an account asks Stripe itself and has no webhook.
String createKeyUrl({required bool webhook}) =>
    webhook ? '$kCreateKeyUrl&permissions[6]=rak_webhook_write' : kCreateKeyUrl;

/// Minimum permissions, per the principle of least privilege. Everything else
/// stays "None": the key can't touch balances, payouts or refunds. It CAN read
/// payment records, and those carry the payer's details.
///
/// Charges is read-only. A restricted key only sees an event whose object it
/// may read, so the charge.succeeded feed (in-person contactless tips) needs it
/// as well as Events.
const kCreateKeyUrl =
    'https://dashboard.stripe.com/apikeys/create?name=live.tips'
    '&permissions[0]=rak_bucket_checkout_read'
    '&permissions[1]=rak_event_read'
    '&permissions[2]=rak_charge_read'
    '&permissions[3]=rak_bucket_payment_links_write'
    '&permissions[4]=rak_product_write'
    '&permissions[5]=rak_plan_write'
    '&thirdparty_integration_name=live.tips'
    '&thirdparty_integration_url=https%3A%2F%2Flive.tips';

const kProjectUrl = 'https://github.com/mekedron/live.tips';
