import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/one_tab.dart';
import '../data/firebase/firestore_redialer.dart';
import '../data/firebase/transact.dart';
import '../data/local_store.dart';
import '../data/relay/relay_client.dart' show CallableInvoker;
import '../data/stripe/stripe_hook_api.dart' show StripeTipReport;
import '../data/stripe/stripe_problem.dart';
import '../domain/app_account.dart';
import '../domain/stopped_set.dart';
import '../domain/tip.dart';
import '../domain/tip_method.dart';
import 'auth_providers.dart';
import 'cloud_session_coordinator.dart';
import 'providers.dart';
import 'session_coordinator.dart';
import 'tip_page_closer.dart';

/// Reads the card tips paid since [set] began from Stripe, with the key of the
/// set's own band. [band] is that band's document as the server has it now.
/// Null when there is no key to read with, or the server keeps the tips by now.
typedef StoppedSetCards = Future<List<StripeTipReport>?> Function(
    StoppedSet set, DocumentSnapshot<Map<String, dynamic>> band);

/// Finishes sets that were stopped on this device: ends them in the account,
/// writes their final list and lets the server put every tip where it belongs
/// (`settleSet`). Then it asks Stripe once more for card tips that were paid
/// during the set and that no device saw.
///
/// A set waits as a [StoppedSet] in the device's storage until all of that is
/// done, so it survives a dead connection, a closed tab and a restart. A
/// sign-out waits a moment for that ([finish]) and leaves a [StoppedSetNote] of
/// what is not done. After the next sign-in the set is ended from there.
///
/// A set that the artist discarded waits in the same way ([_discard]). Both wait
/// while another device may still play the set ([_othersIn]).
///
/// The band's tip page is a matter of its own, also without an account: it waits
/// as a [PageToClose] until it takes no more requests. Neither waits for the
/// other, and the one can be done or given up without the other.
class SetSettler {
  SetSettler({
    required LocalStore store,
    required String Function() deviceId,
    required FirebaseFirestore? Function(String uid) dbFor,
    required CallableInvoker Function(String uid) callFor,
    required StoppedSetCards readCards,
    required Future<void> Function(FirebaseFirestore db) askServer,
    required TipPageCloser closer,
    OneTab Function(String name) openTab = oneTab,
    void Function()? onChanged,
  })  : _store = store,
        _deviceId = deviceId,
        _dbFor = dbFor,
        _callFor = callFor,
        _readCards = readCards,
        _askServer = askServer,
        _closer = closer,
        _openTab = openTab,
        _onChanged = onChanged;

  final LocalStore _store;
  final String Function() _deviceId;

  /// The Firestore of an account's own session, or null while it has none. A
  /// set is never written with another account's.
  final FirebaseFirestore? Function(String uid) _dbFor;
  final CallableInvoker Function(String uid) _callFor;
  final StoppedSetCards _readCards;

  /// Completes when the server answered, and throws when it did not.
  final Future<void> Function(FirebaseFirestore db) _askServer;
  final TipPageCloser _closer;
  final OneTab Function(String name) _openTab;
  final void Function()? _onChanged;

  /// The last try took too long. On a slow connection each of the reads in a
  /// transaction can take seconds, and they go one after the other. So the next
  /// try gets more time, less than the 30 s after which Firestore gives up.
  bool _slow = false;
  Duration get _patience =>
      _slow ? const Duration(seconds: 25) : kTransactionPatience;

  static const retryEvery = Duration(seconds: 30);

  /// Sets whose stop is still collecting their last tips.
  final Map<String, Completer<void>> _held = {};

  /// Sets that are finished in the account. Only Stripe is still to be asked.
  final Set<String> _unread = {};
  Future<void>? _reading;

  /// The server closes the requests of a page by itself this long after the last
  /// word from its set (`REQUESTS_OPEN_MS`).
  static const _requestsLapse = Duration(hours: 12);

  /// Sets whose stop still speaks to the page itself.
  final Set<String> _pagesHeld = {};

  /// The pages that are being closed, by set.
  final Map<String, Future<void>> _closing = {};

  /// Accounts that are signing out, and whether their sets may still be worked
  /// on.
  final Map<String, bool> _leaving = {};
  Timer? _retry;
  Future<void>? _running;
  bool _again = false;
  bool _disposed = false;

  /// Whether account [uid] is still signed in on this device.
  bool signedIn(String uid) => databaseOf(uid) != null;

  /// The Firestore of account [uid] as it is now. One from before a sign-out
  /// must not be asked anything: that ends an iPhone app.
  FirebaseFirestore? databaseOf(String uid) => _dbFor(uid);

  /// Whether this device stopped the set [sessionId] of account [uid].
  bool holds(String uid, String sessionId) =>
      _store.hasStoppedSet(uid, sessionId);

  /// The same, also when the account signed out here since then.
  bool stoppedHere(String uid, String sessionId) =>
      holds(uid, sessionId) || _store.hasStoppedSetNote(uid, sessionId);

  Iterable<StoppedSet> _of(String uid, String bandId) => _store
      .readStoppedSets()
      .where((set) => set.uid == uid && set.bandId == bandId);

