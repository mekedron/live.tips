import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/relay/jar_claimer.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/firestore_repository.dart';
import '../domain/relay_jar.dart';
import '../domain/suggested_amounts.dart';
import '../domain/tip_jar.dart';
import 'auth_providers.dart';
import 'new_flow.dart';
import 'providers.dart';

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

  /// Once per [gap], re-pushes the band's full profile to the relay. This is
  /// the keep-alive (the update resets the jar's 90-day timer server-side)
  /// AND a self-heal: [stripeLink] is re-sent every time, so a card link that
  /// failed to sync when it was first created (or changed) repairs itself on
  /// the next launch — no reprint, same link. The same goes for the
  /// [suggestedAmounts] and for the currency of the link.
  ///
  /// Every failure is swallowed and leaves the timestamp untouched, so the
  /// next launch/resume simply retries. When the relay reports the jar is
  /// gone (`not-found`) or the secret is dead (`unauthenticated` /
  /// `permission-denied`) and [onRelinked] is supplied,
  /// a replacement jar is created from the same profile and handed back so
  /// the caller can persist it and warn the artist to reprint.
  Future<void> maybePing({
    required LocalStore store,
    required String accountId,
    required RelayJar jar,
    required String secret,
    required RelayClient client,
    TipJar? stripeLink,
    SuggestedAmounts? suggestedAmounts,
    Future<void> Function(RelayJar newJar, String newSecret, String oldTipUrl)?
        onRelinked,
    DateTime Function()? now,
  }) async {
    if (!isDue(store: store, accountId: accountId, now: now)) return;
    final nowMs = (now ?? DateTime.now)().millisecondsSinceEpoch;
    try {
      await client.updateJar(
        jar: jar,
        secret: secret,
        artistName: jar.artistName,
        message: jar.message,
        stripeLink: stripeLink,
        suggestedAmounts: () => suggestedAmounts,
      );
      await store.writeRelaySeenAt(accountId, nowMs);
    } on RelayApiException catch (e) {
      // A gone jar or dead secret is the only thing worth recreating — an
      // `invalid-argument` (rejected profile) or `resource-exhausted` (rate
      // limit) must NEVER trigger a recreate, or a transient server rule
      // would silently churn everyone's links.
      if (onRelinked != null && (e.isNotFound || e.isAuthError)) {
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
    Future<void> Function(RelayJar, String, String) onRelinked,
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
      await onRelinked(created.jar, created.secret, jar.tipUrl);
      await store.writeRelaySeenAt(accountId, nowMs);
    } catch (_) {
      // Recreate failed (offline, rate-limited) — try again next launch.
    }
  }
}

/// Invisible wrapper that fires [SeenPingService.maybePing] once after launch
/// and on every return to the foreground — for EVERY band with a relay jar,
/// not just the active one, so an idle band's fan page (and its printed QR
/// posters) never expires while the artist plays with another band. Uses the
/// *stored* jars (not the demo substitute) so real jars stay alive even
/// while playing with demo mode.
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

  late final LocalStore _local;

  @override
  void initState() {
    super.initState();
    // Told by the store, because a move resumed at boot runs outside the
    // providers.
    _local = ref.read(localStoreProvider);
    _local.accountsRegistryChanges.addListener(_connectPages);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pingAll();
      _connectPages();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _local.accountsRegistryChanges.removeListener(_connectPages);
    _dropClaimers();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _pingAll();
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

  Future<void> _pingAll() async {
    final app = ref.read(appStateProvider);
    final store = ref.read(localStoreProvider);
    // Prefs first, keychain last: jars and seen-markers are cheap local
    // reads, so bands pinged within 24 h cost zero keychain roundtrips (the
    // keychain is the one store that prompts and fails transiently). Each
    // band gets its own try/catch — one locked read must not starve the
    // rest, or their public pages quietly expire at 90 days.
    final client = ref.read(relayClientProvider);
    // With an account open, the profiles that are only on this phone have
    // printed QR codes, too.
    final onlyHere = {
      if (ref.read(newFlowProvider) &&
          !ref.read(accountsDirectoryProvider).active.isLocal)
        for (final band in store.bandsWorthKeeping())
          if (!app.accounts.any((a) => a.id == band.id)) band.id,
    };
    for (final id in {for (final a in app.accounts) a.id, ...onlyHere}) {
      try {
        final jar = store.readRelayJar(id);
        if (jar == null) continue;
        if (!_service.isDue(store: store, accountId: id)) continue;
        final secret = id == app.accountId
            ? app.relaySecret
            : await ref.read(secureStoreProvider).readRelaySecret(id);
        if (secret == null) continue;
        await _service.maybePing(
          store: store,
          accountId: id,
          jar: jar,
          secret: secret,
          client: client,
          stripeLink: store.readTipJar(id),
          suggestedAmounts:
              store.readBandSettings(id).suggestedAmounts,
          onRelinked: (newJar, newSecret, oldUrl) async {
            // The replacement jar was born without the band's song-request
            // config — the profile createJar re-sends carries no requests
            // part. Re-push it best-effort, first: it needs only the fresh
            // jar + secret already in hand, and adoptRelinkedJar's
            // notice-refresh read trips riverpod's debug-only cycle assert
            // (relayLinkNoticeProvider watches appStateProvider), which in
            // a debug build would eat everything after it. A failure just
            // leaves a fan page without requests until the artist next
            // edits them — the publish_failed warning in the editor's own
            // seam covers that.
            final requests = store.readBandSettings(id).songRequests;
            if (requests.enabled || requests.songs.isNotEmpty) {
              try {
                await client.setJarRequests(
                  jar: newJar,
                  secret: newSecret,
                  config: requestsConfigWire(requests,
                      jarCurrency: newJar.currency),
                );
              } catch (_) {
                // Offline or refused — adopting the jar still matters more.
              }
            }
            await ref.read(appStateProvider.notifier).adoptRelinkedJar(
                id, newJar, newSecret, oldUrl,
                onlyHere: onlyHere.contains(id));
          },
        );
      } catch (_) {
        // Keychain hiccup or network failure — this band retries on the
        // next launch/resume.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountDataRepositoryProvider, (previous, next) {
      _dropClaimers();
      _connectPages();
    });
    ref.listen(repoRevisionProvider, (previous, next) => _connectPages());
    ref.listen(appStateProvider.select((s) => s.relayJar?.jarId),
        (previous, next) => _connectPages());
    return widget.child;
  }
}
