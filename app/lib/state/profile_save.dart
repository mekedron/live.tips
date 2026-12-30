import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/install_prompt.dart';
import '../data/cloud_migrator.dart';
import '../data/firebase/firestore_redialer.dart';
import '../data/firebase/transact.dart';
import '../data/repository/firestore_repository.dart' show deleteBandDocs;
import '../data/local_store.dart';
import '../domain/app_account.dart';
import '../domain/band_account.dart';
import '../domain/profile_save.dart';
import '../domain/relay_jar.dart';
import '../domain/tip_method.dart';
import 'auth_providers.dart';
import 'cards_trip.dart';
import 'live_session_controller.dart';
import 'new_flow.dart';
import 'providers.dart';
import 'route_depth.dart';
import 'session_coordinator.dart';
import 'stripe_key_controller.dart';

/// A profile the sign-in has already, as our server knows it.
class SavedProfile {
  const SavedProfile({
    required this.id,
    required this.name,
    required this.ways,
    this.live = false,
  });

  final String id;
  final String name;
  final List<TipMethod> ways;

  /// Whether a set runs with it on another phone.
  final bool live;
}

enum SavePhase {
  /// Asks our server which profiles the sign-in has.
  looking,

  /// It has some, and the artist has to say which one to go on with.
  asking,

  /// The profiles of the phone are on their way.
  moving,

  /// It does not go on without the internet.
  offline,

  /// It failed three times, and not because of the internet.
  failed,

  /// Everything is in the account.
  done,
}

/// What the artist is shown of a [ProfileSaveRecord].
@immutable
class ProfileSave {
  const ProfileSave(
    this.phase, {
    required this.uid,
    this.bands = const [],
    this.found = const [],
    this.adds = false,
    this.decided = true,
  });

  final SavePhase phase;

  /// The account they go into.
  final String uid;

  /// The profiles of the phone this is about.
  final List<BandAccount> bands;

  /// What the sign-in has already, while [phase] is [SavePhase.asking].
  final List<SavedProfile> found;

  /// Whether they are added to an account that is open already.
  final bool adds;

  /// False as long as the question about [found] may still come.
  final bool decided;

  bool get underWay => switch (phase) {
        SavePhase.done => false,
        _ => true,
      };
}

/// What is known about the account's copy of a profile that is on the phone.
enum AccountCopy {
  none,
  there,

  /// It has the profile, but a move that was cut off may have brought only a
  /// part of it, or a tip has come to the phone since.
  part,

  /// Our server did not answer.
  unknown,

  /// It may have one: the answer can have got lost. Nobody is signed in to that
  /// account any more.
  signedOut,
}

/// How an attempt to open a saved profile ended.
enum OpenSaved { opened, offline, failed }

/// "Save your profile": brings the profiles of the phone into the account the
/// artist signed in to, and does not lose them on the way.
///
/// The profile on the phone stays open and usable until the account has
/// everything. What is left to do is written down ([ProfileSaveRecord]), so a
/// restart goes on. It goes on also when the new flow was switched off
/// meanwhile, except that it asks nothing then.
class ProfileSaveNotifier extends Notifier<ProfileSave?> {
  static const tries = 3;

  /// The pause before the next try. News of the internet ends it earlier.
  static const pause = Duration(seconds: 10);

  /// Without any news for so long, the internet is gone. Firestore itself does
  /// not say so: it waits.
  static const patience = Duration(seconds: 12);

  bool _running = false;
  Completer<void>? _pausing;
  Timer? _next;
  Completer<void>? _busy;
  Timer? _quiet;
  FirestoreRedialer? _redialer;

  LocalStore get _local => ref.read(localStoreProvider);

  @override
  ProfileSave? build() {
    // Whatever the last step waits for, see [_settled].
    ref
      ..listen(liveSessionProvider.select((live) => live != null), (_, live) {
        if (!live && !ref.read(appStateProvider).demo) {
          unawaited(ref.read(laterCardsProvider.notifier).setEnded());
        }
        _look(null, null);
      })
      ..listen(routeDepthProvider, _look)
      ..listen(cardsWaitProvider, _look)
      ..listen(appStateProvider.select((app) => (app.switching, app.demo)),
          _look)
      ..listen(accountsDirectoryProvider, _look)
      ..onDispose(() {
        _next?.cancel();
        _stopWaiting();
      });
    return null;
  }

