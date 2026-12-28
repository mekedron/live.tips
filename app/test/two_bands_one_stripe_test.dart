import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/stripe/stripe_problem.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/stripe/stripe_tips_line.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/tip_tile.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Where the key is, which decides how the list of Stripe is read.
enum _Key { onDevice, onServer }

const _other = 'acc_other';

/// An artist with two bands on one Stripe account. The band that is open is
/// [_Case.band].
class _Case {
  _Case(this.kind);

  final _Key kind;
  final w = StripeWorld();
  late ProviderContainer container;
  late final String own = w.stripe.addLink();
  late final String others = w.stripe.addLink();
  late final String othersSong = w.stripe.addLink();
  int _clock = 1000;

  String get band => kind == _Key.onDevice ? kTestAccountId : StripeWorld.band;

  AccountDataRepository get repo =>
      container.read(accountDataRepositoryProvider);

  Future<void> start({bool twoBands = true}) async {
    final key = fakeKey('both');
    w.stripe.allow(key);
    final settings = BandSettings(
      songRequests: SongRequestSettings(songs: [
        SongEntry(
          id: 'sng_1',
          title: 'Wonderwall',
          stripe: StripeSongLink(
            productId: 'prod_s',
            priceId: 'price_s',
            paymentLinkId: othersSong,
            url: 'https://buy.stripe.com/$othersSong',
            priceMinor: 500,
            title: 'Wonderwall',
          ),
        ),
      ]),
    );
    if (kind == _Key.onServer) {
      w.liveTips.serverKey = key;
      await w.addBand(link: own, connection: StripeWorld.onServer('both'));
      if (twoBands) {
        await w.addBand(
            id: _other,
            name: 'Quiet Owls',
            link: others,
            settings: settings.toJson());
      }
      final device = await w.device();
      container = device.container;
      await container.read(appStateProvider.notifier).switchAccount(band);
      await pumpEventQueue();
      return;
    }
    final store = await seededStore(bandName: 'Neon Foxes');
    await store.saveTipJar(band, w.jar(own));
    if (twoBands) {
      await store.saveAccountsRegistry(const AccountsRegistry(
        accounts: [
          BandAccount(id: kTestAccountId, name: 'Neon Foxes', createdAtMs: 0),
          BandAccount(id: _other, name: 'Quiet Owls', createdAtMs: 1),
        ],
        activeId: kTestAccountId,
      ));
      await store.saveTipJar(_other, w.jar(others));
      await store.saveBandSettings(_other, settings);
    }
    final secure = FakeSecureStore();
    await secure.writeApiKey(band, key);
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(key),
      stripeHttpClientProvider.overrideWithValue(w.stripe.client),
    ]);
    addTearDown(container.dispose);
    container.listen(appStateProvider, (_, _) {});
  }

  /// [count] payments through [link], each newer than everything before.
  void pay(String link, String name, {int count = 1, bool paid = true}) {
    for (var i = 1; i <= count; i++) {
      w.stripe.sessions.insert(0, {
        'account': 'A',
        'id': 'cs_${name}_$i',
        'payment_status': paid ? 'paid' : 'unpaid',
        'payment_link': {
          'id': link,
          'metadata': {'managed_by': 'live.tips'},
        },
        'amount_total': 500,
        'currency': 'eur',
        'created': _clock++,
        'livemode': false,
        'custom_fields': [
          {
            'key': 'nickname',
            'text': {'value': '$name $i'},
          },
        ],
      });
    }
  }

  Tip stored(String name) => Tip(
        id: 'cs_${name}_1',
        amountMinor: 500,
        currency: 'eur',
        createdAt: DateTime(2026),
        name: '$name 1',
      );

  Future<LatestCardTips> latest() async {
    container.listen(recentTipsProvider, (_, _) {});
    await pumpEventQueue(times: 200);
    return container.read(recentTipsProvider).requireValue;
  }

  /// The names Home gets, newest first.
  Future<List<String?>> home() async =>
      [for (final tip in (await latest()).tips!) tip.name];

  int get lists => w.stripe.requests
      .where((r) => r.path == 'checkout/sessions')
      .length;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> openHistory(WidgetTester tester,
      {Size size = const Size(390, 1600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const Scaffold(body: HistoryScreen()),
      ),
    ));
    await settle(tester);
    await tester.tap(find.text(kEnStrings['history.tab_tips']!).last);
    await settle(tester);
  }
}

/// The names in the list of History, top to bottom.
List<String?> _shown(WidgetTester tester) => [
      for (final tile in tester.widgetList<TipTile>(
          find.byType(TipTile, skipOffstage: false)))
        tile.tip.name,
    ];

