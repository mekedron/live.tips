import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// What the artist's other devices list while this one signs out, and after.

const _uid = 'uid_1';
const _phone = 'dev_phone';
const _path = 'users/$_uid/devices/$_phone';
const _casey = AuthUser(uid: _uid, kind: AccountKind.google);

/// Firestore on the phone: without internet a write waits and never ends.
class _PhoneFirestore extends Fake implements FirebaseFirestore {
  _PhoneFirestore(this.server);

  final FakeFirebaseFirestore server;
  bool offline = false;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _PhoneDoc(this, server.doc(path));

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _PhoneCollection(this, server.collection(path));

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      server.runTransaction(handler);
}

// ignore: subtype_of_sealed_class
class _PhoneCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _PhoneCollection(this.phone, this.inner);

  final _PhoneFirestore phone;
  final CollectionReference<Map<String, dynamic>> inner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _PhoneDoc(phone, inner.doc(path));

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots();
}

// ignore: subtype_of_sealed_class
class _PhoneDoc extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _PhoneDoc(this.phone, this.inner);

  final _PhoneFirestore phone;
  final DocumentReference<Map<String, dynamic>> inner;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      inner.collection(path);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      inner.get(options);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      phone.offline ? Completer<void>().future : inner.set(data, options);

  @override
  Future<void> update(Map<Object, Object?> data) =>
      phone.offline ? Completer<void>().future : inner.update(data);

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      inner.snapshots();
}

/// The sign-out fails before the session has ended.
class _BrokenStore extends LocalStore {
  _BrokenStore(super.prefs);

  @override
  Future<void> forgetStoppedSets(String uid, {bool leaveNotes = false}) =>
      Future.error(StateError('storage'));
}

