import '../../domain/stripe_leftovers.dart';
import 'stripe_client.dart';
import 'stripe_requests.dart';

/// A webhook by its id, which Stripe's API takes, and by its address, which
/// Stripe's own list shows.
typedef StripeWebhookAddress = ({String endpointId, String url});

/// Removes a band's webhook and deactivates its payment links. Everything it
/// needs is gathered beforehand, so it can run after the band is gone.
class StripeCleanUp {
  StripeCleanUp({
    required this.requests,
    required this.all,
    this.endpointIds = const [],
    this.linkIds = const [],
    this.bandId = '',
    this.connectionId,
    this.unmoved = false,
  });

  /// Null when this device has no key that could do it.
  final StripeRequests? requests;

  /// What there is, and so what stays when nothing can be done.
  final StripeLeftovers all;
  final List<String> endpointIds;
  final List<String> linkIds;

  /// Whose it is, and through which connection. That is empty for one of an
  /// earlier version, which has no id the app knows.
  final String bandId;
  final String? connectionId;

  /// The band has not moved: whether it has a webhook, only the server knows.
  final bool unmoved;

  bool get possible => requests != null;

  /// Once the server has named the webhook.
  StripeCleanUp withWebhook(StripeWebhookAddress webhook) => StripeCleanUp(
        requests: requests,
        all: all.withWebhook(webhook.url),
        endpointIds: {...endpointIds, webhook.endpointId}.toList(),
        linkIds: linkIds,
        bandId: bandId,
        connectionId: connectionId,
      );

  /// See [KeptLeftovers.id].
  String get id => linkIds.firstOrNull ?? all.webhook ?? '';

  /// The tip link sells nothing any more, wherever the rest has got to.
  bool get tipLinkOff => _tipLinkOff;
  bool _tipLinkOff = false;

  /// Returns what is left. Throws when Stripe cannot be reached or refuses the
  /// key.
  Future<StripeLeftovers> run() async {
    final requests = this.requests;
    if (requests == null) return all;
    var hookStays = false;
    var linksStay = false;
    try {
      for (final id in linkIds) {
        try {
          await requests.deactivatePaymentLink(id);
          if (all.links && id == linkIds.first) _tipLinkOff = true;
        } on StripeApiException catch (e) {
          if (e.isNotFound) continue;
          if (!e.isPermissionError) rethrow;
          linksStay = true;
        }
      }
      // Last: another device of the artist makes a missing webhook again while
      // the band is still connected.
      for (final id in endpointIds) {
        try {
          await requests.deleteWebhookEndpoint(id);
        } on StripeApiException catch (e) {
          if (!e.isPermissionError) rethrow;
          hookStays = true;
        }
      }
    } finally {
      requests.close();
    }
    return StripeLeftovers(
      bandName: all.bandName,
      pageName: all.pageName,
      webhook: hookStays ? all.webhook : null,
      links: linksStay,
      songs: linksStay ? all.songs : 0,
      livemode: all.livemode,
    );
  }

  /// After the band is gone there is nothing to go back to: whatever goes
  /// wrong, the artist is told what stays.
  Future<StripeLeftovers> runAfterwards() async {
    try {
      return await run();
    } catch (_) {
      return all;
    }
  }
}
