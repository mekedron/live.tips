import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/one_tab.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_bridge_codec.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_transport.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'stripe_world.dart' show FakeStripe;

/// Sets of an account on devices that lose the internet.
///
/// The Firestore of each device behaves like the real one where
/// fake_cloud_firestore does not: it can be out of reach or silent, it can
/// answer from the cache, and an error thrown inside a transaction comes out as
/// something else, as on the web.

const uid = 'uid_cloud';
const band = 'band_1';

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// What the web makes of a Dart exception thrown inside a transaction.
class JsError {
  const JsError();
}

/// One device's connection to the shared Firestore.
class DeviceFirestore extends Fake implements FirebaseFirestore {
  DeviceFirestore(this.inner);

  final FakeFirebaseFirestore inner;

  /// Reads in a transaction fail with this.
  FirebaseException? refuse;

  /// So many transactions fail, and the next one works.
  int failNext = 0;

  /// So many transactions that name a size are written, and the device hears
  /// that they failed.
  int loseAnswers = 0;

  /// The same for transactions that take the lead.
  int loseLeads = 0;

  /// Transactions wait until this completes.
  Completer<void>? silence;

  /// Transactions work and the listener is not back yet. Seen in the web app:
  /// 37 s after the internet had returned.
  bool deaf = false;

  /// How long the next news of live/current takes to this device. News never
  /// overtake each other.
  Duration Function()? newsTake;
  Future<void> _lastNews = Future.value();

  Future<void> _arrives() {
    final way = newsTake;
    if (way == null) return Future.value();
    final before = _lastNews;
    return _lastNews = Future.wait([before, Future<void>.delayed(way())]);
  }

  /// The tips of a set reach this device only while it has internet, as in the
  /// real one, and those it missed come with [tipsArrive]. Set it before the
  /// set starts.
  bool missesTips = false;
  final _tips = <_Far>[];
  final _tipsHeard = <String, QuerySnapshot<Map<String, dynamic>>>{};

  /// The listeners of the tips are back, too.
  void tipsArrive() {
    for (final tips in _tips) {
      tips.release();
    }
  }

  /// What ends each listener of live/current and, with [missesTips], of the tips.
  final _refusals = <void Function()>[];

  /// The server refuses the listeners. The real one tells each of them once, and
  /// none ever hears anything again, whatever becomes of the sign-in.
  void refuseListeners() {
    refuse = firestoreError('permission-denied');
    for (final end in [..._refusals]) {
      end();
    }
    _refusals.clear();
  }

  /// How many listeners asked while the server refused them.
  int refusedListens = 0;

  /// Ends [out], which listens with [sub], at the next [refuseListeners], or
  /// at once when the server refuses already.
  void _mayRefuse<T>(StreamController<T> out, StreamSubscription<T> sub) {
    void end() {
      unawaited(sub.cancel());
      if (!out.isClosed) out.addError(refuse!);
    }

    if (refuse?.code != 'permission-denied') return _refusals.add(end);
    refusedListens++;
    end();
  }

  /// Reading a band's sets from the server fails.
  bool setsUnread = false;

  /// Reads of a collection with this name wait until the gate completes.
  final Map<String, Gate> slow = {};

  /// Runs just before a transaction reads.
  Future<void> Function()? beforeTransaction;

  int transactions = 0;
  DocumentSnapshot<Map<String, dynamic>>? _heard;
  final _live = <StreamController<DocumentSnapshot<Map<String, dynamic>>>>[];

  static const _livePath = 'users/$uid/live/current';

  void offline() => refuse = firestoreError('unavailable');
  void online() {
    refuse = null;
    unawaited(_saveAll());
  }

