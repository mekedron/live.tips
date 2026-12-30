import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/notifications/notifications_bell.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/tip_tile.dart';

import 'helpers.dart';
import 'stripe_world.dart';

String _t(String key) => kEnStrings[key]!;

const _other = 'acc_other';

/// An hour before [now], or a little more: all the tips of a test, which come
/// within the next minutes, belong to one day.
DateTime _anHourBefore(DateTime now) {
  final start = now.subtract(const Duration(hours: 1));
  const tips = Duration(minutes: 5);
  return start.day == start.add(tips).day ? start : start.subtract(tips);
}

/// An artist with an account whose key is on this phone. Tips outside a set
/// reach the band through the server.
class _Case {
  final w = StripeWorld();
  late final String link = w.stripe.addLink();
  late StripeDevice device;

  /// An hour ago, in seconds.
  final first = _anHourBefore(DateTime.now()).millisecondsSinceEpoch ~/ 1000;

  /// The tab of the shell: the bell on Home, or History.
  final tab = ValueNotifier(0);

  Future<void> start({bool twoBands = true}) async {
    final key = fakeKey('phone');
    w.stripe.allow(key);
    for (final id in [StripeWorld.band, if (twoBands) _other]) {
      await w.addBand(id: id, link: link, connection: {
        ...StripeWorld.onServer('hone'),
        'custody': 'device',
        'connectionId': 'conn_$id',
        'verifiedAtMs': 1,
      });
    }
    device = await w.device();
    for (final id in [StripeWorld.band, _other]) {
      await device.secure.writeDeviceKey(id, key);
    }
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
  Future<void> store(String name, int at,
      {String band = StripeWorld.band, bool inPerson = false}) async {
    final tip = Tip(
      id: 'cs_$name',
      amountMinor: 500,
      currency: 'eur',
      createdAt: DateTime.fromMillisecondsSinceEpoch((first + at) * 1000),
      name: name,
      livemode: false,
      inPerson: inPerson,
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

  /// Scrolls to the end until Stripe has no more.
  Future<void> loadAll(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await scrollTo(tester, position(tester).maxScrollExtent);
    }
  }

  Future<void> scrollTo(WidgetTester tester, double offset) async {
    position(tester).jumpTo(offset);
    await settle(tester);
  }

  /// Days that were not built yet can move the first jump by their height.
  Future<void> toTop(WidgetTester tester) async {
    for (var i = 0; i < 3 && position(tester).pixels > 0; i++) {
      position(tester).jumpTo(0);
      await tester.pump();
    }
    expect(position(tester).pixels, 0);
    await settle(tester);
  }

  /// The tips the artist sees, top to bottom.
  List<String?> onScreen(WidgetTester tester) => [
        for (final tile in find.byType(TipTile).evaluate())
          if (tester
              .getRect(find.byWidget(tile.widget))
              .overlaps(Offset.zero & tester.view.physicalSize))
            (tile.widget as TipTile).tip.name,
      ];

  ScrollPosition position(WidgetTester tester) => tester
      .state<ScrollableState>(find.descendant(
          of: find.byType(HistoryScreen, skipOffstage: false),
          matching: find.byType(Scrollable, skipOffstage: false)).first)
      .position;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester tester,
      {bool history = true,
      double height = 1600,
      double textScale = 0.6}) async {
    tester.view.physicalSize = Size(390, height);
    tester.view.devicePixelRatio = 1;
    // The test font is wider than ours.
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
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
      for (final tile in tester.widgetList<TipTile>(
          find.byType(TipTile, skipOffstage: false)))
        tile.tip.name,
    ];

void main() {
  late _Case c;
  setUp(() => c = _Case());

  test('the tips of a test belong to one day, whenever it runs', () {
    for (var minute = 0; minute < 24 * 60; minute++) {
      final first = _anHourBefore(DateTime(2026, 6, 15, 0, minute));
      expect(first.add(const Duration(seconds: 151)).day, first.day,
          reason: 'minute $minute');
    }
  });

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

  testWidgets('the bell loads the newest 100 tips of a band and no sets',
      (tester) async {
    await tester.runAsync(() async {
      await c.start();
      for (var i = 0; i < 105; i++) {
        await c.store('Fan $i', i);
      }
      await c.w.bandDoc().collection('sessions').doc('set').set(LiveSession(
            id: 'set',
            startedAt: DateTime.now(),
            currency: 'eur',
            goalMinor: 1000,
          ).toJson());
    });
    await c.open(tester, history: false);
    final repo = c.device.container.read(accountDataRepositoryProvider);
    final loaded = repo.readRelayHistory(StripeWorld.band);
    expect(loaded, hasLength(100));
    expect(loaded.first.name, 'Fan 104');
    expect(repo.readSessionHistory(StripeWorld.band), isEmpty);
    // History asks for all of them.
    await tester.runAsync(pumpEventQueue);
    expect(repo.readRelayHistory(StripeWorld.band), hasLength(105));
  });

  group('scrolled down,', () {
    late List<String?> seen;

    /// 120 tips of [ago] seconds back, the artist some way down the list.
    Future<void> scrollDown(WidgetTester tester,
        {bool all = false, int ago = 0, double textScale = 0.6}) async {
      await tester.runAsync(c.start);
      for (var i = 1; i <= 120; i++) {
        c.pay('Fan $i', i - ago);
      }
      await c.open(tester, height: 800, textScale: textScale);
      await c.openTips(tester);
      if (all) await c.loadAll(tester);
      await c.scrollTo(tester, all ? 3000 : 400);
      seen = c.onScreen(tester);
      expect(seen, hasLength(greaterThan(3)));
      expect(seen, isNot(contains('Fan 120')));
      expect(_shown(tester), hasLength(all ? 120 : 25));
    }

    Future<void> homeAndBack(WidgetTester tester) async {
      await c.goTo(tester, 0);
      await c.goTo(tester, 1);
    }

    /// [fresh] and all the older ones, each once.
    Future<void> expectAll(WidgetTester tester, List<String> fresh) async {
      await c.loadAll(tester);
      // The list builds only the days on screen.
      await c.toTop(tester);
      tester.view.physicalSize = const Size(390, 20000);
      await c.settle(tester);
      expect(_shown(tester), [
        ...fresh,
        for (var i = 120; i > 0; i--) 'Fan $i',
      ]);
    }

    for (final all in [false, true]) {
      testWidgets('31 new tips wait for the top, '
          '${all ? 'all pages' : 'one page'} loaded', (tester) async {
        await scrollDown(tester, all: all);
        await c.goTo(tester, 0);
        for (var i = 1; i <= 31; i++) {
          c.pay('New $i', 120 + i);
        }
        final asked = c.w.stripe.requests.length;
        await c.goTo(tester, 1);
        expect(c.onScreen(tester), seen);
        expect(c.w.stripe.requests, hasLength(asked));
        await c.toTop(tester);
        expect(c.onScreen(tester).first, 'New 31');
        await expectAll(tester, [for (var i = 31; i > 0; i--) 'New $i']);
      });

      // At 0.5 the note under the numbers takes one line, at 0.6 two.
      for (final textScale in [0.5, 0.6]) {
        testWidgets('the first tip of a new day at $textScale, '
            '${all ? 'all pages' : 'one page'} loaded', (tester) async {
          await scrollDown(tester, all: all, ago: 3 * 24 * 3600, textScale: textScale);
          await c.goTo(tester, 0);
          c.pay('Today', 0);
          await tester.runAsync(() => c.store('Today', 0));
          await c.goTo(tester, 1);
          expect(c.onScreen(tester), seen);
          await c.toTop(tester);
          expect(c.onScreen(tester).first, 'Today');
          await expectAll(tester, ['Today']);
        });
      }

      testWidgets('the network goes and comes back, '
          '${all ? 'all pages' : 'one page'} loaded', (tester) async {
        await scrollDown(tester, all: all);
        c.w.stripe.offline = true;
        await homeAndBack(tester);
        expect(c.onScreen(tester), seen);
        c.w.stripe.offline = false;
        await homeAndBack(tester);
        expect(c.onScreen(tester), seen);

        c.w.stripe.offline = true;
        await homeAndBack(tester);
        await c.toTop(tester);
        expect(find.text(_t('home.tips.offline')), findsOneWidget);
        expect(_shown(tester), hasLength(all ? 120 : 25));
        // Further down in the offline list, too.
        await c.scrollTo(tester, 400);
        seen = c.onScreen(tester);
        c.w.stripe.offline = false;
        await homeAndBack(tester);
        expect(c.onScreen(tester), seen);
        await c.toTop(tester);
        expect(find.text(_t('home.tips.offline')), findsNothing);
        await expectAll(tester, []);
      });
    }

    testWidgets('a saved tip waits too, also while older pages load',
        (tester) async {
      await scrollDown(tester);
      c.pay('Saved', 121);
      await tester.runAsync(() => c.store('Saved', 121));
      await c.settle(tester);
      expect(c.onScreen(tester), seen);
      await c.loadAll(tester);
      expect(_shown(tester), [for (var i = 120; i > 0; i--) 'Fan $i']);
      await c.toTop(tester);
      expect(c.onScreen(tester).first, 'Saved');
      await expectAll(tester, ['Saved']);
    });

    testWidgets('an answer that comes after the artist scrolled down waits',
        (tester) async {
      await scrollDown(tester);
      await c.toTop(tester);
      await c.goTo(tester, 0);
      c.pay('New', 121);
      final held = Completer<void>();
      c.w.stripe.slow = (_, _) => held.future;
      await c.goTo(tester, 1);
      await c.scrollTo(tester, 400);
      expect(c.onScreen(tester), seen);
      held.complete();
      await c.settle(tester);
      expect(c.onScreen(tester), seen);
      await c.toTop(tester);
      expect(c.onScreen(tester).first, 'New');
      await expectAll(tester, ['New']);
    });

    testWidgets('what waits comes when a shorter tab moved the screen to the '
        'top', (tester) async {
      await scrollDown(tester);
      await c.goTo(tester, 0);
      c.pay('New', 121);
      await c.goTo(tester, 1);
      // The tabs have to be on screen to be tapped.
      c.position(tester).jumpTo(150);
      await tester.pump();
      expect(c.onScreen(tester).first, 'Fan 120');
      await tester.tap(find.text(_t('history.tab_sessions')).last);
      await c.settle(tester);
      expect(c.position(tester).pixels, 0);
      await tester.tap(find.text(_t('history.tab_tips')).last);
      await c.settle(tester);
      expect(c.onScreen(tester).first, 'New');
    });
  });

  for (final twoBands in [false, true]) {
    testWidgets('a card-reader tip is in the offline list only, '
        '${twoBands ? 'two bands' : 'one band'}', (tester) async {
      await tester.runAsync(() async {
        await c.start(twoBands: twoBands);
        await c.store('Tap', 2, inPerson: true);
        if (twoBands) await c.store('Tap', 2, band: _other, inPerson: true);
      });
      c.pay('Link', 1);
      await c.open(tester);
      await c.openTips(tester);
      expect(_shown(tester), ['Link']);
      if (twoBands) {
        await tester.runAsync(() => c.device.container
            .read(appStateProvider.notifier)
            .switchAccount(_other));
        await c.settle(tester);
        expect(_shown(tester), isNot(contains('Tap')));
        await tester.runAsync(() => c.device.container
            .read(appStateProvider.notifier)
            .switchAccount(StripeWorld.band));
        await c.settle(tester);
      }
      c.w.stripe.offline = true;
      await c.goTo(tester, 0);
      await c.goTo(tester, 1);
      expect(_shown(tester), ['Tap', 'Link']);
    });
  }

  group('on the screen without a connection,', () {
    /// How often the list was asked for since the last call.
    int fresh() {
      final sent = c.w.stripe.sent;
      final lists =
          sent.where((path) => path.endsWith('/checkout/sessions')).length;
      sent.clear();
      return lists;
    }

    Future<void> wait(WidgetTester tester, int seconds) async {
      for (var i = 0; i < seconds; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 50));
        await tester.pump(const Duration(seconds: 1));
      }
    }

    void lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    final line = find.text(_t('home.tips.offline'));
    final empty = find.text(_t('home.tips.offline_empty'));
    final spinner = find.byType(CircularProgressIndicator);

    /// The list of one tip, and then no connection.
    Future<void> lose(WidgetTester tester) async {
      await tester.runAsync(c.start);
      c.pay('First', 1);
      await c.open(tester);
      await c.openTips(tester);
      c.w.stripe.offline = true;
      await c.goTo(tester, 0);
      await c.goTo(tester, 1);
      expect(line, findsOneWidget);
      fresh();
    }

    testWidgets('the list loads without a tap once it is back, and is not '
        'asked for again', (tester) async {
      await tester.runAsync(c.start);
      c.w.stripe.offline = true;
      await c.open(tester);
      await c.openTips(tester);
      expect(empty, findsOneWidget);
      await wait(tester, 60);
      expect(empty, findsOneWidget);

      c.w.stripe.offline = false;
      c.pay('First', 1);
      await wait(tester, 16);
      expect(empty, findsNothing);
      expect(_shown(tester), ['First']);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0);
    });

    testWidgets('it is tried less and less often', (tester) async {
      await lose(tester);
      await wait(tester, 30);
      final early = fresh();
      expect(early, inInclusiveRange(3, 5));
      await wait(tester, 60);
      expect(fresh(), inInclusiveRange(3, 4));
    });

    testWidgets('a try shows nothing, moves nothing, and a tap during it does',
        (tester) async {
      await lose(tester);
      final place = tester.getRect(line);
      final tile = tester.getRect(find.byType(TipTile));
      final held = Completer<void>();
      c.w.stripe.offline = false;
      c.w.stripe.slow = (_, _) => held.future;
      await wait(tester, 5);
      expect(fresh(), 1);
      expect(spinner, findsNothing);
      expect(tester.getRect(line), place);
      expect(tester.getRect(find.byType(TipTile)), tile);

      await tester.tap(find.text(_t('stripe.late.retry')));
      await tester.pump();
      expect(spinner, findsOneWidget);
      expect(fresh(), 0);
      held.complete();
      await c.settle(tester);
      expect(line, findsNothing);
      expect(spinner, findsNothing);
      expect(_shown(tester), ['First']);
    });

    testWidgets('nobody is asked while the tab, the list or the app is hidden',
        (tester) async {
      await lose(tester);
      await c.goTo(tester, 0);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'another tab of the app');

      await c.goTo(tester, 1);
      await tester.tap(find.text(_t('history.tab_sessions')).last);
      await c.settle(tester);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'the sets');
      await tester.tap(find.text(_t('history.tab_tips')).last);
      await wait(tester, 5);
      expect(fresh(), greaterThan(0));

      lifecycle(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      await c.settle(tester);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'the app');
      lifecycle(tester, [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await wait(tester, 5);
      expect(fresh(), greaterThan(0));

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator
          .push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
      await c.settle(tester);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'a page above');
      c.w.stripe.offline = false;
      navigator.pop();
      await wait(tester, 5);
      expect(line, findsNothing);
      expect(_shown(tester), ['First']);
    });