  /// Whether a stopped set of the band is not finished yet.
  bool waits(String uid, String bandId) =>
      _of(uid, bandId).isNotEmpty ||
      _store
          .readStoppedSetNotes()
          .any((note) => note.uid == uid && note.bandId == bandId);

  /// Whether a stopped set of the band still asks Stripe for a card tip paid at
  /// [paidAtMs].
  bool willAskFor(String uid, String bandId, int paidAtMs) =>
      _of(uid, bandId).any((set) =>
          _mayLackCards(set) &&
          paidAtMs >=
              set.session.startedAt.millisecondsSinceEpoch ~/ 1000 * 1000 &&
          paidAtMs <= set.session.endedAt!.millisecondsSinceEpoch);

  /// The tips of the band's stopped sets that are not finished yet.
  Set<String> tipsOf(String uid, String bandId, {required String except}) =>
      tipsOfOtherSets(_of(uid, bandId).map((set) => set.session), except);

  /// Who waits to hear what became of a discarded set.
  final Map<String, Completer<Discarded>> _asked = {};

  /// What becomes of the discarded [set], which is to be [add]ed next.
  Future<Discarded> answerTo(StoppedSet set) =>
      (_asked[_key(set.note)] ??= Completer()).future;

  /// The other devices that were in a set when this one, having stopped or
  /// discarded it, first asked the account, and until when each counted as being
  /// there. By set, as long as it is open whether one of them still plays it.
  final Map<String, Map<String, int>> _othersIn = {};
  int _quickLooks = 0;

  /// Whether a set of account [uid] that was stopped or discarded here waits for
  /// a sign of life from another device.
  bool waitsForOthers(String uid) =>
      _othersIn.keys.any((key) => key.startsWith('$uid/'));

  /// The ids of all such sets.
  Set<String> get waitingForOthers =>
      {for (final key in _othersIn.keys) key.split('/').last};

  /// The stops and discards that are being taken back.
  final Map<String, Future<void>> _takingBack = {};

  /// Takes back the wish to stop or discard the set [sessionId], before this
  /// device joins it. After that nothing from before can end the set. Completes
  /// also when the set is over by now. Throws when the account does not answer,
  /// and then the wish stands.
  ///
  /// This writes to `live/current`, so a try that has read it and is on its way
  /// cannot write any more.
  Future<void> takeBack(String uid, String sessionId) {
    if (!stoppedHere(uid, sessionId)) return Future.value();
    final key = '$uid/$sessionId';
    return _takingBack[key] ??= _takeBack(uid, sessionId).whenComplete(() {
      _takingBack.remove(key);
      unawaited(run());
    });
  }

  Future<void> _takeBack(String uid, String sessionId) async {
    final db = _dbFor(uid);
    if (db == null) throw StateError('not signed in');
    final live = db.doc('users/$uid/live/current');
    final runs = await transact<bool>(db, [live], (tx, docs) {
      final current = docs.single.data();
      if (current?['active'] != true || current?['sessionId'] != sessionId) {
        return false;
      }
      tx.update(live, CloudSessionCoordinator.comeBack(current!, _deviceId()));
      return true;
    },
        attempts: 5,
        patience: _takeBackPatience,
        wanted: () =>
            !_disposed &&
            _leaving[uid] != false &&
            identical(_dbFor(uid), db));
    // Over. When the discard has ended it, its tips may still have to be listed.
    if (!runs) return;
    await _store.removeStoppedSet(uid, sessionId);
    await _store.removeStoppedSetNote(uid, sessionId);
    _othersIn.remove('$uid/$sessionId');
    _changed();
  }

  /// The artist waits for it. On a slow connection it takes a few seconds.
  static const _takeBackPatience = Duration(seconds: 15);

  /// Whether the set [sessionId] was discarded here and the account has not
  /// heard of it yet.
  bool discards(String uid, String sessionId) =>
      _store.isSetDiscarded(uid, sessionId);

  /// Keeps [set]. With [hold] nothing is done with it before [release].
  Future<void> add(StoppedSet set, {bool hold = false}) async {
    if (hold) _held[set.session.id] ??= Completer();
    _unread.remove(_key(set.note));
    await _store.saveStoppedSet(set);
    _changed();
    if (!hold) unawaited(run());
  }

  void release(String sessionId) {
    _held.remove(sessionId)?.complete();
    unawaited(run());
  }

  /// Closes [page] as soon as that is possible. One that a later set left waits
  /// already, and its word counts.
  Future<void> closePage(PageToClose page) async {
    final later = _store.readPagesToClose().any((other) =>
        other.owner == page.owner &&
        other.bandId == page.bandId &&
        other.endedAt.isAfter(page.endedAt));
    if (later) return;
    await holdPage(page);
    releasePage(page);
  }

  /// Keeps [page], and does nothing with it before [releasePage]. Never throws.
  Future<void> holdPage(PageToClose page) async {
    _pagesHeld.add(page.sessionId);
    try {
      await _store.savePageToClose(page);
    } catch (e) {
      // A full storage.
      debugPrint('tip page: close not kept: ${e.runtimeType}');
    }
  }

  void releasePage(PageToClose page) {
    if (_pagesHeld.remove(page.sessionId)) unawaited(run());
  }

