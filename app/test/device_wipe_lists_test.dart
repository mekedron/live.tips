import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// A wiped device leaves the device list of every account that was signed in
/// on it, and the wipe never waits long for that.

const _phone = 'dev_phone';
const _uids = ['uid_1', 'uid_2', 'uid_3', 'uid_4', 'uid_5'];

/// The database of one account on the phone. What [answer] says happens to an
/// update; the reads and the rest go to the server.
class _Phone extends Fake implements FirebaseFirestore {
  _Phone(this.server, this.answer);

  final FakeFirebaseFirestore server;
  final Future<void> Function(Future<void> Function() send) answer;

  /// Changes the server does not have yet.
  int unsent = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, server.collection(path));
}

// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.phone, this.inner);

  final _Phone phone;
  final CollectionReference<Map<String, dynamic>> inner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _Doc(phone, inner.doc(path));
}

// ignore: subtype_of_sealed_class
class _Doc extends Fake implements DocumentReference<Map<String, dynamic>> {
  _Doc(this.phone, this.inner);

  final _Phone phone;
  final DocumentReference<Map<String, dynamic>> inner;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  Future<void> update(Map<Object, Object?> data) {
    phone.unsent++;
    return phone
        .answer(() => inner.update(data))
        .whenComplete(() => phone.unsent--);
  }
}

/// The files of the account's database. It is through with [flush] when the
/// server has every change made until then.
class _Copy extends Fake implements StoredCopy {
  _Copy(this.phone);

  final _Phone phone;

  @override
  bool get hasFiles => true;
  @override
  Future<void> flush() =>
      phone.unsent > 0 ? Completer<void>().future : Future.value();
  @override
  Future<void> stop() async {}
  @override
  Future<void> clear() async {}
  @override
  Future<void>? get underWay => null;
}

