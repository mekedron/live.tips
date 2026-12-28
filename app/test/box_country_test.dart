import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/onboarding/onboarding_method_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A tip page builds a Finnish link for every Box. One from Denmark or Norway
/// would lead fans nowhere, so both of today's link fields refuse it.
const _box = '01234567-89ab-cdef-0123-456789abcdef';
const _foreign = [
  'https://qr.mobilepay.dk/box/$_box/pay-in',
  'https://qr.vipps.dk/box/$_box/pay-in',
  'https://qr.vipps.no/box/$_box/pay-in',
];
const _taken = [
  'https://qr.mobilepay.fi/box/$_box/pay-in',
  'https://qr.vipps.fi/box/$_box/pay-in',
  'https://qr.mobilepay.fi/box/$_box/pay-in Get the app: https://vipps.no',
  _box,
];
const _refusal = {
  'en': 'This Box is not from Finland. live.tips can only use a Box from '
      'Finland.',
  'fi': 'Tämä lipas ei ole Suomesta. live.tips voi käyttää vain suomalaista '
      'lipasta.',
};
const _save = {'en': 'Save', 'fi': 'Tallenna'};
const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'Solo Act',
  currency: 'eur',
  revolutUsername: 'foxy',
  createdAtMs: 1,
);

Future<ProviderContainer> _pump(
    WidgetTester tester, String language, Widget home,
    {RelayJar jar = _jar, FakeCallables? server}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final local = await seededStore(
    bandName: 'Solo Act',
    accountValues: {LocalStore.kRelayJarBase: jsonEncode(jar.toJson())},
  );
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore({
      '${SecureStore.kRelaySecretBase}_$kTestAccountId': 'secret',
    })),
    relayClientProvider
        .overrideWithValue(fakeRelayClient(server ?? FakeCallables())),
    initialApiKeyProvider.overrideWithValue(null),
  ]);
  addTearDown(container.dispose);
  container.read(onboardingDraftProvider.notifier).set(const OnboardingDraft(
        name: 'Solo Act',
        currency: 'eur',
        thankYouMessage: '',
        methods: {TipMethod.mobilepay, TipMethod.monzo},
      ));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      supportedLocales: const [Locale('en'), Locale('fi')],
      locale: Locale(language),
      theme: buildLightTheme(),
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
  // A table other than English is decoded in an isolate, which the test's own
  // clock never waits for.
  final save = find.text(_save[language]!);
  for (var i = 0; i < 100 && save.evaluate().isEmpty; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
  return container;
}

void main() {
  // The bundle keeps what an earlier test began to read, on a clock that no
  // longer runs.
  setUp(rootBundle.clear);

  for (final language in ['en', 'fi']) {
    testWidgets('$language: the setup refuses a Box from another country',
        (tester) async {
      final container = await _pump(tester, language,
          const OnboardingMethodScreen(method: TipMethod.mobilepay));
      for (final link in _foreign) {
        await tester.enterText(find.byType(TextField), link);
        await tester.pump();
        expect(find.text(_refusal[language]!), findsNothing);
        await tester.tap(find.text(_save[language]!));
        await tester.pumpAndSettle();
        expect(find.text(_refusal[language]!), findsOneWidget, reason: link);
        expect(container.read(onboardingDraftProvider)?.mobilepayBoxId ?? '',
            isEmpty);
      }
    });

    testWidgets('$language: Settings refuses a Box from another country',
        (tester) async {
      final container = await _pump(tester, language,
          const RelayMethodScreen(method: TipMethod.mobilepay));
      for (final link in _foreign) {
        await tester.enterText(find.byType(TextField), link);
        await tester.pump();
        expect(find.text(_refusal[language]!), findsNothing);
        await tester.tap(find.text(_save[language]!));
        await tester.pumpAndSettle();
        expect(find.text(_refusal[language]!), findsOneWidget, reason: link);
        expect(container.read(appStateProvider).relayJar?.mobilepayBoxId,
            isNull);
      }
    });
  }

  for (final link in _taken) {
    testWidgets('the setup takes $link', (tester) async {
      final container = await _pump(tester, 'en',
          const OnboardingMethodScreen(method: TipMethod.mobilepay));
      await tester.enterText(find.byType(TextField), link);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(container.read(onboardingDraftProvider)?.mobilepayBoxId, _box);
    });
  }

  testWidgets('Settings saves a stored Box again', (tester) async {
    final server = FakeCallables();
    final container = await _pump(
      tester,
      'en',
      const RelayMethodScreen(method: TipMethod.mobilepay),
      jar: _jar.copyWith(mobilepayBoxId: _box),
      server: server,
    );
    expect(find.text(_box), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text(_refusal['en']!), findsNothing);
    final methods = (server.argsFor('updateJarProfile')['profile']
        as Map)['methods'] as Map;
    expect(methods['mobilepayBoxId'], _box);
    expect(container.read(appStateProvider).relayJar?.mobilepayBoxId, _box);
  });
}
