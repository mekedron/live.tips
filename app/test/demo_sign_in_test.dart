import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_first_firestore.dart';
import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
import 'venue_sign_in_test.dart' show FakeLinkCodeService, fakeCustomToken;

/// A demo never touches an artist's account: whichever way the artist signs in
/// on a demo device, the demo is over, and a demo set stays on the device.

const _uid = 'uid_casey';
const _band = 'band_foxes';

/// Clearing the demo takes a few frames, as on a phone. Mocked preferences
/// answer at once, which hides a RootGate that starts the demo again.
class _SlowStore extends LocalStore {
  _SlowStore(super.prefs);

  @override
  Future<void> clearDeviceKind() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await super.clearDeviceKind();
  }
}

class _DemoTips extends TipSource {
  var _sent = false;

  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async {
    if (_sent) return const [];
    _sent = true;
    return [
      Tip(
          id: 'demo_1',
          amountMinor: 1000,
          currency: 'usd',
          createdAt: DateTime.now(),
          livemode: false),
    ];
  }

  @override
  String? get cursor => null;
}

/// Backs out of every sign-in, or fails it.
class _NoSignIn extends FakeAuthService {
  _NoSignIn({this.error});

  final Object? error;

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async =>
      error == null ? null : throw error!;

  @override
  Future<AuthUser?> signInWithCustomToken(String token) => signInWithGoogle();
}

typedef _SignIn = Future<AuthUser?> Function(AuthController auth);

