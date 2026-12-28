import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/stored_copy.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

const _uid = 'uid_ana';

class _SlotAuthService extends AuthService {
  _SlotAuthService(FirebaseAuth super.auth);

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async =>
      const AuthUser(
          uid: _uid,
          kind: AccountKind.google,
          displayName: 'Ana',
          email: 'ana@example.com');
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

  @override
  Future<void> stop() async => log.add('stop');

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
        auth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
        storedCopy: copy,
      ),
      closeApp: (_) async {},
    );
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(await seededStore()),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      accountSessionsProvider.overrideWithValue(sessions),
      slotAuthServiceFactoryProvider
          .overrideWith((ref) => _SlotAuthService.new),
    ]);
    addTearDown(container.dispose);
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

  test('a deleted or revoked account does not wait', () async {
    final (container, copy) = await signedIn();
    await container.read(leaveAccountProvider)(_uid);
    expect(copy.log, ['stop', 'clear', 'stop']);
    expect(container.read(accountSessionsProvider).isAlive(_uid), isFalse);
  });
}