  /// The listeners of live/current answer once more, now from there.
  Future<void> hear({required bool fromCache}) async {
    final snap = await inner.doc(_livePath).get();
    for (final to in [..._live]) {
      if (!to.isClosed) to.add(_Snap(snap, fromCache));
    }
  }

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) async {
    transactions++;
    await beforeTransaction?.call();
    if (failNext > 0) {
      failNext--;
      throw firestoreError('unavailable');
    }
    final T result;
    var sized = false;
    var led = false;
    try {
      result = await inner.runTransaction<T>((tx) async {
        try {
          final mine = _Tx(tx, this);
          final answer = await transactionHandler(mine);
          sized = mine.sized;
          led = mine.led;
          return answer;
        } catch (_) {
          throw const JsError();
        }
      });
    } catch (_) {
      throw const JsError();
    }
    if (sized && loseAnswers > 0) {
      loseAnswers--;
      throw firestoreError('unavailable');
    }
    if (led && loseLeads > 0) {
      loseLeads--;
      throw firestoreError('unavailable');
    }
    return result;
  }

  /// The band's settings are saved as the real one does it: a write waits for
  /// the internet, and they reach the account in the order they were made. With
  /// [savesTake] each takes that long.
  Duration? savesTake;
  final _saves = <Future<void> Function()>[];
  bool _saving = false;

  Future<void> _save(Future<void> Function() write) {
    final done = Completer<void>();
    _saves.add(() => write().then(done.complete, onError: done.completeError));
    unawaited(_saveAll());
    return done.future;
  }

  Future<void> _saveAll() async {
    if (_saving) return;
    _saving = true;
    while (_saves.isNotEmpty && refuse?.code != 'unavailable') {
      if (savesTake case final time?) await Future<void>.delayed(time);
      if (refuse?.code == 'unavailable') break;
      await _saves.removeAt(0)();
    }
    _saving = false;
  }

  @override
  DocumentReference<Map<String, dynamic>> doc(String documentPath) =>
      documentPath == _livePath
          ? _LiveRef(inner.doc(documentPath), this)
          : missesTips && documentPath.contains('/sessions/')
              ? _SetRef(inner.doc(documentPath), this)
              : inner.doc(documentPath);

  @override
  CollectionReference<Map<String, dynamic>> collection(
          String collectionPath) =>
      setsUnread && collectionPath.endsWith('/sessions')
          ? throw firestoreError('unavailable')
          : switch (slow[collectionPath.split('/').last]) {
              final gate? => _Slow(inner.collection(collectionPath), gate),
              null when collectionPath == 'users' =>
                _Users(inner.collection(collectionPath), this),
              null => inner.collection(collectionPath),
            };

  @override
  WriteBatch batch() => inner.batch();

  @override
  Future<void> waitForPendingWrites() async {}
}

class Gate {
  bool asked = false;
  final open = Completer<void>();
}

// ignore: subtype_of_sealed_class
class _Slow extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Slow(this.inner, this.gate);
  final Query<Map<String, dynamic>> inner;
  final Gate gate;

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      _Slow(inner.orderBy(field, descending: descending), gate);

  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _Slow(inner.limit(limit), gate);

  @override
  Query<Map<String, dynamic>> where(Object field,
          {Object? isEqualTo,
          Object? isNotEqualTo,
          Object? isLessThan,
          Object? isLessThanOrEqualTo,
          Object? isGreaterThan,
          Object? isGreaterThanOrEqualTo,
          Object? arrayContains,
          Iterable<Object?>? arrayContainsAny,
          Iterable<Object?>? whereIn,
          Iterable<Object?>? whereNotIn,
          bool? isNull}) =>
      _Slow(
          inner.where(field,
              isLessThanOrEqualTo: isLessThanOrEqualTo,
              isGreaterThanOrEqualTo: isGreaterThanOrEqualTo),
          gate);

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    gate.asked = true;
    await gate.open.future;
    return inner.get(options);
  }
}

class _Tx extends Fake implements Transaction {
  _Tx(this.inner, this.db);
  final Transaction inner;
  final DeviceFirestore db;
  bool sized = false;
  bool led = false;

  static DocumentReference<T> _real<T>(DocumentReference<T> ref) =>
      switch (ref) {
        final _LiveRef live => live.inner as DocumentReference<T>,
        final _SetRef set => set.inner as DocumentReference<T>,
        final _BandRef band => band.inner as DocumentReference<T>,
        _ => ref,
      };

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
      DocumentReference<T> documentReference) async {
    await db.silence?.future;
    if (db.refuse case final error?) throw error;
    return inner.get(_real(documentReference));
  }

  @override
  Transaction set<T>(DocumentReference<T> documentReference, T data,
      [SetOptions? options]) {
    inner.set(_real(documentReference), data, options);
    return this;
  }

  @override
  Transaction update(
      DocumentReference documentReference, Map<Object, Object?> data) {
    if (data.containsKey('capacityMinor')) sized = true;
    if (data.containsKey('leaderDeviceId')) led = true;
    inner.update(_real(documentReference), data);
    return this;
  }
}