    testWidgets('nobody is asked during a set', (tester) async {
      await lose(tester);
      final live = c.device.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() => live.start(goalMinor: 1000));
      expect(c.device.container.read(liveSessionProvider), isNotNull);
      await wait(tester, 5);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0);
      await tester.pumpWidget(const SizedBox());
      c.device.container.dispose();
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('only a lost connection is tried again', (tester) async {
      await tester.runAsync(c.start);
      c.w.stripe.outage = true;
      await c.open(tester);
      await c.openTips(tester);
      fresh();
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'Stripe is down');

      c.w.stripe
        ..outage = false
        ..offline = true;
      await c.goTo(tester, 0);
      await c.goTo(tester, 1);
      await wait(tester, 5);
      expect(fresh(), greaterThan(0));
      // Back online with a key that is dead by now.
      c.w.stripe.keys.clear();
      c.w.stripe.offline = false;
      await wait(tester, 16);
      expect(fresh(), greaterThan(0));
      await wait(tester, 60);
      expect(fresh(), 0, reason: 'a dead key');
    });

    testWidgets('a later page comes by itself, and the list stays in its place',
        (tester) async {
      await tester.runAsync(c.start);
      for (var i = 1; i <= 60; i++) {
        c.pay('Fan $i', i);
      }
      await c.open(tester, height: 800);
      await c.openTips(tester);
      c.w.stripe.offline = true;
      await c.scrollTo(tester, c.position(tester).maxScrollExtent);
      await c.scrollTo(tester, c.position(tester).maxScrollExtent);
      expect(find.text(_t('stripe.late.retry')), findsOneWidget);
      expect(_shown(tester), hasLength(25));
      final place = c.position(tester).pixels;
      final seen = c.onScreen(tester);
      for (var i = 0; i < 20; i++) {
        await wait(tester, 1);
        expect(find.text(_t('stripe.late.retry')), findsOneWidget);
        expect(spinner, findsNothing);
      }
      expect(c.position(tester).pixels, place);

      c.w.stripe.offline = false;
      c.pay('New', 61);
      await wait(tester, 16);
      expect(_shown(tester).length, greaterThan(25));
      expect(find.text(_t('stripe.late.retry')), findsNothing);
      expect(c.position(tester).pixels, place);
      expect(c.onScreen(tester).take(seen.length), seen);
    });

    testWidgets('a scrolled list waits for the top', (tester) async {
      await tester.runAsync(c.start);
      for (var i = 1; i <= 25; i++) {
        c.pay('Fan $i', i);
      }
      await c.open(tester, height: 800);
      await c.openTips(tester);
      c.w.stripe.offline = true;
      await c.goTo(tester, 0);
      await c.goTo(tester, 1);
      expect(line, findsOneWidget);
      await c.scrollTo(tester, 400);
      final seen = c.onScreen(tester);
      c.w.stripe.offline = false;
      c.pay('New', 26);
      await wait(tester, 30);
      expect(c.position(tester).pixels, 400);
      expect(c.onScreen(tester), seen);
      await c.toTop(tester);
      expect(line, findsNothing);
      expect(c.onScreen(tester).first, 'New');
    });

    testWidgets('nothing goes on after the screen is gone', (tester) async {
      await lose(tester);
      await tester.pumpWidget(const SizedBox());
      fresh();
      await wait(tester, 30);
      expect(fresh(), 0);
    });
  });
}
