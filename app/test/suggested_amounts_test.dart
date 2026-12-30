import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/currencies.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';

const _link = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/test_amounts',
  currency: 'eur',
  displayName: 'Maya',
  livemode: false,
);

RelayJar _page({
  String currency = 'eur',
  String? mobilepay,
  String? monzo,
}) =>
    RelayJar(
      jarId: 'jar_1',
      tipUrl: 'https://tip.live.tips/t/jar_1',
      artistName: 'Maya',
      currency: currency,
      revolutUsername: 'maya',
      mobilepayBoxId: mobilepay,
      monzoUsername: monzo,
      createdAtMs: 1,
    );

final _own = SuggestedAmounts(currency: 'eur', amounts: const [250, 700, 1500]);

Map<String, dynamic> _newPage(Map<String, dynamic> _) => {
      'jarId': 'jar_new',
      'secret': 'newsecret',
      'tipUrl': 'https://tip.live.tips/t/jar_new',
    };

typedef _Routes
    = Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>;

Future<({LocalStore store, FakeCallables backend})> _pump(
  WidgetTester tester, {
  RelayJar? page,
  TipJar? link,
  BandSettings band = const BandSettings(),
  _Routes routes = const {},
  Widget home = const SuggestedAmountsScreen(),
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final store = await seededStore(accountValues: {
    if (page != null) LocalStore.kRelayJarBase: jsonEncode(page.toJson()),
    if (link != null) LocalStore.kTipJarBase: jsonEncode(link.toJson()),
  });
  await store.saveBandSettings(kTestAccountId, band);
  final backend = FakeCallables(routes);
  final secure = FakeSecureStore();
  await secure.writeRelaySecret(kTestAccountId, 'sec');
  await tester.pumpWidget(ProviderScope(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(null),
      initialRelaySecretProvider.overrideWithValue('sec'),
      relayClientProvider.overrideWithValue(fakeRelayClient(backend)),
    ],
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: Scaffold(body: home),
    ),
  ));
  await tester.pumpAndSettle();
  return (store: store, backend: backend);
}

Future<void> _type(WidgetTester tester, List<String> amounts) async {
  for (final (i, text) in amounts.indexed) {
    await tester.enterText(find.byType(TextField).at(i), text);
  }
  await tester.tap(find.text('Save amounts'));
  await tester.pumpAndSettle();
}

String _field(WidgetTester tester, int i) =>
    tester.widget<TextField>(find.byType(TextField).at(i)).controller!.text;

