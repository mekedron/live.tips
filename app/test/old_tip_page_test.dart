import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/profile_save.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

const _maya = AuthUser(
    uid: 'uid_maya', kind: AccountKind.google, providers: [AccountKind.google]);

typedef _Docs = QuerySnapshot<Map<String, dynamic>>;

/// The connection to it can be dead without anybody knowing. Then Firestore
/// answers a question for the list that somebody listens to with what that one
/// heard last, also when the server was asked for. Seen with the real one behind
/// a proxy that stopped passing anything on.
class _Db extends FakeFirebaseFirestore {
  bool cut = false;
  final heard = <String, _Docs>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    final list = super.collection(path);
    return path.endsWith('/pendingTips') ? _Waiting(this, path, list) : list;
  }
}

// Implementing the sealed classes is deliberate, like fake_cloud_firestore's own
// fakes.
// ignore: subtype_of_sealed_class
class _Waiting extends _Question
    implements CollectionReference<Map<String, dynamic>> {
  _Waiting(super.db, this.at, CollectionReference<Map<String, dynamic>> super.on);
  final String at;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      (on as CollectionReference<Map<String, dynamic>>).doc(path);

  @override
  Stream<_Docs> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      on.snapshots().where((_) => !db.cut).map((docs) => db.heard[at] = docs);

  @override
  Future<_Docs> get([GetOptions? options]) async =>
      db.cut ? db.heard[at] ?? await super.get(options) : await super.get();

  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _Question(db, on.limit(limit));
}

// ignore: subtype_of_sealed_class
class _Question extends Fake implements Query<Map<String, dynamic>> {
  _Question(this.db, this.on);
  final _Db db;
  final Query<Map<String, dynamic>> on;

  @override
  Future<_Docs> get([GetOptions? options]) =>
      db.cut ? Completer<_Docs>().future : on.get();
}

Tip _tip(int amountMinor) => Tip.relayTip(
      amountMinor: amountMinor,
      currency: 'eur',
      method: TipMethod.revolut,
      name: 'Sam',
      message: null,
      ts: DateTime.now().millisecondsSinceEpoch,
      serial: 0,
      relayId: 'late',
    );

/// Writes can take their time, like on a phone.
class _SlowStore extends LocalStore {
  _SlowStore(super.prefs);
  Completer<void>? answer;

  @override
  Future<void> appendRelayHistory(String accountId, List<Tip> tips) async {
    await answer?.future;
    await super.appendRelayHistory(accountId, tips);
  }
}

/// The server and one device, whose app can be closed and opened.
class _World {
  final db = _Db();
  final pages = {'jar_1'};
  final queues = <String, Object?>{};

  /// The pages that take requests now.
  final takes = <String>{};

  /// Holds back the answer to a call.
  final slow = <String, Completer<void>>{};

  /// What the server refuses to do now.
  final down = <String>{};

  /// Pages that have another secret by now.
  final refuses = <String>{};
  final secure = FakeSecureStore({
    '${SecureStore.kRelaySecretBase}_$kTestAccountId': 'sec_jar_1',
  });
  late final _SlowStore store;
  late ProviderContainer app;