  /// The page of [page] is closed.
  Future<void> closed(PageToClose page) async {
    _pagesHeld.remove(page.sessionId);
    if (_store.hasPageToClose(page)) await forgetPage(page.owner, page.bandId);
  }

  /// A new set speaks to the page of band [bandId]. What was still to be said to
  /// it must not be said any more.
  Future<void> forgetPage(String owner, String bandId) =>
      _store.removePageToClose(owner, bandId);

  Iterable<PageToClose> _pagesOf(String uid) => _store
      .readPagesToClose()
      .where((page) => _closer.ownerOf(page) == uid);

  /// Finishes the sets of account [uid], which is about to sign out, and waits
  /// for that no longer than [patience]. From then on nothing is asked of its
  /// Firestore, until [left] says that the sign-out is over. Never throws.
  Future<void> finish(String uid, {required Duration patience}) async {
    _leaving[uid] = true;
    bool waiting() =>
        _leaving[uid] == true &&
        !_disposed &&
        signedIn(uid) &&
        (_store.readStoppedSets().any((set) => set.uid == uid) ||
            _store.readStoppedSetNotes().any((note) => note.uid == uid) ||
            _pagesOf(uid).isNotEmpty);
    Future<void> work() async {
      while (waiting()) {
        await run();
        await _reading;
        if (!waiting()) return;
        // The connection may come back any moment, and so may the end of a stop
        // that is still under way.
        final pause = Future<void>.delayed(const Duration(seconds: 1));
        await Future.any([
          pause,
          for (final closing in _closing.values)
            closing.then((_) => waiting() ? pause : null),
          for (final set in _store.readStoppedSets())
            if (set.uid == uid) ?_held[set.session.id]?.future,
        ]);
      }
    }

    try {
      await work().timeout(patience);
    } catch (e) {
      debugPrint('stopped sets not finished: ${e.runtimeType}');
    } finally {
      _leaving[uid] = false;
    }
  }

  /// Account [uid] has signed out. See [finish].
  void left(String uid) {
    _leaving.remove(uid);
    // This goes on after the next sign-in, and looks anew who is there.
    _othersIn.removeWhere((key, _) => key.startsWith('$uid/'));
    _changed();
  }

  void _changed() {
    if (!_disposed) _onChanged?.call();
  }

  /// Works through everything that waits. Never throws.
  Future<void> run() {
    if (_disposed) return Future.value();
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _runAll().whenComplete(() {
      _running = null;
      _othersIn.removeWhere((key, _) {
        final [uid, id] = key.split('/');
        return !stoppedHere(uid, id);
      });
      for (final key in _asked.keys.toList()) {
        if (!_othersIn.containsKey(key)) {
          _asked.remove(key)!.complete(Discarded.later);
        }
      }
      // On its own: a slow Stripe holds up neither the end of the next set nor
      // the next "Go live".
      unawaited(_readAll());
      _closePages();
      _plan();
    });
  }

  /// Whether account [owner] can be worked for. Without one there is always a
  /// way.
  bool _reachable(String? owner) =>
      owner == kLocalAccountId || owner != null && signedIn(owner);

  void _closePages() {
    if (_disposed) return;
    for (final page in _store.readPagesToClose()) {
      if (_pagesHeld.contains(page.sessionId)) continue;
      _closing[page.sessionId] ??= _closePage(page)
          .whenComplete(() => _closing.remove(page.sessionId));
    }
  }

  /// Never throws.
  Future<void> _closePage(PageToClose page) async {
    try {
      var done = DateTime.now().difference(page.endedAt) >= _requestsLapse;
      if (!done) {
        final owner = _closer.ownerOf(page);
        if (owner == null || !_reachable(owner)) return;
        final db = owner == kLocalAccountId ? null : _dbFor(owner);
        bool wanted() =>
            !_disposed &&
            _store.hasPageToClose(page) &&
            (db == null ||
                _leaving[owner] != false && identical(_dbFor(owner), db));
        if (!wanted()) return;
        // As in [_runAll].
        if (db != null && _leaving.containsKey(owner)) await _askServer(db);
        done = await _closer.close(page, owner, db, wanted: wanted);
      }
      if (done && !_disposed) await closed(page);
    } catch (e) {
      debugPrint('tip page not closed yet: ${e.runtimeType}');
    }
  }

  static const _quickly = Duration(seconds: 3);
  static const _maxQuickLooks = 6;

  void _plan() {
    _retry?.cancel();
    _retry = null;
    if (_disposed) return;
    // A note of an account that is not signed in has nothing to wait for.
    if (_store.readStoppedSets().isNotEmpty ||
        _store.readStoppedSetNotes().any((note) => signedIn(note.uid)) ||
        _store
            .readPagesToClose()
            .any((page) => _reachable(_closer.ownerOf(page)))) {
      // Who plays the set shows that with its next poll.
      final soon = _othersIn.isNotEmpty && _quickLooks < _maxQuickLooks;
      if (soon) _quickLooks++;
      _retry = Timer(soon ? _quickly : retryEvery, run);
    }
  }

