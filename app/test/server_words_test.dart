import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/way_field_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// TIP-31: what live.tips answers in English is for the log. The artist reads
/// what it means, in their own language.
void main() {
  late FakeCallables calls;

  /// The page that adds Revolut, after one tap on its button.
  Future<void> add(
    WidgetTester tester, {
    FakeFunctionsException? answer,
    String name = 'The Midnight Foxes',
    String language = 'en',
    bool newFlow = false,
  }) async {
    calls = FakeCallables({
      'createJar': (_) => answer != null
          ? throw answer
          : {
              'jarId': 'jar_new',
              'secret': 'newsecret',
              'tipUrl': 'https://live.tips/t/jar_new',
            },
    });
    tester.view
      ..physicalSize = const Size(600, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await seededStore(bandName: name);
    // Another language comes from a file.
    await tester.runAsync(() => AppLocalizations.load(Locale(language)));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        relayClientProvider.overrideWithValue(fakeRelayClient(calls)),
        newFlowReleaseProvider
            .overrideWithValue(newFlow ? NewFlow.everyone : NewFlow.off),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        supportedLocales: kSupportedLocales,
        locale: Locale(language),
        theme: buildLightTheme(),
        home: newFlow
            ? const WayFieldScreen(way: TipMethod.revolut, add: true)
            : const RelayMethodScreen(method: TipMethod.revolut),
      ),
    ));
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'foxy');
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is ButtonStyleButton).last);
    await tester.pumpAndSettle();
  }

  testWidgets('live.tips refuses: no word of its answer', (tester) async {
    await add(tester,
        answer: FakeFunctionsException('invalid-argument', 'artistName bad'));
    expect(calls.calls, isNotEmpty);
    expect(find.textContaining('artistName'), findsNothing);
    expect(
        find.text(
            'live.tips could not do this right now. Try again in a moment.'),
        findsOneWidget);
  });

  testWidgets('nothing reaches live.tips: check the network', (tester) async {
    await add(tester,
        answer: FakeFunctionsException('unavailable', 'socket closed'));
    expect(find.textContaining('socket'), findsNothing);
    expect(find.text('No connection. Check the network and try again.'),
        findsOneWidget);
  });

  testWidgets('in Finnish it is in Finnish', (tester) async {
    await add(tester,
        language: 'fi',
        answer: FakeFunctionsException('invalid-argument', 'artistName bad'));
    expect(
        find.text(
            'live.tips ei voinut tehdä tätä juuri nyt. Yritä hetken kuluttua uudelleen.'),
        findsOneWidget);
  });

  for (final newFlow in [false, true]) {
    testWidgets(
        'a profile without a name is asked for one, flow '
        '${newFlow ? 'on' : 'off'}', (tester) async {
      await add(tester, name: '', newFlow: newFlow);
      expect(calls.calls, isEmpty);
      expect(find.text('Add your artist or band name — fans will see it.'),
          findsOneWidget);
      await tester.ensureVisible(find.text('Artist or band name'));
      await tester.tap(find.text('Artist or band name'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountDetailsScreen), findsOneWidget);
      final page = tester.element(find.byType(AccountDetailsScreen));
      final app = ProviderScope.containerOf(page);
      await app.read(appStateProvider.notifier).renameBand(
          app.read(accountDataRepositoryProvider), kTestAccountId, 'Luna Ray');
      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(find.text('Add your artist or band name — fans will see it.'),
          findsNothing);
    });
  }

  test('every language has these texts, and none has a place for a reason', () {
    final files = Directory('assets/i18n')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.json'))
        .toList();
    expect(files, hasLength(20));
    for (final file in files) {
      final texts = jsonDecode(file.readAsStringSync()) as Map;
      for (final key in [
        'account.profile_upload.failed',
        'settings.account_details.error_name_required',
        'settings.account_details.name_label',
        'settings.error_server',
        'stripe.error.no_connection',
      ]) {
        expect(texts[key], isNotNull, reason: '$key in ${file.path}');
        expect(texts[key], isNot(contains('{')),
            reason: '$key in ${file.path}');
      }
    }
  });
}
