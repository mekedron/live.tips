import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// The artist's phone and the tablet on stage, each with its own storage, on
/// one account.
const _uid = 'uid_cloud';
const _bandId = 'band_1';

class _Source extends TipSource {
  _Source(this.tips);
  List<Tip> tips;

  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async {
    final fresh = tips;
    tips = const [];
    return fresh;
  }

  @override
  String? get cursor => null;
}

/// The database as one device sees it: the news of the running set can be held
/// back, as after a lost connection, when the settings arrive first. The fake
/// delivers every change to everybody at once.
class _FarDb extends Fake implements FirebaseFirestore {
  _FarDb(this.inner);

  final FakeFirebaseFirestore inner;
  Completer<void>? held;

  @override
  DocumentReference<Map<String, dynamic>> doc(String documentPath) {
    final real = inner.doc(documentPath);
    return documentPath.endsWith('live/current') ? _FarDoc(real, this) : real;
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      inner.collection(path);

  @override
  WriteBatch batch() => inner.batch();

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) =>
      inner.runTransaction(transactionHandler);
}

// Deliberate, like fake_cloud_firestore's own fakes.
// ignore: subtype_of_sealed_class
class _FarDoc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _FarDoc(this.inner, this.db);

  final DocumentReference<Map<String, dynamic>> inner;
  final _FarDb db;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots().asyncMap((snap) async {
        await db.held?.future;
        return snap;
      });

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      inner.set(data, options);

  @override
  Future<void> update(Map<Object, Object?> data) => inner.update(data);
}

