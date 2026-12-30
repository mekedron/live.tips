import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/widgets/goal_editor.dart';

import 'helpers.dart';

/// The sheet that asks for one amount: the goal, the price of a song.
void main() {
  int? saved;

  Future<void> open(
    WidgetTester tester, {
    String currency = 'eur',
    AppLocalizations? strings,
    double width = 390,
    String? save,
  }) async {
    saved = null;
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      key: UniqueKey(),
      localizationsDelegates: [
        _Strings(strings ?? _of('en')),
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      theme: buildLightTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await showGoalEditorSheet(
              context,
              initialMinor: 10000,
              currency: currency,
              saveLabel: save,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(TextField))).pop();
    await tester.pumpAndSettle();
    // The sheet lets go of its field a second after it closed.
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (currency, chips) in [
    ('eur', ['+50', '+100', '+200']),
    ('huf', ['+20,000', '+40,000', '+80,000']),
    ('sek', ['+500', '+1,000', '+2,000']),
  ]) {
    testWidgets('the steps are usual amounts in $currency', (tester) async {
      await open(tester, currency: currency);
      for (final chip in [...chips, '×2']) {
        expect(find.text(chip), findsOneWidget);
      }
      await tester.tap(find.text(chips.first));
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(saved, 10000 + int.parse(chips.first.replaceAll(',', '')) * 100);
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('the field stays without separators, where a comma marks the '
      'cents', (tester) async {
    await open(tester, currency: 'huf');
    await tester.tap(find.text('+20,000'));
    await tester.pumpAndSettle();
    expect(find.text('20100'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the limits in the message are written like the goal',
      (tester) async {
    for (final (currency, max) in [
      ('huf', 'Ft100,000,000'),
      ('eur', '€1,000,000'),
      ('jpy', '¥100,000,000'),
    ]) {
      await open(tester, currency: currency);
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(find.textContaining(max), findsOneWidget);
      await close(tester);
    }
  });

  testWidgets('a problem stays at the field until the amount changes',
      (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '0.50');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_error(tester), startsWith('Enter an amount from €1'));
    expect(saved, isNull);

    await tester.enterText(find.byType(TextField), '7');
    await tester.pumpAndSettle();
    expect(_error(tester), isNull);
    await tester.tap(find.text('+50'));
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    expect(saved, 5700);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final (currency, typed, minor) in [
    ('huf', '20,000', null),
    ('huf', '20.000', null),
    ('jpy', '20,000', null),
    ('eur', '1,000', null),
    ('eur', '12,50', 1250),
    ('eur', '12.5', 1250),
    ('huf', '20 000', 2000000),
    ('jpy', '20000', 20000),
  ]) {
    testWidgets('"$typed" in $currency is ${minor ?? 'no amount'}',
        (tester) async {
      await open(tester, currency: currency);
      await tester.enterText(find.byType(TextField), typed);
      if (minor == null) {
        // A step must not go on from another number either.
        await tester.tap(find.text('×2'));
        await tester.pumpAndSettle();
        expect(find.text(typed), findsOneWidget);
        expect(_error(tester), isNotNull);
      }
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(saved, minor);
      if (minor == null) {
        expect(_error(tester), isNotNull);
        await close(tester);
      }
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final (currency, typed, minor) in [
    ('eur', '15000', 1500000),
    ('huf', '2000000', 200000000),
  ]) {
    testWidgets('a goal of $typed in $currency can be saved, and doubled',
        (tester) async {
      for (final doubled in [false, true]) {
        await open(tester, currency: currency);
        await tester.enterText(find.byType(TextField), typed);
        if (doubled) await tester.tap(find.text('×2'));
        await tester.tap(find.text('Save goal'));
        await tester.pumpAndSettle();
        expect(saved, doubled ? minor * 2 : minor);
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }

  for (final (currency, most) in [('eur', 1000000), ('huf', 100000000)]) {
    testWidgets('the largest goal in $currency is $most', (tester) async {
      await open(tester, currency: currency);
      await tester.enterText(find.byType(TextField), '${most + 1}');
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(saved, isNull);
      expect(_error(tester), isNotNull);
      await tester.enterText(find.byType(TextField), '$most');
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(saved, most * 100);
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('an empty field: a step goes on from the amount before',
      (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('+50'));
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    expect(saved, 15000);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final (language, currency, example) in [
    ('en', 'eur', '2.50'),
    ('de', 'eur', '2,50'),
    ('en', 'huf', '1000'),
    ('hu', 'huf', '1000'),
    ('en', 'sek', '25'),
  ]) {
    testWidgets('the example for $currency in $language is $example',
        (tester) async {
      await open(tester,
          currency: currency,
          strings: _of(language));
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text(_of(language).t('widgets.goal_editor.save_goal')));
      await tester.pumpAndSettle();
      final error = _error(tester)!;
      expect(error, matches('\\D${RegExp.escape(example)}(\\D|\$)'));
      expect(error, isNot(contains('{')));
      await close(tester);
    });
  }

  for (final locale in kAppLocales) {
    testWidgets('narrow phone, ${locale.code}: everything fits',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      final strings = _of(locale.code);
      for (final key in [
        'widgets.goal_editor.save_goal',
        'settings.requests.save_price',
      ]) {
        await open(tester,
            currency: 'huf',
            width: 320,
            strings: strings,
            save: strings.t(key));
        final label = find.text(strings.t(key));
        await tester.enterText(find.byType(TextField), '');
        await tester.tap(label);
        await tester.pumpAndSettle();
        final text = tester.renderObject<RenderBox>(find.descendant(
            of: label, matching: find.byType(RichText)));
        expect(text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
            reason: strings.t(key));
        expect(tester.takeException(), isNull);
        await close(tester);
      }
    });
  }
}

String? _error(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).decoration!.errorText;

AppLocalizations _of(String code) => AppLocalizations(Locale(code), {
      for (final e in (jsonDecode(
                  File('assets/i18n/$code.json').readAsStringSync())
              as Map<String, dynamic>)
          .entries)
        e.key: '${e.value}',
    });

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
