import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/relay/jar_claimer.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../domain/relay_jar.dart';
import '../domain/song_request_settings.dart';
import '../domain/suggested_amounts.dart';
import '../domain/tip_jar.dart';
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
  /// it and warn the artist to reprint. With [replacesRefused] a dead secret
  /// (`unauthenticated` / `permission-denied`) counts as gone, too.
  ///
  /// [wanted] is asked before each call: once it says no, nothing more is sent.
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
            ? requestsConfigWire(songs, jarCurrency: jar.currency)
            : kNoSongsWire,
      );
      if (stopped()) return;
      await store.writeRelaySeenAt(accountId, nowMs);
    } on RelayApiException catch (e) {
      // A gone jar or dead secret is the only thing worth recreating — an
      // `invalid-argument` (rejected profile) or `resource-exhausted` (rate
      // limit) must NEVER trigger a recreate, or a transient server rule
      // would silently churn everyone's links.
      if (onRelinked != null &&
          !stopped() &&
          (e.isNotFound || replacesRefused && e.isAuthError)) {
        await _relink(store, accountId, jar, client, stripeLink,
            suggestedAmounts, onRelinked, nowMs);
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
      await store.writeRelaySeenAt(accountId, nowMs);
    } catch (_) {
      // Recreate failed (offline, rate-limited) — try again next launch.
    }
  }
}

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

  late final LocalStore _local;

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

  bool _isOnThisDevice(String bandId) =>
      _local.readAccountsRegistry()?.accounts.any((b) => b.id == bandId) ??
      false;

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
      if (_isOnThisDevice(band.id)) continue;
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

  /// Each page in a turn of its own, so that the artist's own changes come in
  /// between.
  Future<void> _refreshPages() async {
    if (!mounted) return;
    final repo = ref.read(accountDataRepositoryProvider);
    // Offline there is nothing to do. The server's first word comes through
    // [repoRevisionProvider].
    if (repo is FirestoreRepository && !repo.serverAnswered) return;
    for (final band in repo.listBands()) {
      if (repo is FirestoreRepository && _isOnThisDevice(band.id)) continue;
      if (repo.readRelayJar(band.id) == null ||
          !_service.isDue(store: _local, accountId: band.id) ||
          !_tried.add(band.id)) {
        continue;
      }
      try {
        await ref.read(stripeKeyProvider.notifier).changeTipPage(
            repo,
            band.id,
            (page, secret, link) =>
                _refreshPage(repo, band.id, page, secret, link));
      } catch (_) {
        // No answer from the account, or the band is gone. Its turn is over,
        // and the next launch/resume tries again.
      }
      if (!_isOpen(repo)) return;
    }
  }

  /// The account can change at any moment: its pages must never be told
  /// anything in the name of the next one.
  bool _isOpen(AccountDataRepository repo) =>
      mounted && identical(repo, ref.read(accountDataRepositoryProvider));

  Future<void> _refreshPage(AccountDataRepository repo, String bandId,
      RelayJar? page, String? secret, TipJar? link) async {
    if (!_isOpen(repo)) return;
    var settings = repo.readBandSettings(bandId);
    if (repo is FirestoreRepository) {
      // The copy on this device can be from yesterday, or ahead of the server
      // by a change that it may refuse.
      final now = await repo.fetchTipPage(bandId);
      if (!_isOpen(repo)) return;
      page = now.page;
      secret = now.secret ?? secret;
      link = now.link;
      settings = now.settings;
    }
    if (page == null || secret == null) return;
    final gone = page;
    final client = ref.read(relayClientProvider);
    await _service.maybePing(
      store: _local,
      accountId: bandId,
      jar: page,
      secret: secret,
      client: client,
      songs: settings.songRequests,
      stripeLink: link,
      suggestedAmounts: settings.suggestedAmounts,
      wanted: () => _isOpen(repo),
      // An account's page refuses a session that has ended, or a secret that
      // is being replaced. The page is still there, and so is its QR code.
      replacesRefused: repo is! FirestoreRepository,
      onRelinked: (made, newSecret) async {
        // Its songs follow with the end of the turn.
        if (_isOpen(repo) &&
            await ref.read(appStateProvider.notifier).adoptRelinkedJar(
                repo, bandId, made, newSecret,
                gone: gone, wanted: () => _isOpen(repo))) {
          return;
        }
        await client.deleteJar(jarId: made.jarId, secret: newSecret);
        throw const BandGone();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountDataRepositoryProvider, (previous, next) {
      _dropClaimers();
      _tried.clear();
      _onNews();
    });
    ref.listen(repoRevisionProvider, (previous, next) => _onNews());
    ref.listen(appStateProvider.select((s) => s.relayJar?.jarId),
        (previous, next) => _connectPages());
    return widget.child;
  }
}
