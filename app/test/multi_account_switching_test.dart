import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A slot [AuthService]: "signing in with a provider" signs the slot's mock
/// auth in and reports the scripted user — the shape a real Google/Apple
/// flow leaves a slot in.
class _SlotAuthService extends AuthService {
  _SlotAuthService(this._mock, this.user) : super(_mock);

  final MockFirebaseAuth _mock;
  final AuthUser user;

  Future<AuthUser?> _signIn() async {
    await _mock.signInWithCustomToken('t');
    return user;
  }

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) => _signIn();

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) => _signIn();
}

/// The whole point of per-account apps: two accounts signed in at once, a
/// switch is a directory flip, both sessions stay alive, and the repository
/// stack resolves to the ACTIVE account's own Firestore.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('two accounts, one-tap switch, both sessions alive, repository follows',
      () async {
    final store = await seededStore();
    var slots = <String, String>{};
    // Slot n hosts the nth sign-in of this test: first Ana, then Ben.
    final users = [
      const AuthUser(
          uid: 'uid_ana',
          kind: AccountKind.google,
          displayName: 'Ana',
          email: 'ana@example.com'),
      const AuthUser(
          uid: 'uid_ben',
          kind: AccountKind.apple,
          displayName: 'Ben',
          email: 'ben@example.com'),
    ];
    final auths = <String, MockFirebaseAuth>{};
    final dbs = <String, FakeFirebaseFirestore>{};
    final userByAuth = <FirebaseAuth, AuthUser>{};

    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async {
        final auth = auths.putIfAbsent(name, () {
          final slotIndex = auths.length;
          final mock = MockFirebaseAuth(
              mockUser: MockUser(
                  uid: users[slotIndex].uid,
                  displayName: users[slotIndex].displayName,
                  email: users[slotIndex].email));
          userByAuth[mock] = users[slotIndex];
          return mock;
        });
        final db = dbs.putIfAbsent(name, FakeFirebaseFirestore.new);
        return SessionHandles(auth: auth, firestore: db);
      },
      closeApp: (_) async {},
    );

    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      accountSessionsProvider.overrideWithValue(sessions),
      slotAuthServiceFactoryProvider.overrideWith(
          (ref) => (auth) => _SlotAuthService(
              auth as MockFirebaseAuth, userByAuth[auth]!)),
    ]);
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);

    // Ana signs in — her own app, her own Firestore.
    final ana = await controller.signInWithGoogle();
    expect(ana?.uid, 'uid_ana');
    expect(sessions.isAlive('uid_ana'), isTrue);
    expect(container.read(accountsDirectoryProvider).activeAccountId,
        'uid_ana');
    final dbAna = container.read(firestoreProvider);
    expect(dbAna, same(sessions.sessionFor('uid_ana')!.firestore));

    // Ben signs in — Ana's session is untouched.
    final ben = await controller.signInWithApple();
    expect(ben?.uid, 'uid_ben');
    expect(sessions.isAlive('uid_ana'), isTrue,
        reason: 'adding an account must not disturb the others');
    expect(sessions.isAlive('uid_ben'), isTrue);
    expect(container.read(accountsDirectoryProvider).activeAccountId,
        'uid_ben');
    expect(container.read(firestoreProvider),
        same(sessions.sessionFor('uid_ben')!.firestore));
    final repoBen = container.read(accountDataRepositoryProvider);
    expect(repoBen, isA<FirestoreRepository>());
    expect((repoBen as FirestoreRepository).uid, 'uid_ben');

    // Switching back to Ana is ONE directory flip — no re-auth of any kind.
    await container
        .read(accountsDirectoryProvider.notifier)
        .setActive('uid_ana');
    expect(container.read(firestoreProvider), same(dbAna));
    final repoAna = container.read(accountDataRepositoryProvider);
    expect(repoAna, isA<FirestoreRepository>());
    expect((repoAna as FirestoreRepository).uid, 'uid_ana');
    expect(container.read(authControllerProvider).user?.uid, 'uid_ana');
    expect(sessions.isAlive('uid_ben'), isTrue,
        reason: 'the account switched away from keeps its session');

    // Signing Ana out removes only her slot; Ben remains one tap away.
    await container.read(signOutProvider)();
    expect(sessions.isAlive('uid_ana'), isFalse);
    expect(sessions.isAlive('uid_ben'), isTrue);
    expect(container.read(accountsDirectoryProvider).activeAccountId,
        kLocalAccountId);
    // And it takes Ana OFF this device: the switcher must not keep offering
    // the account — and the email address — she deliberately left (#31).
    expect(container.read(accountsDirectoryProvider).contains('uid_ana'),
        isFalse);
    expect(container.read(accountsDirectoryProvider).contains('uid_ben'),
        isTrue,
        reason: 'signing one account out must not touch the others');
  });

  group('the session of Ana ended by itself', () {
    const ana = AppAccount(
        id: 'uid_ana', name: 'Ana', kind: AccountKind.google);
    late AccountSessions sessions;
    late ProviderContainer container;
    late AccountSession ended;

    setUp(() async {
      // The server: whatever connection, the same data.
      final db = FakeFirebaseFirestore();
      await db.doc('users/uid_ana/bands/band_a').set({
        'name': 'Foxes',
        'createdAtMs': 1,
      });
      var slots = <String, String>{};
      sessions = AccountSessions(
        readSlots: () => slots,
        saveSlots: (next) async => slots = Map.of(next),
        openApp: (_) async => SessionHandles(
            auth: MockFirebaseAuth(mockUser: MockUser(uid: 'uid_ana')),
            firestore: _Connection(db)),
        // Long enough for the app to hear of the new session before the commit
        // is through.
        closeApp: (_) => Future.delayed(const Duration(milliseconds: 20)),
      );
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(await seededStore()),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        accountSessionsProvider.overrideWithValue(sessions),
        slotAuthServiceFactoryProvider.overrideWith((ref) => (auth) =>
            _SlotAuthService(
                auth as MockFirebaseAuth,
                AuthUser(uid: ana.id, kind: ana.kind, displayName: ana.name))),
      ]);
      addTearDown(container.dispose);
      container.listen(authControllerProvider, (_, _) {});
      container.listen(firestoreProvider, (_, _) {});
      await container.read(authControllerProvider.notifier).signInWithGoogle();
      ended = sessions.sessionFor('uid_ana')!;
      await ended.auth.signOut();
      await pumpEventQueue();
      expect(container.read(authControllerProvider).user, isNull);
      expect(container.read(accountsDirectoryProvider).activeAccountId,
          'uid_ana');
    });

    test('the next sign-in works at once', () async {
      final states = <AuthState>[];
      container.listen(authControllerProvider, (_, next) {
        if (next.user != null) {
          expect(container.read(termsSettledProvider), contains('uid_ana'),
              reason: 'or the notice asks somebody who has just accepted');
        }
        states.add(next);
      });
      final user = await container
          .read(authControllerProvider.notifier)
          .signInWithGoogle(termsLanguage: 'en');
      await pumpEventQueue();
      expect(user?.uid, 'uid_ana');
      final session = sessions.sessionFor('uid_ana')!;
      expect(session, isNot(same(ended)));
      expect(session.auth.currentUser?.uid, 'uid_ana');
      expect(container.read(firestoreProvider), same(session.firestore));
      expect(container.read(firebaseAuthProvider), same(session.auth));
      expect(container.read(authControllerProvider).user?.uid, 'uid_ana');
      expect(container.read(authControllerProvider).busy, isFalse);
      expect(states, isNotEmpty);
      final repo =
          container.read(accountDataRepositoryProvider) as FirestoreRepository;
      await pumpEventQueue();
      expect(repo.listBands().map((b) => b.name), ['Foxes']);
    });
  });
}

/// One connection of its own to the same data.
class _Connection extends Fake implements FirebaseFirestore {
  _Connection(this._db);

  final FakeFirebaseFirestore _db;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) => _db.doc(path);
}