void main() {
  late FakeFirebaseFirestore server;
  late LocalStore store;
  late List<List<String>> laptop;

  setUp(() async {
    server = FakeFirebaseFirestore();
    store = await seededStore();
    laptop = [];
  });

  /// The list as the laptop shows it. Begun inside a test, on its clock.
  void watchFromLaptop() {
    final sub = DeviceRegistry(db: server, deviceId: 'dev_laptop')
        .watchDevices(_uid)
        .listen((list) => laptop.add([for (final device in list) device.id]));
    addTearDown(sub.cancel);
  }

  /// The app starts on the phone.
  Future<(ProviderContainer, _PhoneFirestore)> start(WidgetTester tester,
      {AuthUser? user = _casey, AccountSessions? sessions}) async {
    if (laptop.isEmpty) watchFromLaptop();
    if (user != null) {
      await store.saveAccountsDirectory(AccountsDirectory(
        accounts: [
          AppAccount.localProfile(),
          AppAccount(id: user.uid, name: 'Casey', kind: user.kind),
        ],
        activeAccountId: user.uid,
      ));
    }
    final db = _PhoneFirestore(server);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      if (sessions != null) accountSessionsProvider.overrideWithValue(sessions),
      authServiceProvider.overrideWithValue(
          FakeAuthService(user: user, nextUser: _casey)),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      deviceIdProvider.overrideWithValue(_phone),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
      firestoreProvider.overrideWithValue(db),
      // A stopped set never reaches the server, so the sign-out waits for all
      // of its 5 seconds.
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no answer')),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        home: const DeviceSessionGuard(child: Scaffold(body: SizedBox())),
      ),
    ));
    await tester.pumpAndSettle();
    return (container, db);
  }

  Future<void> pass(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
  }

  /// The app is gone, whatever it was doing.
  Future<void> close(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pumpAndSettle();
  }

  Future<Map<String, dynamic>> entry() async =>
      (await server.doc(_path).get()).data()!;

  Future<void> stopASet() => store.saveStoppedSet(StoppedSet(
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

  /// Begins a sign-out that takes 5 seconds. Returns whether it is through.
  bool Function() signOut(ProviderContainer container) {
    var done = false;
    unawaited(container.read(signOutProvider)()
        // The app may be closed before that.
        .then((_) => done = true, onError: (_) => false));
    return () => done;
  }

  testWidgets('it leaves the list, and signing in again brings it back',
      (tester) async {
    final (container, _) = await start(tester);
    expect(laptop.last, [_phone]);

    final done = signOut(container);
    await pass(tester, 1);
    expect(done(), isTrue);
    expect(laptop.last, isEmpty);
    await pass(tester, 600);
    expect(laptop.last, isEmpty);
    expect((await entry())['revoked'], isFalse);

    await container
        .read(authControllerProvider.notifier)
        .signInWithCustomToken('token');
    await tester.pumpAndSettle();
    expect(container.read(authControllerProvider).user?.uid, _uid);
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });

  testWidgets('one that was signed out from the laptop does not come back',
      (tester) async {
    final (container, _) = await start(tester);
    await server.doc(_path).update({'revoked': true, 'revokedAtMs': 3});
    await tester.pumpAndSettle();
    expect(container.read(authControllerProvider).user, isNull);
    expect(laptop.last, isEmpty);

    await container
        .read(authControllerProvider.notifier)
        .signInWithCustomToken('token');
    await pass(tester, 60);
    expect(container.read(authControllerProvider).user, isNull);
    expect(laptop.last, isEmpty);
    expect((await entry())['revoked'], isTrue);
    await close(tester, container);
  });

  testWidgets('without internet the sign-out still ends', (tester) async {
    final (container, db) = await start(tester);
    db.offline = true;
    final done = signOut(container);
    await pass(tester, 2);
    expect(done(), isFalse);
    await pass(tester, 2);
    expect(done(), isTrue);
    expect(container.read(authControllerProvider).user, isNull);
    // The known limit: nobody could tell the server.
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });

  testWidgets('nothing brings it back while the sign-out waits',
      (tester) async {
    final (container, _) = await start(tester);
    await stopASet();
    final done = signOut(container);
    await pass(tester, 1);
    expect(laptop.last, isEmpty);

    final registry = container.read(deviceRegistryProvider);
    final before = (await entry())['lastSeenAtMs'] as int;
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)));
    // "Last seen", as the return to the app writes it, and a registration.
    expect(await registry.touch(_uid), isTrue);
    expect((await entry())['lastSeenAtMs'], greaterThan(before));
    await registry.register(_uid);
    // A new registry makes the app register once more.
    container.invalidate(deviceRegistryProvider);
    await pass(tester, 2);
    expect(done(), isFalse, reason: 'it still waits for the set');
    expect(laptop.last, isEmpty);

    await pass(tester, 4);
    expect(done(), isTrue);
    expect(container.read(authControllerProvider).user, isNull);
    expect(laptop.last, isEmpty);
    await close(tester, container);
  });

  testWidgets('it is back when the app was closed during the sign-out',
      (tester) async {
    final (container, _) = await start(tester);
    await stopASet();
    final done = signOut(container);
    await pass(tester, 1);
    expect(laptop.last, isEmpty);
    expect(done(), isFalse);

    await close(tester, container);
    final (again, _) = await start(tester);
    expect(again.read(authControllerProvider).user?.uid, _uid);
    expect(laptop.last, [_phone]);
    await pass(tester, 10);
    await close(tester, again);
  });

  testWidgets('and when the sign-out failed', (tester) async {
    store = _BrokenStore(await SharedPreferences.getInstance());
    final (container, _) = await start(tester);
    signOut(container);
    await pass(tester, 1);
    expect(container.read(authControllerProvider).user?.uid, _uid);
    expect(laptop, containsAllInOrder([isEmpty, [_phone]]));
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });

  testWidgets('also when another account was open by then', (tester) async {
    await server.doc(_path).set({
      'name': 'Phone',
      'platform': 'ios',
      'revoked': false,
      'signedOut': true,
    });
    final sessions = AccountSessions(
      readSlots: () => {_uid: 'acct_slot_0'},
      saveSlots: (_) async {},
      openApp: (_) async => SessionHandles(
        auth: MockFirebaseAuth(mockUser: MockUser(uid: _uid), signedIn: true),
        firestore: _PhoneFirestore(server),
      ),
      closeApp: (_) async {},
    );
    await sessions.restore();
    expect(sessions.isAlive(_uid), isTrue);
    final (container, _) = await start(tester, user: null, sessions: sessions);
    expect(container.read(authControllerProvider).user, isNull);
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });
}
