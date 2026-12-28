import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/fx_rates.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/history/session_detail_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/stage_hud.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/live/stage/stage_types.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';

/// Amounts on screen when tips or sets come in more than one currency.
/// At these rates £8.50 is €10 and $11 is €10.

class _SilentSource extends TipSource {
  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async => const [];

  @override
  String? get cursor => null;
}

const _relayJar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'The Midnight Foxes',
  currency: 'eur',
  revolutUsername: 'foxy',
  createdAtMs: 1,
);

Tip _tip(int amountMinor, String currency, {String name = 'Maya'}) =>
    Tip.relayTip(
      amountMinor: amountMinor,
      currency: currency,
      method: TipMethod.monzo,
      name: name,
      ts: DateTime(2026, 7, 11).millisecondsSinceEpoch,
      serial: amountMinor,
      relayId: '$currency$amountMinor$name',
    );

LiveSession _set(String id, List<Tip> tips, {String currency = 'eur'}) =>
    LiveSession(
      id: id,
      startedAt: DateTime(2026, 7, 11, 20),
      endedAt: DateTime(2026, 7, 11, 21),
      currency: currency,
      goalMinor: 0,
      tips: tips,
    );

/// A device with [sets], oldest first, and a fresh table of rates.
Future<LocalStore> _store({
  List<LiveSession> sets = const [],
  List<Tip> tipsWithoutSet = const [],
}) async {
  final store = await seededStore(accountValues: {
    LocalStore.kRelayJarBase: jsonEncode(_relayJar.toJson()),
    if (sets.isNotEmpty)
      LocalStore.kHistoryBase: jsonEncode([for (final s in sets) s.toJson()]),
    if (tipsWithoutSet.isNotEmpty)
      LocalStore.kRelayHistoryBase:
          jsonEncode([for (final t in tipsWithoutSet) t.toJson()]),
  });
  await store.saveFxRates(FxRates(
    base: 'eur',
    rates: const {'gbp': 0.85, 'usd': 1.10},
    fetchedAt: DateTime.now(),
  ));
  return store;
}

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: home,
    );

void _desktop(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// One tab of the app without the bar or rail around it.
Future<void> _pumpTab(WidgetTester tester, LocalStore store, Widget tab,
    {required bool desktop}) async {
  if (desktop) _desktop(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(SecureStore()),
    ],
    child: _app(AppShellScope(
      select: (_) {},
      isRail: desktop,
      child: Scaffold(body: tab),
    )),
  ));
  await tester.pump();
}

Future<void> _pumpHistory(WidgetTester tester, LocalStore store,
        {required bool desktop}) =>
    _pumpTab(tester, store, const HistoryScreen(), desktop: desktop);

Future<void> _pumpHome(WidgetTester tester, LocalStore store) =>
    _pumpTab(tester, store, const HomeScreen(), desktop: true);

/// The figures above the tabs: label → value.
Map<String, String> _stats(WidgetTester tester) => {
      for (final card in tester.widgetList<LtStatCard>(find.byType(LtStatCard)))
        card.label: card.value,
    };

/// Demo mode with nothing but the tips a test puts in, on the classic stage.
ProviderContainer _demo(LocalStore store) {
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (message) async => codec.encodeMessage(<Object?>[null]),
  );
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(store),
    secureStoreProvider.overrideWithValue(SecureStore()),
    tipSourceFactoryProvider.overrideWithValue(
        ({required demo, required apiKey, required jar}) => _SilentSource()),
    stageCapabilityProvider.overrideWithValue(false),
  ]);
  addTearDown(container.dispose);
  container.read(appStateProvider.notifier).enterDemo();
  return container;
}