final _waysIn = <String, (AccountKind, _SignIn)>{
  'a code': (AccountKind.google, (a) => a.signInWithCustomToken('token')),
  'Apple': (AccountKind.apple, (a) => a.signInWithApple()),
  'Google': (AccountKind.google, (a) => a.signInWithGoogle()),
  'a guest account': (AccountKind.anonymous, (a) => a.signInAnonymously()),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late LocalStore store;
  late FakeLinkCodeService codes;
  late StreamController<String> links;

  setUp(() {
    mockWakelock();
    codes = FakeLinkCodeService(token: fakeCustomToken(_uid));
    links = StreamController();
    // Not awaited: without a listener it never completes.
    addTearDown(() => unawaited(links.close()));
  });

  AuthUser casey(AccountKind kind) => AuthUser(
      uid: _uid, kind: kind, displayName: 'Casey', email: 'casey@example.com');

  Future<void> seed({String? kind = 'demo', bool signedIn = false}) async {
    db = FakeFirebaseFirestore();
    await db
        .doc('users/$_uid/bands/$_band')
        .set({'name': 'Neon Foxes', 'createdAtMs': 1});
    await seededStore(values: {LocalStore.kDeviceKind: ?kind});
    store = _SlowStore(await SharedPreferences.getInstance());
    if (signedIn) {
      await store.saveAccountsDirectory(AccountsDirectory.initial()
          .withAccount(const AppAccount(
              id: _uid, name: 'Casey', kind: AccountKind.google))
          .withActive(_uid));
    }
  }

  ProviderContainer device(FakeAuthService auth, {BridgeResponse? bridge}) {
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(auth),
      accountCallablesProvider
          .overrideWithValue((uid) => (name, args) async => const {}),
      webRedirectSignInProvider.overrideWithValue(bridge != null),
      bridgeResponseProvider.overrideWithValue(bridge),
      stageCapabilityProvider.overrideWithValue(false),
      linkCodeServiceProvider.overrideWithValue(codes),
      deepLinkCodesProvider.overrideWith((ref) => links.stream),
      describeDeviceProvider.overrideWithValue(
          () async => const DeviceDescription(name: 'Phone', platform: 'ios')),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) =>
              demo ? _DemoTips() : NullTipSource()),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  Future<void> open(WidgetTester tester, ProviderContainer container) async {
    await tester.binding.setSurfaceSize(const Size(700, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const LiveTipsApp()));
    await tester.pumpAndSettle();
  }

  /// Frame by frame first: that is where RootGate could start the demo again.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> expectAccountUntouched() async {
    final bands = await db.collection('users/$_uid/bands').get();
    expect(bands.docs.map((d) => d.id), [_band]);
    expect((await db.doc('users/$_uid/live/current').get()).exists, isFalse);
    for (final band in [_band, LocalStore.kDemoAccountId]) {
      final sets = await db.collection('users/$_uid/bands/$band/sessions').get();
      expect(sets.docs, isEmpty, reason: 'sets of $band');
    }
    expect(bands.docs.single.data(), isNot(contains('bandSettings')));
  }

  void expectOwnProfile(ProviderContainer container) {
    final app = container.read(appStateProvider);
    expect(app.demo, isFalse);
    expect(app.switching, isFalse);
    expect(app.accountId, _band);
    expect(container.read(deviceKindProvider), isNull);
    expect(store.readDeviceKind(), isNull);
    expect(store.accountHasData(LocalStore.kDemoAccountId), isFalse);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.textContaining('Neon Foxes', findRichText: true), findsWidgets);
    expect(find.textContaining('Demo Artist', findRichText: true), findsNothing);
  }

  _waysIn.forEach((way, signIn) {
    testWidgets('signing in with $way ends the demo and its running set',
        (tester) async {
      await seed();
      final container = device(FakeAuthService(nextUser: casey(signIn.$1)));
      await open(tester, container);
      expect(container.read(appStateProvider).demo, isTrue);
      await container.read(liveSessionProvider.notifier).start(goalMinor: 5000);
      await tester.pump();
      expect(container.read(liveSessionProvider)!.session.totalMinor, 1000);

      final user =
          await signIn.$2(container.read(authControllerProvider.notifier));
      expect(user?.uid, _uid);
      await settle(tester);

      expect(container.read(liveSessionProvider), isNull);
      expectOwnProfile(container);
      await expectAccountUntouched();
    });
  });

  testWidgets('a code link that comes in over the open demo stage signs in',
      (tester) async {
    await seed();
    final container =
        device(FakeAuthService(nextUser: casey(AccountKind.google)));
    await open(tester, container);
    await container.read(liveSessionProvider.notifier).start(goalMinor: 5000);
    unawaited(tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => const LiveScreen())));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LiveScreen), findsOneWidget);

    links.add('AAAAAAAAAAAAAAAAAAAAAA');
    for (var i = 0; i < 40; i++) {
      if (find.text('Signed in.').evaluate().isNotEmpty) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Signed in.'), findsOneWidget);
    // The stage closes, and the page of the code stays.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Signed in.'), findsOneWidget);
    expect(find.byType(LiveScreen, skipOffstage: false), findsNothing);
    // No other device ended the demo set.
    expect(find.text('This set is over'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(find.byType(ScanDeviceScreen), findsNothing);
    expect(codes.calls.where((call) => call.startsWith('redeem')), hasLength(1));
    expectOwnProfile(container);
    await expectAccountUntouched();
  });

  testWidgets('coming back from a web sign-in ends the demo', (tester) async {
    await seed();
    await store.savePendingRedirect(const PendingRedirect(
      appName: 'acct_slot_0',
      provider: 'google',
      link: false,
      origin: RedirectOrigin.app,
      nonce: 'n1',
    ));
    final container = device(
        FakeAuthService(nextUser: casey(AccountKind.google)),
        bridge: const BridgeResponse(nonce: 'n1', token: 'token'));
    await open(tester, container);
    await settle(tester);

    expectOwnProfile(container);
    await expectAccountUntouched();
  });

  testWidgets('a device that is signed in and still a demo opens the profile',
      (tester) async {
    await seed(signedIn: true);
    final container =
        device(FakeAuthService(user: casey(AccountKind.google)));
    await open(tester, container);
    await settle(tester);

    expectOwnProfile(container);
    await expectAccountUntouched();
  });

  test('the repair at the start does not wait for the account\'s data',
      () async {
    await seed(signedIn: true);
    db = CacheFirstFirestore(_uid);
    final container =
        device(FakeAuthService(user: casey(AccountKind.google)));
    container.read(appStateProvider);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(container.read(accountDataRepositoryProvider).isWarm, isFalse);
    expect(container.read(deviceKindProvider), isNull);
    expect(store.readDeviceKind(), isNull);
  });

  for (final (name, error) in [
    ('cancelled', null),
    ('failed', Exception('no network')),
  ]) {
    testWidgets('a $name sign-in leaves the demo as it was', (tester) async {
      await seed();
      final container = device(_NoSignIn(error: error));
      await open(tester, container);
      await container.read(liveSessionProvider.notifier).start(goalMinor: 5000);
      await tester.pump();

      final auth = container.read(authControllerProvider.notifier);
      expect(await auth.signInWithGoogle(), isNull);
      expect(await auth.signInWithCustomToken('token'), isNull);
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(appStateProvider).demo, isTrue);
      expect(store.readDeviceKind(), DeviceKind.demo);
      expect(container.read(liveSessionProvider)!.session.totalMinor, 1000);
      expect(store.readActiveSession(LocalStore.kDemoAccountId), isNotNull);
      await container.read(liveSessionProvider.notifier).stop();
      await tester.pumpAndSettle();
    });
  }

  test('a cancelled web sign-in leaves the demo as it was', () async {
    await seed();
    await store.savePendingRedirect(const PendingRedirect(
      appName: 'acct_slot_0',
      provider: 'google',
      link: false,
      origin: RedirectOrigin.app,
      nonce: 'n1',
    ));
    final container =
        device(FakeAuthService(), bridge: const BridgeResponse(nonce: 'n1'));
    container.read(appStateProvider);
    await container.read(authControllerProvider.notifier).consumePendingRedirect();
    await pumpEventQueue();
    expect(store.readDeviceKind(), DeviceKind.demo);
  });

  test('a shared venue device stays one after a sign-in', () async {
    await seed(kind: 'venue');
    final container =
        device(FakeAuthService(nextUser: casey(AccountKind.google)));
    container.read(appStateProvider);
    await container
        .read(authControllerProvider.notifier)
        .signInWithCustomToken('token');
    await pumpEventQueue();
    expect(container.read(accountsDirectoryProvider).activeAccountId, _uid);
    expect(container.read(deviceKindProvider), DeviceKind.venue);
    expect(store.readDeviceKind(), DeviceKind.venue);
  });

  test('a demo set stays on the device even with an account open', () async {
    await seed(kind: null, signedIn: true);
    final container =
        device(FakeAuthService(user: casey(AccountKind.google)));
    container.read(appStateProvider);
    await pumpEventQueue();
    final notifier = container.read(appStateProvider.notifier)..enterDemo();
    final set = container.read(liveSessionProvider.notifier);
    await set.start(goalMinor: 5000);
    await pumpEventQueue();
    await notifier.updateBand(const BandSettings(lastGoalMinor: 7000));
    await notifier.saveSongRequests(
        container.read(accountDataRepositoryProvider),
        LocalStore.kDemoAccountId,
        const SongRequestSettings(enabled: true));
    expect((await set.stop())!.totalMinor, 1000);
    await pumpEventQueue();

    await expectAccountUntouched();
    expect(store.readSessionHistory(LocalStore.kDemoAccountId), hasLength(1));
    final band = store.readBandSettings(LocalStore.kDemoAccountId);
    expect(band.lastGoalMinor, 7000);
    expect(band.songRequests.enabled, isTrue);
  });

  test('song requests of an account profile with the id "demo" are saved there',
      () async {
    await seed(kind: null, signedIn: true);
    final demo = db.doc('users/$_uid/bands/${LocalStore.kDemoAccountId}');
    await demo.set({'name': 'Left over', 'createdAtMs': 2});
    final container =
        device(FakeAuthService(user: casey(AccountKind.google)));
    container.read(appStateProvider);
    await pumpEventQueue();
    await container.read(appStateProvider.notifier).saveSongRequests(
        container.read(accountDataRepositoryProvider),
        LocalStore.kDemoAccountId,
        const SongRequestSettings(enabled: true));
    await pumpEventQueue();
    final saved = (await demo.get()).data()!['bandSettings'] as Map?;
    expect((saved?['songRequests'] as Map?)?['enabled'], isTrue);
  });
}
