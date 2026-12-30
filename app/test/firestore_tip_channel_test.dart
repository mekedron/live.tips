import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/data/relay/firestore_tip_channel.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';

import 'helpers.dart';

const _jarId = 'jar_live';
const _path = 'jars/$_jarId/pendingTips';

Map<String, dynamic> _pendingTip({
  Object? method = 'revolut',
  Object? amountMinor = 500,
  Object? currency = 'EUR',
  Object? name = 'Sam',
  Object? message = 'Great set!',
  Object? tsMs = 1770000000000,
  Object? songId,
  Object? songTitle,
}) =>
    {
      'method': method,
      'amountMinor': amountMinor,
      'currency': currency,
      'name': name,
      'message': message,
      'tsMs': tsMs,
      'songId': ?songId,
      'songTitle': ?songTitle,
    };

/// The channel under test, wired to [db] with a backend that accepts the
/// claim. [watch] overrides the Firestore listener (used for the rules test).
({FirestoreTipChannel channel, FakeCallables backend}) _channel(
  FirebaseFirestore db, {
  FakeCallables? backend,
  String? uid = 'uid_relay',
  PendingTipsWatch? watch,
  Stream<void>? listenersEnded,
  FirestoreRedialer? redialer,
  Duration? Function(int attempt)? backoff,
}) {
  final calls = backend ?? FakeCallables();
  final auth = FakeRelayAuth(uid: uid);
  return (
    channel: FirestoreTipChannel(
      db: db,
      auth: auth,
      client: fakeRelayClient(calls, auth: auth),
      jarId: _jarId,
      secret: 'sec',
      redialer: redialer,
      watch: watch,
      listenersEnded: listenersEnded,
      // No retries in tests: a failure should be observable, not a timer.
      backoff: backoff ?? (_) => null,
    ),
    backend: calls,
  );
}

/// Records the listen options every `snapshots()` call on the wrapped
/// collection asks for. The health flip waits for a server-confirmed
/// snapshot ([FirestoreTipChannel.applySnapshot] keys on `isFromCache`), and
/// when the cached result already matches the server — the normal case: the
/// queue is empty, acks drained it — that confirmation is a METADATA-ONLY
/// transition. The real SDK only delivers those under
/// `includeMetadataChanges: true`; fake_cloud_firestore can't reproduce the
/// suppression, so the subscription's own options are the testable contract.
class _ListenRecordingFirestore extends Fake implements FirebaseFirestore {
  _ListenRecordingFirestore(this.inner);

  final FakeFirebaseFirestore inner;

  /// One entry per listen: the `includeMetadataChanges` it asked for.
  final listens = <bool>[];

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _ListenRecordingCollection(inner.collection(path), listens);
}

// Implementing the sealed class is deliberate, like fake_cloud_firestore's
// own fakes.
// ignore: subtype_of_sealed_class
class _ListenRecordingCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _ListenRecordingCollection(this.inner, this.listens);

  final CollectionReference<Map<String, dynamic>> inner;
  final List<bool> listens;

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    listens.add(includeMetadataChanges);
    return inner.snapshots(includeMetadataChanges: includeMetadataChanges);
  }
}

/// A server that takes the call and never answers while it is not [up].
class _HangingCallables extends FakeCallables {
  _HangingCallables(this.up);

  final bool Function() up;

  @override
  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> args) =>
      up() ? super.call(name, args) : Completer<Map<String, dynamic>>().future;
}

