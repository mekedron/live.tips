import '../../domain/tip.dart';
import '../repository/account_data_repository.dart';
import 'stripe_requests.dart';

/// Each of [tips] once, newest first.
List<Tip> newestFirst(Iterable<Tip> tips) =>
    {for (final tip in tips) tip.id: tip}.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

/// Reads the card tips of one band from Stripe, newest first.
///
/// Stripe lists the payments of the whole account, and an artist's bands may
/// share one. A link does not say whose it is, so a tip is left out only when
/// it surely belongs to another band: it came through a link that band has
/// now, or it is stored for that band and not for this one. Any other payment
/// stays, such as one through a link this band has replaced.
class BandTipReader {
  BandTipReader(
    this._requests, {
    required AccountDataRepository Function() repo,
    required this.bandId,
    required this.patience,
    required this.wanted,
  }) : _repo = repo;

  /// One [readMore] asks for at most this many pages.
  static const _maxPages = 5;

  /// The most Stripe gives at once.
  static const _bigPage = 100;

  final StripeRequests _requests;
  final AccountDataRepository Function() _repo;
  final String bandId;

  /// For each page.
  final Duration patience;

  /// Whether anybody still waits for the tips. Asked between two pages.
  final bool Function() wanted;

  final List<Tip> _read = [];
  final Map<String, String> _links = {};

  /// When Stripe was asked first.
  DateTime? _asked;

  /// A checkout page of Stripe expires after this time. The time of a tip is
  /// when its page was opened.
  static const _checkoutLife = Duration(hours: 24);

  /// The last payment read, whoever it was for.
  String? _cursor;

  bool get hasMore => _hasMore;
  bool _hasMore = true;

  /// Reads until the band has [count] more tips. It may stop earlier, with
  /// [hasMore] still true, when the other bands got very many.
  Future<void> readMore(int count) async {
    _asked ??= DateTime.now();
    final enough = tips.length + count;
    for (var page = 0; page < _maxPages && _hasMore; page++) {
      if (page > 0 && (!wanted() || tips.length >= enough)) return;
      final answer = await _requests.listTips(
        startingAfter: _cursor,
        limit: page == 0 ? count : _bigPage,
        patience: patience,
      );
      _read.addAll(answer.tips);
      _links.addAll(answer.links);
      _cursor = answer.cursor;
      _hasMore = answer.hasMore && answer.cursor != null;
    }
  }

  /// Puts what is new in Stripe above what was read, whose pages stay. When
  /// more came than one call may ask for, the list starts over with the newest.
  /// Changes nothing when it fails.
  Future<void> readNewer(int count) async {
    final known = {for (final tip in _read) tip.id};
    final fresh = <Tip>[];
    final links = <String, String>{};
    String? cursor;
    var hasMore = true;
    var met = false;
    for (var page = 0; page < _maxPages && hasMore && !met; page++) {
      if (page > 0 && !wanted()) return;
      final answer = await _requests.listTips(
        startingAfter: cursor,
        limit: page == 0 ? count : _bigPage,
        patience: patience,
      );
      fresh.addAll(answer.tips);
      links.addAll(answer.links);
      cursor = answer.cursor;
      hasMore = answer.hasMore && cursor != null;
      met = answer.tips.any((tip) => known.contains(tip.id));
    }
    if (met) {
      final ids = {for (final tip in fresh) tip.id};
      fresh.addAll(_read.where((tip) => !ids.contains(tip.id)));
    } else {
      _cursor = cursor;
      _hasMore = hasMore;
    }
    _read
      ..clear()
      ..addAll(fresh);
    _links.addAll(links);
  }

  /// What was read of this band, by what is known about the bands now. In an
  /// account the stored tips of another band arrive only after they were first
  /// asked for.
  List<Tip> get tips {
    final repo = _repo();
    final others = [
      for (final band in repo.listBands())
        if (band.id != bandId) band.id,
    ];
    if (others.isEmpty) return List.of(_read);
    final own = _linksOf(repo, bandId);
    final foreign = {for (final id in others) ..._linksOf(repo, id)};
    late final storedHere = _storedIds(repo, bandId);
    late final storedThere = {
      for (final id in others) ..._storedIds(repo, id),
    };
    bool isTheirs(Tip tip) {
      final link = _links[tip.id];
      if (own.contains(link)) return false;
      return foreign.contains(link) ||
          storedThere.contains(tip.id) && !storedHere.contains(tip.id);
    }

    return [
      for (final tip in _read)
        if (!isTheirs(tip)) tip,
    ];
  }

  /// [tips], and those of [stored] that can have come after Stripe's answer.
  /// Older ones Stripe left out for a reason: the key may be of another
  /// account than theirs, or their page is not read yet. A card-reader tip is
  /// never in Stripe's answer, so adding it here would only be for a day.
  List<Tip> withStored(List<Tip> stored) {
    final asked = _asked;
    if (asked == null) return tips;
    final read = {for (final tip in _read) tip.id};
    final oldest = _read.lastOrNull?.createdAt;
    var since = asked.subtract(_checkoutLife);
    if (oldest != null && oldest.isAfter(since)) since = oldest;
    final more = [
      for (final tip in stored)
        if (!tip.inPerson &&
            !read.contains(tip.id) &&
            !tip.createdAt.isBefore(since))
          tip,
    ];
    return more.isEmpty ? tips : newestFirst([...tips, ...more]);
  }

  static Set<String> _linksOf(AccountDataRepository repo, String bandId) => {
        ?repo.readTipJar(bandId)?.paymentLinkId,
        ...repo.readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
      };

  static Set<String> _storedIds(AccountDataRepository repo, String bandId) => {
        for (final tip in repo.readRelayHistory(bandId)) tip.id,
        for (final session in repo.readSessionHistory(bandId))
          for (final tip in session.tips) tip.id,
      };
}
