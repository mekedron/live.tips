import '../../domain/tip_jar.dart';
import 'stripe_hook_api.dart';
import 'stripe_requests.dart';

/// Reads the tips of a band back from Stripe and hands them to the server,
/// which stores each one once. It fills the gaps a webhook leaves: the time
/// before it existed, and the time it was broken.
class StripeCatchUp {
  StripeCatchUp({
    required this.requests,
    required this.api,
    required this.bandId,
    required this.jar,
    required this.songLinks,
    DateTime Function()? now,
    this.pause = const Duration(seconds: 20),
  }) : _now = now ?? DateTime.now;

  final StripeRequests requests;
  final StripeHookApi api;
  final String bandId;
  final TipJar jar;
  final Iterable<String> songLinks;
  final DateTime Function() _now;

  /// Between two attempts at tips the server is not ready for.
  final Duration pause;

  /// Stripe keeps events for 30 days. They say when a tip was paid; the lists
  /// only say when its checkout was opened.
  static const _eventDays = Duration(days: 29);

  /// How long after opening its checkout a tip may still be paid, generously.
  static const _margin = Duration(days: 2);
  static const _rounds = 4;

  /// Hands over everything paid from [since] on. Returns the moment up to
  /// which the server has it all, or null when it still waits for some of it.
  /// Throws when Stripe or the server cannot be reached.
  Future<int?> run({required int since}) async {
    final startedAt = _now();
    final eventsFrom =
        startedAt.subtract(_eventDays).millisecondsSinceEpoch;
    final from = since - _margin.inMilliseconds;

    // The lists say whose link was paid, the events say when. By id, so the
    // exact time of an event replaces the time of a list.
    final found = <String, StripeTipReport>{};
    await _readLists(found, from);
    await _readEvents(found, from < eventsFrom ? eventsFrom : from);

    final tips = found.values.toList()
      ..sort((a, b) => a.tip.createdAt.compareTo(b.tip.createdAt));
    for (var round = 0; tips.isNotEmpty && round < _rounds; round++) {
      if (round > 0) await Future<void>.delayed(pause);
      if (await api.catchUp(bandId, tips) == 0) tips.clear();
    }
    return tips.isEmpty ? startedAt.millisecondsSinceEpoch : null;
  }

  Future<void> _readEvents(
      Map<String, StripeTipReport> found, int fromMs) async {
    // Oldest first is not on offer: page back from the newest.
    String? cursor;
    for (;;) {
      final page = await requests.listTipEvents(
          createdGte: fromMs ~/ 1000, startingAfter: cursor);
      for (final event in page.events) {
        // An event does not say who made the link; the list did.
        final report = StripeTipReport.fromEvent(event);
        _add(found, report,
            _known(report) || found.containsKey(report?.tip.id));
      }
      if (!page.hasMore || page.events.isEmpty) return;
      cursor = page.events.last.id;
    }
  }

  Future<void> _readLists(
      Map<String, StripeTipReport> found, int fromMs) async {
    for (final path in const ['checkout/sessions', 'charges']) {
      String? cursor;
      for (;;) {
        final page = await requests.listPayments(path,
            createdGte: fromMs <= 0 ? 0 : fromMs ~/ 1000,
            startingAfter: cursor);
        for (final object in page.items) {
          final report =
              StripeTipReport.fromObject(object, checkout: path != 'charges');
          _add(found, report,
              _known(report) || (report?.tip.viaService ?? false));
        }
        if (!page.hasMore || page.items.isEmpty) break;
        cursor = page.items.last['id'] as String;
      }
    }
  }

  /// Only what can be a tip of live.tips leaves the device: a card tapped in
  /// person, or a checkout through a link live.tips made. The server decides
  /// whether it is one of this band.
  void _add(
      Map<String, StripeTipReport> found, StripeTipReport? report, bool ours) {
    if (report != null && ours) found[report.tip.id] = report;
  }

  bool _known(StripeTipReport? report) =>
      report != null &&
      (report.tip.inPerson ||
          report.paymentLinkId == jar.paymentLinkId ||
          songLinks.contains(report.paymentLinkId));
}
