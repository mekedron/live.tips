import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/stripe_onboarding.dart';
import '../data/repository/firestore_repository.dart';
import '../data/stripe/stripe_catch_up.dart';
import '../data/stripe/stripe_clean_up.dart';
import '../data/stripe/stripe_client.dart';
import '../data/stripe/stripe_connector.dart';
import '../data/stripe/stripe_hook_api.dart';
import '../data/stripe/stripe_requests.dart';
import '../data/stripe/stripe_song_link_sync.dart';
import '../domain/song_request_settings.dart';
import '../domain/stripe_connection.dart';
import '../domain/stripe_leftovers.dart';
import '../domain/tip_jar.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'providers.dart';
import 'stripe_leftovers.dart';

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
        stillHere: () =>
            ref.mounted &&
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
  /// [StripeConnectException], or a [StripeApiException] whose message Stripe
  /// wrote for people.
  Future<StripeConnectResult> connect(
    String key, {
    required TipPageDraft draft,
    bool changeAccount = false,
  }) =>
      _inTurn(() async {
        final repo = _repo;
        if (repo == null) {
          throw const StripeConnectException(StripeConnectFailure.server);
        }
        final bandId = ref.read(appStateProvider).accountId;
        final StripeConnectResult result;
        try {
          result = await _connector(repo).connect(bandId, key.trim(),
              draft: draft, changeAccount: changeAccount);
        } finally {
          await _showLeftovers();
        }
        _known = (
          repo.readStripeConnection(bandId)?.connectionId,
          result.jar.paymentLinkId,
        );
        if (!_isOpen(bandId)) return result;
        state = StripeCheckVerdict.healthy;
        await publishKeys();
        return result;
      });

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
    if (result.changedAccount) await _moveSongLinks(bandId, result.leftLinks);
    if (result.newTipLink) await _pointTipPageAt(result.jar.url);
  }

  /// After a change of the Stripe account the songs get links in the new one.
  /// [left] are the links of the old one.
  Future<void> _moveSongLinks(String bandId, List<String> left) async {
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
    final app = ref.read(appStateProvider);
    if (app.accountId != bandId) return;
    await ref.read(appStateProvider.notifier).updateBand(app.band.copyWith(
        songRequests: next.copyWith(songs: outcome?.songs ?? next.songs)));
  }

  /// The card button of the fan page follows the tip link. Best effort: the
  /// page keeps the old address until the next change otherwise.
  Future<void> _pointTipPageAt(String? url) async {
    final app = ref.read(appStateProvider);
    final jar = app.relayJar;
    final secret = app.relaySecret;
    if (jar == null || secret == null) return;
    try {
      await ref.read(relayClientProvider).updateJar(
            jar: jar,
            secret: secret,
            artistName: app.displayName,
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

  /// Finishes an interrupted connect and repairs the webhook when it is
  /// broken, then hands the server what it missed. Failures are silent: the
  /// next start of the app or of a set tries again. False when Stripe or the
  /// server could not be asked.
  Future<bool> check() => _inTurn(() async {
        final repo = _repo;
        final app = ref.read(appStateProvider);
        final bandId = app.accountId;
        if (repo == null || app.demo || bandId.isEmpty) return true;
        if (!repo.isWarm) return false;
        try {
          final verdict = await _connector(repo).check(bandId);
          if (!_isOpen(bandId)) return true;
          _known = _nowIn(repo, bandId);
          await ref.read(appStateProvider.notifier).refreshStripe(
              keyWorks: verdict == StripeCheckVerdict.healthy);
          state = verdict;
          await publishKeys();
          if (verdict == StripeCheckVerdict.healthy) {
            unawaited(_afterCheck(repo, bandId));
          }
          return true;
        } catch (e) {
          debugPrint('stripe check: $e');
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
  bool fits(String bandId, String key) {
    final jar = ref.read(accountDataRepositoryProvider).readTipJar(bandId);
    return jar == null ||
        stripeKeyIsLive(key) == jar.livemode &&
            ref.read(localStoreProvider).readStripeDeviceState(bandId).unfitFor !=
                jar.paymentLinkId;
  }

  /// Writes into this device's entry for which bands it has a key that fits.
  Future<void> publishKeys() async {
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
    await ref.read(deviceRegistryProvider).publishStripeKeys(repo.uid, tails);
  }

  Future<void> removeKey() => _inTurn(() async {
        await ref.read(appStateProvider.notifier).removeStripeKey();
        state = null;
        await publishKeys();
      });

  // --- Leaving ---

  /// Disconnects the open band. With a working key the webhook and the links
  /// are removed at Stripe first; when Stripe cannot be reached nothing
  /// happens at all, and the error is thrown: [StripeTipLinkOff] when it was
  /// too late for that. Returns what stays there, held for the caller to show.
  Future<KeptLeftovers?> disconnect() => _inTurn(() async {
        final app = ref.read(appStateProvider);
        final repo = _repo;
        var left = const StripeLeftovers(bandName: '');
        var linkOff = false;
        final leftovers = ref.read(stripeLeftoversProvider.notifier);
        StripeLeavingAttempt? attempt;
        if (app.stripeOnServer) {
          // The server's key cleans up the webhook; the link goes first.
          final requests = ref.read(stripeRequestsFactoryProvider)();
          try {
            if (app.tipJar case final jar?) {
              await requests?.deactivatePaymentLink(jar.paymentLinkId);
              linkOff = requests != null;
            }
          } catch (_) {
          } finally {
            requests?.close();
          }
        } else if (repo != null) {
          final cleanUp = await cleanUpFor(app.accountId);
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
          stranded =
              await ref.read(appStateProvider.notifier).disconnectStripe();
        } catch (_) {
          if (attempt != null) await leftovers.unclear(attempt);
          if (linkOff) throw const StripeTipLinkOff();
          rethrow;
        }
        if (attempt != null) await leftovers.confirm(attempt);
        if (app.stripeOnServer && stranded.isNotEmpty) {
          left = StripeLeftovers(
              bandName: app.displayName,
              webhook: stranded.join(', '),
              livemode: !app.isTestMode);
        }
        final kept = left.isEmpty
            ? null
            : KeptLeftovers(
                attempt?.cleanUps.firstOrNull?.id ??
                    app.tipJar?.paymentLinkId ??
                    left.webhook ??
                    '',
                left,
                uid: repo?.uid);
        if (kept != null) await leftovers.hold(kept);
        await _afterDisconnect();
        return kept;
      });

  /// The steps after the server has disconnected the open band.
  Future<void> _afterDisconnect() async {
    await _pointTipPageAt(null);
    // Their links are gone; a later connect has to make new ones.
    final band = ref.read(appStateProvider).band;
    final songs = band.songRequests.songs;
    if (songs.any((song) => song.stripe != null)) {
      await ref.read(appStateProvider.notifier).updateBand(band.copyWith(
          songRequests: band.songRequests.copyWith(songs: [
        for (final song in songs) song.copyWith(stripe: null),
      ])));
    }
    _known = (null, null);
    state = null;
    await publishKeys();
  }

  // --- After a lost answer ---

  /// Finds out about the lists that were saved before a call whose answer never
  /// came. When the server did what it was asked, the rest of the work is done
  /// here, and what stays at Stripe is shown.
  Future<void> settleLeftovers() async {
    bool open(FirestoreRepository repo) => ref
        .read(stripeLeftoversProvider.notifier)
        .unconfirmed(repo.uid)
        .any((kept) => _changed(kept, _bandHere(repo, kept)));
    if (!ref.mounted) return;
    final repo = _repo;
    if (repo == null || !open(repo)) return;
    await _inTurn(() async {
      if (!ref.mounted || _repo != repo) return;
      final leftovers = ref.read(stripeLeftoversProvider.notifier);
      for (final kept in leftovers.unconfirmed(repo.uid)) {
        if (!_changed(kept, _bandHere(repo, kept))) continue;
        try {
          await _settle(repo, kept);
        } catch (e) {
          // Not known, or not finished: the next look tries again.
          debugPrint('stripe leftovers: ${e.runtimeType}');
        }
        if (!ref.mounted) return;
      }
      await leftovers.show();
    });
  }

  /// The band as this device remembers it. That can be old, so it only says
  /// whether the server is worth asking.
  StripeBand? _bandHere(FirestoreRepository repo, KeptLeftovers kept) {
    final id = kept.unconfirmed!.bandId;
    return repo.listBands().any((band) => band.id == id)
        ? (
            connection: repo.readStripeConnection(id),
            tipJar: repo.readTipJar(id),
            settings: repo.readBandSettings(id),
          )
        : null;
  }

  bool _changed(KeptLeftovers kept, StripeBand? band) =>
      _happened(kept, band) || _reconnected(kept, band);

  /// Whether [band] shows that the band let go of its Stripe account.
  static bool _happened(KeptLeftovers kept, StripeBand? band) {
    if (band == null) return true;
    final mark = kept.unconfirmed!;
    return mark.leaving == StripeLeaving.disconnect &&
        band.connection == null &&
        // A guest has no connection, only the tip link.
        (mark.connectionId != null || band.tipJar?.paymentLinkId != kept.id);
  }

  /// Whether the artist connected Stripe again after the try. The list is about
  /// things that are in use again, or that the new connection took care of.
  static bool _reconnected(KeptLeftovers kept, StripeBand? band) =>
      band?.connection != null &&
      band!.connection!.connectionId != kept.unconfirmed!.connectionId;

  Future<void> _settle(FirestoreRepository repo, KeptLeftovers kept) async {
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final mark = kept.unconfirmed!;
    // From the server: this device still remembers a band that is gone.
    final band = await repo.fetchStripeBand(mark.bandId);
    // A new try, or a sign-out, while the server was asked.
    if (!ref.mounted ||
        _repo != repo ||
        !leftovers.unconfirmed(repo.uid).any((now) => now.id == kept.id)) {
      return;
    }
    if (_reconnected(kept, band)) return leftovers.read([kept]);
    if (!_happened(kept, band)) return;

    final cleanUp = await _cleanUpOf(repo, kept);
    final left = await cleanUp.runAfterwards();
    if (band == null) await _forgetBand(mark.bandId);
    // Before anything is written to the band: a change of it is what makes the
    // app look again, and a write that fails must not go round in circles.
    await leftovers.settled(KeptLeftovers(kept.id, left,
        uid: mark.leaving == StripeLeaving.account ? null : kept.uid));
    if (band != null) await _finishDisconnect(repo, mark.bandId);
  }

  /// The rest of a disconnect that the server has already done.
  Future<void> _finishDisconnect(
      FirestoreRepository repo, String bandId) async {
    repo.noteStripeConnection(bandId, null);
    try {
      await repo.deleteApiKey(bandId);
    } catch (_) {
      // Locked keychain: the artist can disconnect again.
    }
    await repo.clearTipJar(bandId);
    if (!_isOpen(bandId)) return;
    await ref.read(appStateProvider.notifier).refreshStripe();
    await _afterDisconnect();
  }

  /// The band is gone, and its key goes from this device.
  Future<void> _forgetBand(String bandId) async {
    final local = ref.read(localStoreProvider);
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
      for (final kept
          in ref.read(stripeLeftoversProvider.notifier).unconfirmed(repo.uid))
        if (!ids.contains(kept.id)) await _cleanUpOf(repo, kept),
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
    final jar = repo?.readTipJar(bandId);
    final connection = repo?.readStripeConnection(bandId);
    if (repo == null || (connection != null && !connection.onDevices)) {
      // Nothing for this device to do: no account, or the server has the key
      // and cleans up itself.
      return StripeCleanUp(
          requests: null, all: StripeLeftovers(bandName: name));
    }
    final notes = ref.read(localStoreProvider).readStripeDeviceState(bandId);
    final songLinks =
        repo.readBandSettings(bandId).songRequests.stripeLinkTargets.keys;
    String? key;
    try {
      key = await repo.readApiKey(bandId);
    } catch (_) {
      // Locked keychain: as good as no key.
    }
    final open = ref.read(appStateProvider);
    final usable = key != null &&
        fits(bandId, key) &&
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

final stripeKeyProvider =
    NotifierProvider<StripeKeyController, StripeCheckVerdict?>(
        StripeKeyController.new);
