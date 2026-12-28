import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/song_request_settings.dart';
import '../../domain/tip.dart';
import '../../domain/tip_jar.dart';
import '../relay/relay_client.dart';
import 'stripe_client.dart';
import 'stripe_requests.dart';

/// Calls one of the server's Stripe callables and speaks the app's own error
/// language on the way back, so a screen handles a refusal from Stripe the
/// same way whoever held the key. The one exception passes through untouched:
/// the song-link cap, which [StripeSongLinkSync.isCapError] looks for.
Future<Map<String, dynamic>> callStripeCustody(
  CallableInvoker invoke,
  String name,
  Map<String, dynamic> args,
) async {
  try {
    return await invoke(name, args);
  } on FirebaseFunctionsException catch (e) {
    final details = e.details is Map ? e.details as Map : const {};
    if (details['reason'] == 'song-link-cap') rethrow;
    if (details['stripeStatus'] case final num status) {
      throw StripeApiException.fromStripe(
        statusCode: status.toInt(),
        message: e.message ?? '',
        code: details['stripeCode'] as String?,
        type: details['stripeType'] as String?,
        param: details['stripeParam'] as String?,
      );
    }
    throw switch (e.code) {
      'unavailable' ||
      'deadline-exceeded' =>
        StripeNetworkException(e.message ?? 'Stripe is unreachable.'),
      _ => StripeApiException(
          statusCode: e.code == 'resource-exhausted' ? 429 : 400,
          message: e.message ?? e.code,
          code: e.code,
        ),
    };
  } on StripeNetworkException {
    rethrow;
  } catch (_) {
    // callCallable lets anything that kept the call from landing through raw.
    throw const StripeNetworkException('Could not reach live.tips.');
  }
}

/// [StripeRequests] for a band whose key is sealed on the server: the same
/// operations, each one a named stripeProxy op. The shapes that come back are
/// Stripe's own, reduced to the fields the app reads, so everything above this
/// class — the live poller included — cannot tell the difference.
class ProxyStripeRequests implements StripeRequests {
  ProxyStripeRequests({
    required CallableInvoker invoke,
    required String bandId,
    this.livemode = true,
  })  : _invoke = invoke,
        _bandId = bandId;

  /// The mode of the key the server holds, for an answer that does not say.
  final bool livemode;

  final CallableInvoker _invoke;
  final String _bandId;

  Future<Map<String, dynamic>> _op(String op,
          [Map<String, dynamic> params = const {}]) =>
      callStripeCustody(_invoke, 'stripeProxy',
          {'bandId': _bandId, 'op': op, 'params': params});

  // The proxy refuses over-long text instead of cutting it, like the relay
  // (stripe-ops.ts DISPLAY_NAME_MAX, THANK_YOU_MAX, SONG_TITLE_MAX).
  static String _clamp(String s, int maxCodePoints) =>
      RelayClient.clampText(s, maxCodePoints, maxCodePoints * 4);

  @override
  StripeClient get client =>
      throw UnsupportedError('a sealed key has no client on the device');

  /// Everything about webhooks, and reading payments back, needs a key on the
  /// device. A band that uses this class has none.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('a sealed key does not do this');

  /// Nothing to close: every call is its own request.
  @override
  void close() {}

  @override
  Future<KeyCheckResult> checkKeyPermissions({bool webhook = false}) async =>
      KeyCheckResult(permissionChecksFromWire((await _op('checkKey'))['checks']));

  @override
  Future<TipJar> createTipJar({
    required String currency,
    required String displayName,
    required String thankYouMessage,
  }) async {
    final jar = await _op('createTipJar', {
      'currency': currency,
      'displayName': _clamp(displayName, 50),
      'thankYouMessage': _clamp(thankYouMessage, 200),
    });
    return TipJar(
      productId: jar['productId'] as String,
      priceId: jar['priceId'] as String,
      paymentLinkId: jar['paymentLinkId'] as String,
      url: jar['url'] as String,
      currency: currency,
      displayName: displayName,
      livemode: jar['livemode'] as bool? ?? livemode,
      thankYouMessage: thankYouMessage,
    );
  }

