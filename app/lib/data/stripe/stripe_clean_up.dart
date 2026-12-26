import 'stripe_client.dart';
import 'stripe_requests.dart';

/// What stays in the artist's Stripe account after a band let go of it.
class StripeLeftovers {
  const StripeLeftovers({
    required this.bandName,
    this.webhook,
    this.links = false,
    this.songs = 0,
    this.livemode = true,
  });

  final String bandName;

  /// The webhook's address, or its id at Stripe when that is all there is.
  final String? webhook;

  /// The tip link, and the links of this many songs.
  final bool links;
  final int songs;

  /// Where in the dashboard to look.
  final bool livemode;

  bool get isEmpty => webhook == null && !links;
}

/// Removes a band's webhook and deactivates its payment links. Everything it
/// needs is gathered beforehand, so it can run after the band is gone.
class StripeCleanUp {
  StripeCleanUp({
    required this.requests,
    required this.all,
    this.endpointIds = const [],
    this.linkIds = const [],
  });

  /// Null when this device has no key that could do it.
  final StripeRequests? requests;

  /// What there is, and so what stays when nothing can be done.
  final StripeLeftovers all;
  final List<String> endpointIds;
  final List<String> linkIds;

  bool get possible => requests != null;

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
