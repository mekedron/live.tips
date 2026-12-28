import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/notifications/notifications_bell.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/tip_tile.dart';

import 'helpers.dart';
import 'stripe_world.dart';

String _t(String key) => kEnStrings[key]!;

const _other = 'acc_other';

/// An artist with an account whose key is on this phone. Tips outside a set
/// reach the band through the server.
class _Case {
  final w = StripeWorld();
  late final String link = w.stripe.addLink();
  late StripeDevice device;

  /// An hour ago, in seconds.
  final first = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 3600;

  /// The tab of the shell: the bell on Home, or History.
  final tab = ValueNotifier(0);

  Future<void> start() async {
    final key = fakeKey('phone');
    w.stripe.allow(key);
    for (final id in [StripeWorld.band, _other]) {
      await w.addBand(id: id, link: link, connection: {
        ...StripeWorld.onServer('hone'),
        'custody': 'device',
        'connectionId': 'conn_$id',
        'verifiedAtMs': 1,
      });
    }
    device = await w.device();
    await device.secure.writeDeviceKey(StripeWorld.band, key);
    await device.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await pumpEventQueue();
  }

  /// Stripe lists the payment, made [at] seconds after [first].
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
        'created': first + at,
        'livemode': false,
        'custom_fields': [
          {
            'key': 'nickname',
            'text': {'value': name},
          },
        ],
      });

  /// What the server writes for a tip outside a set.
  Future<void> store(String name, int at, {String band = StripeWorld.band}) async {
    final tip = Tip(
      id: 'cs_$name',
      amountMinor: 500,
      currency: 'eur',
      createdAt: DateTime.fromMillisecondsSinceEpoch((first + at) * 1000),
      name: name,
      livemode: false,
    );
    await w.bandDoc(band).collection('relayTips').doc(tip.id).set(tip.toJson());
    await w.db.doc('users/${StripeWorld.uid}/notifications/${tip.id}').set({
      'kind': 'tip',
      'bandId': band,
      'tipId': tip.id,
      'amountMinor': 500,
      'currency': 'eur',
      'name': name,
      'createdAtMs': tip.createdAt.millisecondsSinceEpoch,
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester tester, {bool history = true}) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    // The test font is wider than ours.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: tab,
            builder: (_, index, _) => IndexedStack(index: index, children: [
              const Center(child: NotificationsBell()),
              if (history) const HistoryScreen(),
            ]),
          ),
        ),
      ),
    ));
    await settle(tester);
  }

  Future<void> goTo(WidgetTester tester, int index) async {
    tab.value = index;
    await settle(tester);
  }

  Future<void> openTips(WidgetTester tester) async {
    await goTo(tester, 1);
    await tester.tap(find.text(_t('history.tab_tips')).last);
    await settle(tester);
  }
}

List<String?> _shown(WidgetTester tester) => [
      for (final tile in tester.widgetList<TipTile>(find.byType(TipTile)))
        tile.tip.name,
    ];

void main() {
  late _Case c;
  setUp(() => c = _Case());

  testWidgets('the bell loads the tips it counts, of every band, before '
      'History asks for them', (tester) async {
    await tester.runAsync(() async {
      await c.start();
      await c.store('Maya', 1);
      await c.store('Owl', 2, band: _other);
    });
    await c.open(tester, history: false);
    expect(find.text('2'), findsOneWidget);
    // The first read of a band only starts its loading and finds nothing.
    final repo = c.device.container.read(accountDataRepositoryProvider);
    expect([for (final t in repo.readRelayHistory(StripeWorld.band)) t.name],
        ['Maya']);
    expect([for (final t in repo.readRelayHistory(_other)) t.name], ['Owl']);
  });

  testWidgets('a tip that came after the list was read is in it',
      (tester) async {
    await tester.runAsync(c.start);
    c.pay('First', 1);
    await c.open(tester);
    await c.openTips(tester);
    expect(_shown(tester), ['First']);
    await tester.runAsync(() => c.store('Late', 2));
    await c.settle(tester);
    expect(_shown(tester), ['Late', 'First']);
  });

  testWidgets('and the first tip ever, in a list that was empty',
      (tester) async {
    await tester.runAsync(c.start);
    await c.open(tester);
    await c.openTips(tester);
    expect(_shown(tester), isEmpty);
    await tester.runAsync(() => c.store('Late', 2));
    await c.settle(tester);
    expect(_shown(tester), ['Late']);
  });

  testWidgets('a stored tip from long before the answer of Stripe is not',
      (tester) async {
    await tester.runAsync(() async {
      await c.start();
      await c.store('Old', -24 * 3600);
    });
    await c.open(tester);
    await c.openTips(tester);
    expect(_shown(tester), isEmpty);
  });

  testWidgets('a stored tip from before the pages read waits for its page',
      (tester) async {
    await tester.runAsync(() async {
      await c.start();
      await c.store('Older', 1);
    });
    c.pay('Older', 1);
    for (var i = 2; i <= 40; i++) {
      c.pay('Fan $i', i);
    }
    await c.open(tester);
    await c.openTips(tester);
    expect(_shown(tester), contains('Fan 40'));
    expect(_shown(tester), isNot(contains('Older')));
  });

  testWidgets('back in History without a connection: it says so, and keeps '
      'what Stripe gave before', (tester) async {
    await tester.runAsync(c.start);
    c.pay('First', 1);
    await c.open(tester);
    await c.openTips(tester);
    expect(find.text(_t('home.tips.offline')), findsNothing);
    await c.goTo(tester, 0);
    await tester.runAsync(() => c.store('Late', 2));
    c.w.stripe.offline = true;
    await c.goTo(tester, 1);
    expect(find.text(_t('home.tips.offline')), findsOneWidget);
    expect(_shown(tester), ['Late', 'First']);

    // Online again: the list is Stripe's, and the line is gone.
    c.w.stripe.offline = false;
    c.pay('Late', 2);
    await tester.tap(find.text(_t('stripe.late.retry')));
    await c.settle(tester);
    expect(find.text(_t('home.tips.offline')), findsNothing);
    expect(_shown(tester), ['Late', 'First']);
  });

  testWidgets('what Stripe gave for one band is not kept for another',
      (tester) async {
    await tester.runAsync(c.start);
    c.pay('First', 1);
    await c.open(tester);
    await c.openTips(tester);
    c.w.stripe.offline = true;
    await tester.runAsync(() => c.device.container
        .read(appStateProvider.notifier)
        .switchAccount(_other));
    await c.settle(tester);
    expect(_shown(tester), isEmpty);
  });
}
