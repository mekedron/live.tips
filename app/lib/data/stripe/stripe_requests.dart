import '../../domain/song_request_settings.dart';
import '../../domain/tip.dart';
import '../../domain/tip_jar.dart';
import 'stripe_client.dart';

/// One `/v1/events` entry we care about, with its embedded `data.object`.
///
/// Two shapes ride this class, told apart by [type]: a Checkout Session (a tip
/// paid online through the QR link) and a Charge (a tip tapped in person). The
/// reader — [StripeTipSource] — must branch on [type] before touching
/// [object]; their fields overlap by name (`created`, `currency`, `livemode`)
/// but not by meaning, and the amount lives in different keys entirely.
class TipEvent {
  const TipEvent({
    required this.id,
    required this.created,
    required this.type,
    required this.object,
  });

  final String id;
  final int created;

  /// The Stripe event type, e.g. `checkout.session.completed`, `charge.succeeded`.
  final String type;

  /// `data.object`: a Checkout Session or a Charge, per [type].
  final Map<String, dynamic> object;

  /// True for the checkout.session.* family — an online tip through the link.
  bool get isCheckoutSession => type.startsWith('checkout.session.');
}

class TipEventsPage {
  const TipEventsPage({required this.events, required this.hasMore});

  /// Newest first, exactly as Stripe returns them.
  final List<TipEvent> events;
  final bool hasMore;
}

class TipsPage {
  const TipsPage({
    required this.tips,
    required this.hasMore,
    this.links = const {},
    this.cursor,
  });

  /// Newest first.
  final List<Tip> tips;
  final bool hasMore;

  /// Tip id → the id of the payment link it came through, if there was one.
  final Map<String, String> links;

  /// Where the next page starts: the last checkout Stripe gave, also when it
  /// is not among [tips].
  final String? cursor;

  /// Which payment link each of [sessions] came through. The link is an id or,
  /// expanded, an object.
  static Map<String, String> linksOf(Iterable<Object?> sessions) => {
        for (final session in sessions)
          if (session
              case {'id': final String id, 'payment_link': final link})
            if ((link is Map ? link['id'] : link) case final String linkId)
              id: linkId,
      };
}

class PermissionCheck {
  const PermissionCheck({
    required this.label,
    required this.ok,
    this.detail,
  });

  final String label;
  final bool ok;
  final String? detail;
}

class KeyCheckResult {
  const KeyCheckResult(this.checks);
  final List<PermissionCheck> checks;
  bool get allOk => checks.every((c) => c.ok);
}

class StripeWebhookEndpoint {
  const StripeWebhookEndpoint({
    required this.id,
    required this.url,
    required this.enabled,
    required this.events,
  });

  factory StripeWebhookEndpoint.fromJson(Map<String, dynamic> json) =>
      StripeWebhookEndpoint(
        id: json['id'] as String,
        url: json['url'] as String? ?? '',
        enabled: json['status'] != 'disabled',
        events: [
          for (final type in json['enabled_events'] as List? ?? const [])
            if (type is String) type,
        ],
      );

  final String id;
  final String url;
  final bool enabled;
  final List<String> events;

  /// Its address ends with the connection it reports to.
  bool reportsTo(String connectionId) => url.endsWith('/$connectionId');
  bool get hearsPing => events.contains('payment_link.updated');
  bool get hearsTips =>
      StripeRequests._tipEventTypes.every(events.contains);
}

/// Typed Stripe operations used by the app. Everything runs against the
/// artist's own account with their restricted key.
class StripeRequests {
  StripeRequests(this.client);

  final StripeClient client;

  /// A payment that does not say its mode has the key's.
  Map<String, dynamic> _withMode(Map<String, dynamic> object) =>
      {'livemode': client.livemode, ...object};

  /// Releases the HTTP client. Whoever built this instance calls it.
  void close() => client.close();

