import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/first_start/start_welcome_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_flow.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';

/// A silent tip source that remembers being disposed — how the revocation
/// test observes "the poll timer is dead".
class _RecordingSource extends TipSource {
  bool disposed = false;

  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async => const [];

  @override
  String? get cursor => null;

  @override
  void dispose() => disposed = true;
}

/// The server's side of the database: refuses everything while [refusing], as
/// firestore.rules do for a connection nobody is signed in on, or for a session
/// that was ended.
class _Server extends Fake implements FirebaseFirestore {
  _Server({this.refusing = false});

  final inner = FakeFirebaseFirestore();
  bool refusing;

  /// The paths of the entries that were asked for in order to register.
  final asked = <String>[];

  static final refused = FirebaseException(
      plugin: 'cloud_firestore', code: 'permission-denied');

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _ServerDevices(this, inner.collection(path));

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _ServerEntry(this, inner.doc(path));

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) async =>
      refusing ? throw refused : await inner.runTransaction(handler);
}

// ignore: subtype_of_sealed_class
class _ServerDevices extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _ServerDevices(this.server, this.inner);

  final _Server server;
  final CollectionReference<Map<String, dynamic>> inner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _ServerEntry(server, inner.doc(path));

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      server.refusing ? Stream.error(_Server.refused) : inner.snapshots();
}

// ignore: subtype_of_sealed_class
class _ServerEntry extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _ServerEntry(this.server, this.inner);

  final _Server server;
  final DocumentReference<Map<String, dynamic>> inner;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    server.asked.add(inner.path);
    return server.refusing ? throw _Server.refused : await inner.get();
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      server.refusing ? throw _Server.refused : await inner.set(data, options);

  @override
  Future<void> update(Map<Object, Object?> data) async =>
      server.refusing ? throw _Server.refused : await inner.update(data);

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      server.refusing ? Stream.error(_Server.refused) : inner.snapshots();
}

class _LeavingStripe extends StripeKeyController {
  bool leaving = false;

  @override
  bool isLeaving(String uid) => leaving;
}

/// The mutable Firestore handle the harness flips mid-test — riverpod 3 has
/// no StateProvider, so this is the two-line equivalent.
class _DbSwitch extends Notifier<FirebaseFirestore?> {
  _DbSwitch(this.initial);

  final FirebaseFirestore? initial;

  @override
  FirebaseFirestore? build() => initial;

  void set(FirebaseFirestore? db) => state = db;
}

