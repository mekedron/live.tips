import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/tip.dart';
import '../relay/relay_client.dart' show RelayClient;
import 'stripe_client.dart' show StripeNetworkException;
import 'stripe_requests.dart' show TipEvent;

/// The server understood a call and said no.
class StripeHookRefusal implements Exception {
  const StripeHookRefusal(this.reason);

  /// `details.reason` of functions `stripe-hook.ts`, or the error code of a
  /// refusal without one.
  final String reason;

  @override
  String toString() => 'StripeHookRefusal($reason)';
}

/// The four callables of a band whose Stripe key is on the artist's devices.
/// None of them takes a key.
///
/// Throws [StripeHookRefusal], or [StripeNetworkException] when it is unknown
/// whether the server did anything.
class StripeHookApi {
  StripeHookApi(this._invoke);

  final Future<Map<String, dynamic>> Function(
      String name, Map<String, dynamic> args) _invoke;

  /// The server's limits (stripe-store.ts).
  static const maxLinks = 200;
  static const maxTips = 100;
  static const _songTitleMax = 60;

  Future<Map<String, dynamic>> _call(
      String name, Map<String, dynamic> args) async {
    try {
      return await _invoke(name, args);
    } on FirebaseFunctionsException catch (e) {
      final details = e.details;
      final reason = details is Map ? details['reason'] : null;
      if (reason is String) throw StripeHookRefusal(reason);
      const unknownOutcome = {
        'internal',
        'unknown',
        'unavailable',
        'deadline-exceeded',
        'cancelled',
      };
      if (!unknownOutcome.contains(e.code)) throw StripeHookRefusal(e.code);
    } catch (_) {
      // The call did not land, or its answer did not.
    }
    throw const StripeNetworkException('Could not reach live.tips.');
  }

  Future<HookReservation> reserve(String bandId) async {
    final answer = await _call('stripeHookReserve', {'bandId': bandId});
    final active = answer['active'];
    return HookReservation(
      connectionId: answer['connectionId'] as String,
      url: answer['url'] as String,
      replaces: answer['replaces'] as String?,
      activeId: active is Map ? active['connectionId'] as String? : null,
      activeEndpointId: active is Map ? active['endpointId'] as String? : null,
      activeReplacedEndpointId:
          active is Map ? active['replacedEndpointId'] as String? : null,
    );
  }

  /// Returns the endpoint this connection replaced, to be deleted at Stripe.
  Future<String?> activate({
    required String bandId,
    required String connectionId,
    required String? replaces,
    required String endpointId,
    required String signingSecret,
    required bool livemode,
    required String keyHint,
    required String? paymentLinkId,
    required StripeSongLinks requestLinks,
    required List<String> sharesAccountWith,
  }) async {
    final answer = await _call('stripeHookActivate', {
      'bandId': bandId,
      'connectionId': connectionId,
      'replaces': replaces,
      'endpointId': endpointId,
      'signingSecret': signingSecret,
      'livemode': livemode,
      'keyHint': keyHint,
      'paymentLinkId': paymentLinkId,
      'requestLinks': _wire(requestLinks),
      'sharesAccountWith': sharesAccountWith.take(100).toList(),
    });
    return answer['replacedEndpointId'] as String?;
  }

  /// Tells the server about links this device just created. Has to succeed
  /// before a fan can see one: the server counts only payments through links
  /// it knows.
  Future<void> syncLinks(String bandId,
          {String? paymentLinkId, StripeSongLinks requestLinks = const {}}) =>
      _call('stripeLinksSync', {
        'bandId': bandId,
        'paymentLinkId': ?paymentLinkId,
        if (requestLinks.isNotEmpty) 'requestLinks': _wire(requestLinks),
      });

  /// Hands over tips read from Stripe. Returns how many of them the server
  /// wants to see again later.
  Future<int> catchUp(String bandId, List<StripeTipReport> tips) async {
    var waiting = 0;
    for (var i = 0; i < tips.length; i += maxTips) {
      final answer = await _call('stripeCatchUp', {
        'bandId': bandId,
        'tips': [for (final tip in tips.skip(i).take(maxTips)) tip.toWire()],
      });
      waiting += [
        for (final result in answer['results'] as List? ?? const [])
          if (result is Map && result['status'] == 'waiting') result,
      ].length;
    }
    return waiting;
  }

  static Map<String, dynamic> _wire(StripeSongLinks links) => {
        for (final MapEntry(key: id, value: song)
            in links.entries.take(maxLinks))
          id: {
            'songId': song.songId,
            'title': RelayClient.clampText(
                song.title, _songTitleMax, _songTitleMax * 4),
          },
      };
}

/// Payment link id to the song it sells.
typedef StripeSongLinks = Map<String, ({String songId, String title})>;

class HookReservation {
  const HookReservation({
    required this.connectionId,
    required this.url,
    required this.replaces,
    this.activeId,
    this.activeEndpointId,
    this.activeReplacedEndpointId,
  });

  final String connectionId;

  /// Where Stripe has to report to.
  final String url;

  /// The band's connection at this moment, whichever kind.
  final String? replaces;

  /// The same connection when it is one of ours: a device that never saw the
  /// answer to its activation finds its own id here.
  final String? activeId;
  final String? activeEndpointId;
  final String? activeReplacedEndpointId;
}

/// A tip as `stripeCatchUp` takes it: the tip, plus when it was paid.
class StripeTipReport {
  const StripeTipReport({
    required this.tip,
    this.paymentLinkId,
    this.paidAtMs,
  });

  final Tip tip;
  final String? paymentLinkId;

  /// Known only from an event. A list says when the checkout was opened.
  final int? paidAtMs;

  /// Null for anything that is not a paid checkout through a payment link or
  /// a card tapped in person.
  static StripeTipReport? fromObject(Map<String, dynamic> object,
      {required bool checkout, int? paidAtMs}) {
    if (!checkout) {
      return Tip.isCardPresentCharge(object)
          ? StripeTipReport(
              tip: Tip.fromCardPresentCharge(object), paidAtMs: paidAtMs)
          : null;
    }
    if (object['payment_status'] != 'paid') return null;
    final link = object['payment_link'];
    final linkId = link is Map ? link['id'] : link;
    if (linkId is! String) return null;
    return StripeTipReport(
      tip: Tip.fromCheckoutSession(object),
      paymentLinkId: linkId,
      paidAtMs: paidAtMs,
    );
  }

  static StripeTipReport? fromEvent(TipEvent event) => fromObject(event.object,
      checkout: event.isCheckoutSession, paidAtMs: event.created * 1000);

  Map<String, dynamic> toWire() => {
        'id': tip.id,
        'paymentLinkId': paymentLinkId,
        'amountMinor': tip.amountMinor,
        'currency': tip.currency,
        'livemode': tip.livemode,
        'createdAtMs': tip.createdAt.millisecondsSinceEpoch,
        'paidAtMs': ?paidAtMs,
        'name': ?tip.name,
        'message': ?tip.message,
        'paymentIntentId': ?tip.paymentIntentId,
      };
}
