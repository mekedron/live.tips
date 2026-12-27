import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/settings/stage_settings_section.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

Future<LocalStore> _pump(
  WidgetTester tester, {
  required String currency,
  StageSettings stage = const StageSettings(vessel: JarVessel.jar1),
}) async {
  // Tall enough for every row, and wide: the test font is wider than ours.
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final store = await seededStore(accountValues: {
    LocalStore.kTipJarBase: jsonEncode(TipJar(
      productId: 'prod_1',
      priceId: 'price_1',
      paymentLinkId: 'plink_1',
      url: 'https://buy.stripe.com/test_look',
      currency: currency,
      displayName: 'The Midnight Foxes',
      livemode: false,
    ).toJson()),
  });
  await store.saveSettings(AppSettings(stage: stage));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(SecureStore()),
        initialApiKeyProvider.overrideWithValue('rk_test_0123456789abcd'),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(
            body: SingleChildScrollView(child: StageSettingsSection())),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  const notes = 'Banknotes in the jar';

  testWidgets('the fair and the hat are in the lists', (tester) async {
    final store = await _pump(tester, currency: 'usd');

    await tester.tap(find.text('Vessel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hat with a feather'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scene'));
    await tester.pumpAndSettle();
    expect(find.text('Medieval fair in the evening'), findsOneWidget);
    await tester.tap(find.text('Medieval fair by day'));
    await tester.pumpAndSettle();

    final stage = store.readSettings().stage;
    expect(stage.vessel, JarVessel.hat);
    expect(stage.scene, JarScene.fair);
  });

  testWidgets('gold coins hide the banknotes and keep the choice', (
    tester,
  ) async {
    final store = await _pump(
      tester,
      currency: 'usd',
      stage: const StageSettings(vessel: JarVessel.hat, showNotes: true),
    );
    expect(find.text(notes), findsOneWidget);

    Finder gold() => find.descendant(
        of: find.ancestor(
            of: find.text('Gold coins'), matching: find.byType(Row)),
        matching: find.byType(Switch));
    await tester.tap(gold().first);
    await tester.pumpAndSettle();
    expect(store.readSettings().stage.money, StageMoney.gold);
    expect(find.text(notes), findsNothing);

    await tester.tap(gold().first);
    await tester.pumpAndSettle();
    expect(find.text(notes), findsOneWidget);
    expect(store.readSettings().stage.showNotes, isTrue);
  });

  testWidgets('no banknotes switch where it does nothing', (tester) async {
    await _pump(tester, currency: 'sek');
    expect(find.text(notes), findsNothing);
    expect(find.text('Gold coins'), findsOneWidget);
  });

  testWidgets('no banknotes in a beer mug', (tester) async {
    await _pump(tester,
        currency: 'eur', stage: const StageSettings(vessel: JarVessel.mug));
    expect(find.text(notes), findsNothing);
    expect(find.text('Gold coins'), findsOneWidget);
  });

  testWidgets('no money at all in a beer glass', (tester) async {
    await _pump(tester,
        currency: 'eur', stage: const StageSettings(vessel: JarVessel.pint));
    expect(find.text(notes), findsNothing);
    expect(find.text('Gold coins'), findsNothing);
  });
}