/// Without internet a write waits and never ends.
Future<void> _offline(Future<void> Function() send) => Completer<void>().future;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore server;
  late LocalStore store;
  late FakeSecureStore keys;
  late AccountSessions sessions;
  late List<_Phone> phones;

  Future<ProviderContainer> device(
      Future<void> Function(Future<void> Function() send) Function(String uid)
          answer,
      {bool ownId = false}) async {
    server = FakeFirebaseFirestore();
    for (final uid in _uids) {
      await server.doc('users/$uid/devices/$_phone').set({
        'name': 'Phone',
        'platform': 'ios',
        'createdAtMs': 1,
        'lastSeenAtMs': 1,
        'revoked': false,
      });
    }
    store = await seededStore(
        values: {LocalStore.kDeviceKind: 'performer'}, bandName: 'The Foxes');
    keys = FakeSecureStore({'stripe_api_key_$kTestAccountId': 'secret'});
    var slots = {for (final (i, uid) in _uids.indexed) uid: 'acct_slot_$i'};
    final uidOf = {for (final e in slots.entries) e.value: e.key};
    phones = [];
    sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async {
        final phone = _Phone(server, answer(uidOf[name] ?? 'uid_1'));
        phones.add(phone);
        return SessionHandles(
            auth: MockFirebaseAuth(
                mockUser: MockUser(uid: uidOf[name] ?? 'uid_1'),
                signedIn: uidOf.containsKey(name)),
            firestore: phone,
            storedCopy: _Copy(phone));
      },
      closeApp: (_) async {},
    );
    await sessions.restore();
    expect(sessions.liveUids, _uids);
    var directory = AccountsDirectory.initial();
    for (final uid in _uids) {
      directory = directory.withAccount(
          AppAccount(id: uid, name: uid, kind: AccountKind.google));
    }
    await store.saveAccountsDirectory(directory.withActive('uid_1'));
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(keys),
      initialApiKeyProvider.overrideWithValue(null),
      accountSessionsProvider.overrideWithValue(sessions),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      if (!ownId) deviceIdProvider.overrideWithValue(_phone),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  /// The accounts whose list still has the phone, as another device sees them.
  Future<List<String>> listed() async => [
        for (final uid in _uids)
          if ((await DeviceRegistry(db: server, deviceId: 'dev_laptop')
                  .listDevices(uid))
              .isNotEmpty)
            uid,
      ];

  void expectWiped(ProviderContainer container) {
    expect(sessions.liveUids, isEmpty);
    expect(keys.values, isEmpty);
    expect(store.readAccountsRegistry(), isNull);
    expect(store.readDeviceKind(), isNull);
    expect(container.read(accountsDirectoryProvider).accounts, hasLength(1));
    expect(container.read(leavingAccountsProvider), isEmpty);
  }

  Future<void> wipe(ProviderContainer container) =>
      container.read(deviceKindProvider.notifier).wipeDevice();

  test('the device is gone from the list of every account', () async {
    final container = await device((_) => (send) => send());
    expect(await listed(), _uids);
    await wipe(container);
    expect(await listed(), isEmpty);
    expectWiped(container);
  });

  test('one that is refused does not keep the others', () async {
    final container = await device((uid) => (send) => uid == 'uid_2'
        ? Future.error(FirebaseException(
            plugin: 'cloud_firestore', code: 'permission-denied'))
        : send());
    await wipe(container);
    expect(await listed(), ['uid_2']);
    expectWiped(container);
  });

  for (final (what, unsent, seconds) in [
    ('without internet it ends after 3 seconds for all five accounts', 0, 3),
    ('and after 5 with a change that was not sent before', 1, 5),
  ]) {
    test(what, () async {
      final container = await device((_) => _offline);
      phones.first.unsent = unsent;
      fakeAsync((time) {
        var done = false;
        wipe(container).then((_) => done = true);
        time.elapse(Duration(milliseconds: seconds * 1000 - 100));
        expect(done, isFalse);
        expect(sessions.liveUids, _uids);
        time.elapse(const Duration(milliseconds: 200));
        expect(done, isTrue);
      });
      expectWiped(container);
      // The known limit: nobody could tell the server.
      expect(await listed(), _uids);
    });
  }

  test('nothing brings it back during the wipe', () async {
    final container = await device(
        (uid) => uid == 'uid_2' ? _offline : (send) => send());
    final registry = container.read(accountRegistryProvider)('uid_1');
    unawaited(wipe(container));
    await pumpEventQueue();
    expect(await listed(), isNot(contains('uid_1')));
    expect(await registry.register('uid_1'), DeviceEntry.refused);
    expect(await listed(), isNot(contains('uid_1')));
  });

  test('signing in again brings it back once', () async {
    final container = await device((_) => (send) => send());
    await wipe(container);
    await sessions.commit(await sessions.begin(), 'uid_1');
    expect(await container.read(accountRegistryProvider)('uid_1').register('uid_1'),
        DeviceEntry.written);
    expect(await listed(), ['uid_1']);
    final list = await DeviceRegistry(db: server, deviceId: 'dev_laptop')
        .listDevices('uid_1');
    expect(list, hasLength(1));
  });

  test('after the wipe the device has one new id, also after a restart',
      () async {
    const uid = 'uid_1';
    final container = await device((_) => (send) => send(), ownId: true);
    Future<String> signIn(ProviderContainer app) async {
      final id = app.read(deviceIdProvider);
      final registry = DeviceRegistry(
          db: server,
          deviceId: id,
          describe: app.read(describeDeviceProvider));
      expect(await registry.register(uid), DeviceEntry.written);
      return id;
    }

    // Only what this test signs in counts.
    await server.doc('users/$uid/devices/$_phone').delete();
    final before = await signIn(container);
    await wipe(container);
    final after = await signIn(container);
    expect(after, isNot(before));
    // A set that starts now is led by this device.
    await server.doc('users/$uid/live/current').set(
        {'active': true, 'sessionId': 'ses_1', 'leaderDeviceId': after});

    final restarted = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
    ]);
    addTearDown(restarted.dispose);
    final id = await signIn(restarted);
    expect(await whereSetIs(server, uid, 'ses_1', deviceId: id),
        SetInAccount.ledHere);
    final list = await DeviceRegistry(db: server, deviceId: 'dev_laptop')
        .listDevices(uid);
    // The entry from before the wipe is marked by the wipe itself, above.
    expect(list.map((d) => d.id).where((d) => d != before), [after]);
  });
}