void main() {
  for (final kind in _Key.values) {
    group('two bands on one Stripe account, key ${kind.name}:', () {
      late _Case c;
      setUp(() => c = _Case(kind));

      test('Home leaves out what came through the tip link of the other band',
          () async {
        await c.start();
        c.pay(c.own, 'Fox');
        c.pay(c.others, 'Owl');
        expect(await c.home(), ['Fox 1']);
      });

      test('and through a song link of the other band', () async {
        await c.start();
        c.pay(c.own, 'Fox');
        c.pay(c.othersSong, 'Song');
        expect(await c.home(), ['Fox 1']);
      });

      test('a replaced link of this band stays', () async {
        await c.start();
        c.pay(c.w.stripe.addLink(), 'Old');
        expect(await c.home(), ['Old 1']);
      });

      test('a replaced link of the other band goes once its tip is stored '
          'there, and only there', () async {
        await c.start();
        final old = c.w.stripe.addLink();
        c.pay(old, 'OldOwl');
        c.pay(old, 'Both');
        await c.repo.appendRelayHistory(
            _other, [c.stored('OldOwl'), c.stored('Both')]);
        await c.repo.appendRelayHistory(c.band, [c.stored('Both')]);
        expect(await c.home(), ['Both 1']);
      });

      test('Home has five tips when the other band got the newest ones',
          () async {
        await c.start();
        c.pay(c.own, 'Fox', count: 7);
        c.pay(c.others, 'Owl', count: 130);
        expect(await c.home(), ['Fox 7', 'Fox 6', 'Fox 5', 'Fox 4', 'Fox 3']);
      });

      test('Home stops asking after five pages', () async {
        await c.start();
        c.pay(c.own, 'Fox');
        c.pay(c.others, 'Owl', count: 600);
        expect(await c.home(), isEmpty);
        expect(c.lists, 5);
      });

      test('Home says so when a further page does not come', () async {
        await c.start();
        c.pay(c.others, 'Owl', count: 30);
        c.w.stripe.onRequest = (_) async => c.w.stripe.outage = c.lists > 1;
        final latest = await c.latest();
        expect(latest.tips, isNull);
        expect(latest.problem, StripeProblem.busy);
      });

      test('one band: Home asks once and shows the newest five', () async {
        await c.start(twoBands: false);
        c.pay(c.own, 'Fox', count: 4);
        c.pay(c.others, 'Owl', count: 4);
        expect(await c.home(), ['Owl 4', 'Owl 3', 'Owl 2', 'Owl 1', 'Fox 4']);
        expect(c.lists, 1);
      });

      testWidgets('History goes on after a page of the other band',
          (tester) async {
        await tester.runAsync(c.start);
        c.pay(c.own, 'Fox', count: 3);
        c.pay(c.others, 'Owl', count: 60);
        c.pay(c.othersSong, 'Song', count: 60);
        await c.openHistory(tester);
        expect(_shown(tester), ['Fox 3', 'Fox 2', 'Fox 1']);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });

      testWidgets('History goes on after a page nobody paid', (tester) async {
        await tester.runAsync(c.start);
        c.pay(c.own, 'Fox', count: 3);
        c.pay(c.own, 'Open', count: 30, paid: false);
        await c.openHistory(tester);
        expect(_shown(tester), ['Fox 3', 'Fox 2', 'Fox 1']);
      });

      for (final (device, size) in [
        ('phone', const Size(390, 1600)),
        ('wide', const Size(1300, 1600)),
      ]) {
        testWidgets('History offers the rest after a long stretch of the '
            'other band, $device', (tester) async {
          await tester.runAsync(c.start);
          c.pay(c.own, 'Fox');
          c.pay(c.others, 'Owl', count: 600);
          await c.openHistory(tester, size: size);
          expect(find.text('Fox 1'), findsNothing);
          expect(find.text(kEnStrings['history.tips_empty']!), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          await tester.tap(find.text(kEnStrings['history.load_more']!));
          await c.settle(tester);
          expect(find.text('Fox 1'), findsOneWidget);
          expect(find.text(kEnStrings['history.load_more']!), findsNothing);
        });
      }

      testWidgets('History, when a later page fails before any tip of this '
          'band: it says why', (tester) async {
        await tester.runAsync(c.start);
        c.pay(c.own, 'Fox');
        c.pay(c.others, 'Owl', count: 60);
        c.w.stripe.onRequest = (_) async => c.w.stripe.outage = c.lists > 1;
        await c.openHistory(tester);
        expect(find.byType(StripeTipsLine), findsOneWidget);
        c.w.stripe.onRequest = null;
        c.w.stripe.outage = false;
        await tester.tap(find.text(kEnStrings['stripe.late.retry']!));
        await c.settle(tester);
        expect(_shown(tester), ['Fox 1']);
      });

      testWidgets('one band: History keeps every payment', (tester) async {
        await tester.runAsync(() => c.start(twoBands: false));
        c.pay(c.own, 'Fox', count: 2);
        c.pay(c.others, 'Owl');
        await c.openHistory(tester);
        expect(_shown(tester), ['Owl 1', 'Fox 2', 'Fox 1']);
        expect(c.lists, 1);
      });
    });
  }

  group('what is stored for the other band arrives after the answer of Stripe:',
      () {
    /// On the server only: the device has not asked for it yet.
    Future<_Case> late() async {
      final c = _Case(_Key.onServer);
      await c.start();
      final old = c.w.stripe.addLink();
      c.pay(c.own, 'Fox');
      c.pay(old, 'OldOwl');
      final tip = c.stored('OldOwl');
      await c.w
          .bandDoc(_other)
          .collection('relayTips')
          .doc(tip.id)
          .set(tip.toJson());
      return c;
    }

    test('Home', () async {
      final c = await late();
      expect(await c.home(), ['Fox 1']);
      expect(c.lists, 2);
    });

    testWidgets('History', (tester) async {
      final c = (await tester.runAsync(late))!;
      await c.openHistory(tester);
      expect(_shown(tester), ['Fox 1']);
    });
  });
}