void main() {
  test(
      'the pendingTips listen opts into metadata changes — the ok flip rides '
      'the cache→server confirmation, which is metadata-only whenever the '
      'cached queue already matches the server (it is usually empty: acks '
      'drain it)', () async {
    final db = FakeFirebaseFirestore();
    final recorder = _ListenRecordingFirestore(db);
    final (channel: channel, backend: _) = _channel(recorder);
    addTearDown(channel.dispose);

    channel.start();
    await pumpEventQueue();

    expect(recorder.listens, [true],
        reason: 'without includeMetadataChanges the real SDK suppresses the '
            'cache→server metadata-only event, so a warm-cache attach with '
            'an unchanged (empty) queue never sees a server snapshot and '
            'the health pill reads "Tip page connecting…" until the next '
            'actual tip doc arrives — on a re-attach (foreground redial) '
            'that is a healthy feed reported as never up');
  });

  test('a pending tip is emitted, then acked by deleting the doc', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: backend) = _channel(db);
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    final tips = <Tip>[];
    channel.status.listen(statuses.add);
    channel.tips.listen(tips.add);

    channel.start();
    await pumpEventQueue();

    // The claim is what authorizes the listener — it must happen before it.
    expect(backend.names, ['claimJar']);
    expect(backend.argsFor('claimJar'),
        {'jarId': _jarId, 'secret': 'sec'});
    expect(statuses, [RelayHealth.connecting, RelayHealth.ok],
        reason: 'the listener attaching IS the feed being up');

    final doc = await db.collection(_path).add(_pendingTip());
    await pumpEventQueue();

    expect(tips, hasLength(1));
    final tip = tips.single;
    expect(tip.id, 'relay_${doc.id}', reason: 'the doc id is the relay id');
    expect(tip.method, TipMethod.revolut);
    expect(tip.amountMinor, 500);
    expect(tip.currency, 'eur');
    expect(tip.name, 'Sam');
    expect(tip.message, 'Great set!');
    expect(tip.createdAt.millisecondsSinceEpoch, 1770000000000);
    expect(tip.viaService, isTrue);
    expect(tip.verified, isFalse);

    // Delivery IS deletion: the relay keeps no tip history.
    final left = await db.collection(_path).get();
    expect(left.docs, isEmpty);
  });

  test('a tip already waiting at attach is delivered (the queue redelivers '
      'what a crash never acked)', () async {
    final db = FakeFirebaseFirestore();
    await db.collection(_path).add(_pendingTip(name: 'Early'));
    final (channel: channel, backend: _) = _channel(db);
    addTearDown(channel.dispose);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    expect(tips.map((t) => t.name), ['Early']);
    expect((await db.collection(_path).get()).docs, isEmpty);
  });

  test('a malformed doc emits nothing but is still acked — it must not jam '
      'the queue', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(db);
    addTearDown(channel.dispose);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    // Stripe never arrives on this feed (it comes through the poller), an
    // absent amount is garbage, and a missing timestamp is unusable.
    await db.collection(_path).add(_pendingTip(method: 'stripe'));
    await db.collection(_path).add(_pendingTip(amountMinor: null));
    await db.collection(_path).add(_pendingTip(tsMs: 'now'));
    await pumpEventQueue();

    expect(tips, isEmpty);
    expect((await db.collection(_path).get()).docs, isEmpty);
  });

  test('a song request carries its songId and songTitle onto the tip', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(db);
    addTearDown(channel.dispose);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    await db.collection(_path).add(_pendingTip(
          songId: 'sng_lxyz1234abcd',
          songTitle: '  Wonderwall ', // the relay trims; so do we
        ));
    await pumpEventQueue();

    expect(tips, hasLength(1));
    expect(tips.single.songId, 'sng_lxyz1234abcd');
    expect(tips.single.songTitle, 'Wonderwall');
    expect(tips.single.amountMinor, 500);
  });

  test('malformed song fields drop the FIELDS, never the tip — the money is '
      'real even when the metadata is garbage', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(db);
    addTearDown(channel.dispose);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    // Each doc is hostile in one way: a non-string id, an id with forbidden
    // characters, an over-long id, a non-string title, an over-long title
    // (121 code points), and a whitespace-only title.
    await db.collection(_path).add(_pendingTip(songId: 42, songTitle: 7));
    await db
        .collection(_path)
        .add(_pendingTip(songId: 'sng bad id!', songTitle: 'X' * 121));
    await db
        .collection(_path)
        .add(_pendingTip(songId: 'a' * 33, songTitle: '   '));
    await pumpEventQueue();

    expect(tips, hasLength(3), reason: 'every tip survives');
    for (final tip in tips) {
      expect(tip.songId, isNull);
      expect(tip.songTitle, isNull);
      expect(tip.amountMinor, 500);
    }
  });

  test('one good song field survives the other being garbage', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(db);
    addTearDown(channel.dispose);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    await db
        .collection(_path)
        .add(_pendingTip(songId: 'sng_ok', songTitle: List.filled(3, 'x')));
    await pumpEventQueue();

    expect(tips.single.songId, 'sng_ok');
    expect(tips.single.songTitle, isNull);
  });

  test('a rules rejection is terminal: unauthorized, no retry', () async {
    final db = FakeFirebaseFirestore();
    final controller =
        StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast();
    addTearDown(controller.close);
    var listens = 0;
    final (channel: channel, backend: _) = _channel(
      db,
      watch: () {
        listens++;
        return controller.stream;
      },
    );
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    channel.status.listen(statuses.add);
    channel.start();
    await pumpEventQueue();

    controller.addError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await pumpEventQueue();

    expect(statuses.last, RelayHealth.unauthorized);
    // Terminal: even a deliberate redial stays out. Only a re-link can fix it.
    channel.reconnectNow();
    await pumpEventQueue();
    expect(listens, 1);
    expect(statuses.last, RelayHealth.unauthorized);
  });

  test('listens again after the database under it was stopped, which tells the '
      'listener nothing', () async {
    final ended = StreamController<void>.broadcast();
    addTearDown(ended.close);
    var listens = 0;
    final (channel: channel, backend: _) = _channel(
      FakeFirebaseFirestore(),
      listenersEnded: ended.stream,
      watch: () {
        listens++;
        return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
      },
    );
    channel.start();
    await pumpEventQueue();
    expect(listens, 1);

    ended.add(null);
    await pumpEventQueue();
    expect(listens, 2);

    await channel.dispose();
    ended.add(null);
    await pumpEventQueue();
    expect(listens, 2);
  });

  test('any other listener error is down, not unauthorized', () async {
    final db = FakeFirebaseFirestore();
    final controller =
        StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast();
    addTearDown(controller.close);
    final (channel: channel, backend: _) =
        _channel(db, watch: () => controller.stream);
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    channel.status.listen(statuses.add);
    channel.start();
    await pumpEventQueue();

    controller.addError(
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
    );
    await pumpEventQueue();

    expect(statuses.last, RelayHealth.down);
  });

  for (final (code, message) in passingRefusals) {
    test('a claim refused with $code "$message" is down and tried again, and '
        'the tips that waited on the page arrive once', () async {
      final db = FakeFirebaseFirestore();
      var refusals = 2;
      final (channel: channel, backend: backend) = _channel(
        db,
        backend: FakeCallables({
          'claimJar': (_) {
            if (refusals-- > 0) throw FakeFunctionsException(code, message);
            return const {};
          },
        }),
        backoff: (_) => Duration.zero,
      );
      addTearDown(channel.dispose);

      final statuses = <RelayHealth>[];
      final tips = <Tip>[];
      channel.status.listen(statuses.add);
      channel.tips.listen(tips.add);
      await db.collection(_path).doc('t_1').set(_pendingTip());
      await db.collection(_path).doc('t_2').set(_pendingTip());
      channel.start();
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
        await pumpEventQueue();
      }

      expect(statuses,
          [RelayHealth.connecting, RelayHealth.down, RelayHealth.ok]);
      expect(backend.names, List.filled(3, 'claimJar'));
      expect(tips, hasLength(2));
      expect(tips.map((tip) => tip.id).toSet(), hasLength(2));
      expect((await db.collection(_path).get()).docs, isEmpty);
    });
  }

  for (final (code, message) in [
    ('not-found', 'not found'),
    ('unauthenticated', 'unauthorized'),
  ]) {
    test('a claim refused with $code "$message" is terminal: unauthorized, '
        'never listened', () async {
      final db = FakeFirebaseFirestore();
      var listens = 0;
      final (channel: channel, backend: _) = _channel(
        db,
        backend: FakeCallables({
          'claimJar': (_) => throw FakeFunctionsException(code, message),
        }),
        watch: () {
          listens++;
          return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
        },
      );
      addTearDown(channel.dispose);

      final statuses = <RelayHealth>[];
      channel.status.listen(statuses.add);
      channel.start();
      await pumpEventQueue();

      expect(statuses, [RelayHealth.connecting, RelayHealth.unauthorized]);
      expect(listens, 0, reason: 'a jar we cannot claim is never listened to');
    });
  }

  test('a claim refused with resource-exhausted is terminal: the reader list '
      'is full and no amount of retrying can drain it', () async {
    final db = FakeFirebaseFirestore();
    var listens = 0;
    final (channel: channel, backend: backend) = _channel(
      db,
      backend: FakeCallables({
        'claimJar': (_) => throw FakeFunctionsException('resource-exhausted'),
      }),
      watch: () {
        listens++;
        return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
      },
    );
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    channel.status.listen(statuses.add);
    channel.start();
    await pumpEventQueue();

    expect(statuses, [RelayHealth.connecting, RelayHealth.deviceLimit],
        reason: 'a full reader list is a permanent verdict, not "down"');
    expect(listens, 0, reason: 'a jar we cannot claim is never listened to');

    // No re-attach loop: even a deliberate redial must not hammer the claim
    // — the answer would be the same all night.
    channel.reconnectNow();
    await pumpEventQueue();
    expect(backend.names, ['claimJar']);
    expect(statuses.last, RelayHealth.deviceLimit);
  });

  test('a from-cache snapshot does not report the feed healthy — an offline '
      'device replaying its cache is not "live"', () async {
    final db = FakeFirebaseFirestore();
    final controller =
        StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast();
    addTearDown(controller.close);
    final (channel: channel, backend: _) =
        _channel(db, watch: () => controller.stream);
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    final tips = <Tip>[];
    channel.status.listen(statuses.add);
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    // fake_cloud_firestore never raises a from-cache snapshot, so feed the
    // listener's body directly — the same seam the cloud mirrors use.
    await db.collection(_path).add(_pendingTip(name: 'Cached'));
    channel.applySnapshot(
      (await db.collection(_path).get()).docs,
      fromCache: true,
    );
    await pumpEventQueue();

    expect(statuses, [RelayHealth.connecting],
        reason: 'a cached snapshot is silence from the server, not health');
    // The cached tip itself is real and still delivered (its ack queues up
    // for the reconnect).
    expect(tips.map((t) => t.name), ['Cached']);

    // The server speaking — even with nothing to say — IS the feed being up.
    channel.applySnapshot(const [], fromCache: false);
    await pumpEventQueue();
    expect(statuses, [RelayHealth.connecting, RelayHealth.ok]);

    // From the cache after that: the internet is gone, until the server is
    // back.
    channel.applySnapshot(const [], fromCache: true);
    await pumpEventQueue();
    expect(statuses.last, RelayHealth.down);
    channel.applySnapshot(const [], fromCache: false);
    await pumpEventQueue();
    expect(statuses.last, RelayHealth.ok);
  });

  test('an unreachable relay is down, and retried', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(
      db,
      backend: FakeCallables({
        'claimJar': (_) => throw FakeFunctionsException('unavailable'),
      }),
    );
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    channel.status.listen(statuses.add);
    channel.start();
    await pumpEventQueue();

    expect(statuses, [RelayHealth.connecting, RelayHealth.down]);
  });

  test('no transport identity → down (not unauthorized), and nothing is '
      'claimed', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: backend) = _channel(db, uid: null);
    addTearDown(channel.dispose);

    final statuses = <RelayHealth>[];
    channel.status.listen(statuses.add);
    channel.start();
    await pumpEventQueue();

    expect(statuses, [RelayHealth.connecting, RelayHealth.down]);
    expect(backend.calls, isEmpty);
  });

  test('the jar is claimed once, not on every re-attach', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: backend) = _channel(db);
    addTearDown(channel.dispose);

    channel.start();
    await pumpEventQueue();
    channel.reconnectNow();
    await pumpEventQueue();
    channel.reconnectNow();
    await pumpEventQueue();

    expect(backend.names, ['claimJar']);
  });

  test('dispose closes both streams and stops the feed', () async {
    final db = FakeFirebaseFirestore();
    final (channel: channel, backend: _) = _channel(db);

    final tips = <Tip>[];
    channel.tips.listen(tips.add);
    channel.start();
    await pumpEventQueue();

    await channel.dispose();
    await db.collection(_path).add(_pendingTip());
    await pumpEventQueue();

    expect(tips, isEmpty);
  });

  group('after an outage', () {
    ({FirestoreRedialer redialer, List<String> log}) redialerFor(
        FirebaseFirestore db, bool Function() up) {
      final log = <String>[];
      return (
        redialer: FirestoreRedialer(
          db: db,
          probe: () async {
            log.add('probe');
            if (!up()) throw TimeoutException('offline');
          },
          redial: () async => log.add('redial'),
        ),
        log: log,
      );
    }

    testWidgets('Firestore is made to connect again, and only then',
        (tester) async {
      final db = _ListenRecordingFirestore(FakeFirebaseFirestore());
      var up = true;
      final (:redialer, :log) = redialerFor(db, () => up);
      final (:channel, :backend) = _channel(db, redialer: redialer);
      channel.start();
      await tester.pump(const Duration(minutes: 5));
      expect(log.toSet(), {'probe'}, reason: 'never in a healthy set');
      log.clear();

      up = false;
      channel.applySnapshot([], fromCache: true);
      await tester.pump(FirestoreRedialer.every);
      expect(log, ['probe']);
      up = true;
      await tester.pump(FirestoreRedialer.every);
      expect(log, ['probe', 'probe', 'redial']);

      channel.applySnapshot([], fromCache: false);
      await tester.pump(const Duration(minutes: 5));
      expect(log.where((l) => l == 'redial'), hasLength(1));
      expect(backend.names, ['claimJar']);
      expect(db.listens, [true],
          reason: 'a listener that is there is not replaced');

      channel.applySnapshot([], fromCache: true);
      await channel.dispose();
      log.clear();
      await tester.pump(const Duration(minutes: 5));
      expect(log, isEmpty);
    });

    testWidgets('that Firestore does not notice, the warning comes, stays and '
        'goes', (tester) async {
      final db = _ListenRecordingFirestore(FakeFirebaseFirestore());
      var up = true;
      final (:redialer, :log) = redialerFor(db, () => up);
      final (:channel, backend: _) = _channel(db, redialer: redialer);
      final statuses = <RelayHealth>[];
      channel.status.listen(statuses.add);
      channel.start();
      await tester.pump(const Duration(minutes: 5));
      expect(statuses, [RelayHealth.connecting, RelayHealth.ok]);

      up = false;
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(statuses.last, RelayHealth.down);

      // Our own delete makes Firestore call its data fresh.
      channel.applySnapshot([], fromCache: false);
      await tester.pump(const Duration(seconds: 30));
      expect(statuses, hasLength(3), reason: 'nobody answered yet');
      expect(db.listens, [true]);

      // Firestore has nothing new to say to the old listener.
      up = true;
      await tester.pump(FirestoreRedialer.every);
      await tester.pump();
      expect(statuses, [
        RelayHealth.connecting,
        RelayHealth.ok,
        RelayHealth.down,
        RelayHealth.ok,
      ]);
      expect(db.listens, [true, true]);
      expect(log.where((l) => l == 'redial'), hasLength(1));

      // The next outage is noticed, too.
      up = false;
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(statuses.last, RelayHealth.down);
      await channel.dispose();
    });

    testWidgets('that began before the set, the claim that hangs is not waited '
        'for', (tester) async {
      final db = FakeFirebaseFirestore();
      var up = false;
      final backend = _HangingCallables(() => up);
      final (:redialer, log: _) = redialerFor(db, () => up);
      final (:channel, backend: _) =
          _channel(db, backend: backend, redialer: redialer);
      final statuses = <RelayHealth>[];
      channel.status.listen(statuses.add);
      channel.start();
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(statuses, [RelayHealth.connecting, RelayHealth.down]);
      up = true;
      await tester.pump(FirestoreRedialer.every);
      await tester.pump();
      expect(statuses.last, RelayHealth.ok);
      await channel.dispose();
    });

    testWidgets('nothing is asked for a page that is gone for good',
        (tester) async {
      final db = FakeFirebaseFirestore();
      final (:redialer, :log) = redialerFor(db, () => true);
      final (:channel, backend: _) = _channel(db,
          backend: FakeCallables({
            'claimJar': (_) => throw FakeFunctionsException('not-found'),
          }),
          redialer: redialer);
      channel.start();
      await tester.pump(const Duration(minutes: 5));
      expect(log, isEmpty);
      await channel.dispose();
    });

    testWidgets('a page that could not be claimed offline is claimed at once',
        (tester) async {
      final db = FakeFirebaseFirestore();
      var up = false;
      final backend = FakeCallables({
        'claimJar': (_) =>
            up ? const {} : throw TimeoutException('offline'),
      });
      final (:redialer, log: _) = redialerFor(db, () => up);
      final (:channel, backend: _) = _channel(db,
          backend: backend,
          redialer: redialer,
          backoff: (_) => const Duration(seconds: 36));
      final statuses = <RelayHealth>[];
      channel.status.listen(statuses.add);
      channel.start();
      await tester.pump(const Duration(seconds: 30));
      expect(statuses, [RelayHealth.connecting, RelayHealth.down]);
      up = true;
      await tester.pump(FirestoreRedialer.every);
      await tester.pump();
      expect(statuses.last, RelayHealth.ok);
      await channel.dispose();
    });

    /// A set in which Firestore says only what the test has it say.
    Future<({FirestoreTipChannel channel, List<RelayHealth> statuses})> running(
        WidgetTester tester, FirestoreRedialer redialer) async {
      final (:channel, backend: _) = _channel(FakeFirebaseFirestore(),
          watch: () => const Stream.empty(), redialer: redialer);
      final statuses = <RelayHealth>[];
      channel.status.listen(statuses.add);
      channel.start();
      await tester.pump();
      channel.applySnapshot([], fromCache: false);
      await tester.pump();
      expect(statuses, [RelayHealth.connecting, RelayHealth.ok]);
      statuses.clear();
      return (channel: channel, statuses: statuses);
    }

    testWidgets('that is none, because the app was away, nothing is shown',
        (tester) async {
      var up = true;
      final (:redialer, log: _) =
          redialerFor(FakeFirebaseFirestore(), () => up);
      final (:channel, :statuses) = await running(tester, redialer);

      // Seen on Android: away for a while, Firestore turns to its cache, and
      // the server speaks only after the app is on the screen again.
      leaveApp(tester);
      up = false;
      await tester.pump(const Duration(seconds: 15));
      channel.applySnapshot([], fromCache: true);
      await tester.pump(const Duration(seconds: 45));
      up = true;
      openApp(tester);
      channel.reconnectNow();
      await tester.pump(const Duration(milliseconds: 200));
      channel.applySnapshot([], fromCache: true);
      await tester.pump(const Duration(milliseconds: 600));
      channel.applySnapshot([], fromCache: false);
      await tester.pump(FirestoreRedialer.patience * 2);
      expect(statuses, [RelayHealth.connecting, RelayHealth.ok]);
      await channel.dispose();
    });

    testWidgets('that is still there when the app is opened, it is shown',
        (tester) async {
      final (:redialer, log: _) =
          redialerFor(FakeFirebaseFirestore(), () => false);
      final (:channel, :statuses) = await running(tester, redialer);
      leaveApp(tester);
      await tester.pump(const Duration(seconds: 15));
      channel.applySnapshot([], fromCache: true);
      await tester.pump(const Duration(seconds: 45));
      expect(statuses, isEmpty);
      openApp(tester);
      channel.reconnectNow();
      await tester.pump(const Duration(seconds: 7));
      expect(statuses, [RelayHealth.connecting]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(statuses, [RelayHealth.connecting, RelayHealth.down]);

      // One that was shown before stays, however often the app is opened.
      leaveApp(tester);
      await tester.pump(const Duration(minutes: 1));
      openApp(tester);
      channel.reconnectNow();
      await tester.pump(const Duration(seconds: 1));
      expect(statuses, hasLength(2));
      await channel.dispose();
    });

    testWidgets('the warning leaves once, although a redial makes Firestore '
        'answer from the cache once more', (tester) async {
      var up = false;
      final (:redialer, :log) = redialerFor(FakeFirebaseFirestore(), () => up);
      final (:channel, :statuses) = await running(tester, redialer);
      channel.applySnapshot([], fromCache: true);
      await tester.pump(const Duration(seconds: 30));
      expect(statuses, [RelayHealth.down]);

      up = true;
      await tester.pump(FirestoreRedialer.every);
      expect(log.last, 'redial');
      channel.applySnapshot([], fromCache: false);
      await tester.pump(const Duration(milliseconds: 200));
      channel.applySnapshot([], fromCache: true);
      await tester.pump(const Duration(milliseconds: 400));
      channel.applySnapshot([], fromCache: false);
      await tester.pump(FirestoreRedialer.patience * 2);
      expect(statuses, [RelayHealth.down, RelayHealth.ok]);

      // A real one right after a redial is shown, and the redials that follow
      // do not put it off.
      channel.applySnapshot([], fromCache: true);
      await tester.pump();
      expect(statuses.last, RelayHealth.down);
      await tester.pump(FirestoreRedialer.every);
      channel.applySnapshot([], fromCache: false);
      channel.applySnapshot([], fromCache: true);
      await tester.pump();
      expect(statuses.last, RelayHealth.ok);
      log.clear();
      for (var i = 0; i < FirestoreRedialer.patience.inSeconds; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(log, contains('redial'));
      expect(statuses.last, RelayHealth.down);
      await channel.dispose();
    });
  });
}
