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
import 'package:live_tips/data/firebase/push_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/notifications/push_token_guard.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/venue_providers.dart';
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

  /// Nor can it read what it has not stored.
  bool unread = false;

  /// It listens to the device's entry, and the news of what a transaction wrote
  /// has not come yet. A read is answered with the copy from before.
  bool behind = false;
  DocumentSnapshot<Map<String, dynamic>>? _copy;

  /// The next transaction reaches the server and its answer gets lost. Firestore
  /// runs it once more.
  bool losesAnswer = false;

  /// So many transactions on an entry that says "on" do not reach the server:
  /// those that store a token.
  int tokensNotStored = 0;

  /// The connection was closed with the session.
  bool closed = false;
  int askedClosed = 0;

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _PhoneDoc(this, server.doc(path));

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _PhoneCollection(this, server.collection(path));

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) async {
    if (closed) askedClosed++;
    if (behind) _copy = await server.doc(_path).get();
    if (losesAnswer) {
      losesAnswer = false;
      await server.runTransaction(handler);
    }
    if (tokensNotStored > 0 &&
        (await server.doc(_path).get()).data()?['pushEnabled'] == true) {
      tokensNotStored--;
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return server.runTransaction(handler);
  }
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
  FirebaseFirestore get firestore => phone;

  @override
  String get id => inner.id;

  @override
  String get path => inner.path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      inner.collection(path);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      phone.unread
          ? Future.error(FirebaseException(
              plugin: 'cloud_firestore', code: 'unavailable'))
          : phone._copy != null && path == _path
              ? Future.value(phone._copy)
              : inner.get(options);

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      phone.offline ? Completer<void>().future : inner.set(data, options);

  @override
  Future<void> update(Map<Object, Object?> data) {
    if (phone.closed) phone.askedClosed++;
    return phone.offline ? Completer<void>().future : inner.update(data);
  }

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

/// It refuses to save which account is open.
class _FullStore extends LocalStore {
  _FullStore(super.prefs);

  bool full = false;

  @override
  Future<void> saveAccountsDirectory(AccountsDirectory directory) => full
      ? Future.error(StateError('storage'))
      : super.saveAccountsDirectory(directory);
}

/// Takes its time to remove the keys of a band.
class _SlowKeys extends FakeSecureStore {
  bool wiping = false;

  @override
  Future<void> wipeAccount(String id) async {
    wiping = true;
    await Future<void>.delayed(const Duration(seconds: 2));
    await super.wipeAccount(id);
  }

  @override
  Future<void> wipeAll() async {
    wiping = true;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await super.wipeAll();
  }
}

/// The phone's side of the notifications.
class _Push extends PushService {
  _Push() : super(messaging: null);

  PushPermission allowed = PushPermission.granted;
  String? token = 'tok_phone';

  /// Until it completes, a token is on its way.
  Completer<void>? slow;
  int asked = 0;

  @override
  Future<PushSupport> support() async => PushSupport.supported;

  @override
  Future<PushPermission> permission() async => allowed;

  @override
  Future<PushPermission> requestPermission() async => allowed;

  @override
  Future<String?> getToken() async {
    asked++;
    await slow?.future;
    return token;
  }
}

void main() {
  late FakeFirebaseFirestore server;
  late LocalStore store;
  late _Push push;
  late List<List<String>> laptop;

  /// The connection of the next session, if it matters ([signedIn]).
  _PhoneFirestore? openedNext;

  setUp(() async {
    openedNext = null;
    server = FakeFirebaseFirestore();
    store = await seededStore();
    push = _Push();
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
      {AuthUser? user = _casey,
      AccountSessions? sessions,
      FakeSecureStore? keys,
      Future<bool> Function(String uid)? mayStay,
      bool ownId = false}) async {
    if (laptop.isEmpty) watchFromLaptop();
    if (user != null) {
      await store.saveAccountsDirectory(AccountsDirectory(
        accounts: [
          AppAccount.localProfile(),
          AppAccount(id: user.uid, name: 'Casey', kind: user.kind),
          if (sessions != null)
            for (final uid in sessions.liveUids)
              if (uid != user.uid)
                AppAccount(id: uid, name: 'Robin', kind: AccountKind.google),
        ],
        activeAccountId: user.uid,
      ));
    }
    final db = _PhoneFirestore(server);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(keys ?? FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      if (sessions != null) accountSessionsProvider.overrideWithValue(sessions),
      if (sessions == null || user == null)
        authServiceProvider.overrideWithValue(
            FakeAuthService(user: user, nextUser: _casey)),
      accountStandingProvider
          .overrideWithValue((_) async => AccountStanding.stands),
      if (mayStay != null) mayStayProvider.overrideWithValue(mayStay),
      if (!ownId) deviceIdProvider.overrideWithValue(_phone),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Phone', platform: 'ios')),
      if (sessions == null || user == null)
        firestoreProvider.overrideWithValue(db),
      // A stopped set never reaches the server, so the sign-out waits for all
      // of its 5 seconds.
      askFirestoreProvider
          .overrideWithValue((_) async => throw StateError('no answer')),
      pushServiceProvider.overrideWithValue(push),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        home: const DeviceSessionGuard(
            child: PushTokenGuard(child: Scaffold(body: SizedBox()))),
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

  /// Accounts that are signed in on the phone, each in its own app.
  Future<AccountSessions> signedIn(List<String> uids,
      {_PhoneFirestore? db}) async {
    var slots = {for (final (i, uid) in uids.indexed) uid: 'acct_slot_$i'};
    final before = {for (final MapEntry(:key, :value) in slots.entries) value: key};
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async => SessionHandles(
        // A new app is for Casey, who signs in again.
        auth: MockFirebaseAuth(
            mockUser: MockUser(uid: before[name] ?? _uid),
            signedIn: before.containsKey(name)),
        firestore: (before.containsKey(name) ? null : openedNext) ??
            db ??
            _PhoneFirestore(server),
      ),
      closeApp: (_) async {},
    );
    await sessions.restore();
    expect(sessions.liveUids, uids);
    return sessions;
  }

  /// The entry as a sign-out that was cut short leaves it.
  Future<void> markedEntry() => server.doc(_path).set({
        'name': 'Phone',
        'platform': 'ios',
        'revoked': false,
        'signedOut': true,
      });

  testWidgets('also when another account was open by then', (tester) async {
    await markedEntry();
    final (container, _) = await start(tester,
        user: null, sessions: await signedIn([_uid]));
    expect(container.read(authControllerProvider).user, isNull);
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });

  testWidgets('or as soon as the app is in front again with internet',
      (tester) async {
    await markedEntry();
    final db = _PhoneFirestore(server)..unread = true;
    final (container, _) = await start(tester,
        user: null, sessions: await signedIn([_uid], db: db));
    expect(laptop.last, isEmpty);

    db.unread = false;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(laptop.last, [_phone]);
    await close(tester, container);
  });

  group('still signed in at the end of the sign-out, but not open:', () {
    testWidgets('it failed while another account was open', (tester) async {
      store = _BrokenStore(await SharedPreferences.getInstance());
      final sessions = await signedIn([_uid, 'uid_2']);
      final (container, _) = await start(tester, sessions: sessions);
      await stopASet();
      signOut(container);
      await pass(tester, 1);
      expect(laptop.last, isEmpty);
      await container
          .read(accountsDirectoryProvider.notifier)
          .setActive('uid_2');
      await pass(tester, 6);
      expect(container.read(leavingAccountsProvider), isEmpty);
      expect(container.read(authControllerProvider).user?.uid, 'uid_2');
      expect(sessions.isAlive(_uid), isTrue);
      expect(laptop.last, [_phone]);
      await close(tester, container);
    });

    testWidgets('it failed while it switched away', (tester) async {
      final full = store = _FullStore(await SharedPreferences.getInstance());
      final sessions = await signedIn([_uid]);
      final (container, _) = await start(tester, sessions: sessions);
      full.full = true;
      signOut(container);
      await pass(tester, 1);
      expect(container.read(leavingAccountsProvider), isEmpty);
      expect(container.read(authControllerProvider).user, isNull);
      expect(sessions.isAlive(_uid), isTrue);
      expect(laptop, containsAllInOrder([isEmpty, [_phone]]));
      expect(laptop.last, [_phone]);
      await close(tester, container);
    });

    testWidgets('the artist signed in again during it', (tester) async {
      await store.noteStripeKeyBand(_uid, 'band_1');
      final keys = _SlowKeys();
      final sessions = await signedIn([_uid]);
      final (container, _) =
          await start(tester, sessions: sessions, keys: keys);
      final done = signOut(container);
      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.wiping, isTrue);
      expect(sessions.isAlive(_uid), isFalse);
      expect(laptop.last, isEmpty);
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      expect(done(), isFalse);
      await pass(tester, 5);
      expect(done(), isTrue);
      expect(sessions.isAlive(_uid), isTrue);
      expect(laptop.last, [_phone]);
      await close(tester, container);
    });
  });

  testWidgets('the registry of an account goes with its session',
      (tester) async {
    final sessions = await signedIn([_uid]);
    final (container, _) = await start(tester, user: null, sessions: sessions);
    final registry = container.read(accountRegistryProvider);
    expect(await registry(_uid).register(_uid), DeviceEntry.written);
    await sessions.remove(_uid);
    expect(await registry(_uid).register(_uid), DeviceEntry.noDatabase);
    await sessions.commit(await sessions.begin(), _uid);
    expect(await registry(_uid).register(_uid), DeviceEntry.written);
    await close(tester, container);
  });

  group('the notifications', () {
    /// The entry before the app starts.
    Future<void> had(Map<String, dynamic> fields) => server.doc(_path).set(
        {'name': 'Phone', 'platform': 'ios', 'revoked': false, ...fields});
    const on = {'pushEnabled': true, 'fcmToken': 'tok_phone'};

    Future<void> signIn(WidgetTester tester, ProviderContainer container,
        [AuthUser user = _casey]) async {
      (container.read(authServiceProvider) as FakeAuthService).nextUser = user;
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      await tester.pumpAndSettle();
      expect(container.read(authControllerProvider).user?.uid, user.uid);
      // What Settings and Home look at.
      container.listen(thisDevicePushEnabledProvider, (_, _) {});
      container.listen(pushNudgeVisibleProvider, (_, _) {});
      await tester.pumpAndSettle();
      expect(container.read(thisDeviceInfoProvider), isNotNull);
    }

    /// Nothing is sent to this device, whatever token turns up in the entry.
    Future<void> expectSilent() async {
      expect(await entry(), isNot(contains('fcmToken')));
      expect((await entry())['pushEnabled'], isNot(true));
    }

    Future<void> expectOn() async {
      expect(await entry(), containsPair('fcmToken', 'tok_phone'));
      expect(await entry(), containsPair('pushEnabled', true));
      expect(await entry(), isNot(contains('pushAfterSignIn')));
    }

    Future<void> toTheFront(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    Future<void> signOutFully(
        WidgetTester tester, ProviderContainer container) async {
      final done = signOut(container);
      await pass(tester, 1);
      expect(done(), isTrue);
      await expectSilent();
    }

    testWidgets('stop with the sign-out and are back after the next sign-in',
        (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      await pass(tester, 600);
      await expectSilent();
      expect(await entry(), isNot(contains('fcmTokenAtMs')));

      await signIn(tester, container);
      await expectOn();
      // What the switch in Settings shows.
      expect(container.read(thisDevicePushEnabledProvider), isTrue);
      await close(tester, container);
    });

    testWidgets('also when the phone still reads the entry from before',
        (tester) async {
      await had(on);
      final (container, db) = await start(tester);
      await signOutFully(tester, container);
      db.behind = true;
      await signIn(tester, container);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('also when the answer to the switch back on gets lost',
        (tester) async {
      await had(on);
      final (container, db) = await start(tester);
      await signOutFully(tester, container);
      db.losesAnswer = true;
      await signIn(tester, container);
      expect(db.losesAnswer, isFalse);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('and for an account that is not open', (tester) async {
      store = _BrokenStore(await SharedPreferences.getInstance());
      await had(on);
      final db = _PhoneFirestore(server);
      final sessions = await signedIn([_uid, 'uid_2'], db: db);
      final (container, _) = await start(tester, sessions: sessions);
      await stopASet();
      signOut(container);
      await pass(tester, 1);
      await container
          .read(accountsDirectoryProvider.notifier)
          .setActive('uid_2');
      await tester.pumpAndSettle();
      db.losesAnswer = true;
      await pass(tester, 6);
      expect(db.losesAnswer, isFalse);
      expect(container.read(authControllerProvider).user?.uid, 'uid_2');
      await expectOn();
      await close(tester, container);
    });

    testWidgets('and when another tab was closed before it had a token',
        (tester) async {
      await had({'pushEnabled': false});
      final (container, _) = await start(tester);
      await server.doc(_path).update({'pushEnabled': true});
      await tester.pumpAndSettle();
      await expectOn();
      await close(tester, container);
    });

    for (final (times, seconds) in [(1, 2), (2, 12), (3, 72)]) {
      testWidgets(
          'a token that could not be stored $times times is there after '
          '$seconds seconds', (tester) async {
        await had(on);
        final (container, db) = await start(tester);
        await signOutFully(tester, container);
        db.tokensNotStored = times;
        await signIn(tester, container);
        await tester.pump(Duration(milliseconds: seconds * 1000 - 500));
        expect(await entry(), isNot(contains('fcmToken')));
        await tester.pump(const Duration(seconds: 1));
        await expectOn();
        final asked = push.asked;
        await pass(tester, 600);
        expect(push.asked, asked);
        await close(tester, container);
      });
    }

    testWidgets('it stops trying to store it until the app comes to the front',
        (tester) async {
      await had(on);
      final (container, db) = await start(tester);
      await signOutFully(tester, container);
      db.tokensNotStored = 5;
      await signIn(tester, container);
      final asked = push.asked;
      await pass(tester, 600);
      expect(push.asked, asked + 3);
      expect(db.tokensNotStored, 1);
      await toTheFront(tester);
      await pass(tester, 2);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('a sign-out ends the tries', (tester) async {
      await had(on);
      final (container, db) = await start(tester);
      await signOutFully(tester, container);
      db.tokensNotStored = 5;
      await signIn(tester, container);
      final asked = push.asked;
      await signOutFully(tester, container);
      await pass(tester, 600);
      expect(push.asked, asked);
      await expectSilent();
      await close(tester, container);
    });

    testWidgets('the phone is asked once when it has no token', (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      push.token = null;
      await signIn(tester, container);
      final asked = push.asked;
      await pass(tester, 600);
      expect(push.asked, asked);
      expect(await entry(), containsPair('pushEnabled', true));

      push.token = 'tok_phone';
      await toTheFront(tester);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('a token that the server removes is not asked for at once',
        (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      final asked = push.asked;
      await server.doc(_path).update({'fcmToken': FieldValue.delete()});
      await pass(tester, 600);
      expect(push.asked, asked);
      expect(await entry(), isNot(contains('fcmToken')));

      await toTheFront(tester);
      expect(push.asked, asked + 1);
      await expectOn();
      await close(tester, container);
    });

    for (final (name, before) in [
      ('the switch', {'pushEnabled': false}),
      // What "Send test notification" leaves when the token was dead.
      ('a repair', {'pushEnabled': true, 'fcmToken': 'tok_dead'}),
    ]) {
      for (final token in ['tok_new', null]) {
        testWidgets(
            '$name asks for the token alone, and '
            '${token == null ? 'is off without one' : 'stores it'}',
            (tester) async {
          push.token = before['fcmToken'] as String?;
          await had(before);
          final (container, _) = await start(tester);
          if (before['pushEnabled'] == true) {
            await server.doc(_path).update({'fcmToken': FieldValue.delete()});
            await tester.pumpAndSettle();
          }
          push
            ..token = token
            ..slow = Completer();
          final asked = push.asked;
          final asking =
              container.read(pushRegistrationProvider).enableThisDevice();
          await pass(tester, 5);
          expect(await entry(), containsPair('pushEnabled', true));
          expect(push.asked, asked + 1);
          push.slow!.complete();
          expect(
              await asking,
              token == null
                  ? PushEnableOutcome.noRegistration
                  : PushEnableOutcome.enabled);
          await pass(tester, 600);
          // Without a token the switch itself asks a second time.
          expect(push.asked, asked + (token == null ? 2 : 1));
          expect(await entry(), containsPair('pushEnabled', token != null));
          expect((await entry())['fcmToken'], token);
          await close(tester, container);
        });
      }
    }

    testWidgets('the switch tries again when its token could not be stored',
        (tester) async {
      await had({'pushEnabled': false});
      final (container, db) = await start(tester);
      db.tokensNotStored = 1;
      push.slow = Completer();
      final asking = container.read(pushRegistrationProvider).enableThisDevice();
      await pass(tester, 1);
      push.slow!.complete();
      expect(await asking, PushEnableOutcome.failed);
      expect(await entry(), isNot(contains('fcmToken')));
      await pass(tester, 2);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('"off" ends the tries', (tester) async {
      await had({'pushEnabled': false});
      final (container, db) = await start(tester);
      db.tokensNotStored = 1;
      await container.read(pushRegistrationProvider).enableThisDevice();
      final asked = push.asked;
      await container.read(pushRegistrationProvider).disableThisDevice();
      await pass(tester, 600);
      expect(push.asked, asked);
      await expectSilent();
      await close(tester, container);
    });

    // An iPhone app can end when a closed connection is used.
    for (final (name, token, ask)
        in <(String, String?, Future<Object?> Function(PushRegistration))>[
      ('a token for the self-heal', 'tok_late', (r) async => r.maintain()),
      ('a token for the switch', 'tok_late', (r) => r.enableThisDevice()),
      ('no token for the switch', null, (r) => r.enableThisDevice()),
    ]) {
      for (final again in [false, true]) {
        testWidgets(
            '$name comes after the sign-out'
            '${again ? ' and the next sign-in' : ''}: the closed connection is '
            'left alone', (tester) async {
          push.token = null;
          await had({'pushEnabled': true});
          final db = _PhoneFirestore(server);
          final (container, _) =
              await start(tester, sessions: await signedIn([_uid], db: db));
          push
            ..token = token
            ..slow = Completer();
          final asking = ask(container.read(pushRegistrationProvider));
          await pass(tester, 1);
          final done = signOut(container);
          await pass(tester, 1);
          expect(done(), isTrue);
          db.closed = true;
          if (again) {
            openedNext = _PhoneFirestore(server);
            await container
                .read(authControllerProvider.notifier)
                .signInWithCustomToken('token');
            await pass(tester, 1);
            expect(container.read(authControllerProvider).user?.uid, _uid);
          }
          push.slow!.complete();
          await asking;
          await pass(tester, 1);
          expect(db.askedClosed, 0);
          if (!again) await expectSilent();
          if (again && token != null) {
            expect(await entry(), containsPair('fcmToken', token));
          }
          await close(tester, container);
        });
      }
    }

    testWidgets('stay off when the artist had switched them off',
        (tester) async {
      await had({'pushEnabled': false});
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      await signIn(tester, container);
      expect(await entry(), isNot(contains('fcmToken')));
      expect(await entry(), containsPair('pushEnabled', false));
      expect(container.read(thisDevicePushEnabledProvider), isFalse);
      await close(tester, container);
    });

    testWidgets('do not come on for another account on this phone',
        (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      await signIn(tester, container,
          const AuthUser(uid: 'uid_2', kind: AccountKind.google));
      await pass(tester, 5);
      final other =
          (await server.doc('users/uid_2/devices/$_phone').get()).data()!;
      expect(other, isNot(contains('fcmToken')));
      expect(other, isNot(contains('pushEnabled')));
      expect(container.read(thisDevicePushEnabledProvider), isFalse);
      expect(await entry(), isNot(contains('fcmToken')));
      await close(tester, container);
    });

    for (final (allowed, offered) in [
      (PushPermission.notDetermined, true),
      (PushPermission.denied, false),
    ]) {
      testWidgets(
          'do not come back when the phone says ${allowed.name}, and Home '
          '${offered ? 'offers them' : 'stays silent'}', (tester) async {
        await had(on);
        final (container, _) = await start(tester);
        await signOutFully(tester, container);
        push.allowed = allowed;
        container.invalidate(pushStatusProvider);
        await signIn(tester, container);
        expect(await entry(), isNot(contains('fcmToken')));
        expect(container.read(pushNudgeVisibleProvider), offered);
        // Settings show the switch only at "granted".
        expect(container.read(pushStatusProvider).value,
            offered ? PushStatus.canRequest : PushStatus.blocked);
        await close(tester, container);
      });
    }

    for (final (name, ask) in <(String, Future<Object?> Function(PushRegistration))>[
      ('the self-heal', (r) async => r.maintain()),
      ('the switch', (r) => r.enableThisDevice()),
    ]) {
      testWidgets('get no token that $name asked for before the sign-out',
          (tester) async {
        await had({'pushEnabled': true});
        push.token = null;
        final (container, _) = await start(tester);
        await stopASet();
        push
          ..token = 'tok_late'
          ..slow = Completer();
        final asked = push.asked;
        final asking = ask(container.read(pushRegistrationProvider));
        await pass(tester, 1);
        expect(push.asked, asked + 1);

        final done = signOut(container);
        await pass(tester, 1);
        push.slow!.complete();
        await pass(tester, 1);
        await asking;
        // The app comes to the front, and the phone has a new token.
        push.token = 'tok_newer';
        await container.read(pushRegistrationProvider).maintain();
        expect(done(), isFalse, reason: 'it still waits for the set');
        expect(await entry(), isNot(contains('fcmToken')));

        await pass(tester, 5);
        expect(done(), isTrue);
        await expectSilent();
        expect(await entry(), containsPair('pushAfterSignIn', true));
        await close(tester, container);
      });
    }

    testWidgets('of an old entry, on by its token alone, are back, too',
        (tester) async {
      await had({'fcmToken': 'tok_old'});
      // Otherwise the start of the app writes the choice down.
      push.token = null;
      final (container, _) = await start(tester);
      expect(await entry(), isNot(contains('pushEnabled')));
      await signOutFully(tester, container);

      push.token = 'tok_phone';
      await signIn(tester, container);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('that nobody ever chose stay unchosen', (tester) async {
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      expect(await entry(), isNot(contains('pushAfterSignIn')));
      await signIn(tester, container);
      await expectSilent();
      await close(tester, container);
    });

    testWidgets("never come on on a venue's tablet, which keeps no choice",
        (tester) async {
      await store.saveDeviceKind(DeviceKind.venue);
      await had({'pushEnabled': true});
      final (container, _) = await start(tester);
      expect(await entry(), isNot(contains('fcmToken')));
      await expectSilent();
      await signOutFully(tester, container);
      expect(await entry(), isNot(contains('pushAfterSignIn')));
      // From a time when the device was the artist's own.
      await server.doc(_path).update({'pushAfterSignIn': true});
      await signIn(tester, container);
      await expectSilent();
      expect(await entry(), isNot(contains('pushAfterSignIn')));
      expect(push.asked, 0);
      await close(tester, container);
    });

    for (final next in DeviceKind.values) {
      for (final signedOutBefore in [false, true]) {
        testWidgets(
            'do not come back after a wipe: ${next.name}, signed out '
            '${signedOutBefore ? 'before' : 'by'} it', (tester) async {
          await store.saveDeviceKind(DeviceKind.performer);
          // The real id, which the wipe removes from the store.
          final before = store.deviceId();
          DocumentReference<Map<String, dynamic>> entryOf(String id) =>
              server.doc('users/$_uid/devices/$id');
          await entryOf(before).set(
              {'name': 'Phone', 'platform': 'ios', 'revoked': false, ...on});
          final (container, _) = await start(tester,
              sessions: await signedIn([_uid]), ownId: true);
          expect(laptop.last, [before]);
          Future<void> signOutOrWipe(Future<void> Function() act) async {
            var done = false;
            unawaited(act().then((_) => done = true));
            await pass(tester, 1);
            expect(done, isTrue);
          }

          if (signedOutBefore) {
            await signOutOrWipe(container.read(signOutProvider));
          }
          final kind = container.read(deviceKindProvider.notifier);
          await signOutOrWipe(kind.wipeDevice);
          expect(laptop.last, isEmpty);
          await kind.choose(next);

          await container
              .read(authControllerProvider.notifier)
              .signInWithCustomToken('token');
          await pass(tester, 2);
          expect(container.read(authControllerProvider).user?.uid, _uid);
          // The same as after a restart.
          expect(laptop.last, [store.deviceId()]);
          expect(laptop.last, isNot([before]));
          for (final id in [before, store.deviceId()]) {
            final data = (await entryOf(id).get()).data()!;
            expect(data['pushEnabled'], isNot(true));
            expect(data, isNot(contains('fcmToken')));
          }
          await close(tester, container);
        });
      }
    }

    testWidgets('nor with a sign-in that comes through during the wipe',
        (tester) async {
      await store.saveDeviceKind(DeviceKind.performer);
      final id = store.deviceId();
      final phone = server.doc('users/$_uid/devices/$id');
      await phone.set(
          {'name': 'Phone', 'platform': 'ios', 'revoked': false, ...on});
      final keys = _SlowKeys();
      final sessions = await signedIn([_uid]);
      final (container, _) =
          await start(tester, sessions: sessions, keys: keys, ownId: true);
      unawaited(container.read(signOutProvider)());
      await pass(tester, 5);
      expect(sessions.liveUids, isEmpty);
      expect(laptop.last, isEmpty);

      keys.wiping = false;
      var done = false;
      unawaited(container
          .read(deviceKindProvider.notifier)
          .wipeDevice()
          .then((_) => done = true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.wiping, isTrue);
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      await tester.pump(const Duration(milliseconds: 100));
      expect(done, isFalse);
      expect(laptop.last, [id]);
      await pass(tester, 5);

      expect(done, isTrue);
      expect(sessions.liveUids, isEmpty);
      expect(laptop.last, isEmpty);
      final data = (await phone.get()).data()!;
      expect(data['pushEnabled'], isFalse);
      expect(data, isNot(contains('fcmToken')));
      await close(tester, container);
    });

    testWidgets('are back when the sign-out failed', (tester) async {
      store = _BrokenStore(await SharedPreferences.getInstance());
      await had(on);
      final (container, _) = await start(tester);
      await stopASet();
      signOut(container);
      await pass(tester, 1);
      await expectSilent();
      await pass(tester, 5);
      expect(container.read(authControllerProvider).user?.uid, _uid);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('also when another account is open by then', (tester) async {
      store = _BrokenStore(await SharedPreferences.getInstance());
      await had(on);
      final sessions = await signedIn([_uid, 'uid_2']);
      final (container, _) = await start(tester, sessions: sessions);
      await stopASet();
      signOut(container);
      await pass(tester, 1);
      await container
          .read(accountsDirectoryProvider.notifier)
          .setActive('uid_2');
      await tester.pumpAndSettle();
      await expectSilent();
      await pass(tester, 6);
      expect(container.read(authControllerProvider).user?.uid, 'uid_2');
      await expectOn();
      expect((await server.doc('users/uid_2/devices/$_phone').get()).data(),
          isNot(contains('fcmToken')));
      await close(tester, container);
    });

    testWidgets('and when the app was closed during the sign-out',
        (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      await stopASet();
      signOut(container);
      await pass(tester, 1);
      await expectSilent();
      await close(tester, container);

      final (again, _) = await start(tester);
      await expectOn();
      await pass(tester, 10);
      await close(tester, again);
    });

    testWidgets('and when the artist signed in again during it',
        (tester) async {
      await had(on);
      await store.noteStripeKeyBand(_uid, 'band_1');
      final keys = _SlowKeys();
      final (container, _) = await start(tester,
          sessions: await signedIn([_uid]), keys: keys);
      final done = signOut(container);
      await tester.pump(const Duration(milliseconds: 100));
      expect(keys.wiping, isTrue);
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      await tester.pump(const Duration(milliseconds: 100));
      expect(done(), isFalse);
      await expectSilent();
      await pass(tester, 5);
      expect(done(), isTrue);
      await expectOn();
      await close(tester, container);
    });

    testWidgets(
        'and with the sign-in after one that came too early and was signed out, '
        'too', (tester) async {
      await had(on);
      final sessions = await signedIn([_uid]);
      final (container, _) = await start(tester, sessions: sessions);
      await stopASet();
      final done = signOut(container);
      await pass(tester, 1);
      Future<void> signInAgain() async {
        await container
            .read(authControllerProvider.notifier)
            .signInWithCustomToken('token');
        await tester.pumpAndSettle();
      }

      await signInAgain();
      expect(done(), isFalse);
      await expectSilent();
      await pass(tester, 5);
      expect(done(), isTrue);
      expect(sessions.isAlive(_uid), isFalse);
      await expectSilent();

      await signInAgain();
      await pass(tester, 1);
      expect(sessions.isAlive(_uid), isTrue);
      await expectOn();
      await close(tester, container);
    });

    testWidgets('an old "on" never wins over a later "off"', (tester) async {
      await had(on);
      final (container, _) = await start(tester);
      await signOutFully(tester, container);
      // Another tab removed the mark, and the choice still waits.
      await server.doc(_path).update({'signedOut': FieldValue.delete()});
      push.allowed = PushPermission.denied;
      await signIn(tester, container);
      await container.read(pushRegistrationProvider).disableThisDevice();
      push.allowed = PushPermission.granted;
      for (var i = 0; i < 2; i++) {
        await signOutFully(tester, container);
        await signIn(tester, container);
        await expectSilent();
      }
      await close(tester, container);

      // The switch also ends a choice that nothing has brought back yet.
      await had({'pushEnabled': false});
      final (again, _) = await start(tester);
      await server.doc(_path).update({'pushAfterSignIn': true});
      await again.read(pushRegistrationProvider).disableThisDevice();
      expect(await entry(), isNot(contains('pushAfterSignIn')));
      await server.doc(_path).update({'pushAfterSignIn': true});
      await again.read(pushRegistrationProvider).enableThisDevice();
      await expectOn();
      await close(tester, again);
    });

    group('with the app open in a second tab', () {
      /// Signs out in one tab, which takes 5 seconds, while another one that has
      /// been open for a while is on screen. Returns that one, too.
      Future<(ProviderContainer, ProviderContainer, bool Function())> begin(
          WidgetTester tester,
          {AccountSessions? sessions}) async {
        final (first, _) = await start(tester);
        final (second, _) = await start(tester, sessions: sessions);
        await stopASet();
        final done = signOut(first);
        await pass(tester, 1);
        expect(done(), isFalse);
        await expectSilent();
        return (first, second, done);
      }

      Future<void> end(WidgetTester tester, ProviderContainer first,
          ProviderContainer second, bool Function() done) async {
        await pass(tester, 6);
        expect(done(), isTrue);
        await expectSilent();
        // Nor when it comes to the front, or its heartbeat, later on.
        await toTheFront(tester);
        await pass(tester, 600);
        await expectSilent();
        await close(tester, second);
        first.dispose();
      }

      testWidgets('it does not bring them back when it comes to the front',
          (tester) async {
        await had(on);
        final (first, second, done) =
            await begin(tester, sessions: await signedIn([_uid]));
        await toTheFront(tester);
        await expectSilent();
        await end(tester, first, second, done);

        // The next sign-in does, although that tab has removed the mark.
        expect(await entry(), isNot(contains('signedOut')));
        final (again, _) = await start(tester, user: null);
        await signIn(tester, again);
        await expectOn();
        await close(tester, again);
      });

      testWidgets('nor when it goes to another account and back',
          (tester) async {
        await had(on);
        final (first, second, done) = await begin(tester,
            sessions: await signedIn([_uid, 'uid_2']));
        for (final uid in ['uid_2', _uid]) {
          await second.read(accountsDirectoryProvider.notifier).setActive(uid);
          await tester.pumpAndSettle();
        }
        expect(second.read(authControllerProvider).user?.uid, _uid);
        await expectSilent();
        await end(tester, first, second, done);
      });

      for (final (name, before) in [
        ('a token', on),
        ('a token for an old entry', {'fcmToken': 'tok_old'}),
      ]) {
        testWidgets('$name it waits for comes too late', (tester) async {
          push.token = null;
          await had(before);
          final (first, _) = await start(tester);
          final (second, _) = await start(tester);
          push
            ..token = 'tok_late'
            ..slow = Completer();
          final asking = second.read(pushRegistrationProvider).maintain();
          await pass(tester, 1);
          final done = signOut(first);
          await pass(tester, 1);
          expect(done(), isTrue);
          push.slow!.complete();
          await asking;
          await expectSilent();
          await end(tester, first, second, done);
        });
      }

      // In a browser, `other_tabs_test.dart` shows that it does not. Alone, the
      // registration cannot tell this from a start after a sign-out that was
      // cut short, which has to bring them back.
      testWidgets('one that starts during the sign-out and knows nothing of '
          'other tabs brings them back',
          (tester) async {
        await had(on);
        final (first, _) = await start(tester);
        await stopASet();
        signOut(first);
        await pass(tester, 1);
        await expectSilent();
        final (second, _) = await start(tester);
        await expectOn();
        await pass(tester, 6);
        await close(tester, second);
        first.dispose();
      });
    });

    group('of a device that was signed out from another one', () {
      const revoked = {'revoked': true, 'revokedAtMs': 3};

      for (final (name, before) in [
        ('it had signed out itself', {
          ...revoked,
          'signedOut': true,
          'pushEnabled': false,
          'pushAfterSignIn': true,
        }),
        ('it was signed in', {...revoked, 'pushEnabled': true}),
      ]) {
        testWidgets('do not come back with a sign-in: $name', (tester) async {
          await had(before);
          final (container, _) = await start(tester,
              user: null, sessions: await signedIn([]));
          await container
              .read(authControllerProvider.notifier)
              .signInWithCustomToken('token');
          await pass(tester, 5);
          expect(await entry(), isNot(contains('fcmToken')));
          expect((await entry())['pushEnabled'], before['pushEnabled']);
          expect(push.asked, 0);

          // The artist lets it in again.
          await server.doc(_path).update(
              {'revoked': false, 'revokedAtMs': FieldValue.delete()});
          await signIn(tester, container);
          await expectOn();
          await close(tester, container);
        });
      }

      testWidgets('come back with the sign-in after which the server lets it '
          'in again', (tester) async {
        await had({
          ...revoked,
          'signedOut': true,
          'pushEnabled': false,
          'pushAfterSignIn': true,
        });
        final (container, _) = await start(tester,
            user: null,
            sessions: await signedIn([]),
            mayStay: (_) async {
              await server.doc(_path).update(
                  {'revoked': false, 'revokedAtMs': FieldValue.delete()});
              return true;
            });
        await container
            .read(authControllerProvider.notifier)
            .signInWithCustomToken('token');
        await pass(tester, 5);
        expect(container.read(authControllerProvider).user?.uid, _uid);
        await expectOn();
        await close(tester, container);
      });

      testWidgets('get no token that was on its way', (tester) async {
        push.token = null;
        await had({'pushEnabled': true});
        final (container, _) = await start(tester);
        push
          ..token = 'tok_late'
          ..slow = Completer();
        final asking = container.read(pushRegistrationProvider).maintain();
        await pass(tester, 1);
        await server.doc(_path).update(revoked);
        push.slow!.complete();
        await asking;
        await pass(tester, 1);
        expect(await entry(), isNot(contains('fcmToken')));
        await close(tester, container);
      });
    });
  });
}