// ignore: subtype_of_sealed_class
class _Users extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Users(this.inner, this.db);
  final CollectionReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _UserRef(inner.doc(path), db);
}

// ignore: subtype_of_sealed_class
class _UserRef extends Fake implements DocumentReference<Map<String, dynamic>> {
  _UserRef(this.inner, this.db);
  final DocumentReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    final all = inner.collection(path);
    return path == 'bands' ? _Bands(all, db) : all;
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);
}

// ignore: subtype_of_sealed_class
class _Bands extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Bands(this.inner, this.db);
  final CollectionReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _BandRef(inner.doc(path), db);

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots(includeMetadataChanges: includeMetadataChanges);
}

// ignore: subtype_of_sealed_class
class _BandRef extends Fake implements DocumentReference<Map<String, dynamic>> {
  _BandRef(this.inner, this.db);
  final DocumentReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      db._save(() => inner.set(data, options));

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      inner.collection(path);
}

// ignore: subtype_of_sealed_class
class _SetRef extends Fake implements DocumentReference<Map<String, dynamic>> {
  _SetRef(this.inner, this.db);
  final DocumentReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      inner.set(data, options);

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    final tips = _Far(inner.collection(path), db);
    db._tips.add(tips);
    return tips;
  }
}

// The tips of a set, as a device hears of them that can lose its internet.
// ignore: subtype_of_sealed_class
class _Far extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Far(this.inner, this.db, [this._query, this._asked = '']);
  final CollectionReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;
  final Query<Map<String, dynamic>>? _query;

  /// What is asked of the tips, to tell two questions apart.
  final String _asked;
  String get _question => '${inner.path} $_asked';
  final _missed = <void Function()>[];

  bool get _reached => db.refuse == null && db.silence == null && !db.deaf;

  void release() {
    if (!_reached) return;
    for (final tell in _missed) {
      tell();
    }
    _missed.clear();
  }

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      inner.doc(path);

  @override
  Query<Map<String, dynamic>> orderBy(Object field,
      {bool descending = false}) {
    final sorted =
        _Far(inner, db, inner.orderBy(field, descending: descending), '$field');
    db._tips.add(sorted);
    return sorted;
  }

  @override
  Query<Map<String, dynamic>> limit(int limit) {
    // The live Firestore refuses more, the emulator does not.
    if (limit > 10000) throw firestoreError('invalid-argument');
    return _Far(inner, db, (_query ?? inner).limit(limit), '$_asked $limit');
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    late final StreamController<QuerySnapshot<Map<String, dynamic>>> out;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? sub;
    out = StreamController(
      onListen: () {
        sub = (_query ?? inner).snapshots().listen((snap) {
          void tell() {
            if (out.isClosed) return;
            db._tipsHeard[_question] = snap;
            out.add(snap);
          }

          _reached && _missed.isEmpty ? tell() : _missed.add(tell);
        });
        db._mayRefuse(out, sub!);
      },
      onCancel: () {
        db._tipsHeard.remove(_question);
        return sub?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    if (db.slow['tips'] case final gate?) {
      gate.asked = true;
      await gate.open.future;
    }
    // Over a connection that is dead without anybody knowing, the real one
    // answers with what a listener for the same question heard last, and says
    // that it comes from the server.
    if (db.refuse == null && !_reached) {
      if (db._tipsHeard[_question] case final heard?) return heard;
    }
    if (!_reached) throw db.refuse ?? firestoreError('unavailable');
    return (_query ?? inner).get(options);
  }
}

// ignore: subtype_of_sealed_class
class _LiveRef extends Fake implements DocumentReference<Map<String, dynamic>> {
  _LiveRef(this.inner, this.db);
  final DocumentReference<Map<String, dynamic>> inner;
  final DeviceFirestore db;

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    // Without the metadata Firestore does not say where an answer comes from.
    if (!includeMetadataChanges) return inner.snapshots();
    late final StreamController<DocumentSnapshot<Map<String, dynamic>>> out;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? sub;
    out = StreamController(
      onListen: () {
        sub = inner.snapshots().listen((snap) async {
          if (db.newsTake != null) await db._arrives();
          if (out.isClosed) return;
          // Offline, nothing new comes in.
          if (db.refuse == null && db.silence == null && !db.deaf) {
            db._heard = snap;
            out.add(_Snap(snap, false));
          }
        });
        db._mayRefuse(out, sub!);
      },
      onCancel: () => sub?.cancel(),
    );
    db._live.add(out);
    return out.stream;
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    if (options?.source == Source.server) {
      if (db.refuse case final refuse?) throw refuse;
      // The real one asks its listener first. Seen behind a proxy that stopped
      // passing anything on.
      if (db.silence != null) {
        return db._heard ?? await db.silence!.future.then((_) => inner.get());
      }
    }
    return inner.get(options);
  }

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;
}

