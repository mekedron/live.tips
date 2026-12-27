import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/stripe_onboarding.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../data/stripe/key_transfer.dart';
import '../data/stripe/stripe_catch_up.dart';
import '../data/stripe/stripe_clean_up.dart';
import '../data/stripe/stripe_client.dart';
import '../data/stripe/stripe_connector.dart';
import '../data/stripe/stripe_custody.dart';
import '../data/stripe/stripe_hook_api.dart';
import '../data/stripe/stripe_problem.dart';
import '../data/stripe/stripe_requests.dart';
import '../data/stripe/stripe_song_link_sync.dart';
import '../domain/device_kind.dart';
import '../domain/song_request_settings.dart';
import '../domain/stripe_connection.dart';
import '../domain/stripe_leftovers.dart';
import '../domain/tip_jar.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_leftovers.dart';
import 'venue_providers.dart';

/// Everything that is done with the Stripe key of an ACCOUNT's band on this
/// device: connecting it, checking it, handing missed tips to the server, and
/// leaving. A profile without an account uses none of this.
///
/// The state is what the last check found out about the open band, or null
/// while nothing is known.
class StripeKeyController extends Notifier<StripeCheckVerdict?> {
  /// One thing at a time: a check that ran into a connect would take its
  /// half-made endpoint for a broken one.
  Future<void> _last = Future.value();

  /// The connection and the tip link this device made or checked last, so that
  /// hearing of them through the account is not news ([connectionSeen]).
  (String?, String?) _known = (null, null);

  (String?, String?) _nowIn(FirestoreRepository repo, String bandId) => (
        repo.readStripeConnection(bandId)?.connectionId,
        repo.readTipJar(bandId)?.paymentLinkId,
      );

  @override
  StripeCheckVerdict? build() {
    // Not a watch: a rebuild would cut off whatever is under way.
    ref.listen(appStateProvider.select((s) => (s.accountId, s.demo)),
        (previous, next) => state = null);
    return null;
  }

  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Null for a profile without an account, which has no server to deal with.
  FirestoreRepository? get _repo {
    final repo = ref.read(accountDataRepositoryProvider);
    return repo is FirestoreRepository ? repo : null;
  }

  StripeHookApi _api(FirestoreRepository repo) =>
      StripeHookApi(ref.read(accountCallablesProvider)(repo.uid));

  StripeClient _client(String key) =>
      StripeClient(key, httpClient: ref.read(stripeHttpClientProvider)());

  StripeConnector _connector(FirestoreRepository repo) => StripeConnector(
        repo: repo,
        local: ref.read(localStoreProvider),
        api: _api(repo),
        clientFor: _client,
        guest: ref.read(artistKindProvider) == ArtistKind.guest,
        repairDelay: ref.read(stripeRepairDelayProvider),
        termsAccepted: repo.fetchTermsAccepted,
        stillHere: () =>
            ref.mounted &&
            !_leaving.contains(repo.uid) &&
            ref
                .read(accountsDirectoryProvider)
                .accounts
                .any((account) => account.id == repo.uid),
        afterConnect: _afterConnect,
      );

  bool _isOpen(String bandId) =>
      ref.mounted && ref.read(appStateProvider).accountId == bandId;

  // --- Connecting ---

  /// Makes [key] the open band's key on this device. Throws
  /// [StripeConnectException] or [StripeApiException].
  ///
  /// [termsLanguage] is the language of the acceptance line ([LegalNotice])
  /// beside the button. Pressing the button is then the acceptance, and it is
  /// on the server before anything else happens. Null means the line was not
  /// on screen, and nothing is recorded.
  Future<StripeConnectResult> connect(
    String key, {
    required TipPageDraft draft,
    bool changeAccount = false,
    String? termsLanguage,
  }) {
    // Taken before the wait: by the time it is over another band can be open.
    final repo = _repo;
    final bandId = ref.read(appStateProvider).accountId;
    final accepted = repo == null || termsLanguage == null
        ? null
        : ref
            .read(authControllerProvider.notifier)
            .recordTermsAcceptance(repo.uid, termsLanguage);
    return _inTurn(() async {
      if (repo == null || _repo != repo) {
        throw const StripeConnectException(StripeConnectFailure.server);
      }
      // Without a network the write waits for one. The device keeps the
      // acceptance, and the connector finds that the server lacks it.
      await accepted?.timeout(ref.read(termsWritePatienceProvider),
          onTimeout: () {});
      final StripeConnectResult result;
      try {
        result = await _connector(repo).connect(bandId, key.trim(),
            draft: draft, changeAccount: changeAccount);
      } on StripeConnectException catch (e) {
        // The artist did accept; it only has not reached the server.
        if (accepted != null && e.failure == StripeConnectFailure.terms) {
          throw const StripeConnectException(StripeConnectFailure.server);
        }
        rethrow;
      } finally {
        await _showLeftovers();
      }
      if (!_isOpen(bandId)) return result;
      _known = (
        repo.readStripeConnection(bandId)?.connectionId,
        result.jar.paymentLinkId,
      );
      state = StripeCheckVerdict.healthy;
      await publishKeys();
      return result;
    });
  }

