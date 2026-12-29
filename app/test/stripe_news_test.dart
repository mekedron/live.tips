import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/news_entries.g.dart';
import 'package:live_tips/features/news/news_screen.dart';
import 'package:live_tips/features/stripe/stripe_move_card.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/state/news.dart';
import 'package:live_tips/state/stripe_move.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// The news of the key move comes with the card, and only to artists whose key
/// is still on the server.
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

  test('with the switch on it reaches an artist whose key is on the server',
      () async {
    expect(told(await phone(ends: ends)), isTrue);
    expect(told(await phone(ends: ends, guest: true)), isTrue);
  });

  test('and nobody else', () async {
    expect(told(await phone(ends: ends, onServer: false)), isFalse);
  });

  for (final on in [false, true]) {
    testWidgets('the card and the news are ${on ? 'both there' : 'both away'}',
        (tester) async {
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
      expect(card, on);
      expect(told(device), on);
    });
  }

  testWidgets('its button opens what the card opens', (tester) async {
    final device = (await tester.runAsync(() => phone(ends: ends)))!;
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
    await tester.tap(find.text('Connect Stripe'));
    await tester.pumpAndSettle();
    expect(find.byType(StripeStepsScreen), findsOneWidget);
  });
}