Future<void> settle() async {
  for (var i = 0; i < 60; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;

  /// Every size the running set was given, in order.
  late List<int> sizes;

  const start = StageSettings(
    scene: JarScene.concert,
    vessel: JarVessel.jar1,
    railWidth: 400,
  );

  setUp(() async {
    db = FakeFirebaseFirestore();
    await db
        .doc('users/$_uid/bands/$_bandId')
        .set({'name': 'The Sondheims', 'createdAtMs': 1});
    await db
        .doc('users/$_uid/settings/app')
        .set(const AppSettings(stage: start).toJson());
    sizes = [];
    final sub = db.doc('users/$_uid/live/current').snapshots().listen((snap) {
      final size = (snap.data()?['capacityMinor'] as num?)?.toInt();
      if (size != null && (sizes.isEmpty || sizes.last != size)) {
        sizes.add(size);
      }
    });
    addTearDown(sub.cancel);
  });

  /// A device's own storage: SharedPreferences hands out a new cache after
  /// every reset, and the caches do not see each other.
  Future<LocalStore> storage() async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    await store.saveAccountsDirectory(AccountsDirectory(
      accounts: [
        AppAccount.localProfile(),
        const AppAccount(id: _uid, name: 'Casey', kind: AccountKind.google),
        const AppAccount(id: 'uid_b', name: 'Bo', kind: AccountKind.google),
      ],
      activeAccountId: _uid,
    ));
    await store.saveActiveCloudBand(_uid, _bandId);
    return store;
  }

  Future<ProviderContainer> device(String id,
      {LocalStore? store,
      List<Tip> tips = const [],
      _FarDb? far}) async {
    final own = store ?? await storage();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(own),
      secureStoreProvider.overrideWithValue(FakeSecureStore(
          {'${SecureStore.kApiKeyBase}_$_bandId': 'sk_test_key'})),
      firestoreProvider.overrideWithValue(far ?? _FarDb(db)),
      // Every account has its own session, as in the app.
      authServiceProvider.overrideWith((ref) => FakeAuthService(
          user: AuthUser(
              uid: ref.watch(
                  accountsDirectoryProvider.select((d) => d.activeAccountId)),
              kind: AccountKind.google))),
      deviceIdProvider.overrideWithValue(id),
      initialApiKeyProvider.overrideWithValue('sk_test_key'),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => _Source(tips)),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
    ]);
    addTearDown(container.dispose);
    container.listen(appStateProvider, (_, _) {});
    await settle();
    expect(container.read(appStateProvider).accountId, _bandId);
    return container;
  }

  StageSettings stage(ProviderContainer c) =>
      c.read(appStateProvider).settings.stage;
  int size(ProviderContainer c) =>
      c.read(liveSessionProvider)!.session.capacityMinor;

  Future<void> goLive(ProviderContainer c) async {
    await c.read(liveSessionProvider.notifier).start(goalMinor: 50000);
    await settle();
  }

  Future<void> join(ProviderContainer c) async {
    final info = ActiveSessionInfo.fromData(
        (await db.doc('users/$_uid/live/current').get()).data())!;
    await c.read(liveSessionProvider.notifier).join(info);
    await settle();
  }

  /// What the "Stage look" sheet does.
  Future<void> pick(ProviderContainer c,
      StageSettings Function(StageSettings) change) async {
    final before = stage(c);
    await c
        .read(appStateProvider.notifier)
        .updateSettings((s) => s.copyWith(stage: change(s.stage)));
    if (stage(c).vessel != before.vessel) {
      c.read(liveSessionProvider.notifier).fitVessel();
    }
    await settle();
  }

  StageSettings toVessel(StageSettings s, JarVessel v) =>
      s.copyWith(vessel: v, clearCapacityOverride: true);

  test('the whole look follows during a set, the rest of the device stays',
      () async {
    final tablet = await device('tablet');
    final phone = await device('phone');
    await goLive(tablet);
    await join(phone);

    await pick(
        phone,
        (s) => s.copyWith(
              scene: JarScene.fair,
              vessel: JarVessel.pint,
              capacityOverrideMinor: 800,
              drink: StageDrink.stout,
              theme: JarTheme.rosePulse,
              money: StageMoney.gold,
              showNotes: true,
              style: StageStyle.classic,
              quality: StageQuality.low,
              soundEnabled: true,
              tipSoundEnabled: false,
            ));

    final followed = start.copyWith(
      scene: JarScene.fair,
      vessel: JarVessel.pint,
      capacityOverrideMinor: 800,
      drink: StageDrink.stout,
      theme: JarTheme.rosePulse,
      money: StageMoney.gold,
      showNotes: true,
    );
    expect(stage(tablet), followed);
    expect(size(tablet), 800);
    expect(size(phone), 800);

    // A touch on the tablet does not bring the rest in either, and is saved.
    await pick(tablet, (s) => s.copyWith(scene: JarScene.street));
    expect(stage(tablet), followed.copyWith(scene: JarScene.street));
    expect(stage(phone).scene, JarScene.street);
    expect(stage(phone).style, StageStyle.classic);
    expect(
        tablet.read(accountDataRepositoryProvider).readSettings().stage.style,
        StageStyle.classic,
        reason: 'the tablet did not undo what the phone saved');

    // After the set the tablet takes over what had to wait.
    await tablet.read(liveSessionProvider.notifier).stop();
    await settle();
    expect(stage(tablet).style, StageStyle.classic);
    expect(stage(tablet).tipSoundEnabled, isFalse);
  });

  group('a phone that has not joined changes the vessel', () {
    test('and the device in the set corrects the size once', () async {
      final tablet = await device('tablet');
      final phone = await device('phone');
      await goLive(tablet);
      expect(sizes, [25000]);

      await pick(phone, (s) => toVessel(s, JarVessel.hat));
      expect(phone.read(liveSessionProvider), isNull);
      expect(stage(tablet).vessel, JarVessel.hat);
      expect(size(tablet), 10000);
      expect(sizes, [25000, 10000]);
    });

    test('also only its amount, or to the one that fits the goal', () async {
      final tablet = await device('tablet');
      final phone = await device('phone');
      await goLive(tablet);

      await pick(phone, (s) => s.copyWith(capacityOverrideMinor: 7000));
      expect(size(tablet), 7000);
      await pick(phone, (s) => toVessel(s, JarVessel.auto));
      expect(size(tablet), 50000);
      expect(sizes, [25000, 7000, 50000]);
    });

    test('and two devices in the set do not answer each other', () async {
      final tablet = await device('tablet');
      final second = await device('second');
      final phone = await device('phone');
      await goLive(tablet);
      await join(second);

      await pick(phone, (s) => toVessel(s, JarVessel.hat));
      expect(sizes, [25000, 10000]);
      expect([size(tablet), size(second)], [10000, 10000]);

      // A size that comes from another device is taken, never answered.
      await db
          .doc('users/$_uid/live/current')
          .update({'capacityMinor': 12345});
      await settle();
      expect([size(tablet), size(second)], [12345, 12345]);
      expect(sizes, [25000, 10000, 12345]);
    });

    test('while nobody was in the set: whoever joins corrects it', () async {
      final tablet = await device('tablet');
      await goLive(tablet);
      tablet.dispose(); // closed, not stopped
      final phone = await device('phone');
      await pick(phone, (s) => toVessel(s, JarVessel.hat));
      expect(sizes, [25000]);

      await join(phone);
      expect(size(phone), 10000);
      expect(sizes, [25000, 10000]);
    });
  });

  group('a size that an older app may have given', () {
    DocumentReference<Map<String, dynamic>> live() =>
        db.doc('users/$_uid/live/current');

    Future<void> currency(String code) => db
        .doc('users/$_uid/bands/$_bandId')
        .update({'currency': code});

    /// The vessel as an older app saves it: settings and size on their own.
    Future<void> olderVessel(JarVessel v) => db
        .doc('users/$_uid/settings/app')
        .set(AppSettings(stage: toVessel(start, v)).toJson());
    Future<void> olderSize(int minor) => live().update({
          'capacityMinor': minor,
          'capacityUpdatedAtMs': DateTime.now().millisecondsSinceEpoch,
        });

    /// Somebody else in the set leads it now.
    Future<void> anotherLeads() => live().update({
          'leaderDeviceId': 'other',
          'leaderLeaseUntilMs': DateTime.now()
              .add(const Duration(minutes: 5))
              .millisecondsSinceEpoch,
        });

    (int, int) counted(ProviderContainer c) {
      final set = c.read(liveSessionProvider)!.session;
      return (set.totalMinor, set.bankedJars);
    }

    for (final leads in [true, false]) {
      final role = leads ? 'leads' : 'follows';

      test('is no reason to keep it in euro, when the tablet $role', () async {
        await currency('eur');
        await olderVessel(JarVessel.mug);
        final store = await storage();
        final tablet = await device('tablet', store: store);
        await goLive(tablet);
        tablet.dispose();

        final other = await device('other');
        await join(other);
        await pick(other, (s) => toVessel(s, JarVessel.tin));
        other.dispose();
        final phone = await device('phone');
        await pick(phone, (s) => toVessel(s, JarVessel.mug));
        expect(sizes, [10000, 5000], reason: 'nobody in the set to send it');

        if (!leads) await anotherLeads();
        final back = await device('tablet', store: store);
        expect(store.readActiveSession(_bandId)!.capacityMinor, 10000,
            reason: 'the copy on the tablet is older than the set');
        expect(await back.read(liveSessionProvider.notifier).resumeStored(),
            isTrue);
        await settle();
        expect((await live().get()).data()!['leaderDeviceId'],
            leads ? 'tablet' : 'other');
        expect(stage(back).vessel, JarVessel.mug);
        expect(size(back), 10000);
        expect(sizes, [10000, 5000, 10000]);
      });

      test(
          'counts in forint only as it is in the account, when the tablet '
          '$role', () async {
        await currency('huf');
        await olderVessel(JarVessel.mug);
        final store = await storage();
        final tablet = await device('tablet', store: store);
        await goLive(tablet);
        await olderSize(10000); // as if an older app had started the set
        await settle();
        tablet.dispose();
        await store.saveActiveSession(_bandId,
            store.readActiveSession(_bandId)!..capacityMinor = 10000, null);

        await olderVessel(JarVessel.tin);
        await olderSize(5000);
        final phone = await device('phone');
        await pick(phone, (s) => toVessel(s, JarVessel.mug));

        if (!leads) await anotherLeads();
        final back = await device('tablet', store: store);
        expect(store.readActiveSession(_bandId)!.capacityMinor, 10000);
        expect(await back.read(liveSessionProvider.notifier).resumeStored(),
            isTrue);
        await settle();
        expect((await live().get()).data()!['leaderDeviceId'],
            leads ? 'tablet' : 'other');
        expect(size(back), 4000000);
        expect(sizes, [4000000, 10000, 5000, 4000000]);
      });
    }

    for (final vesselFirst in [true, false]) {
      test(
          'comes with another vessel, the ${vesselFirst ? 'vessel' : 'size'} '
          'first: two devices agree', () async {
        await currency('huf');
        await olderVessel(JarVessel.mug);
        final tablet = await device('tablet');
        final second = await device('second');
        await goLive(tablet);
        await join(second);
        final id = tablet.read(liveSessionProvider)!.session.id;
        await db
            .doc('users/$_uid/bands/$_bandId/sessions/$id/tips/relay_1')
            .set(Tip(
              id: 'relay_1',
              amountMinor: 200000,
              currency: 'huf',
              createdAt: DateTime.now(),
              livemode: false,
            ).toJson());
        await settle();
        expect([counted(tablet), counted(second)], [(200000, 0), (200000, 0)]);

        if (vesselFirst) await olderVessel(JarVessel.tin);
        if (vesselFirst) await settle();
        await olderSize(5000);
        if (!vesselFirst) await settle();
        if (!vesselFirst) await olderVessel(JarVessel.tin);
        await settle();

        // The new app answers the vessel once, and never a size.
        final end = vesselFirst ? 5000 : 2000000;
        expect(sizes, [
          4000000,
          if (vesselFirst) 2000000,
          5000,
          if (!vesselFirst) 2000000,
        ]);
        await settle();
        expect(sizes.last, end);
        expect(sizes, hasLength(3));
        for (final c in [tablet, second]) {
          expect(stage(c).vessel, JarVessel.tin);
          expect(size(c), end);
          expect(counted(c), (200000, 40));
        }
      });
    }
  });

  test('settings from the cache do not correct the size at the start',
      () async {
    final tablet = await device('tablet');
    await goLive(tablet);
    await pick(tablet, (s) => toVessel(s, JarVessel.hat));

    // The phone was away and still knows the old vessel.
    final phone = await device('phone');
    final repo =
        phone.read(accountDataRepositoryProvider) as FirestoreRepository;
    repo.applySettingsSnapshot(
        {'app': const AppSettings(stage: start).toJson()},
        fromCache: true);
    await settle();
    expect(stage(phone).vessel, JarVessel.jar1);
    await join(phone);
    expect(size(phone), 10000);
    expect(sizes, [25000, 10000]);
  });

  group('a device that comes back, with the vessel that fits the goal,', () {
    Future<void> autoAndGoal(ProviderContainer phone) async {
      phone.read(liveSessionProvider.notifier).editGoal(80000);
      await settle();
      await pick(phone, (s) => toVessel(s, JarVessel.auto));
      expect(size(phone), 80000);
      expect(sizes.last, 80000);
    }

    test('hears of the vessel before it hears of the goal', () async {
      final far = _FarDb(db);
      final tablet = await device('tablet', far: far);
      final phone = await device('phone');
      await goLive(tablet);
      await join(phone);

      far.held = Completer();
      await autoAndGoal(phone);
      expect(stage(tablet).vessel, JarVessel.auto);
      expect(tablet.read(liveSessionProvider)!.session.goalMinor, 50000,
          reason: 'the tablet still knows the old goal');
      expect(sizes, [25000, 80000]);

      far.held!.complete();
      far.held = null;
      await settle();
      expect([size(tablet), size(phone)], [80000, 80000]);
      expect(sizes, [25000, 80000]);
    });

    test('resumes a set whose goal has changed', () async {
      final store = await storage();
      final tablet = await device('tablet', store: store);
      final phone = await device('phone');
      await goLive(tablet);
      await join(phone);
      tablet.dispose();
      await autoAndGoal(phone);

      final far = _FarDb(db);
      final back = await device('tablet', store: store, far: far);
      far.held = Completer();
      expect(await back.read(liveSessionProvider.notifier).resumeStored(),
          isTrue);
      await settle();
      expect(sizes, [25000, 80000]);
      far.held!.complete();
      far.held = null;
      await settle();
      expect([size(back), size(phone)], [80000, 80000]);
      expect(sizes, [25000, 80000]);
    });

    test('is refused, and leaves the new set alone', () async {
      final store = await storage();
      final tablet = await device('tablet', store: store);
      final phone = await device('phone');
      await goLive(tablet);
      tablet.dispose();
      await join(phone);
      await phone.read(liveSessionProvider.notifier).stop();
      await settle();
      await pick(phone, (s) => toVessel(s, JarVessel.auto));
      // The id of a set is the time of its start.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await phone.read(liveSessionProvider.notifier).start(goalMinor: 80000);
      await settle();
      expect(sizes, [25000, 80000]);

      final back = await device('tablet', store: store);
      final repo =
          back.read(accountDataRepositoryProvider) as FirestoreRepository;
      final server = (await db.doc('users/$_uid/settings/app').get()).data()!;
      repo.applySettingsSnapshot(
          {'app': const AppSettings(stage: start).toJson()},
          fromCache: true);
      await settle();
      final resumed = expectLater(
          back.read(liveSessionProvider.notifier).resumeStored(),
          throwsA(isA<SessionAlreadyActiveException>()));
      expect(back.read(liveSessionProvider), isNotNull);
      repo.applySettingsSnapshot({'app': server}, fromCache: false);
      await resumed;
      await settle();
      expect(stage(back).vessel, JarVessel.auto);
      expect(back.read(liveSessionProvider), isNull);
      expect(size(phone), 80000);
      expect(sizes, [25000, 80000]);
    });

    test('writes nothing to a set that has ended', () async {
      final far = _FarDb(db);
      final tablet = await device('tablet', far: far);
      final phone = await device('phone');
      await goLive(tablet);
      await join(phone);
      far.held = Completer();
      await phone.read(liveSessionProvider.notifier).stop();
      await settle();
      await pick(phone, (s) => toVessel(s, JarVessel.hat));
      expect(stage(tablet).vessel, JarVessel.hat);
      expect(sizes, [25000]);
      far.held!.complete();
      far.held = null;
      await settle();
      expect(tablet.read(liveSessionProvider), isNull);
    });

    test('picks it itself while the goal has changed elsewhere', () async {
      final far = _FarDb(db);
      final tablet = await device('tablet', far: far);
      final phone = await device('phone');
      await goLive(tablet);
      await join(phone);
      far.held = Completer();
      phone.read(liveSessionProvider.notifier).editGoal(80000);
      await settle();
      await pick(tablet, (s) => toVessel(s, JarVessel.auto));
      far.held!.complete();
      far.held = null;
      await settle();
      expect(sizes.last, 80000);
      expect([size(tablet), size(phone)], [80000, 80000]);
    });
  });

  test('during a set nothing but the look is taken over', () async {
    final tablet = await device('tablet');
    await goLive(tablet);
    final before = tablet.read(appStateProvider);

    await db
        .doc('users/$_uid/bands/$_bandId')
        .set({'name': 'Renamed', 'createdAtMs': 1});
    await db.doc('users/$_uid/bands/band_2').set({'name': 'B', 'createdAtMs': 2});
    await db.doc('users/$_uid/settings/app').set(AppSettings(
          themeMode: AppThemeMode.dark,
          localeCode: 'fi',
          stage: start.copyWith(scene: JarScene.street),
        ).toJson());
    await settle();

    final after = tablet.read(appStateProvider);
    expect(after.settings.stage.scene, JarScene.street);
    expect(after.settings.themeMode, before.settings.themeMode);
    expect(after.settings.localeCode, isNull);
    expect(after.accounts, same(before.accounts));
    expect(after.band, same(before.band));
    expect(after.apiKey, before.apiKey);
  });

  test('after a change of account in the middle of a set nothing of the new '
      'one appears', () async {
    await db.doc('users/uid_b/bands/band_b').set({'name': 'B', 'createdAtMs': 1});
    await db.doc('users/uid_b/settings/app').set(const AppSettings(
          stage: StageSettings(scene: JarScene.metro, vessel: JarVessel.bowl),
        ).toJson());
    final tablet = await device('tablet');
    await goLive(tablet);

    await tablet.read(accountsDirectoryProvider.notifier).setActive('uid_b');
    await settle();
    final repo = tablet.read(accountDataRepositoryProvider);
    expect((repo as FirestoreRepository).uid, 'uid_b');
    await db.doc('users/uid_b/settings/app').set(const AppSettings(
          stage: StageSettings(scene: JarScene.cafe, vessel: JarVessel.bowl),
        ).toJson());
    await settle();

    expect(repo.readSettings().stage.scene, JarScene.cafe);
    expect(tablet.read(liveSessionProvider), isNotNull);
    expect(stage(tablet), start);
    expect(size(tablet), 25000);
    expect(sizes, [25000]);
  });

  test('the amount stays when the new vessel is full at once', () async {
    final tablet = await device('tablet', tips: [
      Tip(
        id: 'cs_1',
        amountMinor: 24000,
        currency: 'usd',
        createdAt: DateTime.utc(2026, 7, 12),
        livemode: false,
      ),
    ]);
    final phone = await device('phone');
    await goLive(tablet);
    final session = tablet.read(liveSessionProvider)!.session;
    expect(session.totalMinor, 24000);
    expect(session.bankedJars, 0);

    await pick(phone, (s) => toVessel(s, JarVessel.hat));
    expect(session.totalMinor, 24000);
    expect(session.bankedJars, 2);
    expect(session.currentJarMinor, 4000);

    await pick(phone, (s) => toVessel(s, JarVessel.bowl));
    expect(session.totalMinor, 24000);
  });

  group('the width of the QR panel', () {
    Future<Object?> storedWidth() async =>
        ((await db.doc('users/$_uid/settings/app').get()).data()!['stage']
            as Map)['railWidth'];

    test('starts with the stored one and then belongs to the device',
        () async {
      final tabletStore = await storage();
      final tablet = await device('tablet', store: tabletStore);
      final phone = await device('phone');
      expect(stage(tablet).railWidth, 400);

      await phone.read(appStateProvider.notifier).setRailWidth(300);
      await pick(phone, (s) => s.copyWith(scene: JarScene.pub));
      expect(stage(phone).railWidth, 300);
      expect(stage(tablet).scene, JarScene.pub);
      expect(stage(tablet).railWidth, 400);
      expect(await storedWidth(), 400, reason: 'older apps read it');

      // An older app replaces the whole document, its own width included.
      await db.doc('users/$_uid/settings/app').set(AppSettings(
              stage: start.copyWith(scene: JarScene.cafe, railWidth: 600))
          .toJson());
      await settle();
      expect(stage(tablet).scene, JarScene.cafe);
      expect(stage(tablet).railWidth, 400);
      expect(stage(phone).railWidth, 300);
      await pick(tablet, (s) => s.copyWith(scene: JarScene.metro));
      expect(await storedWidth(), 600);
    });

    test('survives a restart, dragged or not', () async {
      final dragged = await storage();
      final untouched = await storage();
      final a = await device('a', store: dragged);
      final b = await device('b', store: untouched);
      await a.read(appStateProvider.notifier).setRailWidth(520);
      a.dispose();
      b.dispose();
      await db.doc('users/$_uid/settings/app').set(
          AppSettings(stage: start.copyWith(railWidth: 600)).toJson());

      expect(stage(await device('a', store: dragged)).railWidth, 520);
      expect(stage(await device('b', store: untouched)).railWidth, 400);
    });

    test('does not move during a set', () async {
      final tablet = await device('tablet');
      await goLive(tablet);
      await db.doc('users/$_uid/settings/app').set(AppSettings(
              stage: start.copyWith(scene: JarScene.cafe, railWidth: 600))
          .toJson());
      await settle();
      expect(stage(tablet), start.copyWith(scene: JarScene.cafe));
      await pick(tablet, (s) => s.copyWith(drink: StageDrink.stout));
      expect(stage(tablet).railWidth, 400);
    });
  });
}
