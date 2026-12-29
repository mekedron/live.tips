import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/transact.dart';

/// The device list, and what a revocation does to it.
///
/// The tombstone is machinery, not information: `revoked: true` stays in
/// Firestore for the revoked device itself to read and sign out on (deleting
/// it would let a device that was offline at revocation time re-register as
/// trusted), but the artist's list is where they read WHO can see their tips
/// and their keys — and a headstone for every phone they ever revoked makes
/// that answer harder to read, not more honest (#35).

const _uid = 'uid_1';
const _thisDevice = 'dev_self';

Future<DeviceRegistry> _registry(FakeFirebaseFirestore db) async => DeviceRegistry(
      db: db,
      deviceId: _thisDevice,
      describe: () async => const DeviceDescription(
        name: "Casey's iPhone",
        platform: 'ios',
      ),
    );

Future<void> _seedDevice(
  FakeFirebaseFirestore db,
  String id, {
  required bool revoked,
  String name = 'A device',
}) async {
  await db.doc('users/$_uid/devices/$id').set({
    'name': name,
    'platform': 'macos',
    'createdAtMs': 1,
    'lastSeenAtMs': 2,
    'revoked': revoked,
    if (revoked) 'revokedAtMs': 3,
  });
}

void main() {
  group('a missing entry', () {
    late FakeFirebaseFirestore db;
    bool? exists;
    setUp(() => db = FakeFirebaseFirestore());
    DeviceRegistry registry() => DeviceRegistry(
          db: db,
          deviceId: _thisDevice,
          describe: () async =>
              const DeviceDescription(name: 'Phone', platform: 'ios'),
          accountExists: (_) async => exists,
        );
    Future<bool> there() async =>
        (await db.doc('users/$_uid/devices/$_thisDevice').get()).exists;

    test('is not written into an account that was deleted', () async {
      exists = false;
      expect(await registry().registerThisDevice(_uid), isFalse);
      expect(await registry().touch(_uid), isFalse);
      expect(await there(), isFalse);
    });

    test('is written when the account is there, or nobody can say', () async {
      for (final answer in [true, null]) {
        db = FakeFirebaseFirestore();
        exists = answer;
        expect(await registry().touch(_uid), isFalse);
        expect(await there(), isTrue);
        expect(await registry().touch(_uid), isTrue);
      }
    });

    group('with the answers of the real rules', () {
      late _Ruled ruled;
      var described = 0;
      setUp(() {
        ruled = _Ruled(db);
        described = 0;
      });
      DeviceRegistry phone() => DeviceRegistry(
            db: ruled,
            deviceId: _thisDevice,
            describe: () async {
              described++;
              return const DeviceDescription(name: 'Phone', platform: 'ios');
            },
            accountExists: (_) async => exists,
          );

      test('it is written again', () async {
        exists = true;
        expect(await phone().touch(_uid), isFalse);
        expect(await there(), isTrue);
        expect(await phone().touch(_uid), isTrue);
      });

      test('but not into an account that was deleted', () async {
        exists = false;
        expect(await phone().touch(_uid), isFalse);
        expect(described, 1, reason: 'it did try');
        expect(await there(), isFalse);
      });

      test('nor while the account is being deleted', () async {
        exists = true;
        ruled.beingDeleted = true;
        expect(await phone().touch(_uid), isFalse);
        expect(await there(), isFalse);
      });
    });

    test('is reported, and reported again when it is back', () async {
      final seen = <bool>[];
      final sub = registry().watchOwnEntryMissing(_uid).listen(seen.add);
      await pumpEventQueue();
      exists = true;
      await registry().registerThisDevice(_uid);
      await pumpEventQueue();
      expect(seen.first, isTrue);
      expect(seen.last, isFalse);
      await sub.cancel();
    });
  });

  test('the entry says whether live.tips can scan there', () async {
    final db = FakeFirebaseFirestore();
    DeviceRegistry registry(bool canScan) => DeviceRegistry(
          db: db,
          deviceId: _thisDevice,
          canScan: canScan,
          describe: () async =>
              const DeviceDescription(name: 'Safari on iOS', platform: 'web'),
        );
    // Created, then updated by a later version or browser.
    for (final canScan in [true, false, true]) {
      await registry(canScan).registerThisDevice(_uid);
      final own = (await registry(canScan).listDevices(_uid)).single;
      expect(own.canScan, canScan);
    }
    // One that says nothing, whatever it is.
    await _seedDevice(db, 'dev_old', revoked: false);
    await db.doc('users/$_uid/devices/dev_old').update({'platform': 'ios'});
    final old = (await registry(true).listDevices(_uid)).last;
    expect((old.id, old.canScan), ('dev_old', false));
  });

  test('a browser names the device the artist holds', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final (platform, system, name) in [
      ('Linux armv81', TargetPlatform.android, 'Chrome on Android'),
      ('Linux x86_64', TargetPlatform.linux, 'Chrome on Linux'),
      ('MacIntel', TargetPlatform.iOS, 'Chrome on iPad'),
      ('iPad', TargetPlatform.iOS, 'Chrome on iPad'),
      ('iPhone', TargetPlatform.iOS, 'Chrome on iOS'),
      ('MacIntel', TargetPlatform.macOS, 'Chrome on macOS'),
      ('Win32', TargetPlatform.windows, 'Chrome on Windows'),
      // Flutter calls what it does not know Android.
      ('', TargetPlatform.android, 'Chrome'),
    ]) {
      debugDefaultTargetPlatformOverride = system;
      expect(webDeviceName('chrome', platform), name);
    }
  });

  test('a revoked device leaves the list; the live ones stay', () async {
    final db = FakeFirebaseFirestore();
    final registry = await _registry(db);
    await _seedDevice(db, 'dev_live', revoked: false, name: 'MacBook Pro');
    await _seedDevice(db, 'dev_gone', revoked: true, name: 'Sold phone');

    final devices = await registry.watchDevices(_uid).first;

    expect(devices.map((d) => d.id), ['dev_live']);
  });

  test('THIS device stays on the list even revoked — hiding the row the '
      'artist is sitting on would be the lie', () async {
    final db = FakeFirebaseFirestore();
    final registry = await _registry(db);
    await _seedDevice(db, _thisDevice, revoked: true, name: 'This phone');
    await _seedDevice(db, 'dev_gone', revoked: true, name: 'Sold phone');

    final devices = await registry.watchDevices(_uid).first;

    expect(devices.map((d) => d.id), [_thisDevice]);
    expect(devices.single.revoked, isTrue);
    expect(devices.single.isCurrent, isTrue);
  });

  test('registering an existing doc cannot clear its own revocation — which '
      'is why the confirm ceremony has to (#36)', () async {
    // The rules pin `revoked` client-side, and registerThisDevice takes the
    // UPDATE path on a doc that already exists: a device that was revoked and
    // signs back in cannot lift its own flag, and must not be able to.
    final db = FakeFirebaseFirestore();
    final registry = await _registry(db);
    await _seedDevice(db, _thisDevice, revoked: true, name: 'Was revoked');

    expect(await registry.registerThisDevice(_uid), isTrue);

    final doc = await db.doc('users/$_uid/devices/$_thisDevice').get();
    expect(doc.data()!['revoked'], isTrue);
    expect(doc.data()!['name'], "Casey's iPhone", reason: 'the rest refreshes');
  });

  group('an ordinary sign-out', () {
    late FakeFirebaseFirestore db;
    late bool leaving;
    setUp(() {
      db = FakeFirebaseFirestore();
      leaving = false;
    });
    DeviceRegistry phone({Future<bool?> Function(String)? accountExists}) =>
        DeviceRegistry(
          db: db,
          deviceId: _thisDevice,
          describe: () async =>
              const DeviceDescription(name: 'Phone', platform: 'ios'),
          accountExists: accountExists,
          leaving: (_) => leaving,
        );
    Future<List<String>> seenElsewhere() async => [
          for (final device
              in await DeviceRegistry(db: db, deviceId: 'dev_other')
                  .listDevices(_uid))
            device.id,
        ];
    Future<Map<String, dynamic>?> entry() async =>
        (await db.doc('users/$_uid/devices/$_thisDevice').get()).data();

    test('takes the device out of the list, and a sign-in brings it back',
        () async {
      final registry = phone();
      await registry.register(_uid);
      expect(await seenElsewhere(), [_thisDevice]);

      leaving = true;
      await registry.leave(_uid);
      expect(await seenElsewhere(), isEmpty);
      expect((await registry.listDevices(_uid)).single.isCurrent, isTrue);

      // "Last seen" says nothing about being signed in.
      leaving = false;
      expect(await registry.touch(_uid), isTrue);
      expect(await seenElsewhere(), isEmpty);

      expect(await registry.register(_uid), DeviceEntry.written);
      expect(await seenElsewhere(), [_thisDevice]);
      expect(await entry(), isNot(contains('signedOut')));
    });

    test('does not lift the mark of the other device, nor does the sign-in',
        () async {
      await _seedDevice(db, _thisDevice, revoked: true);
      await phone().leave(_uid);
      await phone().register(_uid);
      expect((await entry())!['revoked'], isTrue);
      expect((await entry())!['revokedAtMs'], 3);
      expect(await seenElsewhere(), isEmpty);
    });

    test('nothing registers the device during it', () async {
      await phone().register(_uid);
      leaving = true;
      await phone().leave(_uid);
      expect(await phone().register(_uid), DeviceEntry.refused);
      expect(await seenElsewhere(), isEmpty);
    });

    test('nor creates its entry', () async {
      // It has seen that there is no entry when the sign-out begins.
      final registry = phone(accountExists: (_) async => leaving = true);
      expect(await registry.register(_uid), DeviceEntry.refused);
      expect(await entry(), isNull);
    });

    test('waits for an entry that is being created', () async {
      final slow = _SlowCreation(db);
      final registry = DeviceRegistry(
        db: slow,
        deviceId: _thisDevice,
        describe: () async =>
            const DeviceDescription(name: 'Phone', platform: 'ios'),
        leaving: (_) => leaving,
      );
      final registering = registry.register(_uid);
      await pumpEventQueue();
      expect((await entry())!['revoked'], isFalse, reason: 'on the server');
      // The device hears of it only now, and the first mark came before.
      await db.doc('users/$_uid/devices/$_thisDevice').delete();
      leaving = true;
      final done = registry.leave(_uid);
      await pumpEventQueue();
      await db
          .doc('users/$_uid/devices/$_thisDevice')
          .set({'name': 'Phone', 'platform': 'ios', 'revoked': false});
      slow.answer.complete();
      await registering;
      await done;
      expect(await seenElsewhere(), isEmpty);
    });

    test('that has failed meanwhile does not mark that entry', () async {
      final slow = _SlowCreation(db);
      final registry = DeviceRegistry(
        db: slow,
        deviceId: _thisDevice,
        describe: () async =>
            const DeviceDescription(name: 'Phone', platform: 'ios'),
        leaving: (_) => leaving,
      );
      final registering = registry.register(_uid);
      await pumpEventQueue();
      await db.doc('users/$_uid/devices/$_thisDevice').delete();
      leaving = true;
      final done = registry.leave(_uid);
      await pumpEventQueue();
      await db
          .doc('users/$_uid/devices/$_thisDevice')
          .set({'name': 'Phone', 'platform': 'ios', 'revoked': false});
      leaving = false;
      slow.answer.complete();
      await registering;
      await done;
      expect(await seenElsewhere(), [_thisDevice]);
    });

    test('a sign-in lifts the mark also from an entry it did not know of',
        () async {
      final registry = phone(accountExists: (_) async {
        // It has seen that there is no entry. Now there is one.
        await _seedDevice(db, _thisDevice, revoked: false);
        await db
            .doc('users/$_uid/devices/$_thisDevice')
            .update({'signedOut': true});
        return true;
      });
      expect(await registry.register(_uid), DeviceEntry.written);
      expect(await entry(), isNot(contains('signedOut')));
      expect(await seenElsewhere(), [_thisDevice]);
    });
  });

  group('the mark that this device was signed out', () {
    late StreamController<DocumentSnapshot<Map<String, dynamic>>> server;
    late List<bool?> seen;
    setUp(() {
      server = StreamController();
      seen = [];
      final sub = DeviceRegistry(
              db: _Watched(server.stream), deviceId: _thisDevice)
          .watchOwnRevocation(_uid, _thisDevice)
          .listen(seen.add);
      addTearDown(sub.cancel);
    });

    test('counts only from the server: "Add device" may have lifted it since',
        () async {
      server.add(_Entry(revoked: true, cached: true));
      await pumpEventQueue();
      expect(seen, isNot(contains(true)));
      server.add(_Entry(revoked: false, cached: false));
      await pumpEventQueue();
      expect(seen, isNot(contains(true)));
      server.add(_Entry(revoked: true, cached: true));
      server.add(_Entry(revoked: true, cached: false));
      await pumpEventQueue();
      expect(seen.last, isTrue);
    });

    test('is unknown when the server refuses to show it', () async {
      server.addError(_RuledDevice._refused);
      await pumpEventQueue();
      expect(seen, [null]);
    });

    test('any other error says nothing', () async {
      server.addError(FirebaseException(
          plugin: 'cloud_firestore', code: 'unavailable'));
      await pumpEventQueue();
      expect(seen, isEmpty);
    });
  });

  test('two registrations at once: the late one takes nothing away', () async {
    final db = FakeFirebaseFirestore();
    final entry = db.doc('users/$_uid/devices/$_thisDevice');
    final registry = DeviceRegistry(
      db: db,
      deviceId: _thisDevice,
      describe: () async =>
          const DeviceDescription(name: 'Phone', platform: 'ios'),
      // It has seen that there is no entry. Now another one creates it.
      accountExists: (_) async {
        await entry.set({
          'name': 'Phone',
          'createdAtMs': 1,
          'revoked': true,
          'fcmToken': 'token',
          'pushEnabled': true,
          ...DeviceRegistry.stripeKeyFields(const {'band': 'abcd'}),
        });
        return true;
      },
    );
    expect(await registry.register(_uid), DeviceEntry.written);
    final data = (await entry.get()).data()!;
    expect(data['fcmToken'], 'token');
    expect(data['pushEnabled'], isTrue);
    expect(data['stripeKeyBands'], ['band']);
    expect(data['stripeKeyHints'], {'band': 'abcd'});
    expect(data['createdAtMs'], 1);
    expect(data['revoked'], isTrue);
    expect(data['lastSeenAtMs'], greaterThan(1));
  });

  test('a new entry does not wait for a dead connection', () {
    fakeAsync((async) {
      final registry = DeviceRegistry(
        db: _Silent(),
        deviceId: _thisDevice,
        describe: () async =>
            const DeviceDescription(name: 'Phone', platform: 'ios'),
      );
      DeviceEntry? entry;
      unawaited(registry.register(_uid).then((e) => entry = e));
      async.elapse(kTransactionPatience - const Duration(seconds: 1));
      expect(entry, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(entry, DeviceEntry.refused);
    });
  });

  test('a first registration declares itself un-revoked', () async {
    final db = FakeFirebaseFirestore();
    final registry = await _registry(db);

    expect(await registry.registerThisDevice(_uid), isTrue);

    final doc = await db.doc('users/$_uid/devices/$_thisDevice').get();
    expect(doc.data()!['revoked'], isFalse);
    expect(doc.data()!.containsKey('revokedAtMs'), isFalse);
  });
}

