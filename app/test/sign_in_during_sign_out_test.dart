import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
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
  bool lockedKeys = false;

  @override
  Future<void> removeAccountKey(String bandId) => lockedKeys
      ? Future.error(StateError('locked'))
      : super.removeAccountKey(bandId);

  @override
  Future<void> wipeAccount(String id) async {
    await onWipe?.pass();
    if (locked) throw StateError('locked');
    await super.wipeAccount(id);
  }
}

class _Store extends LocalStore {
  _Store(super.prefs);

  _Gate? onEndUpload;

  @override
  Future<void> endCloudUpload(String uid) async {
    await onEndUpload?.pass();
    await super.endCloudUpload(uid);
  }
}

/// What this device has of its old session: an open one, one that is over on the
/// server ("Sign out everywhere else"), one that failed to open, or nothing.
enum _Old { open, over, broken, none }

/// A user whose session is over, which only the server knows.
// ignore: must_be_immutable
class _UserOfEnded extends MockUser {
  _UserOfEnded() : super(uid: _uid);

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async => forceRefresh
      ? throw FirebaseAuthException(code: 'user-token-expired')
      : 'old';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Store store;
  late _Keys keys;
  late AccountSessions sessions;
  late Map<String, String> slots;
  late Map<String, _Copy> copies;
  late ProviderContainer container;

  /// The names of the sessions that asked whether the device may stay, and what
  /// the server says to them.
  late List<String?> asked;
  late Future<bool> Function(String? session) answer;

  /// In a browser the sign-in is on another page, and this is the way back.
  var web = false;

