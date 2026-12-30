import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/fan_view/fan_frame.dart';
import 'package:live_tips/features/fan_view/fan_view_page.dart';
import 'package:live_tips/features/fan_view/fan_view_screen.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stage_look_screen.dart';
import 'package:live_tips/features/settings/stage_preview_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/stripe/stripe_widgets.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';

/// "Your tip page", what fans see of it, and the stage screen: the three
/// screens the new flow opens from Home.
void main() {
  const tipJar = TipJar(
    productId: 'prod_1',
    priceId: 'price_1',
    paymentLinkId: 'plink_1',
    url: 'https://buy.stripe.com/test_tippage',
    currency: 'eur',
    displayName: 'The Midnight Foxes',
    livemode: false,
  );
  const page = RelayJar(
    jarId: 'jar_1',
    tipUrl: 'https://tip.live.tips/t/jar_1',
    artistName: 'The Midnight Foxes',
    currency: 'eur',
    revolutUsername: 'foxy',
    createdAtMs: 1,
  );
  const songs = SongRequestSettings(
    enabled: true,
    currency: 'eur',
    methods: ['revolut', 'stripe'],
    songs: [
      SongEntry(id: 's1', title: '</script><b>Train'),
      SongEntry(
        id: 's2',
        title: 'Paper Boats',
        stripe: StripeSongLink(
          productId: 'prod_s',
          priceId: 'price_s',
          paymentLinkId: 'plink_s',
          url: 'https://buy.stripe.com/test_song',
          priceMinor: 500,
          currency: 'eur',
          title: 'Paper Boats',
        ),
      ),
    ],
  );

  late LocalStore store;
  late List<({Key key, String html, void Function(String) say})> frames;

  AppState app(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(appStateProvider);

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    bool cards = false,
    bool revolut = false,
    bool demo = false,
    BandSettings band = const BandSettings(),
    StageSettings? stage,
    NewFlow release = NewFlow.everyone,
    bool webView = true,
    Future<String> Function()? file,
    bool dark = false,
    Size size = const Size(700, 1800),
    AppLocalizations? texts,
    double text = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue =
        dark ? Brightness.dark : Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    frames = [];
    store = await seededStore(accountValues: {
      if (cards) LocalStore.kTipJarBase: jsonEncode(tipJar.toJson()),
      if (revolut) LocalStore.kRelayJarBase: jsonEncode(page.toJson()),
    });
    await store.saveBandSettings(kTestAccountId, band);
    if (stage != null) await store.saveSettings(AppSettings(stage: stage));
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore({
          if (revolut) 'relay_jar_secret_$kTestAccountId': 'sec',
        })),
        relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables({}))),
        if (revolut) initialRelaySecretProvider.overrideWithValue('sec'),
        initialApiKeyProvider
            .overrideWithValue(cards ? 'rk_${'test'}_0123456789abcd' : null),
        newFlowReleaseProvider.overrideWithValue(release),
        stageCapabilityProvider.overrideWithValue(webView),
        if (file != null) fanPageProvider.overrideWith((ref) => file()),
        fanFrameProvider.overrideWithValue(
            ({required key, required html, required onMessage}) {
          if (frames.isEmpty || frames.last.key != key) {
            frames.add((key: key, html: html, say: onMessage));
          }
          return SizedBox.expand(key: key);
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: [
          if (texts != null) _Loaded(texts),
          ...kTestL10nDelegates,
        ],
        supportedLocales: [for (final l in kAppLocales) l.locale],
        locale: texts?.locale ?? const Locale('en'),
        theme: buildLightTheme(),
        home: Scaffold(body: home),
      ),
    ));
    if (demo) {
      ProviderScope.containerOf(tester.element(find.byType(Scaffold)))
          .read(appStateProvider.notifier)
          .enterDemo();
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  /// [row] leads to [screen], and back.
  Future<void> leads(WidgetTester tester, String row, Type screen) async {
    await tap(tester, find.text(row));
    expect(find.byType(screen), findsOneWidget, reason: row);
    Navigator.of(tester.element(find.byType(screen))).pop();
    await tester.pumpAndSettle();
  }

  /// Opens the fan view from Home. Its page is read from a real file.
  Future<void> look(WidgetTester tester) async {
    await tap(tester, find.text('See it as a fan'));
    for (var i = 0; i < 50 && frames.isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  Map<String, dynamic> dataIn(String html) => jsonDecode(RegExp(
          r'<script type="application/json" id="data">(.*)</script>\n')
      .firstMatch(html)![1]!) as Map<String, dynamic>;

  group('every setting of today is reached', () {
    for (final from in ['Home', 'Settings']) {
      Future<void> open(WidgetTester tester,
          {bool cards = false, bool revolut = false}) async {
        await show(tester,
            from == 'Home' ? const HomeScreen() : const SettingsScreen(),
            cards: cards, revolut: revolut);
        await tap(
            tester, find.text(from == 'Home' ? 'Edit' : 'Your tip page'));
        expect(find.byType(TipPageScreen), findsOneWidget);
      }

      testWidgets('from $from, with both', (tester) async {
        await open(tester, cards: true, revolut: true);
        await leads(tester, 'Stripe', StripeKeyScreen);
        await leads(tester, 'Revolut', RelayMethodScreen);
        await leads(tester, 'Add a way to get tipped', AddWayScreen);
        await leads(tester, 'Suggested amounts', SuggestedAmountsScreen);
        await leads(tester, 'Song requests', SongRequestsScreen);
        expect(find.text('@foxy'), findsOneWidget);
        expect(find.text('€2 · €5 · €10'), findsOneWidget);
        expect(find.text('Off'), findsOneWidget);
        expect(find.text('New tip page link'), findsOneWidget);
        expect(find.text('Fans see no amounts and no songs.'), findsNothing);

        await tap(tester, find.text('Cards only'));
        expect(app(tester).effectiveQrMode, QrMode.stripe);
        expect(store.readBandSettings(kTestAccountId).qrMode, QrMode.stripe);
        expect(find.text('Fans see no amounts and no songs.'), findsOneWidget);
        await leads(tester, 'Create new tip link', JarSetupScreen);
        await leads(tester, 'Suggested amounts', SuggestedAmountsScreen);
        await leads(tester, 'Song requests', SongRequestsScreen);
        await tap(tester, find.text('All methods'));
        expect(app(tester).effectiveQrMode, QrMode.connected);
      });

      testWidgets('from $from, with Revolut alone', (tester) async {
        await open(tester, revolut: true);
        await leads(tester, 'Revolut', RelayMethodScreen);
        await leads(tester, 'Suggested amounts', SuggestedAmountsScreen);
        await leads(tester, 'Song requests', SongRequestsScreen);
        expect(find.text('New tip page link'), findsOneWidget);
        expect(find.text('Cards only'), findsNothing);
        expect(find.text('Stripe'), findsNothing);
      });

      testWidgets('from $from, with Stripe alone', (tester) async {
        await open(tester, cards: true);
        await leads(tester, 'Stripe', StripeKeyScreen);
        await leads(tester, 'Add a way to get tipped', AddWayScreen);
        await leads(tester, 'Create new tip link', JarSetupScreen);
        // Stripe's own page shows neither.
        expect(find.text('Suggested amounts'), findsNothing);
        expect(find.text('Song requests'), findsNothing);
        expect(find.text('Cards only'), findsNothing);
      });
    }

    testWidgets('the row in Settings names what the page has', (tester) async {
      const all = 'Payment methods, amounts, songs';
      await show(tester, const SettingsScreen(), cards: true);
      expect(find.text(all), findsNothing);
      expect(find.text('Payment methods'), findsOneWidget);
      await show(tester, const SettingsScreen(), cards: true, revolut: true);
      expect(find.text(all), findsOneWidget);
      await show(tester, const SettingsScreen(), revolut: true);
      expect(find.text(all), findsOneWidget);
    });

    testWidgets('without a payment method the card of Home leads on',
        (tester) async {
      await show(tester, const SettingsScreen());
      await tap(tester, find.text('Your tip page'));
      expect(find.text('Get your QR code'), findsOneWidget);
      expect(find.text('Set up tips'), findsOneWidget);
      expect(find.text('See it as a fan'), findsNothing);
      expect(find.text('Suggested amounts'), findsNothing);
    });

    testWidgets('the rest of Settings stays', (tester) async {
      await show(tester, const SettingsScreen(), cards: true, revolut: true);
      for (final text in ['The Midnight Foxes', '4s', 'Switch profile']) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    testWidgets('the practice mode has nothing to edit', (tester) async {
      await show(tester, const HomeScreen(), demo: true);
      expect(find.text('See it as a fan'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Create new tip link'), findsNothing);
      await show(tester, const SettingsScreen(), demo: true);
      expect(find.text('Your tip page'), findsNothing);
    });
  });

  group('a text that names the way', () {
    for (final (release, key, note) in [
      (
        NewFlow.everyone,
        'stripe.error.account_page',
        "Fans don't see these amounts now. To show them, choose “All methods”.",
      ),
      (
        NewFlow.off,
        'stripe.error.account',
        'To show them, choose “All methods” above the QR code in “Home”.',
      ),
    ]) {
      testWidgets('names the one that is there: ${release.name}',
          (tester) async {
        await show(tester, const SuggestedAmountsScreen(),
            cards: true,
            revolut: true,
            band: const BandSettings(qrMode: QrMode.stripe),
            release: release);
        expect(find.textContaining(note), findsOneWidget);
        final s = tester.element(find.byType(SuggestedAmountsScreen)).s;
        final newFlow = release == NewFlow.everyone;
        expect(
            stripeConnectError(
                s, const StripeConnectException(StripeConnectFailure.account),
                newFlow: newFlow),
            s.t(key));
        expect(
            stripeConnectError(
                s, const StripeConnectException(StripeConnectFailure.invalid),
                newFlow: newFlow),
            s.t('stripe.error.invalid'));
      });
    }

    testWidgets('says "Cards only" in the language of the app',
        (tester) async {
      final fi = (await tester.runAsync(
          () => AppLocalizations.load(const Locale('fi'))))!;
      for (final release in [NewFlow.everyone, NewFlow.off]) {
        await show(
            tester,
            release == NewFlow.off ? const HomeScreen() : const TipPageScreen(),
            cards: true,
            revolut: true,
            release: release,
            texts: fi);
        expect(find.text('Cards only'), findsNothing);
        expect(find.text(fi.t('enum.qr_mode.stripe')), findsOneWidget);
      }
    });
  });

  group('Home', () {
    testWidgets('keeps what an artist of today has', (tester) async {
      await show(tester, const HomeScreen(),
          cards: true,
          revolut: true,
          band: const BandSettings(songRequests: songs),
          release: NewFlow.off);
      for (final text in ['Cards only', 'New tip page link', 'Preview stage']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('Edit'), findsNothing);
      expect(find.text('See it as a fan'), findsNothing);
      await tap(tester, find.text('Stage look'));
      expect(find.byType(StageLookScreen), findsNothing);
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('has only what the night needs', (tester) async {
      await show(tester, const HomeScreen(),
          cards: true,
          revolut: true,
          band: const BandSettings(songRequests: songs));
      expect(find.text('Take song requests'), findsOneWidget);
      for (final text in ['Cards only', 'New tip page link', 'Preview stage']) {
        expect(find.text(text), findsNothing, reason: text);
      }
    });

    testWidgets('asks about songs only where a page shows them',
        (tester) async {
      await show(tester, const HomeScreen(),
          cards: true, band: const BandSettings(songRequests: songs));
      expect(find.text('Your tip page'), findsOneWidget);
      expect(find.text('Take song requests'), findsNothing);
    });

    testWidgets('puts the two buttons under each other when they do not fit',
        (tester) async {
      Future<double> between(double text) async {
        await show(tester, const HomeScreen(),
            revolut: true, size: const Size(390, 1600), text: text);
        expect(tester.takeException(), isNull);
        return tester.getCenter(find.text('See it as a fan')).dy -
            tester.getCenter(find.text('Edit')).dy;
      }

      // The test font is twice as wide as the app's.
      expect(await between(0.5), 0);
      expect(await between(1.3), greaterThan(20));
    });
  });

  group('what fans see', () {
    testWidgets('is the page of the band, without an address to pay at',
        (tester) async {
      await show(tester, const HomeScreen(),
          cards: true,
          revolut: true,
          band: BandSettings(
            songRequests: songs,
            suggestedAmounts: SuggestedAmounts(
                currency: 'eur', amounts: const [300, 700, 1500]),
          ));
      await look(tester);
      expect(find.text('What fans see'), findsOneWidget);
      expect(find.text('Only a look. Nothing is sent.'), findsOneWidget);
      expect(find.byType(CloseButton), findsOneWidget);
      final html = frames.single.html;
      expect(dataIn(html), {
        'artistName': 'The Midnight Foxes',
        'message': '',
        'currency': 'eur',
        'methods': ['card', 'revolut'],
        'cardCurrency': 'eur',
        'routed': false,
        'amounts': {
          'currency': 'eur',
          'amounts': [300, 700, 1500]
        },
        'songs': {
          'enabled': true,
          'defaultPriceMinor': 500,
          'methods': ['revolut', 'stripe'],
          'songs': [
            {'id': 's1', 'title': '</script><b>Train'},
            {'id': 's2', 'title': 'Paper Boats', 'stripeUrl': '#'},
          ],
        },
      });
      expect(html, isNot(contains('</script><b>')));
      expect(html, isNot(contains('buy.stripe.com')));
      expect(html, isNot(contains('foxy')));
      // Nothing opened the songs for real fans.
      expect(app(tester).band.songRequests, songs);
    });

    testWidgets('shows no songs when no way to pay fits any of them',
        (tester) async {
      await show(tester, const HomeScreen(),
          revolut: true,
          band: BandSettings(
              songRequests: songs.copyWith(methods: ['mobilepay'])));
      await look(tester);
      expect(dataIn(frames.single.html)['songs'], isNull);
    });

    testWidgets('ends with "Nothing was sent"', (tester) async {
      await show(tester, const HomeScreen(), cards: true, revolut: true);
      await look(tester);
      frames.last.say('{"step":"songs"}');
      await tester.pumpAndSettle();
      expect(find.text('Fans see songs only during a set.'), findsOneWidget);
      frames.last.say('{"step":"tip"}');
      await tester.pumpAndSettle();
      expect(find.text('Only a look. Nothing is sent.'), findsOneWidget);

      frames.last.say('{"step":"end","method":"revolut"}');
      await tester.pumpAndSettle();
      expect(find.text('Nothing was sent'), findsOneWidget);
      expect(find.text('A fan would now pay with Revolut.'), findsOneWidget);
      // The second tap of a double tap.
      await tester.tapAt(tester.getCenter(find.text('Look again')));
      await tester.pumpAndSettle();
      expect(find.text('Nothing was sent'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('Look again'));
      expect(find.text('Nothing was sent'), findsNothing);
      expect(frames, hasLength(2));

      frames.last.say('{"step":"end","method":"card"}');
      await tester.pumpAndSettle();
      expect(
          find.text("A fan would now pay on Stripe's page."), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('Done'));
      expect(find.byType(FanViewScreen), findsNothing);
    });

    testWidgets('is read with Home, so that a look needs no internet',
        (tester) async {
      final asset = File(kFanViewAsset).readAsStringSync();
      var read = 0;
      Future<String> file() async {
        read++;
        return asset;
      }

      await show(tester, const HomeScreen(), revolut: true, file: file);
      expect(read, 1);
      await tap(tester, find.text('See it as a fan'));
      expect(frames, hasLength(1));
      expect(read, 1);
      // Artists of today have no such page.
      await show(tester, const HomeScreen(),
          revolut: true, file: file, release: NewFlow.off);
      expect(read, 1);
    });

    testWidgets('says so when the page did not come, and tries again',
        (tester) async {
      final asset = File(kFanViewAsset).readAsStringSync();
      var online = false;
      await show(tester, const HomeScreen(),
          revolut: true,
          file: () async => online ? asset : throw Exception('offline'));
      await tap(tester, find.text('See it as a fan'));
      expect(find.text('No internet'), findsOneWidget);
      expect(find.text('Only a look. Nothing is sent.'), findsNothing);
      await tap(tester, find.text('Try again'));
      expect(find.text('No internet'), findsOneWidget);
      online = true;
      await tap(tester, find.text('Try again'));
      expect(find.text('No internet'), findsNothing);
      expect(find.text('Only a look. Nothing is sent.'), findsOneWidget);
      expect(frames, hasLength(1));
    });

    testWidgets('looks for the page again by itself when it is opened',
        (tester) async {
      final asset = File(kFanViewAsset).readAsStringSync();
      var online = false;
      await show(tester, const HomeScreen(),
          revolut: true,
          file: () async => online ? asset : throw Exception('offline'));
      online = true;
      await tap(tester, find.text('See it as a fan'));
      expect(find.text('No internet'), findsNothing);
      expect(frames, hasLength(1));
    });

    testWidgets('has a line that stands out from a light and a dark page',
        (tester) async {
      Color back(WidgetTester tester) => tester
          .widget<Container>(find
              .ancestor(
                  of: find.text('Only a look. Nothing is sent.'),
                  matching: find.byType(Container))
              .first)
          .color!;
      await show(tester, const FanViewScreen(), revolut: true);
      expect(back(tester), LtColors.light.text);
      await show(tester, const FanViewScreen(), revolut: true, dark: true);
      expect(back(tester), LtColors.dark.text);
    });

    testWidgets('is not moved by something else the page says',
        (tester) async {
      await show(tester, const HomeScreen(), revolut: true);
      await look(tester);
      for (final text in ['', '7', '{}', '{"step":4}']) {
        frames.last.say(text);
      }
      await tester.pumpAndSettle();
      expect(find.text('Only a look. Nothing is sent.'), findsOneWidget);
    });

    for (final both in [true, false]) {
      testWidgets("is Stripe's page, ${both ? '"Cards only"' : 'Stripe alone'}",
          (tester) async {
        await show(tester, const HomeScreen(),
            cards: true,
            revolut: both,
            webView: false,
            band: const BandSettings(qrMode: QrMode.stripe));
        await tap(tester, find.text('See it as a fan'));
        expect(find.text("Fans see Stripe's page"), findsOneWidget);
        expect(find.text('If you pay there, it is a real payment.'),
            findsOneWidget);
        expect(find.text("Open Stripe's page"), findsOneWidget);
        expect(frames, isEmpty);
      });
    }

    testWidgets('is a page also in the practice mode', (tester) async {
      await show(tester, const HomeScreen(), demo: true);
      await look(tester);
      expect(dataIn(frames.single.html)['methods'], ['card', 'revolut']);
    });

    testWidgets('is not offered where no page can be shown', (tester) async {
      await show(tester, const HomeScreen(), revolut: true, webView: false);
      expect(find.text('See it as a fan'), findsNothing);
      expect(find.text('Edit'), findsOneWidget);
    });

    test('finds its place in the file', () {
      final asset = File(kFanViewAsset).readAsStringSync();
      expect(dataIn(fanViewHtml(asset, {'artistName': r'$1 \n'})),
          {'artistName': r'$1 \n'});
    });
  });

  group('the stage screen', () {
    double at(WidgetTester tester, String row) =>
        tester.getTopLeft(find.text(row)).dy;

    for (final (name, stage, rows) in [
      (
        'a chest',
        const StageSettings(vessel: JarVessel.chest),
        [
          'Scene', 'Vessel', 'Vessel capacity', 'Theme',
          'Gold coins', 'Banknotes', 'Coin sounds', 'New-tip fanfare',
          'Style', 'Picture quality',
        ],
      ),
      (
        'a glass',
        const StageSettings(vessel: JarVessel.pint),
        [
          'Scene', 'Vessel', 'Beer type', 'Price per glass', 'Theme',
          'Coin sounds', 'New-tip fanfare',
          'Style', 'Picture quality',
        ],
      ),
      (
        'the plain stage',
        const StageSettings(style: StageStyle.classic),
        ['Style'],
      ),
    ]) {
      testWidgets('has every setting of today: $name', (tester) async {
        await show(tester, const HomeScreen(),
            revolut: true, stage: stage, text: 0.6, release: NewFlow.off);
        await tap(tester, find.text('Stage look'));
        final sheet = find.byType(BottomSheet);
        final today = tester
            .widgetList<LtRow>(find.descendant(
                of: sheet,
                matching: find.byType(LtRow, skipOffstage: false),
                skipOffstage: false))
            .map((row) => row.title)
            .where((title) => title != 'Preview the stage')
            .toSet();

        await show(tester, const HomeScreen(),
            revolut: true, stage: stage, text: 0.6);
        await tap(tester, find.text('Stage look'));
        expect(find.byType(StageLookScreen), findsOneWidget);
        final now = tester
            .widgetList<LtRow>(find.descendant(
                of: find.byType(StageLookScreen), matching: find.byType(LtRow)))
            .map((row) => row.title)
            .toList();
        expect(now, rows);
        expect(now.toSet(), today);
        for (var i = 1; i < rows.length; i++) {
          expect(at(tester, rows[i]), greaterThan(at(tester, rows[i - 1])));
        }
        expect(find.text('Preview stage'), findsOneWidget);
      });
    }

    testWidgets('shows a change in the preview at once', (tester) async {
      await show(tester, const StageLookScreen(),
          revolut: true,
          stage: const StageSettings(style: StageStyle.classic),
          webView: false);
      expect(find.text('Choose Low on a slow device'), findsNothing);
      await tap(tester, find.text('Style'));
      await tap(tester, find.text(StageStyle.jar3d.label));
      expect(app(tester).settings.stage.style, StageStyle.jar3d);
      expect(find.text('Choose Low on a slow device'), findsOneWidget);
      await tester.tap(find.text('Preview stage'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final preview = find.byType(StagePreviewScreen);
      expect(preview, findsOneWidget);
      expect(
          ProviderScope.containerOf(tester.element(preview))
              .read(appStateProvider)
              .settings
              .stage
              .style,
          StageStyle.jar3d);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  for (final code in ['de', 'el', 'fr', 'hu', 'pl', 'tr']) {
    testWidgets('the screens fit a narrow phone in "$code"', (tester) async {
      final texts = await tester
          .runAsync(() => AppLocalizations.load(Locale(code)));
      for (final screen in const [
        HomeScreen(),
        TipPageScreen(),
        StageLookScreen(),
        FanViewScreen(),
      ]) {
        for (final size in const [Size(320, 640), Size(720, 360)]) {
          await show(tester, screen,
              cards: true,
              revolut: true,
              size: size,
              texts: texts,
              text: 0.6);
          expect(find.byWidget(screen), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '$screen $size');
        }
      }
    });
  }
}

/// Texts read before the test: a widget test cannot wait for their file.
class _Loaded extends LocalizationsDelegate<AppLocalizations> {
  const _Loaded(this.texts);

  final AppLocalizations texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(texts);

  @override
  bool shouldReload(_Loaded old) => false;
}
