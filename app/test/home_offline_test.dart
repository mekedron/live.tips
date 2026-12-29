import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/stripe/stripe_problem.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/tip_tile.dart';

import 'helpers.dart';
import 'stripe_world.dart';

String _t(String key) => kEnStrings[key]!;

const _tablet = Size(800, 1600);

/// "Recent tips" on Home while the internet is gone and when it is back.
void main() {
  late StripeWorld w;
  late StripeDevice device;
  late String link;
  final tab = ValueNotifier(0);
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 3600;

  final title = find.text(_t('home.recent_tips'));
  final line = find.text(_t('home.tips.offline'));
  final empty = find.text(_t('home.tips.offline_empty'));
  final spinner = find.byType(CircularProgressIndicator);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(seconds: 1));
    }
  }

  List<String?> shown(WidgetTester tester) => [
        for (final tile in tester.widgetList<TipTile>(find.byType(TipTile)))
          tile.tip.name,
      ];

  /// How often the list was asked for since the last call.
  int fresh() {
    final sent = w.stripe.sent;
    final lists =
        sent.where((path) => path.endsWith('/checkout/sessions')).length;
    sent.clear();
    return lists;
  }

  void pay(String name, int at) => w.stripe.sessions.insert(0, {
        'account': 'A',
        'id': 'cs_$name',
        'payment_status': 'paid',
        'payment_link': {
          'id': link,
          'metadata': {'managed_by': 'live.tips'},
        },
        'amount_total': 500,
        'currency': 'eur',
        'created': now + at,
        'livemode': false,
        'custom_fields': [
          {
            'key': 'nickname',
            'text': {'value': name},
          },
        ],
      });

  /// Home without a connection, with one stored tip if [stored].
  Future<void> open(WidgetTester tester,
      {Size size = _tablet, bool stored = false, bool offline = true}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The test font is wider than ours.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tab.value = 0;
    w = StripeWorld();
    link = w.stripe.addLink();
    await tester.runAsync(() async {
      final key = fakeKey('phone');
      w.stripe.allow(key);
      await w.addBand(link: link, connection: {
        ...StripeWorld.onServer('hone'),
        'custody': 'device',
        'connectionId': 'conn_1',
        'verifiedAtMs': 1,
      });
      if (stored) {
        final tip = Tip(
          id: 'cs_First',
          amountMinor: 500,
          currency: 'eur',
          createdAt: DateTime.fromMillisecondsSinceEpoch(now * 1000),
          name: 'First',
          livemode: false,
        );
        await w.bandDoc().collection('relayTips').doc(tip.id).set(tip.toJson());
      }
      device = await w.device();
      await device.secure.writeDeviceKey(StripeWorld.band, key);
      await device.container
          .read(appStateProvider.notifier)
          .switchAccount(StripeWorld.band);
      await pumpEventQueue();
    });
    w.stripe.offline = offline;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: tab,
            builder: (_, index, _) => IndexedStack(
                index: index, children: const [HomeScreen(), SizedBox()]),
          ),
        ),
      ),
    ));
    await settle(tester);
  }

  void lifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  testWidgets('the card loads without a tap or a circle once the connection is '
      'back, and is not asked for again', (tester) async {
    await open(tester);
    expect(empty, findsOneWidget);
    for (var i = 0; i < 40; i++) {
      await wait(tester, 1);
      expect(empty, findsOneWidget);
      expect(spinner, findsNothing);
    }
    w.stripe.offline = false;
    pay('First', 0);
    for (var i = 0; i < 16; i++) {
      await wait(tester, 1);
      expect(spinner, findsNothing);
    }
    expect(empty, findsNothing);
    expect(shown(tester), ['First']);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0);
  });

  testWidgets('it is tried less and less often', (tester) async {
    await open(tester);
    fresh();
    await wait(tester, 30);
    expect(fresh(), inInclusiveRange(3, 5));
    await wait(tester, 60);
    expect(fresh(), inInclusiveRange(3, 4));
  });

  testWidgets('a try keeps the line and the stored tips in their place, and a '
      'tap during it shows the circle', (tester) async {
    await open(tester, stored: true);
    expect(line, findsOneWidget);
    expect(shown(tester), ['First']);
    final place = tester.getRect(line);
    final tile = tester.getRect(find.byType(TipTile));
    fresh();
    final held = Completer<void>();
    w.stripe
      ..offline = false
      ..slow = (_, _) => held.future;
    pay('First', 0);
    await wait(tester, 5);
    expect(fresh(), 1);
    expect(spinner, findsNothing);
    expect(tester.getRect(line), place);
    expect(tester.getRect(find.byType(TipTile)), tile);

    await tester.tap(find.text(_t('stripe.late.retry')));
    await tester.pump();
    expect(spinner, findsOneWidget);
    expect(fresh(), 0, reason: 'the answer is on its way');
    held.complete();
    await settle(tester);
    expect(spinner, findsNothing);
    expect(line, findsNothing);
    expect(shown(tester), ['First']);
  });

  testWidgets('a tap between two tries shows the circle, the next try does not',
      (tester) async {
    await open(tester);
    fresh();
    var held = Completer<void>();
    w.stripe
      ..offline = false
      ..slow = (_, _) => held.future;
    await tester.tap(find.text(_t('stripe.late.retry')));
    await tester.pump();
    expect(spinner, findsOneWidget);
    // Lost again.
    w.stripe.offline = true;
    await wait(tester, 10);
    expect(spinner, findsNothing);
    expect(empty, findsOneWidget);
    fresh();
    held.complete();
    held = Completer<void>();
    w.stripe.offline = false;
    for (var i = 0; i < 16 && w.stripe.sent.isEmpty; i++) {
      await wait(tester, 1);
    }
    expect(fresh(), 1);
    expect(spinner, findsNothing);
    held.complete();
    await settle(tester);
    expect(empty, findsNothing);
  });

  testWidgets('nobody is asked while Home or the app is hidden',
      (tester) async {
    await open(tester);
    tab.value = 1;
    await settle(tester);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0, reason: 'another tab');
    tab.value = 0;
    await wait(tester, 5);
    expect(fresh(), greaterThan(0));

    lifecycle(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await settle(tester);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0, reason: 'the app');
    lifecycle(tester, [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    expect(spinner, findsNothing);
    await wait(tester, 10);
    expect(fresh(), greaterThan(1));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
    await wait(tester, 2);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0, reason: 'a page above');
    w.stripe.offline = false;
    pay('First', 0);
    navigator.pop();
    await wait(tester, 5);
    expect(shown(tester), ['First']);
  });

  testWidgets('nobody is asked during a set', (tester) async {
    await open(tester);
    final live = device.container.read(liveSessionProvider.notifier);
    await tester.runAsync(() => live.start(goalMinor: 1000));
    expect(device.container.read(liveSessionProvider), isNotNull);
    await wait(tester, 5);
    w.stripe.homeLists = 0;
    w.stripe.offline = false;
    await wait(tester, 60);
    expect(w.stripe.homeLists, 0);
    await tester.pumpWidget(const SizedBox());
    device.container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('only a lost connection is tried again', (tester) async {
    await open(tester);
    await wait(tester, 5);
    expect(fresh(), greaterThan(1));
    w.stripe
      ..outage = true
      ..offline = false;
    await wait(tester, 16);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0);
  });

  testWidgets('nobody is asked where the card is not shown: on a phone',
      (tester) async {
    await open(tester, size: const Size(390, 1600));
    expect(title, findsNothing);
    // Something else on Home listens to the same answer.
    final other =
        device.container.listen(recentTipsProvider, (_, _) {});
    await settle(tester);
    expect(other.read().value?.problem, isNotNull);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0);

    // A wider window shows the card, with the answer that is already there.
    tester.view.physicalSize = _tablet;
    await tester.pump();
    expect(empty, findsOneWidget);
    await wait(tester, 5);
    expect(fresh(), greaterThan(0));
  });

  testWidgets('nor without a tip link and without tips', (tester) async {
    await open(tester, offline: false);
    expect(title, findsOneWidget);
    // A disconnect that is cut off after the tip link.
    w.liveTips.unreachable = 'stripeDisconnect';
    await tester.runAsync(() => expectLater(
        device.stripe.disconnect(StripeWorld.band),
        throwsA(isA<StripeTipLinkOff>())));
    w.stripe.offline = true;
    device.container.invalidate(recentTipsProvider);
    await settle(tester);
    expect(device.container.read(recentTipsProvider).value?.problem,
        StripeProblem.offline);
    expect(title, findsNothing);
    fresh();
    await wait(tester, 60);
    expect(fresh(), 0);
  });

  testWidgets('nothing goes on after Home is gone', (tester) async {
    await open(tester);
    await tester.pumpWidget(const SizedBox());
    fresh();
    await wait(tester, 30);
    expect(fresh(), 0);
  });
}