  Future<void> _runAll() async {
    do {
      _again = false;
      // An account that cannot be reached is not asked for every single set.
      final unreachable = <String>{};
      // The oldest first: a later one can wait for it ([_olderWaits]).
      for (final (note, set) in [
        for (final note in _store.readStoppedSetNotes()) (note, null),
        for (final set in _store.readStoppedSets()) (set.note, set),
      ]..sort((a, b) => a.$1.startedAt.compareTo(b.$1.startedAt))) {
        if (_disposed) return;
        if (_held.containsKey(note.sessionId) ||
            _unread.contains(_key(note)) ||
            _takingBack.containsKey(_key(note)) ||
            unreachable.contains(note.uid)) {
          continue;
        }
        final db = _dbFor(note.uid);
        if (db == null || _leaving[note.uid] == false) continue;
        bool done;
        var inAccount = false;
        try {
          // A request without a connection hangs in Firestore for longer than
          // the sign-out waits.
          if (_leaving.containsKey(note.uid)) await _askServer(db);
          if (note.discarded) {
            final how = await _discard(db, note, set);
            if (how == Discarded.alreadyStopped && set != null) {
              // What only this device knows of it goes there.
              if (_mine(db, note, set)) await add(set.kept);
              done = false;
            } else {
              done = how != Discarded.later;
            }
            if (how != Discarded.later) {
              _othersIn.remove(_key(note));
              _asked.remove(_key(note))?.complete(how);
            }
          } else {
            final ended = await _finish(db, note, set);
            inAccount = ended == _Ended.inAccount;
            if (ended != _Ended.later) _othersIn.remove(_key(note));
            done = ended != _Ended.later && !(inAccount && _olderWaits(note));
          }
          _slow = false;
        } on TransactionAbandoned {
          continue;
        } catch (e) {
          _slow = e is TimeoutException;
          done = _isFinal(e);
          debugPrint('stopped set: ${done ? 'given up' : 'later'}: '
              '${e.runtimeType}');
          if (!done) unreachable.add(note.uid);
        }
        if (!done || !_mine(db, note, set)) continue;
        if (set == null) {
          await _store.removeStoppedSetNote(note.uid, note.sessionId);
          _changed();
        } else if (inAccount && _mayLackCards(set)) {
          _unread.add(_key(note));
        } else {
          await _remove(set);
        }
      }
    } while (_again && !_disposed);
  }

  /// Whether an older set of the same band still has to end in the account.
  /// Until then the server keeps the tips of [note]'s set in the older one, so
  /// it is asked for them again when that one is over. That one stops waiting
  /// when another device plays on in it, or when the time of all has run out.
  bool _olderWaits(StoppedSetNote note) => [
        ..._store.readStoppedSetNotes(),
        for (final set in _store.readStoppedSets()) set.note,
      ].any((other) =>
          other.uid == note.uid &&
          other.bandId == note.bandId &&
          other.startedAt.isBefore(note.startedAt) &&
          !_unread.contains(_key(other)));

  static String _key(StoppedSetNote note) => '${note.uid}/${note.sessionId}';

  Future<void> _remove(StoppedSet set) async {
    _unread.remove(_key(set.note));
    await _store.removeStoppedSet(set.uid, set.session.id);
    _changed();
  }

  /// Stripe keeps events for 30 days. After that there is nothing to read.
  static const _eventDays = Duration(days: 30);

  static bool _mayLackCards(StoppedSet set) =>
      !set.serverKeepsCards &&
      set.links != null &&
      DateTime.now().difference(set.session.endedAt!) < _eventDays;

  /// Asks Stripe for every set in [_unread]. Never throws.
  Future<void> _readAll() => _reading ??= _readUnread().whenComplete(() {
        _reading = null;
        _plan();
      });

  Future<void> _readUnread() async {
    // Again from the start after each one: more may have come meanwhile.
    final tried = <String>{};
    for (;;) {
      final set = _store
          .readStoppedSets()
          .where((set) =>
              _unread.contains(_key(set.note)) &&
              !tried.contains(_key(set.note)))
          .firstOrNull;
      if (set == null || _disposed) return;
      tried.add(_key(set.note));
      final db = _dbFor(set.uid);
      if (db == null || _leaving[set.uid] == false) continue;
      bool done;
      try {
        done = await _addUnseen(db, set);
      } on TransactionAbandoned {
        continue;
      } catch (e) {
        if (e is TimeoutException) _slow = true;
        // Without a working key the set stays as it is.
        done = _isFinal(e) || stripeProblemOf(e).needsNewKey;
        debugPrint('stopped set: Stripe ${done ? 'given up' : 'later'}: '
            '${e.runtimeType}');
      }
      if (!_mayLackCards(set)) done = true;
      if (done && _mine(db, set.note, set)) await _remove(set);
    }
  }

  /// The set, or only its [note], still waits, and its account is still the one
  /// we write to. Both can end during any wait: a sign-out deletes the sets of
  /// its account, and [takeBack] a discard. A set that was stopped after that is
  /// not to be discarded any more.
  bool _mine(FirebaseFirestore db, StoppedSetNote note, StoppedSet? set) =>
      !_disposed &&
      !_takingBack.containsKey(_key(note)) &&
      discards(note.uid, note.sessionId) == note.discarded &&
      (set == null
          ? _store.hasStoppedSetNote(note.uid, note.sessionId)
          : holds(note.uid, note.sessionId)) &&
      _leaving[note.uid] != false &&
      identical(_dbFor(note.uid), db);

