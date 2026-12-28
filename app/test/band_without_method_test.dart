import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/migrations.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/first_start/start_name_screen.dart';
import 'package:live_tips/features/first_start/start_welcome_screen.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// The real one reads the band from the notifier that refreshes it, which
/// Riverpod refuses in debug builds only.
class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

/// TIP-107: without an account, a band that was in use opens Home after its
/// last payment method was removed, and a new device still opens the first
/// start.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const relayJar = RelayJar(
    jarId: 'jar_1',
    tipUrl: 'https://live.tips/t/jar_1',
    artistName: '',
    currency: 'eur',
    revolutUsername: 'foxes',
    createdAtMs: 0,
  );
  const tipJar = TipJar(
    productId: 'prod_1',
    priceId: 'price_1',
    paymentLinkId: 'plink_1',
    url: 'https://buy.stripe.com/x',
    currency: 'eur',
    displayName: '',
    livemode: false,
  );

  /// Starts the app as `main()` does, on what is stored. Again is a restart.
  Future<ProviderContainer> start(
    WidgetTester tester,
    LocalStore store, {
    FakeSecureStore? secure,
    NewFlow release = NewFlow.link,
  }) async {
    tester.view
      ..physicalSize = const Size(600, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final keychain = secure ?? FakeSecureStore();
    final registry = await sweepPhantomBands(
        store, keychain, await ensureAccountsRegistry(store));
    final band = registry.activeId;
    final apiKey = band.isEmpty ? null : await keychain.readApiKey(band);
    final secret = band.isEmpty ? null : await keychain.readRelaySecret(band);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(keychain),
        initialApiKeyProvider.overrideWithValue(apiKey),
        initialRelaySecretProvider.overrideWithValue(secret),
        relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables())),
        newFlowReleaseProvider.overrideWithValue(release),
        relayLinkNoticeProvider.overrideWith(_NoNotice.new),
      ],
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RootGate)));
  }

  void expectHome() {
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(StartWelcomeScreen), findsNothing);
    expect(find.byType(SetupHomeScreen), findsOneWidget);
  }

  for (final (what, name) in [
    ('with a name', 'The Midnight Foxes'),
    ('without a name', ''),
  ]) {
    group('a band $what', () {
      testWidgets('stays after its tip page was removed, also after a restart',
          (tester) async {
        final store = await seededStore(bandName: name);
        final secure = FakeSecureStore();
        await store.saveRelayJar(kTestAccountId, relayJar);
        await secure.writeRelaySecret(kTestAccountId, 'sec_1');
        final app = await start(tester, store, secure: secure);
        expect(app.read(appStateProvider).connected, isTrue);

        await app.read(appStateProvider.notifier).clearRelayJar(
            app.read(accountDataRepositoryProvider), kTestAccountId);
        await tester.pumpAndSettle();
        expect(app.read(appStateProvider).connected, isFalse);
        expectHome();

        await start(tester, store, secure: secure);
        expectHome();
      });

      testWidgets('stays after Stripe was disconnected, also after a restart',
          (tester) async {
        final store = await seededStore(bandName: name);
        final secure = FakeSecureStore();
        await store.saveTipJar(kTestAccountId, tipJar);
        await secure.writeApiKey(kTestAccountId, 'rk_' 'test_1');
        final app = await start(tester, store, secure: secure);
        expect(app.read(appStateProvider).connected, isTrue);

        await app.read(appStateProvider.notifier).disconnectStripe(
            app.read(accountDataRepositoryProvider), kTestAccountId);
        await tester.pumpAndSettle();
        expect(app.read(appStateProvider).connected, isFalse);
        expectHome();

        await start(tester, store, secure: secure);
        expectHome();
      });
    });
  }

  testWidgets('a band without a name that has only songs opens Home',
      (tester) async {
    final store = await seededStore();
    await store.saveBandSettings(
        kTestAccountId,
        const BandSettings(
            songRequests: SongRequestSettings(
                songs: [SongEntry(id: 'song_1', title: 'Wonderwall')])));
    await start(tester, store);
    expectHome();
  });

  testWidgets('a band without a name that has only history opens Home',
      (tester) async {
    final store = await seededStore();
    await store.appendSessionToHistory(
        kTestAccountId,
        LiveSession(
          id: 'ses_1',
          startedAt: DateTime.utc(2026, 7, 3, 20),
          endedAt: DateTime.utc(2026, 7, 3, 22),
          currency: 'eur',
          goalMinor: 10000,
        ));
    await start(tester, store);
    expectHome();
  });

  for (final (what, release, welcome, question, action) in [
    (
      'today\'s first start',
      NewFlow.link,
      WelcomeScreen,
      OnboardingDetailsScreen,
      'Set it up'
    ),
    (
      'the new first start',
      NewFlow.everyone,
      StartWelcomeScreen,
      StartNameScreen,
      'Set up tips'
    ),
  ]) {
    group(what, () {
      testWidgets('Home of a band without a name leads to a payment method',
          (tester) async {
        final store = await seededStore();
        await store.saveRelayJar(kTestAccountId, relayJar);
        await store.clearRelayJar(kTestAccountId);
        final app = await start(tester, store, release: release);
        expectHome();
        expect(find.textContaining('Your profile', findRichText: true),
            findsOneWidget);

        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        expect(find.byType(question), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, 'The Foxes');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        final bands = app.read(appStateProvider).accounts;
        expect([for (final b in bands) (b.id, b.name)],
            [(kTestAccountId, 'The Foxes')],
            reason: 'the band gets its name, and no second one appears');
      });

      testWidgets('a new device gets the welcome screen, also after going back '
          'before a name was typed, and after a restart', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final store = LocalStore(await SharedPreferences.getInstance());
        final app = await start(tester, store, release: release);
        expect(find.byType(welcome), findsOneWidget);

        await tester.tap(find.text('Get started'));
        await tester.pumpAndSettle();
        expect(find.byType(question), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(question), findsNothing);
        expect(find.byType(welcome), findsOneWidget);
        expect(app.read(appStateProvider).accounts, isEmpty);

        await start(tester, store, release: release);
        expect(find.byType(welcome), findsOneWidget);
      });
    });
  }

  test('a band that holds nothing is not a set up device', () async {
    // It lives through a start with a locked keychain, see sweepPhantomBands.
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(await seededStore()),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    expect(container.read(appStateProvider).accountId, kTestAccountId);
    expect(container.read(deviceIsSetUpProvider), isFalse);
  });
}
