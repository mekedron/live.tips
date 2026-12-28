import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/first_start/set_summary_dialog.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/sign_in_sheet.dart';

import 'helpers.dart';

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

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    bool cards = false,
    bool revolut = true,
    NewFlow release = NewFlow.everyone,
    ArtistKind? kind,
  }) async {
    await tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = await seededStore(accountValues: {
      if (cards) LocalStore.kTipJarBase: jsonEncode(tipJar.toJson()),
      if (revolut) LocalStore.kRelayJarBase: jsonEncode(page.toJson()),
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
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
    testWidgets('lists what is set, and one row to add more', (tester) async {
      await show(tester, const SettingsScreen());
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
      expect(find.text('Add a way to get tipped'), findsNothing);
    });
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

    testWidgets('has nothing to check when every tip was a card',
        (tester) async {
      await show(tester,
          SetSummaryDialog(session: session([tip('c', 2000, TipMethod.stripe)])));
      expect(find.text('1 tip in 1 min'), findsOneWidget);
      expect(text('Check '), findsNothing);
    });
  });
}
