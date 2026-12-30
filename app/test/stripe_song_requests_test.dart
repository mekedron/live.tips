import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/relay_jar.dart';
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
      await phone.container.read(appStateProvider.notifier).saveSongRequests(
          phone.container.read(accountDataRepositoryProvider),
          phone.app.storageId,
          const SongRequestSettings(
                  enabled: true,
                  methods: [],
                  songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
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
        await phone.container.read(appStateProvider.notifier).saveSongRequests(
            phone.container.read(accountDataRepositoryProvider),
            phone.app.storageId,
            const SongRequestSettings(
                    songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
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

  /// A band with card tips and Revolut on its tip page, and one song.
  Future<StripeDevice> cardAndRevolut(StripeWorld w,
      {required List<String> ticked, bool enabled = true}) async {
    await w.addBand();
    final phone = await w.device(also: [
      // The account owns the page, so the server takes the songs without its
      // secret.
      relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables({
        'setJarRequests': (_) => const {},
        'updateJarProfile': (_) => const {},
      }))),
    ]);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await phone.stripe.testConnection();
    await phone.container.read(accountDataRepositoryProvider).saveRelayJar(
        StripeWorld.band,
        const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://tip.live.tips/t/1',
            artistName: 'Neon Foxes',
            currency: 'eur',
            revolutUsername: 'foxes',
            createdAtMs: 1));
    await phone.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await phone.container.read(appStateProvider.notifier).saveSongRequests(
        phone.container.read(accountDataRepositoryProvider),
        StripeWorld.band,
        SongRequestSettings(
            enabled: enabled,
            methods: ticked,
            songs: const [SongEntry(id: 'sng_a', title: 'Blackbird')]));
    expect(phone.app.relayJar!.hasRevolut, isTrue);
    return phone;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 60));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  final noSongs = find.textContaining('Your tip page shows no songs yet');

  /// What the artist does while the first call to Stripe hangs, before it
  /// fails, and what is ticked in the end.
  final meanwhile = <String, Future<void> Function(WidgetTester, StripeDevice)>{
    'unticks Revolut': (tester, phone) async {
      await tester.tap(find.byType(Checkbox).last);
      await settle(tester);
    },
    'unticks Card and ticks it again': (tester, phone) async {
      await tester.tap(find.byType(Checkbox).first);
      await settle(tester);
      await tester.tap(find.byType(Checkbox).first);
      await settle(tester);
    },
    'does that after leaving the page and coming back': (tester, phone) async {
      await tester.pumpWidget(const SizedBox());
      await open(tester, phone);
      await tester.tap(find.byType(Checkbox).first);
      await settle(tester);
      await tester.tap(find.byType(Checkbox).first);
      await settle(tester);
    },
  };
  for (final MapEntry(key: what, value: act) in meanwhile.entries) {
    for (final works in [true, false]) {
      testWidgets('the app ticked Card, Stripe is slow, and the artist $what: '
          'Card stays, the next try ${works ? 'works' : 'fails too'}',
          (tester) async {
        final w = StripeWorld()..stripe.allow(key);
        final phone = (await tester.runAsync(
            () => cardAndRevolut(w, ticked: const [], enabled: false)))!;
        await open(tester, phone);
        final gate = Completer<void>();
        var asked = 0;
        w.stripe.onRequest = (path) async {
          if (!path.contains('payment_links') && !path.contains('products')) {
            return;
          }
          if (++asked == 1) {
            await gate.future;
            throw http.ClientException('offline');
          }
          if (!works) throw http.ClientException('offline');
        };
        await tester.tap(find.byType(Switch));
        await settle(tester);
        expect(phone.app.band.songRequests.methods, ['stripe', 'revolut']);
        await act(tester, phone);
        expect(noSongs, findsNothing, reason: 'the link is being made');
        gate.complete();
        await settle(tester);
        await settle(tester);

        final songs = phone.app.band.songRequests;
        expect(songs.methods, contains('stripe'));
        expect(songs.songs.single.stripe, works ? isNotNull : isNull);
        if (works) expect(find.byType(SnackBar), findsNothing);
        expect(asked, greaterThan(1));
      });
    }
  }

  testWidgets('Card is ticked and Stripe makes no link: the page says to tick '
      'it again, and that works', (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    final phone =
        (await tester.runAsync(() => cardAndRevolut(w, ticked: const [])))!;
    await open(tester, phone);
    expect(noSongs, findsOneWidget);
    expect(find.textContaining('tick it here too'), findsOneWidget);
    w.stripe.onRequest = (path) async {
      if (path.contains('payment_links') || path.contains('products')) {
        throw http.ClientException('offline');
      }
    };
    await tester.tap(find.byType(Checkbox).first);
    await settle(tester);
    expect(
        find.text('Your tip page shows no songs yet: the card payment could '
            'not be set up. Untick Card, then tick it again.'),
        findsOneWidget);
    expect(noSongs, findsOneWidget);

    w.stripe.onRequest = null;
    await tester.tap(find.byType(Checkbox).first);
    await settle(tester);
    await tester.tap(find.byType(Checkbox).first);
    await settle(tester);
    expect(phone.app.band.songRequests.songs.single.stripe, isNotNull);
    expect(noSongs, findsNothing);
  });

  testWidgets('leaving the page while the links are made does not lose them',
      (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.container.read(appStateProvider.notifier).saveSongRequests(
          phone.container.read(accountDataRepositoryProvider),
          phone.app.storageId,
          const SongRequestSettings(
                  enabled: true,
                  methods: [],
                  songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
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
