import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/firestore_tip_channel.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A set without an account while the server refuses the device for a moment.

const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'Foxy Live',
  currency: 'eur',
  revolutUsername: 'foxy',
  createdAtMs: 1,
);

class _NoCards extends TipSource {
  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}
  @override
  Future<List<Tip>> pollNew() async => const [];
  @override
  String? get cursor => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late LocalStore store;

  /// What the server says to a claim, or null when it takes it.
  (String, String)? refusal;

  setUp(() async {
    db = FakeFirebaseFirestore();
    refusal = null;
    store = await seededStore(accountValues: {
      LocalStore.kRelayJarBase: jsonEncode(_jar.toJson()),
    });
  });

  ProviderContainer openApp() {
    final backend = FakeCallables({
      'claimJar': (_) {
        if (refusal case (final code, final message)) {
          throw FakeFunctionsException(code, message);
        }
        return const {};
      },
    });
    final auth = FakeRelayAuth();
    final client = fakeRelayClient(backend, auth: auth);
    return ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      initialRelaySecretProvider.overrideWithValue('sec_1'),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => _NoCards()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) =>
              FirestoreTipChannel(
                db: db,
                auth: auth,
                client: client,
                jarId: jar!.jarId,
                secret: secret!,
                backoff: (_) => const Duration(milliseconds: 1),
              )),
      jarRequestsPublisherFactoryProvider.overrideWithValue(
          ({required serverComputesTotals}) => JarRequestsPublisher(
              client: client,
              jar: _jar,
              secret: 'sec_1',
              serverComputesTotals: serverComputesTotals)),
    ]);
  }

  Future<void> fanTips(String id) =>
      db.collection('jars/jar_1/pendingTips').doc(id).set({
        'method': 'revolut',
        'amountMinor': 500,
        'currency': 'eur',
        'name': 'Sam',
        'message': '',
        'tsMs': DateTime.now().millisecondsSinceEpoch,
      });

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await pumpEventQueue();
    }
  }

  test('tips sent meanwhile come into the running set once', () async {
    final app = openApp();
    addTearDown(app.dispose);
    refusal = passingRefusals.first;
    await app.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await fanTips('one');
    await fanTips('two');
    await settle();
    expect(app.read(liveSessionProvider)!.relay, RelayHealth.down);
    expect(app.read(liveSessionProvider)!.session.count, 0);

    refusal = null;
    await settle();
    expect(app.read(liveSessionProvider)!.relay, RelayHealth.ok);
    expect(app.read(liveSessionProvider)!.session.totalMinor, 1000);

    await app.read(liveSessionProvider.notifier).stop();
    expect(store.readSessionHistory(kTestAccountId).single.count, 2);
    expect(store.readRelayHistory(kTestAccountId), hasLength(2));
  });

  for (final reload in [true, false]) {
    test('or once when the set is opened again '
        '${reload ? 'after a reload' : 'as a new set'}', () async {
      var app = openApp();
      refusal = passingRefusals.first;
      await app.read(liveSessionProvider.notifier).start(goalMinor: 10000);
      await fanTips('one');
      await fanTips('two');
      await settle();
      if (!reload) await app.read(liveSessionProvider.notifier).stop();
      app.dispose();

      refusal = null;
      app = openApp();
      addTearDown(() => app.dispose());
      final controller = app.read(liveSessionProvider.notifier);
      reload
          ? expect(await controller.resumeStored(), isTrue)
          : await controller.start(goalMinor: 10000);
      await settle();
      expect(app.read(liveSessionProvider)!.session.totalMinor, 1000);
      expect((await db.collection('jars/jar_1/pendingTips').get()).docs,
          isEmpty);

      await controller.stop();
      expect([
        for (final set in store.readSessionHistory(kTestAccountId)) set.count,
      ], reload ? [2] : [0, 2]);
      expect(store.readRelayHistory(kTestAccountId), hasLength(2));
    });
  }

  for (final (code, message) in [
    ('unauthenticated', 'unauthorized'),
    ('not-found', 'not found'),
  ]) {
    test('$code "$message" still says that the page is lost', () async {
      final app = openApp();
      addTearDown(app.dispose);
      refusal = (code, message);
      await app.read(liveSessionProvider.notifier).start(goalMinor: 10000);
      await settle();
      expect(app.read(liveSessionProvider)!.relay, RelayHealth.unauthorized);
      refusal = null;
      await settle();
      expect(app.read(liveSessionProvider)!.relay, RelayHealth.unauthorized);
    });
  }
}
