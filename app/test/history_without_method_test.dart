import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/tip_tile.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// The real one reads the band from the notifier that refreshes it, which
/// Riverpod refuses in debug builds only.
class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

const _relayJar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: '',
  currency: 'eur',
  revolutUsername: 'foxes',
  createdAtMs: 0,
);
const _tipJar = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/x',
  currency: 'eur',
  displayName: '',
  livemode: false,
);

Tip _cardTip(String name) => Tip(
      id: 'cs_$name',
      amountMinor: 500,
      currency: 'eur',
      createdAt: DateTime.utc(2026, 7, 3, 21),
      name: name,
      livemode: false,
    );

final _revolutTip = Tip.relayTip(
  amountMinor: 700,
  currency: 'eur',
  method: TipMethod.revolut,
  name: 'Maya',
  message: 'Encore!',
  ts: 1751500000000,
  serial: 0,
);

LiveSession _set(List<Tip> tips) => LiveSession(
      id: 'ses_1',
      startedAt: DateTime.utc(2026, 7, 3, 20),
      endedAt: DateTime.utc(2026, 7, 3, 22),
      currency: 'eur',
      goalMinor: 10000,
      tips: tips,
    );

/// TIP-113: a profile without a payment method leads to the tips it has.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void size(WidgetTester tester, [Size size = const Size(600, 1600)]) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Starts the app on what is stored. Again is a restart.
  Future<ProviderContainer> start(
      WidgetTester tester, LocalStore store, FakeSecureStore secure) async {
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider
            .overrideWithValue(await secure.readApiKey(kTestAccountId)),
        initialRelaySecretProvider
            .overrideWithValue(await secure.readRelaySecret(kTestAccountId)),
        relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables())),
        relayLinkNoticeProvider.overrideWith(_NoNotice.new),
      ],
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RootGate)));
  }

  final history = find.text('History');

  void expectNoHistory() {
    expect(find.byType(SetupHomeScreen), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(history, findsNothing);
  }

  /// Opens [tab] of History and reads the names of the fans there.
  Future<List<String?>> read(WidgetTester tester, String tab) async {
    expect(history, findsOneWidget);
    await tester.tap(history);
    await tester.pumpAndSettle();
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
    return [
      for (final tile in tester.widgetList<TipTile>(find.byType(TipTile)))
        tile.tip.name,
    ];
  }

  testWidgets('a card tip from outside a set is there after Stripe was '
      'disconnected, also after a restart', (tester) async {
    size(tester);
    final store = await seededStore(bandName: 'The Foxes');
    final secure = FakeSecureStore();
    await store.saveTipJar(kTestAccountId, _tipJar);
    await secure.writeApiKey(kTestAccountId, 'rk_' 'test_1');
    await store.appendRelayHistory(kTestAccountId, [_cardTip('Owl')]);
    final app = await start(tester, store, secure);

    await app.read(appStateProvider.notifier).disconnectStripe(
        app.read(accountDataRepositoryProvider), kTestAccountId);
    await tester.pumpAndSettle();
    expect(app.read(appStateProvider).connected, isFalse);
    expect(await read(tester, 'Tips'), ['Owl']);

    await start(tester, store, secure);
    expect(await read(tester, 'Tips'), ['Owl']);
  });

  testWidgets('a Revolut tip is there after the tip page was removed, also '
      'after a restart', (tester) async {
    size(tester);
    final store = await seededStore(bandName: 'The Foxes');
    final secure = FakeSecureStore();
    await store.saveRelayJar(kTestAccountId, _relayJar);
    await secure.writeRelaySecret(kTestAccountId, 'sec_1');
    await store.appendRelayHistory(kTestAccountId, [_revolutTip]);
    final app = await start(tester, store, secure);

    await app.read(appStateProvider.notifier).clearRelayJar(
        app.read(accountDataRepositoryProvider), kTestAccountId);
    await tester.pumpAndSettle();
    expect(app.read(appStateProvider).connected, isFalse);
    expect(await read(tester, 'Revolut'), ['Maya']);
    expect(find.text('Stripe'), findsNothing,
        reason: 'no empty tab for card tips');

    await start(tester, store, secure);
    expect(await read(tester, 'Revolut'), ['Maya']);
  });

  testWidgets('a tip in a set is enough, a set without tips is not',
      (tester) async {
    size(tester);
    final secure = FakeSecureStore();
    final empty = await seededStore(bandName: 'The Foxes');
    await empty.appendSessionToHistory(kTestAccountId, _set([]));
    await start(tester, empty, secure);
    expectNoHistory();

    final store = await seededStore(bandName: 'The Foxes');
    await store.appendSessionToHistory(kTestAccountId, _set([_cardTip('Owl')]));
    await start(tester, store, secure);
    expect(await read(tester, 'Tips'), ['Owl']);
  });

  testWidgets('a profile without tips has Home and Settings', (tester) async {
    size(tester);
    await start(
        tester, await seededStore(bandName: 'The Foxes'), FakeSecureStore());
    expectNoHistory();
  });

  testWidgets('a wide window lists the card tips too', (tester) async {
    size(tester, const Size(1400, 1200));
    // The test font is wider than ours.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = await seededStore(bandName: 'The Foxes');
    await store.appendRelayHistory(kTestAccountId, [_cardTip('Owl')]);
    await start(tester, store, FakeSecureStore());
    await tester.tap(history);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tips').last);
    await tester.pumpAndSettle();
    expect(find.text('Owl'), findsOneWidget);
  });

  testWidgets('another profile shows its own tips, or no History',
      (tester) async {
    size(tester);
    final store = await seededStore(bandName: 'The Foxes');
    await store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: kTestAccountId, name: 'The Foxes', createdAtMs: 0),
      BandAccount(id: 'acc_2', name: 'The Owls', createdAtMs: 1),
      BandAccount(id: 'acc_3', name: 'The Newts', createdAtMs: 2),
    ], activeId: kTestAccountId));
    await store.appendRelayHistory(kTestAccountId, [_cardTip('Owl')]);
    await store.appendRelayHistory('acc_2', [_cardTip('Finn')]);
    final app = await start(tester, store, FakeSecureStore());
    expect(await read(tester, 'Tips'), ['Owl']);

    await app.read(appStateProvider.notifier).switchAccount('acc_2');
    await tester.pumpAndSettle();
    expect(await read(tester, 'Tips'), ['Finn']);

    await app.read(appStateProvider.notifier).switchAccount('acc_3');
    await tester.pumpAndSettle();
    expectNoHistory();
  });

  testWidgets('signed in, History appears when the stored tips arrive',
      (tester) async {
    size(tester);
    final w = StripeWorld();
    late final StripeDevice device;
    await tester.runAsync(() async {
      await w.addBand();
      device = await w.device();
      await pumpEventQueue();
    });
    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 50));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container, child: const LiveTipsApp()));
    await settle();
    expectNoHistory();

    await tester.runAsync(() => w
        .bandDoc(StripeWorld.band)
        .collection('relayTips')
        .doc('cs_Owl')
        .set(_cardTip('Owl').toJson()));
    await settle();
    expect(await read(tester, 'Tips'), ['Owl']);
  });
}