/// The connection dies after the first look: no transaction gets an answer.
class _Silent extends Fake implements FirebaseFirestore {
  final _inner = FakeFirebaseFirestore();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _inner.collection(path);

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      Completer<T>().future;
}

/// The database as firestore.rules leaves it to a signed-in device: an update
/// of a missing document is refused, and every write while the account is being
/// deleted.
class _Ruled extends Fake implements FirebaseFirestore {
  _Ruled(this.db);

  final FakeFirebaseFirestore db;
  bool beingDeleted = false;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _RuledDevices(this, db.collection(path));

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) async =>
      beingDeleted
          ? throw _RuledDevice._refused
          : await db.runTransaction(handler);
}

// ignore: subtype_of_sealed_class
class _RuledDevices extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _RuledDevices(this.rules, this.devices);

  final _Ruled rules;
  final CollectionReference<Map<String, dynamic>> devices;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _RuledDevice(rules, devices.doc(path));
}

// ignore: subtype_of_sealed_class
class _RuledDevice extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _RuledDevice(this.rules, this.device);

  final _Ruled rules;
  final DocumentReference<Map<String, dynamic>> device;

  static final _refused = FirebaseException(
      plugin: 'cloud_firestore', code: 'permission-denied');

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      device.get();

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      rules.beingDeleted ? throw _refused : await device.set(data);

  @override
  Future<void> update(Map<Object, Object?> data) async =>
      rules.beingDeleted || !(await device.get()).exists
          ? throw _refused
          : await device.update(data);
}

