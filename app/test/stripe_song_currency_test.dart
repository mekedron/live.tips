import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// The prices of the songs are plain numbers in the band's currency. When that
/// changes, no fan may pay the old number in the new one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  final key = fakeKey('abcd');

  /// A band that sells two songs for [price] and for 700, by card and on its
  /// tip page. [card] false: it has the tip page only.
  Future<_Scene> scene(
      {String currency = 'usd', int price = 500, bool card = true}) async {
    final w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    final page = _Page();
    final phone = await w.device(also: [
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: page.call)),
      relayLinkNoticeProvider.overrideWith(_NoNotice.new),
      liveSessionProvider.overrideWith(_Set.new),
    ]);
    final s = _Scene(w, phone, page);
    await phone.secure.writeRelaySecret(band, 'secret');
    await s.repo.saveRelayJar(
        band,
        RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://tip.live.tips/t/1',
            artistName: 'Neon Foxes',
            currency: currency,
            revolutUsername: 'foxes',
            createdAtMs: 1));
    page.profile = {'currency': currency};
    await phone.container.read(appStateProvider.notifier).switchAccount(band);
    if (card) {
      await phone.stripe.connect(key, draft: (
        currency: currency,
        displayName: 'Neon Foxes',
        thankYouMessage: 'Thanks',
      ));
    }
    await s.sell(SongRequestSettings(
        enabled: true,
        defaultPriceMinor: price,
        methods: [if (card) 'stripe', 'revolut'],
        songs: const [
          SongEntry(id: 'sng_a', title: 'Blackbird'),
          SongEntry(id: 'sng_b', title: 'Yesterday', priceMinor: 700),
        ]));
    s.songLinks = s.requests.stripeLinkTargets.keys.toList();
    expect(s.songLinks, hasLength(card ? 2 : 0));
    s.offered = page.config;
    expect(page.offers, isTrue);
    page.calls.clear();
    return s;
  }

  /// No song can be bought, and nothing of its price is forgotten.
  void expectSongsOff(_Scene s, String currency) {
    expect(s.page.wrongPrice, isFalse);
    expect(s.page.offers, isFalse);
    expect(s.page.profile['currency'], currency);
    expect(jsonEncode(s.page.config), isNot(contains('stripeUrl')));
    expect(s.requests.enabled, isFalse);
    expect([for (final song in s.requests.songs) song.priceMinor], [null, 700]);
    expect(s.requests.defaultPriceMinor, 500);
    expect(s.phone.app.currency, currency);
    expect(s.phone.app.songCurrency, currency);
    if (s.phone.app.tipJar case final jar?) {
      expect(s.linksOn, [jar.paymentLinkId]);
      expect(s.w.stripe.links[jar.paymentLinkId]!['currency'], currency);
    }
    expect([for (final song in s.requests.songs) song.stripe], [null, null]);
  }

  /// The card link was in the new currency already: only the page and the songs
  /// were left behind.
  void expectSongsOffPageOnly(_Scene s) {
    expect(s.page.wrongPrice, isFalse);
    expect(s.page.offers, isFalse);
    expect(s.page.profile['currency'], 'nok');
    expect(s.requests.enabled, isFalse);
    for (final link in s.songLinks) {
      expect(s.w.stripe.links[link]!['active'], isFalse);
    }
  }

  /// As before the change, for the fan and for the artist.
  void expectSongsStillSold(_Scene s) {
    expect(s.page.wrongPrice, isFalse);
    expect(s.page.config, s.offered);
    expect(s.page.profile['currency'], 'usd');
    expect(s.requests.enabled, isTrue);
    expect(s.requests.stripeLinkTargets.keys, s.songLinks);
    expect(s.linksOn, containsAll(s.songLinks));
  }

  group('another currency in "Profile details":', () {
    test('no song is sold until the artist has looked at the prices', () async {
      final s = await scene();
      await s.save('nok');
      expectSongsOff(s, 'nok');
      expect(s.page.calls.first, 'setJarRequests',
          reason: 'the songs go before the currency changes');

      // "Accept song requests" is switched on again.
      await s.sell(s.requests.copyWith(enabled: true));
      expect(s.page.offers, isTrue);
      for (final song in s.requests.songs) {
        final link = s.w.stripe.links[song.stripe!.paymentLinkId]!;
        expect(link['active'], isTrue);
        expect(link['currency'], 'nok');
        expect(s.songLinks, isNot(contains(song.stripe!.paymentLinkId)));
        expect(jsonEncode(s.page.config), contains(song.stripe!.url));
      }
    });

    test('numbers that are no price in the new one are no obstacle', () async {
      final s = await scene(currency: 'jpy', price: 50);
      await s.save('usd');
      expect(s.page.wrongPrice, isFalse);
      expect(s.page.offers, isFalse);
      expect(s.page.profile['currency'], 'usd');
      expect(s.requests.enabled, isFalse);
      expect(s.requests.defaultPriceMinor, 50);
    });

    test('a running set stops taking requests', () async {
      final s = await scene();
      final set_ = s.phone.container.read(liveSessionProvider.notifier) as _Set
        ..begin();
      await s.save('nok');
      expect(set_.state!.session.requestsOpen, isFalse);
    });

    test('links of songs that are not on sale go off, too', () async {
      final s = await scene();
      await s.sell(s.requests.copyWith(enabled: false));
      expect(s.linksOn, containsAll(s.songLinks));
      await s.save('nok');
      expectSongsOff(s, 'nok');
    });

    test('without Stripe', () async {
      final s = await scene(card: false);
      await s.save('nok');
      expectSongsOff(s, 'nok');
      expect(s.page.calls, ['setJarRequests', 'updateJarProfile']);
    });

    test('the same currency changes nothing', () async {
      final s = await scene();
      await s.save('usd');
      expectSongsStillSold(s);
      expect(s.page.calls, ['updateJarProfile']);
    });

    test('a page that took the old currency for a new link is put right',
        () async {
      // What "Create new tip link" left behind before.
      final s = await scene();
      await s.repo.saveTipJar(
          band, s.phone.app.tipJar!.copyWith(currency: 'nok'));
      await s.phone.container
          .read(appStateProvider.notifier)
          .switchAccount(band);
      await s.save('nok');
      expectSongsOffPageOnly(s);
    });

    for (final (what, fail) in <(String, void Function(_Scene))>[
      ('live.tips refuses the songs', (s) => s.page.refuses = 'setJarRequests'),
      ('live.tips refuses the page', (s) => s.page.refuses = 'updateJarProfile'),
      ('the answer about the page is lost',
        (s) => s.page.losesAnswerOf = 'updateJarProfile'),
      ('the answer about the songs is lost',
        (s) => s.page.losesAnswerOf = 'setJarRequests'),
      ('Stripe refuses the new link', (s) => s.w.stripe.refusesChanges = 500),
      ('Stripe does not answer', (s) => s.w.stripe.offline = true),
    ]) {
      test('$what: the songs are sold as before', () async {
        final s = await scene();
        fail(s);
        await expectLater(s.save('nok'), throwsA(anything));
        await pumpEventQueue();
        s.w.stripe
          ..refusesChanges = null
          ..offline = false;
        expectSongsStillSold(s);

        // And the next try works.
        await s.save('nok');
        expectSongsOff(s, 'nok');
      });
    }

    test('live.tips is gone after the songs: they are not offered in either '
        'currency', () async {
      final s = await scene();
      s.page.before = (name) {
        if (name == 'updateJarProfile') throw http.ClientException('offline');
      };
      await expectLater(s.save('nok'), throwsA(anything));
      await pumpEventQueue();
      expect(s.page.offers, isFalse);
      expect(s.page.wrongPrice, isFalse);
    });

    test('a link that could not be switched off is not forgotten, and is '
        'replaced later', () async {
      final s = await scene();
      s.w.stripe.onRequest = (path) async {
        if (s.songLinks.any(path.endsWith)) {
          throw http.ClientException('offline');
        }
      };
      await s.save('nok');
      s.w.stripe.onRequest = null;
      expect(s.requests.enabled, isFalse);
      expect(s.requests.stripeLinkTargets.keys, s.songLinks);
      expect(
          s.w.stripe.requests
              .where((r) => s.songLinks.any(r.path.endsWith)),
          hasLength(1),
          reason: 'one wait is enough');

      await s.sell(s.requests.copyWith(enabled: true));
      for (final link in s.songLinks) {
        expect(s.w.stripe.links[link]!['active'], isFalse);
      }
      for (final link in s.requests.stripeLinkTargets.keys) {
        expect(s.w.stripe.links[link]!['currency'], 'nok');
      }
      expect(s.page.wrongPrice, isFalse);
    });

    test('a link of an older app, whose record says no currency, goes off, too',
        () async {
      final s = await scene();
      await s.forgetCurrencies();
      s.w.stripe.onRequest = (path) async {
        if (s.songLinks.any(path.endsWith)) {
          throw http.ClientException('offline');
        }
      };
      await s.save('nok');
      s.w.stripe.onRequest = null;
      expect([for (final song in s.requests.songs) song.stripe!.currency],
          ['usd', 'usd']);
    });

    test('a song that is saved meanwhile is not sold for the old number',
        () async {
      final s = await scene();
      final saving = s.save('nok');
      final next = s.requests.copyWith(songs: [
        ...s.requests.songs,
        const SongEntry(id: 'sng_c', title: 'Help'),
      ]);
      await Future.wait([saving, s.sell(next)]);
      await pumpEventQueue();
      expect(s.page.wrongPrice, isFalse);
      expect(s.page.offers, isFalse);
      expect(s.requests.enabled, isFalse);
      expect(s.linksOn, [s.phone.app.tipJar!.paymentLinkId]);
    });
  });

  test('songs of an older app: only a link in the wrong currency is replaced',
      () async {
    final s = await scene();
    await s.forgetCurrencies();
    s.w.stripe.links[s.songLinks.first]!['currency'] = 'eur';
    await s.sell(s.requests);
    final now = [for (final song in s.requests.songs) song.stripe!];
    expect(now.first.paymentLinkId, isNot(s.songLinks.first));
    expect(now.last.paymentLinkId, s.songLinks.last);
    expect([for (final link in now) link.currency], ['usd', 'usd']);
    expect(s.w.stripe.links[s.songLinks.first]!['active'], isFalse);
  });

  group('"Create new tip link" in another currency:', () {
    Future<TipJar> give(_Scene s, {String currency = 'nok'}) async {
      final requests = s.phone.container.read(stripeRequestsFactoryProvider)()!;
      final old = s.phone.app.tipJar!;
      final jar = await requests.createTipJar(
          currency: currency, displayName: 'New Name', thankYouMessage: 'T');
      final done = await s.phone.stripe
          .giveTipLink(requests, s.repo, band, jar, replaces: old);
      await done.given;
      await done.requests!.retireOrphan(old);
      await done.songs;
      done.requests!.close();
      await pumpEventQueue();
      return jar;
    }

    test('the tip page gets it, and no song is sold', () async {
      final s = await scene();
      final jar = await give(s);
      expectSongsOff(s, 'nok');
      expect((s.page.profile['methods'] as Map)['stripeUrl'], jar.url);
      expect(s.phone.app.relayJar!.currency, 'nok');
      expect((await s.w.bandData())['relayJar'],
          containsPair('currency', 'nok'));
    });

    test('the page does not take it: the band keeps its link and its songs',
        () async {
      final s = await scene();
      final old = s.phone.app.tipJar!.paymentLinkId;
      s.page.refuses = 'updateJarProfile';
      await expectLater(give(s), throwsA(anything));
      await pumpEventQueue();
      expect(s.phone.app.tipJar!.paymentLinkId, old);
      expectSongsStillSold(s);
    });

    test('in the same one the songs stay on sale', () async {
      final s = await scene();
      await give(s, currency: 'usd');
      expectSongsStillSold(s);
    });
  });

  group('after a disconnect', () {
    test('the page has no song link, and gets new ones with the next key',
        () async {
      final s = await scene();
      await s.phone.stripe.disconnect(band);
      expect(jsonEncode(s.page.config), isNot(contains('stripeUrl')));
      expect(s.page.offers, isTrue, reason: 'Revolut still works');
      expect(s.linksOn, isEmpty);

      await s.phone.stripe.connect(key, draft: (
        currency: s.phone.app.currency,
        displayName: 'Neon Foxes',
        thankYouMessage: 'Thanks',
      ));
      final links = s.requests.stripeLinkTargets.keys.toList();
      expect(links, hasLength(2));
      expect(s.linksOn, containsAll(links));
      for (final link in links) {
        expect(jsonEncode(s.page.config), contains(link));
        expect(await s.w.liveTips.pay(s.w.bandDoc().path, link), isTrue,
            reason: 'the server knows it');
      }
      expect(s.page.wrongPrice, isFalse);
    });

    test('songs that take no cards get no link', () async {
      final s = await scene();
      await s.sell(s.requests.copyWith(methods: const ['revolut']));
      await s.phone.stripe.disconnect(band);
      await s.phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(s.linksOn, [s.phone.app.tipJar!.paymentLinkId]);
    });

    test('the band keeps its currency, after a restart and on another device, '
        'too', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      final tablet = await w.device(id: 'tablet');
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(phone.app.currency, 'eur');
      await phone.stripe.disconnect(band);
      await pumpEventQueue();
      expect(phone.app.tipJar, isNull);
      expect(phone.app.currency, 'eur');
      expect(tablet.app.tipJar, isNull);
      expect(tablet.app.currency, 'eur');
      final again = await w.device(restarts: phone);
      expect(again.app.currency, 'eur');

      // The artist can still change it.
      await again.stripe.saveDetails(
          name: 'Neon Foxes', currency: 'nok', thankYouMessage: 'T');
      await pumpEventQueue();
      expect(again.app.currency, 'nok');
      expect(tablet.app.currency, 'nok');
    });

    test('the answer of the server is lost: the currency is not', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      w.liveTips.losesAnswerOf = 'stripeDisconnect';
      await expectLater(phone.stripe.disconnect(band), throwsA(anything));
      await phone.stripe.settleLeftovers(ask: true);
      await pumpEventQueue();
      expect(phone.app.tipJar, isNull);
      expect(phone.app.currency, 'eur');
    });

    test('the last tip page method goes: the same', () async {
      final s = await scene(currency: 'nok', card: false);
      await s.phone.container
          .read(appStateProvider.notifier)
          .clearRelayJar(s.repo, band);
      expect(s.phone.app.currency, 'nok');
    });
  });

  group('on the screen:', () {
    Future<void> turns(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 40));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> open(
        WidgetTester tester, ProviderContainer container, Widget page) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 0.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => page)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await turns(tester);
    }

    Future<void> pick(WidgetTester tester, String from, String to) async {
      await tester.tap(find.textContaining('$from — ').first);
      await turns(tester);
      await tester.dragUntilVisible(find.textContaining('$to — '),
          find.byType(Scrollable).last, const Offset(0, -200));
      await tester.tap(find.textContaining('$to — ').last);
      await turns(tester);
    }

    final warning = find.textContaining(
        'Your song prices were set in USD. Song requests will be switched off. '
        'Check the prices in NOK, then switch them on again.');
    final linkWarning = find.textContaining("Stripe can't change a link's");

    testWidgets('the artist is told before, and switches them on again',
        (tester) async {
      final s = (await tester.runAsync(scene))!;
      await open(tester, s.phone.container, const AccountDetailsScreen());
      await pick(tester, 'USD', 'NOK');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(warning, findsOneWidget);
      expect(linkWarning, findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await turns(tester);
      expectSongsStillSold(s);
      expect(s.page.calls, isEmpty);

      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Replace link'));
      await turns(tester);
      expectSongsOff(s, 'nok');

      await open(tester, s.phone.container, const SongRequestsScreen());
      expect(find.textContaining('kr'), findsWidgets);
      await tester.tap(find.byType(Switch));
      await turns(tester);
      expect(s.page.offers, isTrue);
      expect(s.page.wrongPrice, isFalse);
      expect([
        for (final link in s.requests.stripeLinkTargets.keys)
          s.w.stripe.links[link]!['currency'],
      ], ['nok', 'nok']);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('without Stripe only the songs are spoken of', (tester) async {
      final s = (await tester.runAsync(() => scene(card: false)))!;
      await open(tester, s.phone.container, const AccountDetailsScreen());
      await pick(tester, 'USD', 'NOK');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(warning, findsOneWidget);
      expect(linkWarning, findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Change currency'));
      await turns(tester);
      expectSongsOff(s, 'nok');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('requests that are off are not spoken of', (tester) async {
      final s = (await tester.runAsync(() async {
        final s = await scene(card: false);
        await s.sell(s.requests.copyWith(enabled: false));
        return s;
      }))!;
      await open(tester, s.phone.container, const AccountDetailsScreen());
      await pick(tester, 'USD', 'NOK');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expectSongsOff(s, 'nok');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Create new tip link" says it before it makes one',
        (tester) async {
      final s = (await tester.runAsync(scene))!;
      final links = s.w.stripe.links.length;
      await open(
          tester, s.phone.container, const JarSetupScreen(recreate: true));
      await pick(tester, 'USD', 'NOK');
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
      expect(warning, findsOneWidget);
      expect(s.w.stripe.links, hasLength(links));
      await tester.tap(find.widgetWithText(FilledButton, 'Change currency'));
      await turns(tester);
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      expectSongsOff(s, 'nok');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('without an account: disconnect and connect again',
        (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      final page = _Page()..profile = {'currency': 'nok'};
      late ProviderContainer container;
      final secure = FakeSecureStore();
      final link = w.stripe.addLink(currency: 'nok');
      final song = w.stripe.addLink(currency: 'nok');
      late AccountDataRepository repo;
      await tester.runAsync(() async {
        final local = await seededStore(accountId: 'acc_a', bandName: 'A');
        await local.saveTipJar('acc_a', w.jar(link).copyWith(currency: 'nok'));
        await local.saveRelayJar(
            'acc_a',
            const RelayJar(
                jarId: 'jar_1',
                tipUrl: 'https://tip.live.tips/t/1',
                artistName: 'A',
                currency: 'nok',
                revolutUsername: 'a',
                createdAtMs: 1));
        await secure.writeRelaySecret('acc_a', 'secret');
        await secure.writeApiKey('acc_a', key);
        container = ProviderContainer(overrides: [
          localStoreProvider.overrideWithValue(local),
          secureStoreProvider.overrideWithValue(secure),
          initialApiKeyProvider.overrideWithValue(key),
          initialRelaySecretProvider.overrideWithValue('secret'),
          stripeHttpClientProvider.overrideWithValue(w.stripe.client),
          relayClientProvider.overrideWithValue(
              RelayClient(auth: FakeRelayAuth(), invoke: page.call)),
        ]);
        container.listen(appStateProvider, (_, _) {});
        repo = container.read(accountDataRepositoryProvider);
        await container.read(appStateProvider.notifier).saveSongRequests(
            repo,
            'acc_a',
            SongRequestSettings(enabled: true, methods: const [
              'stripe',
              'revolut'
            ], songs: [
              SongEntry(
                  id: 'sng_a',
                  title: 'Blackbird',
                  stripe: StripeSongLink(
                      productId: 'prod_1',
                      priceId: 'price_1',
                      paymentLinkId: song,
                      url: 'https://buy.stripe.com/$song',
                      priceMinor: 500,
                      title: 'Blackbird')),
            ]));
        await pumpEventQueue();
      });
      addTearDown(container.dispose);
      await open(tester, container, const StripeKeyScreen());
      await tester.tap(find.textContaining('Disconnect').last);
      await turns(tester);
      await tester.tap(find.byType(FilledButton).last);
      await turns(tester);
      expect(w.stripe.links[link]!['active'], isFalse);
      expect(w.stripe.links[song]!['active'], isFalse);
      expect(page.config!['enabled'], isTrue);
      expect(jsonEncode(page.config), isNot(contains('stripeUrl')));

      await open(tester, container, const StripeKeyScreen());
      await tester.enterText(find.byType(TextField).first, key);
      await tester.pump();
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      final now = repo.readBandSettings('acc_a').songRequests.songs.single;
      expect(now.stripe!.currency, 'nok');
      expect(w.stripe.links[now.stripe!.paymentLinkId]!['active'], isTrue);
      expect(jsonEncode(page.config), contains(now.stripe!.url));
      await tester.pumpWidget(const SizedBox());
    });
  });
}

class _Scene {
  _Scene(this.w, this.phone, this.page);

  final StripeWorld w;
  final StripeDevice phone;
  final _Page page;

  /// The links the songs had at the start, and what fans saw.
  late final List<String> songLinks;
  late final Map<String, dynamic>? offered;

  AccountDataRepository get repo =>
      phone.container.read(accountDataRepositoryProvider);
  SongRequestSettings get requests => phone.app.band.songRequests;

  List<String> get linksOn => [
        for (final MapEntry(:key, :value) in w.stripe.links.entries)
          if (value['active'] == true) key,
      ];

  Future<void> save(String currency) async {
    await phone.stripe.saveDetails(
        name: 'Neon Foxes', currency: currency, thankYouMessage: 'Thanks');
    await pumpEventQueue();
  }

  /// What the page "Song requests" does with [next].
  Future<void> sell(SongRequestSettings next) async {
    final before = requests.songs;
    final app = phone.app;
    final sells = next.enabled && next.methods.contains('stripe');
    final client = sells
        ? phone.container.read(stripeRequestsFactoryProvider)()
        : null;
    final notifier = phone.container.read(appStateProvider.notifier);
    await notifier.saveSongRequests(repo, app.accountId, next);
    await phone.stripe.syncSongLinks(client, repo, app.accountId,
        previousSongs: before,
        next: next,
        currency: app.songCurrency,
        save: (songs) => notifier.saveSongRequests(
            repo, app.accountId, next.copyWith(songs: songs)));
    await phone.stripe.publishSongs(repo, app.accountId,
        last: (page: app.relayJar, secret: app.relaySecret, requests: next));
    await pumpEventQueue();
  }

  /// The records as an app wrote them that did not note the currency.
  Future<void> forgetCurrencies() =>
      phone.container.read(appStateProvider.notifier).saveSongRequests(
          repo,
          phone.app.accountId,
          SongRequestSettings.fromJson({
            ...requests.toJson(),
            'songs': [
              for (final song in requests.songs)
                {
                  ...song.toJson(),
                  if (song.stripe case final link?)
                    'stripe': link.toJson()..remove('currency'),
                },
            ],
          }));
}

/// The tip page as the server keeps it (functions `jars.ts`, `validate.ts`): it
/// takes only prices that can be paid in its currency.
class _Page {
  Map<String, dynamic> profile = const {};
  Map<String, dynamic>? config;
  final calls = <String>[];

  /// The next call of this name is refused, or done without its answer.
  String? refuses;
  String? losesAnswerOf;
  void Function(String name)? before;

  /// Songs were on sale while the page had another currency than the one they
  /// were put on sale in.
  bool wrongPrice = false;
  String? _pricedIn;

  bool get offers => config?['enabled'] == true;

  Future<Map<String, dynamic>> call(
      String name, Map<String, dynamic> args) async {
    calls.add(name);
    before?.call(name);
    if (refuses == name) {
      refuses = null;
      throw FakeFunctionsException('internal');
    }
    if (name == 'updateJarProfile') {
      profile = args['profile'] as Map<String, dynamic>;
    }
    if (args['config'] case final Map<String, dynamic> next) {
      final zero = profile['currency'] == 'jpy';
      final (min, max) = zero ? (1, 10000) : (100, 1000000);
      bool fits(int price) => price >= min && price <= max;
      final on = next['enabled'] as bool;
      final usual = next['defaultPriceMinor'] as int;
      final songs = next['songs'] as List;
      if ((on || usual != 0) && !fits(usual) ||
          on && songs.isEmpty ||
          songs.any((song) =>
              !fits((song as Map)['priceMinor'] as int? ?? min))) {
        throw FakeFunctionsException('invalid-argument', 'price');
      }
      config = next;
      _pricedIn = profile['currency'] as String?;
    }
    if (offers && _pricedIn != profile['currency']) wrongPrice = true;
    if (losesAnswerOf == name) {
      losesAnswerOf = null;
      throw http.ClientException('connection closed');
    }
    return const {};
  }
}

class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

class _Set extends LiveSessionController {
  @override
  LiveState? build() => null;

  void begin() => state = LiveState(
          session: LiveSession(
        id: 'set_1',
        startedAt: DateTime.now(),
        currency: 'usd',
        goalMinor: 10000,
        tips: [],
        requestsOpen: true,
      ));
}
