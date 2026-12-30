import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/sign_in_method.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';

import 'helpers.dart';

/// The answer waits until the test gives it.
class _SlowServer extends LinkCodeService {
  _SlowServer(this.endSession);

  /// The switch ends the session of the device that taps, too.
  final Future<void> Function() endSession;
  final _answer = Completer<RevokedSessions>();
  int calls = 0;

  @override
  Future<RevokedSessions> revokeAllOtherDevices(String currentDeviceId,
      {List<SignInMethod> keep = const [],
      List<SignInMethod> remove = const []}) {
    calls++;
    return _answer.future;
  }

  Future<void> answer({bool unfinished = false}) async {
    await endSession();
    _answer.complete(RevokedSessions(
        revokedCount: 1, token: 'new-session', unfinished: unfinished));
  }

  void refuse() =>
      _answer.completeError(const LinkCodeError(LinkCodeErrorKind.unknown));
}

/// Redeems tokens on its own account's instance, like the real one.
class _Service extends AuthService {
  _Service(this._auth, this._world) : super(_auth);

  final FirebaseAuth? _auth;
  final _World _world;

  @override
  Future<AuthUser?> signInWithCustomToken(String token) async {
    _world.redeemed.add(_auth!);
    if (_world.offline) throw StateError('offline');
    if (!_world.guest) return super.signInWithCustomToken(token);
    // The mock takes a guest only through this door.
    return toAuthUser((await _auth.signInAnonymously()).user!);
  }
}

/// A device with the accounts Ana, who is open, and Ben, each signed in on its
/// own instance.
class _World {
  _World({this.guest = false});

