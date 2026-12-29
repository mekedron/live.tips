import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:flutter/widgets.dart';

import 'helpers.dart';

/// TIP-78: without an account, "New tip page link" during a set. Tips wait on
/// the page they came through, and nowhere else.

const _page = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'Maya',
  currency: 'eur',
  revolutUsername: 'maya',
  createdAtMs: 1,
);
const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
  currency: 'eur',
);

/// The server and one device, whose app can be closed and opened.
class _World {
  final db = FakeFirebaseFirestore();
  final pages = {'jar_1'};
  final queues = <String, Object?>{};

  /// What the server refuses to do now.
  final down = <String>{};
  final secure = FakeSecureStore({
    '${SecureStore.kRelaySecretBase}_$kTestAccountId': 'sec_jar_1',
  });
  late final LocalStore store;
  late ProviderContainer app;

  Future<Map<String, dynamic>> _answer(
      String name, Map<String, dynamic> args) async {
    final jarId = args['jarId'] as String?;
    if (down.contains('$name $jarId')) {
      throw FakeFunctionsException('unavailable');
    }
    if (name == 'createJar') {
      final id = 'jar_${pages.length + 1}';
      pages.add(id);
      return {
        'jarId': id,
        'secret': 'sec_$id',
        'tipUrl': 'https://tip.live.tips/t/$id',
      };
    }
    if (!pages.contains(jarId)) throw FakeFunctionsException('not-found');
    if (args['secret'] != 'sec_$jarId') {
      throw FakeFunctionsException('unauthenticated');
    }
    if (args['queue'] case final Object queue) queues[jarId!] = queue;
    if (name == 'deleteJar') {
      pages.remove(jarId);
      final waiting = await db.collection('jars/$jarId/pendingTips').get();
      for (final doc in waiting.docs) {
        await doc.reference.delete();
      }
    }
    return const {};
  }

  Future<void> start() async {
    store = await seededStore();
    await store.saveRelayJar(kTestAccountId, _page);
    await store.saveBandSettings(
        kTestAccountId, const BandSettings(songRequests: _songs));
  }

  Future<void> open(WidgetTester tester) async {
    app = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(secure),
      initialRelaySecretProvider.overrideWithValue(
          await secure.readRelaySecret(kTestAccountId)),
      firestoreProvider.overrideWithValue(db),
      firestoreRedialerFactoryProvider.overrideWithValue((db) =>
          FirestoreRedialer(db: db, probe: () async {}, redial: () async {})),
      relayAuthProvider.overrideWithValue(FakeRelayAuth()),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: _answer)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: app,
      child: RelayKeepalive(key: UniqueKey(), child: const SizedBox()),
    ));
    await settle(tester);
  }

  /// The app is closed: nothing of it goes on.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    app.dispose();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 5));
    }
  }

  LiveSessionController get set => app.read(liveSessionProvider.notifier);
  LiveSession? get running => app.read(liveSessionProvider)?.session;
  LiveSession get past => store.readSessionHistory(kTestAccountId).single;

  Future<void> goLive(WidgetTester tester) async {
    await set.start(goalMinor: 10000);
    await settle(tester);
  }

  Future<void> tip(String page, String id, int amountMinor,
      {String? songId}) async {
    expect(pages, contains(page), reason: 'the fan could not send it');
    await db.doc('jars/$page/pendingTips/$id').set({
      'method': 'revolut',
      'amountMinor': amountMinor,
      'currency': 'eur',
      'tsMs': DateTime.now().millisecondsSinceEpoch,
      'name': 'Sam',
      if (songId != null) ...{'songId': songId, 'songTitle': 'Wonderwall'},
    });
  }

  Future<void> newLink(WidgetTester tester) async {
    await app.read(stripeKeyProvider.notifier).replaceTipPage(
        app.read(accountDataRepositoryProvider),
        kTestAccountId,
        app.read(relayClientProvider));
    await settle(tester);
  }

  List<int> amounts(LiveSession set) =>
      [for (final tip in set.tips) tip.amountMinor];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tips through both pages are in the set, each once, and the '
      'request is on the new page', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    await w.tip('jar_1', 'a', 500);
    await w.settle(tester);
    await w.newLink(tester);
    await w.tip('jar_2', 'b', 700);
    await w.tip('jar_2', 'c', 900, songId: 'sng_1');
    await w.settle(tester);
    expect(w.amounts(w.running!), [500, 700, 900]);
    expect(w.pages, {'jar_2'});
    await tester.pump(const Duration(seconds: 5));
    await w.settle(tester);
    expect((w.queues['jar_2'] as Map)['sng_1'], containsPair('t', 900));

    await w.set.stop();
    expect(w.amounts(w.past), [500, 700, 900]);
    await w.close(tester);
  });

  testWidgets('the old page cannot be read: it stays, the set hears both, and '
      'a tip that was read twice counts once', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    w.down.add('claimJar jar_1');
    await w.newLink(tester);
    expect(w.pages, {'jar_1', 'jar_2'});
    await w.tip('jar_1', 'a', 500);
    await w.tip('jar_2', 'b', 700);
    await w.settle(tester);
    expect(w.amounts(w.running!), [500, 700]);

    // The tips can be read, but the page cannot be deleted yet.
    w.down
      ..clear()
      ..add('deleteJar jar_1');
    await tester.pump(const Duration(minutes: 1));
    await w.settle(tester);
    expect(w.pages, {'jar_1', 'jar_2'});

    w.down.clear();
    await tester.pump(const Duration(minutes: 5));
    await w.settle(tester);
    expect(w.pages, {'jar_2'});
    expect(w.amounts(w.running!), [500, 700]);
    expect(await w.secure.readRelaySecret('jar_1'), isNull);
    await w.set.stop();
    await w.close(tester);
  });

  testWidgets('it can be read only after Stop and a restart: the tip is in the '
      'set it belongs to, and not in the next one', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    w.down.add('claimJar jar_1');
    await w.newLink(tester);
    await w.set.stop();
    await w.tip('jar_1', 'a', 500);
    await w.close(tester);

    await w.open(tester);
    expect(w.pages, {'jar_1', 'jar_2'});
    await w.goLive(tester);
    w.down.clear();
    await tester.pump(const Duration(minutes: 1));
    await w.settle(tester);
    expect(w.pages, {'jar_2'});
    expect(w.amounts(w.past), [500]);
    expect(w.running!.tips, isEmpty);
    expect(w.store.readRelayHistory(kTestAccountId), hasLength(1));
    await w.close(tester);
  });

  testWidgets('a set that was cut off gets the tips that wait on the old page, '
      'and has them when it is resumed', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    await w.close(tester);
    await w.tip('jar_1', 'a', 500);

    await w.open(tester);
    await w.newLink(tester);
    expect(w.pages, {'jar_2'});
    expect(w.app.read(storedSessionProvider)?.totalMinor, 500);
    await w.set.resumeStored();
    await w.tip('jar_2', 'b', 700);
    await w.settle(tester);
    expect(w.amounts(w.running!), [500, 700]);
    await w.set.stop();
    await w.close(tester);
  });

  testWidgets('without a set the old page goes at once', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    w.down.add('claimJar jar_1');
    await w.newLink(tester);
    expect(w.pages, {'jar_2'});
    await w.close(tester);
  });

  testWidgets('the band is deleted: its old page goes, too', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    w.down.add('claimJar jar_1');
    await w.newLink(tester);
    await w.set.stop();
    await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
    expect(w.pages, isEmpty);
    await w.close(tester);
  });
}
