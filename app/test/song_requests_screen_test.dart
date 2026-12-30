import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';

const _tipJar = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/test_requests',
  currency: 'eur',
  displayName: 'The Midnight Foxes',
  livemode: false,
);

/// A EUR jar offering Revolut and MobilePay; Monzo is not set up, so its
/// checkbox must not appear at all.
const _relayJar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'The Midnight Foxes',
  currency: 'eur',
  revolutUsername: 'foxy',
  mobilepayBoxId: 'box-1234',
  createdAtMs: 1,
);

Future<({LocalStore store, FakeCallables backend})> _pump(
  WidgetTester tester, {
  RelayJar jar = _relayJar,
  bool withStripe = false,
  bool? withKey,
  SongRequestSettings songs = const SongRequestSettings(),
  FakeCallables? server,
}) async {
  await tester.binding.setSurfaceSize(const Size(600, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final store = await seededStore(accountValues: {
    LocalStore.kRelayJarBase: jsonEncode(jar.toJson()),
    if (withStripe) LocalStore.kTipJarBase: jsonEncode(_tipJar.toJson()),
  });
  await store.saveBandSettings(
      kTestAccountId, BandSettings(songRequests: songs));
  final backend = server ?? FakeCallables();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(
          (withKey ?? withStripe) ? 'rk_test_0123456789abcd' : null,
        ),
        initialRelaySecretProvider.overrideWithValue('sec'),
        relayClientProvider.overrideWithValue(fakeRelayClient(backend)),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const SongRequestsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (store: store, backend: backend);
}

const _song = SongEntry(id: 'sng_a1', title: 'Wonderwall');

final _notUpdated = find.textContaining("your tip page couldn't be updated");

Map _lastSongs(FakeCallables backend) => backend.calls
    .lastWhere((call) => call.name == 'setJarRequests')
    .args['config'] as Map;

final _noMethod = find.text('Your tip page shows no songs yet: tick a payment '
    'method here. If you add one in Settings, tick it here too.');

void main() {
  for (final withStripe in [false, true]) {
    testWidgets('switched on without a song${withStripe ? ', and then Card is '
        'ticked' : ''}: no error, and the page offers none', (tester) async {
      final (store: store, backend: backend) =
          await _pump(tester, withStripe: withStripe);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(_notUpdated, findsNothing);
      expect(store.readBandSettings(kTestAccountId).songRequests.enabled,
          isTrue);
      expect(_lastSongs(backend), kNoSongsWire);
      if (!withStripe) return;

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(_notUpdated, findsNothing);
      expect(_lastSongs(backend), kNoSongsWire);
    });
  }

  testWidgets('the last song is deleted: no error, and the page stops offering '
      'it', (tester) async {
    final (store: store, backend: backend) = await _pump(tester,
        songs: const SongRequestSettings(
            enabled: true, methods: ['revolut'], songs: [_song]));
    await tester.tap(find.byTooltip('Delete song'));
    await tester.pumpAndSettle();
    expect(_notUpdated, findsNothing);
    expect(store.readBandSettings(kTestAccountId).songRequests.songs, isEmpty);
    expect(_lastSongs(backend), kNoSongsWire);
  });

  group('switched on with no method ticked:', () {
    SongRequestSettings saved(LocalStore store) =>
        store.readBandSettings(kTestAccountId).songRequests;
    const songs = SongRequestSettings(songs: [_song]);

    testWidgets('every method of the tip page that works is ticked',
        (tester) async {
      final (store: store, backend: backend) =
          await _pump(tester, songs: songs);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, ['revolut', 'mobilepay']);
      final config = _lastSongs(backend);
      expect(config['enabled'], isTrue);
      expect(config['methods'], ['revolut', 'mobilepay']);
      expect(_noMethod, findsNothing);
    });

    testWidgets('not one that does not take the currency', (tester) async {
      final (store: store, backend: _) = await _pump(tester,
          songs: songs, jar: _relayJar.copyWith(currency: 'nok'));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, ['revolut']);
    });

    testWidgets('not Card when this device has no key for its links',
        (tester) async {
      final (store: store, backend: _) = await _pump(tester,
          songs: songs, withStripe: true, withKey: false);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, ['revolut', 'mobilepay']);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('what the artist ticked stays as it is', (tester) async {
      final (store: store, backend: _) = await _pump(tester,
          songs: songs.copyWith(methods: ['mobilepay']));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, ['mobilepay']);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, ['mobilepay']);
    });

    testWidgets('none works: the page offers no songs, and the artist reads '
        'what to do', (tester) async {
      final (store: store, backend: backend) = await _pump(tester,
          songs: songs,
          jar: const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://live.tips/t/jar_1',
            artistName: 'The Midnight Foxes',
            currency: 'nok',
            mobilepayBoxId: 'box-1234',
            createdAtMs: 1,
          ));
      expect(_noMethod, findsNothing);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).methods, isEmpty);
      expect(_lastSongs(backend), kNoSongsWire);
      expect(_noMethod, findsOneWidget);
      expect(_notUpdated, findsNothing);
    });
  });

  testWidgets('the last method is unticked: the page offers no songs, and the '
      'artist reads what to do', (tester) async {
    final (store: _, backend: backend) = await _pump(tester,
        songs: const SongRequestSettings(
            enabled: true, methods: ['revolut'], songs: [_song]));
    expect(_noMethod, findsNothing);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(_noMethod, findsOneWidget);
    expect(_lastSongs(backend), kNoSongsWire);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(_noMethod, findsNothing);
    expect((_lastSongs(backend))['enabled'],
        isTrue);
  });

  testWidgets('a band that has no method ticked today reads what to do',
      (tester) async {
    await _pump(tester,
        songs: const SongRequestSettings(enabled: true, songs: [_song]));
    expect(_noMethod, findsOneWidget);
  });

  testWidgets('the only ticked method left the tip page: the page offers no '
      'songs, and the artist reads what to do', (tester) async {
    const songs = SongRequestSettings(
        enabled: true, methods: ['monzo'], songs: [_song]);
    expect(requestsConfigWire(songs, page: _relayJar)['songs'], isEmpty);
    await _pump(tester, songs: songs);
    expect(_noMethod, findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester,
        songs: songs,
        jar: const RelayJar(
          jarId: 'jar_1',
          tipUrl: 'https://live.tips/t/jar_1',
          artistName: 'The Midnight Foxes',
          currency: 'eur',
          createdAtMs: 1,
        ));
    expect(_noMethod, findsNothing);
    expect(find.textContaining('Add a way to get tipped first.'),
        findsOneWidget);
  });

  testWidgets('a page that really cannot be told: the artist reads it, also '
      'without a song', (tester) async {
    for (final songs in [
      const SongRequestSettings(),
      const SongRequestSettings(methods: ['revolut'], songs: [_song]),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester,
          songs: songs,
          server: FakeCallables({
            'setJarRequests': (_) => throw FakeFunctionsException('internal'),
          }));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(_notUpdated, findsOneWidget);
    }
  });

  testWidgets('toggling enable persists via updateBand and publishes to the '
      'jar', (tester) async {
    final (store: store, backend: backend) = await _pump(tester,
        songs: const SongRequestSettings(methods: ['revolut'], songs: [_song]));

    expect(store.readBandSettings(kTestAccountId).songRequests.enabled,
        isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(
        store.readBandSettings(kTestAccountId).songRequests.enabled, isTrue);
    // The save is also published — the whole config, at the band's jar,
    // with its secret.
    // The page hears its currency first, so no price is offered in another.
    expect(backend.names, ['updateJarProfile', 'setJarRequests']);
    final args = backend.argsFor('setJarRequests');
    expect(args['jarId'], 'jar_1');
    expect(args['secret'], 'sec');
    expect((args['config'] as Map)['enabled'], isTrue);
  });

  group('the default price in forint', () {
    final jar = _relayJar.copyWith(currency: 'huf');
    SongRequestSettings saved(LocalStore store) =>
        store.readBandSettings(kTestAccountId).songRequests;

    testWidgets('is a usual amount, and the first song goes out for it',
        (tester) async {
      final (store: store, backend: backend) = await _pump(tester, jar: jar);
      expect(find.text('Ft2,000'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Ft2,000'), findsOneWidget);
      expect(saved(store).defaultPriceMinor, 500,
          reason: 'the band can still get another currency');

      await tester.tap(find.text('Add a song'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ft2,000'), findsNWidgets(2));
      await tester.enterText(
          find.widgetWithText(TextField, 'Song title'), 'Wonderwall');
      await tester.tap(find.text('Save song'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(saved(store).defaultPriceMinor, 200000);
      expect(_lastSongs(backend)['enabled'], isTrue);
      expect(_lastSongs(backend)['defaultPriceMinor'], 200000);
    });

    testWidgets('of songs that are switched on again is the one on the screen',
        (tester) async {
      final (store: store, backend: backend) = await _pump(tester,
          jar: jar,
          songs: const SongRequestSettings(
              methods: ['revolut'], songs: [_song], currency: 'huf'));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(saved(store).defaultPriceMinor, 200000);
      expect(_lastSongs(backend)['defaultPriceMinor'], 200000);
    });

    testWidgets('of 5 that songs were on offer for is still 5 after a pause',
        (tester) async {
      final (store: store, backend: backend) = await _pump(tester,
          jar: jar,
          songs: const SongRequestSettings(
              enabled: true,
              methods: ['revolut'],
              songs: [_song],
              currency: 'huf'));
      for (final on in [false, true]) {
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        expect(saved(store).enabled, on);
        expect(find.text('Ft5'), findsOneWidget);
        expect(saved(store).defaultPriceMinor, 500);
      }
      expect(_lastSongs(backend)['enabled'], isTrue);
      expect(_lastSongs(backend)['defaultPriceMinor'], 500);
    });

    testWidgets('is changed twice while the songs are off', (tester) async {
      final (store: store, backend: _) = await _pump(tester, jar: jar);
      for (final (typed, minor) in [('3000', 300000), ('4000', 400000)]) {
        await tester.tap(find.text('Default price'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), typed);
        await tester.tap(find.text('Save price'));
        await tester.pumpAndSettle();
        expect(saved(store).defaultPriceMinor, minor);
      }
      expect(find.text('Ft4,000'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('has the limit of a tip, not the one of a goal',
        (tester) async {
      final (store: store, backend: _) = await _pump(tester, jar: jar);
      final before = saved(store).defaultPriceMinor;
      await tester.tap(find.text('Default price'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '2000000');
      await tester.tap(find.text('Save price'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an amount from Ft1 to Ft1,000,000, for example '
          '1000.'), findsOneWidget);
      expect(saved(store).defaultPriceMinor, before);
    });

    testWidgets('of songs on offer stays until the artist changes it',
        (tester) async {
      final (store: store, backend: backend) = await _pump(tester,
          jar: jar,
          songs: const SongRequestSettings(
              enabled: true,
              methods: ['revolut'],
              songs: [_song],
              currency: 'huf'));
      expect(find.text('Ft5'), findsOneWidget);
      await tester.tap(find.text('Add a song'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Song title'), 'Blackbird');
      await tester.tap(find.text('Save song'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(saved(store).songs, hasLength(2));
      expect(saved(store).defaultPriceMinor, 500);
      expect(_lastSongs(backend)['defaultPriceMinor'], 500);
    });

    testWidgets('of 5 is kept when the artist types it', (tester) async {
      final (store: store, backend: _) = await _pump(tester, jar: jar);
      await tester.tap(find.text('Ft2,000'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '5');
      await tester.tap(find.text('Save price'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(saved(store).defaultPriceMinor, 500);
      expect(find.text('Ft5'), findsOneWidget);
    });
  });

  testWidgets('a song price outside of the limits is not saved, and the artist '
      'reads what is possible', (tester) async {
    for (final (currency, bad, error, good, saved) in [
      ('eur', ['0.50', '10001', 'ten', '-5'],
          'Enter an amount from €1 to €10,000, for example 2.50.', '7.50', 750),
      ('huf', ['0', '0.5', '1000001', '2000000', 'ezer'],
          'Enter an amount from Ft1 to Ft1,000,000, for example 1000.',
          '19000', 1900000),
      ('thb', ['200001'],
          'Enter an amount from ฿1 to ฿200,000, for example 50.',
          '200000', 20000000),
      ('jpy', ['0.5', '1000001'],
          'Enter a whole number from ¥1 to ¥1,000,000, without a comma or a point.',
          '1000000', 1000000),
    ]) {
      await tester.pumpWidget(const SizedBox());
      final (store: store, backend: _) =
          await _pump(tester, jar: _relayJar.copyWith(currency: currency));
      await tester.tap(find.text('Add a song'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Song title'), 'Wonderwall');
      final price = find.widgetWithText(TextField, 'Price (optional)');
      for (final text in bad) {
        await tester.enterText(price, text);
        await tester.tap(find.text('Save song'));
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(price).decoration!.errorText, error,
            reason: '$currency $text');
      }
      await tester.enterText(price, good);
      await tester.tap(find.text('Save song'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(
          store
              .readBandSettings(kTestAccountId)
              .songRequests
              .songs
              .single
              .priceMinor,
          saved,
          reason: currency);
    }
  });

  testWidgets('a default price outside of the limits: the sheet says why and '
      'stays open', (tester) async {
    final (store: store, backend: backend) = await _pump(tester);
    final before =
        store.readBandSettings(kTestAccountId).songRequests.defaultPriceMinor;
    await tester.tap(find.text('Default price'));
    await tester.pumpAndSettle();
    expect(find.text('Save goal'), findsNothing);
    String? problem() => tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .errorText;
    for (final bad in ['10001', '0.50', '', 'abc']) {
      await tester.enterText(find.byType(TextField), bad);
      await tester.pump();
      expect(problem(), isNull, reason: 'gone while typing');
      await tester.tap(find.text('Save price'));
      await tester.pumpAndSettle();
      expect(problem(), 'Enter an amount from €1 to €10,000, for example 2.50.',
          reason: bad);
    }
    expect(
        store.readBandSettings(kTestAccountId).songRequests.defaultPriceMinor,
        before);
    expect(backend.names, isEmpty);

    // Next to a price of 5 euros, 50 more is no step.
    await tester.enterText(find.byType(TextField), '6');
    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(find.text('+50'), findsNothing);
    await tester.tap(find.text('Save price'));
    await tester.pumpAndSettle();
    expect(
        store.readBandSettings(kTestAccountId).songRequests.defaultPriceMinor,
        1600);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('adding a song shows it in the library and persists it',
      (tester) async {
    final (store: store, backend: backend) = await _pump(tester);

    await tester.tap(find.text('Add a song'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Song title'), 'Wonderwall');
    await tester.enterText(
        find.widgetWithText(TextField, 'Artist (optional)'), 'Oasis');
    await tester.tap(find.text('Save song'));
    await tester.pumpAndSettle();
    // Let the sheet's deferred controller disposal fire before teardown.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Wonderwall'), findsOneWidget);
    expect(find.text('Oasis'), findsOneWidget);
    final stored =
        store.readBandSettings(kTestAccountId).songRequests.songs.single;
    expect(stored.title, 'Wonderwall');
    expect(stored.artist, 'Oasis');
    expect(stored.priceMinor, isNull, reason: 'no override typed');
    // Published with the app-minted id, and the enforcing fake vouches for
    // its shape (it refuses foreign ids).
    final config = _lastSongs(backend);
    final song = (config['songs'] as List).single as Map;
    expect(song['title'], 'Wonderwall');
    expect(song['id'], stored.id);
  });

  testWidgets('a song title over 60 code points is refused in the editor',
      (tester) async {
    final (store: store, backend: backend) = await _pump(tester);

    await tester.tap(find.text('Add a song'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Song title'), 'X' * 61);
    await tester.tap(find.text('Save song'));
    await tester.pumpAndSettle();

    expect(find.text('Song titles fit in 60 characters.'), findsOneWidget);
    expect(store.readBandSettings(kTestAccountId).songRequests.songs,
        isEmpty);
    expect(backend.calls, isEmpty);
  });

  testWidgets('method checkboxes list only what the jar offers, and the '
      'currency rule disables what it must', (tester) async {
    // No Stripe → no Card row. Monzo isn't configured → no Monzo row.
    // MobilePay is configured and the jar is EUR → enabled.
    await _pump(tester);
    expect(find.text('Card'), findsNothing);
    expect(find.text('Monzo'), findsNothing);
    expect(find.text('Revolut'), findsOneWidget);
    expect(find.text('MobilePay'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(2));
    expect(
        tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .every((box) => box.onChanged != null),
        isTrue);
  });

  testWidgets('with Stripe connected the Card checkbox appears too',
      (tester) async {
    await _pump(tester, withStripe: true);
    expect(find.text('Card'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(3));
    // The key is on this device, so no custody hint.
    expect(
        find.text('For song requests by card, this device needs your key '
            'from Stripe.'),
        findsNothing);
  });

  testWidgets('a Stripe jar WITHOUT the key on this device hints that card '
      'requests need it — the row stays, links just can\'t be minted here',
      (tester) async {
    // The band has a tip jar (synced settings), but the restricted key never
    // reached this device — cloud key custody, or a linked follower.
    await _pump(tester, withStripe: true, withKey: false);

    expect(find.text('Card'), findsOneWidget);
    expect(
        find.text('For song requests by card, this device needs your key '
            'from Stripe.'),
        findsOneWidget);
    // The checkbox itself is still tickable: the choice belongs to the
    // band, and a device that does hold the key will honour it.
    expect(
        tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .every((box) => box.onChanged != null),
        isTrue);
  });

  testWidgets('a non-EUR jar offers MobilePay disabled, with the reason',
      (tester) async {
    await _pump(tester,
        jar: _relayJar.copyWith(currency: 'dkk'));

    expect(find.text('MobilePay'), findsOneWidget);
    expect(
        find.text('MobilePay requests need a EUR tip page.'), findsOneWidget);
    final boxes =
        tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes, hasLength(2));
    // Revolut stays tickable; MobilePay is the disabled one.
    expect(boxes.where((b) => b.onChanged == null), hasLength(1));
  });

  testWidgets('ticking a relay method persists it and raises the unverified '
      'warning', (tester) async {
    final (store: store, backend: backend) = await _pump(tester);

    const warning =
        'live.tips cannot see whether money sent with Revolut, MobilePay or '
        'Monzo arrived. Check each request in that app during the set.';
    expect(find.text(warning), findsNothing);

    // The first checkbox is Revolut (offered order: revolut, mobilepay).
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text(warning), findsOneWidget);
    expect(store.readBandSettings(kTestAccountId).songRequests.methods,
        ['revolut']);
    final config = _lastSongs(backend);
    expect(config['methods'], ['revolut']);
  });

  testWidgets(
      'enabling the feature while a set runs arms the RUNNING session — '
      'the fan page opens without a restart', (tester) async {
    // The owner's exact night: live with an empty library and the feature
    // off, then Settings → enable mid-set. The band doc got the new config,
    // but the session stayed shut and the fan window was never armed —
    // requests could not happen until a restart (or the hidden Resume).
    await tester.binding.setSurfaceSize(const Size(600, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = await seededStore(accountValues: {
      LocalStore.kRelayJarBase: jsonEncode(_relayJar.toJson()),
    });
    final backend = FakeCallables();
    final publisher = _RecordingPublisher();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      initialRelaySecretProvider.overrideWithValue('sec'),
      relayClientProvider.overrideWithValue(fakeRelayClient(backend)),
      sessionCoordinatorFactoryProvider
          .overrideWithValue((events) => _FakeCoordinator()),
      jarRequestsPublisherFactoryProvider
          .overrideWithValue(({required serverComputesTotals}) => publisher),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          locale: const Locale('en'),
          theme: buildLightTheme(),
          home: const SongRequestsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Go live with the feature off — requests shut, publisher silent.
    await container
        .read(liveSessionProvider.notifier)
        .start(goalMinor: 10000);
    await tester.pumpAndSettle();
    expect(
        container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
    expect(publisher.events, isEmpty);

    // Enable the feature mid-set.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(store.readBandSettings(kTestAccountId).songRequests.enabled,
        isTrue);
    expect(container.read(liveSessionProvider)!.session.requestsOpen, isTrue,
        reason: 'the running set must open — fans request TONIGHT, not '
            'after a restart');
    expect(publisher.events, ['open:true'],
        reason: 'the fan page window must be armed by the enable itself');

    // And the symmetric close: disabling the feature mid-set shuts the set.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(
        container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
    expect(publisher.events, ['open:true', 'open:false']);

    await container.read(liveSessionProvider.notifier).stop();
  });
}

/// Transport-less coordinator (the requests_screen_test mold), except it
/// PUBLISHES: the point here is that the settings screen's enable reaches
/// the fan page through the session publisher.
class _FakeCoordinator implements SessionCoordinator {
  @override
  RelayHealth? get relayHealthSeed => null;

  @override
  bool get replaysTips => false;

  @override
  Future<void> start(LiveSession session,
      {String? resumeCursor,
      SessionStartMode mode = SessionStartMode.fresh}) async {}

  @override
  void onTipsIngested(LiveSession session, List<Tip> fresh) {}

  @override
  void onGoalEdited(LiveSession session) {}

  @override
  void matchCapacity(SizeInSet sizeFor) {}
  @override
  void onCapacityEdited(LiveSession session) {}

  @override
  void onRequestsEdited(LiveSession session) {}

  @override
  void onTipVerified(LiveSession session, Tip tip) {}

  @override
  bool get publishesRequests => true;

  @override
  bool get passesOnTips => true;

  @override
  Future<bool> get endReached async => true;

  @override
  bool get serverComputesRequestTotals => false;

  @override
  Future<void> stop(LiveSession session, {bool durable = false}) async {}

  @override
  void reconnectNow() {}

  @override
  Future<void> dispose() async {}
}

/// Records the controller's publish seams (live_session_controller_test's
/// RecordingPublisher, local copy — the wire shape is not on trial here).
class _RecordingPublisher extends JarRequestsPublisher {
  _RecordingPublisher()
      : super(
            client: fakeRelayClient(FakeCallables()), jar: null, secret: null);

  final events = <String>[];

  @override
  void onQueueChanged(LiveSession session) => events.add('queue');

  @override
  void onOpenChanged(LiveSession session, {bool resetQueue = false}) =>
      events.add('open:${session.requestsOpen}');

  @override
  Future<bool> onStop(LiveSession session) async {
    events.add('stop');
    return true;
  }
}
