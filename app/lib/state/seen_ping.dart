import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/relay/jar_claimer.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../domain/band_settings.dart';
import '../domain/relay_jar.dart';
import '../domain/song_request_settings.dart';
import '../domain/suggested_amounts.dart';
import '../domain/tip_jar.dart';
import 'old_tip_pages.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';

/// Tells the relay the artist is still around — at most once per 24 h per
/// band. The ping doubles as the jar's keep-alive (unused jars expire after
/// 90 days) and resets its unseen-tips marker.
class SeenPingService {
  static const gap = Duration(hours: 24);

  /// Whether [accountId]'s jar is due a ping — a pure prefs check, so the
  /// caller never touches the keychain for jars pinged within [gap].
  bool isDue({
    required LocalStore store,
    required String accountId,
    DateTime Function()? now,
  }) {
    final lastMs = store.readRelaySeenAt(accountId);
    if (lastMs == null) return true;
    final current = (now ?? DateTime.now)();
    return current.difference(DateTime.fromMillisecondsSinceEpoch(lastMs)) >=
        gap;
  }

  /// Once per [gap], re-pushes everything the band's page shows to the relay.
  /// This is the keep-alive (the update resets the 90-day timer of a page
  /// without an owner) AND a self-heal: a card link, its currency, the
  /// [suggestedAmounts] or the [songs] that failed to sync when they changed
  /// repair themselves on the next launch — no reprint, same link. A running
  /// set keeps its queue and its open requests.
  ///
  /// Every failure is swallowed and leaves the timestamp untouched, so the
  /// next launch/resume simply retries. When the relay reports the jar is
  /// gone (`not-found`) and [onRelinked] is supplied, a replacement jar is
  /// created from the same profile and handed back so the caller can persist
  /// it and warn the artist to reprint. With [replacesRefused] a page that
  /// refuses the secret for good counts as gone, too
  /// ([StripeKeyController.pageIsLost]).
  ///
  /// [wanted] is asked before each call: once it says no, nothing more is sent.
  /// [arrived] is asked when everything was sent: the day counts only if it
  /// agrees.
  Future<void> maybePing({
    required LocalStore store,
    required String accountId,
    required RelayJar jar,
    required String secret,
    required RelayClient client,
    required SongRequestSettings songs,
    TipJar? stripeLink,
    SuggestedAmounts? suggestedAmounts,
    Future<void> Function(RelayJar newJar, String newSecret)? onRelinked,
    bool replacesRefused = true,
    bool Function()? wanted,
    Future<bool> Function()? arrived,
    DateTime Function()? now,
  }) async {
    if (!isDue(store: store, accountId: accountId, now: now)) return;
    final nowMs = (now ?? DateTime.now)().millisecondsSinceEpoch;
    bool stopped() => !(wanted?.call() ?? true);
    if (stopped()) return;
    try {
      await client.updateJar(
        jar: jar,
        secret: secret,
        artistName: jar.artistName,
        message: jar.message,
        stripeLink: stripeLink,
        suggestedAmounts: () => suggestedAmounts,
      );
      if (stopped()) return;
      // After the currency of the page, which the prices have to fit. The
      // price of songs that are off can be one the page would refuse.
      await client.setJarRequests(
        jar: jar,
        secret: secret,
        config: songs.enabled
            ? requestsConfigWire(songs, page: jar)
            : kNoSongsWire,
      );
      if (stopped() || !(await arrived?.call() ?? true)) return;
      await store.writeRelaySeenAt(accountId, nowMs);
    } on RelayApiException catch (e) {
      // A gone jar or dead secret is the only thing worth recreating — an
      // `unauthenticated` (the call's sign-in), `invalid-argument` (rejected
      // profile) or `resource-exhausted` (rate limit) must NEVER trigger a
      // recreate, or a passing refusal would silently churn everyone's links.
      if (onRelinked != null &&
          !stopped() &&
          (e.isNotFound ||
              replacesRefused && StripeKeyController.pageIsLost(e))) {
        await _relink(store, accountId, jar, client, stripeLink,
            suggestedAmounts, onRelinked, arrived, nowMs);
      }
      // Otherwise swallow: retry on the next resume, timestamp untouched.
    } catch (_) {
      // Offline / timeout — retry on the next resume.
    }
  }

