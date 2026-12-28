import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/transact.dart';
import '../data/local_store.dart';
import '../data/relay/relay_client.dart' show CallableInvoker;
import '../domain/stopped_set.dart';
import '../domain/tip.dart';
import '../domain/tip_method.dart';
import 'auth_providers.dart';
import 'cloud_session_coordinator.dart';
import 'providers.dart';
import 'session_coordinator.dart';

/// Finishes sets that were stopped on this device: ends them in the account,
/// writes their final list and lets the server put every tip where it belongs
/// (`settleSet`).
///
/// A set waits as a [StoppedSet] in the device's storage until all of that is
/// done, so it survives a dead connection, a closed tab and a restart.
class SetSettler {
  SetSettler({
    required LocalStore store,
    required String Function() deviceId,
    required FirebaseFirestore? Function(String uid) dbFor,
    required CallableInvoker Function(String uid) callFor,
    void Function()? onChanged,
  })  : _store = store,
        _deviceId = deviceId,
        _dbFor = dbFor,
        _callFor = callFor,
        _onChanged = onChanged;

  final LocalStore _store;
  final String Function() _deviceId;

  /// The Firestore of an account's own session, or null while it has none. A
  /// set is never written with another account's.
  final FirebaseFirestore? Function(String uid) _dbFor;
  final CallableInvoker Function(String uid) _callFor;
  final void Function()? _onChanged;

  static const retryEvery = Duration(seconds: 30);

  /// Sets whose stop is still collecting their last tips.
  final Set<String> _held = {};
  Timer? _retry;
  Future<void>? _running;
  bool _again = false;
  bool _disposed = false;

  /// Whether account [uid] is still signed in on this device.
  bool signedIn(String uid) => _dbFor(uid) != null;

  /// Whether this device stopped the set [sessionId] of account [uid].
  bool holds(String uid, String sessionId) =>
      _store.hasStoppedSet(uid, sessionId);

  Iterable<StoppedSet> _of(String uid, String bandId) => _store
      .readStoppedSets()
      .where((set) => set.uid == uid && set.bandId == bandId);

  /// Whether a stopped set of the band is not finished yet.
  bool waits(String uid, String bandId) => _of(uid, bandId).isNotEmpty;

  /// The tips of the band's stopped sets that are not finished yet.
  Set<String> tipsOf(String uid, String bandId, {required String except}) =>
      tipsOfOtherSets(_of(uid, bandId).map((set) => set.session), except);

  /// Keeps [set]. With [hold] nothing is done with it before [release].
  Future<void> add(StoppedSet set, {bool hold = false}) async {
    if (hold) _held.add(set.session.id);
    await _store.saveStoppedSet(set);
    _changed();
    if (!hold) unawaited(run());
  }