  @override
  Future<void> updateTipJarDetails({
    required String productId,
    required String paymentLinkId,
    required String displayName,
    required String thankYouMessage,
  }) =>
      _op('updateTipJarDetails', {
        'productId': productId,
        'paymentLinkId': paymentLinkId,
        'displayName': _clamp(displayName, 50),
        'thankYouMessage': _clamp(thankYouMessage, 200),
      });

  @override
  Future<void> deactivatePaymentLink(String paymentLinkId) =>
      _op('deactivatePaymentLink', {'paymentLinkId': paymentLinkId});

  @override
  Future<void> retireOrphan(TipJar jar) async {
    try {
      await deactivatePaymentLink(jar.paymentLinkId);
    } catch (_) {}
  }

  @override
  Future<StripeSongLink> createSongLink({
    required String songId,
    required String title,
    required int priceMinor,
    required String currency,
  }) async {
    final link = await _op('createSongLink', {
      'songId': songId,
      'title': _clamp(title, 60),
      'priceMinor': priceMinor,
      'currency': currency,
    });
    return StripeSongLink(
      productId: link['productId'] as String,
      priceId: link['priceId'] as String,
      paymentLinkId: link['paymentLinkId'] as String,
      url: link['url'] as String,
      priceMinor: priceMinor,
      title: title,
      currency: currency.toLowerCase(),
    );
  }

  /// The server has no operation that asks. A band whose key it holds keeps
  /// such a link until the key is on a device.
  @override
  Future<String?> linkCurrency(String paymentLinkId) async => null;

  @override
  Future<void> deactivateSongLink(String paymentLinkId) =>
      _op('deactivateSongLink', {'paymentLinkId': paymentLinkId});

  @override
  Future<void> renameSongProduct({
    required String productId,
    required String title,
  }) =>
      _op('updateSongLink',
          {'productId': productId, 'title': _clamp(title, 60)});

  @override
  Future<TipEventsPage> listTipEvents({
    String? endingBefore,
    String? startingAfter,
    int? createdGte,
    int limit = 100,
  }) async {
    final page = await _op('listEvents', {
      'endingBefore': ?endingBefore,
      'startingAfter': ?startingAfter,
      'createdGte': ?createdGte,
      'limit': limit,
    });
    return TipEventsPage(
      events: [
        for (final event in _maps(page['events']))
          TipEvent(
            id: event['id'] as String,
            created: (event['created'] as num?)?.toInt() ?? 0,
            type: event['type'] as String,
            object: _map(event['object']),
          ),
      ],
      hasMore: page['hasMore'] as bool? ?? false,
    );
  }

  @override
  Future<TipsPage> listTips({
    String? startingAfter,
    int limit = 25,
    Duration patience = const Duration(seconds: 20),
  }) =>
      _listTips(startingAfter, limit).timeout(patience);

  Future<TipsPage> _listTips(String? startingAfter, int limit) async {
    // The server drops unpaid sessions, so a page can come back empty with
    // more behind it. Step over such pages here.
    var cursor = startingAfter;
    for (var hop = 0;; hop++) {
      final page = await _op(
          'listTips', {'startingAfter': ?cursor, 'limit': limit});
      final sessions = _maps(page['sessions']).toList();
      final tips = [
        for (final session in sessions) Tip.fromCheckoutSession(session),
      ];
      final hasMore = page['hasMore'] as bool? ?? false;
      final next = page['nextCursor'] as String?;
      if (tips.isNotEmpty || !hasMore || next == null || hop >= 10) {
        return TipsPage(
          tips: tips,
          hasMore: hasMore,
          links: TipsPage.linksOf(sessions),
          cursor: next ?? tips.lastOrNull?.id,
        );
      }
      cursor = next;
    }
  }
}

List<PermissionCheck> permissionChecksFromWire(Object? raw) => [
      for (final check in _maps(raw))
        PermissionCheck(
          label: check['label'] as String? ?? '',
          ok: check['ok'] == true,
          detail: check['detail'] as String?,
        ),
    ];

/// jsonDecode's nested maps, typed the way the domain parsers cast them.
Map<String, dynamic> _map(Object? raw) =>
    raw is Map ? raw.cast<String, dynamic>() : const {};

Iterable<Map<String, dynamic>> _maps(Object? raw) =>
    raw is List ? raw.whereType<Map>().map(_map) : const [];
