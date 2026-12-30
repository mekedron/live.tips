import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/stripe_onboarding.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../data/stripe/key_transfer.dart';
import '../data/stripe/stripe_catch_up.dart';
import '../data/stripe/stripe_clean_up.dart';
import '../data/stripe/stripe_client.dart';
import '../data/stripe/stripe_connector.dart';
import '../data/stripe/stripe_hook_api.dart';
import '../data/stripe/stripe_problem.dart';
import '../data/stripe/stripe_requests.dart';
import '../data/stripe/stripe_song_link_sync.dart';
import '../domain/band_settings.dart';
import '../domain/device_kind.dart';
import '../domain/other_copy.dart';
import '../domain/relay_jar.dart';
import '../domain/song_request_settings.dart';
import '../domain/stripe_connection.dart';
import '../domain/stripe_leftovers.dart';
import '../domain/tip_jar.dart';
import '../domain/tip_method.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'ended_account.dart';
import 'live_session_controller.dart';
import 'old_tip_pages.dart';
import 'profile_move.dart';
import 'providers.dart';
import 'shared_tip_page.dart';
import 'stripe_leftovers.dart';
import 'venue_providers.dart';

/// Everything that is done with the Stripe key of an ACCOUNT's band on this
/// device: connecting it, checking it, handing missed tips to the server, and
/// leaving. A profile without an account uses only what is under "Links" and
/// "Details".
///
/// The state is what the last check found out about the open band, or null
/// while nothing is known.
class StripeKeyController extends Notifier<StripeCheckVerdict?> {
  /// One thing at a time: a check that ran into a connect would take its
  /// half-made endpoint for a broken one. Each account has its own line, so that
  /// nothing of one that was left holds up the next. Nothing in a line waits for
  /// the database without a limit: offline it does not answer.
  final _last = <String, Future<void>>{};

  /// How many in each line have not ended.
  final _inLine = <String, int>{};

  /// The check of each account that is still in line. It is about the band that
  /// is open when its turn comes, so nobody needs a second one.
  final _checks = <String?, Future<bool>>{};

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

  /// The line is that of the account of [data], or of the open one.
  Future<T> _inTurn<T>(Future<T> Function() work,
      {AccountDataRepository? data}) {
    final of = data ?? _repo;
    final account = of is FirestoreRepository ? of.uid : '';
    final result = (_last[account] ?? Future.value()).then((_) => work());
    _inLine.update(account, (n) => n + 1, ifAbsent: () => 1);
    void ended(Object? _) => _inLine.update(account, (n) => n - 1);
    _last[account] = result.then(ended, onError: ended);
    return result;
  }

  /// Completes when nothing is under way for the profiles on this phone, which
  /// may still write to them after their page was closed.
  Future<void> localWorkDone() => _last[''] ?? Future.value();

