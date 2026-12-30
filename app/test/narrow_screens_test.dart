import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/providers.dart';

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
}
