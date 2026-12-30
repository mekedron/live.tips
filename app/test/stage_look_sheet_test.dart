import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/settings/stage_settings_section.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';

Future<LocalStore> _pump(
  WidgetTester tester, {
  required String currency,
  StageSettings stage = const StageSettings(vessel: JarVessel.jar1),
  double width = 800,
  AppLocalizations? strings,
  LiveSessionController Function()? live,
}) async {
  // Tall enough for every row, and wide: the test font is wider than ours.
  await tester.binding.setSurfaceSize(Size(width, 1800));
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
      key: UniqueKey(),
      overrides: [
        if (live != null) liveSessionProvider.overrideWith(live),
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(SecureStore()),
        initialApiKeyProvider.overrideWithValue('rk_test_0123456789abcd'),
      ],
      child: MaterialApp(
        localizationsDelegates: [
          if (strings != null) _Strings(strings),
          ...kTestL10nDelegates,
        ],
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
  const notes = 'Banknotes';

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

  testWidgets('the second set is in the lists', (tester) async {
    final store = await _pump(tester, currency: 'usd');

    await tester.tap(find.text('Scene'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tavern by torchlight'), 100,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.text('Tavern by torchlight'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tavern by torchlight'));
    await tester.pumpAndSettle();
    expect(store.readSettings().stage.scene, JarScene.tavern);

    for (final (name, vessel) in const [
      ('Guitar case', JarVessel.guitarCase),
      ('Cauldron', JarVessel.cauldron),
      ('Treasure chest', JarVessel.chest),
    ]) {
      await tester.tap(find.text('Vessel'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(name), 100,
          scrollable: find.byType(Scrollable).last);
      await tester.ensureVisible(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(store.readSettings().stage.vessel, vessel);
    }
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

  testWidgets('the amount that fills the vessel is saved with its currency, '
      'and does not count in another one', (tester) async {
    final store = await _pump(tester,
        currency: 'huf',
        stage: const StageSettings(
            capacityOverrideMinor: 11000, capacityCurrency: 'eur'));
    expect(find.text('Ft40,000'), findsOneWidget);
    await tester.tap(find.text('Vessel capacity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('×2'));
    await tester.tap(find.byType(LtPrimaryButton));
    await tester.pumpAndSettle();
    final stage = store.readSettings().stage;
    expect(stage.capacityOverrideMinor, 80000 * 100);
    expect(stage.capacityCurrency, 'huf');
    expect(find.text('Ft80,000'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a vessel can hold more than one tip may be', (tester) async {
    final store = await _pump(tester,
        currency: 'huf', stage: const StageSettings());
    await tester.tap(find.text('Vessel capacity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2000000');
    await tester.tap(find.byType(LtPrimaryButton));
    await tester.pumpAndSettle();
    expect(store.readSettings().stage.capacityOverrideMinor, 2000000 * 100);
    await tester.pump(const Duration(seconds: 1));
  });

  group('two devices in one set', () {
    late _Live live;

    // This screen still shows [here], the newest settings are [there], and the
    // set already counts with [there]'s size.
    Future<LocalStore> pump(WidgetTester tester, StageSettings here,
        StageSettings there, int capacityMinor) async {
      live = _Live(capacityMinor);
      final store = await _pump(tester,
          currency: 'usd', stage: here, live: () => live);
      await store.saveSettings(AppSettings(stage: there));
      return store;
    }

    Finder switchOf(String title) => find.descendant(
        of: find
            .ancestor(of: find.text(title), matching: find.byType(LtRow))
            .first,
        matching: find.byType(Switch));

    for (final (here, there, minor) in const [
      (JarVessel.hat, JarVessel.jar1, 25000),
      (JarVessel.jar1, JarVessel.mug, 10000),
    ]) {
      testWidgets('"Coin sounds" leaves ${there.name} at its size', (
        tester,
      ) async {
        final store = await pump(tester, StageSettings(vessel: here),
            StageSettings(vessel: there), minor);
        await tester.tap(switchOf('Coin sounds'));
        await tester.pumpAndSettle();
        expect(store.readSettings().stage.soundEnabled, isTrue);
        expect(store.readSettings().stage.vessel, there);
        expect(live.edits, isEmpty);
      });
    }

    testWidgets('a picked vessel brings its size', (tester) async {
      await pump(tester, const StageSettings(vessel: JarVessel.hat),
          const StageSettings(vessel: JarVessel.jar1), 25000);
      await tester.tap(find.text('Vessel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beer mug — 0.5 L'));
      await tester.pumpAndSettle();
      expect(live.edits, [10000]);
    });

    testWidgets('the vessel this screen still shows can be picked again', (
      tester,
    ) async {
      final store = await pump(
          tester,
          const StageSettings(vessel: JarVessel.hat),
          const StageSettings(vessel: JarVessel.jar1),
          25000);
      await tester.tap(find.text('Vessel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hat with a feather'));
      await tester.pumpAndSettle();
      expect(store.readSettings().stage.vessel, JarVessel.hat);
      expect(live.edits, [10000]);
    });
  });

  group('a set in forint that an older app started with a mug of 100', () {
    late _Live live;

    Future<void> pump(WidgetTester tester) async {
      live = _Live(10000, 'huf');
      await _pump(tester,
          currency: 'huf',
          stage: const StageSettings(vessel: JarVessel.mug),
          live: () => live);
    }

    Future<void> pick(WidgetTester tester, String row, String value) async {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.text(value).last);
      await tester.pumpAndSettle();
    }

    testWidgets('keeps its size when the colours or the scene change', (
      tester,
    ) async {
      await pump(tester);
      await pick(tester, 'Theme', 'Nord Sky');
      await pick(tester, 'Scene', 'Irish pub');
      expect(live.edits, isEmpty);
    });

    testWidgets('keeps its size when the same mug is picked again', (
      tester,
    ) async {
      await pump(tester);
      await pick(tester, 'Vessel', 'Beer mug — 0.5 L');
      expect(live.edits, isEmpty);
    });

    testWidgets('gets the size of another vessel', (tester) async {
      await pump(tester);
      await pick(tester, 'Vessel', 'Tin can — 0.3 L');
      expect(live.edits, [20000 * 100]);
    });

    testWidgets('gets the amount the artist saves', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Vessel capacity'));
      await tester.pumpAndSettle();
      expect(find.text('40000'), findsOneWidget);
      for (final step in ['+400', '+2,000', '+4,000']) {
        await tester.tap(find.text(step));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byType(LtPrimaryButton));
      await tester.pumpAndSettle();
      expect(live.edits, [46400 * 100]);
      // The sheet lets go of its text field a second later.
      await tester.pump(const Duration(seconds: 1));
    });
  });

  // 360 px less the padding of the sheet, and of the card in the settings.
  for (final locale in kAppLocales) {
    testWidgets('narrow phone, ${locale.code}: no title breaks inside a word',
        (tester) async {
      await tester.runAsync(_loadFonts);
      final strings = AppLocalizations(Locale(locale.code), {
        for (final e in (jsonDecode(
                    File('assets/i18n/${locale.code}.json').readAsStringSync())
                as Map<String, dynamic>)
            .entries)
          e.key: '${e.value}',
      });
      int length(String key) => strings.t(key).length;
      final scenes = [...JarScene.values]..sort((a, b) =>
          length('enum.scene.${b.wire}') - length('enum.scene.${a.wire}'));
      final vessels = [...JarVessel.selectable]..sort((a, b) =>
          length('enum.vessel.${b.wire}') - length('enum.vessel.${a.wire}'));

      for (final vessel in {vessels.first, JarVessel.auto}) {
        await _pump(tester,
            currency: 'usd',
            stage: StageSettings(vessel: vessel, scene: scenes.first),
            width: 312,
            strings: strings);
        for (final row in tester.widgetList<LtRow>(find.byType(LtRow))) {
          final inRow = find.descendant(
              of: find.byWidget(row), matching: find.byType(RichText));
          for (final text in tester.renderObjectList<RenderParagraph>(inRow)) {
            final shown = text.text.toPlainText();
            if (shown == row.title) {
              expect(
                  text.size.width,
                  greaterThanOrEqualTo(
                      text.getMinIntrinsicWidth(double.infinity)),
                  reason: shown);
            }
            if (shown == row.value) {
              final line = text.getFullHeightForCaret(
                  const TextPosition(offset: 0));
              // "Auto — fits your goal · Beer mug — 0.5 L" is two names.
              final isAuto = shown.contains(' · ') &&
                  vessel == JarVessel.auto;
              expect((text.size.height / line).round(),
                  lessThanOrEqualTo(isAuto ? 3 : 2),
                  reason: shown);
            }
          }
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}

class _Live extends LiveSessionController {
  _Live(this._capacityMinor, [this._currency = 'usd']);

  final int _capacityMinor;
  final String _currency;
  final edits = <int>[];

  @override
  LiveState? build() => LiveState(
        session: LiveSession(
          id: 'ses_1',
          startedAt: DateTime(2026),
          currency: _currency,
          goalMinor: 10000,
          capacityMinor: _capacityMinor,
        ),
      );

  @override
  void editCapacity(int capacityMinor) => edits.add(capacityMinor);
}

class _Strings extends LocalizationsDelegate<AppLocalizations> {
  const _Strings(this.strings);

  final AppLocalizations strings;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(strings);

  @override
  bool shouldReload(_Strings old) => old.strings != strings;
}

/// The real fonts: the one of the tests is much wider.
Future<void> _loadFonts() async {
  final loader = FontLoader('Noto Sans');
  for (final file in ['NotoSans-Regular', 'NotoSans-600']) {
    loader.addFont(File('assets/fonts/$file.ttf')
        .readAsBytes()
        .then((bytes) => ByteData.sublistView(bytes)));
  }
  await loader.load();
}