/// The device-doc lifecycle the Security screen depends on: registration
/// must land once an AUTHENTICATED Firestore handle exists (not just once at
/// boot, when the account slot may not have restored yet), and `lastSeenAtMs`
/// must be a heartbeat, not a page-load timestamp — an always-visible web
/// tab never emits `AppLifecycleState.resumed`.
void main() {
  const uid = 'uid_1';
  const deviceId = 'dev_self';

  /// The swappable Firestore handle: null models the boot window where the
  /// account's session hasn't restored and registration can only fail.
  final dbSwitch = NotifierProvider<_DbSwitch, FirebaseFirestore?>(
      () => _DbSwitch(null));

  Future<ProviderContainer> pumpGuard(
    WidgetTester tester, {
    FirebaseFirestore? initialDb,
    TipSource? tipSource,
    FakeAuthService? auth,
    AccountSessions? sessions,
    Map<String, AccountStanding>? standing,
    Stream<ActiveSessionInfo?>? running,
    StripeKeyController? stripe,
  }) async {
    final local = await seededStore();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      if (sessions != null)
        accountSessionsProvider.overrideWithValue(sessions)
      else
        authServiceProvider.overrideWithValue(auth ??
            FakeAuthService(
                user: const AuthUser(uid: uid, kind: AccountKind.google))),
      if (standing != null)
        accountStandingProvider
            .overrideWithValue((uid) async => standing[uid]),
      deviceIdProvider.overrideWithValue(deviceId),
      describeDeviceProvider.overrideWithValue(() async =>
          const DeviceDescription(name: 'Test phone', platform: 'ios')),
      dbSwitch.overrideWith(() => _DbSwitch(initialDb)),
      if (sessions == null)
        firestoreProvider.overrideWith((ref) => ref.watch(dbSwitch)),
      if (tipSource != null)
        tipSourceFactoryProvider.overrideWithValue(
            ({required demo, required apiKey, required jar}) => tipSource),
      if (stripe != null) stripeKeyProvider.overrideWith(() => stripe),
      if (running != null)
        activeSessionProvider.overrideWith((ref) => running),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        // A Scaffold under the guard: the "signed out" snackbar
        // needs one registered with the messenger.
        home: const DeviceSessionGuard(child: Scaffold(body: SizedBox())),
      ),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  /// Unmounts the guard so its heartbeat timer dies before the test's
  /// end-of-run pending-timer check.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  testWidgets(
      'a registration that failed at boot retries when the authenticated '
      'handle appears — one failure must not be memoized for the whole run',
      (tester) async {
    // Boot: no authenticated handle yet. Registration runs and fails
    // (in production: permission-denied through the default app).
    final container = await pumpGuard(tester, initialDb: null);

    // The account slot's session restores: the Firestore handle resolves.
    final db = FakeFirebaseFirestore();
    container.read(dbSwitch.notifier).set(db);
    await tester.pumpAndSettle();

    final doc = await db.doc('users/$uid/devices/$deviceId').get();
    expect(doc.exists, isTrue,
        reason: 'the device doc must land once registration CAN succeed — '
            'without it the Security list has an orphan row and the '
            '"This device" pill matches nothing');
    expect(doc.data()!['revoked'], isFalse);
    await unmount(tester);
  });

  testWidgets(
      'a set that ends while Settings cover the first page does not block '
      'signing out', (tester) async {
    final running = StreamController<ActiveSessionInfo?>();
    addTearDown(running.close);
    final container = await pumpGuard(tester, running: running.stream);
    running.add(ActiveSessionInfo.fromData({
      'active': true,
      'bandId': kTestAccountId,
      'sessionId': 'ses_1',
      'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch,
    }));
    await tester.pumpAndSettle();
    final app = container.read(appStateProvider.notifier);
    expect(app.accountActionBlock, AccountActionBlock.remoteSession);

    unawaited(tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
    await tester.pumpAndSettle();
    running.add(null);
    await tester.pumpAndSettle();
    expect(app.accountActionBlock, isNull);
    await unmount(tester);
  });

  testWidgets(
      'lastSeenAt is a heartbeat, and a missing doc is re-registered rather '
      'than update()-ing into the void forever', (tester) async {
    final db = FakeFirebaseFirestore();
    await pumpGuard(tester, initialDb: db);
    await tester.pumpAndSettle();

    final ref = db.doc('users/$uid/devices/$deviceId');
    expect((await ref.get()).exists, isTrue);

    // The doc disappears server-side (a cleanup, a rules rewrite, a rotated
    // id's orphan sweep). The old touch() ran update() on nothing and
    // failed silently forever.
    await ref.delete();
    expect((await ref.get()).exists, isFalse);

    // One heartbeat later the doc is back — no app restart, no `resumed`
    // lifecycle event (a pinned web tab never sends one).
    await tester.pump(const Duration(minutes: 5, seconds: 1));
    await tester.pumpAndSettle();

    final revived = await ref.get();
    expect(revived.exists, isTrue,
        reason: 'touch() must upsert (via re-register) when the doc is gone');
    expect(revived.data()!['revoked'], isFalse);
    expect(revived.data()!['lastSeenAtMs'], greaterThan(0));
    await unmount(tester);
  });

  testWidgets(
      'revocation stops the live session — the coordinator must not keep '
      'polling with the in-memory key behind the sign-out', (tester) async {
    final db = FakeFirebaseFirestore();
    final source = _RecordingSource();
    final container =
        await pumpGuard(tester, initialDb: db, tipSource: source);

    // A REAL set, on a real key — not demo. This test is about an artist's
    // night being archived as their device is revoked out from under them,
    // and a demo set is now archived where demo's data lives, not the band's
    // (#52). Demo was only ever standing in here for "connected".
    await container.read(appStateProvider.notifier).connect(
        container.read(accountDataRepositoryProvider),
        container.read(appStateProvider).accountId,
        'rk_test_key');
    await container.read(liveSessionProvider.notifier).start(goalMinor: 1000);
    await tester.pumpAndSettle();
    expect(container.read(liveSessionProvider), isNotNull);

    // The owner revokes THIS device (a function-owned flag in production).
    await db.doc('users/$uid/devices/$deviceId').update({'revoked': true});
    await tester.pumpAndSettle();

    expect(container.read(liveSessionProvider), isNull,
        reason: 'revocation that leaves the session running is not '
            'revocation — this is precisely the local state it exists '
            'to clear');
    expect(source.disposed, isTrue,
        reason: 'the poll timer dies with the coordinator');
    expect(container.read(authControllerProvider).user, isNull);
    expect(
        container
            .read(localStoreProvider)
            .readSessionHistory(kTestAccountId),
        hasLength(1),
        reason: 'the set is archived on the way out, not dropped');
    await unmount(tester);
  });

  group('signing in on a device that was signed out from another one', () {
    final notice = find.textContaining('Sign in again to use it here');
    late ProviderContainer container;

    Future<void> signIn(WidgetTester tester) async {
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      await tester.pumpAndSettle();
    }

    /// The sign-in led nowhere, and the banner says why.
    Future<Map<String, AccountStanding>> signedOut(WidgetTester tester) async {
      final db = FakeFirebaseFirestore();
      final entry = db.doc('users/$uid/devices/$deviceId');
      await entry
          .set({'name': 'Test phone', 'revoked': true, 'lastSeenAtMs': 1});
      final standing = {uid: AccountStanding.signedOut};
      container = await pumpGuard(tester,
          initialDb: db,
          auth: FakeAuthService(
              nextUser: const AuthUser(uid: uid, kind: AccountKind.google)),
          standing: standing);
      expect(notice, findsNothing);
      await signIn(tester);
      expect(container.read(authControllerProvider).user, isNull);
      expect(notice, findsOneWidget);
      return standing;
    }

    NavigatorState nav(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator));

    Future<void> open(WidgetTester tester, Widget page) async {
      unawaited(nav(tester)
          .push(MaterialPageRoute<void>(builder: (_) => page)));
      await tester.pumpAndSettle();
    }

    const stage = StageTheme(child: Scaffold(body: Text('on stage')));

    testWidgets('the message why stays until it is closed', (tester) async {
      await signedOut(tester);
      await signIn(tester);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
      await unmount(tester);
    });

    testWidgets('its button leads to the sign-in, and then to the first page',
        (tester) async {
      final standing = await signedOut(tester);
      await open(tester, const Scaffold(body: Text('a page')));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in with Google'), findsOneWidget);
      // A sign-in that is given up leaves everything as it was.
      nav(tester).pop();
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);
      expect(find.text('a page'), findsOneWidget);

      standing[uid] = AccountStanding.stands;
      await container
          .read(dbSwitch.notifier)
          .state!
          .doc('users/$uid/devices/$deviceId')
          .update({'revoked': false});
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();
      expect(container.read(authControllerProvider).user?.uid, uid);
      expect(notice, findsNothing);
      expect(find.text('a page'), findsNothing);
      await unmount(tester);
    });

    testWidgets('on a venue device it has no button to sign in',
        (tester) async {
      await signedOut(tester);
      expect(find.text('Sign in'), findsOneWidget);
      // The session of the artist there has ended by now.
      await container.read(deviceKindProvider.notifier).choose(DeviceKind.venue);
      expect(container.read(venueModeActiveProvider), isFalse);
      container.read(signedOutHereProvider.notifier).tell();
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
      await unmount(tester);
    });

    testWidgets('a screen reader finds it', (tester) async {
      final semantics = tester.ensureSemantics();
      await signedOut(tester);
      final text = find.semantics.byLabel(RegExp('Sign in again to use it here'));
      expect(text, findsOne);
      expect(text.evaluate().single.childrenCount, 0);
      expect(find.semantics.byLabel('Close'), findsOne);
      semantics.dispose();
      await unmount(tester);
    });

    testWidgets('it holds back no later message', (tester) async {
      await signedOut(tester);
      ScaffoldMessenger.of(tester.element(notice)).showSnackBar(
          const SnackBar(content: Text('later')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('later'), findsOneWidget);
      expect(notice, findsOneWidget);
      await unmount(tester);
    });

    testWidgets('it is gone on the stage, and after it', (tester) async {
      await signedOut(tester);
      await open(tester, stage);
      expect(find.text('on stage'), findsOneWidget);
      expect(notice, findsNothing);
      nav(tester).pop();
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
      await unmount(tester);
    });

    testWidgets('one that comes on the stage waits until that has closed',
        (tester) async {
      await signedOut(tester);
      await open(tester, stage);
      await signIn(tester);
      expect(container.read(authControllerProvider).user, isNull);
      expect(notice, findsNothing);
      nav(tester).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('on stage'), findsOneWidget);
      expect(notice, findsNothing);
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);
      await unmount(tester);
    });

    testWidgets('it goes when the artist signs in', (tester) async {
      final standing = await signedOut(tester);
      standing[uid] = AccountStanding.stands;
      await container
          .read(dbSwitch.notifier)
          .state!
          .doc('users/$uid/devices/$deviceId')
          .update({'revoked': false});
      await signIn(tester);
      expect(container.read(authControllerProvider).user?.uid, uid);
      expect(notice, findsNothing);
      await unmount(tester);
    });

    testWidgets('it goes when the artist opens the demo', (tester) async {
      await signedOut(tester);
      await container.read(deviceKindProvider.notifier).choose(DeviceKind.demo);
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
      await unmount(tester);
    });

    testWidgets('it goes when the artist starts without an account',
        (tester) async {
      await signedOut(tester);
      await open(tester, const Scaffold());
      expect(notice, findsOneWidget);
      await open(tester, firstBandSetupScreen());
      expect(notice, findsNothing);
      await unmount(tester);
    });

    for (final (name, screen) in [
      ('today', const WelcomeScreen()),
      ('the new one', const StartWelcomeScreen()),
    ]) {
      testWidgets('on a small phone it takes the place of the logo on the first '
          'screen, not that of the buttons: $name', (tester) async {
        tester.view
          ..physicalSize = const Size(375, 667)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final logo = find.byIcon(Icons.volunteer_activism);
        await signedOut(tester);
        await open(tester, screen);
        expect(notice, findsOneWidget);
        expect(logo, findsNothing);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(logo, findsOneWidget);
        await unmount(tester);
      });
    }
  });

  group('a refused registration', () {
    const other = 'uid_2';
    late _Server server;
    late FakeAuthService auth;
    late Map<String, AccountStanding> standing;
    setUp(() {
      server = _Server(refusing: true);
      auth = FakeAuthService(
          user: const AuthUser(uid: uid, kind: AccountKind.google),
          nextUser: const AuthUser(uid: other, kind: AccountKind.google));
      standing = {
        uid: AccountStanding.stands,
        other: AccountStanding.stands,
      };
    });

    Future<Map<String, dynamic>?> entry([String uid = uid]) async =>
        (await server.inner.doc('users/$uid/devices/$deviceId').get()).data();

    Future<ProviderContainer> start(WidgetTester tester,
        {Stream<ActiveSessionInfo?>? running,
        StripeKeyController? stripe}) async {
      final container = await pumpGuard(tester,
          initialDb: server,
          auth: auth,
          standing: standing,
          running: running,
          stripe: stripe);
      container.listen(devicesProvider, (_, _) {});
      // As the sign-in left it.
      await container.read(accountsDirectoryProvider.notifier).upsert(
          const AppAccount(id: uid, name: 'Casey', kind: AccountKind.google));
      await tester.pumpAndSettle();
      return container;
    }

    Future<void> pass(WidgetTester tester, Duration time) async {
      await tester.pump(time);
      await tester.pumpAndSettle();
    }

    testWidgets('is tried again soon, and everything it needs works again',
        (tester) async {
      final container = await start(tester);
      expect(await entry(), isNull);
      server.refusing = false;
      await pass(tester, const Duration(seconds: 1));
      expect((await entry())?['revoked'], isFalse);
      expect(container.read(devicesProvider).value?.single.isCurrent, isTrue);

      // And it hears at once that it is signed out.
      await server.inner
          .doc('users/$uid/devices/$deviceId')
          .update({'revoked': true});
      await tester.pumpAndSettle();
      expect(container.read(authControllerProvider).user, isNull);
      await unmount(tester);
    });

    testWidgets('leaves a running set alone', (tester) async {
      // Listened to once and never again, or the stream throws.
      final running = StreamController<ActiveSessionInfo?>();
      addTearDown(running.close);
      final container = await start(tester, running: running.stream);
      final states = <AsyncValue<ActiveSessionInfo?>>[];
      container.listen(activeSessionProvider, (_, next) => states.add(next));
      running.add(ActiveSessionInfo.fromData({
        'active': true,
        'bandId': kTestAccountId,
        'sessionId': 'ses_1',
        'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch,
      }));
      await tester.pumpAndSettle();
      final settler = container.read(setSettlerProvider);

      server.refusing = false;
      await pass(tester, const Duration(seconds: 1));
      expect((await entry())?['revoked'], isFalse);
      expect(states.single.value?.sessionId, 'ses_1');
      expect(container.read(setSettlerProvider), same(settler));
      expect(container.read(appStateProvider.notifier).accountActionBlock,
          AccountActionBlock.remoteSession);
      await unmount(tester);
    });

    testWidgets('is not tried for ever', (tester) async {
      await start(tester);
      await pass(tester, const Duration(seconds: 1));
      await pass(tester, const Duration(seconds: 3));
      await pass(tester, const Duration(seconds: 10));
      await pass(tester, const Duration(seconds: 30));
      final asked = server.asked.length;
      expect(asked, 5);
      await pass(tester, const Duration(minutes: 3));
      expect(server.asked.length, asked);
      await unmount(tester);
    });

    testWidgets('does not bring back an account that was deleted',
        (tester) async {
      final container = await start(tester);
      standing[uid] = AccountStanding.gone;
      server.refusing = false;
      await pass(tester, const Duration(seconds: 1));
      await pass(tester, const Duration(minutes: 11));
      expect(await entry(), isNull);
      expect(container.read(authControllerProvider).user, isNull);
      await unmount(tester);
    });

    testWidgets('does not bring back a device that was signed out',
        (tester) async {
      await server.inner
          .doc('users/$uid/devices/$deviceId')
          .set({'name': 'Test phone', 'revoked': true, 'lastSeenAtMs': 1});
      standing[uid] = AccountStanding.signedOut;
      final container = await start(tester);
      await pass(tester, const Duration(seconds: 3));
      expect(container.read(authControllerProvider).user, isNull);
      final asked = server.asked.length;
      server.refusing = false;
      await pass(tester, const Duration(minutes: 11));
      expect(await entry(),
          {'name': 'Test phone', 'revoked': true, 'lastSeenAtMs': 1});
      expect(server.asked.length, asked);
      await unmount(tester);
    });

    testWidgets('is not tried again while the app leaves the account',
        (tester) async {
      final stripe = _LeavingStripe();
      final container = await start(tester, stripe: stripe);
      container.read(stripeKeyProvider);
      final asked = server.asked.length;
      stripe.leaving = true;
      server.refusing = false;
      await pass(tester, const Duration(seconds: 1));
      await pass(tester, const Duration(minutes: 6));
      expect(server.asked.length, asked);
      expect(await entry(), isNull);

      // It stayed after all.
      stripe.leaving = false;
      await pass(tester, const Duration(minutes: 5));
      expect((await entry())?['revoked'], isFalse);
      expect(container.read(authControllerProvider).user, isNotNull);
      await unmount(tester);
    });

    testWidgets('ends when another account is opened', (tester) async {
      final container = await start(tester);
      await container
          .read(authControllerProvider.notifier)
          .signInWithCustomToken('token');
      await tester.pumpAndSettle();
      server.asked.clear();
      server.refusing = false;
      await pass(tester, const Duration(seconds: 1));
      await pass(tester, const Duration(minutes: 1));
      expect(await entry(), isNull);
      expect((await entry(other))?['revoked'], isFalse);
      expect(server.asked, everyElement(contains(other)));
      await unmount(tester);
    });
  });

  testWidgets(
      'a sign-in registers through its own connection, never through the one '
      'nobody is signed in on', (tester) async {
    final nobody = _Server(refusing: true);
    final own = _Server();
    var slots = <String, String>{};
    final container = await pumpGuard(tester,
        sessions: AccountSessions(
          defaultHandles:
              SessionHandles(auth: MockFirebaseAuth(), firestore: nobody),
          readSlots: () => slots,
          saveSlots: (next) async => slots = next,
          openApp: (_) async => SessionHandles(
            auth: MockFirebaseAuth(
                mockUser: MockUser(uid: uid, displayName: 'Casey')),
            firestore: own,
          ),
          closeApp: (_) async {},
        ),
        standing: {uid: AccountStanding.stands});
    await tester.runAsync(() => container
        .read(authControllerProvider.notifier)
        .signInWithCustomToken('token'));
    await tester.pumpAndSettle();
    expect(container.read(authControllerProvider).user?.uid, uid);
    expect(nobody.asked, isEmpty);
    expect(
        (await own.inner.doc('users/$uid/devices/$deviceId').get())
            .data()?['revoked'],
        isFalse);
    expect(container.read(ownDeviceRevokedProvider).value, isFalse);
    await unmount(tester);
  });
}