  /// Whether something waits for the turn that runs now in the line of [data].
  bool othersWait(AccountDataRepository data) =>
      (_inLine[data is FirestoreRepository ? data.uid : ''] ?? 0) > 1;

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
        takesChanges: () => ref.mounted && !_ended(repo.uid),
        beforeLeaving: (bandId, jar, leaving) =>
            _pageLeaves(repo, bandId, jar, leaving),
        afterConnect: _afterConnect,
      );

  /// Whether the account of [data] is still on this device, and stays.
  bool _signedIn(AccountDataRepository data) =>
      ref.mounted &&
      (data is! FirestoreRepository ||
          !_leaving.contains(data.uid) &&
              ref.read(accountsDirectoryProvider).contains(data.uid));

  /// Whether the account of [data] can also take a change. Without that nothing
  /// new is made at Stripe, and nothing is switched off there.
  bool _takesChanges(AccountDataRepository data) =>
      _signedIn(data) && (data is! FirestoreRepository || !_ended(data.uid));

  /// Whether the sign-in of account [uid] has ended by itself: nothing of it can
  /// be saved until there is a new one.
  bool _ended(String uid) =>
      ref.read(endedAccountsProvider).any((account) => account.id == uid);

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
    // Before its turn: a disconnect that is being finished right now stops.
    final noted = repo == null
        ? null
        : ref
            .read(stripeLeftoversProvider.notifier)
            .connectingAgain(repo.uid, bandId);
    return _inTurn(() async {
      await noted;
      if (repo == null || _repo != repo) {
        throw const StripeConnectException(StripeConnectFailure.server);
      }
      // Without a network the write waits for one. The device keeps the
      // acceptance, and the connector finds that the server lacks it.
      await accepted?.timeout(ref.read(termsWritePatienceProvider),
          onTimeout: () {});
      // Before the account has the new link: from then on nobody can say it.
      ref.read(appStateProvider.notifier).noteSongCurrency(repo, bandId);
      final StripeConnectResult result;
      try {
        await _leaveOldLinks(repo, bandId, key.trim());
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
      await ref
          .read(stripeLeftoversProvider.notifier)
          .closeDisconnect(repo.uid, bandId);
      _showOffTipLinks();
      if (!_isOpen(bandId)) return result;
      _known = (
        repo.readStripeConnection(bandId)?.connectionId,
        result.jar.paymentLinkId,
      );
      state = StripeCheckVerdict.healthy;
      _askAgain();
      await publishKeys();
      return result;
    });
  }

  /// [connect] for a band of the profile without an account, which has no server
  /// to deal with. The tip link stays when [key] can see it, so that a printed
  /// QR code goes on working. When it cannot, only [changeAccount] goes on, with
  /// a new link ([connectWithoutAccount]).
  ///
  /// Nothing is saved before Stripe has accepted the key. Throws
  /// [StripeConnectException], [StripeApiException] or [BandGone].
  Future<StripeConnectResult> connectHere(
    String key, {
    required TipPageDraft draft,
    bool changeAccount = false,
  }) async {
    // Taken before the wait: by the time it is over another band can be open.
    final data = ref.read(accountDataRepositoryProvider);
    final bandId = ref.read(appStateProvider).accountId;
    final notifier = ref.read(appStateProvider.notifier);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final local = ref.read(localStoreProvider);
    final requests = StripeRequests(_client(key));
    try {
      final (:old, :fits, :oldKey) = await _inTurn(() async {
        if (data is FirestoreRepository || !notifier.hasBand(data, bandId)) {
          throw const BandGone();
        }
        final checks = await requests.checkKeyPermissions();
        if (!checks.allOk) {
          throw StripeConnectException(StripeConnectFailure.permissions,
              checks: checks);
        }
        final before = data.readTipJar(bandId);
        final old = before == null || before.isDemo ? null : before;
        final misfit = old == null
            ? null
            : await StripeConnector.misfitOf(requests, key, old);
        if (misfit != null && !changeAccount) {
          throw StripeConnectException(misfit);
        }
        String? oldKey;
        try {
          oldKey = await data.readApiKey(bandId);
        } catch (_) {
          // Locked keychain: then the new key cannot be saved either.
        }
        if (old == null || misfit != null) {
          return (old: old, fits: false, oldKey: oldKey);
        }
        // A disconnect that was cut off may have switched it off.
        if (await requests.linkActive(old.paymentLinkId) == false) {
          for (final id in data
              .readBandSettings(bandId)
              .songRequests
              .stripeLinkTargets
              .keys) {
            try {
              await requests.activatePaymentLink(id);
            } catch (_) {
              // The song goes without a card button, not the whole band.
            }
          }
          await requests.activatePaymentLink(old.paymentLinkId);
        }
        await notifier.connect(data, bandId, key);
        await local.endStripeTripOf(bandId);
        if (!notifier.hasBand(data, bandId)) throw const BandGone();
        await leftovers.closeDisconnect(null, bandId,
            link: old.paymentLinkId);
        _askAgain();
        return (old: old, fits: true, oldKey: oldKey);
      }, data: data);

      final made = fits
          ? null
          : await _connectWithNewLink(requests, data, bandId, key,
              draft: draft);
      if (made?.attempt case final attempt?) {
        await leftovers.unclear(attempt, ask: false);
      }
      // The fan page may still miss an earlier change of the Stripe account.
      final late =
          fits ? leftovers.linksOfOpenChanges(bandId) : const <String>{};
      final shown = made?.shown ??
          (late.isEmpty || await followTipLink(data, bandId, gone: late));
      // Opens the list of that change.
      if (late.isNotEmpty && shown) await leftovers.show();
      _showOffTipLinks();
      final oldTail = stripeKeyTail(oldKey ?? '');
      return StripeConnectResult(
        jar: made?.jar ?? old!,
        hadTipLink: old != null,
        newTipLink: made != null,
        oldKeyTail: oldTail.isEmpty || oldKey == key ? null : oldTail,
        oldKeyLive: oldKey == null ? null : stripeKeyIsLive(oldKey),
        pageHasOldLink: old != null && !shown,
      );
    } finally {
      requests.close();
    }
  }

  /// Makes [key] the key of band [bandId] of [data], which has no account, with a
  /// new tip link that says [draft]. [requests] works with [key], and the caller
  /// closes it. When this throws before the band has the link, the band is as it
  /// was. [BandGone] when it was deleted.
  ///
  /// With a key of the same Stripe account the songs keep their links. With one
  /// of another account all old links go off once the fan page has the new ones,
  /// except those a copy in an account uses ([_otherCopy]), and what may stay on
  /// is listed for the artist. While the page cannot be
  /// told they stay on, and the list follows ([StripeLeftoversNotifier.show]).
  ///
  /// The caller hands what is returned to [StripeLeftoversNotifier.unclear] once
  /// its page has closed: that opens the list.
  Future<StripeLeavingAttempt?> connectWithoutAccount(StripeRequests requests,
          AccountDataRepository data, String bandId, String key,
          {required TipPageDraft draft}) async =>
      (await _connectWithNewLink(requests, data, bandId, key, draft: draft))
          .attempt;

  /// [connectWithoutAccount]. `shown` is false while the fan page may still have
  /// the old links.
  Future<({StripeLeavingAttempt? attempt, TipJar jar, bool shown})>
      _connectWithNewLink(StripeRequests requests, AccountDataRepository data,
          String bandId, String key,
          {required TipPageDraft draft}) async {
    final app = ref.read(appStateProvider.notifier);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final jar = await requests.createTipJar(
      currency: draft.currency,
      displayName: draft.displayName,
      thankYouMessage: draft.thankYouMessage,
    );
    StripeLeavingAttempt? attempt;
    StripeCleanUp? old;
    var gone = const <String>[];
    try {
      // In one turn: a song that is getting its link right now has it with the
      // old key before, or with the new one after.
      await _inTurn(() async {
        if (!app.hasBand(data, bandId)) throw const BandGone();
        final had = data.readTipJar(bandId);
        final link = had == null || had.isDemo ? null : had.paymentLinkId;
        final songs =
            data.readBandSettings(bandId).songRequests.stripeLinkTargets.keys;
        // Songs can sell without a tip link, and tell the account as well.
        final known = link ?? songs.firstOrNull;
        if (known != null && !await requests.linkVisible(known)) {
          gone = [...songs];
          // Only the old key can switch the links of its account off. What may
          // stay on is saved before the new one takes its place.
          final cleanUp = await cleanUpFor(bandId, data: data);
          if (cleanUp.all.isEmpty) {
            cleanUp.requests?.close();
          } else {
            old = cleanUp;
            attempt = await leftovers
                .begin(StripeLeaving.disconnect, [cleanUp], newLink: jar);
          }
        } else if (link != null) {
          // It goes off once the band and its page have the new one, also after
          // a restart ([followTipLink]).
          await _noteReplacedLinks(bandId, [link]);
        }
        await app.connect(data, bandId, key);
        await ref.read(localStoreProvider).endStripeTripOf(bandId);
        if (!await app.setTipJar(data, bandId, jar)) throw const BandGone();
      }, data: data);
    } catch (e) {
      old?.requests?.close();
      // Unless the band has it, and only its name could not be saved.
      if (data.readTipJar(bandId)?.paymentLinkId != jar.paymentLinkId) {
        await requests.retireOrphan(jar);
        // The deletion of the band has a list of its own.
        if (attempt != null && e is! BandGone) {
          await leftovers.refused(attempt!, ask: false);
        }
      }
      if (attempt != null) await leftovers.unclear(attempt!, ask: false);
      rethrow;
    }

    final shown = await followTipLink(data, bandId, gone: gone);
    if (attempt != null && shown) {
      await leftovers.narrow(attempt!, await old!.runAfterwards());
      await leftovers.confirm(attempt!);
    } else {
      old?.requests?.close();
    }
    return (attempt: attempt, jar: jar, shown: shown);
  }

  /// The app was closed while band [bandId] of [data] changed its Stripe
  /// account. When it has the new key and still the link [replaces] of the old
  /// account ([leavesWith]), it gets [jar] now. False when it has the old key and goes on
  /// with that. Throws when Stripe does not say.
  Future<bool> takesNewLink(
          AccountDataRepository data, String bandId, TipJar jar,
          {required String replaces}) =>
      _inTurn(() async {
        if (!leavesWith(data, bandId, replaces)) return true;
        final key = await data.readApiKey(bandId);
        if (key == null) return false;
        final requests = StripeRequests(_client(key));
        try {
          if (await requests.linkVisible(replaces)) return false;
        } finally {
          requests.close();
        }
        return ref.read(appStateProvider.notifier).setTipJar(data, bandId, jar);
      }, data: data);

  /// A band that went to another Stripe account may have left something in the
  /// old one, whatever became of the page the key was pasted on.
  Future<void> _showLeftovers() async {
    if (ref.mounted) await ref.read(stripeLeftoversProvider.notifier).show();
  }

  /// Stripe took a key. The same one again changes nothing that Home watches,
  /// and an earlier refusal would stay there.
  void _askAgain() {
    if (ref.mounted) ref.invalidate(recentTipsProvider);
  }

  void _showOffTipLinks() {
    if (ref.mounted) {
      ref.read(appStateProvider.notifier).refreshOffTipLinks();
    }
  }

  /// The steps after the band's new key is saved, also when they were cut off
  /// and the next check resumes them. False when the database did not confirm
  /// all of them.
  Future<bool> _afterConnect(
      String bandId, StripeConnectResult result) async {
    final notifier = ref.read(appStateProvider.notifier);
    var confirmed = true;
    if (!result.hadTipLink) {
      confirmed = await answeredSoon(notifier.purgeSimulatedData(bandId));
    }
    if (!_isOpen(bandId)) {
      if (!result.newTipLink) return confirmed;
      // Finished when the artist opens the band again.
      throw StateError('another band is open');
    }
    if (ref.read(appStateProvider).demo) notifier.exitDemo();
    if (result.newTipLink) {
      confirmed = await answeredSoon(notifier.setTipJar(
              ref.read(accountDataRepositoryProvider), bandId, result.jar)) &&
          confirmed;
    }
    await notifier.refreshStripe(keyWorks: true);
    if (result.newTipLink) {
      final repo = ref.read(accountDataRepositoryProvider);
      await _pointTipPageAt(repo, bandId, result.jar);
      confirmed = await _dropSongLinks(repo, bandId, result.leftLinks) &&
          confirmed;
      // After this turn: the artist waits for the connect, not for the songs.
      unawaited(_makeSongLinks(repo, bandId));
    }
    return confirmed;
  }

  /// The songs of band [bandId] of [data] that take cards get the links they
  /// lack, and then the tip page shows them. It has none for them after a
  /// connect. Nobody waits for this, and nobody is told when it fails: the next
  /// save of the songs tries again. When it was cut off before the page had
  /// them, the next [check] goes on with it.
  Future<void> _makeSongLinks(AccountDataRepository data, String bandId) async {
    bool lacks(SongEntry song) => song.stripe == null;
    final local = ref.read(localStoreProvider);
    final songs = data.readBandSettings(bandId).songRequests.songs;
    final lacking = songs.any(lacks);
    if (!_sellsByCard(data, bandId) ||
        !lacking &&
            !local.readStripeDeviceState(bandId).makingSongLinks) {
      return;
    }
    Future<void> note(bool making) => local.saveStripeDeviceState(
        bandId,
        local
            .readStripeDeviceState(bandId)
            .copyWith(makingSongLinks: making));
    try {
      // In line: until then the connect writes there, too.
      await _inTurn(() => note(true), data: data);
      if (lacking) {
        final key = await data.readApiKey(bandId);
        if (key == null || !_takesChanges(data)) return;
        final outcome =
            await syncSongLinks(StripeRequests(_client(key)), data, bandId);
        if (outcome?.offline ?? false) return;
        if (outcome == null || outcome.songs.every(lacks)) {
          if (_signedIn(data)) await note(false);
          return;
        }
      }
      await _inTurn(() async {
        if (!_takesChanges(data)) return;
        await _publishSongs(data, bandId);
        await note(false);
      }, data: data);
    } catch (e) {
      debugPrint('stripe song links: ${e.runtimeType}');
    }
  }

  /// Before the links in [leaving] go off, because band [bandId] of [data] went
  /// to another Stripe account: its tip page shows [jar] instead, and none of
  /// them for a song. Throws when live.tips does not answer, or when the sign-in
  /// has ended: the next check goes on after a new one. A page that is gone or
  /// refuses this holds nothing up: it would do so for ever.
  Future<void> _pageLeaves(FirestoreRepository data, String bandId, TipJar jar,
      List<String> leaving) async {
    // Another account can be open by now, and knows nothing of this band.
    final repo = _nowOf(data);
    if (!_takesChanges(repo) || !repo.isWarm) {
      throw StateError('the account is not open');
    }
    final page = repo.readRelayJar(bandId);
    if (page == null) return;
    final access = await _pageAccess(repo, bandId);
    if (access == null) throw StateError('no password for the tip page');
    final songs = repo.readBandSettings(bandId).songRequests;
    try {
      final client = pageClient(repo, bandId);
      await client.updateJar(
        jar: page,
        secret: access.secret,
        artistName: nameOf(repo, bandId),
        message: page.message,
        stripeLink: jar,
      );
      if (songs.enabled && songs.stripeLinkTargets.keys.any(leaving.contains)) {
        await client.setJarRequests(
            jar: page,
            secret: access.secret,
            config: requestsConfigWire(_withoutLinks(songs, leaving),
                page: page));
      }
    } catch (e) {
      if (!_refusedByPage(e)) rethrow;
    }
  }

  /// Whether the tip page is gone or refuses the change, and would do so for
  /// ever. Only what the server says for good: on an iPhone a lost connection
  /// comes as `unknown`.
  static bool _refusedByPage(Object e) =>
      e is RelayApiException &&
      const {
        'not-found',
        'permission-denied',
        'invalid-argument',
        'failed-precondition',
      }.contains(e.code);

  /// Whether [e] says that the tip page is gone, or refuses this device for
  /// good. `unauthenticated` can pass by the next call.
  static bool pageIsLost(RelayApiException e) =>
      e.isNotFound || e.code == 'permission-denied';

  static SongRequestSettings _withoutLinks(
          SongRequestSettings requests, Iterable<String>? gone) =>
      requests.copyWith(songs: [
        for (final song in requests.songs)
          song.stripe != null &&
                  (gone?.contains(song.stripe!.paymentLinkId) ?? true)
              ? song.copyWith(stripe: null)
              : song,
      ]);

  /// The songs of band [bandId] of [data] lose their links, or the ones in
  /// [gone]: at once in the app, and what is returned is the database's answer.
  /// Null when there is none to lose.
  Future<void>? _forgetSongLinks(AccountDataRepository data, String bandId,
      [Iterable<String>? gone]) {
    final requests = data.readBandSettings(bandId).songRequests;
    final has = requests.stripeLinkTargets.keys;
    if (!has.any((link) => gone?.contains(link) ?? true)) return null;
    return ref
        .read(appStateProvider.notifier)
        .saveSongRequests(data, bandId, _withoutLinks(requests, gone));
  }

  /// [_forgetSongLinks], and the tip page loses them, too. False when the
  /// database did not confirm it.
  Future<bool> _dropSongLinks(AccountDataRepository data, String bandId,
      [List<String>? gone]) async {
    final saved = _forgetSongLinks(data, bandId, gone);
    if (saved == null) return true;
    final confirmed = await answeredSoon(saved);
    await _tellPageSongs(data, bandId);
    return confirmed;
  }

  // --- The tip page ---

  /// Every change of the tip page of band [bandId] of [data] is one [change],
  /// in turn: a save of the details, a new tip link and another change of the
  /// page are over by then, and what comes after sees what it did.
  ///
  /// [change] is given what the band has when its turn comes: its page with the
  /// secret, and its tip link. It must not wait for the database without a
  /// limit. Throws [BandGone] when the band was deleted or its account left this
  /// device.
  ///
  /// With [followsLink] the page takes the currency of the tip link, and
  /// [change] is given the page as it is then. A change of the currency that
  /// broke off can have left them different. The song requests go off
  /// ([_withoutSongs]). A page that is gone or refuses that is left to [change],
  /// which hears the same from the server and knows what to do.
  Future<T> changeTipPage<T>(
    AccountDataRepository data,
    String bandId,
    Future<T> Function(RelayJar? page, String? secret, TipJar? link) change, {
    bool followsLink = false,
  }) {
    final notifier = ref.read(appStateProvider.notifier);
    return _inTurn(() async {
      final secret = await _pageSecret(data, bandId);
      if (!notifier.hasBand(data, bandId)) throw const BandGone();
      final page = data.readRelayJar(bandId);
      final link = data.readTipJar(bandId);
      if (!followsLink ||
          page == null ||
          link == null ||
          page.currency == link.currency) {
        final done = await change(page, secret, link);
        unawaited(_retireReplacedLinks(data, bandId));
        final now = data.readRelayJar(bandId);
        if (now != null && now.jarId != page?.jarId) {
          await _tellNewPageSongs(data, bandId);
        } else if (now != null &&
            page != null &&
            TipMethod.relayMethods
                .any((m) => now.takes(m.wire) != page.takes(m.wire)) &&
            (data.readBandSettings(bandId).songRequests.enabled ||
                pageClient(data, bandId) is SharedPageClient)) {
          // With another method there can be songs that nobody could pay for
          // before, or the other way round. Also those of the other copy.
          await _tellPageSongs(data, bandId);
        }
        return done;
      }
      final requests =
          _isOpen(bandId) ? ref.read(stripeRequestsFactoryProvider)() : null;
      Future<void>? off;
      try {
        return await _withoutSongs(data, bandId, link.currency, (songs) async {
          final done = await change(
              page.copyWith(currency: link.currency), secret, link);
          unawaited(_retireReplacedLinks(data, bandId));
          final now = songs?.now();
          if (now != null && requests != null) {
            off = _retireSongLinksOf(requests, data, bandId,
                links: now.links, saved: now.saved);
          }
          return done;
        }, pageMayRefuse: true);
      } finally {
        unawaited((off ?? Future<void>.value())
            .whenComplete(() => requests?.close()));
      }
    }, data: data);
  }

  /// Gives band [bandId] of [data] a new tip page, made with [client], in place
  /// of the one it has. The old page is deleted once the account's database has
  /// confirmed the new one. When it refuses, now or later, the band keeps the
  /// old page and the new one is deleted. During a set without an account the
  /// old page goes only when its tips are in the set ([OldTipPages]).
  ///
  /// Null when the band has no page. Throws when it did not get the new one:
  /// [BandGone] when the band was deleted. What is returned fails when the
  /// database turns the new page down later.
  Future<TipPageReplaced?> replaceTipPage(
      AccountDataRepository data, String bandId, RelayClient client) {
    final notifier = ref.read(appStateProvider.notifier);
    final oldPages = ref.read(oldTipPagesProvider);
    return changeTipPage(data, bandId, (old, secret, link) async {
      if (old == null) return null;
      if (secret == null) throw const DetailsNotSaved();
      final made = await client.createJar(
        artistName: old.artistName,
        message: old.message,
        // The card link takes only its own.
        currency: old.currency,
        stripeLink: link,
        revolutUsername: old.hasRevolut ? old.revolutUsername : null,
        mobilepayBoxId: old.hasMobilePay ? old.mobilepayBoxId : null,
        monzoUsername: old.hasMonzo ? old.monzoUsername : null,
        suggestedAmounts: data.readBandSettings(bandId).suggestedAmounts,
      );
      Future<void> delete(RelayJar page, String secret) async {
        try {
          if (_sparesPage(data, bandId, page)) {
            if (page.jarId == old.jarId) {
              await leaveOldPage(data, bandId, page, secret);
            }
            return;
          }
          await client.deleteJar(jarId: page.jarId, secret: secret);
        } catch (_) {
          // Best effort.
        }
      }

      Future<void> refused() async {
        if (await _keepTipPage(data, bandId, old, secret, made.jar)) {
          await delete(made.jar, made.secret);
        }
      }

      // Also one that was cut off and waits to be resumed. Without Firestore no
      // tip can be read from a page.
      final set = data is FirestoreRepository ||
              ref.read(firestoreProvider) == null
          ? null
          : data.readActiveSession(bandId);
      final ({Future<void> confirmed})? given;
      try {
        if (set != null) {
          await oldPages.keep(
              (bandId: bandId, jarId: old.jarId, sessionId: set.id), secret);
        }
        given =
            await notifier.giveRelayJar(data, bandId, made.jar, made.secret);
      } catch (_) {
        if (set != null) await oldPages.forget(old.jarId);
        await refused();
        rethrow;
      }
      if (given == null) {
        if (set != null) await oldPages.forget(old.jarId);
        await delete(made.jar, made.secret);
        throw const BandGone();
      }
      return (
        confirmed: given.confirmed.then(
            (_) => set == null ? delete(old, secret) : oldPages.empty(),
            onError: (Object e, StackTrace stack) async {
          await _inTurn(refused, data: data);
          Error.throwWithStackTrace(e, stack);
        })
          ..ignore()
      );
    }, followsLink: true);
  }

  /// Band [bandId] of [data] did not get [made] in place of [old]: it has [old]
  /// again, with what was changed since. False when it has another page by now,
  /// which may still be turned down in favour of [made].
  Future<bool> _keepTipPage(AccountDataRepository data, String bandId,
      RelayJar old, String secret, RelayJar made) async {
    final notifier = ref.read(appStateProvider.notifier);
    final now = _nowOf(data);
    if (!_signedIn(data) || !notifier.hasBand(now, bandId)) return true;
    final page = now.readRelayJar(bandId);
    if (page == null || page.jarId != made.jarId && page.jarId != old.jarId) {
      return false;
    }
    await notifier.putRelayJarBack(
        now,
        bandId,
        page.copyWith(
            jarId: old.jarId,
            tipUrl: old.tipUrl,
            createdAtMs: old.createdAtMs),
        secret);
    await _pointTipPageAt(now, bandId, now.readTipJar(bandId));
    return true;
  }

  /// [data], or the open repository of its account, which may have been left
  /// and opened again since.
  AccountDataRepository _nowOf(AccountDataRepository data) {
    final open = ref.read(accountDataRepositoryProvider);
    return data is FirestoreRepository &&
            open is FirestoreRepository &&
            open.uid == data.uid &&
            open.isWarm
        ? open
        : data;
  }

  Future<String?> _pageSecret(AccountDataRepository data, String bandId) async {
    String? secret;
    try {
      secret = await data.readRelaySecret(bandId);
    } catch (_) {
      // Locked keychain.
    }
    // The app may still have the open band's.
    return secret ??
        (_isOpen(bandId) ? ref.read(appStateProvider).relaySecret : null);
  }

  /// What a change of the tip page of band [bandId] of [data] is sent with. Its
  /// secret is null when this device cannot read it, and the open account owns
  /// the page: the server takes that, too. Null when the server would refuse:
  /// that says nothing about the page.
  Future<({String? secret})?> _pageAccess(
      AccountDataRepository data, String bandId) async {
    final secret = await _pageSecret(data, bandId);
    return secret != null ||
            data is FirestoreRepository && _repo?.uid == data.uid
        ? (secret: secret)
        : null;
  }

  /// The card button of the fan page follows a tip link that band [bandId] of
  /// [data] got or lost outside of a turn, and so do the links of its songs: the
  /// ones in [gone] are off or about to be. With [key] the page can get the
  /// account's link back ([leavePage]). Best effort, like [_pointTipPageAt].
  /// False when the page may still show an old link, and will take the new one
  /// later.
  Future<bool> followTipLink(AccountDataRepository data, String bandId,
      {Iterable<String> gone = const [], String? key}) {
    // Before its turn, and before the page is told: that can take long, and an
    // artist who connects Stripe meanwhile must not get those links back.
    final lost = _forgetSongLinks(data, bandId, gone)?..ignore();
    return _inTurn(() async {
      final link = data.readTipJar(bandId);
      final lostNow =
          link == null ? (_forgetSongLinks(data, bandId)?..ignore()) : null;
      var shown = await _pointTipPageAt(data, bandId, link, key: key);
      // Also when the songs have lost those links before: an earlier try may not
      // have reached the page.
      if (lost != null || lostNow != null || gone.isNotEmpty) {
        shown = await _tellPageSongs(data, bandId, orRefused: true, key: key) &&
            shown;
      }
      if (link != null) {
        unawaited(_makeSongLinks(data, bandId));
        unawaited(_retireReplacedLinks(data, bandId));
      }
      return shown;
    }, data: data);
  }

  /// Everything that tells the live.tips page of band [bandId] of [data] about
  /// its card links and its songs goes through this client. While the account's
  /// copy uses the page or may use it, the profile without an account changes
  /// only links of its own there ([SharedTipPageClient]). Neither copy leaves the
  /// songs of the other one there in a wrong currency ([SharedPageClient]).
  RelayClient pageClient(AccountDataRepository data, String bandId,
      {Iterable<String> gone = const [],
      bool leaves = false,
      StripeRequests? using}) {
    final client = ref.read(relayClientProvider);
    final page = data.readRelayJar(bandId);
    return page == null || !_otherCopy(data, bandId).spares(page.jarId)
        ? client
        : _sharedPageClient(data, bandId,
            gone: gone, leaves: leaves, using: using);
  }

  RelayClient _sharedPageClient(AccountDataRepository data, String bandId,
      {Iterable<String> gone = const [],
      bool leaves = false,
      StripeRequests? using}) {
    final client = ref.read(relayClientProvider);
    final local = ref.read(localStoreProvider);
    OtherCopy copy() => ref.read(accountCopyProvider)(bandId);
    Future<T?> ask<T>(Future<T?> Function(StripeRequests stripe) question) =>
        _askStripe(bandId, question, using: using);
    return data is FirestoreRepository
        ? SharedPageClient(client,
            data: data, local: local, bandId: bandId, copy: copy, ask: ask)
        : SharedTipPageClient(client,
            data: data,
            local: local,
            bandId: bandId,
            copy: copy,
            ask: ask,
            gone: gone.toSet(),
            leaves: leaves,
            using: using);
  }

  /// Band [bandId] of the profile without an account, [data], has another page
  /// now or none, and the account's copy goes on with [old]: the songs of the
  /// profile come off that one.
  Future<void> leaveOldPage(AccountDataRepository data, String bandId,
          RelayJar old, String? secret) async =>
      _sharedPageClient(data, bandId, leaves: true)
          .setJarRequests(jar: old, secret: secret, config: kNoSongsWire);

  /// Asks Stripe [question] with [using], and then with the keys this device has
  /// for band [bandId]: the profile without an account can be on another Stripe
  /// account than the copy in an account, and a key knows only the links of its
  /// own. Null when none has an answer.
  Future<T?> _askStripe<T>(
      String bandId, Future<T?> Function(StripeRequests stripe) question,
      {StripeRequests? using}) async {
    Future<T?> asked(StripeRequests stripe) async {
      try {
        return await question(stripe);
      } on StripeApiException catch (e) {
        if (e.isAuthError || e.isPermissionError) return null;
        rethrow;
      }
    }

    if (using != null) {
      if (await asked(using) case final answer?) return answer;
    }
    final secure = ref.read(secureStoreProvider);
    final keys = <String>{};
    try {
      keys.addAll([
        ?await secure.readApiKey(bandId),
        ?await secure.readDeviceKey(bandId),
      ]);
    } catch (_) {
      // Locked keychain.
    }
    for (final key in keys) {
      final stripe = StripeRequests(_client(key));
      try {
        if (await asked(stripe) case final answer?) return answer;
      } finally {
        stripe.close();
      }
    }
    return null;
  }

  /// Whether [link] of band [bandId] is on at Stripe. Null when nobody can say.
  /// Throws when Stripe cannot be reached.
  Future<bool?> linkOn(String bandId, String link) =>
      _askStripe(bandId, (stripe) => stripe.linkActive(link));

  /// Before band [bandId] of [data] lets go of its links: only this note knows
  /// afterwards which of those on a shared page were its own.
  Future<void> noteOwnPageLinks(
      AccountDataRepository data, String bandId) async {
    final client = pageClient(data, bandId);
    if (client is SharedTipPageClient) await client.noteOwnLinks();
  }

  /// Whether [page] of band [bandId] of [data] has to stay online, because the
  /// account's copy uses it or may use it ([OtherCopy]). The other way round the
  /// profile without an account lets go of the page.
  bool _sparesPage(AccountDataRepository data, String bandId, RelayJar page) =>
      data is! FirestoreRepository &&
      _otherCopy(data, bandId).spares(page.jarId);

  /// Band [bandId] of [data] is about to be deleted or disconnected, and [gone]
  /// are its links that go off. The account's copy goes on with the fan page, so
  /// that must not show them any more. Where the page had this profile's tip
  /// link it gets the account's back, when Stripe says through [using] that it is
  /// on. With [deleted] the songs of its own come off the page, too, however they
  /// are paid. Best effort.
  Future<void> leavePage(AccountDataRepository data, String bandId,
          {required Iterable<String> gone,
          bool deleted = false,
          StripeRequests? using}) =>
      _inTurn(() async {
        final page = data.readRelayJar(bandId);
        if (gone.isEmpty && !deleted ||
            page == null ||
            !_sparesPage(data, bandId, page)) {
          return;
        }
        final client = pageClient(data, bandId,
            gone: gone, leaves: deleted, using: using);
        // Brings the songs back when the profile is not deleted after all.
        if (deleted) await _pageLacksNews(bandId);
        try {
          final secret = await _pageSecret(data, bandId);
          if (secret == null) return;
          await client.updateJar(
            jar: page,
            secret: secret,
            artistName: page.artistName,
            message: page.message,
            stripeLink: data.readTipJar(bandId),
          );
          await client.setJarRequests(
              jar: page,
              secret: secret,
              config: requestsConfigWire(
                  data.readBandSettings(bandId).songRequests,
                  page: page));
        } catch (e) {
          debugPrint('live.tips page: ${e.runtimeType}');
          if (!ref.mounted) return;
          await _pageLacksNews(bandId);
          if (client is SharedTipPageClient) await client.learnWhatIsOff();
        }
      }, data: data);

  /// The card button of the band's fan page follows the tip link. Best effort:
  /// the page keeps the old address until its next refresh otherwise, and this
  /// is false. It is true for a page that is gone or refuses the change.
  Future<bool> _pointTipPageAt(
      AccountDataRepository repo, String bandId, TipJar? link,
      {String? key}) async {
    final jar = repo.readRelayJar(bandId);
    if (jar == null) return true;
    final using = key == null ? null : StripeRequests(_client(key));
    final client = pageClient(repo, bandId, using: using);
    try {
      final access = await _pageAccess(repo, bandId);
      if (access == null) return false;
      await client.updateJar(
            jar: jar,
            secret: access.secret,
            artistName: nameOf(repo, bandId),
            message: jar.message,
            stripeLink: link,
          );
      return true;
    } catch (e) {
      if (ref.mounted) await _pageLacksNews(bandId);
      if (using != null && client is SharedTipPageClient) {
        await client.learnWhatIsOff();
      }
      return _refusedByPage(e);
    } finally {
      using?.close();
    }
  }

  /// The tip page of band [bandId] did not get something. Its daily refresh is
  /// due, and brings it when the app is opened the next time.
  Future<void> _pageLacksNews(String bandId) =>
      ref.read(localStoreProvider).clearRelaySeenAt(bandId);

  /// The tip page of band [bandId] gets everything once more, as the account's
  /// database has it then. That changes nothing in the account, so no other
  /// device answers it.
  Future<void> _tellPageAgain(String bandId) async {
    if (!ref.mounted) return;
    // First: the app can be closed before the page has it.
    await _pageLacksNews(bandId);
    if (ref.mounted) ref.read(pagesToTellProvider.notifier).add(bandId);
  }

  /// Band [bandId] of [data] has another currency, and its tip page heard of it
  /// before the account did. A refresh on another device in between finds the
  /// old one in the account and brings it back. What the page gets once the
  /// account has the new one comes after that.
  Future<void> _tellPageOnceConfirmed(
      AccountDataRepository data, String bandId) async {
    if (data is! FirestoreRepository || !ref.mounted) return;
    // First: the app can be closed before the account answers.
    await _pageLacksNews(bandId);
    try {
      await data.changesAnswered();
    } catch (e) {
      // Another account was opened. The refresh stays due.
      debugPrint('currency of the page: ${e.runtimeType}');
      return;
    }
    await _tellPageAgain(bandId);
  }

  /// The tip page of band [bandId] of [data] was told the songs in [sent]. This
  /// device can have been without a network, and not know yet what another one
  /// has changed meanwhile. Then the page is told again.
  Future<void> _checkSongs(
      AccountDataRepository data, String bandId, String sent) async {
    if (data is! FirestoreRepository) return;
    try {
      // A change that is still under way is part of what the band has.
      await data.changesAnswered();
      final band = await data.fetchTipPage(bandId);
      final page = band.page;
      if (page == null ||
          _songsSent(page, band.link,
                  requestsConfigWire(band.settings.songRequests, page: page)) ==
              sent) {
        return;
      }
    } catch (e) {
      // Nobody knows: the refresh asks again.
      debugPrint('songs on the page: ${e.runtimeType}');
    }
    await _tellPageAgain(bandId);
  }

  static String _songsSent(
          RelayJar page, TipJar? link, Map<String, dynamic> config) =>
      jsonEncode([page.toJson(), link?.toJson(), config]);

  // --- The songs ---

  static String _songCurrency(AccountDataRepository data, String bandId) =>
      AppStateNotifier.songCurrencyOf(data, bandId);

  /// Whether the songs of band [bandId] of [data] are on sale by card.
  static bool _sellsByCard(AccountDataRepository data, String bandId) {
    final songs = data.readBandSettings(bandId).songRequests;
    return songs.enabled &&
        songs.methods.contains(TipMethod.stripe.wire) &&
        songs.pricedIn(_songCurrency(data, bandId));
  }

  /// The tip page of band [bandId] of [data] offers the songs as the band has
  /// them now, after every change that is under way. Throws when it could not
  /// be told.
  ///
  /// Once the account has left this device the page stays as it is: all its
  /// links are on, and nobody knows what of a change the account has.
  Future<void> publishSongs(AccountDataRepository data, String bandId) =>
      _inTurn(() async {
        if (!ref.read(appStateProvider.notifier).hasBand(data, bandId)) return;
        await _publishSongs(data, bandId);
      }, data: data);

  /// The links the band has replaced by then and the page shows no more. They
  /// can go off, and with [retires] they do ([_retireReplacedLinks]). Null when
  /// the page may still show them. With [asOwner] the server is asked without a
  /// secret, too: it takes a change from the account that owns the page.
  Future<Set<String>?> _publishSongs(AccountDataRepository data, String bandId,
      {bool none = false,
      bool asOwner = false,
      bool retires = true,
      StripeRequests? using,
      bool Function()? wanted}) async {
    // Not those that the band has now, although a new one is noted, too: they
    // are what the page gets.
    Set<String> replaced() => {..._replacedLinks(bandId)}
      ..removeAll(_linksOf(_stripeHere(data, bandId)));
    final page = data.readRelayJar(bandId);
    if (page == null) return replaced();
    final access =
        await _pageAccess(data, bandId) ?? (asOwner ? (secret: null) : null);
    if (access == null) {
      // The page would go on selling them.
      if (none) throw const DetailsNotSaved();
      return null;
    }
    // Songs that must not be sold now go off the page, whoever's they are.
    final client = none
        ? ref.read(relayClientProvider)
        : pageClient(data, bandId, using: using);
    // All of one moment: the band can change while the page is told.
    final gone = replaced();
    final link = data.readTipJar(bandId);
    final config = none
        ? kNoSongsWire
        : requestsConfigWire(data.readBandSettings(bandId).songRequests,
            page: page);
    if (config['enabled'] == true ||
        !none && _replacedLinks(bandId).isNotEmpty) {
      // The page can have another currency than this device knows of, when only
      // the answer to a change was lost. It has the known one before it gets
      // prices in it.
      await client.updateJar(
        jar: page,
        secret: access.secret,
        artistName: page.artistName,
        message: page.message,
        stripeLink: link,
      );
    }
    if (!(wanted?.call() ?? true)) return null;
    await client.setJarRequests(
        jar: page, secret: access.secret, config: config);
    if (none) return null;
    unawaited(_checkSongs(data, bandId, _songsSent(page, link, config)));
    final off = client is SharedTipPageClient ? client.offPage(gone) : gone;
    if (retires) {
      unawaited(_retireReplacedLinks(data, bandId, offPage: off));
    }
    return off;
  }

  /// [_publishSongs], best effort. False when the page may not have them; with
  /// [orRefused] only when it may take them later.
  Future<bool> _tellPageSongs(AccountDataRepository data, String bandId,
      {bool orRefused = false, String? key, bool Function()? wanted}) async {
    final using = key == null ? null : StripeRequests(_client(key));
    try {
      return await _publishSongs(data, bandId, using: using, wanted: wanted) !=
          null;
    } catch (e) {
      debugPrint('song requests: ${e.runtimeType}');
      if (ref.mounted) await _pageLacksNews(bandId);
      return orRefused && _refusedByPage(e);
    } finally {
      using?.close();
    }
  }

  /// A new page of band [bandId] of [data] knows no songs.
  Future<void> _tellNewPageSongs(
      AccountDataRepository data, String bandId) async {
    // First: the app can be closed before the page has them.
    await _pageLacksNews(bandId);
    // The server is told by the account that is open: nothing goes out in the
    // name of the next one. A profile that is only on this phone is told by any.
    bool isOpen() =>
        ref.mounted &&
        (data is! FirestoreRepository ||
            identical(_nowOf(data), ref.read(accountDataRepositoryProvider)));
    if (!isOpen()) return;
    if (!data.readBandSettings(bandId).songRequests.enabled ||
        await _tellPageSongs(data, bandId, wanted: isOpen)) {
      await ref.read(localStoreProvider).writeRelaySeenAt(
          bandId, DateTime.now().millisecondsSinceEpoch);
    }
  }

  /// Runs [work], which gives band [bandId] of [data] the currency [to]. The
  /// prices of its songs are numbers in the old one, so no song may be sold
  /// until the artist has looked at them: the tip page stops offering them
  /// first. [work] is given what switches them off in the app, together with the
  /// new currency ([_SongsOff.now]). When it fails before that, the page offers
  /// them again. Null when the songs have nothing to do with it.
  ///
  /// With [ownLink] the band gets a new tip link, and the page its currency.
  /// Without one the page may keep that of the account's card button, and then its
  /// songs stay, too ([SharedTipPageClient]).
  ///
  /// With [turnsPage] the work gives this page the new currency. One that two
  /// copies use loses its songs just before that, and gets back those that fit
  /// ([SharedPageClient]).
  ///
  /// With [pageMayRefuse] the work goes on when the page is gone or refuses the
  /// app for good: no song of it can be sold for a new number then.
  Future<T> _withoutSongs<T>(AccountDataRepository data, String bandId,
      String to, Future<T> Function(_SongsOff? songs) work,
      {bool ownLink = false,
      bool turnsPage = false,
      bool pageMayRefuse = false}) async {
    final from = _songCurrency(data, bandId);
    final requests = data.readBandSettings(bandId).songRequests;
    if (from == to) return work(null);
    if (!requests.enabled && requests.songs.isEmpty) {
      final done = await work(null);
      unawaited(_tellPageOnceConfirmed(data, bandId));
      return done;
    }
    ref.read(appStateProvider.notifier).noteSongCurrency(data, bandId);
    final songs = _SongsOff(() => _switchSongsOff(data, bandId, from));
    try {
      final turns = turnsPage &&
          data.readRelayJar(bandId)?.currency != to &&
          pageClient(data, bandId) is SharedPageClient &&
          await _pageSecret(data, bandId) != null;
      try {
        if (!turns && (ownLink || !await _pageKeepsCard(data, bandId))) {
          await _publishSongs(data, bandId,
              none: true, asOwner: pageMayRefuse);
        }
      } on RelayApiException catch (e) {
        if (!pageMayRefuse || !pageIsLost(e)) rethrow;
      }
      final done = await work(songs);
      unawaited(_tellPageOnceConfirmed(data, bandId));
      return done;
    } catch (_) {
      if (songs.done == null) {
        // Whoever waits for [work] hears of the failure now.
        unawaited(_inTurn(() async {
          if (_signedIn(data)) await _tellPageSongs(data, bandId);
        }, data: data));
      }
      rethrow;
    }
  }

  Future<bool> _pageKeepsCard(AccountDataRepository data, String bandId) async {
    final client = pageClient(data, bandId);
    if (client is! SharedTipPageClient) return false;
    final secret = await _pageSecret(data, bandId);
    return secret != null &&
        await client.keepsCard(data.readRelayJar(bandId)!, secret);
  }

  /// The songs keep their numbers, the currency these are in, and the records
  /// of their links, until those
  /// are off ([_retireSongLinksOf]). A record gets the currency it was made in:
  /// whatever becomes of its link, it cannot pass for one in the new currency.
  ({List<String> links, Future<void> saved}) _switchSongsOff(
      AccountDataRepository data, String bandId, String from) {
    final requests = data.readBandSettings(bandId).songRequests;
    if (_isOpen(bandId)) {
      // A set is always about the open band.
      ref.read(liveSessionProvider.notifier).setRequestsOpen(false);
    }
    final saved = ref.read(appStateProvider.notifier).saveSongRequests(
        data,
        bandId,
        requests.copyWith(enabled: false, songs: [
          for (final song in requests.songs)
            song.stripe == null || song.stripe!.currency != null
                ? song
                : song.copyWith(stripe: song.stripe!.inCurrency(from)),
        ]))
      ..ignore();
    return (links: requests.stripeLinkTargets.keys.toList(), saved: saved);
  }

  /// Switches the song links in [links] of band [bandId] of [data] off with
  /// [requests], once the database has confirmed [saved], however long that
  /// takes. Each one in a turn of its own: the artist can have gone back to the
  /// old currency by then, and a link that is in use again stays. A song loses
  /// the record of a link that is off. One that is still on stays known, so that
  /// the next sync or a disconnect takes care of it.
  Future<void> _retireSongLinksOf(StripeRequests requests,
      AccountDataRepository data, String bandId,
      {required List<String> links, required Future<void> saved}) async {
    try {
      await saved;
    } catch (_) {
      return; // The band may have its old currency, and its songs with it.
    }
    var offline = false;
    for (final link in links) {
      await _inTurn(() async {
        if (offline || !_takesChanges(data)) return;
        SongRequestSettings songs() =>
            _nowOf(data).readBandSettings(bandId).songRequests;
        final now = songs();
        if (_sellsByCard(_nowOf(data), bandId) &&
            now.songs.any((song) =>
                song.stripe?.paymentLinkId == link &&
                StripeSongLinkSync.fits(
                    song, now, _songCurrency(_nowOf(data), bandId)))) {
          return;
        }
        try {
          // The account's copy may go on with it. In an account it goes off,
          // and the profile without one lets go of it.
          if (_nowOf(data) is FirestoreRepository ||
              !_otherCopy(data, bandId).spares(link)) {
            await requests.deactivateSongLink(link);
          }
        } catch (e) {
          offline = stripeProblemOf(e) == StripeProblem.offline;
          return;
        }
        if (!_signedIn(data) || !songs().stripeLinkTargets.containsKey(link)) {
          return;
        }
        ref
            .read(appStateProvider.notifier)
            .saveSongRequests(
                _nowOf(data),
                bandId,
                songs().copyWith(songs: [
                  for (final song in songs().songs)
                    song.stripe?.paymentLinkId == link
                        ? song.copyWith(stripe: null)
                        : song,
                ]))
            .ignore();
      }, data: data);
    }
  }

  // --- Links ---

  /// The other copy of band [bandId] of [data] on this device, if there is one.
  /// Every path that switches a link off or deletes a page asks it first.
  OtherCopy _otherCopy(AccountDataRepository data, String bandId,
      {Set<String> gone = const {}}) {
    final local = ref.read(localStoreProvider);
    return data is FirestoreRepository
        ? local.copyWithoutAccount(bandId)
        : ref.read(accountCopyProvider)(bandId, gone: gone);
  }

  List<String> _replacedLinks(String bandId) =>
      ref.read(localStoreProvider).readStripeDeviceState(bandId).replacedLinks;

  /// Has to run before band [bandId] gets another link in place of one of
  /// [links]: from then on only this note knows the old one. A new link can be
  /// among them. It goes off when the band does not get it.
  Future<void> _noteReplacedLinks(
      String bandId, Iterable<String> links) async {
    if (_replacedLinks(bandId).toSet().containsAll(links)) return;
    final local = ref.read(localStoreProvider);
    final notes = local.readStripeDeviceState(bandId);
    await local.saveStripeDeviceState(
        bandId,
        notes.copyWith(
            replacedLinks: {...notes.replacedLinks, ...links}.toList()));
  }

  Future<void> _forgetReplacedLinks(
      String bandId, Set<String> links) async {
    final local = ref.read(localStoreProvider);
    final notes = local.readStripeDeviceState(bandId);
    await local.saveStripeDeviceState(
        bandId,
        notes.copyWith(replacedLinks: [
          for (final link in notes.replacedLinks)
            if (!links.contains(link)) link,
        ]));
  }

  /// Band [bandId] was disconnected before a change of its Stripe account was
  /// finished. [links] of the account it was leaving are off, or in the list of
  /// the disconnect: the next check must not list them again.
  Future<void> _forgetLeavingLinks(String bandId, Set<String> links) async {
    final local = ref.read(localStoreProvider);
    final notes = local.readStripeDeviceState(bandId);
    if (notes.leavingLinks.isEmpty) return;
    final left = [
      for (final link in notes.leavingLinks)
        if (!links.contains(link)) link,
    ];
    await local.saveStripeDeviceState(
        bandId,
        notes.copyWith(
            leavingLinks: left,
            // The webhooks went, or were listed, with them.
            staleEndpoints: left.isEmpty ? const [] : null));
  }

  /// When Stripe last did not answer a switch-off for a band. For a while after
  /// that the app does not ask again, or every change of the band would wait for
  /// Stripe. The next start of the app does.
  final _unanswered = <String, Stopwatch>{};

  bool _pauses(String bandId) {
    final since = _unanswered[bandId];
    return since != null && since.elapsed < ref.read(oldLinksPauseProvider);
  }

  /// Whether [band] was disconnected. A band that moves to another account, or
  /// that a guest has connected, has one of the two.
  static bool _isDisconnected(StripeBand band) =>
      band.connection == null && band.tipJar == null;

  /// Whether [band], which is band [bandId], uses nothing any more that this
  /// device's key can reach: it was disconnected, or it went to another Stripe
  /// account.
  bool _hasLeft(String bandId, StripeBand band) =>
      _isDisconnected(band) || _unfit(bandId, band.tipJar);

  /// In a turn, when band [bandId] of [repo] has left the Stripe account of this
  /// device's key ([_hasLeft]; [band] is what the server has): its replaced links
  /// go off, whatever its fan page shows. The device that took it away does not
  /// know them, and nothing here uses the key any more. What this one cannot switch off is kept for the artist. It
  /// throws when that may pass, and the links stay noted; not when it is the
  /// [last] chance, because the key is about to go.
  Future<void> _dropReplacedLinks(
      FirestoreRepository repo, String bandId, StripeBand band,
      {bool last = false}) async {
    final links = {..._replacedLinks(bandId)}
      ..removeAll(_linksOf(band))
      ..removeWhere(_otherCopy(repo, bandId).spares);
    if (links.isNotEmpty) {
      final key = await repo.readApiKey(bandId);
      final all = StripeLeftovers.listing(
        bandName: nameOf(repo, bandId),
        linkList: [for (final id in links) StripeLeftLink(id, song: '')],
        livemode: key == null || stripeKeyIsLive(key),
      );
      final cleanUp = StripeCleanUp(
        requests: key == null ? null : StripeRequests(_client(key)),
        all: all,
        linkIds: links.toList(),
      );
      StripeLeftovers left;
      try {
        left = await cleanUp.run();
      } catch (e) {
        if (!last && stripeProblemOf(e) != StripeProblem.dead) rethrow;
        left = all;
      }
      if (!left.isEmpty) {
        await ref.read(localStoreProvider).keepStripeLeftovers(
            KeptLeftovers(links.first, left, uid: repo.uid));
      }
    }
    await _forgetReplacedLinks(bandId, _replacedLinks(bandId).toSet());
    await _showLeftovers();
  }

  /// Before [key] takes the place of this device's key: another device may have
  /// taken band [bandId] to the Stripe account of [key]. The links noted here
  /// are then of the one before, where only the key that is about to go can
  /// switch them off ([_dropReplacedLinks]). Best effort.
  Future<void> _leaveOldLinks(
      FirestoreRepository repo, String bandId, String key) async {
    if (_replacedLinks(bandId).isEmpty) return;
    final requests = StripeRequests(_client(key));
    try {
      final band = await repo.fetchStripeBand(bandId);
      final link = band?.tipJar?.paymentLinkId;
      final old = _replacedLinks(bandId).where((id) => id != link).firstOrNull;
      if (band == null ||
          link == null ||
          old == null ||
          !await requests.linkVisible(link) ||
          await requests.linkVisible(old)) {
        return;
      }
      await _dropReplacedLinks(repo, bandId, band, last: true);
    } catch (e) {
      debugPrint('stripe old links: ${e.runtimeType}');
    } finally {
      requests.close();
    }
  }

  /// Switches off the links that band [bandId] of [data] has replaced, once
  /// neither the band nor its fan page uses them: the account's database has
  /// confirmed the band as this device knows it, and then the page is told what
  /// the band has. That is not needed for the links in [offPage], which the
  /// caller knows to be gone from the page. While any of it is in doubt they all
  /// stay on, and noted for the next change or [check].
  ///
  /// Never waited for in a turn: each link is a turn of its own, so that other
  /// saves do not wait for all of them. The band can get other links between
  /// two turns, so only those go off that were unused at the first one. What
  /// the other copy of the band uses stays on and noted ([_otherCopy]).
  ///
  /// When the band has left the Stripe account they go off all the same
  /// ([_dropReplacedLinks]).
  Future<void> _retireReplacedLinks(AccountDataRepository data, String bandId,
      {Iterable<String>? offPage}) async {
    if (!ref.mounted || _replacedLinks(bandId).isEmpty) return;
    final app = ref.read(appStateProvider.notifier);
    StripeRequests? requests;
    Set<String>? unused;

    /// False when there is nothing left to do.
    Future<bool> next() async {
      if (!ref.mounted) return false;
      final now = _nowOf(data);
      // Nothing waits in line behind a band that is disconnected.
      if (_pauses(bandId) && !_isDisconnected(_stripeHere(now, bandId))) {
        return false;
      }
      if (!app.hasBand(now, bandId)) return false;
      Set<String> used() => _linksOf(_stripeHere(now, bandId)).toSet();
      final spares = _otherCopy(now, bandId).spares;
      if (unused == null) {
        if (_replacedLinks(bandId).isEmpty) return false;
        if (now is FirestoreRepository) {
          final band = await now.fetchStripeBand(bandId, confirmed: true);
          if (band != null && _hasLeft(bandId, band)) {
            await _dropReplacedLinks(now, bandId, band);
            return false;
          }
          if (band == null || !setEquals(_linksOf(band).toSet(), used())) {
            return false;
          }
        }
        await _forgetReplacedLinks(bandId, used());
        if (_replacedLinks(bandId).every(spares)) return false;
        unused = offPage?.toSet() ??
            await _publishSongs(now, bandId, retires: false);
        if (unused == null) return false;
      }
      if (!ref.mounted || !app.hasBand(now, bandId)) return false;
      final link = _replacedLinks(bandId)
          .where((link) => unused!.contains(link) && !spares(link))
          .where((link) => !used().contains(link))
          .firstOrNull;
      if (link == null) return false;
      requests ??= await _requestsFor(now, bandId);
      if (requests == null) return false;
      try {
        try {
          await requests!.deactivatePaymentLink(link);
        } on StripeApiException catch (e) {
          if (!e.isNotFound) rethrow;
          // Of a Stripe account the band has left, unless it is the key that
          // does not fit the band.
          final jar = now.readTipJar(bandId);
          if (jar != null && !await requests!.linkVisible(jar.paymentLinkId)) {
            return false;
          }
        }
      } on StripeNetworkException {
        _unanswered[bandId] = Stopwatch()..start();
        rethrow;
      }
      if (ref.mounted) await _forgetReplacedLinks(bandId, {link});
      return true;
    }

    try {
      while (await _inTurn(next, data: data)) {}
    } catch (e) {
      debugPrint('stripe old links: ${e.runtimeType}');
    } finally {
      requests?.close();
    }
  }

  /// A client for band [bandId] of [data] whose key fits it, as far as this
  /// device knows ([_requestsNow]). Null when it has none.
  Future<StripeRequests?> _requestsFor(
      AccountDataRepository data, String bandId) async {
    if (_isOpen(bandId) && ref.read(accountDataRepositoryProvider) == data) {
      final asked = ref.read(stripeRequestsFactoryProvider)();
      return asked == null
          ? null
          : _requestsNow(asked, data, bandId, changes: false);
    }
    final key = await data.readApiKey(bandId);
    return key == null
        ? null
        : _requestsNow(StripeRequests(_client(key)), data, bandId,
            changes: false);
  }

  /// Has to run before a tip link this device just created for band [bandId] of
  /// [data] is saved or shown: the server counts only payments through links it
  /// knows. When that fails the fresh link is retired again and the error
  /// thrown.
  Future<void> announceTipLink(StripeRequests requests,
      AccountDataRepository data, String bandId, TipJar jar) async {
    try {
      await _reportTipLink(data, bandId, jar);
    } catch (_) {
      await requests.retireOrphan(jar);
      rethrow;
    }
  }

  /// Reporting a link again changes nothing on the server.
  Future<void> _reportTipLink(
      AccountDataRepository data, String bandId, TipJar jar) async {
    if (data is! FirestoreRepository ||
        !(data.readStripeConnection(bandId)?.onDevices ?? false)) {
      return;
    }
    try {
      await _syncLinks(data, bandId, paymentLinkId: jar.paymentLinkId);
    } catch (_) {
      throw const StripeNetworkException('Could not reach live.tips.');
    }
  }

  /// Tells the server about new links of this device, and notes that the
  /// connection this device knows of has them.
  Future<void> _syncLinks(FirestoreRepository data, String bandId,
      {String? paymentLinkId, StripeSongLinks requestLinks = const {}}) async {
    // Taken before the call: a connection that comes meanwhile may lack them.
    final connectionId = data.readStripeConnection(bandId)?.connectionId;
    await _api(data).syncLinks(bandId,
        paymentLinkId: paymentLinkId, requestLinks: requestLinks);
    if (!ref.mounted) return;
    final local = ref.read(localStoreProvider);
    final notes = local.readStripeDeviceState(bandId);
    if (connectionId == null || notes.reportedTo != connectionId) return;
    await local.saveStripeDeviceState(
        bandId,
        notes.copyWith(
            reportedLinks: {
          ...notes.reportedLinks,
          ?paymentLinkId,
          ...requestLinks.keys,
        }.toList()));
  }

  /// Gives band [bandId] of [data] the tip link [jar], which was made and shown
  /// some time ago, in place of [replaces].
  ///
  /// The link is reported again: the band may have got another connection since,
  /// and that one knows only the link the band had then. The report and the
  /// change are one turn, so no connect of this device comes between them. When
  /// the server cannot be told, this throws, and the band keeps its old link.
  ///
  /// The client is the one of [requestsForTipLink]. `given` is null when there
  /// is none, or when the band has another link than [replaces] by now;
  /// otherwise it is the answer of [AppStateNotifier.setTipJar].
  ///
  /// The tip page takes the currency of the link. When that is another one, the
  /// song requests go off ([_withoutSongs]), and `songs` ends when their old
  /// links are off: until then the client is needed.
  ///
  /// The link in [replaces] goes off by itself, once nobody uses it any more
  /// ([_retireReplacedLinks]).
  Future<
      ({
        StripeRequests? requests,
        Future<bool>? given,
        Future<void>? songs,
      })> giveTipLink(
    StripeRequests requests,
    AccountDataRepository data,
    String bandId,
    TipJar jar, {
    required TipJar? replaces,
    StripeKeyUsed? using,
  }) =>
      _inTurn(() async {
        // Without an account no other device can have moved the band.
        final now = data is FirestoreRepository
            ? await _requestsNow(requests, data, bandId, using: using)
            : requests;
        if (now == null ||
            !_takesChanges(data) ||
            data.readTipJar(bandId)?.paymentLinkId != replaces?.paymentLinkId) {
          return (requests: now, given: null, songs: null);
        }
        final app = ref.read(appStateProvider.notifier);
        final old =
            replaces == null || replaces.isDemo ? null : replaces.paymentLinkId;
        try {
          return await _withoutSongs(data, bandId, jar.currency,
              (songs) async {
            await _reportTipLink(data, bandId, jar);
            final paged = await _pageTakesCurrency(data, bandId, jar);
            await _noteReplacedLinks(bandId, [?old]);
            final off = songs?.now();
            if (paged != null) {
              app.updateRelayJarLocal(data, bandId, paged).ignore();
            }
            final given = app.setTipJar(data, bandId, jar)..ignore();
            // In this turn: a check that hears of the new link comes next in
            // line.
            final shown =
                paged != null ||
                    await _pointTipPageAt(data, bandId, jar);
            unawaited(given.then((_) => true, onError: (_) => false).then(
                (confirmed) => _retireReplacedLinks(data, bandId,
                    offPage: shown && confirmed ? [?old] : null)));
            return (
              requests: now,
              given: given,
              songs: off == null
                  ? null
                  : _retireSongLinksOf(now, data, bandId,
                      links: off.links,
                      saved: Future.wait([given, off.saved])),
            );
          }, turnsPage: true);
        } catch (_) {
          now.close();
          rethrow;
        }
      }, data: data);

  /// The tip page of band [bandId] of [data] shows [link] in its currency, when
  /// it has another one so far. Returns the page as it is then, or null when
  /// there was nothing to do. Throws when the page did not take it.
  Future<RelayJar?> _pageTakesCurrency(
      AccountDataRepository data, String bandId, TipJar link) async {
    final page = data.readRelayJar(bandId);
    if (page == null || page.currency == link.currency) return null;
    final access = await _pageAccess(data, bandId);
    if (access == null) return null;
    final paged = page.copyWith(currency: link.currency);
    await pageClient(data, bandId).updateJar(
          jar: paged,
          secret: access.secret,
          artistName: link.displayName,
          message: page.message,
          stripeLink: link,
        );
    return paged;
  }

  /// For a page that makes another tip link for band [bandId] of [data]: the
  /// client to do it with, which the caller closes. [requests] are closed when
  /// they are not returned. Null when this device has no key for the band that
  /// fits it, or cannot read it now; the caller says it. Throws when Stripe
  /// cannot say whether it fits. [using] is told the key.
  Future<StripeRequests?> requestsForTipLink(
      StripeRequests requests, AccountDataRepository data, String bandId,
      {StripeKeyUsed? using}) async {
    // Without an account no other device can have moved the band.
    if (data is! FirestoreRepository) return requests;
    // A check that is under way knows whether the key fits.
    await _inTurn(() async {});
    return _requestsNow(requests, data, bandId, using: using);
  }

  /// Makes the links of the songs of band [bandId] of [data] at Stripe match
  /// what the band has, with [requests] of that band, which are closed
  /// afterwards. The links that others replace, and those of [removed] songs, go
  /// off once the band's fan page has heard of it ([publishSongs]).
  ///
  /// Each song is one turn, with the report of its link to the server, so no
  /// connect of this device comes between them, and other saves do not wait for
  /// all of them. Each turn starts from the settings as they are by then, and
  /// its link is saved at once. Songs that are not on sale by card get none.
  ///
  /// Null without [requests], or when their key does not fit the band any more:
  /// this device cannot change anything at Stripe. When Stripe cannot say
  /// whether it fits, nothing changes there, which counts as a failure. New
  /// links are switched off again when the band was deleted meanwhile, or when
  /// this device was signed out before it could save them: the band then keeps
  /// its old ones. [using] is told the key.
  Future<SongLinkSyncOutcome?> syncSongLinks(
    StripeRequests? requests,
    AccountDataRepository data,
    String bandId, {
    List<SongEntry> removed = const [],
    StripeKeyUsed? using,
  }) async {
    await _noteReplacedLinks(
        bandId, [for (final song in removed) ?song.stripe?.paymentLinkId]);
    if (requests == null) return null;
    final app = ref.read(appStateProvider.notifier);
    StripeRequests? client = requests;
    var songs = data.readBandSettings(bandId).songRequests.songs;
    final seen = <String>{};
    final made = <String>[];
    final writes = <Future<void>>[];
    final tooCheap = <String>[];
    var failures = 0;
    var capReached = false, offline = false, unfit = false;
    StripeProblem? keyProblem;
    // The tip link Stripe was asked about, to know whether the key fits.
    (String?,)? askedAbout;

    /// False when there is nothing left to do.
    Future<bool> next() async {
      if (!_takesChanges(data) || app.bandDeleted(data, bandId)) return false;
      final settings = data.readBandSettings(bandId).songRequests;
      final currency = _songCurrency(data, bandId);
      songs = settings.songs;
      final open = [
        if (_sellsByCard(data, bandId))
          for (final song in songs)
            if (!seen.contains(song.id) &&
                StripeSongLinkSync.concerns(song, settings, currency))
              song,
      ];
      if (offline) {
        failures += open.length;
        return false;
      }
      if (open.isEmpty) return false;
      final song = open.first;

      final link = data.readTipJar(bandId)?.paymentLinkId;
      final asked = client!;
      client = null; // It closes the one it does not return.
      try {
        client = await _requestsNow(asked, data, bandId,
            using: using, changes: askedAbout != (link,));
      } catch (e) {
        final problem = stripeProblemOf(e);
        debugPrint('stripe song links: ${e.runtimeType}');
        failures++;
        if (problem.needsNewKey) keyProblem = problem;
        return false;
      }
      askedAbout = (link,);
      final now = client;
      if (now == null) {
        unfit = true;
        return false;
      }
      final done = await StripeSongLinkSync(
        now,
        capReached: capReached,
        announce: (links) async {
          await _noteReplacedLinks(bandId, links.keys);
          if (data is FirestoreRepository &&
              (data.readStripeConnection(bandId)?.onDevices ?? false)) {
            await _syncLinks(data, bandId, requestLinks: links);
          }
        },
      ).sync(
        next: settings.copyWith(songs: [song]),
        currency: currency,
      );
      failures += done.failures;
      capReached = done.capReached;
      offline = done.offline;
      tooCheap.addAll(done.tooCheap);
      keyProblem ??= done.keyProblem;
      seen.add(song.id);

      final record = done.songs.single.stripe;
      if (record == song.stripe) return true;
      final fresh = record?.paymentLinkId != song.stripe?.paymentLinkId
          ? record?.paymentLinkId
          : null;
      if (song.stripe?.paymentLinkId case final old?
          when old != record?.paymentLinkId) {
        await _noteReplacedLinks(bandId, [old]);
      }
      // Read again: the artist goes on while Stripe is asked.
      final current = data.readBandSettings(bandId).songRequests;
      if (!app.hasBand(data, bandId) ||
          !current.songs.any((other) => other.id == song.id)) {
        if (fresh != null) await _switchOff(now, [fresh]);
        return true;
      }
      songs = [
        for (final other in current.songs)
          other.id == song.id ? other.copyWith(stripe: record) : other,
      ];
      writes.add(app.saveSongRequests(
          data, bandId, current.copyWith(songs: songs))
        ..ignore());
      if (fresh != null) made.add(fresh);
      return true;
    }

    try {
      while (await _inTurn(next, data: data)) {}
      // Without a network the database may take for ever: the line goes on.
      await Future.wait(writes);
      if (app.bandDeleted(data, bandId)) await _switchOff(client, made);
      if (data.readRelayJar(bandId) == null) {
        unawaited(_retireReplacedLinks(data, bandId));
      }
      return unfit
          ? null
          : SongLinkSyncOutcome(
              songs: songs,
              failures: failures,
              capReached: capReached,
              tooCheap: tooCheap,
              offline: offline,
              keyProblem: keyProblem,
            );
    } catch (_) {
      if (app.bandDeleted(data, bandId)) await _switchOff(client, made);
      unawaited(_retireReplacedLinks(data, bandId));
      rethrow;
    } finally {
      client?.close();
    }
  }

  /// Switches off [links] that nobody shows: the band or the song is gone.
  Future<void> _switchOff(StripeRequests? requests, List<String> links) async {
    for (final link in links) {
      try {
        await requests?.deactivateSongLink(link);
      } catch (_) {
        // Best effort.
      }
    }
  }

  /// [asked] was made before its turn came. What it waited for can have brought
  /// band [bandId] of [data] another key, or found out that its key belongs to a
  /// Stripe account the band has left: a link made there would pay into the
  /// wrong one. Null when there is no key that fits. [asked] is closed when it
  /// is not returned.
  ///
  /// A check that failed found out nothing, so a save that [changes] something
  /// at Stripe asks there itself. When Stripe says no, the app knows from then
  /// on that the key does not fit. Throws when Stripe does not say.
  ///
  /// [using] is told the key: a refusal that comes later is about that one.
  Future<StripeRequests?> _requestsNow(
      StripeRequests asked, AccountDataRepository data, String bandId,
      {bool changes = true, StripeKeyUsed? using}) async {
    final jar = data.readTipJar(bandId);
    StripeRequests? requests;
    try {
      final key = await data.readApiKey(bandId);
      asked.close();
      if (key != null && _fitsJar(bandId, key, jar)) {
        requests = StripeRequests(_client(key));
        using?.call((bandId: bandId, key: key));
      }
    } catch (_) {
      // Locked keychain: the key from before has to do.
      _unfit(bandId, jar) ? asked.close() : requests = asked;
    }
    // A band without a link has nothing to compare with.
    if (requests == null || jar == null || !changes) return requests;
    try {
      if (await requests.linkVisible(jar.paymentLinkId)) return requests;
    } catch (_) {
      requests.close();
      rethrow;
    }
    requests.close();
    // Without an account no check would ever take that back.
    if (data is FirestoreRepository) {
      final local = ref.read(localStoreProvider);
      await local.saveStripeDeviceState(
          bandId,
          local
              .readStripeDeviceState(bandId)
              .copyWith(unfitFor: jar.paymentLinkId));
      if (_isOpen(bandId)) {
        await ref.read(appStateProvider.notifier).refreshStripe();
      }
    }
    return null;
  }

  // --- Details ---

  /// Saves the name, the currency and the thank-you message of the open band
  /// everywhere they live: at Stripe, on its fan page and in the app. The band
  /// is the one that is open now, whichever is open when Stripe or the server
  /// has answered.
  ///
  /// Another currency switches the song requests off ([_withoutSongs]), and
  /// takes another tip link. The old one is switched off once the band and its
  /// fan page have the new one; when the band cannot take it, the new one is
  /// switched off again ([_retireReplacedLinks]). Throws when the band did not get its
  /// whole change: [BandGone] when the band was deleted.
  ///
  /// It does not wait for the database, which answers only with a network: the
  /// change is made on this device and is sent when there is one. What is
  /// returned fails when the database turns it down.
  ///
  /// [using] is told the key it works with at Stripe.
  Future<DetailsSave> saveDetails({
    required String name,
    required String currency,
    required String thankYouMessage,
    String? country,
    StripeKeyUsed? using,
  }) {
    final data = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final app = ref.read(appStateProvider);
    final AppState(accountId: bandId, tipJar: jar) = app;
    final atStripe =
        app.detailsAtStripeChange(name, currency, thankYouMessage);
    final songLinks = app.songCurrency != currency &&
        app.band.songRequests.stripeLinkTargets.isNotEmpty;
    var requests = atStripe || songLinks
        ? ref.read(stripeRequestsFactoryProvider)()
        : null;

    void mustStand() {
      if (!_takesChanges(data) || !notifier.hasBand(data, bandId)) {
        throw _takesChanges(data) ? const BandGone() : const DetailsNotSaved();
      }
      if (atStripe &&
          data.readTipJar(bandId)?.paymentLinkId != jar!.paymentLinkId) {
        throw const DetailsNotSaved();
      }
    }

    final writes = <Future<void>>[];
    Future<void> write(Future<void> answer) {
      writes.add(answer..ignore());
      return answer;
    }

    /// The new link, and the database's answer to it.
    Future<({TipJar jar, Future<void> saved})> replaceLink(
        StripeRequests requests) async {
      final next = await requests.createTipJar(
        currency: currency,
        displayName: name,
        thankYouMessage: thankYouMessage,
      );
      await _noteReplacedLinks(
          bandId, [jar!.paymentLinkId, next.paymentLinkId]);
      await announceTipLink(requests, data, bandId, next);
      try {
        mustStand();
      } catch (_) {
        await requests.retireOrphan(next);
        rethrow;
      }
      return (
        jar: next,
        saved: write(
            notifier.setTipJar(data, bandId, next, takesItsName: false)),
      );
    }

    return _inTurn(() async {
      ({TipJar jar, Future<void> saved})? link;
      ({List<String> links, Future<void> saved})? off;
      var shown = false;

      Future<DetailsSave> change(_SongsOff? songs) async {
        mustStand();
        if (requests != null) {
          requests = await _requestsNow(requests!, data, bandId, using: using);
          if (requests == null) throw const DetailsNotSaved();
          mustStand();
        }
        if (atStripe && jar!.currency != currency) {
          final stripe = requests;
          if (stripe == null) {
            throw const DetailsNotSaved();
          }
          link = await replaceLink(stripe);
        } else if (atStripe) {
          // Name and message only: edited in place, the link lives.
          await requests?.updateTipJarDetails(
            productId: jar!.productId,
            paymentLinkId: jar.paymentLinkId,
            displayName: name,
            thankYouMessage: thankYouMessage,
          );
          mustStand();
          write(notifier.setTipJar(
              data,
              bandId,
              jar!.copyWith(
                  displayName: name, thankYouMessage: thankYouMessage),
              takesItsName: false));
        }

        RelayJar? page() => data.readRelayJar(bandId)?.copyWith(
            artistName: name, currency: currency, message: thankYouMessage);
        if (page() case final updated?) {
          if (await _pageSecret(data, bandId) case final secret?) {
            await pageClient(data, bandId).updateJar(
              jar: updated,
              secret: secret,
              artistName: name,
              message: thankYouMessage,
              stripeLink: data.readTipJar(bandId),
            );
            shown = true;
          }
        } else {
          shown = true;
        }
        // Together with the currency, or the other way round a song could be
        // sold for the old number.
        off = songs?.now();
        if (off case final off?) write(off.saved);
        // Read again: its other methods can have changed meanwhile.
        if (page() case final now?) {
          write(notifier.updateRelayJarLocal(data, bandId, now));
        }
        if (!notifier.hasBand(data, bandId)) mustStand();
        // The switcher's label, and both jars' names once more.
        write(notifier.renameBand(data, bandId, name,
            country: country,
            currency: currency,
            thankYouMessage: thankYouMessage));
        return (confirmed: Future.wait(writes)..ignore());
      }

      try {
        return await _withoutSongs(data, bandId, currency, change,
            ownLink: atStripe, turnsPage: true);
      } finally {
        final stripe = requests;
        unawaited((link?.saved ?? Future<void>.value())
            .then((_) => true, onError: (_) => false)
            .then((confirmed) => _retireReplacedLinks(data, bandId,
                offPage: shown && confirmed && link != null
                    ? [jar!.paymentLinkId]
                    : null)));
        unawaited(Future.wait([
          if (off case final off? when stripe != null)
            _retireSongLinksOf(stripe, data, bandId,
                links: off.links,
                saved: Future.wait([off.saved, ?link?.saved])),
        ]).whenComplete(() => stripe?.close()));
      }
    });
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

  /// Tells the server the band's links when it may lack some, finishes an
  /// interrupted connect and repairs the webhook when it is broken, then hands
  /// the server what it missed. Failures are silent: the
  /// next start of the app or of a set tries again. False when Stripe or the
  /// server could not be asked. A key that Stripe refused is not asked about
  /// again.
  Future<bool> check() {
    final account = _repo?.uid;
    return _checks[account] ??= _inTurn(() async {
      unawaited(_checks.remove(account));
      final repo = _repo;
      // The account that is open now has its own check.
      if (repo?.uid != account) return true;
      var app = ref.read(appStateProvider);
      final bandId = app.accountId;
      if (app.demo || bandId.isEmpty) return true;
      if (repo == null) {
        unawaited(_retireReplacedLinks(
            ref.read(accountDataRepositoryProvider), bandId));
        return true;
      }
      if (!repo.isWarm) return false;
      // A device whose key is missing or does not work can do some of this,
      // too.
      var reported = true;
      try {
        await _connector(repo).reportLinks(bandId,
            useKey: app.stripeKeyTrouble != StripeKeyTrouble.dead);
      } catch (e) {
        debugPrint('stripe links: $e');
        reported = false;
      }
      if (!_isOpen(bandId)) return true;
      app = ref.read(appStateProvider);
      // Then a refusal can be about the key that is not confirmed yet.
      var resumes = true;
      try {
        await _forgetReplacedWebhooks(repo);
        resumes = await repo.readPendingKey(bandId) != null;
        if (!resumes &&
            // A repair would work against the disconnect that is not finished
            // ([settleLeftovers]).
            (app.tipLinkOff || app.stripeKeyTrouble == StripeKeyTrouble.dead)) {
          if (_isDisconnected(_stripeHere(repo, bandId))) {
            unawaited(_retireReplacedLinks(repo, bandId));
          }
          return reported;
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
        unawaited(_retireReplacedLinks(repo, bandId));
        if (verdict == StripeCheckVerdict.healthy) {
          unawaited(_afterCheck(repo, bandId));
          if (ref
              .read(localStoreProvider)
              .readStripeDeviceState(bandId)
              .makingSongLinks) {
            unawaited(_makeSongLinks(repo, bandId));
          }
        }
        return reported;
      } catch (e) {
        debugPrint('stripe check: $e');
        if (!resumes &&
            _isOpen(bandId) &&
            stripeProblemOf(e) == StripeProblem.dead) {
          _known = _nowIn(repo, bandId);
          ref.read(appStateProvider.notifier).stripeKeyRefused(app.keyInUse);
          return reported;
        }
        return false;
      } finally {
        await _showLeftovers();
      }
    });
  }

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
  /// fits. When the connection may lack one of the band's links, [songLinks]
  /// included, the server has to be told.
  void connectionSeen(String? connectionId, String? paymentLinkId,
      Iterable<String> songLinks) {
    if ((connectionId, paymentLinkId) == _known &&
        _reported(connectionId, [?paymentLinkId, ...songLinks])) {
      return;
    }
    unawaited(check());
  }

  bool _reported(String? connectionId, List<String> links) {
    final app = ref.read(appStateProvider);
    return !(app.stripeConnection?.onDevices ?? false) ||
        ref
            .read(localStoreProvider)
            .readStripeDeviceState(app.accountId)
            .knows(connectionId, links);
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
    // The server may have learned of a link after it ignored a tip through it.
    var again = false;
    _catchingUp = true;
    final requests = StripeRequests(_client(key));
    try {
      final done = await StripeCatchUp(
        requests: requests,
        api: _api(repo),
        bandId: bandId,
        jar: jar,
        // Until the replaced ones are off, a fan can pay through them.
        songLinks: [
          ...repo.readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
          ...notes.replacedLinks,
        ],
      ).run(since: since);
      if (done == null) return;
      final now = local.readStripeDeviceState(bandId);
      again = now.caughtUpToMs != notes.caughtUpToMs ||
          now.reportedTo != null &&
              !notes.knows(now.reportedTo, now.reportedLinks);
      if (!again) {
        await local.saveStripeDeviceState(
            bandId, now.copyWith(caughtUpToMs: done));
      }
    } catch (e) {
      debugPrint('stripe catch-up: ${e.runtimeType}');
    } finally {
      _catchingUp = false;
      requests.close();
    }
    if (again) await catchUp(repo, bandId);
  }

  // --- The device entry ---

  /// Whether [key] is known not to be good for [bandId], like after the band
  /// went to another Stripe account. Such a key helps nobody, so neither this
  /// device nor another one may count on it.
  bool fits(String bandId, String key) => _fitsJar(
      bandId, key, ref.read(accountDataRepositoryProvider).readTipJar(bandId));

  bool _fitsJar(String bandId, String key, TipJar? jar) {
    return jar == null ||
        stripeKeyIsLive(key) == jar.livemode && !_unfit(bandId, jar);
  }

  /// Whether a check found that this device's key cannot see [jar].
  bool _unfit(String bandId, TipJar? jar) =>
      jar != null &&
      ref.read(localStoreProvider).readStripeDeviceState(bandId).unfitFor ==
          jar.paymentLinkId;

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
    // Not waited for: offline there is no answer.
    unawaited(ref
        .read(deviceRegistryProvider)
        .publishStripeKeys(repo.uid, tails, transfer: transfer));
  }

  /// Removes the key of the band that is open now, whichever is open when the
  /// turn comes.
  Future<void> removeKey() {
    final repo = ref.read(accountDataRepositoryProvider);
    final bandId = ref.read(appStateProvider).accountId;
    return _inTurn(() async {
      final here = _stripeHere(repo, bandId);
      if (repo is FirestoreRepository &&
          _hasLeft(bandId, here) &&
          _replacedLinks(bandId).isNotEmpty) {
        StripeBand? band = here;
        try {
          band = await repo.fetchStripeBand(bandId);
        } catch (_) {
          // The key goes all the same.
        }
        // Connected again: the usual rules.
        if (band != null && _hasLeft(bandId, band)) {
          await _dropReplacedLinks(repo, bandId, band, last: true);
        }
      }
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
      {required String transfer}) {
    final account = _repo?.uid;
    return _inTurn(() async {
      final repo = _repo;
      if (repo == null ||
          repo.uid != account ||
          ref.read(artistKindProvider) != ArtistKind.signedIn ||
          ref.read(deviceKindProvider) == DeviceKind.venue) {
        throw const StripeConnectException(StripeConnectFailure.server);
      }
      try {
        await _leaveOldLinks(repo, bandId, key);
        await _connector(repo).adopt(bandId, key);
      } finally {
        await _showLeftovers();
      }
      if (_isOpen(bandId)) {
        _known = _nowIn(repo, bandId);
        await ref
            .read(appStateProvider.notifier)
            .refreshStripe(keyWorks: true);
        state = StripeCheckVerdict.healthy;
        _askAgain();
        unawaited(_afterCheck(repo, bandId));
      }
      // The other device waits for this entry. Without a network it is
      // written later, and the key is here all the same.
      unawaited(publishKeys(transfer: transfer));
      // A disconnect may have waited for a key.
      unawaited(settleLeftovers(ask: true));
    });
  }

  // --- Leaving ---

  /// How many pages for a new key are open.
  int _keyPages = 0;

  /// A page for a new key opens: the artist may want this band on Stripe again,
  /// so the app finishes no disconnect by itself until it is closed with
  /// [keyPageClosed].
  void keyPageOpened() => _keyPages++;

  void keyPageClosed() => _keyPages--;

  /// The artist goes for a key for the open band, in Stripe or from another
  /// device. From here on, also after a restart, only the artist finishes a
  /// disconnect that was cut off.
  Future<void> goesForKey() async {
    final repo = _repo;
    if (repo == null) return;
    await ref
        .read(stripeLeftoversProvider.notifier)
        .connectingAgain(repo.uid, ref.read(appStateProvider).accountId);
  }

  /// Disconnects band [bandId], and touches no other one: until this is done
  /// the artist can open another. With a working key the webhook and the links
  /// are removed at Stripe first; when Stripe cannot be reached nothing
  /// happens at all, and the error is thrown: [StripeTipLinkOff] when it was
  /// too late for that. The app then finishes by itself as soon as it can
  /// ([settleLeftovers]), also after a restart. The error is also thrown when
  /// the server cannot name the webhook of a band that has not moved. Returns
  /// what stays there, held for the caller to show.
  Future<KeptLeftovers?> disconnect(String bandId) {
    final data = ref.read(accountDataRepositoryProvider);
    return _inTurn(() async {
      if (ref.read(accountDataRepositoryProvider) != data) {
        // Another account is open by now.
        throw const StripeNetworkException('Could not reach live.tips.');
      }
      try {
        return await _disconnect(data, bandId);
      } finally {
        _showOffTipLinks();
      }
    });
  }

  /// [resumes] is the list of the disconnect that this one goes on with.
  Future<KeptLeftovers?> _disconnect(AccountDataRepository data, String bandId,
      {KeptLeftovers? resumes}) async {
    final repo = data is FirestoreRepository ? data : null;
    final connection = data.readStripeConnection(bandId);
    final jar = data.readTipJar(bandId);
    var left = const StripeLeftovers(bandName: '');
    var linkOff = false;
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    StripeLeavingAttempt? attempt;
    if (repo != null) {
      final cleanUp = await askForWebhook(await cleanUpFor(bandId), of: repo);
      attempt = await leftovers.begin(StripeLeaving.disconnect, [cleanUp],
          of: repo.uid, resumes: resumes != null);
      try {
        left = await cleanUp.run(
            onTipLinkOff: () => leftovers.tipLinkIsOff(attempt!));
        await leftovers.narrow(attempt, left);
      } on StripeApiException catch (e) {
        cleanUp.tipLinkOff
            ? await leftovers.unclear(attempt, ask: resumes == null)
            : await leftovers.refused(attempt, ask: resumes == null);
        // Stripe turned the key down: that is another question.
        if (e.statusCode == 401 || !cleanUp.tipLinkOff) rethrow;
        throw const StripeTipLinkOff();
      } catch (_) {
        // Without a network nobody knows whether the link is off by now.
        await leftovers.unclear(attempt, ask: resumes == null);
        if (cleanUp.tipLinkOff) throw const StripeTipLinkOff();
        rethrow;
      }
      linkOff = cleanUp.tipLinkOff;
    }
    try {
      if (resumes != null) {
        final now = await repo!.fetchStripeBand(bandId);
        if (now == null ||
            _letGo(resumes, now) != null ||
            _keyPages > 0 ||
            leftovers.isConnectingAgain(repo.uid, bandId)) {
          // Another device was faster, or the artist connects again. The next
          // look sorts it out.
          throw const StripeNetworkException('The band has changed.');
        }
      }
      await ref
          .read(appStateProvider.notifier)
          // The one from the start: another device may have connected the band
          // again while Stripe was asked.
          .disconnectStripe(data, bandId,
              connectionId: connection?.connectionId);
    } catch (e) {
      if (attempt != null) {
        // The server's no, or the one above. Of a lost answer nobody knows.
        if (linkOff && (resumes != null || e is StripeApiException)) {
          linkOff = !await _undoFor(repo!, bandId);
        }
        await leftovers.unclear(attempt, ask: resumes == null);
      }
      if (linkOff) throw const StripeTipLinkOff();
      rethrow;
    }
    if (attempt != null) {
      await leftovers.confirm(attempt);
      // Off, or in that list.
      await _forgetReplacedLinks(bandId, _replacedLinks(bandId).toSet());
      // Without a tip link the list has no links.
      if (jar != null) {
        await _forgetLeavingLinks(bandId, {
          for (final cleanUp in attempt.cleanUps) ...cleanUp.linkIds,
        });
      }
    }
    if (repo != null) await leftovers.closeDisconnect(repo.uid, bandId);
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
  }

  /// What fans and the artist know the band as.
  static String nameOf(AccountDataRepository repo, String bandId) =>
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
    await _forgetOldWebhook(bandId);
    await _pointTipPageAt(repo, bandId, null);
    await _dropSongLinks(repo, bandId);
    // Also when the database has not confirmed it yet.
    if (repo is FirestoreRepository) {
      await ref.read(localStoreProvider).noteAccountCopy(repo.uid, bandId,
          tipJar: null,
          links: const [],
          page: repo.readRelayJar(bandId)?.jarId,
          confirmed: true);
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
  /// it has, and are dropped after a day. A disconnect that stopped after the
  /// tip link was switched off is finished instead.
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
      _showOffTipLinks();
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
        if (letGo == null) {
          await _resumeDisconnect(repo, kept, band);
          continue;
        }
        if (letGo) {
          // Something changed since the server was read: another look.
          if (!await repo.clearDisconnectedTipJar(mark.bandId, kept.id)) {
            _looked = null;
            continue;
          }
          done.add(mark.bandId);
          await _finish(repo, kept, bandGone: false);
        } else if (await _switchBackOn(repo, kept, band) && kept.tipLinkOff) {
          // It did not look at the key while the tip link was off.
          unawaited(check());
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
        if (!kept.tipLinkOff && kept.unconfirmed!.agedAt(now)) kept,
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
      // No connection of an earlier version can be made any more: one that
      // stands is the one from then.
      return !connection.onDevices || connection.connectionId == before
          ? null
          : false;
    }
    // A guest has no connection, only the tip link.
    return before != null ||
            kept.unconfirmed!.connectedAtMs != null ||
            link == null
        ? true
        : null;
  }

  /// Whether the tip link of [kept] is off at Stripe. Null when this device has
  /// no key that could say so.
  Future<bool?> _tipLinkOff(FirestoreRepository repo, KeptLeftovers kept) async {
    final bandId = kept.unconfirmed!.bandId;
    final key = await workingKey(bandId);
    if (key == null) return null;
    final requests = StripeRequests(_client(key));
    try {
      return switch (await requests.linkActive(kept.id)) {
        null => null,
        final active => !active,
      };
    } on StripeApiException catch (e) {
      if (e.isAuthError && _isOpen(bandId)) {
        final app = ref.read(appStateProvider);
        if (app.apiKey == key) {
          ref.read(appStateProvider.notifier).stripeKeyRefused(app.keyInUse);
        }
      }
      if (e.isAuthError || e.isPermissionError) return null;
      rethrow;
    } finally {
      requests.close();
    }
  }

  /// [_switchBackOn] for the disconnect of band [bandId] that was just refused.
  /// False also when the band has no other connection.
  Future<bool> _undoFor(FirestoreRepository repo, String bandId) async {
    final kept = ref
        .read(localStoreProvider)
        .readStripeLeftovers()
        .where((kept) =>
            kept.uid == repo.uid &&
            kept.unconfirmed?.leaving == StripeLeaving.disconnect &&
            kept.unconfirmed!.bandId == bandId)
        .firstOrNull;
    if (kept == null) return false;
    try {
      final band = await repo.fetchStripeBand(bandId);
      return band != null &&
          _letGo(kept, band) == false &&
          await _switchBackOn(repo, kept, band);
    } catch (_) {
      return false; // The next look tries again.
    }
  }

  /// [band] has got another connection since the disconnect of [kept] began. If
  /// it still has the same tip link, everything this device switched off goes on
  /// again, the songs' links included. True when nothing is left to do, and
  /// [kept] is dropped then. Otherwise the next look tries again.
  Future<bool> _switchBackOn(
      FirestoreRepository repo, KeptLeftovers kept, StripeBand band) async {
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final UnconfirmedLeaving(:bandId, :linkIds) = kept.unconfirmed!;
    if ((kept.tipLinkOff || linkIds.isNotEmpty) &&
        band.tipJar?.paymentLinkId == kept.id) {
      if (_plays) {
        _looked = null;
        return false;
      }
      StripeRequests? requests;
      try {
        final key = await repo.readApiKey(bandId);
        // Without a key that fits, this device can neither do it nor find out.
        if (key != null && _fitsJar(bandId, key, band.tipJar)) {
          final links = _linksOf(band);
          // If the app is closed now and the band is disconnected meanwhile,
          // they are switched off again ([_finish]). So are the ones the band
          // has replaced: the disconnect may not have got to them.
          await ref.read(localStoreProvider).keepStripeLeftovers(
              kept.withLinksOn({...links, ..._replacedLinks(bandId)}.toList()));
          requests = StripeRequests(_client(key));
          for (final id in links) {
            try {
              await requests.activatePaymentLink(id);
            } on StripeApiException catch (e) {
              if (!e.isNotFound) rethrow;
            }
          }
          // The other device may be disconnecting the band by now, which takes
          // it two steps.
          await Future<void>.delayed(ref.read(stripeRepairDelayProvider));
          final now = await repo.fetchStripeBand(bandId);
          final gone = now?.connection == null;
          final used = gone ? const [] : _linksOf(now!);
          // While the band is connected its fan page may show a replaced one.
          for (final id in {...links, if (gone) ..._replacedLinks(bandId)}) {
            if (!used.contains(id)) await requests.deactivatePaymentLink(id);
          }
        }
      } catch (e) {
        debugPrint('stripe links, on again: ${e.runtimeType}');
        // Such a key is like none: it will not work at the next look either.
        if (e is! StripeApiException ||
            !e.isAuthError && !e.isPermissionError) {
          _looked = null;
          return false;
        }
      } finally {
        requests?.close();
      }
    }
    await leftovers.read([kept]);
    return true;
  }

  /// The tip link first.
  static List<String> _linksOf(StripeBand band) => [
        ?band.tipJar?.paymentLinkId,
        ...band.settings.songRequests.stripeLinkTargets.keys,
      ];

  /// Goes on with the disconnect of [kept], which the artist has confirmed.
  /// The server still has the band as it was then ([band]), but that alone does
  /// not prove that nobody connected it again: a guest's connection leaves no
  /// trace there. A link that works does. Without a key that can look, it goes
  /// on only when nothing else is left to remove at Stripe. Once the artist
  /// connects the band again, or may be about to, it only looks.
  Future<void> _resumeDisconnect(
      FirestoreRepository repo, KeptLeftovers kept, StripeBand band) async {
    final bandId = kept.unconfirmed!.bandId;
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    if (_plays) {
      _looked = null;
      return;
    }
    try {
      var list = kept;
      if (band.connection == null || band.connection!.onDevices) {
        final off = await _tipLinkOff(repo, kept);
        if (off == false) {
          await leftovers.read([kept]);
          _showOffTipLinks();
          unawaited(check());
          return;
        }
        if (off == true && !kept.tipLinkOff) {
          final local = ref.read(localStoreProvider);
          // As it is now: Stripe took its time.
          final now = local
              .readStripeLeftovers()
              .where((now) => now.key == kept.key && now.unconfirmed != null)
              .firstOrNull;
          if (now == null) return;
          list = now.withTipLinkOff();
          await local.keepStripeLeftovers(list);
        }
        if (off == null && !(await cleanUpFor(bandId)).all.isEmpty) return;
      }
      if (!list.tipLinkOff ||
          leftovers.isConnectingAgain(repo.uid, bandId)) {
        return;
      }
      if (!repo.isWarm ||
          _plays ||
          _keyPages > 0 ||
          _letGo(list, _stripeHere(repo, bandId)) != null) {
        // Not the moment: this device does not know the band yet, or plays, or
        // the artist has a page for a new key open.
        _looked = null;
        return;
      }
      final stays = await _disconnect(repo, bandId, resumes: list);
      if (stays != null) await leftovers.release(stays);
    } catch (e) {
      // Home says that it is not finished, and the next look tries again.
      _looked = null;
      debugPrint('stripe disconnect, finishing: ${e.runtimeType}');
    }
  }

  /// During a set nothing asks Stripe about an open disconnect.
  bool get _plays => ref.read(liveSessionProvider) != null;

  static StripeBand _stripeHere(AccountDataRepository repo, String bandId) => (
        connection: repo.readStripeConnection(bandId),
        tipJar: repo.readTipJar(bandId),
        settings: repo.readBandSettings(bandId),
      );

  /// The server did what [kept] was saved for.
  Future<void> _finish(FirestoreRepository repo, KeptLeftovers kept,
      {required bool bandGone}) async {
    final bandId = kept.unconfirmed!.bandId;
    final left = await (await _cleanUpOf(repo, kept)).runAfterwards();
    if (bandGone) await _forgetBand(repo, bandId);
    await ref.read(stripeLeftoversProvider.notifier).settled(
        KeptLeftovers(kept.id, left, uid: _ofAccount(kept) ? null : kept.uid),
        before: kept);
    if (bandGone) return;
    // Those are off, or in that list. The rest was replaced since.
    final done = {
      ...kept.unconfirmed!.linkIds,
      for (final link in left.linkList) link.id,
    };
    await _forgetReplacedLinks(bandId, done);
    await _forgetLeavingLinks(bandId, done);
    try {
      await _dropReplacedLinks(repo, bandId, _stripeHere(repo, bandId),
          last: true);
    } catch (_) {
      // Locked keychain: they stay noted.
    }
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

  /// Whether this device is leaving account [uid] right now. Its session may
  /// take a few seconds to end, and until then the account looks signed in.
  bool isLeaving(String uid) => _leaving.contains(uid);

  /// The server did delete account [uid]: the app leaves it like after a normal
  /// deletion. Not [deleted]: the artist signed this device out of it.
  Future<void> leaveAccount(String uid, {bool deleted = true}) async {
    _leaving.add(uid);
    if (deleted) ref.read(goneAccountsProvider).add(uid);
    try {
      await ref
          .read(closedToSetsProvider)
          .during(uid, () => _leaveAccount(uid, deleted));
    } finally {
      _leaving.remove(uid);
    }
  }

  Future<void> _leaveAccount(String uid, bool deleted) async {
    final local = ref.read(localStoreProvider);
    // Home stays as it is while a set runs.
    if (deleted) ref.read(liveSessionProvider.notifier).accountDeleted(uid);
    if (ref.read(accountsDirectoryProvider).activeAccountId == uid) {
      ref.read(accountClosingProvider.notifier).tell();
    }
    // First: the open profile may have to be read again after it.
    if (deleted) await local.letGoOfAccount(uid);
    final wasOpen = await ref.read(leaveAccountProvider)(uid);
    if (deleted) await local.disownStripeLeftovers(uid);
    if (!ref.mounted) return;
    if (deleted && !wasOpen) {
      ref.read(appStateProvider.notifier).onLetGoOfAccount();
    }
    // With another account or profile open it would read as if that one were
    // gone. After a restart the account may not have been opened again.
    if (wasOpen ||
        ref.read(accountsDirectoryProvider).active.isLocal &&
            ref.read(appStateProvider).accounts.isEmpty) {
      ref
          .read((deleted ? accountGoneProvider : signedOutHereProvider).notifier)
          .tell();
    } else {
      ref.read(profileMoveProvider.notifier).endInto(uid);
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
          // The device that deleted it does not know them.
          if (!local.bandsBesides(repo.uid).contains(id)) {
            await _connector(repo).leaveBehind(id, null);
            await _dropReplacedLinks(repo, id,
                (connection: null, tipJar: null, settings: const BandSettings()),
                last: true);
          }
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
    await local.letGoInAccount(repo.uid, bandId);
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
  /// key that can do it when this device has one. The webhook of a band that
  /// has not moved is missing: only the server knows it ([askForWebhook]).
  /// Without an account nothing the account's copy uses is in it, and a link in
  /// doubt is only listed ([OtherCopy]). Everything the account's copy uses is
  /// in doubt when nobody could say whether it is still there ([unsure],
  /// [ProfileSaveNotifier.copyOfEarlierMove]). The accounts [gone] have none any
  /// more. The band is one of [data], or of what is open.
  Future<StripeCleanUp> cleanUpFor(String bandId,
      {AccountDataRepository? data,
      bool unsure = false,
      Set<String> gone = const {}}) async {
    final AccountDataRepository repo =
        data ?? ref.read(accountDataRepositoryProvider);
    final name = repo
            .listBands()
            .where((band) => band.id == bandId)
            .firstOrNull
            ?.name ??
        '';
    if (repo is! FirestoreRepository &&
        (repo.readTipJar(bandId)?.isDemo ?? false)) {
      return StripeCleanUp(
          requests: null, all: StripeLeftovers(bandName: name));
    }
    return _cleanUpOfBand(repo, bandId, name, _stripeHere(repo, bandId),
        unsure: unsure, gone: gone);
  }

  Future<StripeCleanUp> _cleanUpOfBand(
      AccountDataRepository repo, String bandId, String name, StripeBand band,
      {bool unsure = false, Set<String> gone = const {}}) async {
    final (:connection, tipJar: jar, :settings) = band;
    final notes = ref.read(localStoreProvider).readStripeDeviceState(bandId);
    final songLinks = settings.songRequests.stripeLinkTargets;
    // The second ones when a change of the Stripe account is not finished.
    final known = _otherCopy(repo, bandId, gone: gone);
    final copy = unsure ? known.unconfirmed : known;
    // An account lets go of all its links, whoever else has them.
    final spares = repo is FirestoreRepository ? const OtherCopy() : copy;
    final replaced = {...notes.replacedLinks, ...notes.leavingLinks}
      ..removeAll(_linksOf(band))
      ..removeWhere(copy.uses.contains);
    StripeLeftLink? listed(String id, {String? song}) => spares.uses.contains(id)
        ? null
        : StripeLeftLink(id, song: song, inAccount: spares.inDoubt(id));
    final endpointId = connection?.endpointId;
    final endpointIds = {?endpointId, ...notes.staleEndpoints}.toList();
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
    // Already switched off, and no song has one.
    final linksDone = !usable &&
        songLinks.isEmpty &&
        replaced.isEmpty &&
        ref
            .read(localStoreProvider)
            .readOffTipLinks()
            .contains(jar?.paymentLinkId);
    return StripeCleanUp(
      requests: usable ? StripeRequests(_client(key)) : null,
      all: StripeLeftovers.listing(
        bandName: name,
        pageName: jar?.displayName,
        webhook: connectionId == null
            ? notes.leftWebhook
            : stripeWebhookUrl(connectionId),
        // Without the one of the connection they would pass for all there is.
        webhookIds: (connectionId == null
                ? notes.leftWebhook == null
                : endpointId == null)
            ? const []
            : endpointIds,
        linkList: [
          // In an account a band without a tip link has no list.
          if ((jar != null || repo is! FirestoreRepository) && !linksDone) ...[
            if (jar != null) ?listed(jar.paymentLinkId),
            for (final MapEntry(key: id, value: song) in songLinks.entries)
              ?listed(id, song: song.title),
            for (final id in replaced) ?listed(id, song: ''),
          ],
        ],
        livemode: connection?.livemode ??
            jar?.livemode ??
            (key == null || stripeKeyIsLive(key)),
      ),
      endpointIds: endpointIds,
      linkIds: [
        for (final id in [?jar?.paymentLinkId, ...songLinks.keys, ...replaced])
          if (!spares.spares(id)) id,
      ],
      id: jar?.paymentLinkId ??
          songLinks.keys.firstOrNull ??
          replaced.firstOrNull,
      bandId: bandId,
      connectionId: connection == null ? null : connectionId ?? '',
      unmoved: connection != null && !connection.onDevices,
    );
  }

  /// Before a band is left: [cleanUp] with the webhook that only the server
  /// knows. It is noted on this device as well, for a try that breaks off after
  /// the server let go of the band. Throws, with nothing changed, when the
  /// server cannot be reached.
  ///
  /// The band is one of [of], or of the account that is open at the call.
  Future<StripeCleanUp> askForWebhook(StripeCleanUp cleanUp,
      {FirestoreRepository? of}) async {
    final repo = of ?? _repo;
    if (repo == null || !cleanUp.unmoved) return cleanUp;
    final local = ref.read(localStoreProvider);
    final bandId = cleanUp.bandId;
    final webhook = await repo.stripeWebhook(bandId);
    if (webhook == null) return cleanUp;
    // Or the note would stay when the account is deleted: the server may have
    // taken the band out of the account's list by then.
    await local.noteStripeKeyBand(repo.uid, bandId);
    final notes = local.readStripeDeviceState(bandId);
    await local.saveStripeDeviceState(
        bandId,
        notes.copyWith(
          leftWebhook: webhook.url,
          staleEndpoints:
              {...notes.staleEndpoints, webhook.endpointId}.toList(),
        ));
    return cleanUp.withWebhook(webhook);
  }

  /// The note of [askForWebhook], once nobody needs it any more.
  Future<void> _forgetOldWebhook(String bandId) async {
    final local = ref.read(localStoreProvider);
    final notes = local.readStripeDeviceState(bandId);
    if (notes.leftWebhook == null) return;
    await local.saveStripeDeviceState(
        bandId, notes.copyWith(leftWebhook: null));
  }

  /// The same for bands that have moved since, on whichever device: the move
  /// has replaced that webhook. A move this device has not finished still needs
  /// the note.
  Future<void> _forgetReplacedWebhooks(FirestoreRepository repo) async {
    for (final band in repo.listBands()) {
      if ((repo.readStripeConnection(band.id)?.onDevices ?? false) &&
          await repo.readPendingKey(band.id) == null) {
        await _forgetOldWebhook(band.id);
      }
    }
  }
}

/// What was to be saved has no band any more.
class BandGone implements Exception {
  const BandGone();
}

/// The band stands and did not get its change: its account has left this
/// device, it has another tip link by now, or this device's key does not fit it.
class DetailsNotSaved implements Exception {
  const DetailsNotSaved();
}

/// See [StripeKeyController._withoutSongs].
class _SongsOff {
  _SongsOff(this._switchOff);

  final ({List<String> links, Future<void> saved}) Function() _switchOff;

  /// The links that are to go off and the database's answer, once it is done.
  ({List<String> links, Future<void> saved})? done;

  ({List<String> links, Future<void> saved}) now() => done ??= _switchOff();
}

/// Told which key is used for something at Stripe.
typedef StripeKeyUsed = void Function(StripeKeyInUse key);

/// See [StripeKeyController.replaceTipPage].
typedef TipPageReplaced = ({Future<void> confirmed});

/// See [StripeKeyController.saveDetails].
typedef DetailsSave = ({Future<void> confirmed});

/// A disconnect stopped after the tip link was switched off.
class StripeTipLinkOff implements Exception {
  const StripeTipLinkOff();
}

/// See [StripeConnector.repairDelay].
final stripeRepairDelayProvider =
    Provider<Duration>((ref) => const Duration(seconds: 3));

/// How long the app leaves replaced links on after Stripe did not answer when it
/// was to switch one off.
final oldLinksPauseProvider =
    Provider<Duration>((ref) => const Duration(minutes: 5));

/// The accounts that turned out to be deleted since the app started: whatever
/// still waits for an answer has to know it after the app has left them, too.
/// One this device is only signed out of is not among them. Not in
/// [StripeKeyController] itself: [AppStateNotifier] cannot read what listens to
/// it.
final goneAccountsProvider = Provider<Set<String>>((ref) => {});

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
