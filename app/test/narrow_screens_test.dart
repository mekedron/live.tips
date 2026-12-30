import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Texts that are loaded already, so that the first frame has them.
class _Loaded extends LocalizationsDelegate<AppLocalizations> {
  const _Loaded(this.texts);

  final AppLocalizations texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(texts);

  @override
  bool shouldReload(_Loaded old) => old.texts != texts;
}

/// TIP-32: Home and History on the narrowest phone, 320 px, in every language,
/// also with large text.
void main() {
  setUpAll(() async {
    for (final (family, files) in [
      ('Outfit', [for (var w = 4; w < 9; w++) 'Outfit-${w}00']),
      (
        'Noto Sans',
        ['NotoSans-Regular', 'NotoSans-500', 'NotoSans-600', 'NotoSans-Bold']
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
      }
      await loader.load();
    }
  });

  final now = DateTime.now();
  Tip tip(String id, {String? name, TipMethod method = TipMethod.stripe}) =>
      Tip(
        id: id,
        amountMinor: 123456,
        currency: 'eur',
        createdAt: now.subtract(const Duration(minutes: 5)),
        name: name,
        message: 'Encore, encore, encore!',
        method: method,
        verified: method == TipMethod.stripe,
        viaService: name != null,
      );
  LiveSession set(String id, Duration ago, {int banked = 0}) => LiveSession(
        id: id,
        startedAt: now.subtract(ago),
        currency: 'eur',
        goalMinor: 100000,
        tips: [tip('${id}_1', name: 'Bartholomew'), tip('${id}_2')],
      );

  Future<List<String>> show(
    WidgetTester tester,
    Widget screen, {
    required String language,
    required double scale,
    int goalMinor = 10000,
    String currency = 'eur',
    List<String> tabs = const [],
    NewFlow release = kNewFlow,
  }) async {
    final errors = <String>[];
    late ProviderContainer container;
    late AppLocalizations texts;
    await tester.runAsync(() async {
      texts = await AppLocalizations.load(Locale(language));
      final w = StripeWorld();
      final key = fakeKey('abcd');
      w.stripe.allow(key);
      final link = w.jar(w.stripe.addLink());
      final page = RelayJar(
        jarId: 'jar_1',
        tipUrl: 'https://live.tips/t/jar_1',
        artistName: 'The Midnight Foxes',
        currency: currency,
        revolutUsername: 'foxy',
        mobilepayBoxId: '12345',
        createdAtMs: 1,
      );
      final store = await seededStore(
        bandName: 'The Midnight Foxes of Bremen',
        accountValues: {
          LocalStore.kTipJarBase:
              jsonEncode({...link.toJson(), 'currency': currency}),
          LocalStore.kRelayJarBase: jsonEncode(page.toJson()),
          LocalStore.kRelayHistoryBase: jsonEncode([
            tip('r1', name: 'Bartholomew', method: TipMethod.revolut).toJson(),
            tip('r2', method: TipMethod.mobilepay).toJson(),
          ]),
        },
      );
      await store.saveBandSettings(
          kTestAccountId,
          BandSettings(
            lastGoalMinor: goalMinor,
            songRequests: const SongRequestSettings(enabled: true),
          ));
      for (final (id, ago) in [('a', 50), ('b', 2)]) {
        final past = set(id, Duration(hours: ago));
        await store.appendSessionToHistory(kTestAccountId,
            past..endedAt = past.startedAt.add(const Duration(hours: 1)));
      }
      await store.saveActiveSession(
          kTestAccountId, set('cut', const Duration(minutes: 40)), null);
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(key),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        newFlowReleaseProvider.overrideWithValue(release),
      ]);
    });
    final old = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.toString();
      errors.add([
        RegExp(r'overflowed by [^.]*').firstMatch(text)?.group(0) ??
            details.exceptionAsString().split('\n').first,
        RegExp(r'[a-z_]+\.dart:\d+').firstMatch(
                text.substring(text.indexOf('error-causing').clamp(0, text.length)))
            ?.group(0),
      ].join(' at '));
    };
    try {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: [_Loaded(texts), ...kTestL10nDelegates.skip(1)],
          supportedLocales: kSupportedLocales,
          locale: Locale(language),
          theme: buildLightTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(body: screen),
        ),
      ));
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 30));
        await tester.pump(const Duration(milliseconds: 200));
      }
      for (final tab in tabs) {
        await tester.tap(find.text(tab.startsWith('history.') ? texts.t(tab) : tab).last);
        for (var i = 0; i < 2; i++) {
          await tester.runAsync(() => pumpEventQueue(times: 30));
          await tester.pump(const Duration(milliseconds: 200));
        }
      }
    } finally {
      FlutterError.onError = old;
    }
    addTearDown(container.dispose);
    return errors;
  }

  void narrow(WidgetTester tester) {
    // Long enough to build every card.
    tester.view
      ..physicalSize = const Size(320, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final scale in [1.0, 1.5]) {
    testWidgets('Home and History fit at 320 px, text $scale', (tester) async {
      narrow(tester);
      final errors = <String>[];
      for (final locale in kAppLocales) {
        for (final (name, screen, tabs) in [
          ('Home', const HomeScreen(), const <String>[]),
          ('History', const HistoryScreen(), const ['Stripe', 'Revolut']),
        ]) {
          final found = await show(tester, screen,
              language: locale.code, scale: scale, tabs: tabs);
          errors.addAll(
              {for (final e in found) '${locale.code} $name: $e'});
          await tester.pumpWidget(const SizedBox());
        }
      }
      expect(errors, isEmpty);
    });

    testWidgets('the quick steps in forint fit on Home, text $scale',
        (tester) async {
      narrow(tester);
      for (final locale in kAppLocales) {
        final errors = await show(tester, const HomeScreen(),
            language: locale.code,
            scale: scale,
            goalMinor: 4000000,
            currency: 'huf');
        expect(errors, isEmpty, reason: locale.code);
        for (final step in ['+20,000', '+40,000', '×2']) {
          final button = tester.getRect(find.text(step));
          expect((button.left >= 0, button.right <= 320), (true, true),
              reason: '${locale.code} $step');
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    for (final goal in [10000, 12345600]) {
      testWidgets('the goal $goal is easy to read, text $scale',
          (tester) async {
        narrow(tester);
        await show(tester, const HomeScreen(),
            language: 'el', scale: scale, goalMinor: goal);
        final amount = find.byWidgetPredicate(
            (w) => w is Text && w.style?.fontSize == 40);
        expect(amount, findsOneWidget);
        final box = tester.renderObject<RenderBox>(amount);
        final height = tester.getRect(amount).height;
        // How much of its size the amount keeps.
        expect(height / box.size.height, greaterThan(goal == 10000 ? .99 : .5));
      });
    }
  }

  /// Whether [word] stands on one line of the text [paragraph].
  bool whole(RenderParagraph paragraph, String word) {
    final at = paragraph.text.toPlainText().indexOf(word);
    expect(at, isNonNegative, reason: word);
    final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + word.length));
    return boxes.isNotEmpty &&
        boxes.every((box) => box.top == boxes.first.top);
  }

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    testWidgets('an amount never breaks at 320 px, text $scale',
        (tester) async {
      narrow(tester);
      final broken = <String>[];
      for (final locale in kAppLocales) {
        await show(tester, const TipPageScreen(),
            language: locale.code, scale: scale);
        final row = tester.renderObject<RenderParagraph>(find.descendant(
            of: find.text('€2 · €5 · €10'), matching: find.byType(RichText)));
        for (final amount in ['€2', '€5', '€10']) {
          if (!whole(row, amount)) broken.add('${locale.code} $amount');
        }
        // Two lines at most, never one amount under another.
        final lines = {
          for (final amount in ['€2', '€5', '€10'])
            row
                .getOffsetForCaret(
                    TextPosition(
                        offset: row.text.toPlainText().indexOf(amount)),
                    Rect.zero)
                .dy
        };
        if (lines.length > 2) broken.add('${locale.code} ${lines.length} lines');
        await tester.pumpWidget(const SizedBox());
      }
      expect(broken, isEmpty);
    });

    testWidgets('a value of one word never breaks, text $scale',
        (tester) async {
      const values = ['€100', '€1,000', '@midnightfoxes'];
      final broken = <String>[];
      for (final locale in kAppLocales) {
        final texts = (await tester
            .runAsync(() => AppLocalizations.load(locale.locale)))!;
        // The rows of a phone of 320 and of 390 px.
        for (final width in [248.0, 318.0]) {
          await tester.pumpWidget(MaterialApp(
            theme: buildLightTheme(),
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Column(children: [
                        for (final value in values)
                          LtRow(
                            // Like "Revolut": the row with the least room.
                            connected: true,
                            icon: Icons.sell_rounded,
                            title: texts.t('settings.stage.capacity_title'),
                            value: value,
                            chevron: true,
                          ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ));
          for (final value in values) {
            final text = tester.renderObject<RenderParagraph>(find.descendant(
                of: find.text(value), matching: find.byType(RichText)));
            if (!whole(text, value) || text.textScaler.scale(1) < 1) {
              broken.add('${locale.code} $width $value');
            }
          }
        }
      }
      expect(broken, isEmpty);
    });

    testWidgets('the choices of a row leave room for its words, text $scale',
        (tester) async {
      narrow(tester);
      final faults = <String>[];
      for (final locale in kAppLocales) {
        faults.addAll([
          for (final e in await show(tester, const SettingsScreen(),
              language: locale.code, scale: scale))
            '${locale.code} $e'
        ]);
        final row = find.ancestor(
            of: find.text('15s'), matching: find.byType(LtRow));
        final title = tester.widget<LtRow>(row).title;
        final text = tester.renderObject<RenderParagraph>(find.descendant(
            of: find.text(title), matching: find.byType(RichText)));
        for (final word in title.split(' ')) {
          final painter = TextPainter(
              text: TextSpan(text: word, style: text.text.style),
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.linear(scale))
            ..layout();
          // What the words have with nothing beside them.
          final room = tester.getSize(row).width - 36;
          if (painter.width <= room && !whole(text, word)) {
            faults.add('${locale.code} "$word" breaks');
          }
          painter.dispose();
        }
        await tester.pumpWidget(const SizedBox());
      }
      expect(faults, isEmpty);
    });

    testWidgets('the test badge leaves room for its row at 320 px, text $scale',
        (tester) async {
      narrow(tester);
      final faults = <String>[];
      for (final (name, screen, release) in [
        ('Tip page', const TipPageScreen(), NewFlow.everyone),
        ('Settings', const SettingsScreen(), NewFlow.off),
        ('Key', const StripeKeyScreen(), NewFlow.off),
      ]) {
        for (final locale in kAppLocales) {
          await show(tester, screen,
              language: locale.code, scale: scale, release: release);
          final badge = find.byType(StatusPill);
          final row = find.ancestor(of: badge, matching: find.byType(LtRow));
          final card = tester.getRect(row);
          for (final part in find
              .descendant(of: row, matching: find.byType(RichText))
              .evaluate()) {
            final box = part.renderObject! as RenderBox;
            final right = box.localToGlobal(box.size.topRight(Offset.zero)).dx;
            if (right > card.right + .01) {
              faults.add('${locale.code} $name: too wide');
            }
          }
          if (screen is! StripeKeyScreen) {
            final title = tester.renderObject<RenderParagraph>(find.descendant(
                of: find.descendant(of: row, matching: find.text('Stripe')),
                matching: find.byType(RichText)));
            if (!whole(title, 'Stripe')) {
              faults.add('${locale.code} $name: "Stripe" breaks');
            }
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
      expect(faults, isEmpty);
    });
  }

  testWidgets('a value and a badge that fit stay beside their titles',
      (tester) async {
    tester.view
      ..physicalSize = const Size(390, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, const TipPageScreen(),
        language: 'en', scale: 1, release: NewFlow.everyone);
    for (final (title, side) in [
      ('Song requests', find.text('On')),
      ('Stripe', find.byType(StatusPill)),
    ]) {
      final words = tester.getRect(find.text(title));
      expect(tester.getRect(side).left, greaterThan(words.right));
      expect(tester.getCenter(side).dy, closeTo(words.center.dy, 1));
    }
  });

  testWidgets('choices stand beside a short title and can be tapped below one',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (width, below) in [(390.0, false), (320.0, true)]) {
      tester.view.physicalSize = Size(width, 3000);
      await show(tester, const SettingsScreen(), language: 'de', scale: 1);
      final row =
          find.ancestor(of: find.text('8s'), matching: find.byType(LtRow));
      final title =
          tester.getRect(find.text(tester.widget<LtRow>(row).title));
      final chip = tester.getRect(find.text('2s'));
      expect(chip.top > title.bottom, below, reason: '$width');
      expect(chip.left > title.right, !below, reason: '$width');
      await tester.tap(find.text('8s'));
      await tester.pump();
      expect(tester.widget<LtRow>(row).chips!.selected, 8);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('the words of the bottom bar can be read at $width px',
        (tester) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final faults = <String>[];
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in kAppLocales) {
          await show(tester, const AppShell(),
              language: locale.code, scale: scale);
          final bar = tester.widget<Scaffold>(find
              .ancestor(
                  of: find.byIcon(Icons.settings_outlined),
                  matching: find.byType(Scaffold))
              .first);
          final inBar = find.byWidget(bar.bottomNavigationBar!);
          final box = tester.getRect(inBar);
          final where = '${locale.code} $scale';
          // Its height of always, and the line above it.
          if (scale == 1 && box.height != 69) faults.add('$where ${box.height}');
          final words = find.descendant(
              of: inBar, matching: find.byType(RichText));
          for (final element in words.evaluate()) {
            final text = element.renderObject! as RenderParagraph;
            final word = text.text.toPlainText();
            if ((element.widget as RichText).text.style?.fontFamily !=
                kFontOutfit) {
              continue; // An icon.
            }
            final at = text.localToGlobal(Offset.zero) & text.size;
            final size = text.textScaler.scale(11);
            if (scale > 1 && !whole(text, word)) {
              faults.add('$where "$word" breaks');
            }
            if (at.top < box.top || at.bottom > box.bottom) {
              faults.add('$where "$word" is cut off');
            }
            // The fonts of the app have no Greek and Cyrillic letters, so a
            // test measures wide boxes instead.
            final drawn = !const ['el', 'ru', 'uk'].contains(locale.code);
            if (scale == 1 ? size != 11 : drawn && size < 11) {
              faults.add('$where "$word" has size $size');
            }
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
      expect(faults, isEmpty);
    });
  }
}
