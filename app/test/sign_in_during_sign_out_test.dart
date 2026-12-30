import 'dart:async';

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
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// The artist signs in to the same account again before a sign-out is through.
/// That ends signed in with the account open, or signed out with no session
/// left, and never with a session that nobody sees.

const _uid = 'uid_casey';

/// A step that waits until the test lets it go on.
class _Gate {
  final _reached = Completer<void>();
  final _open = Completer<void>();

  Future<void> get reached => _reached.future;
  void open() => _open.complete();

  Future<void> pass() {
    if (!_reached.isCompleted) _reached.complete();
    return _open.future;
  }
}

class _Copy implements StoredCopy {
  _Gate? onFlush, onStop, onClear;

  @override
  bool get hasFiles => true;
  @override
  Future<void> flush() async => onFlush?.pass();
  @override
  Future<void> stop() async => onStop?.pass();
  @override
  Future<void> clear() async => onClear?.pass();
  @override
  Future<void>? get underWay => null;
}

class _Keys extends FakeSecureStore {
  _Keys(super.values);

  _Gate? onWipe;
  bool locked = false;

  @override
  Future<void> wipeAccount(String id) async {
    await onWipe?.pass();
    if (locked) throw StateError('locked');
    await super.wipeAccount(id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStore store;
  late _Keys keys;
  late AccountSessions sessions;
  late Map<String, String> slots;
  late Map<String, _Copy> copies;
  late ProviderContainer container;

  Future<void> start({bool venue = false}) async {
    store = await seededStore(
        values: {LocalStore.kDeviceKind: venue ? 'venue' : 'performer'});
    keys = _Keys({});
    for (final band in ['band_1', 'band_2']) {
      await keys.writeDeviceKey(band, 'old');
      await store.noteStripeKeyBand(_uid, band);
    }
    await store.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(const AppAccount(
            id: _uid, name: 'Casey', kind: AccountKind.google))
        .withActive(_uid));
    // A band without a key: only the open account can name it.
    final server = FakeFirebaseFirestore();
    await server
        .doc('users/$_uid/bands/band_3')
        .set({'name': 'The Foxes', 'createdAtMs': 1});
    await store.saveTipJar('band_3', TipJar.demo);
    await store.saveCloudUploadPending(_uid, ['acc_old']);
    slots = {_uid: 'acct_slot_0'};
    copies = {for (var i = 0; i < 3; i++) 'acct_slot_$i': _Copy()};
    sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async => SessionHandles(
          auth: MockFirebaseAuth(
              mockUser: MockUser(uid: _uid), signedIn: name == 'acct_slot_0'),
          firestore: server,
          storedCopy: copies[name]),
      closeApp: (_) async {},
    );
    await sessions.restore();
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(keys),
      initialApiKeyProvider.overrideWithValue(null),
      accountSessionsProvider.overrideWithValue(sessions),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      deviceIdProvider.overrideWithValue('dev_phone'),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no answer')),
    ]);
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    container.listen(appStateProvider, (_, _) {});
    expect(container.read(authControllerProvider).user?.uid, _uid);
    await pumpEventQueue();
    expect([
      for (final band in container.read(accountDataRepositoryProvider).listBands())
        band.id,
    ], ['band_3']);
  }

  Future<Object?> signIn() => container
      .read(authControllerProvider.notifier)
      .signInWithCustomToken('token');

  /// What the new session saves right after the sign-in.
  Future<void> work() async {
    await keys.writeDeviceKey('band_2', 'new');
    await store.saveActiveCloudBand(_uid, 'band_2');
    await store.savePendingTermsAcceptance(_uid,
        version: '1', language: 'en', acceptedAtMs: 1);
    await store.saveCloudUploadPending(_uid, ['acc_new']);
  }

  Future<void> expectOpen() async {
    await pumpEventQueue();
    expect(sessions.isSignedIn(_uid), isTrue);
    expect(slots, {_uid: 'acct_slot_1'});
    expect(container.read(authControllerProvider).user?.uid, _uid);
    expect(container.read(accountsDirectoryProvider).activeAccountId, _uid);
    expect(await keys.readDeviceKey('band_2'), 'new');
    expect(store.readStripeKeyBands(_uid), contains('band_2'));
    expect(store.readActiveCloudBand(_uid), 'band_2');
    expect(store.readPendingTermsAcceptance(_uid), isNotNull);
    expect(store.readCloudUploadPending()?.bandIds, ['acc_new']);
    expect(store.readPendingSecretWipes(), isEmpty);
  }

  Future<void> expectGone() async {
    await pumpEventQueue();
    expect(sessions.isAlive(_uid), isFalse);
    expect(slots, isEmpty);
    expect(container.read(authControllerProvider).user, isNull);
    expect(container.read(accountsDirectoryProvider).contains(_uid), isFalse);
    expect(await keys.readDeviceKey('band_1'), isNull);
    expect(await keys.readDeviceKey('band_2'), isNull);
    expect(store.readStripeKeyBands(_uid), isEmpty);
    expect(store.readTipJar('band_3'), isNull);
    expect(store.readActiveCloudBand(_uid), isNull);
    expect(store.readCloudUploadPending(), isNull);
  }

  test('nobody signs in: nothing is left', () async {
    await start();
    await container.read(signOutProvider)();
    await expectGone();
  });

  for (final (step, hold) in [
    ('the session ends', () => copies['acct_slot_0']!.onStop = _Gate()),
    ('the keys go', () => keys.onWipe = _Gate()),
  ]) {
    test('while $step: signed in, and the new data stays', () async {
      await start();
      final gate = hold();
      final done = container.read(signOutProvider)();
      await gate.reached;
      expect(await signIn(), isNotNull);
      await work();
      gate.open();
      await done;
      await expectOpen();
    });

    test('while $step on the tablet of a venue: the account goes', () async {
      await start(venue: true);
      await container.read(venueSessionProvider.notifier).start(_uid);
      final gate = hold();
      final done = container.read(venueSessionProvider.notifier).endSession();
      await gate.reached;
      expect(await signIn(), isNotNull);
      gate.open();
      await done;
      await expectGone();
      expect(container.read(venueSessionProvider), isNull);
    });
  }

  test('while the keys go, which the keychain refuses: the next start removes '
      'none of the new ones', () async {
    await start();
    final step = keys.onWipe = _Gate();
    keys.locked = true;
    final done = container.read(signOutProvider)();
    await step.reached;
    await signIn();
    await work();
    step.open();
    await done;
    await expectOpen();
  });

  test('before the session ends: signed out', () async {
    await start();
    final step = copies['acct_slot_0']!.onFlush = _Gate();
    final done = container.read(signOutProvider)();
    await step.reached;
    await signIn();
    step.open();
    await done;
    await expectGone();
  });

  test('before it ends, but through after it: signed out', () async {
    await start();
    final step = copies['acct_slot_0']!.onFlush = _Gate();
    final slow = copies['acct_slot_1']!.onClear = _Gate();
    final done = container.read(signOutProvider)();
    await step.reached;
    final signingIn = signIn();
    await slow.reached;
    step.open();
    await done;
    slow.open();
    expect(await signingIn, isNull);
    expect(container.read(authControllerProvider).busy, isFalse);
    await expectGone();
  });

  /// Starts a sign-in after [steps] steps of [act] and waits for both.
  Future<void> signInAfter(int steps, Future<void> Function() act) async {
    final acting = act();
    for (var i = 0; i < steps; i++) {
      await null;
    }
    final signingIn = signIn();
    await acting;
    await signingIn;
    await pumpEventQueue();
  }

  /// Whether the account is signed in here, by everything that says so.
  Set<bool> signedIn() => {
        sessions.isAlive(_uid),
        slots.containsKey(_uid),
        container.read(authControllerProvider).user?.uid == _uid,
        container.read(accountsDirectoryProvider).contains(_uid),
      };

  test('at any step of a wipe: never a session that nobody sees', () async {
    final mixed = <int>[];
    for (var step = 0; step < 300; step++) {
      await start();
      await signInAfter(
          step, container.read(deviceKindProvider.notifier).wipeDevice);
      if (signedIn().length > 1) mixed.add(step);
    }
    expect(mixed, isEmpty);
  });

  test('at any step of the end on the tablet of a venue: never a session that '
      'nobody sees', () async {
    final mixed = <int>[];
    for (var step = 0; step < 300; step++) {
      await start(venue: true);
      await container.read(venueSessionProvider.notifier).start(_uid);
      await signInAfter(
          step, container.read(venueSessionProvider.notifier).endSession);
      if (signedIn().length > 1) mixed.add(step);
    }
    expect(mixed, isEmpty);
  });
}