  /// A band that went to another Stripe account may have left something in the
  /// old one, whatever became of the page the key was pasted on.
  Future<void> _showLeftovers() async {
    if (ref.mounted) await ref.read(stripeLeftoversProvider.notifier).show();
  }

  /// The steps after the band's new key is saved, also when they were cut off
  /// and the next check resumes them.
  Future<void> _afterConnect(
      String bandId, StripeConnectResult result) async {
    final notifier = ref.read(appStateProvider.notifier);
    if (!result.hadTipLink) await notifier.purgeSimulatedData(bandId);
    if (!_isOpen(bandId)) {
      if (!result.newTipLink) return;
      // Finished when the artist opens the band again.
      throw StateError('another band is open');
    }
    if (ref.read(appStateProvider).demo) notifier.exitDemo();
    if (result.newTipLink) await notifier.setTipJar(result.jar);
    await notifier.refreshStripe(keyWorks: true);
    if (result.changedAccount) {
      if (!_isOpen(bandId)) throw StateError('another band is open');
      await _moveSongLinks(bandId, result.leftLinks);
    }
    if (result.newTipLink) {
      await _pointTipPageAt(
          ref.read(accountDataRepositoryProvider), bandId, result.jar.url);
    }
  }

  /// After a change of the Stripe account the songs get links in the new one.
  /// [left] are the links of the old one.
  Future<void> _moveSongLinks(String bandId, List<String> left) async {
    final repo = ref.read(accountDataRepositoryProvider);
    final requests = ref.read(appStateProvider).band.songRequests;
    bool stays(SongEntry song) => !left.contains(song.stripe?.paymentLinkId);
    if (requests.songs.every(stays)) return;
    final next = requests.copyWith(songs: [
      for (final song in requests.songs)
        stays(song) ? song : song.copyWith(stripe: null),
    ]);
    SongLinkSyncOutcome? outcome;
    try {
      outcome = await syncSongLinks(previousSongs: const [], next: next);
    } catch (e) {
      debugPrint('stripe song links: ${e.runtimeType}');
    }
    await _saveSongs(
        repo, bandId, next.copyWith(songs: outcome?.songs ?? next.songs));
  }

  /// Saves the songs of [bandId], whichever band is open by now.
  Future<void> _saveSongs(AccountDataRepository repo, String bandId,
      SongRequestSettings songs) async {
    final next = repo.readBandSettings(bandId).copyWith(songRequests: songs);
    _isOpen(bandId) && !ref.read(appStateProvider).demo
        ? await ref.read(appStateProvider.notifier).updateBand(next)
        : await repo.saveBandSettings(bandId, next);
  }

  /// The card button of the band's fan page follows the tip link. Best effort:
  /// the page keeps the old address until the next change otherwise.
  Future<void> _pointTipPageAt(
      AccountDataRepository repo, String bandId, String? url) async {
    final jar = repo.readRelayJar(bandId);
    if (jar == null) return;
    try {
      final secret = await repo.readRelaySecret(bandId);
      if (secret == null) return;
      await ref.read(relayClientProvider).updateJar(
            jar: jar,
            secret: secret,
            artistName: _nameOf(repo, bandId),
            message: jar.message,
            stripeUrl: url,
          );
    } catch (_) {}
  }

  // --- Links ---

  /// Has to run before a tip link this device just created is saved or shown:
  /// the server counts only payments through links it knows. When that fails
  /// the fresh link is retired again and the error thrown.
  Future<void> announceTipLink(StripeRequests requests, TipJar jar) async {
    final repo = _repo;
    final app = ref.read(appStateProvider);
    if (repo == null || !app.stripeMoved) return;
    try {
      await _api(repo)
          .syncLinks(app.accountId, paymentLinkId: jar.paymentLinkId);
    } catch (_) {
      await requests.retireOrphan(jar);
      throw const StripeNetworkException('Could not reach live.tips.');
    }
  }

  /// Makes the band's song links at Stripe match [next]. Null when this device
  /// cannot change anything at Stripe.
  Future<SongLinkSyncOutcome?> syncSongLinks({
    required List<SongEntry> previousSongs,
    required SongRequestSettings next,
  }) async {
    final app = ref.read(appStateProvider);
    final requests = ref.read(stripeRequestsFactoryProvider)();
    if (requests == null) return null;
    final repo = _repo;
    try {
      return await StripeSongLinkSync(
        requests,
        announce: repo == null || !app.stripeMoved
            ? null
            : (links) => _api(repo)
                .syncLinks(app.accountId, requestLinks: links),
      ).sync(
        previousSongs: previousSongs,
        next: next,
        // Links are priced in the currency the editor showed the artist: the
        // number they typed must be the number the checkout charges.
        currency: app.relayJar?.currency ?? app.currency,
      );
    } finally {
      requests.close();
    }
  }