  /// The event types the live feed polls.
  ///
  /// The checkout.session.* pair covers tips paid online through the QR link.
  /// `charge.succeeded` covers the other observed path: a contactless tap the
  /// artist takes in person (Terminal reader, or Tap to Pay in Stripe's own
  /// Dashboard app). We watch the *Charge*, not the PaymentIntent, because the
  /// Charge is the object that carries `payment_method_details` — the
  /// `card_present` discriminator that tells a tap apart from a QR checkout —
  /// alongside the settled `amount` and `currency`. A PaymentIntent has
  /// neither: its payment-method detail sits on its `latest_charge`, which the
  /// event payload leaves unexpanded, so `payment_intent.succeeded` would force
  /// a second API call per tip *and* a second read permission. One event type,
  /// one object, everything we need.
  ///
  /// The catch, and the reason [StripeTipSource] is careful: a Checkout
  /// Session payment ALSO emits `charge.succeeded`. See the filter there — the
  /// card-present check is what keeps every QR tip counted exactly once.
  static const _tipEventTypes = [
    'checkout.session.completed',
    'checkout.session.async_payment_succeeded',
    'charge.succeeded',
  ];

  /// Verifies the key can do everything the app needs, without creating any
  /// objects. Write permissions are exercised for real on first use, where the
  /// caller names the missing one ([StripeApiException.resource]).
  ///
  /// The labels are the names of the rows in Stripe's own form. [webhook] adds
  /// the permission only a signed-in artist's key needs. Anything but a missing
  /// permission (a refused key, no network, an outage) says nothing about
  /// permissions and is thrown.
  Future<KeyCheckResult> checkKeyPermissions({bool webhook = false}) async {
    Future<PermissionCheck> probe(String label, String path) async {
      try {
        await client.get(path, query: {'limit': '1'});
        return PermissionCheck(label: label, ok: true);
      } on StripeApiException catch (e) {
        if (!e.isPermissionError) rethrow;
        return PermissionCheck(label: label, ok: false);
      }
    }

    return KeyCheckResult(await Future.wait([
      for (final MapEntry(key: path, value: label) in _permissionLabels.entries)
        if (webhook || path != _kWebhookEndpoints) probe(label, path),
    ]));
  }

  static const _kWebhookEndpoints = 'webhook_endpoints';

  /// A restricted key sees an event only if it may also read the object inside
  /// it, so the in-person tap feed (charge.succeeded) needs Charges on top of
  /// Events.
  static const _permissionLabels = {
    'checkout/sessions': 'Checkout Sessions',
    'events': 'Events',
    'charges': 'Charges and Refunds',
    'payment_links': 'Payment Links',
    'products': 'Products',
    'prices': 'Prices',
    _kWebhookEndpoints: 'Webhook Endpoints, Event Destinations',
  };

  /// The check list for a key that failed at creating something: reading was
  /// allowed, writing was not.
  static KeyCheckResult permissionsWithout(String? resource,
          {required bool webhook}) =>
      KeyCheckResult([
        for (final MapEntry(key: path, value: label)
            in _permissionLabels.entries)
          if (webhook || path != _kWebhookEndpoints)
            PermissionCheck(
                label: label, ok: path.split('/').first != resource),
      ]);

  /// Whether this key's Stripe account has [paymentLinkId]. Only a 404 says
  /// no: every other failure says nothing about the link and is thrown.
  Future<bool> linkVisible(String paymentLinkId) async =>
      await linkActive(paymentLinkId) != null;

