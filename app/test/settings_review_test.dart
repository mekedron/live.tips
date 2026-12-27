import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/migrations.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// The mirror moves at once, the server's answer waits for [gate].
class _Slow extends FirestoreRepository {
  _Slow({
    required super.uid,
    required super.db,
    required super.local,
    void Function()? onChanged,
  }) : super(
          resolveSecure: SecureStore.new,
          invoke: (n, a) async => {},
          // Mid-set the screen does not follow the snapshots.
          onChanged: onChanged ?? () {},
        );

  Completer<void>? gate;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final saved = super.saveSettings(settings);
    final waiting = gate;
    await saved;
    if (waiting != null) await waiting.future;
  }
}

/// Lists what goes into a batch, and never delivers it.
class _BatchDb extends FakeFirebaseFirestore {
  final batched = <String>[];

  @override
  WriteBatch batch() => _Batch(batched);
}

class _Batch extends Fake implements WriteBatch {
  _Batch(this._paths);

  final List<String> _paths;

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _paths.add(document.path);

  @override
  Future<void> commit() async {}
}

/// Two accounts: which of them is open.
class _Open extends Notifier<bool> {
  @override
  bool build() => false;

  void second() => state = true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late LocalStore local;

  DocumentReference<Map<String, dynamic>> app([String uid = 'u']) =>
      db.doc('users/$uid/settings/app');
  _Slow make([String uid = 'u']) => _Slow(uid: uid, db: db, local: local);

  AppSettings scene(AppSettings s, JarScene x) =>
      s.copyWith(stage: s.stage.copyWith(scene: x));
  AppSettings vessel(AppSettings s, JarVessel x) => s.copyWith(
      stage: s.stage.copyWith(vessel: x, clearCapacityOverride: true));

  setUp(() async {
    local = await seededStore();
    db = FakeFirebaseFirestore();
    await app().set(const AppSettings(
      stage: StageSettings(scene: JarScene.concert, vessel: JarVessel.jar1),
    ).toJson());
  });