  Future<void> start(
      {bool venue = false, _Old old = _Old.open, bool back = false}) async {
    web = back;
    final seeded = await seededStore(
        values: {LocalStore.kDeviceKind: venue ? 'venue' : 'performer'});
    store = _Store(seeded.prefs);
    asked = [];
    // Yes to a new sign-in.
    final asksWithOld = {_Old.open, _Old.over}.contains(old);
    answer = (session) async => !asksWithOld || session != 'acct_slot_0';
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
    if (web) {
      await store.savePendingRedirect(const PendingRedirect(
          appName: 'acct_slot_1',
          provider: 'google',
          link: false,
          origin: RedirectOrigin.settings,
          nonce: 'n1'));
    }
    slots = {if (old != _Old.none) _uid: 'acct_slot_0'};
    copies = {for (var i = 0; i < 3; i++) 'acct_slot_$i': _Copy()};
    sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async => old == _Old.broken && slots[_uid] == name
          ? throw StateError('storage')
          : SessionHandles(
              auth: MockFirebaseAuth(
                  mockUser: old == _Old.over && name == 'acct_slot_0'
                      ? _UserOfEnded()
                      : MockUser(uid: _uid),
                  signedIn: old != _Old.none && name == 'acct_slot_0'),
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
      mayStayProvider.overrideWithValue((uid) {
        final session = sessions.sessionFor(uid)?.appName;
        asked.add(session);
        return answer(session);
      }),
      if (web) ...[
        webRedirectSignInProvider.overrideWithValue(true),
        bridgeResponseProvider.overrideWithValue(
            const BridgeResponse(nonce: 'n1', token: 'token')),
      ],
      deviceIdProvider.overrideWithValue('dev_phone'),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no answer')),
    ]);
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    container.listen(appStateProvider, (_, _) {});
    if (!asksWithOld) return;
    expect(container.read(authControllerProvider).user?.uid, _uid);
    await pumpEventQueue();
    expect([
      for (final band in container.read(accountDataRepositoryProvider).listBands())
        band.id,
    ], ['band_3']);
  }

  Future<Object?> signIn() async {
    final auth = container.read(authControllerProvider.notifier);
    return web
        ? (await auth.consumePendingRedirect())?.user
        : await auth.signInWithCustomToken('token');
  }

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

  for (final back in [false, true]) {
    test('before it ends, but through after it${back ? ', on the way back to '
        'the web app' : ''}: signed out', () async {
      await start(back: back);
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
  }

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

  group('the artist signed this device out from another one', () {
    Future<void> signedOut() =>
        container.read(deletedAccountsProvider).signedOut(_uid);
    bool noticed() => container.read(signedOutHereProvider) != 0;

    /// Signed in with the new session. The keys the device had are gone.
    Future<void> expectNew() async {
      await pumpEventQueue();
      expect(signedIn(), {true});
      expect(slots, {_uid: 'acct_slot_1'});
      expect(container.read(accountsDirectoryProvider).activeAccountId, _uid);
      expect(await keys.readDeviceKey('band_1'), isNull);
      expect(await keys.readDeviceKey('band_2'), isNull);
      expect(store.readStripeKeyBands(_uid), isEmpty);
      expect(noticed(), isFalse);
      expect(asked.last, 'acct_slot_1');
    }

    for (final old in _Old.values) {
      test('nobody signs in, old session ${old.name}: nothing is left',
          () async {
        await start(old: old);
        await store.saveActiveCloudBand(_uid, 'band_3');
        await signedOut();
        final open = old == _Old.open || old == _Old.over;
        if (open) {
          await expectGone();
        } else {
          // Nobody can name a band without a key when the account is not open.
          await pumpEventQueue();
          expect(signedIn(), {false});
          expect(await keys.readDeviceKey('band_1'), isNull);
          expect(await keys.readDeviceKey('band_2'), isNull);
          expect(store.readStripeKeyBands(_uid), isEmpty);
          expect(store.readTipJar('band_3'), isNull);
          expect(store.readActiveCloudBand(_uid), isNull);
          expect(store.readCloudUploadPending(), isNull);
        }
        expect(asked, open ? ['acct_slot_0'] : isEmpty);
        expect(noticed(), isTrue);
      });

      // A sign-in keeps an old session that the server still accepts. Before
      // that one has ended the device goes out with it, and the next sign-in
      // works.
      for (final (way, back, signInFirst) in [
        ('a sign-in at any step', false, false),
        ('the return to the web app at any step', true, false),
        ('the web app hears of it at any step of the return', true, true),
      ]) {
        test(
            '$way, old session ${old.name}: '
            '${old == _Old.open ? 'in or out, and never a session that nobody '
                'sees' : 'the new sign-in stays'}', () async {
          final wrong = <int>[];
          var stayed = 0;
          var noticedInside = 0;
          for (var step = 0; step < 300; step++) {
            await start(old: old, back: back);
            container.listen(signedOutHereProvider, (_, _) {
              if (sessions.isAlive(_uid)) noticedInside++;
            });
            if (signInFirst) {
              final signingIn = signIn();
              for (var i = 0; i < step; i++) {
                await null;
              }
              await signedOut();
              await signingIn;
              await pumpEventQueue();
            } else {
              await signInAfter(step, signedOut);
            }
            final now = signedIn();
            if (now.length > 1 ||
                now.contains(false) && old != _Old.open ||
                container.read(authControllerProvider).busy ||
                await keys.readDeviceKey('band_1') != null) {
              wrong.add(step);
            }
            if (now.contains(true)) stayed++;
          }
          expect(wrong, isEmpty);
          expect(noticedInside, 0);
          if (old != _Old.open) expect(stayed, 300);
          if (!signInFirst) expect(stayed, greaterThan(100));
        });
      }
    }

    for (final (step, hold) in [
      ('the session ends', () => copies['acct_slot_0']!.onStop = _Gate()),
      ('the data goes', () => keys.onWipe = _Gate()),
      ('the upload is ended', () => store.onEndUpload = _Gate()),
    ]) {
      test('a sign-in while $step: it stays, with its data', () async {
        await start();
        final gate = hold();
        final done = signedOut();
        await gate.reached;
        expect(await signIn(), isNotNull);
        await store.saveActiveCloudBand(_uid, 'band_2');
        await store.savePendingTermsAcceptance(_uid,
            version: '1', language: 'en', acceptedAtMs: 1);
        await store.saveCloudUploadPending(_uid, ['acc_new']);
        gate.open();
        await done;
        await expectNew();
        expect(asked, ['acct_slot_0', 'acct_slot_1']);
        expect(store.readActiveCloudBand(_uid), 'band_2');
        expect(store.readPendingTermsAcceptance(_uid), isNotNull);
        // The last step is about to end whatever upload there is.
        expect(store.readCloudUploadPending()?.bandIds,
            step == 'the upload is ended' ? isNull : ['acc_new']);
      });

      test('a sign-in while $step on the tablet of a venue: the account goes',
          () async {
        await start(venue: true);
        await container.read(venueSessionProvider.notifier).start(_uid);
        final gate = hold();
        final done = signedOut();
        await gate.reached;
        await signIn();
        gate.open();
        await done;
        await expectGone();
        expect(container.read(venueSessionProvider), isNull);
      });
    }

    test('a sign-in while the server answers the old session: the answer is '
        'not for the new one', () async {
      await start(old: _Old.over);
      final gate = _Gate();
      answer = (session) async {
        if (session != 'acct_slot_0') return true;
        await gate.pass();
        return false;
      };
      final done = signedOut();
      await gate.reached;
      await signIn();
      gate.open();
      await done;
      await expectNew();
    });

    test('the server says it again while it lets the device in: it is asked '
        'again', () async {
      await start(old: _Old.over);
      await signIn();
      final gate = _Gate();
      var times = 0;
      answer = (_) async {
        if (++times > 1) return false;
        await gate.pass();
        return true;
      };
      final done = signedOut();
      await gate.reached;
      final again = signedOut();
      gate.open();
      await done;
      await again;
      expect(times, 2);
      expect(signedIn(), {false});
      expect(noticed(), isTrue);
    });

    test('a key that cannot be removed: no question, signed out', () async {
      await start(old: _Old.over);
      await signIn();
      keys.lockedKeys = true;
      await signedOut();
      expect(asked, isEmpty);
      expect(signedIn(), {false});
      expect(noticed(), isTrue);
    });
  });
}
