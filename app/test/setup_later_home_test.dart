import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// TIP-65: an artist without an account who leaves the payment method for later
/// has a profile, and Home is where it is.
void main() {
  Future<ProviderContainer> start(WidgetTester tester, LocalStore store) async {
    await tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
      ],
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RootGate)));
  }

  testWidgets('"Go to Home" after "Skip — set up later" opens Home, also after '
      'a restart', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    await start(tester, store);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'The Midnight Foxes');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stripe'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip — set up later'));
    await tester.tap(find.text('Skip — set up later'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();

    void expectHome() {
      expect(find.byType(WelcomeScreen), findsNothing);
      expect(find.byType(SetupHomeScreen), findsOneWidget);
      expect(find.textContaining('The Midnight Foxes', findRichText: true),
          findsWidgets);
      // What is missing, and the one button for it.
      expect(
          find.text('Add Stripe, Revolut, MobilePay or Monzo and you get a QR '
              'fans can scan.'),
          findsOneWidget);
      expect(find.text('Set it up'), findsOneWidget);
    }

    expectHome();
    await start(tester, store);
    expectHome();
  });

  testWidgets('the start page is back after the last profile is deleted',
      (tester) async {
    final container = await start(
        tester, await seededStore(bandName: 'The Midnight Foxes'));
    expect(find.byType(SetupHomeScreen), findsOneWidget);

    final app = container.read(appStateProvider);
    await container.read(appStateProvider.notifier).removeAccount(app.accountId);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('the start page is back after a wipe', (tester) async {
    final container = await start(
        tester, await seededStore(bandName: 'The Midnight Foxes'));
    await container.read(deviceKindProvider.notifier).wipeDevice();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