// ignore: subtype_of_sealed_class
class _Snap extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snap(this.inner, this.fromCache);
  final DocumentSnapshot<Map<String, dynamic>> inner;
  final bool fromCache;

  @override
  bool get exists => inner.exists;

  @override
  Map<String, dynamic>? data() => inner.data();

  @override
  SnapshotMetadata get metadata => _Meta(fromCache);
}

class _Meta extends Fake implements SnapshotMetadata {
  _Meta(this.isFromCache);

  @override
  final bool isFromCache;

  @override
  bool get hasPendingWrites => false;
}

/// What the server counts for the page of an account from the stored tips of the
/// set [id] (`requestsOfSet`).
Future<Map<String, dynamic>> storedRequests(
    FirebaseFirestore db, String id) async {
  final tips =
      await db.collection('users/$uid/bands/$band/sessions/$id/tips').get();
  final songs = <String, Map<String, dynamic>>{};
  for (final tip in tips.docs) {
    final song = tip.data()['songId'] as String?;
    final amount = tip.data()['amountMinor'] as int;
    if (song == null) continue;
    final before = songs[song] ?? const {'t': 0, 'c': 0};
    songs[song] = {
      't': (before['t'] as int) + amount,
      'c': (before['c'] as int) + 1,
      's': 'q',
    };
  }
  return songs;
}

/// The songs of a page after a message with the [queue] of its set
/// (`songsOfSet`): [counted] so far, what [stored] has more, and the verdicts.
Map<String, dynamic> songsOfSet(Map<String, dynamic> counted,
    Map<String, dynamic> stored, Map<String, dynamic> queue) {
  int c(Object? song) => song is Map ? song['c'] as int : 0;
  final songs = {
    ...counted,
    for (final MapEntry(:key, :value) in stored.entries)
      if (c(value) > c(counted[key]))
        key: {...value as Map, 's': (counted[key] as Map?)?['s'] ?? 'q'},
  };
  return {
    for (final MapEntry(:key, :value) in songs.entries)
      key: switch (queue[key]) {
        final Map said => {...value as Map, 's': said['s']},
        _ => value,
      },
  };
}

/// Whether the page has fewer requests for a song than the app has heard of.
bool lacksRequests(Map<String, dynamic> songs, Map<String, dynamic> queue) =>
    queue.entries.any((song) =>
        ((song.value as Map)['c'] as int) >
        ((songs[song.key] as Map?)?['c'] as int? ?? 0));

/// The tip pages as the server keeps them (`setJarRequestsHandler`).
class TipPages {
  /// With the database of the account the server counts a set's requests from
  /// its stored tips. Without one it takes what the app says, as it does for a
  /// page without an account, and as every server did before.
  TipPages([this.account]);
  final FirebaseFirestore? account;

  /// Until when nobody is asked: open or not, by page.
  final open = <String, bool>{'jar_1': false};

  /// The set that reset the page last.
  final resetBy = <String, String>{};

  /// The songs fans have asked for, by page.
  final songs = <String, Map<String, dynamic>>{};

  final heard = <Map<String, dynamic>>[];

  /// Calls that did not reach the server.
  int lost = 0;

  /// The server's own refusal.
  String? refuses;

  /// While set, messages stay on their way until the test lets them arrive.
  bool holds = false;
  final held = <Completer<void>>[];

  /// How long the next message takes.
  Duration Function()? messagesTake;

