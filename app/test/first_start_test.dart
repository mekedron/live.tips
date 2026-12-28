import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/currencies.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/no_way_screen.dart';
import 'package:live_tips/features/first_start/practice_tip_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/first_start/start_flow.dart';
import 'package:live_tips/features/first_start/start_name_screen.dart';
import 'package:live_tips/features/first_start/start_welcome_screen.dart';
import 'package:live_tips/features/first_start/way_field_screen.dart';
import 'package:live_tips/features/first_start/way_value.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/onboarding/welcome_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/qr_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// The first start in two questions, from Welcome to the set.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const name = 'The Midnight Foxes';
  const upright = Size(390, 844);
  const boxId = '1f0b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';

  FakeCallables backend({Object? Function()? refuse}) => FakeCallables({
        'createJar': (args) {
          final error = refuse?.call();
          if (error != null) throw error;
          return {
            'jarId': 'jar_1',
            'tipUrl': 'https://live.tips/t/jar_1',
            'secret': 'sec_1',
          };
        },
      });

  Future<LocalStore> emptyStore() async {
    SharedPreferences.setMockInitialValues({});
    return LocalStore(await SharedPreferences.getInstance());
  }

  void useScreen(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<ProviderContainer> start(
    WidgetTester tester, {
    String? region = 'FI',
    String? timeZone,
    NewFlow release = NewFlow.everyone,
    Size size = upright,
    FakeCallables? calls,
    LocalStore? store,
  }) async {
    useScreen(tester, size);
    tester.platformDispatcher.localesTestValue = [Locale('en', region)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store ?? await emptyStore()),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      newFlowReleaseProvider.overrideWithValue(release),
      relayClientProvider.overrideWithValue(fakeRelayClient(calls ?? backend())),
      stageCapabilityProvider.overrideWithValue(false),
      timeZoneProvider.overrideWithValue(timeZone),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> answerName(WidgetTester tester) async {
    await tap(tester, 'Get started');
    await tester.enterText(find.byType(TextField), name);
    await tap(tester, 'Continue');
  }

  Future<void> passPractice(WidgetTester tester) async {
    expect(find.byType(PracticeTipScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tap(tester, 'Get real tips');
  }

  /// A finished Revolut start, on the QR code screen.
  Future<ProviderContainer> toQrCode(WidgetTester tester,
      {FakeCallables? calls, Size size = upright}) async {
    final container = await start(tester, calls: calls, size: size);
    await answerName(tester);
    await passPractice(tester);
    await tap(tester, 'Revolut');
    await tester.enterText(find.byType(TextField), '@midnightfoxes');
    await tester.pump();
    await tap(tester, 'Continue');
    return container;
  }

  testWidgets('what is left at Stripe has its card on the first screen',
      (tester) async {
    final store = await emptyStore();
    await store.keepStripeLeftovers(const KeptLeftovers(
        'plink_tip', StripeLeftovers(bandName: name, links: true),
        uid: null, later: true));
    for (final size in [upright, const Size(844, 390)]) {
      await start(tester, store: store, size: size);
      expect(find.byType(StartWelcomeScreen), findsOneWidget);
      await tap(tester, 'Open the list');
      expect(find.text('Tips — $name'), findsOneWidget);
      await tap(tester, 'Later');
      expect(find.text('Open the list'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }

    await start(tester, store: store);
    await tap(tester, 'Open the list');
    await tap(tester, 'Everything is done');
    expect(find.text('Open the list'), findsNothing);
    expect(store.readStripeLeftovers(), isEmpty);
  });

  testWidgets('Finland with Revolut: two questions, then the QR code',
      (tester) async {
    final calls = backend();
    final container = await start(tester, calls: calls);
    expect(find.byType(StartWelcomeScreen), findsOneWidget);
    expect(find.text('Try the demo'), findsNothing);

    await tap(tester, 'Get started');
    expect(find.text('Finland, euro'), findsOneWidget);
    expect(container.read(appStateProvider).accounts, isEmpty,
        reason: 'the name makes the profile, not the button');
    await tester.enterText(find.byType(TextField), name);
    await tap(tester, 'Continue');

    final band = container.read(appStateProvider).activeAccount!;
    expect((band.name, band.country), (name, 'FI'));

    // The tip falls by itself, into an empty jar.
    expect(find.text('Practice'), findsOneWidget);
    expect(find.textContaining('comes in a moment', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('was only practice', findRichText: true),
        findsNothing,
        reason: 'the stage still waits for the first tip');
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light,
        reason: 'the clock stays readable on the dark stage');
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Anna'), findsWidgets);
    expect(find.textContaining('was only practice', findRichText: true),
        findsOneWidget);
    expect(find.text('€5'), findsWidgets);
    await tap(tester, 'One more practice tip');
    expect(find.text('€10'), findsWidgets);
    await tap(tester, 'Get real tips');

    expect(find.text('Revolut'), findsOneWidget);
    expect(find.text('MobilePay'), findsOneWidget);
    expect(find.text('Monzo'), findsNothing);
    expect(find.text('Cards, Apple Pay, Google Pay'), findsOneWidget);
    await tap(tester, 'Revolut');

    // The button creates the tip page, so the terms stand under it.
    expect(find.textContaining('By continuing you accept', findRichText: true),
        findsOneWidget);
    await tester.enterText(
        find.byType(TextField), 'https://revolut.me/midnightfoxes');
    await tester.pump();
    await tap(tester, 'Continue');

    expect(find.text('Your QR code is ready'), findsOneWidget);
    expect(find.text(name), findsOneWidget);
    expect(
        find.textContaining('The money still goes to your Revolut.',
            findRichText: true),
        findsOneWidget);
    expect(find.textContaining('Card tips show only', findRichText: true),
        findsNothing);
    final sent = calls.calls.singleWhere((c) => c.name == 'createJar').args;
    expect(sent.toString(), contains('midnightfoxes'));
    expect(sent.toString(), contains(name));
    expect(container.read(appStateProvider).relayJar!.currency, 'eur');
    expect(container.read(localStoreProvider).readTermsAcceptance(), isNotNull);

    await tap(tester, 'Later, go to Home');
    expect(find.byType(QrReadyScreen), findsNothing);
    expect(find.text('Go live'), findsOneWidget);
    expect(container.read(onboardingDraftProvider), isNull);
  });

  testWidgets('"Go live" starts the set, with Home under the stage',
      (tester) async {
    mockWakelock();
    final container = await toQrCode(tester);
    await tester.ensureVisible(find.text('Go live'));
    await tester.tap(find.text('Go live'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(LiveScreen), findsOneWidget);
    expect(container.read(liveSessionProvider), isNotNull);
    Navigator.of(tester.element(find.byType(LiveScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(QrReadyScreen), findsNothing);
    expect(find.byType(LiveScreen), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await container.read(liveSessionProvider.notifier).stop();
  });

  testWidgets('a country with cards only: no choice, today\'s Stripe screen',
      (tester) async {
    await start(tester, region: 'US');
    await tap(tester, 'Get started');
    expect(find.text('United States, US dollar'), findsOneWidget);
    await tester.enterText(find.byType(TextField), name);
    await tap(tester, 'Continue');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(r'$5'), findsWidgets);
    await tap(tester, 'Get real tips');

    expect(find.byType(ChooseWayScreen), findsNothing);
    expect(find.byType(ConnectScreen), findsOneWidget);
    expect(find.textContaining('Step '), findsNothing);

    // Without a key there is no QR code, and Home says how to go on.
    await tester.scrollUntilVisible(find.text('Skip — set up later'), 200,
        scrollable: find
            .descendant(
                of: find.byType(ConnectScreen), matching: find.byType(Scrollable))
            .first);
    await tap(tester, 'Skip — set up later');
    expect(find.byType(SetupHomeScreen), findsOneWidget);
    expect(find.text('Get your QR code'), findsOneWidget);
  });

  testWidgets('a country without a way: said right after the name',
      (tester) async {
    final container = await start(tester, region: 'TR');
    await tap(tester, 'Get started');
    expect(find.text('Turkey'), findsOneWidget);
    await tester.enterText(find.byType(TextField), name);
    await tap(tester, 'Continue');
    expect(find.byType(NoWayScreen), findsOneWidget);
    expect(
        find.text('live.tips cannot take tips in Turkey yet'), findsOneWidget);
    expect(find.byType(PracticeTipScreen), findsNothing);

    await tap(tester, 'See the stage');
    expect(find.byType(PracticeTipScreen), findsOneWidget);
    expect(find.text('Get real tips'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tap(tester, 'Change the country');
    await tester.enterText(find.byType(TextField), 'germ');
    await tester.pumpAndSettle();
    await tap(tester, 'Germany');
    expect(find.text('Germany, euro'), findsOneWidget);
    await tap(tester, 'Continue');
    expect(find.byType(PracticeTipScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    final accounts = container.read(appStateProvider).accounts;
    expect(accounts, hasLength(1), reason: 'the same profile, not a second');
    expect(accounts.single.country, 'DE');
  });

  testWidgets('"English (US)" with the time of Helsinki: Finland',
      (tester) async {
    await start(tester, region: 'US', timeZone: 'Europe/Helsinki');
    await tap(tester, 'Get started');
    expect(find.text('Finland, euro'), findsOneWidget);
  });

  testWidgets('the country list: what begins with the letters comes first',
      (tester) async {
    await start(tester, region: null);
    await tap(tester, 'Get started');
    await tap(tester, 'Choose your country');
    await tester.enterText(find.byType(TextField), 'fr');
    await tester.pumpAndSettle();
    double at(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(at('France'), lessThan(at('Central African Republic')));
  });

  testWidgets('a new tip page has amounts that fit the currency',
      (tester) async {
    final calls = backend();
    final container = await start(tester, region: 'HU', calls: calls);
    await answerName(tester);
    await passPractice(tester);
    await tap(tester, 'Revolut');
    await tester.enterText(find.byType(TextField), 'midnightfoxes');
    await tester.pump();
    await tap(tester, 'Continue');
    expect(find.text('Your QR code is ready'), findsOneWidget);
    expect(calls.argsFor('createJar')['suggestedAmounts'], {
      'currency': 'huf',
      'amounts': [80000, 200000, 400000],
    });
    expect(formatSuggestedAmounts(shownAmounts(container.read(appStateProvider))),
        formatSuggestedAmounts(firstAmounts('huf')));
  });

  testWidgets('Thailand starts with 40, 100 and 200 baht', (tester) async {
    final container = await start(tester, region: 'TH');
    await answerName(tester);
    await tester.pump(const Duration(seconds: 2));
    final app = container.read(appStateProvider);
    expect(shownAmounts(app),
        SuggestedAmounts(currency: 'thb', amounts: const [4000, 10000, 20000]));

    // Another country takes them along, and euro need none of their own.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tap(tester, 'Thailand, Thai baht');
    await tester.enterText(find.byType(TextField), 'finl');
    await tester.pumpAndSettle();
    await tap(tester, 'Finland');
    await tap(tester, 'Continue');
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(appStateProvider).band.suggestedAmounts, isNull);
  });

  test('the first amounts are three the server takes, in every currency', () {
    for (final currency in kNewFlowCurrencies) {
      final (:min, :max) = SuggestedAmounts.limits(currency);
      final amounts = firstAmounts(currency).amounts;
      expect(amounts.toSet(), hasLength(3), reason: currency);
      expect(amounts.every((a) => a >= min && a <= max), isTrue,
          reason: currency);
    }
    for (final currency in ['eur', 'gbp', 'usd', 'jpy']) {
      expect(firstAmounts(currency), SuggestedAmounts.usual(currency));
    }
  });

  testWidgets('the first goal is the one of the practice tip, in the currency',
      (tester) async {
    final container = await start(tester, region: 'HU');
    int goal() => container.read(appStateProvider).band.lastGoalMinor;
    await answerName(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(goal(), practiceAmount('huf') * 20);

    // Another country before anything is set up: the goal goes with it.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tap(tester, 'Hungary, Hungarian forint');
    await tester.enterText(find.byType(TextField), 'pola');
    await tester.pumpAndSettle();
    await tap(tester, 'Poland');
    await tap(tester, 'Continue');
    await tester.pump(const Duration(seconds: 2));
    expect(goal(), practiceAmount('pln') * 20);

    // A goal of the artist's own stays.
    final notifier = container.read(appStateProvider.notifier);
    await notifier.updateBand(container
        .read(appStateProvider)
        .band
        .copyWith(lastGoalMinor: 12300));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tap(tester, 'Continue');
    await tester.pump(const Duration(seconds: 2));
    expect(goal(), 12300);
  });

  testWidgets('a phone without a region: the artist chooses the country',
      (tester) async {
    await start(tester, region: null);
    await tap(tester, 'Get started');
    expect(find.text('Choose your country'), findsOneWidget);
    await tester.enterText(find.byType(TextField), name);
    await tap(tester, 'Continue');
    // Not a mistake to point at: the list opens.
    await tester.enterText(find.byType(TextField), 'finl');
    await tester.pumpAndSettle();
    await tap(tester, 'Finland');
    expect(find.byType(PracticeTipScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('no name, no profile', (tester) async {
    final container = await start(tester);
    await tap(tester, 'Get started');
    await tap(tester, 'Continue');
    expect(find.text('Type your artist or band name first.'), findsOneWidget);
    expect(container.read(appStateProvider).accounts, isEmpty);
  });

  testWidgets('"Not now" leads Home, and from there back into the choice',
      (tester) async {
    await start(tester);
    await answerName(tester);
    await passPractice(tester);
    await tap(tester, 'Not now');
    expect(find.byType(SetupHomeScreen), findsOneWidget);
    double width(String label) => tester
        .getSize(find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)))
        .width;
    expect(width('Set up tips'), width('See the stage'));
    expect(find.text('Choose how fans pay you. Then they can scan and tip.'),
        findsOneWidget);

    await tap(tester, 'Set up tips');
    expect(find.byType(StartNameScreen), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        name);
    await tap(tester, 'Continue');
    expect(find.byType(PracticeTipScreen), findsNothing);
    expect(find.byType(ChooseWayScreen), findsOneWidget);
  });

  testWidgets('the tip page fails: what it means, one button, no server words',
      (tester) async {
    var refusing = true;
    final container = await toQrCode(tester,
        calls: backend(
            refuse: () => refusing
                ? FakeFunctionsException('internal', 'quota exceeded in jars')
                : null));
    expect(find.text('Your QR code is not ready yet'), findsOneWidget);
    expect(find.textContaining('quota'), findsNothing);
    expect(find.textContaining('as long as you keep live.tips open'),
        findsOneWidget);
    expect(find.text('Your QR code is ready'), findsNothing);

    refusing = false;
    await tap(tester, 'Try again');
    expect(find.text('Your QR code is ready'), findsOneWidget);
    expect(container.read(appStateProvider).relayJar!.revolutUsername,
        'midnightfoxes');
  });

  testWidgets('the internet is away: the entries survive a visit Home',
      (tester) async {
    await toQrCode(tester,
        calls: backend(
            refuse: () => FakeFunctionsException('unavailable', 'socket')));
    expect(find.textContaining('Check your internet.', findRichText: true),
        findsOneWidget);
    await tap(tester, 'Later, go to Home');
    await tap(tester, 'Set up tips');
    await tap(tester, 'Continue');
    await tap(tester, 'Revolut');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'midnightfoxes');
  });

  testWidgets('another choice drops what was typed for the first one',
      (tester) async {
    var refusing = true;
    final calls = backend(
        refuse: () => refusing ? FakeFunctionsException('internal') : null);
    final container = await toQrCode(tester, calls: calls);
    refusing = false;
    await tap(tester, 'Later, go to Home');
    await tap(tester, 'Set up tips');
    await tap(tester, 'Continue');
    await tap(tester, 'MobilePay');
    await tester.enterText(find.byType(TextField), boxId);
    await tester.pump();
    await tap(tester, 'Continue');
    expect(find.text('Your QR code is ready'), findsOneWidget);
    final page = container.read(appStateProvider).relayJar!;
    expect((page.hasRevolut, page.mobilepayBoxId), (false, boxId));
  });

  testWidgets('back from the QR code is Home, not the questions',
      (tester) async {
    await toQrCode(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(QrReadyScreen), findsNothing);
    expect(find.byType(WayFieldScreen), findsNothing);
    expect(find.text('Go live'), findsOneWidget);
  });

  testWidgets('the field of the Box says what is wrong, and what to do',
      (tester) async {
    await start(tester);
    await answerName(tester);
    await passPractice(tester);
    await tap(tester, 'MobilePay');
    expect(find.text('The link to your Box'), findsOneWidget);

    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
    }

    bool open() =>
        tester
            .widget<FilledButton>(find.ancestor(
                of: find.text('Continue').last,
                matching: find.byType(FilledButton)))
            .onPressed !=
        null;

    expect(open(), isFalse);
    await type('040 123 4567');
    expect(
        find.text('This is a phone number. Paste the link of your Box '
            'instead.'),
        findsOneWidget);
    expect(open(), isFalse);
    await type('https://qr.mobilepay.dk/box/$boxId');
    expect(find.textContaining('live.tips can only use a Box from Finland'),
        findsOneWidget);
    expect(open(), isFalse);
    await type('https://qr.mobilepay.fi/box/$boxId/pay-in');
    expect(find.textContaining('This Box is not'), findsNothing);
    expect(open(), isTrue);
  });

  group('what the field takes', () {
    const cases = <(TipMethod, String, String?, WayProblem?)>[
      (TipMethod.revolut, 'midnightfoxes', 'midnightfoxes', null),
      (TipMethod.revolut, ' @midnightfoxes ', 'midnightfoxes', null),
      (TipMethod.revolut, 'revolut.me/midnightfoxes', 'midnightfoxes', null),
      (TipMethod.revolut, 'https://revolut.me/foxes?x=1', 'foxes', null),
      (TipMethod.revolut, 'https://www.revolut.me/foxes/eur5', 'foxes', null),
      (TipMethod.revolut, 'Pay me: https://revolut.me/foxes', 'foxes', null),
      (TipMethod.revolut, 'https://example.com/foxes', null, WayProblem.notIt),
      (TipMethod.revolut, 'a b', null, WayProblem.notIt),
      (TipMethod.mobilepay, boxId, boxId, null),
      (TipMethod.mobilepay, '+358 40 123 4567', null, WayProblem.phoneNumber),
      (TipMethod.mobilepay, 'my box', null, WayProblem.notIt),
      (
        TipMethod.mobilepay,
        'https://qr.mobilepay.dk/box/$boxId',
        null,
        WayProblem.otherCountry
      ),
      (TipMethod.monzo, 'https://monzo.me/foxes', 'foxes', null),
      (TipMethod.monzo, 'foxes', 'foxes', null),
      (TipMethod.monzo, 'https://example.com/a', null, WayProblem.notIt),
    ];
    for (final (way, input, value, problem) in cases) {
      test('${way.wire}: $input', () {
        expect(
            readWayValue(way, input), (value: value, problem: problem));
      });
    }
  });

  testWidgets('with the switch off the first start is today\'s',
      (tester) async {
    await start(tester, release: NewFlow.link);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(StartWelcomeScreen), findsNothing);
    await tap(tester, 'Get started');
    expect(find.byType(OnboardingDetailsScreen), findsOneWidget);
    expect(find.text('Finland, euro'), findsNothing);
  });

  group('the QR code screen on a phone', () {
    for (final (what, size) in [
      ('upright', const Size(390, 664)),
      ('sideways', const Size(844, 340)),
    ]) {
      testWidgets('$what: the way on is in sight and stays there',
          (tester) async {
        await toQrCode(tester, size: size);
        void inSight() {
          expect(find.text('Go live').hitTestable(), findsOneWidget);
          expect(find.text('Later, go to Home').hitTestable(), findsOneWidget);
        }

        inSight();
        expect(tester.getSize(find.byType(AppBar)).height, 0,
            reason: 'nothing is in the bar at the top');
        final before = tester.getTopLeft(find.text('Go live'));
        await tester.drag(find.byType(QrBlock), const Offset(0, -250));
        await tester.pumpAndSettle();
        inSight();
        expect(tester.getTopLeft(find.text('Go live')), before);
        expect(find.text('Print').hitTestable(), findsOneWidget);
      });
    }

    testWidgets('sideways: the whole code with the name, and no tick',
        (tester) async {
      await toQrCode(tester, size: const Size(844, 340));
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      final code = tester.getRect(find.byType(QrBlock));
      expect(code.top, greaterThanOrEqualTo(0));
      expect(tester.getRect(find.text(name)).bottom, lessThanOrEqualTo(340));
      final title = tester.getRect(find.text('Your QR code is ready'));
      expect(title.left, greaterThan(code.right));
      expect(title.bottom,
          lessThan(tester.getRect(find.text('Go live')).top));
    });
  });

  group('every screen fits', () {
    const sizes = {
      'phone upright': Size(360, 640),
      'phone sideways': Size(667, 375),
      'large phone sideways': Size(844, 390),
      'tablet upright': Size(820, 1180),
      'tablet sideways': Size(1180, 820),
    };
    for (final MapEntry(key: what, value: size) in sizes.entries) {
      testWidgets(what, (tester) async {
        // An overflow fails the test by itself.
        await start(tester, size: size);
        // Held sideways, the way on is in sight too. The test font is too wide
        // to say so of the smallest phone.
        if (size.height != 640) {
          expect(find.text('Get started').hitTestable(), findsOneWidget);
        }
        await answerName(tester);
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('Get real tips'), findsOneWidget);
        await tap(tester, 'Get real tips');
        await tap(tester, 'MobilePay');
        await tester.enterText(find.byType(TextField), boxId);
        await tester.pump();
        await tap(tester, 'Continue');
        expect(find.text('Your QR code is ready'), findsOneWidget);
      });

      testWidgets('$what, a country without a way', (tester) async {
        await start(tester, size: size, region: 'TR');
        await answerName(tester);
        expect(find.byType(NoWayScreen), findsOneWidget);
        await tap(tester, 'See the stage');
        await tester.pump(const Duration(seconds: 2));
      });
    }
  });
}

/// The stage keeps the screen awake through a plugin that has no host here.
void mockWakelock() {
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (message) async => codec.encodeMessage(<Object?>[null]),
  );
}