  Future<void> _relink(
    LocalStore store,
    String accountId,
    RelayJar jar,
    RelayClient client,
    TipJar? stripeLink,
    SuggestedAmounts? suggestedAmounts,
    Future<void> Function(RelayJar, String) onRelinked,
    Future<bool> Function()? arrived,
    int nowMs,
  ) async {
    try {
      final created = await client.createJar(
        artistName: jar.artistName,
        message: jar.message,
        currency: jar.currency,
        stripeLink: stripeLink,
        revolutUsername: jar.revolutUsername,
        mobilepayBoxId: jar.mobilepayBoxId,
        monzoUsername: jar.monzoUsername,
        suggestedAmounts: suggestedAmounts,
      );
      await onRelinked(created.jar, created.secret);
      if (!(await arrived?.call() ?? true)) return;
      await store.writeRelaySeenAt(accountId, nowMs);
    } catch (_) {
      // Recreate failed (offline, rate-limited) — try again next launch.
    }
  }
}

/// What a band's page is to show, and how to tell it.
typedef _Shown = ({
  RelayJar? page,
  String? secret,
  TipJar? link,
  BandSettings settings,
});

/// Invisible wrapper that fires [SeenPingService.maybePing] after launch and
/// on every return to the foreground — for EVERY band with a relay jar of the
/// open account, or of the profile without one, not just the active band, so
/// an idle band's fan page (and its printed QR posters) stays right and never
/// expires while the artist plays with another band. Uses the *stored* jars
/// (not the demo substitute) so real jars stay alive even while playing with
/// demo mode.
///
/// It also connects every page of the open account to its band as soon as the
/// page is known here: when the app opens, when a page is created, when a
/// profile has moved in. Until then the server queues the page's tips for an hour,
/// and nothing in an account reads that queue.
class RelayKeepalive extends ConsumerStatefulWidget {
  const RelayKeepalive({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RelayKeepalive> createState() => _RelayKeepaliveState();
}

class _RelayKeepaliveState extends ConsumerState<RelayKeepalive>
    with WidgetsBindingObserver {
  final _service = SeenPingService();

  /// One per page of the open account, by band and jar. A claim that failed
  /// for want of a network retries on its own.
  final _claimers = <String, JarClaimer>{};

  /// The bands whose page was refreshed, or tried, since the app came to the
  /// front. News from the account must not repeat what has just failed.
  final _tried = <String>{};

  /// What the page of each band of the open account got with its last refresh.
  final _told = <String, String>{};

  /// How long after its refresh a page is told again when news of its band
  /// arrives ([_overtaken]).
  static const _newsTakes = Duration(minutes: 10);

  /// Whose pages are being refreshed now, and whether there was news meanwhile.
  AccountDataRepository? _refreshing;
  bool _newsMeanwhile = false;

  /// How often a page is told in one turn when the band changes meanwhile.
  static const _mostTries = 3;

  late final LocalStore _local;

  /// The profiles that are only on this phone, for when an account is open.
  late final _here =
      LocalStoreRepository(_local, () => ref.read(secureStoreProvider));

  @override
  void initState() {
    super.initState();
    // Told by the store, because a move resumed at boot runs outside the
    // providers.
    _local = ref.read(localStoreProvider);
    _local.accountsRegistryChanges.addListener(_onNews);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshPages();
      _connectPages();
      _emptyOldPages();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _local.accountsRegistryChanges.removeListener(_onNews);
    _dropClaimers();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _tried.clear();
    _refreshPages();
    _emptyOldPages();
    // A refusal is not always for good: an overloaded server refuses too, and
    // a phone can keep the app open for weeks.
    _claimers.removeWhere((_, claimer) {
      if (claimer.refused) claimer.dispose();
      return claimer.refused;
    });
    for (final claimer in _claimers.values) {
      claimer.reconnectNow();
    }
    _connectPages();
  }

  void _onNews() {
    _connectPages();
    _refreshPages();
  }

  void _dropClaimers() {
    for (final claimer in _claimers.values) {
      claimer.dispose();
    }
    _claimers.clear();
  }

  Future<void> _connectPages() async {
    if (!mounted) return;
    // The repository, not the app state: it says whose bands these are, and
    // exists only while that account is the one the relay client signs as.
    final repo = ref.read(accountDataRepositoryProvider);
    if (repo is! FirestoreRepository) return;
    for (final band in repo.listBands()) {
      // A profile still on this device is being moved into the account, or the
      // move failed. The local profile cannot take a claimed page back, so the
      // page is connected once the move is through.
      if (_local.hasBand(band.id)) continue;
      final jar = repo.readRelayJar(band.id);
      if (jar == null) continue;
      final page = '${band.id}/${jar.jarId}';
      if (_claimers.containsKey(page)) continue;
      final secret = await repo.readRelaySecret(band.id);
      // The account can change during the read: its pages must never be
      // claimed by the next one.
      if (!mounted ||
          !identical(repo, ref.read(accountDataRepositoryProvider))) {
        return;
      }
      if (secret == null || _claimers.containsKey(page)) continue;
      final claimer = ref.read(jarClaimerFactoryProvider)(
          demo: false, jar: jar, secret: secret, bandId: band.id);
      if (claimer != null) _claimers[page] = claimer..start();
    }
  }

  void _emptyOldPages() => unawaited(ref.read(oldTipPagesProvider).empty());

  /// One page after the other, so that the artist's own changes come in between.
  Future<void> _refreshPages() async {
    if (!mounted) return;
    final repo = ref.read(accountDataRepositoryProvider);
    if (identical(repo, _refreshing)) {
      _newsMeanwhile = true;
      return;
    }
    _refreshing = repo;
    try {
      do {
        _newsMeanwhile = false;
        await _refreshPagesOf(repo);
        if (repo is FirestoreRepository) await _refreshPagesHere(repo);
      } while (_newsMeanwhile && _isOpen(repo));
    } finally {
      if (identical(repo, _refreshing)) _refreshing = null;
    }
  }

  Future<void> _refreshPagesOf(AccountDataRepository repo) async {
    // Offline there is nothing to do. The server's first word comes through
    // [repoRevisionProvider].
    if (repo is FirestoreRepository && !repo.serverAnswered) return;
    final app = ref.read(appStateProvider.notifier);
    await app.settleRelinkedPages(repo);
    if (!_isOpen(repo)) return;
    for (final band in repo.listBands()) {
      if (repo is FirestoreRepository && _local.hasBand(band.id)) continue;
      if (!await _refreshBand(repo, band.id)) return;
    }
  }

  /// False when [repo] is not open any more.
  Future<bool> _refreshBand(AccountDataRepository repo, String bandId) async {
    if (ref.read(pagesToTellProvider.notifier).take(bandId) ||
        _overtaken(repo, bandId)) {
      _tried.remove(bandId);
      await _local.clearRelaySeenAt(bandId);
      if (!_isOpen(repo)) return false;
    }
    if (repo.readRelayJar(bandId) == null ||
        !_service.isDue(store: _local, accountId: bandId) ||
        !_tried.add(bandId)) {
      return true;
    }
    try {
      await ref.read(stripeKeyProvider.notifier).changeTipPage(
          repo,
          bandId,
          (page, secret, link) =>
              _refreshPage(repo, bandId, page, secret, link));
    } catch (_) {
      // No answer from the account, or the band is gone. Its turn is over,
      // and the next launch/resume tries again.
    }
    return _isOpen(repo);
  }

  /// Whether the refresh put something older on the page of [bandId] than the
  /// band has. Another device that changes the currency tells the page first and
  /// the band after that. A refresh in between finds the old currency in the
  /// account, before and after it, and brings it back. The news of the band
  /// comes a moment later.
  bool _overtaken(AccountDataRepository repo, String bandId) {
    final told = _told[bandId];
    final seenAt = _local.readRelaySeenAt(bandId);
    if (told == null ||
        seenAt == null ||
        repo is! FirestoreRepository ||
        DateTime.now().millisecondsSinceEpoch - seenAt >
            _newsTakes.inMilliseconds) {
      return false;
    }
    return told !=
        _whatFansSee((
          page: repo.readRelayJar(bandId),
          secret: null,
          link: repo.readTipJar(bandId),
          settings: repo.readBandSettings(bandId),
        ));
  }

  /// The profiles that are only on this phone while account [open] is open: they
  /// have printed QR codes, too.
  Future<void> _refreshPagesHere(FirestoreRepository open) async {
    if (!_isOpen(open) || !open.isWarm) return;
    final here = _here;
    final inAccount = {for (final band in open.listBands()) band.id};
    for (final band in _local.bandsWorthKeeping()) {
      if (inAccount.contains(band.id)) continue;
      if (!await _refreshBand(here, band.id)) return;
    }
  }

  /// The account can change at any moment: its pages must never be told
  /// anything in the name of the next one.
  bool _isOpen(AccountDataRepository repo) {
    if (!mounted) return false;
    final open = ref.read(accountDataRepositoryProvider);
    return identical(repo, open) ||
        identical(repo, _here) && open is FirestoreRepository;
  }

  Future<void> _refreshPage(AccountDataRepository repo, String bandId,
      RelayJar? page, String? secret, TipJar? link) async {
    Future<_Shown> now() async {
      if (repo is! FirestoreRepository) {
        return (
          page: repo.readRelayJar(bandId),
          secret: secret,
          link: repo.readTipJar(bandId),
          settings: repo.readBandSettings(bandId),
        );
      }
      // The copy on this device can be from yesterday, or ahead of the server
      // by a change that it may refuse.
      final band = await repo.fetchTipPage(bandId);
      return (
        page: band.page,
        secret: band.secret ?? secret,
        link: band.link,
        settings: band.settings,
      );
    }

    if (!_isOpen(repo)) return;
    final keys = ref.read(stripeKeyProvider.notifier);
    var shown = await now();
    for (var tries = 1; tries <= _mostTries; tries++) {
      var changed = false;
      // An artist who saves something does not wait for more than the message
      // that is under way.
      bool wanted() => _isOpen(repo) && !keys.othersWait(repo);
      if (shown.page == null || shown.secret == null || !wanted()) break;
      final gone = shown.page!;
      final client = ref.read(relayClientProvider);
      await _service.maybePing(
        store: _local,
        accountId: bandId,
        jar: gone,
        secret: shown.secret!,
        client: keys.pageClient(repo, bandId),
        songs: shown.settings.songRequests,
        stripeLink: shown.link,
        suggestedAmounts: shown.settings.suggestedAmounts,
        wanted: wanted,
        // Another device may have changed the band and told the page meanwhile,
        // and what was sent here came after that.
        arrived: () async {
          if (!_isOpen(repo)) return false;
          final before = _whatFansSee(shown);
          shown = await now();
          changed = _whatFansSee(shown) != before;
          if (!changed) _told[bandId] = before;
          return !changed;
        },
        // An account's page refuses a session that has ended, or a secret that
        // is being replaced. The page is still there, and so is its QR code.
        replacesRefused: repo is! FirestoreRepository,
        onRelinked: (made, newSecret) async {
          // Its songs follow with the end of the turn.
          if (_isOpen(repo) &&
              await ref.read(appStateProvider.notifier).adoptRelinkedJar(
                  repo, bandId, made, newSecret,
                  gone: gone, wanted: () => _isOpen(repo))) {
            secret = newSecret;
            return;
          }
          await client.deleteJar(jarId: made.jarId, secret: newSecret);
          throw const BandGone();
        },
      );
      if (!changed) break;
    }
    // Its turn comes again after theirs.
    if (_isOpen(repo) &&
        keys.othersWait(repo) &&
        _service.isDue(store: _local, accountId: bandId)) {
      _tried.remove(bandId);
      _newsMeanwhile = true;
    }
  }

  static String _whatFansSee(_Shown shown) {
    final page = shown.page;
    return jsonEncode([
      // A page can have been replaced: its address is not the matter here.
      page?.copyWith(jarId: '', tipUrl: '', createdAtMs: 0).toJson(),
      shown.link?.toJson(),
      shown.settings.suggestedAmounts?.toJson(),
      shown.settings.songRequests.toJson(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountDataRepositoryProvider, (previous, next) {
      _dropClaimers();
      _tried.clear();
      _told.clear();
      _onNews();
      _emptyOldPages();
    });
    ref.listen(repoRevisionProvider, (previous, next) => _onNews());
    ref.listen(pagesToTellProvider, (previous, next) {
      if (next.isNotEmpty) _refreshPages();
    });
    ref.listen(appStateProvider.select((s) => s.relayJar?.jarId),
        (previous, next) => _connectPages());
    return widget.child;
  }
}