  /// A fan asks for a song on [page] while [set] runs: the server stores the tip
  /// and counts it in one step (`tipHandler`).
  Future<void> request(String page, String set, String tipId,
      {String song = 'sng_1'}) async {
    await account!
        .doc('users/$uid/bands/$band/sessions/$set/tips/$tipId')
        .set(fanTip(tipId, song: song).toJson());
    final before = songs[page]?[song] as Map?;
    songs[page] = {
      ...?songs[page],
      song: {
        't': (before?['t'] as int? ?? 0) + 700,
        'c': (before?['c'] as int? ?? 0) + 1,
        's': before?['s'] ?? 'q',
      },
    };
  }

  static int _start(String set) => int.parse(set.substring(4), radix: 36);

  CallableInvoker from(Device device) =>
      reach(() => device.firestore.refuse?.code != 'unavailable');

  CallableInvoker reach(bool Function() online) => (name, args) async {
        if (!online()) {
          lost++;
          throw FakeFunctionsException('unavailable');
        }
        if (name != 'setJarRequests') return const {};
        if (holds) {
          final way = Completer<void>();
          held.add(way);
          await way.future;
        }
        if (messagesTake case final take?) await Future<void>.delayed(take());
        if (refuses case final code?) throw FakeFunctionsException(code);
        final page = args['jarId'] as String;
        if (!open.containsKey(page)) throw FakeFunctionsException('not-found');
        heard.add(args);
        final last = resetBy[page];
        if (args['closeOf'] case final String set
            when last != null && _start(last) > _start(set)) {
          return const {};
        }
        final reset = args['resetBy'] as String?;
        final db = account;
        if (args['queue'] case final Map<String, dynamic> queue) {
          final counted =
              reset == last ? {...?songs[page]} : <String, dynamic>{};
          if (db == null || reset == null) {
            if (reset == null || reset != last) songs[page] = {...queue};
          } else {
            if (reset != last && last != null) {
              final live = (await db.doc('users/$uid/live/current').get()).data();
              if (live?['active'] == true && live?['sessionId'] == last) {
                return const {};
              }
            }
            songs[page] = songsOfSet(
                counted,
                reset != last || lacksRequests(counted, queue)
                    ? await storedRequests(db, reset)
                    : const {},
                queue);
          }
        }
        if (reset != null) resetBy[page] = reset;
        if (args['open'] case final bool said) open[page] = said;
        return const {};
      };
}

/// One device's storage. The real one is a single object per process.
class MemoryPrefs extends Fake implements SharedPreferences {
  final Map<String, Object> values = {};

  /// Takes nothing new, as a browser does whose storage is full.
  bool full = false;

  @override
  Object? get(String key) => values[key];
  @override
  String? getString(String key) => values[key] as String?;
  @override
  int? getInt(String key) => values[key] as int?;
  @override
  bool? getBool(String key) => values[key] as bool?;
  @override
  List<String>? getStringList(String key) => values[key] as List<String>?;
  @override
  Set<String> getKeys() => values.keys.toSet();
  @override
  bool containsKey(String key) => values.containsKey(key);

  Future<bool> _put(String key, Object value) async {
    if (full && !values.containsKey(key)) throw StateError('storage full');
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setString(String key, String value) => _put(key, value);
  @override
  Future<bool> setInt(String key, int value) => _put(key, value);
  @override
  Future<bool> setBool(String key, bool value) => _put(key, value);
  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _put(key, value);
  @override
  Future<bool> remove(String key) async => values.remove(key) != null;
}

class SilentStage extends StageTransport {
  @override
  Future<void> send(StageOutMessage msg) async {}
  @override
  Future<void> reload() async {}
  @override
  void dispose() {}
}

/// Stripe, as one device sees it.
class ScriptedStripe extends TipSource {
  final List<Tip> next = [];
  final List<({DateTime startedAt, bool backfill})> primed = [];

  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {
    primed.add((startedAt: startedAt, backfill: backfill));
  }

  /// As the real one: until they are accepted, the next poll has them again.
  @override
  Future<List<Tip>> pollNew() async => _polled = [...next];
  List<Tip> _polled = const [];

  @override
  void accept([TipPoll? poll]) {
    next.removeWhere(_polled.contains);
    _polled = const [];
  }

