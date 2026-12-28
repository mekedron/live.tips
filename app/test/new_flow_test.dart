import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// Who sees the new flow. The way back of a release is "off for everyone", so
/// off has to win over whatever is stored.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uid = 'uid_test';
  const doc = 'users/$uid/settings/flow';

  late List<bool> manifests;

  Future<ProviderContainer> container({
    required NewFlow release,
    bool onDevice = false,
    bool onAccount = false,
    bool signedIn = false,
    DeviceKind? kind,
    FakeFirebaseFirestore? db,
  }) async {
    final store = await seededStore(bandName: 'Foxes');
    if (onDevice) await store.saveNewFlow();
    if (kind != null) await store.saveDeviceKind(kind);
    if (signedIn) {
      await store.saveAccountsDirectory(const AccountsDirectory(
        accounts: [
          AppAccount(id: uid, name: 'Casey', kind: AccountKind.google),
        ],
        activeAccountId: uid,
      ));
    }
    final fake = db ?? FakeFirebaseFirestore();
    if (onAccount) await fake.doc(doc).set({'flow': 'new'});
    manifests = [];
    final c = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      newFlowReleaseProvider.overrideWithValue(release),
      webManifestProvider.overrideWithValue(
          ({required bool newFlow}) => manifests.add(newFlow)),
      authServiceProvider.overrideWithValue(FakeAuthService(
          user: signedIn
              ? const AuthUser(uid: uid, kind: AccountKind.google)
              : null)),
      firestoreProvider.overrideWithValue(fake),
    ]);
    addTearDown(c.dispose);
    c.listen(newFlowUpkeepProvider, (_, _) {});
    c.listen(newFlowProvider, (_, _) {});
    await pumpEventQueue();
    return c;
  }

  test('off for everyone wins over the choice of the device and the account',
      () async {
    final c = await container(
        release: NewFlow.off, onDevice: true, onAccount: true, signedIn: true);
    expect(c.read(newFlowProvider), isFalse);
    expect(manifests, isEmpty);
  });

  test('nobody sees it without the link', () async {
    final db = FakeFirebaseFirestore();
    final c = await container(release: NewFlow.link, signedIn: true, db: db);
    expect(c.read(newFlowProvider), isFalse);
    expect((await db.doc(doc).get()).exists, isFalse);
    expect(manifests, everyElement(isFalse));
  });

  test('the link switches it on for the device, and its Home Screen version',
      () async {
    final c = await container(release: NewFlow.link, onDevice: true);
    expect(c.read(newFlowProvider), isTrue);
    expect(manifests.last, isTrue);
  });

  test('after a sign-in the choice is stored with the account', () async {
    final db = FakeFirebaseFirestore();
    await container(
        release: NewFlow.link, onDevice: true, signedIn: true, db: db);
    expect((await db.doc(doc).get()).data(), {'flow': 'new'});
  });

  test('every other phone of that account has it, without the link', () async {
    final c = await container(
        release: NewFlow.link, onAccount: true, signedIn: true);
    expect(c.read(newFlowProvider), isTrue);
    expect(c.read(localStoreProvider).readNewFlow(), isFalse);
  });

  test('only the link stores the choice, never the default', () async {
    final db = FakeFirebaseFirestore();
    final c =
        await container(release: NewFlow.everyone, signedIn: true, db: db);
    expect(c.read(newFlowProvider), isTrue);
    expect(c.read(localStoreProvider).readNewFlow(), isFalse);
    expect((await db.doc(doc).get()).exists, isFalse);
  });

  test('a shared tablet writes nothing into the account of an artist',
      () async {
    final db = FakeFirebaseFirestore();
    await container(
        release: NewFlow.link,
        onDevice: true,
        signedIn: true,
        kind: DeviceKind.venue,
        db: db);
    expect((await db.doc(doc).get()).exists, isFalse);
  });

  test('a shared tablet ignores the link and the choice of the artist on it',
      () async {
    final c = await container(
        release: NewFlow.link,
        onDevice: true,
        onAccount: true,
        signedIn: true,
        kind: DeviceKind.venue);
    expect(c.read(newFlowProvider), isFalse);

    final link = Uri.parse('https://live.tips/app/?flow=new');
    expect(storesNewFlow(link, DeviceKind.venue), isFalse);
    expect(storesNewFlow(link, DeviceKind.performer), isTrue);
    expect(storesNewFlow(link, null), isTrue);
    expect(storesNewFlow(Uri.parse('https://live.tips/app/'), null), isFalse);
  });

  test('the choice is written once, also when the account loses it again',
      () async {
    final db = FakeFirebaseFirestore();
    await container(
        release: NewFlow.link, onDevice: true, signedIn: true, db: db);
    expect((await db.doc(doc).get()).data(), {'flow': 'new'});
    // What a refused write looks like: it was there, and it is not.
    await db.doc(doc).delete();
    await pumpEventQueue();
    expect((await db.doc(doc).get()).exists, isFalse);
  });

  test('a wipe forgets the choice', () async {
    final c = await container(release: NewFlow.link, onDevice: true);
    await c.read(deviceKindProvider.notifier).wipeDevice();
    expect(c.read(newFlowProvider), isFalse);
    expect(c.read(localStoreProvider).prefs.get(LocalStore.kNewFlow), isNull);
  });

  test('the link', () {
    expect(isNewFlowLink(Uri.parse('https://live.tips/app/?flow=new')), isTrue);
    expect(
        isNewFlowLink(Uri.parse('https://live.tips/app/?lang=fi&flow=new#x')),
        isTrue);
    expect(isNewFlowLink(Uri.parse('https://live.tips/app/')), isFalse);
    expect(isNewFlowLink(Uri.parse('https://live.tips/app/?flow=old')), isFalse);
  });
}