  // --- Checking ---

  /// Stripe answered [asked], which read or changed something for the band
  /// that was open. An answer about another band or an older key is dropped.
  void answered(StripeRequests asked, StripeProblem? problem) {
    if (!ref.mounted || ref.read(stripeRequestsProvider) != asked) return;
    final app = ref.read(appStateProvider.notifier);
    switch (problem) {
      case StripeProblem.dead:
        app.stripeKeyRefused(ref.read(appStateProvider).keyInUse);
      case null || StripeProblem.noPermission:
        app.stripeKeyAccepted();
      case StripeProblem.offline || StripeProblem.busy:
        break;
    }
  }

  /// Finishes an interrupted connect and repairs the webhook when it is
  /// broken, then hands the server what it missed. Failures are silent: the
  /// next start of the app or of a set tries again. False when Stripe or the
  /// server could not be asked. A key that Stripe refused is not asked about
  /// again.
  Future<bool> check() => _inTurn(() async {
        final repo = _repo;
        final app = ref.read(appStateProvider);
        final bandId = app.accountId;
        if (repo == null || app.demo || bandId.isEmpty) return true;
        if (!repo.isWarm) return false;
        // Then a refusal can be about the key that is not confirmed yet.
        var resumes = true;
        try {
          resumes = await repo.readPendingKey(bandId) != null;
          if (!resumes && app.stripeKeyTrouble == StripeKeyTrouble.dead) {
            return true;
          }
          final verdict = await _connector(repo).check(bandId);
          if (!_isOpen(bandId)) return true;
          _known = _nowIn(repo, bandId);
          await ref.read(appStateProvider.notifier).refreshStripe(
              keyWorks: verdict == StripeCheckVerdict.healthy ||
                  verdict == StripeCheckVerdict.needsPermission);
          if (!_isOpen(bandId)) return true;
          state = verdict;
          await publishKeys();
          if (verdict == StripeCheckVerdict.healthy) {
            unawaited(_afterCheck(repo, bandId));
          }
          return true;
        } catch (e) {
          debugPrint('stripe check: $e');
          if (!resumes &&
              _isOpen(bandId) &&
              stripeProblemOf(e) == StripeProblem.dead) {
            _known = _nowIn(repo, bandId);
            ref.read(appStateProvider.notifier).stripeKeyRefused(app.keyInUse);
            return true;
          }
          return false;
        } finally {
          await _showLeftovers();
        }
      });

  Future<void> _afterCheck(FirestoreRepository repo, String bandId) async {
    final connection = repo.readStripeConnection(bandId);
    if (connection == null) return;
    try {
      final connector = _connector(repo);
      if (connection.verified) {
        await connector.settle(bandId);
      } else {
        await connector.ping(bandId);
      }
    } catch (e) {
      debugPrint('stripe webhook test: $e');
    }
    await catchUp(repo, bandId);
  }

  /// The account reports this connection and this tip link for the open band.
  /// When another device made them, this one has to look whether its key still
  /// fits.
  void connectionSeen(String? connectionId, String? paymentLinkId) {
    if ((connectionId, paymentLinkId) == _known) return;
    unawaited(check());
  }