void main() {
  group('SuggestedAmounts', () {
    test('reads what an artist types, and never reads 1,000 as 1', () {
      expect(SuggestedAmounts.parse('2,50', 'eur'), 250);
      expect(SuggestedAmounts.parse(' 2.5 ', 'eur'), 250);
      expect(SuggestedAmounts.parse('1 000', 'eur'), 100000);
      for (final bad in ['1,000', '2.505', '', 'abc', '-5', '1e3']) {
        expect(SuggestedAmounts.parse(bad, 'eur'), isNull, reason: bad);
      }
      expect(SuggestedAmounts.parse('500', 'jpy'), 500);
      expect(SuggestedAmounts.parse('2.5', 'jpy'), isNull);
      expect(SuggestedAmounts.parse('1,000', 'jpy'), isNull);
    });

    test('has the limits of the server', () {
      expect(SuggestedAmounts.parse('1', 'eur'), 100);
      expect(SuggestedAmounts.parse('0.99', 'eur'), isNull);
      expect(SuggestedAmounts.parse('10000', 'eur'), 1000000);
      expect(SuggestedAmounts.parse('10000.01', 'eur'), isNull);
      expect(SuggestedAmounts.parse('1', 'jpy'), 1);
      expect(SuggestedAmounts.parse('19000', 'huf'), 1900000);
      expect(kLargestTips.keys, unorderedEquals(kNewFlowCurrencies));
      for (final MapEntry(key: currency, value: largest)
          in kLargestTips.entries) {
        final (:min, :max) = SuggestedAmounts.limits(currency);
        expect((min, max), (currency == 'jpy' ? 1 : 100, largest),
            reason: currency);
      }
      // Currencies that the app does not offer.
      expect(SuggestedAmounts.limits('isk'), (min: 100, max: 1000000));
      expect(SuggestedAmounts.limits('krw'), (min: 1, max: 1000000));
    });

    test('keeps saved amounts, up to the largest tip', () {
      for (final MapEntry(key: currency, value: largest)
          in kLargestTips.entries) {
        SuggestedAmounts? read(int most) => SuggestedAmounts.fromJson({
              'currency': currency,
              'amounts': [500, 1000, most],
            });
        expect(read(largest)?.amounts, [500, 1000, largest], reason: currency);
        expect(read(largest + 1), isNull, reason: currency);
      }
    });

    test('survives storage; anything the server would refuse is dropped', () {
      final band = BandSettings.fromJson(jsonDecode(
              jsonEncode(BandSettings(suggestedAmounts: _own).toJson()))
          as Map<String, dynamic>);
      expect(band.suggestedAmounts, _own);
      expect(band.copyWith(lastGoalMinor: 1).suggestedAmounts, _own);
      expect(band.copyWith(suggestedAmounts: null).suggestedAmounts, isNull);
      expect(const BandSettings().suggestedAmounts, isNull);
      for (final amounts in [
        [200, 500],
        [200, 200, 500],
        [50, 200, 500],
        'x',
      ]) {
        expect(
            SuggestedAmounts.fromJson({'currency': 'eur', 'amounts': amounts}),
            isNull);
      }
    });
  });

  // The same table is in functions/test/tip-page.test.ts: the app must show
  // what fans see.
  const usual = {
    'eur': [200, 500, 1000],
    'usd': [200, 500, 1000],
    'gbp': [200, 500, 1000],
    'cad': [200, 500, 1000],
    'aud': [200, 500, 1000],
    'nzd': [200, 500, 1000],
    'chf': [200, 500, 1000],
    'sgd': [200, 500, 1000],
    'pln': [800, 2000, 4000],
    'ron': [800, 2000, 4000],
    'brl': [800, 2000, 4000],
    'myr': [800, 2000, 4000],
    'aed': [800, 2000, 4000],
    'ils': [800, 2000, 4000],
    'sek': [2000, 5000, 10000],
    'nok': [2000, 5000, 10000],
    'dkk': [2000, 5000, 10000],
    'hkd': [2000, 5000, 10000],
    'czk': [4000, 10000, 20000],
    'mxn': [4000, 10000, 20000],
    'thb': [4000, 10000, 20000],
    'inr': [20000, 50000, 100000],
    'huf': [80000, 200000, 400000],
    'jpy': [500, 1000, 2000],
  };

  test('the next goal: a saved 100 or 50 stays unless one small tip '
      'reaches it', () {
    const forgotten = {
      'huf': 4000000,
      'inr': 1000000,
      'czk': 200000,
      'mxn': 200000,
      'thb': 200000,
    };
    const forgotten50 = {
      ...forgotten,
      'sek': 100000,
      'nok': 100000,
      'dkk': 100000,
      'hkd': 100000,
    };
    for (final currency in kNewFlowCurrencies) {
      expect(nextGoal(null, currency), smallTip(currency) * 20,
          reason: currency);
      expect(nextGoal(10000, currency), forgotten[currency] ?? 10000,
          reason: currency);
      expect(nextGoal(5000, currency), forgotten50[currency] ?? 5000,
          reason: currency);
      for (final chosen in [4999, 5001, 9999, 10001, 15000, 7000000]) {
        expect(nextGoal(chosen, currency), chosen, reason: currency);
      }
    }
    for (final currency in ['eur', 'usd', 'gbp', 'jpy']) {
      expect(nextGoal(null, currency), 10000, reason: currency);
    }
    expect(nextGoal(null, 'pln'), 40000);
  });

  test('a goal counts only in the currency it was saved in, and in one with '
      'the same amounts', () {
    int next(int saved, String savedIn, String currency) =>
        nextGoal(saved, currency, savedIn: savedIn);
    expect(next(4000000, 'huf', 'huf'), 4000000);
    expect(next(4000000, 'huf', 'HUF'), 4000000);
    expect(next(4000000, 'huf', 'eur'), 10000);
    expect(next(15000, 'eur', 'huf'), 4000000);
    for (final currency in ['eur', 'usd', 'gbp']) {
      expect(next(15000, 'eur', currency), 15000, reason: currency);
    }
    expect(next(10000, 'huf', 'huf'), 10000, reason: 'the artist chose it');
  });

  test('what +50 and +100 are next to a goal', () {
    for (final currency in ['eur', 'usd', 'gbp']) {
      expect(likeEachOf(const [50, 100], currency), [50, 100],
          reason: currency);
    }
    expect(likeEachOf(const [50, 100, 200], 'huf'), [20000, 40000, 80000]);
    expect(likeEachOf(const [1, 5, 10], 'sek'), [10, 50, 100]);
    expect(likeEachOf(const [50, 100], 'jpy'), [5000, 10000]);
    for (final currency in kNewFlowCurrencies) {
      expect(likeEachOf(const [1], currency).single, greaterThan(0),
          reason: currency);
    }
  });

  test('the usual amounts fit every currency of the picker', () {
    expect(usual.keys, unorderedEquals(kNewFlowCurrencies));
    for (final MapEntry(key: currency, value: amounts) in usual.entries) {
      expect(SuggestedAmounts.usual(currency).amounts, amounts,
          reason: currency);
      // The server takes them too.
      final (:min, :max) = SuggestedAmounts.limits(currency);
      expect(amounts.every((a) => a >= min && a <= max), isTrue,
          reason: currency);
    }
  });

  group('the screen', () {
    testWidgets('saves three amounts, sorted, on the page and in the band',
        (tester) async {
      final t = await _pump(tester, page: _page(), link: _link);
      expect([for (var i = 0; i < 3; i++) _field(tester, i)], ['2', '5', '10']);
      expect(find.text('Each amount can be from €1 to €10,000.'),
          findsOneWidget);

      await _type(tester, ['15', '2,50', '7']);

      expect(t.backend.names, ['updateJarProfile']);
      final args = t.backend.argsFor('updateJarProfile');
      expect(args['suggestedAmounts'], {
        'currency': 'eur',
        'amounts': [250, 700, 1500],
      });
      // The page keeps its card button: the profile is replaced as a whole.
      expect(((args['profile'] as Map)['methods'] as Map)['stripeUrl'],
          _link.url);
      expect(args['stripeLinkCurrency'], 'eur');
      expect(t.store.readBandSettings(kTestAccountId).suggestedAmounts, _own);
    });

    testWidgets('says what the card link takes, not what the page is in',
        (tester) async {
      final t = await _pump(tester,
          page: _page(currency: 'sek'), link: _link);
      await _type(tester, ['20', '50', '100']);
      final args = t.backend.argsFor('updateJarProfile');
      expect((args['profile'] as Map)['currency'], 'sek');
      expect(args['stripeLinkCurrency'], 'eur');
    });

    testWidgets('says what is wrong next to the field and sends nothing',
        (tester) async {
      final t = await _pump(tester, page: _page());
      await _type(tester, ['0.50', '7', '7']);
      expect(
          find.text(
              'Enter an amount from €1 to €10,000, for example 2.50.'),
          findsOneWidget);
      expect(find.text('Choose three different amounts.'), findsOneWidget);
      expect(t.backend.calls, isEmpty);
      expect(t.store.readBandSettings(kTestAccountId).suggestedAmounts, isNull);
    });

    testWidgets('a currency without cents takes whole numbers only',
        (tester) async {
      final t = await _pump(tester, page: _page(currency: 'jpy'));
      await _type(tester, ['300', '2.5', '900']);
      expect(
          find.text('Enter a whole number from ¥1 to ¥1,000,000, without a comma '
              'or a point.'),
          findsOneWidget);
      expect(t.backend.calls, isEmpty);
    });

    testWidgets('goes back to the usual amounts', (tester) async {
      final t = await _pump(tester,
          page: _page(), band: BandSettings(suggestedAmounts: _own));
      expect(_field(tester, 0), '2.50');
      await tester
          .tap(find.text('Go back to the usual amounts: €2 · €5 · €10'));
      await tester.pumpAndSettle();
      final args = t.backend.argsFor('updateJarProfile');
      expect(args.containsKey('suggestedAmounts'), isTrue);
      expect(args['suggestedAmounts'], isNull);
      expect(t.store.readBandSettings(kTestAccountId).suggestedAmounts, isNull);
    });

    for (final (button, band) in [
      ('Save amounts', const BandSettings()),
      (
        'Go back to the usual amounts: €2 · €5 · €10',
        BandSettings(suggestedAmounts: _own)
      ),
    ]) {
      testWidgets('two taps on "$button" in one instant save once and close '
          'only this screen', (tester) async {
        final t = await _pump(tester,
            page: _page(), band: band, home: const Text('Settings'));
        tester.state<NavigatorState>(find.byType(Navigator)).push(
            MaterialPageRoute<void>(
                builder: (_) => const SuggestedAmountsScreen()));
        await tester.pumpAndSettle();
        // Without a turn in between: the server has not answered yet.
        final at = tester.getCenter(find.text(button));
        for (final pointer in [TestPointer(1), TestPointer(2)]) {
          tester.binding
            ..handlePointerEvent(pointer.down(at))
            ..handlePointerEvent(pointer.up());
        }
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsOneWidget);
        expect(find.byType(SuggestedAmountsScreen), findsNothing);
        expect(t.backend.names, ['updateJarProfile']);
      });
    }

    testWidgets('keeps the old amounts when the page could not be changed',
        (tester) async {
      final t = await _pump(tester, page: _page(), routes: {
        'updateJarProfile': (_) => throw FakeFunctionsException('unavailable'),
      });
      await _type(tester, ['3', '6', '9']);
      expect(find.text('No connection. Check the network and try again.'),
          findsOneWidget);
      expect(t.store.readBandSettings(kTestAccountId).suggestedAmounts, isNull);
      expect(_field(tester, 2), '9', reason: 'nothing typed is lost');
    });

    testWidgets('after a change of currency shows its usual amounts',
        (tester) async {
      await _pump(tester,
          page: _page(currency: 'jpy'),
          band: BandSettings(suggestedAmounts: _own));
      expect([for (var i = 0; i < 3; i++) _field(tester, i)],
          ['500', '1000', '2000']);
      expect(find.textContaining('Go back to'), findsNothing);
    });

    testWidgets('after a change to forint shows amounts that fit',
        (tester) async {
      await _pump(tester,
          page: _page(currency: 'huf'),
          band: BandSettings(suggestedAmounts: _own));
      expect([for (var i = 0; i < 3; i++) _field(tester, i)],
          ['800', '2000', '4000']);
      expect(find.textContaining('Go back to'), findsNothing);
    });

    testWidgets('names the method that collects in another currency',
        (tester) async {
      await _pump(tester,
          page: _page(currency: 'usd', mobilepay: 'box', monzo: 'maya'));
      expect(
          find.text('MobilePay always uses EUR. Fans who choose it see the '
              'usual amounts: €2 · €5 · €10.'),
          findsOneWidget);
      expect(find.textContaining('Monzo always uses GBP'), findsOneWidget);
    });

    testWidgets('no such note when the currencies match', (tester) async {
      await _pump(tester, page: _page(mobilepay: 'box'));
      expect(find.textContaining('always uses'), findsNothing);
    });

    testWidgets('a QR code that opens Stripe: says that fans see no buttons, '
        'and keeps the amounts for a later page', (tester) async {
      final t = await _pump(tester, link: _link);
      expect(find.textContaining('opens the Stripe page directly'),
          findsOneWidget);
      await _type(tester, ['2.50', '7', '15']);
      expect(t.backend.calls, isEmpty);
      expect(t.store.readBandSettings(kTestAccountId).suggestedAmounts, _own);
    });

    testWidgets('a page behind "Cards only": says where to switch',
        (tester) async {
      await _pump(tester,
          page: _page(),
          link: _link,
          band: const BandSettings(qrMode: QrMode.stripe));
      expect(find.textContaining('is set to “Cards only”'), findsOneWidget);
      expect(find.textContaining('choose “All methods”'), findsOneWidget);
    });

    testWidgets('no page at all: says when fans will see them',
        (tester) async {
      await _pump(tester);
      expect(find.textContaining('You have no tip page yet'), findsOneWidget);
    });
  });

  group('the amounts follow the band', () {
    testWidgets('to the page the daily check makes in place of a lost one',
        (tester) async {
      final t = await _pump(
        tester,
        page: _page(),
        band: BandSettings(suggestedAmounts: _own),
        routes: {
          'updateJarProfile': (_) => throw FakeFunctionsException('not-found'),
          'createJar': _newPage,
        },
        home: RelayKeepalive(
          child: Consumer(builder: (context, ref, _) {
            ref.watch(relayLinkNoticeProvider);
            return const SizedBox();
          }),
        ),
      );
      expect(t.backend.names, ['updateJarProfile', 'createJar']);
      expect(t.backend.argsFor('createJar')['suggestedAmounts'], _own.toJson());
    });

    testWidgets('to the page with the daily check, when a save did not reach it',
        (tester) async {
      for (final own in [_own, null]) {
        final t = await _pump(
          tester,
          page: _page(),
          link: _link.copyWith(currency: 'sek'),
          band: BandSettings(suggestedAmounts: own),
          home: RelayKeepalive(key: UniqueKey(), child: const SizedBox()),
        );
        final args = t.backend.argsFor('updateJarProfile');
        expect(args.containsKey('suggestedAmounts'), isTrue);
        expect(args['suggestedAmounts'], own?.toJson());
        expect(args['stripeLinkCurrency'], 'sek');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('to the first page, made by adding a payment method',
        (tester) async {
      final t = await _pump(
        tester,
        link: _link,
        band: BandSettings(suggestedAmounts: _own),
        routes: {'createJar': _newPage},
        home: const RelayMethodScreen(method: TipMethod.revolut),
      );
      await tester.enterText(find.byType(TextField), 'maya');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(t.backend.argsFor('createJar')['suggestedAmounts'], _own.toJson());
    });

    testWidgets('and a new tip link in another currency says so to the page',
        (tester) async {
      late WidgetRef ref;
      final t = await _pump(
        tester,
        page: _page(),
        link: _link.copyWith(
            url: 'https://buy.stripe.com/test_yen', currency: 'jpy'),
        home: Consumer(builder: (_, r, _) {
          ref = r;
          return const SizedBox();
        }),
      );
      await tester.runAsync(() => ref
          .read(stripeKeyProvider.notifier)
          .followTipLink(
              ref.read(accountDataRepositoryProvider), kTestAccountId));
      final args = t.backend.argsFor('updateJarProfile');
      expect(((args['profile'] as Map)['methods'] as Map)['stripeUrl'],
          'https://buy.stripe.com/test_yen');
      expect(args['stripeLinkCurrency'], 'jpy');
      expect(args.containsKey('suggestedAmounts'), isFalse);
    });

    testWidgets('to the page made by "New tip page link"', (tester) async {
      late WidgetRef ref;
      final t = await _pump(
        tester,
        page: _page(),
        band: BandSettings(suggestedAmounts: _own),
        routes: {'createJar': _newPage},
        home: Consumer(builder: (_, r, _) {
          ref = r;
          return const SizedBox();
        }),
      );
      await tester.runAsync(() => ref
          .read(stripeKeyProvider.notifier)
          .replaceTipPage(ref.read(accountDataRepositoryProvider),
              kTestAccountId, ref.read(relayClientProvider)));
      expect(t.backend.argsFor('createJar')['suggestedAmounts'], _own.toJson());
    });
  });

  test('an old app on another device that saves its band settings does not '
      'take them away, and going back to the usual ones does', () async {
    final db = FakeFirebaseFirestore();
    final repo = FirestoreRepository(
      uid: 'uid_1',
      local: await seededStore(),
      resolveSecure: FakeSecureStore.new,
      db: db,
    );
    addTearDown(repo.dispose);
    final doc = db.doc('users/uid_1/bands/acc_cloud');
    Object? stored(DocumentSnapshot<Map<String, dynamic>> snap) =>
        (snap.data()!['bandSettings'] as Map)['suggestedAmounts'];

    await repo.saveBandSettings(
        'acc_cloud', BandSettings(suggestedAmounts: _own));
    // What a version without this setting writes, the way it writes it.
    await doc.set({
      'bandSettings': const BandSettings(lastGoalMinor: 5).toJson()
        ..remove('suggestedAmounts'),
    }, SetOptions(merge: true));
    expect(stored(await doc.get()), _own.toJson());

    await repo.saveBandSettings('acc_cloud', const BandSettings());
    expect(stored(await doc.get()), isNull);
  });
}