  void _look(Object? _, Object? _) {
    if (_free) _finish(_busy);
  }

  static void _finish(Completer<void>? waiting) {
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  void _stopWaiting() {
    _quiet?.cancel();
    _quiet = null;
    _redialer?.dispose();
    _redialer = null;
  }

  FirebaseFirestore? _dbOf(String uid) =>
      ref.read(accountSessionsProvider).sessionFor(uid)?.firestore ??
      ref.read(firestoreProvider);

  /// Goes on with what is written down, if anything is. Called at the start,
  /// after the sign-in, and whenever it may work better than before: the app is
  /// back in front, the internet is back, the artist taps "Try again".
  Future<void> goOn() async {
    _finish(_pausing);
    // The question is on the screen, and its answer goes on.
    if (_running ||
        state?.phase == SavePhase.asking &&
            ref.read(accountsDirectoryProvider).active.isLocal) {
      return;
    }
    _running = true;
    try {
      await _work();
    } finally {
      _running = false;
      if (ref.mounted) _stopWaiting();
    }
  }

  List<BandAccount> _bandsOf(ProfileSaveRecord record) => [
        for (final band in _local.bandsWorthKeeping())
          if (record.only?.contains(band.id) ?? true) band,
      ];

  void _show(SavePhase phase, ProfileSaveRecord record,
      {List<SavedProfile> found = const [], List<BandAccount>? bands}) {
    state = ProfileSave(
      phase,
      uid: record.uid,
      bands: bands ?? _bandsOf(record),
      found: found,
      adds: record.only != null,
      decided: record.step != SaveStep.look,
    );
  }

  Future<void> _work() async {
    var failures = 0;
    while (ref.mounted) {
      final record = _local.readProfileSave();
      if (record == null) {
        if (state?.underWay ?? false) state = null;
        return;
      }
      final uid = record.uid;
      if (ref.read(authControllerProvider.notifier).signedInAs(uid) == null ||
          _dbOf(uid) == null) {
        // The sign-in is over. The profile is on the phone, and Home offers to
        // save it again.
        await _local.clearProfileSave();
        if (!ref.mounted) return;
        state = null;
        // Also when it was null: Home has something to offer again.
        ref.notifyListeners();
        return;
      }
      try {
        switch (record.step) {
          case SaveStep.look:
            // Without the new flow there is nobody to ask, and the profile on
            // the phone stays what it is.
            if (!ref.read(newFlowProvider)) return;
            final active = ref.read(accountsDirectoryProvider).activeAccountId;
            // Signed in to it by another way meanwhile, which has its own
            // question.
            if (active == uid) {
              await _local.clearProfileSave();
              continue;
            }
            // Another account is open. The question waits for the profile it is
            // about, if that is still here.
            if (active != kLocalAccountId) {
              if (_bandsOf(record).isEmpty) await undo();
              state = null;
              return;
            }
            // A try that will fail like the last one shows nothing new.
            if (state?.phase != SavePhase.offline) {
              _show(SavePhase.looking, record);
            }
            final found = await _found(uid);
            if (_goneFrom(record)) continue;
            _stopWaiting();
            if (found.isNotEmpty) {
              return _show(SavePhase.asking, record, found: found);
            }
            await _toMove(record);
          case SaveStep.move || SaveStep.clear:
            if (await _move(record)) return;
        }
        failures = 0;
      } catch (e) {
        if (!ref.mounted) return;
        _quiet?.cancel();
        debugPrint('saving the profile: $e');
        if (_goneFrom(record)) continue;
        final cause = e is CloudUploadException ? e.cause : e;
        if (isConnectionTrouble(cause)) {
          _offline(record);
        } else if (++failures >= tries) {
          return _show(SavePhase.failed, record);
        }
        await _rest();
      }
    }
  }

  bool _goneFrom(ProfileSaveRecord record) =>
      !ref.mounted || _local.readProfileSave()?.uid != record.uid;

  Future<void> _rest() async {
    final pausing = _pausing = Completer<void>();
    final timer = _next = Timer(pause, () => _finish(pausing));
    await pausing.future;
    timer.cancel();
  }

  void _offline(ProfileSaveRecord record) {
    _show(SavePhase.offline, _local.readProfileSave() ?? record);
    final db = _dbOf(record.uid);
    if (_redialer != null || db == null) return;
    _redialer = ref.read(firestoreRedialerFactoryProvider)(db)
      ..onRedialed = (() => _finish(_pausing))
      ..lost();
  }

  /// The profiles the account has, from the server and never from an old copy
  /// here: an empty copy does not mean that there is nothing. The phone's own
  /// are left out. A move that was cut off can have brought them there.
  Future<List<SavedProfile>> _found(String uid) async {
    final user = _dbOf(uid)!.collection('users').doc(uid);
    const server = GetOptions(source: Source.server);
    final bands = await user.collection('bands').get(server).timeout(patience);
    if (bands.metadata.isFromCache) {
      throw TimeoutException('no answer from the server');
    }
    final own = {
      for (final b in _local.readAccountsRegistry()?.accounts ??
          const <BandAccount>[])
        b.id,
    };
    // Deleted on another phone since they were sent. The artist saves them
    // again now.
    for (final id in own) {
      if (_local.readSentProfile(id)?.uid == uid &&
          !bands.docs.any((doc) => doc.id == id)) {
        await _local.forgetCopyIn(uid, id);
        await _local.clearSentProfile(id);
      }
    }
    final docs = [
      for (final doc in bands.docs)
        if (!own.contains(doc.id)) doc,
    ];
    if (docs.isEmpty) return const [];
    String? live;
    try {
      final current = await user
          .collection('live')
          .doc('current')
          .get(server)
          .timeout(patience);
      live = liveBandId(ActiveSessionInfo.fromData(current.data()));
    } catch (e) {
      // Only a mark in the list.
      debugPrint('saved profiles: no word about a set: $e');
    }
    docs.sort((a, b) => _createdAt(a).compareTo(_createdAt(b)));
    return [
      for (final doc in docs) ?_profileOf(doc.id, doc.data(), live: live),
    ];
  }

  static int _createdAt(DocumentSnapshot<Map<String, dynamic>> doc) =>
      (doc.data()?['createdAtMs'] as num?)?.toInt() ?? 0;

  static SavedProfile? _profileOf(String id, Map<String, dynamic> data,
      {String? live}) {
    RelayJar? page;
    if (data['relayJar'] case final Map raw) {
      try {
        page = RelayJar.fromJson(Map<String, dynamic>.from(raw));
      } catch (_) {
        // The rest of the profile is there all the same.
      }
    }
    final raw = data['name'];
    final name = raw is String ? raw.trim() : '';
    final ways = [
      if (page?.hasRevolut ?? false) TipMethod.revolut,
      if (page?.hasMobilePay ?? false) TipMethod.mobilepay,
      if (page?.hasMonzo ?? false) TipMethod.monzo,
      if (data['tipJar'] is Map) TipMethod.stripe,
    ];
    // Left behind by older versions: nobody made it, and nothing is in it.
    if (name.isEmpty && ways.isEmpty && data['hadPaymentMethod'] != true) {
      return null;
    }
    return SavedProfile(id: id, name: name, ways: ways, live: live == id);
  }

  Future<void> _toMove(ProfileSaveRecord record) async {
    // Asked and answered: "Move your profiles to this account?" must not come
    // on top.
    await _local.markCloudUploadOffered(
        record.uid, [for (final b in _bandsOf(record)) b.id]);
    await _local.saveProfileSave(record.copyWith(step: SaveStep.move));
  }

  /// Whether nobody works with the profiles on this phone. The artist may be in
  /// the middle of a set, or of typing something for the profile.
  bool get _free {
    if (ref.read(liveSessionProvider) != null) return false;
    if (!ref.read(accountsDirectoryProvider).active.isLocal) return true;
    final app = ref.read(appStateProvider);
    return !app.switching &&
        !app.demo &&
        (ref.read(routeDepthProvider) == 0 || ref.read(cardsWaitProvider));
  }

  Future<bool> _settled(ProfileSaveRecord record) async {
    _stopWaiting();
    if (state?.phase == SavePhase.offline) _show(SavePhase.moving, record);
    while (ref.mounted && !_goneFrom(record)) {
      if (_free) {
        await ref.read(stripeKeyProvider.notifier).localWorkDone();
        if (ref.mounted && _free) return true;
        continue;
      }
      final busy = _busy = Completer<void>();
      await busy.future;
      // Not in the middle of what ended just now: a page that closes, a set
      // that still writes its last tips down.
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return false;
  }

  /// True when there is nothing left to do.
  Future<bool> _move(ProfileSaveRecord record) async {
    final uid = record.uid;
    final migrator = CloudMigrator(
      local: _local,
      secure: ref.read(secureStoreProvider),
      db: _dbOf(uid)!,
      linkOn: ref.read(stripeKeyProvider.notifier).linkOn,
    );
    void listen() => _quiet = Timer(patience, () {
          if (!_goneFrom(record)) _offline(record);
        });
    void heard() {
      _stopWaiting();
      if (!ref.mounted || _goneFrom(record)) return;
      if (state?.phase != SavePhase.moving) _show(SavePhase.moving, record);
      listen();
    }

    state?.phase == SavePhase.offline ? listen() : heard();
    var opens = false;
    final moved = await migrator.saveProfiles(
      record,
      ready: () => _settled(record),
      signedIn: () =>
          ref.read(authControllerProvider.notifier).signedInAs(uid) != null,
      onProgress: heard,
      open: (bandId) async {
        opens = await _open(record, bandId);
      },
    );
    _stopWaiting();
    if (!ref.mounted || moved == null) return false;
    if (moved.isEmpty) {
      // Everything was deleted meanwhile, on the phone or in the account.
      if (!record.known) await _signOut(uid);
      state = null;
      return true;
    }
    // An account that is not the open one: the phone's list is shorter now.
    if (!opens && ref.read(accountsDirectoryProvider).active.isLocal) {
      await ref.read(appStateProvider.notifier).profilesMoved();
    }
    _show(SavePhase.done, record, bands: moved);
    await _dueHomeScreen();
    return true;
  }

  /// The account has everything. Opens it, when the artist stands in a profile
  /// that goes from the phone now.
  Future<bool> _open(ProfileSaveRecord record, String bandId) async {
    final uid = record.uid;
    final opens = ref.read(accountsDirectoryProvider).active.isLocal &&
        (record.only?.contains(ref.read(appStateProvider).accountId) ?? true);
    if (opens) {
      await _local.saveActiveCloudBand(uid, bandId);
      unawaited(ref.read(appStateProvider.notifier).landOn(bandId));
    }
    await ref
        .read(authControllerProvider.notifier)
        .openSaved(uid, open: opens);
    return opens;
  }

  /// The Home Screen step comes once, when the first profile is saved.
  Future<void> _dueHomeScreen() async {
    if (_local.readHomeScreenStepDue() != null) return;
    if (!ref.read(suggestsHomeScreenProvider)) return;
    await _local.saveHomeScreenStepDue(true);
    ref.invalidate(homeScreenStepProvider);
  }

  /// A guest of today added a sign-in: nothing moves, and the profile is saved.
  Future<void> guestSaved() async {
    state = ProfileSave(SavePhase.done,
        uid: ref.read(accountsDirectoryProvider).activeAccountId,
        bands: ref.read(accountDataRepositoryProvider).listBands());
    await _dueHomeScreen();
  }

  /// "Add this one too".
  Future<void> addToo() async {
    final record = _local.readProfileSave();
    if (record == null || record.step != SaveStep.look) return;
    await _toMove(record);
    _show(SavePhase.moving, _local.readProfileSave() ?? record);
    unawaited(goOn());
  }

  /// "Add it": brings one profile of the phone into the open account. One that
  /// is on its way already is tried again at once.
  Future<void> add(String bandId) async {
    final uid = ref.read(accountsDirectoryProvider).activeAccountId;
    if (uid == kLocalAccountId) return;
    // A question about another account that waits for its answer.
    await undo();
    final under = _local.readProfileSave();
    if (under == null) {
      await _toMove(ProfileSaveRecord(uid: uid, only: [bandId], known: true));
    } else if (under.only case final only?
        when under.uid == uid &&
            under.step == SaveStep.move &&
            !only.contains(bandId)) {
      await _toMove(under.copyWith(only: [...only, bandId]));
    }
    unawaited(goOn());
  }

  /// Whether an account has profile [bandId] of this phone, too, and the name
  /// of that account.
  Future<({AccountCopy copy, String account})> copyInAccount(
      String bandId) async {
    final sent = _local.readSentProfile(bandId);
    if (sent == null) return (copy: AccountCopy.none, account: '');
    return _copyIn(sent.uid, bandId);
  }

  /// Whether an account still has profile [bandId] that an earlier move took
  /// there, and whether one of them could not be asked ([unsure]). Only our
  /// server knows: the note of the move can be old. The accounts whose note is
  /// ([gone]) keep it until the artist has confirmed ([forgetCopies]). After a
  /// "Cancel" the profile goes on, and with the note this phone sees later that
  /// its link and its page went with the account's copy.
  Future<({AccountCopy copy, bool unsure, Set<String> gone})> copyOfEarlierMove(
      String bandId) async {
    final whole = _local.accountsThatTookAll(bandId);
    final found = <AccountCopy>{};
    final gone = <String>{};
    for (final uid in _local.accountsWithCopy(bandId)) {
      final copy = (await _copyIn(uid, bandId)).copy;
      if (copy == AccountCopy.none && !_local.isOnItsWay(uid, bandId)) {
        gone.add(uid);
      }
      found.add(switch (copy) {
        _ when gone.contains(uid) => AccountCopy.none,
        AccountCopy.there when whole.contains(uid) => AccountCopy.there,
        AccountCopy.there => AccountCopy.part,
        _ => AccountCopy.unknown,
      });
    }
    return (
      copy: const [AccountCopy.there, AccountCopy.unknown, AccountCopy.part]
              .where(found.contains)
              .firstOrNull ??
          AccountCopy.none,
      unsure: found.contains(AccountCopy.unknown),
      gone: gone,
    );
  }

  /// The artist has confirmed that profile [bandId] of this phone lets go of
  /// what it uses. The accounts [gone] have no copy of it any more.
  Future<void> forgetCopies(String bandId, Set<String> gone) async {
    for (final uid in gone) {
      await _local.forgetCopyIn(uid, bandId);
    }
  }

  Future<({AccountCopy copy, String account})> _copyIn(
      String uid, String bandId) async {
    final user = ref.read(authControllerProvider.notifier).signedInAs(uid);
    final account = user?.email ?? user?.displayName ?? '';
    final db = _dbOf(uid);
    if (user == null || db == null) {
      return (copy: AccountCopy.signedOut, account: account);
    }
    try {
      // In a transaction: over a dead connection a plain question gets an old
      // answer when something listens to the same document.
      final there = await transact(db, [db.doc('users/$uid/bands/$bandId')],
          (_, docs) => docs.single.exists);
      return (
        copy: there ? AccountCopy.there : AccountCopy.none,
        account: account,
      );
    } catch (e) {
      debugPrint('copy in the account: $e');
      return (copy: AccountCopy.unknown, account: account);
    }
  }

  /// Deletes the account's copy of [bandId] and leaves the phone's. Throws, with
  /// nothing deleted, when our server cannot be reached.
  Future<void> deleteCopy(String bandId) async {
    final uid = _local.readSentProfile(bandId)?.uid;
    final db = uid == null ? null : _dbOf(uid);
    if (uid == null || db == null) return;
    await deleteBandDocs(db, db.doc('users/$uid/bands/$bandId'));
    await _local.forgetStripeKeyBand(uid, bandId);
  }

  /// "Open it": the saved profile [id] opens. The profiles of the phone stay on
  /// it as they are.
  Future<OpenSaved> open(String id) async {
    final record = _local.readProfileSave();
    if (record == null) return OpenSaved.failed;
    final uid = record.uid;
    try {
      // Nobody is led into an empty app: it has to be there now.
      final band = await _dbOf(uid)!
          .doc('users/$uid/bands/$id')
          .get(const GetOptions(source: Source.server))
          .timeout(patience);
      if (!band.exists) return OpenSaved.failed;
      if (_goneFrom(record)) return OpenSaved.failed;
      await _local.markCloudUploadOffered(
          uid, [for (final b in _local.bandsWorthKeeping()) b.id]);
      await _local.saveActiveCloudBand(uid, id);
      final landed = ref.read(appStateProvider.notifier).landOn(id);
      await ref.read(authControllerProvider.notifier).openSaved(uid);
      await _local.clearProfileSave();
      state = null;
      await landed.timeout(patience * 2, onTimeout: () {});
      await _dueHomeScreen();
      return OpenSaved.opened;
    } catch (e) {
      debugPrint('saved profile not opened: $e');
      return isConnectionTrouble(e) ? OpenSaved.offline : OpenSaved.failed;
    }
  }

  /// "Back": the sign-in never happened.
  Future<void> undo() async {
    final record = _local.readProfileSave();
    if (record == null || record.step != SaveStep.look) return;
    await _local.clearProfileSave();
    _finish(_pausing);
    state = null;
    if (!record.known) await _signOut(record.uid);
  }

  Future<void> _signOut(String uid) async {
    await _local.clearPendingTermsAcceptance(uid);
    await ref.read(authControllerProvider.notifier).endSession(uid);
  }

  /// The artist has read the card. After a failure the next try comes by
  /// itself: at the next start, or when the internet is back.
  void close() {
    if (state?.phase case SavePhase.done || SavePhase.failed) state = null;
  }
}

final profileSaveProvider =
    NotifierProvider<ProfileSaveNotifier, ProfileSave?>(
        ProfileSaveNotifier.new);

/// [profileSaveProvider] for the profile that is open. What was saved into an
/// account says nothing any more once another one is open, or none.
final openProfileSaveProvider = Provider<ProfileSave?>((ref) {
  final save = ref.watch(profileSaveProvider);
  final open = ref
      .watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  return save?.phase == SavePhase.done && save?.uid != open ? null : save;
});

// ------------------------------------------------------- what Home offers

/// Whether this is a phone's browser, where live.tips can go to the Home
/// Screen. Seams for tests, like the next one.
final suggestsHomeScreenProvider = Provider<bool>((ref) => shouldSuggestInstall);
final homeScreenIsAppleProvider = Provider<bool>((ref) => installGuideIsApple);

/// Whether the phone's browser may forget the profile: Safari on an iPhone does
/// after a week without a visit.
final browserForgetsProvider = Provider<bool>((ref) =>
    ref.watch(suggestsHomeScreenProvider) &&
    ref.watch(homeScreenIsAppleProvider));

/// Whether the Home Screen step still has to be shown once.
class HomeScreenStepNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(localStoreProvider).readHomeScreenStepDue() ?? false;

  Future<void> shown() async {
    state = false;
    await ref.read(localStoreProvider).saveHomeScreenStepDue(false);
  }
}

final homeScreenStepProvider =
    NotifierProvider<HomeScreenStepNotifier, bool>(HomeScreenStepNotifier.new);

/// The cards on Home that take a "Not now". Grows with each one and with each
/// set that ends, so that Home looks again.
class LaterCards extends Notifier<int> {
  static const _times = 3;

