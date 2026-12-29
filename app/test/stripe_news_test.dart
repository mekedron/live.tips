import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/news_entries.g.dart';
import 'package:live_tips/features/news/news_screen.dart';
import 'package:live_tips/features/stripe/stripe_move_card.dart';
import 'package:live_tips/state/news.dart';
import 'package:live_tips/state/stripe_move.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// The news of the key move was for artists whose key the server kept. It keeps
/// none, so the card alone speaks to those who have not moved.
void main() {
  final entry = kNews.singleWhere((e) => e.withKeyMove);
  final ends = DateTime(2099);

  Future<StripeDevice> phone({
    required DateTime? ends,
    bool onServer = true,
    bool guest = false,
  }) async {
    final w = StripeWorld();
    await w.addBand(
        link: w.stripe.addLink(),
        connection: onServer ? StripeWorld.onServer('wxyz') : null);
    final device = await w.device(guest: guest, also: [
      stripeMoveEndsProvider.overrideWithValue(ends),
    ]);
    // The test world has read all news.
    await device.local.saveNewsMarks(const {});
    return device;
  }

  bool told(StripeDevice phone) {
    final c = phone.container;
    final lists = {
      c.read(newsListProvider).contains(entry),
      c.read(unreadImportantNewsProvider).contains(entry),
      c.read(newsActionableProvider(entry)),
    };
    return lists.single;
  }

  test('while the switch is off nothing tells of the move', () async {
    final device = await phone(ends: null);
    expect(told(device), isFalse);
    expect(device.container.read(newsEntriesProvider),
        [for (final e in kNews) if (!e.withKeyMove) e]);
  });

  test('with the switch on no artist gets it: the server keeps no key',
      () async {
    for (final guest in [false, true]) {
      expect(told(await phone(ends: ends, guest: guest)), isFalse);
      expect(told(await phone(ends: ends, onServer: false, guest: guest)),
          isFalse);
    }
  });

  testWidgets('the card on Home speaks to an artist who has not moved',
      (tester) async {
    for (final on in [false, true]) {
      final device =
          (await tester.runAsync(() => phone(ends: on ? ends : null)))!;
      late bool card;
      await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container,
        child: Consumer(builder: (_, ref, _) {
          card = StripeMoveCard.shows(ref);
          return const SizedBox();
        }),
      ));
      expect(card, isTrue);
      expect(told(device), isFalse);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('who has read it finds it in the list, without its button',
      (tester) async {
    final device = (await tester.runAsync(() async {
      final device = await phone(ends: ends);
      device.container.read(newsMarksProvider.notifier).markRead(entry);
      return device;
    }))!;
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const NewsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final headline = find.textContaining(entry.text['en']!.title);
    await tester.scrollUntilVisible(headline, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(headline);
    await tester.pumpAndSettle();
    expect(find.textContaining('“Recent tips”, and “Tips” in “History”'),
        findsOneWidget);
    expect(find.text('Connect Stripe'), findsNothing);
  });
}
