import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/device_registry.dart';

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

  test('a first registration declares itself un-revoked', () async {
    final db = FakeFirebaseFirestore();
    final registry = await _registry(db);

    expect(await registry.registerThisDevice(_uid), isTrue);

    final doc = await db.doc('users/$_uid/devices/$_thisDevice').get();
    expect(doc.data()!['revoked'], isFalse);
    expect(doc.data()!.containsKey('revokedAtMs'), isFalse);
  });
}