  /// Firestore says no. Trying again gives the same answer.
  static bool _isFinal(Object error) =>
      error is FirebaseException &&
      error is! FirebaseFunctionsException &&
      const {'permission-denied', 'unauthenticated'}.contains(error.code);

  /// Marks the document of a discarded set. It has no start, so no list of sets
  /// finds it, on no device and with no version of the app. It stays, because a
  /// device that was away can have a copy of the set.
  static const _discardedMark = 'discarded';

  /// Ends a set in the account and takes it out of the history. Its tips go to
  /// the general list. One that has an end was stopped properly and stays.
  ///
  /// When other devices were in the set, this one lets go of it and answers
  /// [Discarded.later] until one of them shows that it is still there, or the
  /// time of all has run out. A device that is there renews its time.
  Future<Discarded> _discard(
      FirebaseFirestore db, StoppedSetNote note, StoppedSet? set) async {
    final id = note.sessionId;
    // The tabs of a browser are one device in the account.
    final tab = _openTab(id);
    final alone = await tab.tryTake();
    tab.release();
    if (!alone) return Discarded.playsOn;

    final band = db.doc('users/${note.uid}/bands/${note.bandId}');
    final doc = band.collection('sessions').doc(id);
    final live = db.doc('users/${note.uid}/live/current');
    final before = _othersIn[_key(note)];
    var others = const <String, int>{};
    final how = await transact<Discarded?>(db, [live, band, doc], (tx, docs) {
      final [liveSnap, bandSnap, setSnap] = docs;
      others = const {};
      if (!bandSnap.exists) return null;
      final current = liveSnap.data();
      final running =
          current?['sessionId'] == id && current?['active'] == true;
      if (running) {
        others = CloudSessionCoordinator.othersIn(current!, _deviceId());
        if (_showedUp(others, since: before)) return Discarded.playsOn;
        if (others.isNotEmpty) {
          final changes = CloudSessionCoordinator.letGo(current, _deviceId());
          if (changes.isNotEmpty) tx.update(live, changes);
          return Discarded.later;
        }
      }
      final there = setSnap.data();
      if (there?['endedAt'] != null) return Discarded.alreadyStopped;
      if (there?[_discardedMark] != true) {
        tx.set(doc, {
          'id': id,
          _discardedMark: true,
          'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
        });
      }
      if (running) {
        tx.update(live, {
          'active': false,
          'endedAtMs': note.endedAt.millisecondsSinceEpoch,
          CloudSessionCoordinator.discardedField: true,
        });
      }
      return Discarded.ended;
    }, attempts: 3, patience: _patience, wanted: () => _mine(db, note, set));
    if (how == Discarded.later) _waitFor(others, db, note, set);
    if (how != Discarded.ended) return how ?? Discarded.ended;

    await _listOneByOne(db, note, set);
    if (_mine(db, note, set)) {
      await closePage((
        owner: note.uid,
        bandId: note.bandId,
        sessionId: id,
        endedAt: note.endedAt,
      ));
    }
    return Discarded.ended;
  }

  /// Remembers who else was in the set, at the first look.
  void _waitFor(Map<String, int> others, FirebaseFirestore db,
      StoppedSetNote note, StoppedSet? set) {
    if (_othersIn.containsKey(_key(note)) || !_mine(db, note, set)) return;
    _othersIn[_key(note)] = others;
    _quickLooks = 0;
    _changed();
  }

  /// Whether one of [others] has renewed its time since the first look. The time
  /// itself proves nothing: it can be from before a device was closed.
  static bool _showedUp(Map<String, int> others,
          {required Map<String, int>? since}) =>
      since != null &&
      others.entries.any((other) => other.value > (since[other.key] ?? 0));

  /// Moves the tips of a discarded set to the general list. The next set may
  /// take only those that were paid after the end of this one: they get the mark
  /// for that.
  Future<void> _listOneByOne(
      FirebaseFirestore db, StoppedSetNote note, StoppedSet? set) async {
    final band = db.doc('users/${note.uid}/bands/${note.bandId}');
    final inSet = band
        .collection('sessions')
        .doc(note.sessionId)
        .collection('tips');
    final there = await inSet.get(_fromServer).timeout(_patience);
    if (!_mine(db, note, set)) throw const TransactionAbandoned();
    final now = DateTime.now().millisecondsSinceEpoch;
    final end = note.endedAt.millisecondsSinceEpoch;
    final tips = {
      for (final tip in set?.session.tips ?? const <Tip>[])
        tip.id: {...tip.toJson(), 'updatedAtMs': now},
      // The account's copy is the newer one.
      for (final tip in there.docs)
        tip.id: {
          ...tip.data(),
          'updatedAtMs': now,
          if (tip.data()['createdAt'] case final num paid when paid > end)
            CloudSessionCoordinator.unassignedField: paid,
        },
    };
    final ids = tips.keys.toList();
    for (var i = 0; i < ids.length; i += 200) {
      final batch = db.batch();
      for (final id in ids.skip(i).take(200)) {
        batch.set(band.collection('relayTips').doc(id), tips[id]!);
        batch.delete(inSet.doc(id));
      }
      await batch.commit().timeout(_patience);
    }
  }

