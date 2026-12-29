import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';

import 'helpers.dart';

const _uid = 'uid_ana';
const _other = 'uid_ben';

class _SlotAuthService extends AuthService {
  _SlotAuthService(FirebaseAuth super.auth) : _slot = auth;

  final FirebaseAuth _slot;

  Future<AuthUser?> _signIn(AuthUser user) async {
    await _slot.signInWithCustomToken('t');
    return user;
  }

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) =>
      _signIn(const AuthUser(
          uid: _uid,
          kind: AccountKind.google,
          displayName: 'Ana',
          email: 'ana@example.com'));

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) =>
      _signIn(const AuthUser(
          uid: _other,
          kind: AccountKind.apple,
          displayName: 'Ben',
          email: 'ben@example.com'));
}

class _Copy implements StoredCopy {
  final sent = Completer<void>();
  final log = <String>[];

  @override
  bool get hasFiles => true;

  @override
  Future<void> flush() {
    log.add('flush');
    return sent.future;
  }

  void Function()? onStop;

  @override
  Future<void> stop() async {
    onStop?.call();
    log.add('stop');
  }

  @override
  Future<void>? get underWay => null;

  @override
  Future<void> clear() async => log.add('clear');
}

/// What leaving an account does with the changes the server does not have yet.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, _Copy)> signedIn() async {
    final copy = _Copy();
    var slots = <String, String>{};
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (_) async => SessionHandles(
        auth: MockFirebaseAuth(
            mockUser: MockUser(uid: _uid, providerData: [
          UserInfo.fromJson({
            'providerId': 'google.com',
            'uid': _uid,
            'isAnonymous': false,
            'isEmailVerified': true,
          }),
        ])),
        firestore: FakeFirebaseFirestore(),
        storedCopy: copy,
      ),
      closeApp: (_) async {},
    );
    final container = ProviderContainer(overrides: [
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no internet')),
      localStoreProvider.overrideWithValue(await seededStore()),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      accountSessionsProvider.overrideWithValue(sessions),
      slotAuthServiceFactoryProvider
          .overrideWith((ref) => _SlotAuthService.new),
    ]);
    addTearDown(container.dispose);
    addTearDown(pumpEventQueue);
    await container.read(authControllerProvider.notifier).signInWithGoogle();
    expect(sessions.isAlive(_uid), isTrue);
    return (container, copy);
  }

  test('a sign-out waits for them before it deletes the copy', () async {
    final (container, copy) = await signedIn();
    final done = container.read(signOutProvider)();
    await pumpEventQueue();
    expect(copy.log, ['flush']);

    copy.sent.complete();
    await done;
    expect(copy.log, ['flush', 'stop', 'clear', 'stop']);
    expect(container.read(accountSessionsProvider).isAlive(_uid), isFalse);
  });

  test('fans\' names are gone before Firestore is stopped', () async {
    final (container, copy) = await signedIn();
    final store = container.read(localStoreProvider);
    copy.sent.complete();
    await store.saveStoppedSet(StoppedSet(
      uid: _uid,
      bandId: 'band_1',
      session: LiveSession(
        id: 'ses_1',
        startedAt: DateTime(2026),
        endedAt: DateTime(2026, 1, 2),
        currency: 'usd',
        goalMinor: 1000,
      ),
      led: true,
      serverKeepsCards: true,
    ));
    final seen = <(int, int)>[];
    copy.onStop = () => seen.add((
          store.readStoppedSets().length,
          store.readStoppedSetNotes().length,
        ));
    await container.read(signOutProvider)();
    expect(seen.first, (0, 1));
  });

  test('a deleted or revoked account does not wait', () async {
    final (container, copy) = await signedIn();
    await container.read(leaveAccountProvider)(_uid);
    expect(copy.log, ['stop', 'clear', 'stop']);
    expect(container.read(accountSessionsProvider).isAlive(_uid), isFalse);
  });

  group('another choice while the sign-out waits', () {
    late ProviderContainer container;
    late AccountSessions sessions;
    late Map<String, _Copy> copies;
    late Map<String, FirebaseAuth> auths;
    late Map<String, String> slots;

    /// Ana's app is the open one, and Ben is signed in, too.
    setUp(() async {
      copies = {};
      auths = {};
      slots = {};
      var next = _other;
      sessions = AccountSessions(
        readSlots: () => slots,
        saveSlots: (saved) async => slots = Map.of(saved),
        openApp: (name) async => SessionHandles(
          auth: auths[name] = MockFirebaseAuth(mockUser: MockUser(uid: next)),
          firestore: FakeFirebaseFirestore(),
          storedCopy: copies[name] = _Copy(),
        ),
        closeApp: (_) async {},
      );
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(await seededStore()),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        accountSessionsProvider.overrideWithValue(sessions),
        slotAuthServiceFactoryProvider
            .overrideWith((ref) => _SlotAuthService.new),
      ]);
      addTearDown(container.dispose);
      container.listen(authControllerProvider, (_, _) {});
      container.listen(appStateProvider, (_, _) {});
      final auth = container.read(authControllerProvider.notifier);
      await auth.signInWithApple();
      next = _uid;
      await auth.signInWithGoogle();
      await pumpEventQueue();
    });

    for (final (name, chosen) in [
      ('another account', _other),
      ('no account', kLocalAccountId),
    ]) {
      test('$name stays open, and only the account signed out of ends',
          () async {
        final ana = copies[sessions.appNameFor(_uid)]!;
        final bensApp = sessions.appNameFor(_other)!;
        final done = container.read(signOutProvider)();
        await pumpEventQueue();
        await container
            .read(accountsDirectoryProvider.notifier)
            .setActive(chosen);
        await pumpEventQueue();
        ana.sent.complete();
        await done;
        await pumpEventQueue();

        expect(sessions.isAlive(_uid), isFalse);
        expect(ana.log, contains('clear'));
        expect(sessions.isAlive(_other), isTrue);
        expect(auths[bensApp]!.currentUser, isNotNull);
        expect(copies[bensApp]!.log, isEmpty);
        expect(slots, {_other: bensApp});
        final directory = container.read(accountsDirectoryProvider);
        expect(directory.activeAccountId, chosen);
        expect(directory.contains(_uid), isFalse);
        expect(directory.contains(_other), isTrue);
        expect(container.read(authControllerProvider).user?.uid,
            chosen == _other ? _other : null);
      });
    }

    test('a second tap and a revoke end it once', () async {
      final ana = copies[sessions.appNameFor(_uid)]!;
      final first = container.read(signOutProvider)();
      final second = container.read(signOutProvider)();
      await pumpEventQueue();
      ana.sent.complete();
      final revoke = container.read(leaveAccountProvider)(_uid);
      await Future.wait([first, second, revoke]);
      expect(ana.log.where((l) => l == 'clear'), hasLength(1));
      expect(sessions.isAlive(_other), isTrue);
    });
  });

  test('forgetting an account whose session did not open takes its copy',
      () async {
    final copy = _Copy();
    var slots = {_uid: 'acct_slot_0'};
    var broken = true;
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (saved) async => slots = Map.of(saved),
      openApp: (_) async => broken
          ? throw StateError('for a moment')
          : SessionHandles(auth: MockFirebaseAuth(), storedCopy: copy),
      closeApp: (_) async {},
    );
    await sessions.restore();
    broken = false;
    for (final leave in [forgetAccountProvider, leaveAccountProvider]) {
      slots = {_uid: 'acct_slot_0'};
      copy.log.clear();
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(await seededStore()),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        accountSessionsProvider.overrideWithValue(sessions),
      ]);
      addTearDown(container.dispose);
      await container.read(leave)(_uid);
      expect(copy.log, contains('clear'));
      expect(slots, isEmpty);
    }
  });
}