  Future<(ProviderContainer, _Slow)> boot() async {
    final repo = make();
    await pumpEventQueue();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      accountDataRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider);
    return (container, repo);
  }

  StageSettings onScreen(ProviderContainer c) =>
      c.read(appStateProvider).settings.stage;

  group('a change during a set', () {
    test('shows at once, and the last of two quick ones wins', () async {
      final (container, repo) = await boot();
      final notifier = container.read(appStateProvider.notifier);
      repo.gate = Completer(); // offline: nothing is confirmed

      unawaited(notifier.updateSettings((s) => scene(s, JarScene.fair)));
      expect(onScreen(container).scene, JarScene.fair);
      unawaited(notifier.updateSettings((s) => scene(s, JarScene.concert)));
      expect(onScreen(container).scene, JarScene.concert);

      repo.gate!.complete();
      await pumpEventQueue();
      expect(onScreen(container).scene, JarScene.concert);
      expect(repo.readSettings().stage.scene, JarScene.concert);
    });

    test('survives a second one made before it was confirmed', () async {
      final (container, repo) = await boot();
      final notifier = container.read(appStateProvider.notifier);
      repo.gate = Completer();
      unawaited(notifier.updateSettings((s) => scene(s, JarScene.fair)));
      await pumpEventQueue();
      // The vessel list is open while the fair is confirmed.
      repo.gate!.complete();
      repo.gate = null;
      await pumpEventQueue();
      await notifier.updateSettings((s) => vessel(s, JarVessel.hat));

      expect(onScreen(container).vessel, JarVessel.hat);
      expect(onScreen(container).scene, JarScene.fair);
    });

    test('does not undo what another device changed meanwhile', () async {
      final (container, repo) = await boot();
      final notifier = container.read(appStateProvider.notifier);
      await app().set(
          scene(container.read(appStateProvider).settings, JarScene.street)
              .toJson());
      await pumpEventQueue();
      expect(onScreen(container).scene, JarScene.concert,
          reason: 'the screen is old, as it is during a set');

      await notifier.updateSettings((s) => vessel(s, JarVessel.hat));
      expect(repo.readSettings().stage.scene, JarScene.street);
      expect(repo.readSettings().stage.vessel, JarVessel.hat);
      expect(onScreen(container).scene, JarScene.street);
    });
  });

  test('a save confirmed after a change of account stays off the screen',
      () async {
    await app('v').set(
        const AppSettings(stage: StageSettings(scene: JarScene.metro))
            .toJson());
    final first = make()..gate = Completer();
    final second = make('v');
    await pumpEventQueue();
    final open = NotifierProvider<_Open, bool>(_Open.new);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      accountDataRepositoryProvider
          .overrideWith((ref) => ref.watch(open) ? second : first),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(appStateProvider.notifier);
    unawaited(notifier.updateSettings((s) => scene(s, JarScene.fair)));

    container.read(open.notifier).second();
    // What the reload for the new account puts on the screen.
    // ignore: invalid_use_of_protected_member
    notifier.state = container
        .read(appStateProvider)
        .copyWith(settings: second.readSettings());
    first.gate!.complete();
    await pumpEventQueue();
    expect(onScreen(container).scene, JarScene.metro);
  });

  test('both settings documents go into one batch', () async {
    final batchDb = _BatchDb();
    db = batchDb;
    final repo = make();
    await pumpEventQueue();
    await repo.saveSettings(const AppSettings(
        stage: StageSettings(scene: JarScene.fair, vessel: JarVessel.hat)));
    expect(batchDb.batched,
        unorderedEquals(['users/u/settings/app', 'users/u/settings/stageLook']));
    // The batch above never arrives, so anything stored went past it.
    expect((await db.collection('users/u/settings').get()).docs, isEmpty);
  });

  group('a new look picked offline', () {
    // The settings are in the cache, and nothing says whether the account has
    // a look: that is every artist who never picked a new name.
    Future<_Slow> offline() async {
      final cached = (await app().get()).data()!;
      final repo = make();
      await repo.dispose();
      repo.applySettingsSnapshot({'app': cached}, fromCache: true);
      return repo;
    }

    Future<void> pickFairAndHat(_Slow repo) => repo.saveSettings(
        vessel(scene(repo.readSettings(), JarScene.fair), JarVessel.hat));

    test('survives closing the app', () async {
      await pickFairAndHat(await offline());

      // Opened again, still offline.
      final closed = await offline();
      expect(closed.readSettings().stage.scene, JarScene.fair);

      // And once more, online.
      final repo = make();
      await pumpEventQueue();
      expect(repo.readSettings().stage.scene, JarScene.fair);
      expect(repo.readSettings().stage.vessel, JarVessel.hat);
      final look = await db.doc('users/u/settings/stageLook').get();
      expect(look.data(), containsPair('scene', 'fair'));
      expect(look.data(), containsPair('vessel', 'hat'));
      expect(local.readHeldSettings('u'), isNull,
          reason: 'saved, so the copy on the device is gone');
    });

    test('is saved when the server only confirms what the cache showed',
        () async {
      final sdk = _SdkDb(db);
      var redraws = 0;
      final repo =
          _Slow(uid: 'u', db: sdk, local: local, onChanged: () => redraws++);
      await sdk.server.event(fromCache: true); // opened without internet
      await pickFairAndHat(repo);
      await sdk.server.event(fromCache: true); // the stand-ins, echoed
      expect(local.readHeldSettings('u'), isNotNull);
      expect(sdk.batches, 0);

      // Back online. The account has the same documents as the cache.
      await sdk.server.event(fromCache: false);
      final look = await db.doc('users/u/settings/stageLook').get();
      expect(look.data(), containsPair('scene', 'fair'));
      expect(local.readHeldSettings('u'), isNull);
      expect(sdk.batches, 1);

      // Its own save comes back. After that nothing is new any more.
      await sdk.server.event(fromCache: false);
      final before = redraws;
      for (final fromCache in [true, false, true, false]) {
        await sdk.server.event(fromCache: fromCache);
      }
      expect(redraws, before);
      expect(sdk.batches, 1);

      // The other device picks something else, and that stays.
      final other = make();
      await pumpEventQueue();
      await other.saveSettings(scene(other.readSettings(), JarScene.street));
      await sdk.server.event(fromCache: false);
      expect(repo.readSettings().stage.scene, JarScene.street);
      expect(redraws, before + 1);
      expect(sdk.batches, 1);
    });

    test('a confirmation does not take back a save that is on its way',
        () async {
      final sdk = _SdkDb(db);
      final repo = _Slow(uid: 'u', db: sdk, local: local);
      await sdk.server.event(fromCache: true);
      final cached = (await app().get()).data()!;
      repo.applySettingsSnapshot({'app': cached}, fromCache: false);
      await repo.saveSettings(scene(repo.readSettings(), JarScene.metro));
      repo.applySettingsSnapshot({'app': cached}, fromCache: false);
      expect(repo.readSettings().stage.scene, JarScene.metro);
    });

    test('keeps the amount of the vessel', () async {
      final repo = await offline();
      await pickFairAndHat(repo);
      final s = repo.readSettings();
      await repo.saveSettings(
          s.copyWith(stage: s.stage.copyWith(capacityOverrideMinor: 15000)));

      final again = make();
      await pumpEventQueue();
      expect(again.readSettings().stage.vessel, JarVessel.hat);
      expect(again.readSettings().stage.capacityOverrideMinor, 15000);
    });

    test('is forgotten when the artist picks an old one again', () async {
      final repo = await offline();
      await pickFairAndHat(repo);
      expect(local.readHeldSettings('u'), isNotNull);
      await repo.saveSettings(vessel(
          scene(repo.readSettings(), JarScene.concert), JarVessel.jar1));
      expect(local.readHeldSettings('u'), isNull);
    });

    test('carries only the new names: a theme from another device stays',
        () async {
      final repo = await offline();
      await pickFairAndHat(repo);
      final newer = AppSettings.fromJson((await app().get()).data()!);
      await app().set(newer
          .copyWith(
              themeMode: AppThemeMode.dark,
              stage: newer.stage.copyWith(theme: JarTheme.rosePulse))
          .toJson());

      final again = make();
      await pumpEventQueue();
      expect(again.readSettings().themeMode, AppThemeMode.dark);
      expect(again.readSettings().stage.theme, JarTheme.rosePulse);
      expect(again.readSettings().stage.scene, JarScene.fair);
    });

    test('never comes back over a newer pick the server has not confirmed',
        () async {
      await pickFairAndHat(await offline());
      final batchDb = _HangingDb();
      await batchDb
          .doc('users/u/settings/app')
          .set((await app().get()).data()!);
      db = batchDb;
      final repo = make();
      await pumpEventQueue(); // the held look is on its way
      unawaited(repo.saveSettings(scene(repo.readSettings(), JarScene.metro)));
      await pumpEventQueue();

      final held = local.readHeldSettings('u')!;
      expect(held.to.stage.scene, JarScene.metro);
      expect(held.to.stage.vessel, JarVessel.hat);
    });

    test('belongs to its account', () async {
      await pickFairAndHat(await offline());
      final other = make('v');
      await pumpEventQueue();
      expect(other.readSettings().stage.scene, isNot(JarScene.fair));
      expect(local.readHeldSettings('u'), isNotNull);
    });

    test('goes when the account leaves the device', () async {
      final held = (
        from: const AppSettings(),
        to: scene(const AppSettings(), JarScene.fair),
      );
      const old = AppAccount(
          id: 'u',
          name: 'Casey',
          kind: AccountKind.google,
          email: 'casey@example.test');
      await local.saveAccountsDirectory(AccountsDirectory.initial()
          .withAccount(old)
          .withAccount(const AppAccount(
              id: 'v',
              name: 'Casey',
              kind: AccountKind.google,
              email: 'casey@example.test',
              lastUsedAtMs: 9)));
      await local.saveHeldSettings('u', held);
      await local.saveHeldSettings('v', held);
      await healEmailTwinsAtBoot(local,
          isAlive: (_) => false, removeSession: (_) async {});
      expect(local.readHeldSettings('u'), isNull);
      expect(local.readHeldSettings('v'), isNotNull);

      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
      ]);
      addTearDown(container.dispose);
      await container.read(_forget);
      expect(local.readHeldSettings('v'), isNull);
    });
  });
}