  Future<Map<String, dynamic>> _answer(
      String name, Map<String, dynamic> args) async {
    final jarId = args['jarId'] as String?;
    if (down.contains('$name $jarId')) {
      throw FakeFunctionsException('unavailable');
    }
    await slow['$name $jarId']?.future;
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
    if (refuses.contains(jarId)) {
      throw FakeFunctionsException('permission-denied');
    }
    if (args['secret'] != 'sec_$jarId') {
      throw FakeFunctionsException('unauthenticated');
    }
    if (args['queue'] case final Object queue) queues[jarId!] = queue;
    if (args['open'] case final bool open) {
      open ? takes.add(jarId!) : takes.remove(jarId);
    }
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
    await seededStore();
    store = _SlowStore(await SharedPreferences.getInstance());
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _maya.uid, name: 'Maya', kind: _maya.kind),
    ], activeAccountId: kLocalAccountId));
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
      authServiceProvider.overrideWithValue(FakeAuthService(user: _maya)),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayClientProvider.overrideWithValue(
          RelayClient(
              auth: FakeRelayAuth(),
              invoke: _answer,
              read: (jarId) async => pages.contains(jarId) ? const {} : null)),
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

  AccountDataRepository get repo => app.read(accountDataRepositoryProvider);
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

  testWidgets('a dead connection that nobody knows of: the page stays until '
      'the server itself has shown its tips', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    w.db.cut = true;
    await w.tip('jar_1', 'a', 500);
    await w.newLink(tester);
    await tester.pump(const Duration(minutes: 1));
    await w.settle(tester);
    expect(w.pages, {'jar_1', 'jar_2'});

    await w.set.stop();
    await tester.pump(const Duration(minutes: 1));
    await w.close(tester);
    await w.open(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(w.pages, {'jar_1', 'jar_2'});

    w.db.cut = false;
    await tester.pump(const Duration(minutes: 5));
    await w.settle(tester);
    expect(w.pages, {'jar_2'});
    expect(w.amounts(w.past), [500]);
    await w.close(tester);
  });

  testWidgets('a tip that comes while the set is being saved is in it',
      (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    final id = w.running!.id;
    final stopping = w.set.stop();
    await w.set.addLateTips(w.repo, kTestAccountId, id, [_tip(500)]);
    await stopping;
    expect(w.amounts(w.past), [500]);
    expect(w.store.readActiveSession(kTestAccountId), isNull);
    await w.close(tester);
  });

  group('while the old page is being read', () {
    /// A tip waits on it, the set is over, and the server takes its time.
    Future<(_World, Completer<void>)> reading(WidgetTester tester) async {
      final w = _World();
      await w.start();
      await w.open(tester);
      await w.goLive(tester);
      final answer = w.slow['claimJar jar_1'] = Completer<void>();
      await w.newLink(tester);
      await w.set.stop();
      await w.tip('jar_1', 'a', 500);
      return (w, answer);
    }

    testWidgets('an account is opened: nothing is saved or deleted until the '
        'band is back', (tester) async {
      final (w, answer) = await reading(tester);
      final directory = w.app.read(accountsDirectoryProvider.notifier);
      await directory.setActive(_maya.uid);
      await w.settle(tester);
      answer.complete();
      await w.settle(tester);
      expect(w.pages, contains('jar_1'));
      expect(w.store.readRelayHistory(kTestAccountId), isEmpty);
      expect(w.past.tips, isEmpty);

      await directory.setActive(kLocalAccountId);
      await w.settle(tester);
      expect(w.pages, {'jar_2'});
      expect(w.amounts(w.past), [500]);
      await w.close(tester);
    });

    testWidgets('an account is opened while the tips are being saved: the page '
        'stays until the band is back', (tester) async {
      final (w, answer) = await reading(tester);
      final saving = w.store.answer = Completer<void>();
      answer.complete();
      await w.settle(tester);
      expect(w.amounts(w.past), [500]);
      final directory = w.app.read(accountsDirectoryProvider.notifier);
      await directory.setActive(_maya.uid);
      await w.settle(tester);
      saving.complete();
      await w.settle(tester);
      expect(w.pages, contains('jar_1'));

      await directory.setActive(kLocalAccountId);
      await w.settle(tester);
      expect(w.pages, {'jar_2'});
      expect(w.amounts(w.past), [500]);
      await w.close(tester);
    });

    testWidgets('the band is deleted: no tip is stored for it',
        (tester) async {
      final (w, answer) = await reading(tester);
      // The page cannot be deleted right now.
      w.down.add('deleteJar jar_1');
      await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
      await w.settle(tester);
      answer.complete();
      await w.settle(tester);
      expect(w.store.readRelayHistory(kTestAccountId), isEmpty);
      expect(w.store.accountHasData(kTestAccountId), isFalse);
      await w.close(tester);
    });

    testWidgets('the band moves into an account: the tip goes there, and only '
        'when the move is through', (tester) async {
      final (w, answer) = await reading(tester);
      final directory = w.app.read(accountsDirectoryProvider.notifier);
      await directory.setActive(_maya.uid);
      answer.complete();
      // A minute later the band is there, but still here, too.
      await tester.pump(const Duration(minutes: 1));
      final band = w.db.doc('users/${_maya.uid}/bands/$kTestAccountId');
      final set = band.collection('sessions').doc(w.past.id);
      await set.set({...w.past.toJson(), 'updatedAtMs': 1});
      await band.set({
        'name': 'Maya',
        'createdAtMs': 1,
        'relayJar': w.store.readRelayJar(kTestAccountId)!.toJson(),
      });
      await tester.pump(const Duration(minutes: 5));
      await w.settle(tester);
      expect(w.pages, contains('jar_1'));

      await w.store.saveAccountsRegistry(
          const AccountsRegistry(accounts: [], activeId: ''));
      await w.store.wipeAccount(kTestAccountId);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(minutes: 5));
        await w.settle(tester);
      }
      expect(w.pages, isNot(contains('jar_1')));
      final saved = LiveSession.fromJson((await set.get()).data()!);
      expect(w.amounts(saved), [500]);
      await w.close(tester);
    });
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

  testWidgets('a set that was cut off moves with "Save your profile": a tip '
      'that waits on the old page lands in it, once', (tester) async {
    final w = _World();
    await w.start();
    await w.open(tester);
    await w.goLive(tester);
    await w.tip('jar_1', 'a', 500);
    await w.settle(tester);
    final id = w.running!.id;
    w.down.add('claimJar jar_1');
    await w.newLink(tester);
    await w.close(tester);
    await w.tip('jar_1', 'b', 700);
    await w.open(tester);
    expect(w.pages, {'jar_1', 'jar_2'});

    const save = ProfileSaveRecord(uid: 'uid_maya', step: SaveStep.move);
    await w.store.saveProfileSave(save);
    final moved = await CloudMigrator(
            local: w.store, secure: w.secure, db: w.db)
        .saveProfiles(save,
            ready: () async => true,
            signedIn: () => true,
            open: (_) => w.app
                .read(accountsDirectoryProvider.notifier)
                .setActive(_maya.uid));
    expect(moved, hasLength(1));
    await w.settle(tester);
    expect(w.repo, isA<FirestoreRepository>());
    expect(w.app.read(storedSessionProvider)?.id, id);

    w.down.clear();
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(minutes: 5));
      await w.settle(tester);
    }
    expect(w.pages, {'jar_2'});
    expect(w.amounts(w.app.read(storedSessionProvider)!), [500, 700]);

    await w.set.resumeStored();
    await w.settle(tester);
    expect(w.amounts(w.running!), [500, 700]);
    await w.set.stop();
    await w.settle(tester);
    final past = await w.db
        .collection('users/${_maya.uid}/bands/$kTestAccountId/sessions')
        .get();
    expect(w.amounts(LiveSession.fromJson(past.docs.single.data())),
        [500, 700]);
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

  group('the band is deleted while its page cannot be:', () {
    Future<_World> deleted(WidgetTester tester) async {
      final w = _World();
      await w.start();
      await w.open(tester);
      w.down.add('deleteJar jar_1');
      expect(
          await w.app
              .read(appStateProvider.notifier)
              .removeAccount(kTestAccountId),
          isTrue);
      await w.settle(tester);
      expect(w.store.hasBand(kTestAccountId), isFalse);
      expect(w.store.accountHasData(kTestAccountId), isFalse);
      expect(w.pages, {'jar_1'});
      return w;
    }

    Future<void> expectGone(WidgetTester tester, _World w) async {
      expect(w.pages, isEmpty);
      expect(w.store.readOldTipPages(), isEmpty);
      expect(await w.secure.readRelaySecret('jar_1'), isNull);
      expect(await w.secure.readRelaySecret(kTestAccountId), isNull);
      await w.close(tester);
    }

    testWidgets('it goes when the internet is back', (tester) async {
      final w = await deleted(tester);
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      await expectGone(tester, w);
    });

    testWidgets('it goes after a restart', (tester) async {
      final w = await deleted(tester);
      await w.close(tester);
      await w.open(tester);
      expect(w.pages, {'jar_1'});
      await w.close(tester);
      w.down.clear();
      await w.open(tester);
      await expectGone(tester, w);
    });

    testWidgets('it goes while an account is open', (tester) async {
      final w = await deleted(tester);
      await w.app.read(accountsDirectoryProvider.notifier).setActive(_maya.uid);
      await w.settle(tester);
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      await expectGone(tester, w);
    });

    testWidgets('it stays online when it turns out that an account uses it',
        (tester) async {
      final w = await deleted(tester);
      await w.db.doc('users/${_maya.uid}/bands/acc_there').set(
          {'name': 'Maya', 'createdAtMs': 1, 'relayJar': _page.toJson()});
      await w.app.read(accountsDirectoryProvider.notifier).setActive(_maya.uid);
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      expect(w.pages, {'jar_1'});
      expect(w.store.readOldTipPages(), isEmpty);
      await w.close(tester);
    });

    testWidgets('a page that refuses the secret is not asked again',
        (tester) async {
      final w = _World();
      await w.start();
      await w.open(tester);
      w.refuses.add('jar_1');
      await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
      await w.settle(tester);
      expect(w.store.readOldTipPages(), isEmpty);
      expect(w.secure.values, isEmpty);
      await w.close(tester);
    });

    testWidgets('an old page that waited for its tips goes later, too',
        (tester) async {
      final w = _World();
      await w.start();
      await w.open(tester);
      await w.goLive(tester);
      w.down.addAll(['claimJar jar_1', 'deleteJar jar_1', 'deleteJar jar_2']);
      await w.newLink(tester);
      await w.set.stop();
      await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
      await w.settle(tester);
      expect(w.pages, {'jar_1', 'jar_2'});
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      await expectGone(tester, w);
      expect(w.store.readRelayHistory(kTestAccountId), isEmpty);
    });

    testWidgets('an old page of a band that has moved into an account goes '
        'later', (tester) async {
      final w = _World();
      await w.start();
      await w.open(tester);
      await w.goLive(tester);
      w.down.addAll(['claimJar jar_1', 'deleteJar jar_1']);
      await w.newLink(tester);
      await w.set.stop();
      await w.db.doc('users/${_maya.uid}/bands/$kTestAccountId').set({
        'name': 'Maya',
        'createdAtMs': 1,
        'relayJar': w.store.readRelayJar(kTestAccountId)!.toJson(),
      });
      await w.store.saveAccountsRegistry(
          const AccountsRegistry(accounts: [], activeId: ''));
      await w.store.wipeAccount(kTestAccountId);
      await w.app.read(accountsDirectoryProvider.notifier).setActive(_maya.uid);
      await w.settle(tester);
      expect(w.repo.listBands(), hasLength(1));
      expect(
          await w.app
              .read(appStateProvider.notifier)
              .removeAccount(kTestAccountId),
          isTrue);
      await w.settle(tester);
      expect(w.pages, {'jar_1'});
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      await expectGone(tester, w);
    });

    testWidgets('a page that an account uses is not remembered',
        (tester) async {
      final w = _World();
      await w.start();
      await w.store.noteAccountCopy('uid_other', kTestAccountId,
          tipJar: null, links: const [], page: 'jar_1', confirmed: true);
      await w.open(tester);
      w.down.add('deleteJar jar_1');
      await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
      await w.settle(tester);
      w.down.clear();
      await tester.pump(const Duration(minutes: 5));
      await w.settle(tester);
      expect(w.pages, {'jar_1'});
      expect(w.store.readOldTipPages(), isEmpty);
      await w.close(tester);
    });
  });

  group('the account has the band and its page, too:', () {
    Future<_World> shared(WidgetTester tester) async {
      final w = _World();
      await w.start();
      await w.store.noteAccountCopy('uid_other', kTestAccountId,
          tipJar: null, links: const [], page: 'jar_1', confirmed: true);
      await w.open(tester);
      await w.goLive(tester);
      return w;
    }

    testWidgets('a new page during a set takes the waiting tips, and the old one '
        'stays online', (tester) async {
      final w = await shared(tester);
      w.down.add('claimJar jar_1');
      await w.newLink(tester);
      await w.tip('jar_1', 'a', 500);
      w.down.clear();
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      expect(w.amounts(w.running!), [500]);
      expect(w.pages, {'jar_1', 'jar_2'});
      expect(w.store.readOldTipPages(), isEmpty);
      await w.set.stop();
      await w.close(tester);
    });

    testWidgets('after "Stop" the old page takes no requests either',
        (tester) async {
      final w = await shared(tester);
      expect(w.takes, {'jar_1'});
      await w.newLink(tester);
      expect(w.takes, {'jar_2'});
      await w.set.stop();
      await w.settle(tester);
      expect(w.takes, isEmpty);
      expect(w.pages, {'jar_1', 'jar_2'});
      await w.close(tester);
    });

    testWidgets('the old page cannot be reached at "Stop": it is closed later',
        (tester) async {
      final w = await shared(tester);
      w.down.add('setJarRequests jar_1');
      await w.newLink(tester);
      await w.set.stop();
      await w.settle(tester);
      expect(w.takes, {'jar_1'});
      w.down.clear();
      await tester.pump(const Duration(minutes: 5));
      await w.settle(tester);
      expect(w.takes, isEmpty);
      expect(w.store.readOldTipPages(), isEmpty);
      await w.close(tester);
    });

    testWidgets('a word that opens them is still on its way: they are closed '
        'after it, too', (tester) async {
      final w = await shared(tester);
      w.set.setRequestsOpen(false);
      await w.settle(tester);
      final late = w.slow['setJarRequests jar_1'] = Completer<void>();
      w.set.setRequestsOpen(true);
      await w.settle(tester);
      w.slow.clear();
      await w.newLink(tester);
      expect(w.takes, {'jar_2'});
      late.complete();
      await w.settle(tester);
      expect(w.takes, {'jar_1', 'jar_2'});
      await tester.pump(const Duration(minutes: 1));
      await w.settle(tester);
      expect(w.takes, {'jar_2'});
      await w.set.stop();
      await w.close(tester);
    });

    testWidgets('the same for a set that waits to be resumed', (tester) async {
      final w = await shared(tester);
      await w.close(tester);
      await w.tip('jar_1', 'a', 500);
      await w.open(tester);
      await w.newLink(tester);
      expect(w.app.read(storedSessionProvider)?.totalMinor, 500);
      expect(w.pages, {'jar_1', 'jar_2'});
      await w.close(tester);
    });

    testWidgets('the band is deleted: its old page stays online',
        (tester) async {
      final w = await shared(tester);
      w.down.add('claimJar jar_1');
      await w.newLink(tester);
      await w.set.stop();
      w.takes.add('jar_1');
      await w.app.read(appStateProvider.notifier).removeAccount(kTestAccountId);
      expect(w.pages, {'jar_1'});
      expect(w.takes, isEmpty);
      expect(w.store.readOldTipPages(), isEmpty);
      await w.close(tester);
    });
  });
}