/// The answer to a transaction comes with [answer].
class _SlowCreation extends Fake implements FirebaseFirestore {
  _SlowCreation(this.db);

  final FakeFirebaseFirestore db;
  final answer = Completer<void>();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      db.collection(path);

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) async {
    final result = await db.runTransaction(handler);
    await answer.future;
    return result;
  }
}

/// A database whose documents all report what a test says.
class _Watched extends Fake implements FirebaseFirestore {
  _Watched(this.snapshots);

  final Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _WatchedDoc(snapshots);
}

// ignore: subtype_of_sealed_class
class _WatchedDoc extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _WatchedDoc(this.all);

  final Stream<DocumentSnapshot<Map<String, dynamic>>> all;

  /// Like the real one: without [includeMetadataChanges] nobody hears that the
  /// server agrees with the cache.
  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      includeMetadataChanges
          ? all
          : all.distinct((a, b) => a.data()?['revoked'] == b.data()?['revoked']);
}

// ignore: subtype_of_sealed_class
class _Entry extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Entry({required this.revoked, required this.cached});

  final bool revoked;
  final bool cached;

  @override
  Map<String, dynamic>? data() => {'revoked': revoked};

  @override
  SnapshotMetadata get metadata => _Metadata(cached);
}

class _Metadata extends Fake implements SnapshotMetadata {
  _Metadata(this.isFromCache);

  @override
  final bool isFromCache;
}
