/// Everything the app needs to know about creating the restricted API key —
/// shown in the connect screen and mirrored in docs/onboarding.
///
/// Permission slugs and the prefilled create-key URL were verified against
/// the live dashboard on 2026-07-03 (see docs/onboarding). Note that the
/// "Prices" permission is internally called `plan_write` — Stripe's error
/// messages and the `rak_plan_write` slug both use the legacy "plan" name.
library;

class RequiredPermission {
  const RequiredPermission({
    required this.slug,
    required this.resource,
    required this.access,
    required this.why,
  });

  /// Stable id for i18n lookup (`enum.perm_why.<slug>`). The [resource] and
  /// [access] mirror the (English) Stripe dashboard and stay untranslated;
  /// only [why] — our own explanation — is localized, keyed by this slug.
  final String slug;

  final String resource;
  final String access; // "Read" | "Write"
  final String why;
}

/// Minimum permissions, per the principle of least privilege. Everything
/// else stays "None" — the key can't touch balances, payouts or refunds. It
/// CAN read payment records, and those carry the payer's details.
const kRequiredPermissions = [
  RequiredPermission(
    slug: 'checkout_sessions',
    resource: 'Checkout Sessions',
    access: 'Read',
    why: 'See incoming tips — history and details.',
  ),
  RequiredPermission(
    slug: 'events',
    resource: 'Events',
    access: 'Read',
    why: 'Live feed: poll for new tips during a session.',
  ),
  // Read-only, like the two above. A restricted key only sees an event whose
  // object it may read, so the charge.succeeded feed — in-person contactless
  // tips — needs this row as well as Events. Nothing here grants a write, a
  // refund, a balance or a payout; that promise is the point.
  RequiredPermission(
    slug: 'charges',
    resource: 'Charges',
    access: 'Read',
    why: 'See in-person tips you tap on a card reader or phone.',
  ),
  RequiredPermission(
    slug: 'payment_links',
    resource: 'Payment Links',
    access: 'Write',
    why: 'Create and manage your tip link.',
  ),
  RequiredPermission(
    slug: 'products',
    resource: 'Products',
    access: 'Write',
    why: 'Create the "Tips" product behind the link.',
  ),
  RequiredPermission(
    slug: 'prices',
    resource: 'Prices',
    access: 'Write',
    why: 'Create the pay-what-you-want price for tips.',
  ),
];

/// What the key of an artist with an account needs on top: the app creates the
/// webhook through which Stripe reports tips to live.tips. A guest or a
/// profile without an account asks Stripe itself and has no webhook.
const kWebhookPermission = RequiredPermission(
  slug: 'webhook_endpoints',
  resource: 'Webhook Endpoints',
  access: 'Write',
  why: 'Let Stripe report your card tips to live.tips.',
);

List<RequiredPermission> requiredPermissions({required bool webhook}) =>
    [...kRequiredPermissions, if (webhook) kWebhookPermission];

/// The pages of the artist's Stripe dashboard where keys, webhooks and links
/// are managed. What was made in test mode is shown under `/test/` only.
String apiKeysDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('apikeys', livemode: livemode);
String webhooksDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('webhooks', livemode: livemode);
String paymentLinksDashboardUrl({required bool livemode}) =>
    stripeDashboardPage('payment-links', livemode: livemode);

String stripeDashboardPage(String page, {required bool livemode}) =>
    'https://dashboard.stripe.com/${livemode ? '' : 'test/'}$page';

/// Where Stripe reports a band's tips to: this and the connection's id.
const _kWebhookBase = 'https://tip.live.tips/stripe/webhook';

String stripeWebhookUrl(String connectionId) => '$_kWebhookBase/$connectionId';

/// [createKeyUrl] opens the dashboard's "create restricted key" form with the key name and
/// exactly the permissions above pre-selected. The artist still reviews
/// everything and clicks "Create key" in their own dashboard — we never see
/// the account. (Slugs verified by creating a key from this URL and
/// exercising it against the API.)
///
/// An unknown slug is ignored by the form rather than rejected, so a wrong one
/// fails quietly: the row simply arrives unticked, and the app's permission
/// check then names the missing row. That is the safety net behind
/// `rak_charge_read` — re-verify it in the dashboard the next time you open
/// this form.
String createKeyUrl({required bool webhook}) =>
    webhook ? '$kCreateKeyUrl&permissions[6]=rak_webhook_write' : kCreateKeyUrl;

const kCreateKeyUrl =
    'https://dashboard.stripe.com/apikeys/create?name=live.tips%20app'
    '&permissions[0]=rak_bucket_checkout_read'
    '&permissions[1]=rak_event_read'
    '&permissions[2]=rak_charge_read'
    '&permissions[3]=rak_bucket_payment_links_write'
    '&permissions[4]=rak_product_write'
    '&permissions[5]=rak_plan_write'
    '&thirdparty_integration_name=live.tips'
    '&thirdparty_integration_url=https%3A%2F%2Flive.tips';

const kProjectUrl = 'https://github.com/mekedron/live.tips';