  final bool guest;
  final redeemed = <FirebaseAuth>[];
  bool offline = false;
  late final ana = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(
          uid: 'ana',
          displayName: 'Ana',
          isAnonymous: guest,
          providerData: const []));
  final ben = MockFirebaseAuth(
      signedIn: true, mockUser: MockUser(uid: 'ben', displayName: 'Ben'));
  late final server = _SlowServer(ana.signOut);
  late final ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final auths = {'slot_ana': ana, 'slot_ben': ben};
    final sessions = AccountSessions(
      readSlots: () => {'ana': 'slot_ana', 'ben': 'slot_ben'},
      saveSlots: (_) async {},
      openApp: (name) async => SessionHandles(
          auth: auths[name]!, firestore: FakeFirebaseFirestore()),
      closeApp: (_) async {},
    );
    await tester.runAsync(sessions.restore);
    final store = await seededStore();
    await store.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(AppAccount(
            id: 'ana',
            name: 'Ana',
            kind: guest ? AccountKind.anonymous : AccountKind.google))
        .withAccount(const AppAccount(
            id: 'ben', name: 'Ben', kind: AccountKind.google))
        .withActive('ana'));
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      accountSessionsProvider.overrideWithValue(sessions),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      authServiceProvider.overrideWith(
          (ref) => _Service(ref.watch(firebaseAuthProvider), this)),
      accountLinkCodesProvider.overrideWithValue((_) => server),
      devicesProvider.overrideWith((ref) => Stream.value(const [])),
      deviceRegistryProvider
          .overrideWithValue(DeviceRegistry(db: null, deviceId: 'dev_a')),
      ownDeviceRevokedProvider.overrideWith((ref) => Stream.value(false)),
      ownEntryMissingProvider.overrideWith((ref) => Stream.value(false)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: DeviceSessionGuard(
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                    RootBoundRoute<void>(
                        builder: (_) => const SecurityScreen())),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(tester);
    expect(_open, 'ana');
    await tester.tap(find.text('open'));
    await settle(tester);
    await askToSignOutOthers(tester, () => settle(tester));
    await tester.tap(find.text('Sign out others'));
    await settle(tester);
    expect(server.calls, 1);
    expect(redeemed, isEmpty);
  }

  String get _open => container.read(accountsDirectoryProvider).activeAccountId;

  Future<void> openAccount(WidgetTester tester, String id) async {
    await tester.runAsync(() =>
        container.read(accountsDirectoryProvider.notifier).setActive(id));
    await settle(tester);
  }

  Future<void> answer(WidgetTester tester, {bool unfinished = false}) async {
    await tester.runAsync(() => server.answer(unfinished: unfinished));
    await settle(tester);
  }

  /// Not pumpAndSettle: the page spins while it waits.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 20));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  void expectNewSession() {
    expect(redeemed, [same(ana)]);
    expect(ana.currentUser?.uid, 'ana');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final page = find.byType(SecurityScreen);
  final unfinished = find.textContaining('Not every device was reached. You');

  for (final guest in [false, true]) {
    final who = guest ? 'a guest' : 'an artist';

    testWidgets('$who leaves the page during the wait and stays signed in',
        (tester) async {
      final w = _World(guest: guest);
      await w.start(tester);
      await tester.pageBack();
      await w.settle(tester);
      expect(page, findsNothing);
      await w.answer(tester);
      w.expectNewSession();
      expect(w.container.read(authControllerProvider).user?.uid, 'ana');
      expect(find.text('Signed out 1 other device(s).'), findsOneWidget);
    });

    testWidgets(
        '$who opens another account during the wait: the new session goes to '
        'the one that tapped, and the other stays open', (tester) async {
      final w = _World(guest: guest);
      await w.start(tester);
      await w.openAccount(tester, 'ben');
      expect(page, findsNothing);
      await w.answer(tester, unfinished: true);
      w.expectNewSession();
      expect(w._open, 'ben');
      expect(w.container.read(authControllerProvider).user?.uid, 'ben');
      expect(w.ben.currentUser?.uid, 'ben');
      // "Again" would sign out Ben's devices.
      expect(unfinished, findsNothing);

      // Back from another page, which closes with Ben's account.
      await tester.tap(find.text('open'));
      await w.settle(tester);
      await w.openAccount(tester, 'ana');
      expect(page, findsNothing);
      expect(w.container.read(authControllerProvider).user?.uid, 'ana');
      expect(unfinished, findsOneWidget);
      await tester.tap(find.text('OK'));
      await w.settle(tester);
      expect(unfinished, findsNothing);
    });
  }

  testWidgets('an unfinished sign-out is told above another page',
      (tester) async {
    final w = _World();
    await w.start(tester);
    await tester.pageBack();
    await w.settle(tester);
    await w.answer(tester, unfinished: true);
    w.expectNewSession();
    expect(unfinished, findsOneWidget);
  });

  testWidgets('a refused sign-out is told above another page', (tester) async {
    final w = _World();
    await w.start(tester);
    await tester.pageBack();
    await w.settle(tester);
    w.server.refuse();
    await w.settle(tester);
    expect(find.text("Couldn't sign the other devices out."), findsOneWidget);
    expect(w.redeemed, isEmpty);
  });

  testWidgets(
      'a failed sign-in never says that the others were signed out when they '
      'were not all, and can be tried again after the page is gone',
      (tester) async {
    final w = _World(guest: true)..offline = true;
    await w.start(tester);
    await w.answer(tester, unfinished: true);
    expect(find.textContaining('were signed out'), findsNothing);
    expect(
        find.text('Not every device was reached, and this device could not '
            'sign in again. Tap "Try again".'),
        findsOneWidget);
    await tester.pageBack();
    await w.settle(tester);
    w
      ..offline = false
      ..redeemed.clear();
    await tester.tap(find.text('Try again'));
    await w.settle(tester);
    w.expectNewSession();
    expect(unfinished, findsOneWidget);
  });

  testWidgets('an account that left during the wait is not signed in again',
      (tester) async {
    final w = _World();
    await w.start(tester);
    await tester.runAsync(
        () => w.container.read(accountsDirectoryProvider.notifier).remove('ana'));
    await w.settle(tester);
    await w.answer(tester);
    expect(w.redeemed, isEmpty);
    expect(w.ana.currentUser, isNull);
  });
}