  /// A time renewed this long after a stop shows that another device went on
  /// with the set. Less can be two clocks that differ by seconds. The server
  /// uses the same (`PLAYED_ON_MS`).
  static const _playedOnMs = 30 * 1000;

  /// Ends a set in the account. Without the [set] itself only its [note] is
  /// left. Then the end is all that is written, and the server completes the
  /// list from the set's `tips` collection.
  ///
  /// When another device leads the set, it may have been closed since. So this
  /// answers [_Ended.later] until a device in the set shows that it is still
  /// there, which keeps the set, or the time of all has run out.
  Future<_Ended> _finish(
      FirebaseFirestore db, StoppedSetNote note, StoppedSet? set) async {
    final id = note.sessionId;
    final band = db.doc('users/${note.uid}/bands/${note.bandId}');
    final doc = band.collection('sessions').doc(id);
    final live = db.doc('users/${note.uid}/live/current');

    // Null: there is nothing to finish. Otherwise when the set ended, and
    // whether the account had an end that stays.
    final before = _othersIn[_key(note)];
    var others = const <String, int>{};
    var ledElsewhere = false;
    var discarded = false;
    final end = await transact<({DateTime at, bool wasThere})?>(
        db, [live, band, doc], (tx, docs) {
      final [liveSnap, bandSnap, setSnap] = docs;
      others = const {};
      if (!bandSnap.exists) return null;
      discarded = setSnap.data()?[_discardedMark] == true;
      if (discarded) return null;
      final now = DateTime.now().millisecondsSinceEpoch;
      final current = liveSnap.data();
      final named = current?['sessionId'] == id;
      final elsewhere = named && current?['leaderDeviceId'] != _deviceId();
      final active = current?['active'] == true;
      ledElsewhere = elsewhere && active;
      if (ledElsewhere) {
        others = CloudSessionCoordinator.othersIn(current!, _deviceId());
        final playedOn = others.values.any((until) =>
            until - CloudSessionCoordinator.leaseMs >
            note.endedAt.millisecondsSinceEpoch + _playedOnMs);
        if (playedOn || _showedUp(others, since: before)) {
          others = const {};
          return null; // Another device plays on. The set is that one's to end.
        }
        if (others.isNotEmpty) return null;
      }

      var session = set?.session;
      var end = note.endedAt;
      if (!named) {
        // Another set began before this one was stopped here. One account has
        // one running set, so this one ended there.
        final next = DateTime.fromMillisecondsSinceEpoch(
            _ms(current, 'startedAtMs'));
        if (next.isAfter(note.startedAt) && next.isBefore(end)) {
          end = next;
          if (session != null) session = endSession(session, end);
        }
      }

      final there = setSnap.data();
      final thereEnd = (there?['endedAt'] as num?)?.toInt();
      // Once another set has begun, nobody can tell any more whether a device
      // took over from this one. Then the end that is there stays.
      final wrong = thereEnd != null &&
          note.led &&
          named &&
          !elsewhere &&
          thereEnd < end.millisecondsSinceEpoch;
      if (thereEnd != null && !wrong) {
        if (named && active) {
          tx.update(live, {'active': false, 'endedAtMs': thereEnd});
        }
        return (
          at: DateTime.fromMillisecondsSinceEpoch(thereEnd),
          wasThere: true,
        );
      }
      if (wrong && session != null) {
        session = endSession(session, end);
        for (final tip in _tipsOf(there!)) {
          session.addTip(tip);
        }
        session.applyRollovers();
      }
      if (named && (active || wrong)) {
        tx.update(live, {
          'active': false,
          'endedAtMs': end.millisecondsSinceEpoch,
        });
      }
      if (session != null) {
        tx.set(doc, {...session.toJson(), 'updatedAtMs': now});
      } else if (setSnap.exists) {
        tx.update(doc,
            {'endedAt': end.millisecondsSinceEpoch, 'updatedAtMs': now});
      } else {
        return null; // The account never heard of the set.
      }
      return (at: end, wasThere: false);
    }, attempts: 3, patience: _patience, wanted: () => _mine(db, note, set));
    if (others.isNotEmpty) {
      _waitFor(others, db, note, set);
      return _Ended.later;
    }
    // On another device. The tips that only this one knows stay all the same.
    if (discarded) await _listOneByOne(db, note, set);
    if (end == null) return _Ended.nothing;

    if (end.wasThere && set != null) await _addMissing(db, doc, set, end.at);
    if (!_mine(db, note, set)) return _Ended.later;
    if (ledElsewhere) {
      // While the set counted as running there, its page was left alone.
      await closePage((
        owner: note.uid,
        bandId: note.bandId,
        sessionId: id,
        endedAt: note.endedAt,
      ));
    }
    return await settle(note.uid, note.bandId, id)
        ? _Ended.inAccount
        : _Ended.later;
  }

  static int _ms(Map<String, dynamic>? data, String key) =>
      (data?[key] as num?)?.toInt() ?? 0;

  static List<Tip> _tipsOf(Map<String, dynamic> setDoc) {
    final tips = <Tip>[];
    for (final raw in setDoc['tips'] as List? ?? const []) {
      try {
        tips.add(Tip.fromJson(Map<String, dynamic>.from(raw as Map)));
      } catch (_) {
        // It costs itself, not the list.
      }
    }
    return tips;
  }