  /// Asks Stripe to report something and waits up to [patience] for the server
  /// to hear it. True once Stripe is known to reach the server.
  Future<bool> testConnection(
      {Duration patience = const Duration(seconds: 30)}) async {
    final repo = _repo;
    final bandId = ref.read(appStateProvider).accountId;
    if (repo == null) return false;
    bool verified() => repo.readStripeConnection(bandId)?.verified ?? false;

    final deadline = DateTime.now().add(patience);
    try {
      await _inTurn(() => _connector(repo).ping(bandId));
    } catch (e) {
      debugPrint('stripe webhook test: $e');
    }
    while (!verified() && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    unawaited(_finishTest(repo, bandId));
    return verified();
  }

  Future<void> _finishTest(FirestoreRepository repo, String bandId) async {
    if (!ref.mounted) return;
    try {
      await _connector(repo).settle(bandId);
    } catch (_) {
      // The next check tries again.
    }
    await catchUp(repo, bandId);
  }

  bool _catchingUp = false;

  @visibleForTesting
  Future<void> catchUp(FirestoreRepository repo, String bandId) async {
    if (_catchingUp || !ref.mounted) return;
    final local = ref.read(localStoreProvider);
    final connection = repo.readStripeConnection(bandId);
    final jar = repo.readTipJar(bandId);
    final key = await repo.readApiKey(bandId);
    final notes = local.readStripeDeviceState(bandId);
    if (connection == null ||
        !connection.onDevices ||
        jar == null ||
        key == null ||
        notes.unfitFor == jar.paymentLinkId) {
      return;
    }
    final band = repo.listBands().where((b) => b.id == bandId).firstOrNull;
    final since = notes.caughtUpToMs ?? band?.createdAtMs ?? 0;
    _catchingUp = true;
    final requests = StripeRequests(_client(key));
    try {
      final done = await StripeCatchUp(
        requests: requests,
        api: _api(repo),
        bandId: bandId,
        jar: jar,
        songLinks:
            repo.readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
      ).run(since: since);
      if (done == null) return;
      await local.saveStripeDeviceState(
          bandId,
          local.readStripeDeviceState(bandId).copyWith(caughtUpToMs: done));
    } catch (e) {
      debugPrint('stripe catch-up: ${e.runtimeType}');
    } finally {
      _catchingUp = false;
      requests.close();
    }
  }

  // --- The device entry ---

  /// Whether [key] is known not to be good for [bandId], like after the band
  /// went to another Stripe account. Such a key helps nobody, so neither this
  /// device nor another one may count on it.
  bool fits(String bandId, String key) => _fitsJar(
      bandId, key, ref.read(accountDataRepositoryProvider).readTipJar(bandId));

  bool _fitsJar(String bandId, String key, TipJar? jar) {
    return jar == null ||
        stripeKeyIsLive(key) == jar.livemode &&
            ref.read(localStoreProvider).readStripeDeviceState(bandId).unfitFor !=
                jar.paymentLinkId;
  }

  /// Writes into this device's entry for which bands it has a key that fits.
  /// [transfer] is the key transfer that brought one of them just now.
  Future<void> publishKeys({String? transfer}) async {
    final repo = _repo;
    if (repo == null) return;
    final secure = ref.read(secureStoreProvider);
    final tails = <String, String>{};
    try {
      for (final id in ref.read(localStoreProvider).readStripeKeyBands(repo.uid)) {
        final key = await secure.readDeviceKey(id);
        if (key != null && fits(id, key)) tails[id] = stripeKeyTail(key);
      }
    } catch (_) {
      return; // Locked keychain: what the entry says stands.
    }
    if (!ref.mounted) return;
    await ref.read(deviceRegistryProvider).publishStripeKeys(repo.uid, tails, transfer: transfer);
  }

  /// Removes the key of the band that is open now, whichever is open when the
  /// turn comes.
  Future<void> removeKey() {
    final repo = ref.read(accountDataRepositoryProvider);
    final bandId = ref.read(appStateProvider).accountId;
    return _inTurn(() async {
      await ref.read(appStateProvider.notifier).removeStripeKey(repo, bandId);
      if (_isOpen(bandId)) state = null;
      await publishKeys();
    });
  }

  // --- Between two devices ---

  /// The key of [bandId] on this device, if it works as far as this device
  /// knows. Null otherwise.
  Future<String?> workingKey(String bandId) async {
    String? key;
    try {
      key = await _repo?.readApiKey(bandId);
    } catch (_) {
      // Locked keychain: as good as no key.
    }
    return key == null || refused(bandId) || !fits(bandId, key) ? null : key;
  }

  /// Whether Stripe turned down the key of [bandId] on this device. Known for
  /// the open band only.
  bool refused(String bandId) {
    final open = ref.read(appStateProvider);
    return open.accountId == bandId &&
        open.stripeKeyTrouble == StripeKeyTrouble.dead;
  }

  /// Checks a key another device sent for [bandId] with [transfer] and saves
  /// it. Throws [StripeConnectException] or [StripeApiException] with nothing
  /// saved.
  Future<void> receive(String bandId, String key,
          {required String transfer}) =>
      _inTurn(() async {
        final repo = _repo;
        if (repo == null ||
            ref.read(artistKindProvider) != ArtistKind.signedIn ||
            ref.read(deviceKindProvider) == DeviceKind.venue) {
          throw const StripeConnectException(StripeConnectFailure.server);
        }
        await _connector(repo).adopt(bandId, key);
        if (_isOpen(bandId)) {
          _known = _nowIn(repo, bandId);
          await ref
              .read(appStateProvider.notifier)
              .refreshStripe(keyWorks: true);
          state = StripeCheckVerdict.healthy;
          unawaited(_afterCheck(repo, bandId));
        }
        // The other device waits for this entry. Without a network it is
        // written later, and the key is here all the same.
        unawaited(publishKeys(transfer: transfer));
      });

  // --- Leaving ---

  /// Disconnects band [bandId], and touches no other one: until this is done
  /// the artist can open another. With a working key the webhook and the links
  /// are removed at Stripe first; when Stripe cannot be reached nothing
  /// happens at all, and the error is thrown: [StripeTipLinkOff] when it was
  /// too late for that. Returns what stays there, held for the caller to show.
  Future<KeptLeftovers?> disconnect(String bandId) {
    final data = ref.read(accountDataRepositoryProvider);
    return _inTurn(() async {
      if (ref.read(accountDataRepositoryProvider) != data) {
        // Another account is open by now.
        throw const StripeNetworkException('Could not reach live.tips.');
      }
      final repo = data is FirestoreRepository ? data : null;
      final connection = data.readStripeConnection(bandId);
      final jar = data.readTipJar(bandId);
      var left = const StripeLeftovers(bandName: '');
      var linkOff = false;
      final leftovers = ref.read(stripeLeftoversProvider.notifier);
      StripeLeavingAttempt? attempt;
      final onServer = connection != null && !connection.onDevices;
      if (onServer) {
        // The server's key cleans up the webhook; the link goes first.
        final requests = repo == null
            ? null
            : ProxyStripeRequests(
                invoke: ref.read(accountCallablesProvider)(repo.uid),
                bandId: bandId,
                livemode: connection.livemode,
              );
        try {
          if (jar != null) {
            await requests?.deactivatePaymentLink(jar.paymentLinkId);
            linkOff = requests != null;
          }
        } catch (_) {
        } finally {
          requests?.close();
        }
      } else if (repo != null) {
        final cleanUp = await cleanUpFor(bandId);
        attempt = await leftovers.begin(StripeLeaving.disconnect, [cleanUp]);
        try {
          left = await cleanUp.run();
          await leftovers.narrow(attempt, left);
        } on StripeApiException catch (e) {
          await leftovers.refused(attempt);
          // Stripe turned the key down: that is another question.
          if (e.statusCode == 401 || !cleanUp.tipLinkOff) rethrow;
          throw const StripeTipLinkOff();
        } catch (_) {
          await leftovers.refused(attempt);
          if (cleanUp.tipLinkOff) throw const StripeTipLinkOff();
          rethrow;
        }
        linkOff = cleanUp.tipLinkOff;
      }
      final List<String> stranded;
      try {
        stranded = await ref
            .read(appStateProvider.notifier)
            .disconnectStripe(data, bandId);
      } catch (_) {
        if (attempt != null) await leftovers.unclear(attempt);
        if (linkOff) throw const StripeTipLinkOff();
        rethrow;
      }
      if (attempt != null) await leftovers.confirm(attempt);
      if (onServer && stranded.isNotEmpty) {
        left = StripeLeftovers(
            bandName: _nameOf(data, bandId),
            webhook: stranded.join(', '),
            livemode: connection.livemode);
      }
      final kept = left.isEmpty
          ? null
          : KeptLeftovers(
              attempt?.cleanUps.firstOrNull?.id ??
                  jar?.paymentLinkId ??
                  left.webhook ??
                  '',
              left,
              uid: repo?.uid);
      if (kept != null) await leftovers.hold(kept);
      await _afterDisconnect(data, bandId);
      return kept;
    });
  }

  /// What fans and the artist know the band as.
  static String _nameOf(AccountDataRepository repo, String bandId) =>
      [
        repo.listBands().where((band) => band.id == bandId).firstOrNull?.name,
        repo.readTipJar(bandId)?.displayName,
        repo.readRelayJar(bandId)?.artistName,
      ].map((name) => name?.trim() ?? '').firstWhere(
          (name) => name.isNotEmpty,
          orElse: () => '');

  /// The steps after the server has disconnected [bandId].
  Future<void> _afterDisconnect(
      AccountDataRepository repo, String bandId) async {
    await _pointTipPageAt(repo, bandId, null);
    // Their links are gone; a later connect has to make new ones.
    final band = repo.readBandSettings(bandId);
    final songs = band.songRequests.songs;
    if (songs.any((song) => song.stripe != null)) {
      await _saveSongs(
          repo,
          bandId,
          band.songRequests.copyWith(songs: [
            for (final song in songs) song.copyWith(stripe: null),
          ]));
    }
    if (_isOpen(bandId)) {
      _known = (null, null);
      state = null;
    }
    await publishKeys();
  }

  // --- After a lost answer ---

  /// What the last look at the server was about. Another look is worth it only
  /// when this device hears of a change, or when [settleLeftovers] is told to
  /// ask. Asking after every change of anything would go round in circles.
  String? _looked;

  /// The watch over a deletion that is under way, see [settleLeftovers].
  bool _watching = false;

  /// Finds out about the lists that were saved before a call whose answer never
  /// came, and looks only at the server for that: this device still remembers
  /// what is gone, and does not know what another one did.
  ///
  /// When the server did what it was asked, the rest of the work is done here,
  /// and what stays at Stripe is shown. While it has not, the lists follow what
  /// it has, and are dropped after a day.
  Future<void> settleLeftovers({bool ask = false}) async {
    if (!await _look(ask: ask) || _watching) return;
    // The bands go first and the account last, so the end can be near.
    _watching = true;
    try {
      for (var i = 0; i < 5; i++) {
        if (!ref.mounted) return;
        await Future<void>.delayed(ref.read(stripeRepairDelayProvider));
        if (!await _look(ask: true)) return;
      }
    } finally {
      _watching = false;
    }
  }

  /// True when an account that was to be deleted has no bands any more, but is
  /// still there.
  Future<bool> _look({required bool ask}) async {
    FirestoreRepository? worthIt() {
      if (!ref.mounted) return null;
      final repo = _repo;
      return repo == null ||
              _unconfirmed(repo).isEmpty ||
              !ask && _stripeOf(repo) == _looked
          ? null
          : repo;
    }

    final repo = worthIt();
    if (repo == null) return false;
    return _inTurn(() async {
      if (worthIt() != repo) return false;
      _looked = _stripeOf(repo);
      var emptied = false;
      try {
        emptied = await _settle(repo);
      } catch (e) {
        // Not known, or not finished: the next look tries again.
        _looked = null;
        debugPrint('stripe leftovers: ${e.runtimeType}');
      }
      if (ref.mounted) await ref.read(stripeLeftoversProvider.notifier).show();
      return emptied;
    });
  }

  List<KeptLeftovers> _unconfirmed(FirestoreRepository repo) =>
      ref.read(stripeLeftoversProvider.notifier).unconfirmed(repo.uid);

  /// The bands and what they have at Stripe, as this device knows them.
  String _stripeOf(FirestoreRepository repo) => [
        repo.uid,
        for (final band in repo.listBands()) ...[
          band.id,
          repo.readStripeConnection(band.id)?.connectionId,
          repo.readTipJar(band.id)?.paymentLinkId,
          ...repo
              .readBandSettings(band.id)
              .songRequests
              .stripeLinkTargets
              .keys,
        ],
      ].join(' ');

  Future<bool> _settle(FirestoreRepository repo) async {
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final bands = await repo.fetchStripeBands();
    final gone = bands.isEmpty &&
        _unconfirmed(repo).any(_ofAccount) &&
        !await repo.fetchAccountStands();
    // A sign-out while the server was asked. A new try is not among the lists.
    if (!ref.mounted || _repo != repo) return false;
    final now = DateTime.now();

    // Bands whose list is through. What [bands] says about them is old.
    final done = <String>{};
    for (final kept in _unconfirmed(repo)) {
      final mark = kept.unconfirmed!;
      if (kept.isAccountTry) continue;
      if (!bands.containsKey(mark.bandId)) {
        await _finish(repo, kept, bandGone: true);
      } else if (bands[mark.bandId]?.stripe case final band?
          when mark.leaving == StripeLeaving.disconnect) {
        final letGo = _letGo(kept, band);
        if (letGo == null) continue;
        if (letGo) {
          // Something changed since the server was read: another look.
          if (!await repo.clearDisconnectedTipJar(mark.bandId, kept.id)) {
            _looked = null;
            continue;
          }
          done.add(mark.bandId);
          await _finish(repo, kept, bandGone: false);
        } else {
          await leftovers.read([kept]);
        }
      }
    }

    if (gone) {
      await leaveAccount(repo.uid);
      return false;
    }
    final stands = [
      for (final kept in _unconfirmed(repo))
        if (kept.isAccountTry || bands.containsKey(kept.unconfirmed!.bandId))
          kept,
    ];
    await leftovers.read([
      for (final kept in stands)
        if (kept.unconfirmed!.agedAt(now)) kept,
    ]);
    await _followBands(repo, {
      for (final MapEntry(:key, :value) in bands.entries)
        if (!done.contains(key)) key: value,
    });
    return bands.isEmpty && _unconfirmed(repo).any(_ofAccount);
  }

  static bool _ofAccount(KeptLeftovers kept) =>
      kept.unconfirmed?.leaving == StripeLeaving.account;

  /// Whether [band], which the server has, shows that the disconnect of [kept]
  /// came through. False when Stripe is in use again, so that the list is about
  /// things that are in use, or that the new connection took care of. Null when
  /// nothing has changed since the try.
  static bool? _letGo(KeptLeftovers kept, StripeBand band) {
    final before = kept.unconfirmed!.connectionId;
    final link = band.tipJar?.paymentLinkId;
    if (link != null && link != kept.id) return false;
    if (band.connection case final connection?) {
      return connection.connectionId == before ? null : false;
    }
    // A guest has no connection, only the tip link.
    return before != null || link == null ? true : null;
  }

  /// The server did what [kept] was saved for.
  Future<void> _finish(FirestoreRepository repo, KeptLeftovers kept,
      {required bool bandGone}) async {
    final bandId = kept.unconfirmed!.bandId;
    final left = await (await _cleanUpOf(repo, kept)).runAfterwards();
    if (bandGone) await _forgetBand(repo, bandId);
    await ref.read(stripeLeftoversProvider.notifier).settled(KeptLeftovers(
        kept.id, left,
        uid: _ofAccount(kept) ? null : kept.uid));
    if (bandGone) return;
    repo.noteStripeConnection(bandId, null);
    try {
      await repo.deleteApiKey(bandId);
    } catch (_) {
      // Locked keychain: the artist can disconnect again.
    }
    if (_isOpen(bandId)) {
      await ref.read(appStateProvider.notifier).refreshStripe();
    }
    await _afterDisconnect(repo, bandId);
  }

  /// Accounts the app is leaving. A key that is being connected right now is
  /// not saved for them any more, or removed again.
  final _leaving = <String>{};

  /// The server did delete account [uid]: the app leaves it like after a normal
  /// deletion. Not [deleted]: the artist signed this device out of it.
  Future<void> leaveAccount(String uid, {bool deleted = true}) async {
    _leaving.add(uid);
    try {
      await _leaveAccount(uid, deleted);
    } finally {
      _leaving.remove(uid);
    }
  }

  Future<void> _leaveAccount(String uid, bool deleted) async {
    final local = ref.read(localStoreProvider);
    if (ref.read(accountsDirectoryProvider).activeAccountId == uid) {
      ref.read(accountClosingProvider.notifier).tell();
    }
    final wasOpen = await ref.read(leaveAccountProvider)(uid);
    if (deleted) await local.disownStripeLeftovers(uid);
    if (!ref.mounted) return;
    // With another account or profile open it would read as if that one were
    // gone. After a restart the account may not have been opened again.
    if (wasOpen ||
        ref.read(accountsDirectoryProvider).active.isLocal &&
            ref.read(appStateProvider).accounts.isEmpty) {
      ref
          .read((deleted ? accountGoneProvider : signedOutHereProvider).notifier)
          .tell();
    }
  }

  bool _forgetting = false;

  /// Bands that were deleted on another device: their keys go from this one.
  /// That this device does not see a band proves nothing. The server has to
  /// say so itself, and to take a write a moment later. It takes none once the
  /// deletion of the whole account has begun, which may stop half-way: there
  /// [DeletedAccounts] decides. A band somebody here still cleans up after, or
  /// plays with, is left for the next look.
  Future<void> forgetDeletedBands() async {
    final repo = _repo;
    if (repo == null || !repo.isWarm || _forgetting) return;
    final local = ref.read(localStoreProvider);
    Set<String> missing() {
      final here = {
        for (final band in repo.listBands()) band.id,
        for (final kept in _unconfirmed(repo)) kept.unconfirmed!.bandId,
      };
      return local.readStripeKeyBands(repo.uid).toSet().difference(here);
    }

    if (missing().isEmpty || ref.read(liveSessionProvider) != null) return;
    _forgetting = true;
    try {
      await _inTurn(() async {
        final bands = await repo.fetchStripeBands();
        final taken = await ref
            .read(deviceRegistryProvider)
            .touch(repo.uid)
            .timeout(const Duration(seconds: 10), onTimeout: () => false);
        if (!taken || !ref.mounted || _repo != repo) return;
        final gone = missing().difference(bands.keys.toSet());
        for (final id in gone) {
          await _forgetBand(repo, id);
          await local.forgetStripeKeyBand(repo.uid, id);
        }
        if (gone.isNotEmpty) await publishKeys();
      });
    } catch (e) {
      // Not known: the next look tries again.
      debugPrint('deleted bands: ${e.runtimeType}');
    } finally {
      _forgetting = false;
    }
  }

  /// Brings the lists of unfinished deletions up to date with [bands], which
  /// the server still has. Until they go, the artist can change everything.
  Future<void> _followBands(FirestoreRepository repo,
      Map<String, ({String name, StripeBand stripe})?> bands) async {
    final cleanUps = <String, StripeCleanUp>{};
    Future<StripeCleanUp> now(String id) async {
      final cleanUp = cleanUps[id] ??=
          await _cleanUpOfBand(repo, id, bands[id]!.name, bands[id]!.stripe);
      cleanUp.requests?.close(); // Nothing is cleaned up yet.
      return cleanUp;
    }

    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final open = _unconfirmed(repo);
    bool readable(KeptLeftovers kept) => bands[kept.unconfirmed!.bandId] != null;
    for (final kept in open) {
      if (kept.unconfirmed!.leaving == StripeLeaving.profile &&
          readable(kept)) {
        await leftovers
            .follow(kept, [kept], [await now(kept.unconfirmed!.bandId)]);
      }
    }
    final account =
        open.where((kept) => kept.isAccountTry).firstOrNull;
    if (account == null) return;
    final next = [
      for (final MapEntry(:key, :value) in bands.entries)
        if (value != null) await now(key),
    ];
    await leftovers.follow(account, [
      for (final kept in open)
        if (_ofAccount(kept) && readable(kept)) kept,
    ], next);
  }

  /// The band is gone from the account of [repo], and its key goes from this
  /// device, unless something else here has the band, too.
  Future<void> _forgetBand(FirestoreRepository repo, String bandId) async {
    final local = ref.read(localStoreProvider);
    if (local.bandsBesides(repo.uid).contains(bandId)) {
      return returnKey(ref, bandId, from: repo.uid);
    }
    try {
      await ref.read(secureStoreProvider).wipeAccount(bandId);
    } catch (_) {
      // Locked keychain: the next start tries again.
      await local.addPendingSecretWipe(bandId);
    }
    await local.wipeAccount(bandId);
  }

  Future<StripeCleanUp> _cleanUpOf(
      FirestoreRepository repo, KeptLeftovers kept) async {
    final mark = kept.unconfirmed!;
    String? key;
    if (mark.linkIds.isNotEmpty || mark.endpointIds.isNotEmpty) {
      try {
        key = await repo.readApiKey(mark.bandId);
      } catch (_) {
        // Locked keychain: as good as no key.
      }
    }
    return StripeCleanUp(
      requests: key == null ? null : StripeRequests(_client(key)),
      all: kept.left,
      endpointIds: mark.endpointIds,
      linkIds: mark.linkIds,
      bandId: mark.bandId,
      connectionId: mark.connectionId,
    );
  }

  /// [cleanUpFor] every band of the account, and for those that an earlier try
  /// to delete it may have taken already.
  Future<List<StripeCleanUp>> cleanUpsForAccount() async {
    final repo = _repo;
    if (repo == null) return const [];
    final cleanUps = [
      for (final band in repo.listBands()) await cleanUpFor(band.id),
    ];
    final ids = {for (final cleanUp in cleanUps) cleanUp.id};
    return [
      ...cleanUps,
      for (final kept in _unconfirmed(repo))
        if (!kept.isAccountTry && !ids.contains(kept.id))
          await _cleanUpOf(repo, kept),
    ];
  }

  /// What has to be removed at Stripe when [bandId] goes, together with the
  /// key that can do it when this device has one.
  Future<StripeCleanUp> cleanUpFor(String bandId) async {
    final repo = _repo;
    final name = repo
            ?.listBands()
            .where((band) => band.id == bandId)
            .firstOrNull
            ?.name ??
        '';
    if (repo == null) {
      return StripeCleanUp(
          requests: null, all: StripeLeftovers(bandName: name));
    }
    return _cleanUpOfBand(repo, bandId, name, (
      connection: repo.readStripeConnection(bandId),
      tipJar: repo.readTipJar(bandId),
      settings: repo.readBandSettings(bandId),
    ));
  }

  Future<StripeCleanUp> _cleanUpOfBand(FirestoreRepository repo, String bandId,
      String name, StripeBand band) async {
    final (:connection, tipJar: jar, :settings) = band;
    if (connection != null && !connection.onDevices) {
      // Nothing for this device to do: the server has the key and cleans up
      // itself.
      return StripeCleanUp(
          requests: null, all: StripeLeftovers(bandName: name));
    }
    final notes = ref.read(localStoreProvider).readStripeDeviceState(bandId);
    final songLinks = settings.songRequests.stripeLinkTargets.keys;
    String? key;
    try {
      key = await repo.readApiKey(bandId);
    } catch (_) {
      // Locked keychain: as good as no key.
    }
    final open = ref.read(appStateProvider);
    final usable = key != null &&
        _fitsJar(bandId, key, jar) &&
        !(open.accountId == bandId &&
            open.stripeKeyTrouble == StripeKeyTrouble.dead);
    final connectionId = connection?.connectionId;
    return StripeCleanUp(
      requests: usable ? StripeRequests(_client(key)) : null,
      all: StripeLeftovers(
        bandName: name,
        pageName: jar?.displayName,
        webhook: connectionId == null ? null : stripeWebhookUrl(connectionId),
        links: jar != null,
        songs: songLinks.length,
        livemode: connection?.livemode ?? jar?.livemode ?? true,
      ),
      endpointIds: {?connection?.endpointId, ...notes.staleEndpoints}.toList(),
      linkIds: [?jar?.paymentLinkId, ...songLinks],
      bandId: bandId,
      connectionId: connectionId,
    );
  }
}

/// A disconnect stopped after the tip link was switched off.
class StripeTipLinkOff implements Exception {
  const StripeTipLinkOff();
}

/// See [StripeConnector.repairDelay].
final stripeRepairDelayProvider =
    Provider<Duration>((ref) => const Duration(seconds: 3));

/// How long a connect waits for the acceptance of the terms to be written.
final termsWritePatienceProvider =
    Provider<Duration>((ref) => const Duration(seconds: 10));

/// Null where there is no account to move a key in.
final keyTransfersProvider = Provider<KeyTransfers?>((ref) {
  final db = ref.watch(firestoreProvider);
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (db == null || uid == null) return null;
  return KeyTransfers(
      db: db, uid: uid, registry: ref.watch(deviceRegistryProvider));
});

final stripeKeyProvider =
    NotifierProvider<StripeKeyController, StripeCheckVerdict?>(
        StripeKeyController.new);
