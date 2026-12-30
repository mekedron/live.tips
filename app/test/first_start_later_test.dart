import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/money.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/first_start/set_summary_dialog.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/first_start/way_field_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/sign_in_sheet.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _otherBand = 'acc_other';

/// Saves like the account's database without internet: the value is there at
/// once, and the answer never comes.
class _SilentStore extends LocalStore {
  _SilentStore(super.prefs);

  @override
  Future<void> saveBandSettings(String accountId, BandSettings band) async {
    await super.saveBandSettings(accountId, band);
    await Completer<void>().future;
  }
}

/// What the new first start changes later on: Settings, the sign-in sheet, the
/// notes under the QR code and the dialog after a set.
void main() {
  const tipJar = TipJar(
    productId: 'prod_1',
    priceId: 'price_1',
    paymentLinkId: 'plink_1',
    url: 'https://buy.stripe.com/test_later',
    currency: 'eur',
    displayName: 'The Midnight Foxes',
    livemode: false,
    thankYouMessage: 'Cheers!',
  );
  const page = RelayJar(
    jarId: 'jar_1',
    tipUrl: 'https://live.tips/t/jar_1',
    artistName: 'The Midnight Foxes',
    currency: 'eur',
    revolutUsername: 'foxy',
    createdAtMs: 1,
  );

  late FakeCallables calls;

  AppState app(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(appStateProvider);

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    bool cards = false,
    bool revolut = true,
    NewFlow release = NewFlow.everyone,
    ArtistKind? kind,
    String? country,
    String currency = 'eur',
    Size size = const Size(600, 1600),
    bool silent = false,
  }) async {
    calls = FakeCallables({
      'updateJarProfile': (_) => {'ok': true},
      'createJar': (_) => {
            'jarId': 'jar_new',
            'secret': 'newsecret',
            'tipUrl': 'https://live.tips/t/jar_new',
          },
    });
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var store = await seededStore(accountValues: {
      if (cards) LocalStore.kTipJarBase: jsonEncode(tipJar.toJson()),
      if (revolut) LocalStore.kRelayJarBase: jsonEncode({...page.toJson(), 'currency': currency}),
    });
    if (silent) {
      await store.saveBandSettings(
          _otherBand, const BandSettings(lastGoalMinor: 6000));
      await store.saveRelayJar(
          _otherBand, RelayJar.fromJson({...page.toJson(), 'currency': currency}));
    }
    if (country != null) {
      await store.saveAccountsRegistry(AccountsRegistry(accounts: [
        BandAccount(
            id: kTestAccountId,
            name: 'The Midnight Foxes',
            createdAtMs: 0,
            country: country),
        if (silent)
          const BandAccount(id: _otherBand, name: 'Night Shift', createdAtMs: 1),
      ], activeId: kTestAccountId));
    }
    if (silent) store = _SilentStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(ProviderScope(
      overrides: [
        relayClientProvider.overrideWithValue(fakeRelayClient(calls)),
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore({
          if (revolut) 'relay_jar_secret_$kTestAccountId': 'sec',
        })),
        if (revolut) initialRelaySecretProvider.overrideWithValue('sec'),
        initialApiKeyProvider
            .overrideWithValue(cards ? 'rk_${'test'}_0123456789abcd' : null),
        newFlowReleaseProvider.overrideWithValue(release),
        if (kind != null) artistKindProvider.overrideWithValue(kind),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: Scaffold(body: home),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder text(String part) => find.textContaining(part, findRichText: true);

  group('Settings', () {
    testWidgets('has one row for the tip page', (tester) async {
      await show(tester, const SettingsScreen());
      expect(find.text('Name, country, currency and thank-you message'),
          findsOneWidget);
      expect(find.text('@foxy'), findsNothing);
      expect(find.text('Suggested amounts'), findsNothing);
      expect(find.text('Song requests'), findsNothing);
      await tester.tap(find.text('Your tip page'));
      await tester.pumpAndSettle();
      expect(find.text('@foxy'), findsOneWidget);
      expect(find.text('MobilePay'), findsNothing);
      await tester.tap(find.text('Add a way to get tipped'));
      await tester.pumpAndSettle();
      expect(find.byType(AddWayScreen), findsOneWidget);
    });

    testWidgets('has every way of today with the switch off', (tester) async {
      await show(tester, const SettingsScreen(), release: NewFlow.off);
      expect(find.text('Revolut'), findsOneWidget);
      expect(find.text('MobilePay'), findsOneWidget);
      expect(find.text('Monzo'), findsOneWidget);
      expect(find.text('Name, currency and thank-you message'), findsOneWidget);
      expect(find.text('Add a way to get tipped'), findsNothing);
    });
  });

  group('Settings without anything to show', () {
    testWidgets('has no row where no way works', (tester) async {
      await show(tester, const SettingsScreen(), revolut: false, country: 'TR');
      expect(find.text('Your tip page'), findsNothing);
      expect(find.text('PAYMENT METHODS'), findsNothing);
    });
    testWidgets('has the amounts always with the switch off', (tester) async {
      await show(tester, const SettingsScreen(),
          revolut: false, release: NewFlow.off);
      expect(find.text('Suggested amounts'), findsOneWidget);
    });
    testWidgets('keeps what is set there', (tester) async {
      await show(tester, const SettingsScreen(), country: 'TR');
      await tester.tap(find.text('Your tip page'));
      await tester.pumpAndSettle();
      expect(find.text('@foxy'), findsOneWidget);
      expect(find.text('Suggested amounts'), findsOneWidget);
      expect(find.text('Add a way to get tipped'), findsNothing);
    });
  });

  group('the country in "Profile details"', () {
    Future<void> choose(WidgetTester tester, String row, String country) async {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, country);
      await tester.pumpAndSettle();
      await tester.tap(find.text(country).last);
      await tester.pumpAndSettle();
    }

    // The screen closes after a save, so it needs one under it.
    Widget door() => Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const AccountDetailsScreen())),
            child: const Text('open'),
          ),
        );

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Save changes'));
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
    }

    testWidgets('before a way is set, the currency and the goal follow it',
        (tester) async {
      await show(tester, door(), revolut: false, country: 'US');
      await open(tester);
      expect(find.text('Currency'), findsNothing);
      await choose(tester, 'United States, US dollar', 'Hungary');
      expect(find.text('Hungary, Hungarian forint'), findsOneWidget);
      await save(tester);
      expect(find.byType(AccountDetailsScreen), findsNothing);
      expect(app(tester).activeAccount!.country, 'HU');
      expect(app(tester).currency, 'huf');
      expect(app(tester).goalMinor, smallTip('huf') * 20);
      expect(app(tester).band.lastGoalMinor, isNull);
      expect(app(tester).band.suggestedAmounts, isNull);
      expect(shownAmounts(app(tester)), SuggestedAmounts.usual('huf'));
    });

    testWidgets('after that the ways and the currency stay', (tester) async {
      await show(tester, door(), country: 'FI');
      await open(tester);
      expect(find.text('EUR — Euro'), findsOneWidget);
      await choose(tester, 'Finland', 'Turkey');
      expect(find.text('EUR — Euro'), findsOneWidget);
      await save(tester);
      expect(app(tester).activeAccount!.country, 'TR');
      expect(app(tester).currency, 'eur');
      expect(app(tester).relayJar!.revolutUsername, 'foxy');
      expect(app(tester).goalMinor, 10000);
    });

    testWidgets('can be named for a profile that was never asked',
        (tester) async {
      await show(tester, door(), revolut: false);
      await open(tester);
      await choose(tester, 'Choose your country', 'Finland');
      expect(find.text('Finland, euro'), findsOneWidget);
    });

    testWidgets('is not there with the switch off', (tester) async {
      await show(tester, door(), country: 'FI', release: NewFlow.off);
      await open(tester);
      expect(find.text('EUR — Euro'), findsOneWidget);
      expect(find.textContaining('Finland'), findsNothing);
      expect(find.text('Choose your country'), findsNothing);
    });
  });

  group('the goal on Home', () {
    int goal(WidgetTester tester) => app(tester).goalMinor;
    Finder shows(int minor) => find.text(formatAmount(minor, 'sek'));
    Future<void> home(WidgetTester tester, {String? country}) =>
        show(tester, const HomeScreen(), country: country, currency: 'sek');

    testWidgets('is the usual one of the currency, until the artist types one',
        (tester) async {
      await home(tester, country: 'SE');
      expect(shows(100000), findsOneWidget);
      expect(goal(tester), 100000);
      expect(app(tester).band.lastGoalMinor, isNull);

      // The one that data without a goal was once read as.
      final notifier = ProviderScope.containerOf(
              tester.element(find.byType(HomeScreen)))
          .read(appStateProvider.notifier);
      await tester.tap(shows(100000));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '100');
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(app(tester).band.lastGoalMinor, 10000);
      expect(shows(10000), findsOneWidget);

      // Changed in a set: Home shows that one, not the one typed here.
      await notifier
          .updateBand(app(tester).band.copyWith(lastGoalMinor: 70000));
      await tester.pumpAndSettle();
      expect(shows(70000), findsOneWidget);
      // The sheet lets go of its field a second after it closed.
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('is the newest one while no save is confirmed',
        (tester) async {
      await show(tester, const HomeScreen(),
          country: 'SE', currency: 'sek', silent: true);
      final container =
          ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
      final notifier = container.read(appStateProvider.notifier);
      Future<void> type(String amount) async {
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), amount);
        await tester.tap(find.text('Save goal'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
      }

      await type('300');
      expect(shows(30000), findsOneWidget);
      final live = container.read(liveSessionProvider.notifier);
      await live.start(goalMinor: goal(tester));
      live.editGoal(70000);
      await live.stop();
      await tester.pumpAndSettle();
      expect(shows(70000), findsOneWidget);

      // Another band has a goal of its own.
      await type('300');
      await notifier.switchAccount(_otherBand);
      await tester.pumpAndSettle();
      expect(shows(6000), findsOneWidget);
      expect(goal(tester), 6000);
      expect(
          container
              .read(localStoreProvider)
              .readBandSettings(kTestAccountId)
              .lastGoalMinor,
          30000);
    });

    testWidgets('is the usual one for a profile that has no country too',
        (tester) async {
      await home(tester);
      expect(shows(100000), findsOneWidget);
      expect(app(tester).band.lastGoalMinor, isNull);
    });
  });

  group('suggested amounts', () {
    final own =
        SuggestedAmounts(currency: 'eur', amounts: const [300, 700, 1500]);

    Future<void> setOwn(WidgetTester tester, SuggestedAmounts amounts) =>
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
            .read(appStateProvider.notifier)
            .updateBand(app(tester).band.copyWith(suggestedAmounts: amounts));

    testWidgets('go to the page that "Add a way" makes', (tester) async {
      await show(tester,
          const WayFieldScreen(way: TipMethod.revolut, add: true),
          cards: true, revolut: false);
      await setOwn(tester, own);
      await tester.enterText(find.byType(TextField), 'foxy');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(calls.argsFor('createJar')['suggestedAmounts'], own.toJson());
    });

    for (final release in [NewFlow.everyone, NewFlow.off]) {
      testWidgets('go back to the ones that fit: ${release.name}',
          (tester) async {
        await show(tester, const SettingsScreen(),
            currency: 'huf', release: release);
        await setOwn(
            tester,
            SuggestedAmounts(
                currency: 'huf', amounts: const [100000, 300000, 500000]));
        await tester.pumpAndSettle();
        if (release == NewFlow.everyone) {
          await tester.tap(find.text('Your tip page'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Suggested amounts'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Go back to the usual amounts'));
        await tester.pumpAndSettle();
        expect(find.byType(SuggestedAmountsScreen), findsNothing);
        expect(shownAmounts(app(tester)), SuggestedAmounts.usual('huf'));
        final args = calls.argsFor('updateJarProfile');
        expect(args.containsKey('suggestedAmounts'), isTrue);
        expect(args['suggestedAmounts'], isNull);
      });
    }
  });

  group('adding a way', () {
    testWidgets('keeps the QR code of a tip page', (tester) async {
      await show(tester, const AddWayScreen());
      expect(text('Your QR code stays the same.'), findsOneWidget);
      expect(text('You get a new QR code'), findsNothing);
    });

    testWidgets('gives cards only a new QR code', (tester) async {
      await show(tester, const AddWayScreen(), cards: true, revolut: false);
      expect(text('You get a new QR code that offers both.'), findsOneWidget);
      expect(text('Your QR code stays the same.'), findsNothing);
    });
  });

  group('under the QR code', () {
    const way = 'Tips that come when you are not live may not show';
    const cardTips = 'Card tips show only on this phone.';

    for (final (kind, seesWay, seesCards) in [
      (ArtistKind.noAccount, true, true),
      (ArtistKind.guest, false, true),
      (ArtistKind.signedIn, false, false),
    ]) {
      testWidgets('${kind.name}: only what is true for this artist',
          (tester) async {
        await show(tester, const QrReadyScreen(), cards: true, kind: kind);
        expect(find.text('Your QR code is ready'), findsOneWidget);
        expect(text(way), seesWay ? findsOneWidget : findsNothing);
        expect(text(cardTips), seesCards ? findsOneWidget : findsNothing);
      });
    }
  });

  group('the sign-in sheet', () {
    for (final (release, guest) in [
      (NewFlow.off, findsOneWidget),
      (NewFlow.everyone, findsNothing),
    ]) {
      testWidgets('offers a guest account: ${release.name}', (tester) async {
        await show(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showSignInSheet(context),
              child: const Text('open'),
            ),
          ),
          release: release,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('Sign in with Google'), findsOneWidget);
        expect(find.text('Anonymous cloud account'), guest);
      });
    }
  });

  group('after a set', () {
    Tip tip(String id, int amount, TipMethod way, [String currency = 'eur']) =>
        Tip(
          id: id,
          amountMinor: amount,
          currency: currency,
          createdAt: DateTime.now(),
          method: way,
        );

    LiveSession session(List<Tip> tips) {
      final set = LiveSession(
        id: 'set',
        startedAt: DateTime.now(),
        currency: 'eur',
        goalMinor: 10000,
      );
      tips.forEach(set.addTip);
      return set;
    }

    test('sums up what live.tips cannot see, for each way and currency', () {
      final found = moneyToCheck(session([
        tip('a', 500, TipMethod.mobilepay),
        tip('b', 1500, TipMethod.revolut),
        tip('c', 2000, TipMethod.stripe),
        tip('d', 700, TipMethod.revolut),
      ]));
      expect(found, unorderedEquals([
        (way: TipMethod.revolut, amountMinor: 2200, currency: 'eur'),
        (way: TipMethod.mobilepay, amountMinor: 500, currency: 'eur'),
      ]));
    });

    testWidgets('says what to check, and where', (tester) async {
      await show(
        tester,
        SetSummaryDialog(
          session: session([
            tip('a', 500, TipMethod.mobilepay),
            tip('b', 1500, TipMethod.revolut),
            tip('c', 2000, TipMethod.stripe),
          ]),
        ),
      );
      expect(find.text('Well played!'), findsOneWidget);
      expect(find.text('3 tips in 1 min'), findsOneWidget);
      expect(text('Check €15 in Revolut.'), findsOneWidget);
      expect(text('Check €5 in MobilePay.'), findsOneWidget);
      expect(text('in Stripe'), findsNothing);
    });

    for (final (what, size, line) in [
      ('sideways a line stands above "Done"', const Size(844, 340), 1),
      ('upright there is none', const Size(390, 844), 0),
    ]) {
      testWidgets(what, (tester) async {
        await show(
          tester,
          SetSummaryDialog(
              session: session([tip('b', 1500, TipMethod.revolut)])),
          size: size,
        );
        final divider = find.descendant(
            of: find.byType(SetSummaryDialog), matching: find.byType(Divider));
        expect(divider, findsNWidgets(line));
        if (line > 0) {
          expect(
              tester.getRect(find.byType(FilledButton)).top -
                  tester.getRect(divider).bottom,
              12);
        }
      });
    }

    testWidgets('has nothing to check when every tip was a card',
        (tester) async {
      await show(tester,
          SetSummaryDialog(session: session([tip('c', 2000, TipMethod.stripe)])));
      expect(find.text('1 tip in 1 min'), findsOneWidget);
      expect(text('Check '), findsNothing);
    });
  });
}