  @override
  String? get cursor => null;
}

class _Publisher extends Fake implements JarRequestsPublisher {
  _Publisher(this.published);
  final List<bool> published;

  @override
  void onOpenChanged(LiveSession session, {bool resetQueue = false}) =>
      published.add(resetQueue);
  @override
  void onQueueChanged(LiveSession session) {}
  @override
  bool get hasPage => false;
  @override
  Future<bool> onStop(LiveSession session) async => false;
  @override
  void dispose() {}
}

/// Accounts that are signed in on the device beside the open one, each with a
/// Firestore of its own.
class _OtherAccounts extends AccountSessions {
  _OtherAccounts(this.databases, this.ended)
      : super(readSlots: () => const {}, saveSlots: (_) async {});

  final Map<String, FirebaseFirestore> databases;
  final Set<String> ended;

  @override
  AccountSession? sessionFor(String uid) => switch (databases[uid]) {
        final db? => AccountSession(
            uid: uid,
            appName: 'slot_$uid',
            handles: SessionHandles(
                auth: MockFirebaseAuth(
                    signedIn: !ended.contains(uid),
                    mockUser: MockUser(uid: uid)),
                firestore: db)),
        null => null,
      };
}

class _Tab implements OneTab {
  _Tab(this.all, this.name);
  final Map<String, _Tab> all;
  final String name;

  @override
  Future<bool> tryTake() async => (all[name] ??= this) == this;

  @override
  void take() => all[name] ??= this;

  @override
  void release() {
    if (all[name] == this) all.remove(name);
  }
}

class _NoopRevision extends RepoRevisionNotifier {
  @override
  void bump() {}
}

class OfflineWorld {
  OfflineWorld(this.tester, {this.follow = false});

  final WidgetTester tester;

  /// Whether the app of a device hears of changes to the account's settings.
  final bool follow;
  final db = FakeFirebaseFirestore();
  final _containers = <ProviderContainer>[];

  /// Which tab does what only one of a device does. Tabs have the same id.
  final _tabs = <String, _Tab>{};

  /// The set that a test is about.
  String setId = '';

  DocumentReference<Map<String, dynamic>> get live =>
      db.doc('users/$uid/live/current');
  DocumentReference<Map<String, dynamic>> setDoc(String id) =>
      db.doc('users/$uid/bands/$band/sessions/$id');

  Future<Map<String, dynamic>> liveData() async => (await live.get()).data()!;
  Future<Map<String, dynamic>?> setData(String id) async =>
      (await setDoc(id).get()).data();
  Future<List<String>> listOf(String id) async => [
        for (final tip in (await setData(id))!['tips'] as List)
          (tip as Map)['id'] as String,
      ];

  Future<void> open() => db
      .doc('users/$uid/bands/$band')
      .set({'name': 'The Sondheims', 'createdAtMs': 1});