/// The LIVE pill pulses forever, so pumpAndSettle never settles on the stage.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  group('the biggest tip is shown in the currency the fan paid', () {
    testWidgets('on the Home card for the last set', (tester) async {
      await _pumpHome(
          tester, await _store(sets: [_set('a', [_tip(200, 'eur'), _tip(1300, 'gbp')])]));
      expect(find.text('Biggest tip'), findsOneWidget);
      expect(find.text('£13 · Maya'), findsOneWidget);
    });

    testWidgets('in "Session done"', (tester) async {
      final container = _demo(await _store());
      final live = container.read(liveSessionProvider.notifier);
      await live.start(goalMinor: 10000);
      final set = container.read(liveSessionProvider)!.session;
      final other = set.currency == 'gbp' ? 'eur' : 'gbp';
      final paid = other == 'gbp' ? '£13' : '€13';
      set
        ..addTip(_tip(200, set.currency))
        ..addTip(_tip(1300, other));

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: _app(const LiveScreen()),
      ));
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await _settle(tester);
      await tester.tap(find.text('Stop'));
      await _settle(tester);
      expect(find.text('Session done'), findsOneWidget);
      expect(find.textContaining('$paid '), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('on the classic stage', (tester) async {
      final set = _set('a', [_tip(200, 'eur'), _tip(1300, 'gbp')])
        ..fx = (await _store()).readFxRates();
      await tester.pumpWidget(ProviderScope(
        child: _app(Scaffold(
          body: ClassicStage(
              snapshot: StageSnapshot.fromState(LiveState(session: set))),
        )),
      ));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('£13'), findsWidgets);
      expect(find.textContaining('€13'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('a saved set with tips in two currencies', () {
    // €2 is the larger number of cents only while the £ tip counts as nothing.
    final mixed = _set('a', [_tip(200, 'eur', name: 'Ann'), _tip(850, 'gbp')]);

    testWidgets('Home counts all of it and marks what it converted',
        (tester) async {
      await _pumpHome(tester, await _store(sets: [mixed]));
      expect(find.text('≈ €12'), findsOneWidget, reason: 'total');
      expect(find.text('≈ €6'), findsOneWidget, reason: 'average');
      expect(find.text('£8.50 · Maya'), findsOneWidget, reason: 'biggest');
    });

    testWidgets('History and the page of the set say the same', (tester) async {
      final store = await _store(sets: [mixed]);
      await _pumpHistory(tester, store, desktop: true);
      expect(_stats(tester),
          containsPair('All-time total', '≈ €12'));
      expect(_stats(tester), containsPair('Average tip', '≈ €6'));
      expect(find.text('≈ €12'), findsNWidgets(2), reason: 'total and card');

      await tester.tap(find.textContaining('2 tips'));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byType(SessionDetailScreen),
              matching: find.text('≈ €12')),
          findsOneWidget);
    });
  });

  testWidgets('an unfinished set counts all of it, before and after "Resume it"',
      (tester) async {
    final store = await _store();
    await store.saveActiveSession(
      LocalStore.kDemoAccountId,
      LiveSession(
        id: 'unfinished',
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        currency: 'eur',
        goalMinor: 10000,
        tips: [_tip(200, 'eur'), _tip(850, 'gbp')],
      ),
      null,
    );
    tester.view.physicalSize = const Size(700, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = _demo(store);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: _app(AppShellScope(
        select: (_) {},
        isRail: false,
        child: const Scaffold(body: HomeScreen()),
      )),
    ));
    await _settle(tester);

    final summary = find.textContaining('2 tips (≈ €12)');
    expect(summary, findsOneWidget, reason: 'the line on Home');

    Finder inDialog() =>
        find.descendant(of: find.byType(AlertDialog), matching: summary);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await _settle(tester);
    expect(find.text('Discard this session?'), findsOneWidget);
    expect(inDialog(), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);

    await tester.tap(find.text('Go live'));
    await _settle(tester);
    expect(find.text('Unfinished session found'), findsOneWidget);
    expect(inDialog(), findsOneWidget);
    await tester.tap(find.text('Resume it'));
    await _settle(tester);
    expect(find.byType(LiveScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(tester);
    expect(
        find.text('Return to session · ≈ €12 so far'), findsOneWidget);

    // A change of the goal saves the set again.
    final live = container.read(liveSessionProvider.notifier);
    live.editGoal(20000);
    await _settle(tester);
    final saved = store.readActiveSession(LocalStore.kDemoAccountId)!;
    expect(saved.goalMinor, 20000);
    expect(saved.fx, isNull);
    expect(saved.totalMinor, 200, reason: 'the rates are not stored');

    await live.stop();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the 3D stage marks a converted total in both lines',
      (tester) async {
    final set = LiveSession(
      id: 'a',
      startedAt: DateTime(2026, 7, 11, 20),
      currency: 'eur',
      goalMinor: 10000,
      tips: [_tip(200, 'eur'), _tip(850, 'gbp')],
    )..fx = (await _store()).readFxRates();
    await tester.pumpWidget(_app(Scaffold(
      body: StageHud(
          snapshot: StageSnapshot.fromState(LiveState(session: set))),
    )));
    expect(find.text('≈ €12'), findsOneWidget);
    expect(find.textContaining('≈ €12 '), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('the totals in History', () {
    testWidgets('bring sets in two currencies into that of the newest',
        (tester) async {
      final store = await _store(sets: [
        _set('old', [_tip(1100, 'usd')], currency: 'usd'),
        _set('new', [_tip(2000, 'eur')]),
      ]);
      await _pumpHistory(tester, store, desktop: true);
      expect(_stats(tester), {
        'All-time total': '≈ €30',
        'Tips': '2',
        'Sessions': '2',
        'Average tip': '≈ €15',
      });
    });

    testWidgets('are exact when nothing was converted', (tester) async {
      final store = await _store(sets: [
        _set('empty', const [], currency: 'usd'),
        _set('new', [_tip(2000, 'eur')]),
      ]);
      await _pumpHistory(tester, store, desktop: true);
      expect(_stats(tester), containsPair('All-time total', '€20'));
      expect(_stats(tester), containsPair('Average tip', '€20'));
    });

    for (final desktop in [false, true]) {
      testWidgets(
          'leave out tips without a set, and say so '
          '(${desktop ? 'desktop' : 'phone'})', (tester) async {
        final store = await _store(
          sets: [_set('a', [_tip(2000, 'eur')])],
          tipsWithoutSet: [_tip(1300, 'gbp', name: 'Ann')],
        );
        await _pumpHistory(tester, store, desktop: desktop);
        expect(_stats(tester),
            containsPair(desktop ? 'All-time total' : 'All-time', '€20'));
        expect(_stats(tester), containsPair('Tips', '1'));
        expect(find.text('Only tips from your sessions are counted here.'),
            findsOneWidget);
        await tester.tap(find.text('Monzo'));
        await tester.pump();
        expect(find.text('£13'), findsOneWidget, reason: 'listed by method');
      });
    }
  });
}