final _forget = FutureProvider<void>(
    (ref) => forgetCloudAccountOnDevice(ref, 'v', const [])).future;

/// The server never answers a batch.
class _HangingDb extends FakeFirebaseFirestore {
  @override
  WriteBatch batch() => _HangingBatch();
}

class _HangingBatch extends _Batch {
  _HangingBatch() : super([]);

  @override
  Future<void> commit() => Completer<void>().future;
}

/// The settings listener as the real SDK feeds it, which the fake cannot do:
/// an event that brings no new document reaches only a listener that asked for
/// metadata changes.
class _SdkDb extends Fake implements FirebaseFirestore {
  _SdkDb(this._db);

  final FakeFirebaseFirestore _db;
  late final server = _SdkSettings(_db.collection('users/u/settings'));
  int batches = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      path == 'users' ? _SdkUsers(this) : _db.collection(path);

  @override
  WriteBatch batch() {
    batches++;
    return _db.batch();
  }
}

// ignore: subtype_of_sealed_class
class _SdkUsers extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _SdkUsers(this._sdk);

  final _SdkDb _sdk;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _SdkUser(_sdk, path!);
}

// ignore: subtype_of_sealed_class
class _SdkUser extends Fake implements DocumentReference<Map<String, dynamic>> {
  _SdkUser(this._sdk, this._uid);

  final _SdkDb _sdk;
  final String _uid;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      path == 'settings'
          ? _sdk.server
          : _sdk._db.collection('users/$_uid/$path');
}

// ignore: subtype_of_sealed_class, must_be_immutable
class _SdkSettings extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _SdkSettings(this._inner);

  final CollectionReference<Map<String, dynamic>> _inner;
  final _events = StreamController<QuerySnapshot<Map<String, dynamic>>>();
  bool _metadataToo = false;
  String? _last;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _inner.doc(path);

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    _metadataToo = includeMetadataChanges;
    return _events.stream;
  }

  Future<void> event({required bool fromCache}) async {
    final docs = (await _inner.get()).docs;
    final now = {for (final d in docs) d.id: d.data()}.toString();
    if (_metadataToo || now != _last) {
      _events.add(_SdkSnapshot(docs, _SdkMetadata(fromCache)));
    }
    _last = now;
    await pumpEventQueue();
  }
}

class _SdkSnapshot extends Fake
    implements QuerySnapshot<Map<String, dynamic>> {
  _SdkSnapshot(this.docs, this.metadata);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  final SnapshotMetadata metadata;
}

class _SdkMetadata extends Fake implements SnapshotMetadata {
  _SdkMetadata(this.isFromCache);

  @override
  final bool isFromCache;
}