  void release(String sessionId) {
    _held.remove(sessionId);
    unawaited(run());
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
      _plan();
    });
  }

  void _plan() {
    _retry?.cancel();
    _retry = null;
    if (_disposed || _store.readStoppedSets().isEmpty) return;
    _retry = Timer(retryEvery, run);
  }

  Future<void> _runAll() async {
    do {
      _again = false;
      // An account that cannot be reached is not asked for every single set.
      final unreachable = <String>{};
      for (final set in _store.readStoppedSets()) {
        if (_disposed) return;
        if (_held.contains(set.session.id) || unreachable.contains(set.uid)) {
          continue;
        }
        final db = _dbFor(set.uid);
        if (db == null) continue;
        bool done;
        try {
          done = await _finish(db, set);
        } on TransactionAbandoned {
          continue;
        } catch (e) {
          done = _isFinal(e);
          debugPrint('stopped set: ${done ? 'given up' : 'later'}: '
              '${e.runtimeType}');
          if (!done) unreachable.add(set.uid);
        }
        if (done && _mine(db, set)) {
          await _store.removeStoppedSet(set.uid, set.session.id);
          _changed();
        }
      }
    } while (_again && !_disposed);
  }

  /// The set still waits, and its account is still the one we write to. Both
  /// can end during any wait: a sign-out deletes the sets of its account.
  bool _mine(FirebaseFirestore db, StoppedSet set) =>
      !_disposed &&
      holds(set.uid, set.session.id) &&
      identical(_dbFor(set.uid), db);

  /// Firestore says no. Trying again gives the same answer.
  static bool _isFinal(Object error) =>
      error is FirebaseException &&
      error is! FirebaseFunctionsException &&
      const {'permission-denied', 'unauthenticated'}.contains(error.code);

  /// True when nothing is left to do for [set].
  Future<bool> _finish(FirebaseFirestore db, StoppedSet set) async {
    final id = set.session.id;
    final band = db.doc('users/${set.uid}/bands/${set.bandId}');
    final doc = band.collection('sessions').doc(id);
    final live = db.doc('users/${set.uid}/live/current');

    // Null: there is nothing to finish. Otherwise when the set ended, and
    // whether the account had an end that stays.
    final end = await transact<({DateTime at, bool wasThere})?>(
        db, [live, band, doc], (tx, docs) {
      final [liveSnap, bandSnap, setSnap] = docs;
      if (!bandSnap.exists) return null;
      final now = DateTime.now().millisecondsSinceEpoch;
      final current = liveSnap.data();
      final named = current?['sessionId'] == id;
      final elsewhere = named && current?['leaderDeviceId'] != _deviceId();
      final active = current?['active'] == true;
      if (elsewhere &&
          active &&
          CloudSessionCoordinator.leaseAlive(_ms(current, 'leaderLeaseUntilMs'),
              nowMs: now)) {
        return null; // Another device plays on. The set is that one's to end.
      }

      var session = set.session;
      if (!named) {
        // Another set began before this one was stopped here. One account has
        // one running set, so this one ended there.
        final next = DateTime.fromMillisecondsSinceEpoch(
            _ms(current, 'startedAtMs'));
        if (next.isAfter(session.startedAt) &&
            next.isBefore(session.endedAt!)) {
          session = endSession(session, next);
        }
      }

      final there = setSnap.data();
      final thereEnd = (there?['endedAt'] as num?)?.toInt();
      // Once another set has begun, nobody can tell any more whether a device
      // took over from this one. Then the end that is there stays.
      final wrong = thereEnd != null &&
          set.led &&
          named &&
          !elsewhere &&
          thereEnd < session.endedAt!.millisecondsSinceEpoch;
      if (thereEnd != null && !wrong) {
        if (named && active) {
          tx.update(live, {'active': false, 'endedAtMs': thereEnd});
        }
        return (
          at: DateTime.fromMillisecondsSinceEpoch(thereEnd),
          wasThere: true,
        );
      }
      if (wrong) {
        session = endSession(session, session.endedAt!);
        for (final tip in _tipsOf(there!)) {
          session.addTip(tip);
        }
        session.applyRollovers();
      }
      if (named && (active || wrong)) {
        tx.update(live, {
          'active': false,
          'endedAtMs': session.endedAt!.millisecondsSinceEpoch,
        });
      }
      tx.set(doc, {...session.toJson(), 'updatedAtMs': now});
      return (at: session.endedAt!, wasThere: false);
    }, attempts: 3, wanted: () => _mine(db, set));
    if (end == null) return true;

    if (end.wasThere) await _addMissing(db, doc, set, end.at);
    if (!_mine(db, set)) return false;
    return settle(set.uid, set.bandId, id);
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
        .timeout(kTransactionPatience);
    final known = {for (final tip in there.docs) tip.id};
    own.removeWhere((tip) => known.contains(tip.id));
    if (own.isEmpty || !_mine(db, set)) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < own.length; i += 400) {
      final batch = db.batch();
      for (final tip in own.skip(i).take(400)) {
        batch.set(col.doc(tip.id), {...tip.toJson(), 'updatedAtMs': now});
      }
      await batch.commit().timeout(kTransactionPatience);
    }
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

final setSettlerProvider = Provider<SetSettler>((ref) {
  final settler = SetSettler(
    store: ref.watch(localStoreProvider),
    deviceId: () => ref.read(deviceIdProvider),
    dbFor: (uid) {
      if (!ref.mounted) return null;
      final own = ref.read(accountSessionsProvider).sessionFor(uid)?.firestore;
      if (own != null) return own;
      // An open account without a slot of its own: the legacy session.
      final open = ref.read(authControllerProvider).user?.uid == uid &&
          ref.read(accountsDirectoryProvider).active.id == uid;
      return open ? ref.read(firestoreProvider) : null;
    },
    callFor: (uid) => ref.read(accountCallablesProvider)(uid),
    onChanged: () {
      if (ref.mounted) ref.read(stoppedSetsProvider.notifier).refresh();
    },
  );
  ref.onDispose(settler.dispose);
  return settler;
});

/// The ids of the sets that were stopped here and are not finished yet. The
/// account may still call them running, and nobody shall be asked to join them.
class StoppedSetsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _read();

  Set<String> _read() => {
        for (final set in ref.read(localStoreProvider).readStoppedSets())
          set.session.id,
      };

  void refresh() {
    final next = _read();
    if (!setEquals(next, state)) state = next;
  }
}

final stoppedSetsProvider =
    NotifierProvider<StoppedSetsNotifier, Set<String>>(
        StoppedSetsNotifier.new);
