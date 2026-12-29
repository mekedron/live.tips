import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

void main() {
  final key = fakeKey('abcd');

  Future<void> open(WidgetTester tester, StripeDevice device) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const SongRequestsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('6: ticking the card creates the song links', (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await phone.container.read(appStateProvider.notifier).updateBand(
          phone.app.band.copyWith(
              songRequests: const SongRequestSettings(
                  enabled: true,
                  methods: [],
                  songs: [SongEntry(id: 'sng_a', title: 'Blackbird')])));
    });
    await open(tester, phone);
    await tester.tap(find.byType(Checkbox).first);
    await tester.runAsync(() => pumpEventQueue(times: 200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(phone.app.band.songRequests.songs.single.stripe, isNotNull);
  });

  for (final works in [true, false]) {
    testWidgets('switching requests on with no method ticked: Card is ticked '
        '${works ? 'and the songs get their links' : 'only when Stripe makes '
            'the links, and nothing is said about it'}', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand();
        phone = await w.device();
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        await phone.stripe.testConnection();
        await phone.container.read(appStateProvider.notifier).updateBand(
            phone.app.band.copyWith(
                songRequests: const SongRequestSettings(
                    songs: [SongEntry(id: 'sng_a', title: 'Blackbird')])));
      });
      await open(tester, phone);
      if (!works) {
        w.stripe.onRequest = (path) async {
          if (path.contains('payment_links') || path.contains('products')) {
            throw http.ClientException('offline');
          }
        };
      }
      await tester.tap(find.byType(Switch));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 60));
        await tester.pump(const Duration(milliseconds: 300));
      }
      final songs = phone.app.band.songRequests;
      expect(songs.enabled, isTrue);
      expect(songs.methods, [if (works) 'stripe']);
      expect(songs.songs.single.stripe, works ? isNotNull : isNull);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.textContaining('Your tip page shows no songs yet'),
          works ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('leaving the page while the links are made does not lose them',
      (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.container.read(appStateProvider.notifier).updateBand(
          phone.app.band.copyWith(
              songRequests: const SongRequestSettings(
                  enabled: true,
                  methods: [],
                  songs: [SongEntry(id: 'sng_a', title: 'Blackbird')])));
    });
    await open(tester, phone);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    expect(phone.app.band.songRequests.songs.single.stripe, isNotNull);
  });

  testWidgets('22: without a key a price cannot change; the sheet says why',
      (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice tablet;
    await tester.runAsync(() async {
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final requests = SongRequestSettings(enabled: true, methods: const [
        'stripe'
      ], songs: const [
        SongEntry(id: 'sng_a', title: 'Blackbird')
      ]);
      await phone.saveSongs(requests);
      tablet = await w.device(id: 'tablet');
    });
    final links = w.stripe.links.length;
    await open(tester, tablet);
    await tester.tap(find.byType(LtRow).at(1)); // the default price
    await tester.pumpAndSettle();

    expect(find.text('This needs your Stripe key'), findsOneWidget);
    expect(find.text('phone'), findsOneWidget, reason: 'where the key is');
    expect(w.stripe.links.length, links);
    expect(tablet.app.band.songRequests.defaultPriceMinor, 500);
  });
}
