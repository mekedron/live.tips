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
    String? id,
  }) : _id = id;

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
  StripeCleanUp withWebhook(StripeWebhookAddress webhook) {
    final ids = {...endpointIds, webhook.endpointId}.toList();
    return StripeCleanUp(
      requests: requests,
      all: all.withWebhook(webhook.url, ids),
      endpointIds: ids,
      linkIds: linkIds,
      bandId: bandId,
      connectionId: connectionId,
      id: _id,
    );
  }

  /// See [KeptLeftovers.id].
  String get id => _id ?? linkIds.firstOrNull ?? all.webhook ?? '';
  final String? _id;

  /// The tip link, when it is among [linkIds].
  String? get _tipLink => all.linkList.isEmpty
      ? linkIds.firstOrNull
      : all.linkList
          .where((link) => link.song == null && linkIds.contains(link.id))
          .firstOrNull
          ?.id;

  /// The tip link sells nothing any more, wherever the rest has got to.
  bool get tipLinkOff => _tipLinkOff;
  bool _tipLinkOff = false;

  /// Returns what is left. Throws when Stripe cannot be reached or refuses the
  /// key. [onTipLinkOff] runs as soon as [tipLinkOff] is true.
  ///
  /// Stripe switches links off and deletes none, so a key that does not see the
  /// tip link is of another account, where the webhook cannot be found either.
  /// It touches nothing, and everything is left.
  Future<StripeLeftovers> run({Future<void> Function()? onTipLinkOff}) async {
    final requests = this.requests;
    if (requests == null) return all;
    final hooksStay = <String>{};
    final linksStay = {
      for (final link in all.linkList)
        if (link.inAccount) link.id,
    };
    final tipLink = _tipLink;
    try {
      for (final id in linkIds) {
        try {
          await requests.deactivatePaymentLink(id);
          if (all.links && id == tipLink) {
            _tipLinkOff = true;
            await onTipLinkOff?.call();
          }
        } on StripeApiException catch (e) {
          final refused = e.isPermissionError;
          if (!e.isNotFound && !refused) rethrow;
          if (id == tipLink &&
              !(refused && await _sees(requests, id))) {
            return all;
          }
          // Not found while the tip link was: it was made in another account,
          // and may still take money there.
          linksStay.add(id);
        }
      }
      // Last: another device of the artist makes a missing webhook again while
      // the band is still connected.
      for (final id in endpointIds) {
        try {
          await requests.deleteWebhookEndpoint(id);
        } on StripeApiException catch (e) {
          if (!e.isPermissionError) rethrow;
          hooksStay.add(id);
        }
      }
    } finally {
      requests.close();
    }
    var left = linksStay.isEmpty || all.linkList.isNotEmpty
        ? all.withLinks([
            for (final link in all.linkList)
              if (linksStay.contains(link.id)) link,
          ])
        : all; // Saved without the single links.
    left = hooksStay.isEmpty
        ? left.withoutWebhook()
        : left.withWebhookIds([
            for (final id in all.webhookIds)
              if (hooksStay.contains(id)) id,
          ]);
    return left;
  }

  /// Whether a key that may not change link [id] is of its account.
  static Future<bool> _sees(StripeRequests requests, String id) async {
    try {
      return await requests.linkVisible(id);
    } on StripeApiException catch (e) {
      if (e.isPermissionError) return false;
      rethrow;
    }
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