  /// The set has its end and list from another device. Tips that only this one
  /// knows go into the set's collection, and the server adds them to the list.
  ///
  /// Only tips this device is the one to write: card tips of a band without a
  /// webhook. A tip the server writes and that is not there was moved by the
  /// server, and a copy would count it twice.
  Future<void> _addMissing(
      FirebaseFirestore db,
      DocumentReference<Map<String, dynamic>> doc,
      StoppedSet set,
      DateTime end) async {
    if (set.serverKeepsCards) return;
    final own = [
      for (final tip in set.session.tips)
        if (tip.method == TipMethod.stripe && !tip.createdAt.isAfter(end)) tip,
    ];
    if (own.isEmpty) return;
    final col = doc.collection('tips');
    final there = await col
        .get(const GetOptions(source: Source.server))
        .timeout(_patience);
    final known = {for (final tip in there.docs) tip.id};
    own.removeWhere((tip) => known.contains(tip.id));
    if (own.isEmpty || !_mine(db, set.note, set)) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < own.length; i += 400) {
      final batch = db.batch();
      for (final tip in own.skip(i).take(400)) {
        batch.set(col.doc(tip.id), {...tip.toJson(), 'updatedAtMs': now});
      }
      await batch.commit().timeout(_patience);
    }
  }

  static const _fromServer = GetOptions(source: Source.server);

  /// Puts card tips into the ended [set] that were paid during it and that no
  /// device saw, because it was stopped before the internet came back. A tip
  /// that is in another set or in the general list stays there. False: later.
  Future<bool> _addUnseen(FirebaseFirestore db, StoppedSet set) async {
    final bandRef = db.doc('users/${set.uid}/bands/${set.bandId}');
    final band = await bandRef.get(_fromServer).timeout(_patience);
    if (!band.exists) return true;
    final paid = await _readCards(set, band);
    if (paid == null || paid.isEmpty) return true;
    if (!_mine(db, set.note, set)) return false;

    final doc = bandRef.collection('sessions').doc(set.session.id);
    final own =
        (await doc.get(_fromServer).timeout(_patience)).data();
    final listed = _idsOf(own);
    final missing = [
      for (final report in paid)
        if (_paidDuring(report, own) && !listed.contains(report.tip.id)) report,
    ];
    if (missing.isEmpty) return true;

    // A card tapped in person names no link, so a set of any band can have it.
    final tapped = missing.any((report) => report.tip.inPerson);
    final bands = tapped
        ? [
            for (final band in (await db
                    .collection('users/${set.uid}/bands')
                    .get(_fromServer)
                    .timeout(_patience))
                .docs)
              band.id,
          ]
        : [set.bandId];
    final others = [
      for (final id in bands) ...await _setsAround(db, set, id),
    ];
    final elsewhere = {
      ...tipsOf(set.uid, set.bandId, except: set.session.id),
      for (final other in others) ..._idsOf(other.data()),
    };
    for (final report in missing) {
      final tip = report.tip;
      if (elsewhere.contains(tip.id)) continue;
      // It was paid while a later set ran, whose own poll brings it.
      if (others.any((other) =>
          _ms(other.data(), 'startedAt') > _ms(own, 'startedAt') &&
          _paidDuring(report, other.data(), running: true))) {
        continue;
      }
      final inSet = doc.collection('tips').doc(tip.id);
      await transact<void>(db, [
        doc,
        inSet,
        for (final id in bands)
          db.doc('users/${set.uid}/bands/$id/relayTips/${tip.id}'),
        for (final other in others)
          other.reference.collection('tips').doc(tip.id),
      ], (tx, docs) {
        if (!_paidDuring(report, docs.first.data())) return;
        if (docs.skip(1).any((copy) => copy.exists)) return;
        tx.set(inSet, {
          ...tip.toJson(),
          'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
        });
      }, attempts: 3, patience: _patience, wanted: () => _mine(db, set.note, set));
    }
    if (!_mine(db, set.note, set)) return false;
    // The server completes the list, which is all the history shows.
    return settle(set.uid, set.bandId, set.session.id);
  }

  /// The sets of band [bandId] that may have a tip paid during [set]: a poll
  /// reaches back a minute before its set, and device clocks differ.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _setsAround(
      FirebaseFirestore db, StoppedSet set, String bandId) async {
    final session = set.session;
    final found = await db
        .collection('users/${set.uid}/bands/$bandId/sessions')
        .where('startedAt',
            isGreaterThanOrEqualTo: session.startedAt
                .subtract(const Duration(days: 1))
                .millisecondsSinceEpoch,
            isLessThanOrEqualTo: session.endedAt!
                .add(const Duration(minutes: 10))
                .millisecondsSinceEpoch)
        .get(_fromServer)
        .timeout(_patience);
    return [
      for (final other in found.docs)
        if (other.id != session.id) other,
    ];
  }

  static Set<Object?> _idsOf(Map<String, dynamic>? setDoc) => {
        for (final tip in setDoc?['tips'] as List? ?? const [])
          if (tip is Map) tip['id'],
      };

  /// Whether the tip was paid between the start and the end in [setDoc].
  /// Without an end a set counts only as [running].
  static bool _paidDuring(StripeTipReport report, Map<String, dynamic>? setDoc,
      {bool running = false}) {
    final paid = report.paidAtMs;
    if (setDoc == null || paid == null) return false;
    // Stripe's times are whole seconds: the second a set starts in is its own.
    if (paid < _ms(setDoc, 'startedAt') ~/ 1000 * 1000) return false;
    final end = (setDoc['endedAt'] as num?)?.toInt();
    return end == null ? running : paid <= end;
  }

  /// Lets the server put every tip of the set where it belongs. False: not
  /// done, try again later. A refusal counts as done, and so does a server that
  /// does not know the call.
  Future<bool> settle(String uid, String bandId, String sessionId) async {
    try {
      final call = _callFor(uid);
      for (var i = 0; i < 100; i++) {
        final answer = await call('settleSet', {
          'bandId': bandId,
          'sessionId': sessionId,
          'deviceNowMs': DateTime.now().millisecondsSinceEpoch,
        }).timeout(_settlePatience);
        if (answer['more'] != true) return true;
        if (_disposed || _dbFor(uid) == null) return false;
      }
      return false;
    } on FirebaseFunctionsException catch (e) {
      debugPrint('settleSet: ${e.code}');
      return const {
        'permission-denied',
        'unauthenticated',
        'failed-precondition',
        'invalid-argument',
        'not-found',
        'unimplemented',
      }.contains(e.code);
    } catch (e) {
      // The call did not land, or its answer did not.
      debugPrint('settleSet: ${e.runtimeType}');
      return false;
    }
  }

  static const _settlePatience = Duration(seconds: 30);

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _retry = null;
  }
}