  /// Whether fans can pay through [paymentLinkId]. Null when this key's Stripe
  /// account does not have it.
  Future<bool?> linkActive(String paymentLinkId) async {
    try {
      final link = await client.get('payment_links/$paymentLinkId');
      return link['active'] != false;
    } on StripeApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// One page of the account's payment links, newest first, those that are
  /// switched off included.
  Future<({List<String> ids, bool hasMore})> listPaymentLinks(
      {String? startingAfter}) async {
    final page = await client.get('payment_links', query: {
      'limit': '100',
      'starting_after': ?startingAfter,
    });
    return (
      ids: [
        for (final item in page['data'] as List? ?? const [])
          if (item case {'id': final String id}) id,
      ],
      hasMore: page['has_more'] as bool? ?? false,
    );
  }

  Future<void> activatePaymentLink(String paymentLinkId) async {
    await client.post('payment_links/$paymentLinkId', {'active': 'true'});
  }

  // --- The webhook endpoint through which Stripe reports to the server ---

  /// What the endpoint listens to for good, and the one extra event that a
  /// connection test needs ([ping]).
  static const _pingEventType = 'payment_link.updated';

  static Map<String, String> _enabledEvents(List<String> types) => {
        for (final (i, type) in types.indexed) 'enabled_events[$i]': type,
      };

  Future<({String id, String secret})> createWebhookEndpoint(String url) async {
    final endpoint = await client.post(_kWebhookEndpoints, {
      'url': url,
      // Pinned: the server reads one shape, whatever the account's default is.
      'api_version': StripeClient.apiVersion,
      'description':
          'live.tips — live tip feed (delete by disconnecting Stripe in the app)',
      'metadata[managed_by]': 'live.tips',
      ..._enabledEvents(const [..._tipEventTypes, _pingEventType]),
    });
    return (id: endpoint['id'] as String, secret: endpoint['secret'] as String);
  }

  /// Null when it does not exist (any more).
  Future<StripeWebhookEndpoint?> getWebhookEndpoint(String id) async {
    try {
      return StripeWebhookEndpoint.fromJson(
          await client.get('$_kWebhookEndpoints/$id'));
    } on StripeApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// All of the account's endpoints. Stripe allows 16 per mode.
  Future<List<StripeWebhookEndpoint>> listWebhookEndpoints() async {
    final page =
        await client.get(_kWebhookEndpoints, query: {'limit': '100'});
    return [
      for (final item in page['data'] as List? ?? const [])
        if (item is Map<String, dynamic>) StripeWebhookEndpoint.fromJson(item),
    ];
  }

  /// [testing] adds the event [ping] causes; without it the endpoint hears of
  /// tips only.
  Future<void> setWebhookEvents(String endpointId, {required bool testing}) =>
      client.post(
          '$_kWebhookEndpoints/$endpointId',
          _enabledEvents(
              [..._tipEventTypes, if (testing) _pingEventType]));

  Future<void> deleteWebhookEndpoint(String id) async {
    try {
      await client.delete('$_kWebhookEndpoints/$id');
    } on StripeApiException catch (e) {
      if (!e.isNotFound) rethrow;
    }
  }

  /// Changes a note on the tip link, so that Stripe reports the change through
  /// the webhook at once.
  Future<void> ping(String paymentLinkId) =>
      client.post('payment_links/$paymentLinkId', {
        'metadata[livetips_ping]': '${DateTime.now().millisecondsSinceEpoch}',
      });

  // --- Reading back what was paid ---

  /// One page of checkouts or card payments as Stripe returns them, newest
  /// first. [path] is `checkout/sessions` or `charges`.
  Future<({List<Map<String, dynamic>> items, bool hasMore})> listPayments(
    String path, {
    required int createdGte,
    String? startingAfter,
  }) async {
    final sessions = path != 'charges';
    final page = await client.get(path, query: {
      if (sessions) 'status': 'complete',
      if (sessions) 'expand[]': 'data.payment_link',
      'created[gte]': '$createdGte',
      'limit': '100',
      'starting_after': ?startingAfter,
    });
    return (
      items: [
        for (final item in page['data'] as List? ?? const [])
          if (item is Map<String, dynamic>) _withMode(item),
      ],
      hasMore: page['has_more'] as bool? ?? false,
    );
  }

  /// Creates Product → pay-what-you-want Price → Payment Link, all tagged
  /// with metadata so they're recognizable in the Stripe dashboard.
  Future<TipJar> createTipJar({
    required String currency,
    required String displayName,
    required String thankYouMessage,
  }) async {
    final product = await client.post('products', {
      'name': 'Tips — $displayName',
      'description':
          'Tips for a live performance, collected with the open-source '
          'live.tips app.',
      'metadata[managed_by]': 'live.tips',
    });

    final price = await client.post('prices', {
      'product': product['id'] as String,
      'currency': currency,
      'custom_unit_amount[enabled]': 'true',
      'metadata[managed_by]': 'live.tips',
    });

    final link = await client.post('payment_links', {
      'line_items[0][price]': price['id'] as String,
      'line_items[0][quantity]': '1',
      // `pay`, never `donate`. submit_type also picks the checkout hostname:
      // `donate` would put every artist's QR on donate.stripe.com behind a
      // "Donate" button. These are tips for a performance — a service — not
      // charitable donations, and Stripe treats those as different businesses
      // (charitable fundraising is approval-gated, and prohibited outside
      // AU/CA/GB/US). Priming an artist to describe their own account as
      // "donations" is how they get refused. See docs/onboarding/tips-not-donations.md.
      'submit_type': 'pay',
      'custom_fields[0][key]': 'nickname',
      'custom_fields[0][label][type]': 'custom',
      'custom_fields[0][label][custom]': 'Your name or nickname',
      'custom_fields[0][type]': 'text',
      'custom_fields[0][optional]': 'true',
      'custom_fields[1][key]': 'message',
      'custom_fields[1][label][type]': 'custom',
      'custom_fields[1][label][custom]': 'Leave a message',
      'custom_fields[1][type]': 'text',
      'custom_fields[1][optional]': 'true',
      'after_completion[type]': 'hosted_confirmation',
      'after_completion[hosted_confirmation][custom_message]': thankYouMessage,
      'metadata[managed_by]': 'live.tips',
    });

    return TipJar(
      productId: product['id'] as String,
      priceId: price['id'] as String,
      paymentLinkId: link['id'] as String,
      url: link['url'] as String,
      currency: currency,
      displayName: displayName,
      livemode: link['livemode'] as bool? ?? client.livemode,
      thankYouMessage: thankYouMessage,
    );
  }

  /// Edits an existing jar's display name and thank-you message in place —
  /// the product's name and the payment link's post-checkout message. Used
  /// when the currency is unchanged, so the link (and its QR) keep working;
  /// a currency change still needs a fresh price + link via [createTipJar].
  Future<void> updateTipJarDetails({
    required String productId,
    required String paymentLinkId,
    required String displayName,
    required String thankYouMessage,
  }) async {
    await client.post('products/$productId', {'name': 'Tips — $displayName'});
    await client.post('payment_links/$paymentLinkId', {
      'after_completion[type]': 'hosted_confirmation',
      'after_completion[hosted_confirmation][custom_message]': thankYouMessage,
    });
  }

  Future<void> deactivatePaymentLink(String paymentLinkId) async {
    await client.post('payment_links/$paymentLinkId', {'active': 'false'});
  }

  /// A jar made for a connect that then failed: its link must not stay live
  /// on the artist's account with nothing pointing at it. Best effort.
  Future<void> retireOrphan(TipJar jar) async {
    try {
      await deactivatePaymentLink(jar.paymentLinkId);
    } catch (_) {}
  }

  /// Creates one song's request objects (issue #64): Product → fixed Price →
  /// Payment Link with adjustable quantity 1–50 ("votes": `amount_total`
  /// arrives pre-multiplied, so no reader ever parses quantities). Parameter
  /// for parameter the call the server's stripeProxy `createSongLink` op
  /// makes with a cloud-custody key — including `pay`, never `donate` (see
  /// [createTipJar]) and the tip jar's nickname/message fields: a request is
  /// a tip with a song attached, and the stage shows the same name + message.
  ///
  /// Recognition asymmetry, stated honestly: the server-minted twin also
  /// stamps the link onto the band's `stripeConnections` doc, which is what
  /// lets the WEBHOOK attribute payments. That doc is server-custody
  /// (firestore.rules: `allow read, write: if false`) and no callable
  /// registers an app-minted mapping — so a link minted HERE is recognized
  /// only by the device poller (`StripeTipSource.songLinks`, fed from the
  /// band doc's [SongEntry.stripe] records). For a local-key band that is
  /// the whole story anyway: no connection doc means no webhook watches the
  /// account at all.
  Future<StripeSongLink> createSongLink({
    required String songId,
    required String title,
    required int priceMinor,
    required String currency,
  }) async {
    final product = await client.post('products', {
      'name': 'Request — $title',
      'metadata[managed_by]': 'live.tips',
      'metadata[song_id]': songId,
    });

    final price = await client.post('prices', {
      'product': product['id'] as String,
      'currency': currency,
      'unit_amount': '$priceMinor',
      'metadata[managed_by]': 'live.tips',
    });

    final link = await client.post('payment_links', {
      'line_items[0][price]': price['id'] as String,
      'line_items[0][quantity]': '1',
      'line_items[0][adjustable_quantity][enabled]': 'true',
      'line_items[0][adjustable_quantity][minimum]': '1',
      'line_items[0][adjustable_quantity][maximum]': '50',
      'submit_type': 'pay',
      'custom_fields[0][key]': 'nickname',
      'custom_fields[0][label][type]': 'custom',
      'custom_fields[0][label][custom]': 'Your name or nickname',
      'custom_fields[0][type]': 'text',
      'custom_fields[0][optional]': 'true',
      'custom_fields[1][key]': 'message',
      'custom_fields[1][label][type]': 'custom',
      'custom_fields[1][label][custom]': 'Leave a message',
      'custom_fields[1][type]': 'text',
      'custom_fields[1][optional]': 'true',
      'metadata[managed_by]': 'live.tips',
      'metadata[song_id]': songId,
    });

    return StripeSongLink(
      productId: product['id'] as String,
      priceId: price['id'] as String,
      paymentLinkId: link['id'] as String,
      url: link['url'] as String,
      priceMinor: priceMinor,
      title: title,
      currency: currency.toLowerCase(),
    );
  }

  /// What [paymentLinkId] charges in, in lower case. Null when nobody can say,
  /// like when this key's Stripe account does not have it.
  Future<String?> linkCurrency(String paymentLinkId) async {
    try {
      final link = await client.get('payment_links/$paymentLinkId');
      return (link['currency'] as String?)?.toLowerCase();
    } on StripeApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// Retires one song's link — it stops selling, its QR dies. The Product
  /// and Price stay behind (prices are immutable and products with payments
  /// can't be deleted anyway); the song's record is simply replaced or
  /// dropped by the caller.
  Future<void> deactivateSongLink(String paymentLinkId) =>
      deactivatePaymentLink(paymentLinkId);

  /// Renames a song link's product in place — the checkout page follows, the
  /// link and its QR keep working. Parity with the proxy's `updateSongLink`,
  /// and deliberately NOT what the editor sync uses for a title change: the
  /// stored record title is what attribution was minted for, so a rename
  /// that should reach the stage is deactivate + create, same as a price
  /// change.
  Future<void> renameSongProduct({
    required String productId,
    required String title,
  }) async {
    await client.post('products/$productId', {'name': 'Request — $title'});
  }

  /// Lists the [_tipEventTypes] success events, newest first.
  ///
  /// Pass [endingBefore] (an event id) to get only events newer than it, or
  /// [createdGte] for the first poll of a session. [startingAfter] pages back.
  Future<TipEventsPage> listTipEvents({
    String? endingBefore,
    String? startingAfter,
    int? createdGte,
    int limit = 100,
  }) async {
    final response = await client.get('events', query: {
      'types[]': _tipEventTypes,
      'limit': '$limit',
      'ending_before': ?endingBefore,
      'starting_after': ?startingAfter,
      if (createdGte != null) 'created[gte]': '$createdGte',
    });

    final events = <TipEvent>[];
    for (final item in (response['data'] as List? ?? const [])) {
      if (item is! Map<String, dynamic>) continue;
      final object = (item['data'] as Map<String, dynamic>?)?['object'];
      if (object is! Map<String, dynamic>) continue;
      final type = item['type'];
      if (type is! String) continue;
      events.add(TipEvent(
        id: item['id'] as String,
        created: (item['created'] as num?)?.toInt() ?? 0,
        type: type,
        object: _withMode(object),
      ));
    }
    return TipEventsPage(
      events: events,
      hasMore: response['has_more'] as bool? ?? false,
    );
  }

  /// Every completed tip in the account, newest first — the full history
  /// across *all* of the artist's payment links, not just the current one, so
  /// regenerating the link no longer wipes the history. Each session's
  /// `payment_link` is expanded so [Tip.viaService] can flag which
  /// payments actually came in through live.tips.
  Future<TipsPage> listTips({
    String? startingAfter,
    int limit = 25,
    Duration patience = const Duration(seconds: 20),
  }) async {
    final response = await client.get('checkout/sessions', query: {
      'status': 'complete',
      'expand[]': 'data.payment_link',
      'limit': '$limit',
      'starting_after': ?startingAfter,
    }, patience: patience);

    final data = response['data'] as List? ?? const [];
    final tips = <Tip>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;
      if (item['payment_status'] != 'paid') continue;
      tips.add(Tip.fromCheckoutSession(_withMode(item)));
    }
    return TipsPage(
      tips: tips,
      hasMore: response['has_more'] as bool? ?? false,
      links: TipsPage.linksOf(data),
      cursor: (data.lastOrNull as Map?)?['id'] as String?,
    );
  }
}