  /// Lets everything that is under way end, then [time] pass.
  Future<void> wait([Duration time = Duration.zero]) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump();
    }
    for (var left = time; left > Duration.zero; left -= second) {
      await tester.pump(second);
      for (var i = 0; i < 10; i++) {
        await tester.pump();
      }
    }
  }

  static const second = Duration(seconds: 1);

  /// The clock of the sets is real, and their ids count milliseconds.
  Future<void> moment() =>
      tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));

  /// The real reading of Stripe, over this one, instead of [ScriptedStripe].
  FakeStripe? stripe;

  /// An account without a sign-in method.
  bool guest = false;

  /// The server's tip pages. With them the devices speak to the page of the
  /// band as in the app, and [Device.published] stays empty.
  TipPages? pages;

  /// The databases of other accounts that are signed in, too.
  final Map<String, FirebaseFirestore> others = {};

  /// Accounts whose sign-in has ended by itself.
  final Set<String> ended = {};

  /// `settleSet` for one of [others].
  Future<Map<String, dynamic>> Function(
      String account, Map<String, dynamic> args)? onSettleOther;

  /// The Stripe keys on the devices, by the name they are stored under.
  final keys = {'${SecureStore.kApiKeyBase}_$band': 'sk_test_key'};

  /// With [stage3d] its stage is the 3D one, and the page in it never answers.
  /// With [realPublisher] it speaks to the fan page while it has internet, and
  /// [Device.saidOpen] is what the page heard. With [ownSession] its sign-in
  /// can end by itself ([Device.signInEnds]).
  Future<Device> device(String id,
      {MemoryPrefs? prefs,
      bool stage3d = false,
      bool realPublisher = false,
      bool ownSession = false,
      bool offline = false}) async {
    final kind = guest ? AccountKind.anonymous : AccountKind.google;
    final own = prefs ?? MemoryPrefs();
    final store = LocalStore(own);
    await store.saveAccountsDirectory(AccountsDirectory(
      accounts: [
        AppAccount.localProfile(),
        AppAccount(id: uid, name: 'Casey', kind: kind),
      ],
      activeAccountId: uid,
    ));
    await store.saveActiveCloudBand(uid, band);
    final device = Device(this, own, store, DeviceFirestore(db));
    if (offline) device.firestore.offline();
    final container = ProviderContainer(overrides: [
      if (!follow) repoRevisionProvider.overrideWith(_NoopRevision.new),
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore({...keys})),
      firestoreProvider.overrideWithValue(device.firestore),
      if (ownSession)
        accountSessionsProvider.overrideWithValue(
            _OtherAccounts({uid: device.firestore}, device._ended))
      else if (others.isNotEmpty)
        accountSessionsProvider.overrideWithValue(_OtherAccounts(others, ended)),
      authServiceProvider.overrideWithValue(FakeAuthService(
          user: AuthUser(uid: uid, kind: kind))),
      deviceIdProvider.overrideWithValue(id),
      oneTabProvider.overrideWithValue((name) => _Tab(_tabs, '$id/$name')),
      stageCapabilityProvider.overrideWithValue(stage3d),
      stageTransportFactoryProvider.overrideWithValue(SilentStage.new),
      firestoreRedialerFactoryProvider.overrideWithValue(
          (db) => FirestoreRedialer(
                db: db,
                probe: () async {
                  if (!device.serverAnswers) throw firestoreError('unavailable');
                },
                redial: () async {
                  device.redials++;
                  device.firestore.deaf = false;
                  // Firestore tells of its own reconnect as of an outage.
                  await device.firestore.hear(fromCache: true);
                  await device.firestore.hear(fromCache: false);
                },
              )),
      askFirestoreProvider.overrideWithValue((_) async {
        final db = others[uid] as DeviceFirestore? ?? device.firestore;
        if (db.refuse != null) throw firestoreError('unavailable');
        await db.silence?.future.timeout(const Duration(seconds: 3));
      }),
      initialApiKeyProvider.overrideWithValue('sk_test_key'),
      if (stripe case final stripe?)
        stripeHttpClientProvider.overrideWithValue(stripe.client)
      else
        tipSourceFactoryProvider.overrideWithValue(
            ({required demo, required apiKey, required jar}) => device.stripe),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      if (pages case final pages?)
        relayClientProvider.overrideWithValue(RelayClient(
            auth: FakeRelayAuth(owned: true), invoke: pages.from(device)))
      else
        jarRequestsPublisherFactoryProvider.overrideWithValue(
          ({required serverComputesTotals}) => realPublisher
              ? JarRequestsPublisher(
                  client: fakeRelayClient(FakeCallables({
                    'setJarRequests': (args) {
                      if (device.firestore.refuse != null) {
                        throw FakeFunctionsException('unavailable');
                      }
                      if (args['open'] case final bool open) {
                        device.saidOpen.add(open);
                      }
                      return const {};
                    },
                  })),
                  jar: const RelayJar(
                    jarId: 'jar_1',
                    tipUrl: 'https://tip.live.tips/t/jar_1',
                    artistName: 'The Sondheims',
                    currency: 'usd',
                    createdAtMs: 1,
                  ),
                  secret: 'sec_1',
                  serverComputesTotals: serverComputesTotals,
                  whereIsSet: (set) =>
                      whereSetIs(device.firestore, uid, set, deviceId: id),
                )
              : _Publisher(device.published)),
      accountCallablesProvider.overrideWithValue((account) => (name, args) {
            if (pages case final pages? when name == 'setJarRequests') {
              return pages.from(device)(name, args);
            }
            if (name != 'settleSet') {
              return device.onCall?.call(name, args) ?? Future.value(const {});
            }
            if (others.containsKey(account)) {
              return onSettleOther!(account, args);
            }
            if (account != uid) throw StateError('settled for $account');
            device.settled.add(args);
            return device.onSettle(args);
          }),
    ]);
    device.container = container;
    _containers.add(container);
    final repo = container.read(accountDataRepositoryProvider);
    for (var i = 0; i < 50 && repo.listBands().isEmpty; i++) {
      await tester.pump();
    }
    expect(container.read(appStateProvider).accountId, band);
    await wait();
    return device;
  }

  void close() {
    for (final container in _containers) {
      container.dispose();
    }
    _containers.clear();
  }
}