/// How far a stopped set got in the account.
enum _Ended {
  /// Not finished. Try again.
  later,

  /// There is nothing to finish: the band is gone, or another device plays on.
  nothing,

  /// The set has its end and its list there.
  inAccount,
}

/// What became of a set that the artist discarded.
enum Discarded {
  /// It is over everywhere and not in the history.
  ended,

  /// It had been stopped, and stays in the history.
  alreadyStopped,

  /// Another device or tab plays it, and there it goes on.
  playsOn,

  /// The account could not be reached, or another device was in the set and has
  /// not shown yet whether it still is. It is done later.
  later,
}

/// Asks Firestore's server for any answer, over plain HTTP.
final askFirestoreProvider =
    Provider<Future<void> Function(FirebaseFirestore db)>(
        (ref) => FirestoreRedialer.ask);

final setSettlerProvider = Provider<SetSettler>((ref) {
  late final SetSettler settler;
  settler = SetSettler(
    store: ref.watch(localStoreProvider),
    deviceId: () => ref.read(deviceIdProvider),
    dbFor: (uid) {
      if (!ref.mounted) return null;
      final session = ref.read(accountSessionsProvider).sessionFor(uid);
      // When a sign-in has ended by itself, Firestore refuses everything. That
      // is no answer about the set, which waits for the next sign-in.
      if (session?.hasEnded ?? false) return null;
      if (session?.firestore case final own?) return own;
      // An open account without a slot of its own: the legacy session.
      final open = ref.read(authControllerProvider).user?.uid == uid &&
          ref.read(accountsDirectoryProvider).active.id == uid;
      return open ? ref.read(firestoreProvider) : null;
    },
    callFor: (uid) => ref.read(accountCallablesProvider)(uid),
    readCards: (set, band) => ref.read(stoppedSetCardsProvider)(set, band),
    askServer: (db) => ref.read(askFirestoreProvider)(db),
    closer: ref.watch(tipPageCloserProvider),
    openTab: ref.watch(oneTabProvider),
    onChanged: () {
      if (!ref.mounted) return;
      ref.read(stoppedSetsProvider.notifier).refresh();
      ref.read(_waitingForOthersProvider.notifier).set(settler.waitingForOthers);
    },
  );
  ref.onDispose(settler.dispose);
  return settler;
});

/// The ids of the sets that were stopped here and are not finished yet. The
/// account may still call them running.
class StoppedSetsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _read();

  Set<String> _read() => {
        for (final set in ref.read(localStoreProvider).readStoppedSets())
          set.session.id,
        for (final note in ref.read(localStoreProvider).readStoppedSetNotes())
          note.sessionId,
      };

  void refresh() {
    final next = _read();
    if (!setEquals(next, state)) state = next;
  }
}

final stoppedSetsProvider =
    NotifierProvider<StoppedSetsNotifier, Set<String>>(
        StoppedSetsNotifier.new);

class _WaitingForOthers extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void set(Set<String> ids) {
    if (!setEquals(ids, state)) state = ids;
  }
}

/// [SetSettler.waitingForOthers].
final _waitingForOthersProvider =
    NotifierProvider<_WaitingForOthers, Set<String>>(_WaitingForOthers.new);

/// The ids of the sets that nobody shall be asked to join here, although the
/// account may still call them running: they were stopped on this device. One
/// that another device may still play can be joined. That is the artist's way
/// back into it, to stop it from here.
final leftSetsProvider = Provider<Set<String>>((ref) => ref
    .watch(stoppedSetsProvider)
    .difference(ref.watch(_waitingForOthersProvider)));
