import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/state/providers.dart';

import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/widgets/qr_card.dart';

import 'helpers.dart';

const _other = 'acc_2';
const _oldUrl = 'https://tip.live.tips/t/jar_old';

RelayJar _jar(String id, TipMethod method) => RelayJar(
      jarId: id,
      tipUrl: 'https://tip.live.tips/t/$id',
      artistName: 'The Foxes',
      currency: 'eur',
      revolutUsername: method == TipMethod.revolut ? 'foxes' : null,
      mobilepayBoxId: method == TipMethod.mobilepay
          ? '12345678-1234-1234-1234-123456789abc'
          : null,
      monzoUsername: method == TipMethod.monzo ? 'foxes' : null,
      createdAtMs: 0,
    );

/// TIP-129: the whole app with the real [relayLinkNoticeProvider], which
/// watches the state that writes what it shows.
void main() {
  final card = find.text('Your tip page link changed');

  /// Two bands with a tip page each; the first is open.
  Future<(ProviderContainer, LocalStore)> start(WidgetTester tester,
      {TipMethod method = TipMethod.revolut}) async {
    tester.view
      ..physicalSize = const Size(600, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = await seededStore(bandName: 'The Foxes');
    await store.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: kTestAccountId, name: 'The Foxes', createdAtMs: 0),
      BandAccount(id: _other, name: 'The Owls', createdAtMs: 1),
    ], activeId: kTestAccountId));
    final secure = FakeSecureStore();
    for (final id in [kTestAccountId, _other]) {
      await store.saveRelayJar(id, _jar('jar_$id', method));
      await secure.writeRelaySecret(id, 'sec_$id');
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(null),
        initialRelaySecretProvider.overrideWithValue('sec_$kTestAccountId'),
        relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables())),
      ],
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
    return (
      ProviderScope.containerOf(tester.element(find.byType(RootGate))),
      store,
    );
  }

  Future<void> replacePage(
      WidgetTester tester, ProviderContainer app, String band) async {
    await app.read(appStateProvider.notifier).adoptRelinkedJar(
        app.read(accountDataRepositoryProvider),
        band,
        _jar('jar_new', TipMethod.revolut),
        'sec_new',
        gone: _jar('jar_old', TipMethod.revolut));
    await tester.pumpAndSettle();
  }

  for (final method in [
    TipMethod.revolut,
    TipMethod.mobilepay,
    TipMethod.monzo,
  ]) {
    testWidgets('removing ${method.wire}, the last method, closes the page and '
        'says so', (tester) async {
      final (app, store) = await start(tester, method: method);
      tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(
              builder: (_) => RelayMethodScreen(method: method)));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Remove '));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(RelayMethodScreen), findsNothing);
      expect(find.textContaining('Printed QR codes for your tip page no longer'), findsOneWidget);
      expect(find.byType(SetupHomeScreen), findsOneWidget);
      expect(app.read(appStateProvider).relayJar, isNull);
      expect(store.readRelayJar(kTestAccountId), isNull);
    });
  }

  testWidgets('a replaced tip page shows the card on Home until it is '
      'dismissed', (tester) async {
    final (app, store) = await start(tester);
    expect(card, findsNothing);

    await replacePage(tester, app, kTestAccountId);
    expect(card, findsOneWidget);
    expect(app.read(appStateProvider).relayJar?.jarId, 'jar_new');
    expect(app.read(appStateProvider).relaySecret, 'sec_new');

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(card, findsNothing);
    expect(store.readRelayLinkReplaced(kTestAccountId), isNull);
  });

  testWidgets('an open "Show QR" window shows the new page', (tester) async {
    final (app, _) = await start(tester);
    showFullscreenQr(tester.element(find.byType(HomeScreen)),
        app.read(appStateProvider).activeQrUrl!);
    await tester.pumpAndSettle();
    final code = find.descendant(
        of: find.byType(Dialog), matching: find.byType(QrBlock));
    expect(tester.widget<QrBlock>(code).data, endsWith('/jar_$kTestAccountId'));

    await replacePage(tester, app, kTestAccountId);
    expect(tester.widget<QrBlock>(code).data, endsWith('/jar_new'));
  });

  testWidgets('removing the tip page takes the card with it', (tester) async {
    final (app, _) = await start(tester);
    await replacePage(tester, app, kTestAccountId);
    expect(app.read(relayLinkNoticeProvider), _oldUrl);

    await app.read(appStateProvider.notifier).clearRelayJar(
        app.read(accountDataRepositoryProvider), kTestAccountId);
    await tester.pumpAndSettle();
    expect(app.read(relayLinkNoticeProvider), isNull);
    expect(card, findsNothing);
  });

  testWidgets('the replaced page of a band that is not open waits for that '
      'band', (tester) async {
    final (app, _) = await start(tester);

    await replacePage(tester, app, _other);
    expect(card, findsNothing);
    expect(app.read(appStateProvider).relayJar?.jarId, 'jar_$kTestAccountId');

    final notifier = app.read(appStateProvider.notifier);
    await notifier.switchAccount(_other);
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);

    await notifier.switchAccount(kTestAccountId);
    await tester.pumpAndSettle();
    expect(card, findsNothing);
  });
}