  @override
  int build() => 0;

  /// Whether [card] is shown now: until the next set has ended after a "Not
  /// now", and never again after three. [always] is for a phone that may forget
  /// the profile, where the card goes on coming back.
  bool shows(String card, {bool always = false}) {
    final local = ref.read(localStoreProvider);
    final later = local.readLater(card);
    if (later.times == 0) return true;
    if (later.times >= _times && !always) return false;
    return local.readSetsEnded() > later.sets;
  }

  /// Whether [card], which waits for the first set, is shown now. After a "Not
  /// now" it comes back once, not before the third set has ended.
  bool showsOnceMore(String card) {
    final local = ref.read(localStoreProvider);
    final sets = local.readSetsEnded();
    final later = local.readLater(card);
    return switch (later.times) {
      0 => sets >= 1,
      1 => sets >= 3 && sets > later.sets,
      _ => false,
    };
  }

  Future<void> later(String card) async {
    await ref.read(localStoreProvider).noteLater(card);
    state++;
  }

  Future<void> setEnded() async {
    await ref.read(localStoreProvider).noteSetEnded();
    state++;
  }
}

final laterCardsProvider = NotifierProvider<LaterCards, int>(LaterCards.new);

/// The profiles that are only on this phone while an account is open. Empty in
/// the profile without an account, and while the new flow is off.
final onlyHereProvider = Provider<List<BandAccount>>((ref) {
  if (!ref.watch(newFlowProvider)) return const [];
  if (ref.watch(artistKindProvider) != ArtistKind.signedIn) return const [];
  // Read again after a move.
  ref.watch(profileSaveProvider);
  final local = ref.watch(localStoreProvider);
  final listener = ref.invalidateSelf;
  local.accountsRegistryChanges.addListener(listener);
  ref.onDispose(() => local.accountsRegistryChanges.removeListener(listener));
  return local.bandsWorthKeeping();
});