class Device {
  Device(this.world, this.prefs, this.store, this.firestore);

  final OfflineWorld world;
  final MemoryPrefs prefs;
  final LocalStore store;
  final DeviceFirestore firestore;
  final stripe = ScriptedStripe();

  final _ended = <String>{};

  /// The account's sign-in ends here, for example by "Sign out everywhere else"
  /// on another device. The internet is there.
  void signInEnds() {
    _ended.add(uid);
    firestore.refuse = firestoreError('permission-denied');
  }

  /// Firestore's server answers a plain question, whatever Firestore does.
  bool serverAnswers = false;

  /// How often the set had Firestore connect again.
  int redials = 0;
  late ProviderContainer container;

  /// Whether each word to the fan page on open requests also clears its queue.
  final List<bool> published = [];

  /// What the fan page heard from here about open requests.
  final List<bool> saidOpen = [];

  /// What this device asked of `settleSet`.
  final List<Map<String, dynamic>> settled = [];
  Future<Map<String, dynamic>> Function(Map<String, dynamic> args) onSettle =
      (_) async => {'ok': true, 'more': false};

  /// Any other call to the server.
  Future<Map<String, dynamic>> Function(String name, Map<String, dynamic> args)?
      onCall;

  LiveState? get stage => container.read(liveSessionProvider);
  LiveSessionController get controller =>
      container.read(liveSessionProvider.notifier);

  Future<void> goLive({int goal = 10000}) async {
    await world.moment();
    final start = controller.start(goalMinor: goal);
    Object? error;
    var done = false;
    unawaited(start.then((_) => done = true, onError: (Object e) {
      error = e;
      done = true;
    }));
    for (var i = 0; i < 12 && !done; i++) {
      await world.wait(OfflineWorld.second);
    }
    expect(done, isTrue, reason: 'the start never came back');
    if (error != null) throw error!;
    await world.wait();
  }

  Future<LiveSession?> stop() async {
    await world.moment();
    LiveSession? summary;
    unawaited(controller.stop().then((s) => summary = s));
    for (var i = 0; i < 12 && summary == null; i++) {
      await world.wait(OfflineWorld.second);
    }
    await world.wait();
    return summary;
  }

  Future<void> join() async {
    await controller.join(ActiveSessionInfo.fromData(await world.liveData())!);
    await world.wait();
  }

  /// The app is gone, as after a crash or a closed tab.
  void close() {
    world._containers.remove(container);
    container.dispose();
  }

  Future<Device> restart(String id, {bool offline = false}) {
    close();
    return world.device(id, prefs: prefs, offline: offline);
  }
}

Tip card(String id, {DateTime? at, int amount = 500}) => Tip(
      id: id,
      amountMinor: amount,
      currency: 'usd',
      createdAt: at ?? DateTime.now(),
      livemode: false,
    );

Tip fanTip(String id, {DateTime? at, int amount = 700, String? song}) => Tip(
      id: id,
      amountMinor: amount,
      currency: 'usd',
      createdAt: at ?? DateTime.now(),
      livemode: false,
      verified: false,
      viaService: true,
      method: TipMethod.revolut,
      songId: song,
      songTitle: song == null ? null : 'Wonderwall',
    );

/// Runs [body] in a world whose clock the test moves.
void offlineTest(String name, Future<void> Function(OfflineWorld w) body,
        {bool follow = false}) =>
    testWidgets(name, (tester) async {
      final w = OfflineWorld(tester, follow: follow);
      await w.open();
      try {
        await body(w);
      } finally {
        w.close();
        await tester.pump(const Duration(minutes: 2));
      }
    });
