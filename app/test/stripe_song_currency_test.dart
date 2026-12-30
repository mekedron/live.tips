import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart'
    show
        DocumentSnapshot,
        FieldValue,
        SetOptions,
        SnapshotMetadata;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/first_start/start_name_screen.dart';
import 'package:live_tips/features/onboarding/method_select_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/seen_ping.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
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
  /// tip page. [card] false: it has the tip page only. [password] false: nobody
  /// can read the one of the tip page.
  Future<_Scene> scene(
      {String currency = 'usd',
      int price = 500,
      bool card = true,
      bool password = true,
      StripeWorld? world}) async {
    final w = (world ?? StripeWorld())..stripe.allow(key);
    await w.addBand();
    final page = _Page();
    final phone = await w.device(also: [
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: page.call)),
      liveSessionProvider.overrideWith(_Set.new),
    ]);
    final s = _Scene(w, phone, page);
    if (password) await phone.secure.writeRelaySecret(band, 'secret');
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

    test('the password of the tip page cannot be read', () async {
      final s = await scene(password: false);
      expect(s.phone.app.relaySecret, isNull);
      await s.save('nok');
      expectSongsOff(s, 'nok');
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

  test('there and back: a link that is in use again stays on', () async {
    final s = await scene();
    final gate = Completer<void>();
    s.w.stripe.onRequest = (path) async {
      if (s.songLinks.any(path.endsWith)) await gate.future;
    };
    await s.save('nok');
    Future<void> back() async {
      await s.save('usd');
      await s.sell(s.requests.copyWith(enabled: true));
    }

    final done = back();
    // The saves are through by now, or wait for Stripe's answer.
    await pumpEventQueue(times: 500);
    gate.complete();
    await done;
    await pumpEventQueue(times: 200);
    expect(s.page.offers, isTrue);
    final shown = [
      for (final song in s.page.config!['songs'] as List)
        (song as Map)['stripeUrl'] as String,
    ];
    expect(shown, hasLength(2));
    for (final url in shown) {
      final link = s.w.stripe.links[url.split('/').last]!;
      expect(link['active'], isTrue, reason: 'fans see $url');
      expect(link['currency'], 'usd');
    }
  });

  for (final again in ['a new song', 'the page alone']) {
    test('the answer about the new currency is lost, and the network with it: '
        '$again brings no old number', () async {
      final s = await scene();
      var gone = false;
      s.page
        ..before = (_) {
          if (gone) throw http.ClientException('offline');
        }
        ..losesAnswerOf = 'updateJarProfile'
        ..onLost = () => gone = true;
      await expectLater(s.save('nok'), throwsA(anything));
      await pumpEventQueue();
      expect(s.page.profile['currency'], 'nok');
      expect(s.phone.app.songCurrency, 'usd', reason: 'nobody told the app');
      gone = false;
      if (again == 'a new song') {
        await s.sell(s.requests.copyWith(songs: [
          ...s.requests.songs,
          const SongEntry(id: 'sng_c', title: 'Help'),
        ]));
      } else {
        await s.phone.stripe.publishSongs(s.repo, band);
      }
      expect(s.page.wrongPrice, isFalse);
      expect(s.page.offers, isTrue);
      expect(s.page.profile['currency'], 'usd');
    });
  }

  test('prices an older app saved get their currency before it changes',
      () async {
    final s = await scene();
    await s.forgetPriceCurrency();
    await s.breakOff();
    expect(s.requests.currency, 'usd');
    expect(s.requests.enabled, isTrue);
  });

  for (final old in [true, false]) {
    test('a device that was offline sends its older settings after the change: '
        'no old number comes back${old ? ', nor in a band from before' : ''}',
        () async {
      final s = await scene();
      if (old) await s.forgetPriceCurrency();
      final stale = Map<String, dynamic>.from(
          (await s.w.bandData())['bandSettings'] as Map);
      final songs = SongRequestSettings.fromJson(
          Map<String, dynamic>.from(stale['songRequests'] as Map));
      await s.save('nok');
      await s.w.bandDoc().set({
        'bandSettings': {
          ...stale,
          'songRequests': songs.copyWith(songs: [
            ...songs.songs,
            const SongEntry(id: 'sng_c', title: 'Help'),
          ]).toJson(),
        },
      }, SetOptions(merge: true));
      await pumpEventQueue();
      expect(s.requests.songs, hasLength(3));
      expect(s.requests.currency, 'usd');
      await s.phone.stripe.publishSongs(s.repo, band);
      expect(s.phone.app.takesSongRequests, isFalse);
      expect(s.page.offers, isFalse);
      expect(s.page.wrongPrice, isFalse);
    });
  }

  for (final what in ['adds a song', 'changes its goal']) {
    test('a band from before, and a tablet without a network $what: its old '
        'prices do not come back as prices in the new currency', () async {
      final s = await scene();
      await s.forgetPriceCurrency();
      final before = await s.w.bandData();
      // What the tablet will send, made while it knows of no change.
      if (what == 'adds a song') {
        await s.phone.container.read(appStateProvider.notifier).saveSongRequests(
            s.repo,
            band,
            s.requests.copyWith(songs: [
              ...s.requests.songs,
              const SongEntry(id: 'sng_c', title: 'Help'),
            ]));
      } else {
        await s.phone.container
            .read(appStateProvider.notifier)
            .updateBand(s.phone.app.band.copyWith(lastGoalMinor: 20000));
      }
      final late = (await s.w.bandData())['bandSettings'] as Map;
      await s.w.bandDoc().set(before);
      await pumpEventQueue();
      expect(s.requests.currency, isNull);

      await s.save('nok');
      await s.sell(s.requests.copyWith(
          enabled: true, defaultPriceMinor: 5000, songs: [
        for (final song in s.requests.songs) song.copyWith(priceMinor: 7000),
      ]));
      expect(s.page.offers, isTrue);

      await s.w.bandDoc().set({
        'bandSettings': Map<String, dynamic>.from(late),
      }, SetOptions(merge: true));
      await pumpEventQueue();
      expect(s.requests.defaultPriceMinor, 500);
      await s.phone.stripe.publishSongs(s.repo, band);
      expect(s.phone.app.takesSongRequests, isFalse);
      expect(s.page.offers, isFalse);
    });
  }

  test('a goal saved during a set does not bring back the song prices from '
      'before another device changed them', () async {
    final s = await scene();
    final before = (await s.w.bandData())['bandSettings'] as Map;
    (s.phone.container.read(liveSessionProvider.notifier) as _Set).begin();
    await s.w.bandDoc().update({
      'bandSettings.songRequests': {
        ...before['songRequests'] as Map,
        'defaultPriceMinor': 900,
      },
    });
    await pumpEventQueue();
    expect(s.requests.defaultPriceMinor, 500,
        reason: 'the set keeps what it had');

    await s.phone.container
        .read(appStateProvider.notifier)
        .updateBand(s.phone.app.band.copyWith(lastGoalMinor: 20000));
    await pumpEventQueue();
    await s.phone.stripe.publishSongs(s.repo, band);
    await pumpEventQueue();
    final saved = s.repo.readBandSettings(band);
    expect(saved.lastGoalMinor, 20000);
    expect(saved.songRequests.defaultPriceMinor, 900);
    expect(s.page.config!['defaultPriceMinor'], 900);
    expect(s.page.offers, isTrue);
  });

  for (final loaded in [false, true]) {
    test('a goal saved during a set, after the account was left and opened '
        'again, erases no song${loaded ? '' : ' while it is still loading'}',
        () async {
      final s = await scene();
      (s.phone.container.read(liveSessionProvider.notifier) as _Set).begin();
      final accounts =
          s.phone.container.read(accountsDirectoryProvider.notifier);
      // Reading [_Scene.repo] opens the account that is active by then.
      await accounts.setActive(kLocalAccountId);
      expect(s.repo.listBands().map((b) => b.id), isNot(contains(band)));
      await accounts.setActive(StripeWorld.uid);
      expect(s.repo.isWarm, isFalse);
      if (loaded) await pumpEventQueue(times: 100);
      expect(s.repo.isWarm, loaded);
      expect(s.phone.app.accountId, band, reason: 'the set keeps its band');

      await s.phone.container
          .read(appStateProvider.notifier)
          .updateBand(s.phone.app.band.copyWith(lastGoalMinor: 20000));
      await pumpEventQueue(times: 100);
      final saved = (await s.w.bandData())['bandSettings'] as Map;
      expect(saved['lastGoalMinor'], 20000);
      expect((saved['songRequests'] as Map)['songs'], hasLength(2));
      expect((saved['songRequests'] as Map)['enabled'], isTrue);
    });
  }

  test('a band from before: a goal saved during a set leaves the prices alone '
      'that another device set in a new currency', () async {
    final s = await scene();
    await s.forgetPriceCurrency();
    final before = (await s.w.bandData())['bandSettings'] as Map;
    (s.phone.container.read(liveSessionProvider.notifier) as _Set).begin();
    // Another device does all of it.
    await s.w.bandDoc().update({
      'currency': 'nok',
      'tipJar.currency': 'nok',
      'relayJar.currency': 'nok',
      'bandSettings.songRequests': {
        ...before['songRequests'] as Map,
        'currency': 'nok',
        'defaultPriceMinor': 5000,
      },
    });
    await pumpEventQueue();
    expect(s.repo.readRelayJar(band)!.currency, 'nok');
    expect(s.requests.currency, isNull, reason: 'the set keeps what it had');

    await s.phone.container
        .read(appStateProvider.notifier)
        .updateBand(s.phone.app.band.copyWith(lastGoalMinor: 20000));
    await pumpEventQueue();
    final songs = s.repo.readBandSettings(band).songRequests;
    expect((songs.defaultPriceMinor, songs.currency), (5000, 'nok'));
    // What the open band shows is still of one piece.
    expect((s.requests.defaultPriceMinor, s.requests.currency), (500, 'usd'));
  });

  /// The band has neither a tip link nor a page, and an app from before noted
  /// its currency nowhere.
  Future<_Scene> nobodyKnows() async {
    final s = await scene(currency: 'gbp');
    await s.phone.stripe.disconnect(band);
    await s.phone.container
        .read(appStateProvider.notifier)
        .clearRelayJar(s.repo, band);
    await pumpEventQueue();
    await s.forgetPriceCurrency();
    await s.w.bandDoc().update({'currency': FieldValue.delete()});
    await pumpEventQueue();
    expect(s.phone.app.takesSongRequests, isTrue);
    return s;
  }

  test('Stripe is connected right away in a band whose old currency nobody '
      'knows: the songs go off', () async {
    final s = await nobodyKnows();
    await s.phone.stripe.connect(key, draft: (
      currency: s.phone.app.currency,
      displayName: 'Neon Foxes',
      thankYouMessage: 'T',
    ));
    await pumpEventQueue(times: 200);
    expect(s.phone.app.takesSongRequests, isFalse);
    expect(s.linksOn, [s.phone.app.tipJar!.paymentLinkId]);
  });

  test('a tip page is made right away in a band whose old currency nobody '
      'knows: the songs go off', () async {
    final s = await nobodyKnows();
    s.page.config = null; // A new page knows no songs.
    await s.phone.stripe.changeTipPage(s.repo, band, (_, _, _) async {
      await s.phone.container.read(appStateProvider.notifier).setRelayJar(
          s.repo,
          band,
          RelayJar(
              jarId: 'jar_2',
              tipUrl: 'https://tip.live.tips/t/2',
              artistName: 'Neon Foxes',
              currency: s.phone.app.currency,
              revolutUsername: 'foxes',
              createdAtMs: 2),
          'secret');
    });
    await pumpEventQueue(times: 100);
    expect(s.phone.app.takesSongRequests, isFalse);
    expect(s.page.offers, isFalse);
  });

  group('another Stripe account with another currency, and prices an older app '
      'saved: no song is sold for the old number,', () {
    final other = fakeKey('wxyz');
    const songs = SongRequestSettings(
        enabled: true,
        methods: ['stripe'],
        songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);
    TipPageDraft draft(String currency) => (
          currency: currency,
          displayName: 'Neon Foxes',
          thankYouMessage: 'T',
        );

    void expectOff(AppState app) {
      expect(app.songCurrency, 'usd');
      expect(app.band.songRequests.currency, 'eur');
      expect(app.takesSongRequests, isFalse);
      expect(app.band.songRequests.songs.single.stripe, isNull);
    }

    test('signed in', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.container.read(appStateProvider.notifier).switchAccount(band);
      await phone.stripe.connect(key, draft: draft('eur'));
      await phone.saveSongs(songs);
      await w.bandDoc().update(
          {'bandSettings.songRequests.currency': FieldValue.delete()});
      await pumpEventQueue();
      w.stripe.allow(other, account: 'B');
      await phone.stripe
          .connect(other, draft: draft('usd'), changeAccount: true);
      await pumpEventQueue(times: 200);
      expectOff(phone.app);
    });

    test('without an account', () async {
      final w = StripeWorld()
        ..stripe.allow(key)
        ..stripe.allow(other, account: 'B');
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(
            await seededStore(accountId: 'acc_a', bandName: 'A')),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        initialRelaySecretProvider.overrideWithValue(null),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
      ]);
      addTearDown(container.dispose);
      container.listen(appStateProvider, (_, _) {});
      final repo = container.read(accountDataRepositoryProvider);
      Future<void> connect(String key, String currency) async {
        final requests =
            StripeRequests(StripeClient(key, httpClient: w.stripe.client()));
        await container.read(stripeKeyProvider.notifier).connectWithoutAccount(
            requests, repo, 'acc_a', key,
            draft: draft(currency));
        requests.close();
        await pumpEventQueue(times: 200);
      }

      await connect(key, 'eur');
      await repo.saveBandSettings(
          'acc_a', const BandSettings(songRequests: songs));
      await connect(other, 'usd');
      expectOff(container.read(appStateProvider).copyWith(
          band: repo.readBandSettings('acc_a')));
    });
  });

  test('songs in another currency than the page are neither offered nor linked',
      () async {
    final s = await scene();
    final links = s.w.stripe.links.length;
    await s.sell(s.requests.copyWith(currency: 'nok', songs: [
      ...s.requests.songs,
      const SongEntry(id: 'sng_c', title: 'Help'),
    ]).copyWith(enabled: false));
    await s.phone.saveSongs(s.requests.copyWith(enabled: true));
    await s.phone.stripe.publishSongs(s.repo, band);
    expect(s.requests.enabled, isTrue);
    expect(s.requests.currency, 'nok');
    expect(s.phone.app.takesSongRequests, isFalse);
    expect(s.page.offers, isFalse);
    expect(s.w.stripe.links, hasLength(links));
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

    test('also when the password of the tip page cannot be read', () async {
      final s = await scene(password: false);
      expect(s.phone.app.relaySecret, isNull);
      final jar = await give(s);
      expectSongsOff(s, 'nok');
      expect((s.page.profile['methods'] as Map)['stripeUrl'], jar.url);
      expect(s.phone.app.relayJar!.currency, 'nok');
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
      await pumpEventQueue(times: 200);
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

    test('what is changed while the songs get their links stays', () async {
      final s = await scene();
      await s.phone.stripe.disconnect(band);
      var off = false;
      s.w.stripe.onRequest = (path) async {
        if (off || path != 'products' || s.phone.app.tipJar == null) return;
        off = true;
        // "Song requests" on this device, while the connect goes on.
        final notifier = s.phone.container.read(appStateProvider.notifier);
        await notifier.saveSongRequests(
            s.repo,
            band,
            s.requests.copyWith(enabled: false, songs: [
              ...s.requests.songs,
              const SongEntry(id: 'sng_c', title: 'Help'),
            ]));
        unawaited(s.phone.stripe.publishSongs(s.repo, band));
      };
      await s.phone.stripe.connect(key, draft: (
        currency: s.phone.app.currency,
        displayName: 'Neon Foxes',
        thankYouMessage: 'T',
      ));
      await pumpEventQueue(times: 200);
      expect(off, isTrue);
      expect(s.requests.enabled, isFalse);
      expect(s.requests.songs, hasLength(3));
      expect(s.page.offers, isFalse);
    });

    test('nobody waits for the links of the songs', () async {
      final s = await scene();
      await s.phone.stripe.disconnect(band);
      final first = Completer<void>(), second = Completer<void>();
      var products = 0;
      s.w.stripe.onRequest = (path) async {
        if (path != 'products' || s.w.stripe.requests.last.method == 'GET') {
          return;
        }
        // The first is the tip link's own.
        if (++products == 1) return;
        await (products == 2 ? first : second).future;
      };
      await s.phone.stripe.connect(key, draft: (
        currency: s.phone.app.currency,
        displayName: 'Neon Foxes',
        thankYouMessage: 'T',
      ));
      expect(s.phone.app.hasStripe, isTrue);
      await pumpEventQueue(times: 200);
      expect(products, 2, reason: 'the first song is under way');

      // One song at a time: the save of the name comes in between.
      final saved = s.phone.stripe.saveDetails(
          name: 'Other Foxes',
          currency: s.phone.app.currency,
          thankYouMessage: 'T');
      first.complete();
      await saved;
      expect(s.page.profile['artistName'], 'Other Foxes');
      expect(s.requests.stripeLinkTargets, hasLength(1),
          reason: 'a finished link is saved at once');
      second.complete();
      await pumpEventQueue(times: 200);
      expect(s.requests.stripeLinkTargets, hasLength(2));
      expect(s.page.wrongPrice, isFalse);
    });

    test('the app closes after the last link was saved, before the page has '
        'it: the next start tells the page', () async {
      final s = await scene();
      await s.phone.stripe.disconnect(band);
      var gone = false;
      s.page.before = (_) {
        if (gone) throw http.ClientException('offline');
      };
      s.w.stripe.onRequest = (_) async {
        if (s.requests.stripeLinkTargets.length == 1) gone = true;
      };
      await s.phone.stripe.connect(key, draft: (
        currency: s.phone.app.currency,
        displayName: 'Neon Foxes',
        thankYouMessage: 'T',
      ));
      await pumpEventQueue(times: 300);
      final links = s.requests.stripeLinkTargets.keys.toList();
      expect(links, hasLength(2));
      expect(jsonEncode(s.page.config), isNot(contains('stripeUrl')));

      gone = false;
      s.w.stripe.onRequest = null;
      final again = await s.w.device(restarts: s.phone, also: [
        relayClientProvider.overrideWithValue(
            RelayClient(auth: FakeRelayAuth(), invoke: s.page.call)),
        liveSessionProvider.overrideWith(_Set.new),
      ]);
      await again.container.read(appStateProvider.notifier).switchAccount(band);
      await again.stripe.check();
      await pumpEventQueue(times: 300);
      for (final link in links) {
        expect(jsonEncode(s.page.config), contains(link));
      }
      expect(again.app.band.songRequests.stripeLinkTargets.keys, links);

      s.page.calls.clear();
      await again.stripe.check();
      await pumpEventQueue(times: 300);
      expect(s.page.calls, isEmpty, reason: 'once is enough');
    });

    test('songs that take no cards get no link', () async {
      final s = await scene();
      await s.sell(s.requests.copyWith(methods: const ['revolut']));
      await s.phone.stripe.disconnect(band);
      await s.phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue(times: 200);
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

  testWidgets('the account has not confirmed yet that a song link is off: the '
      'page is told the new currency all the same', (tester) async {
    Future<void> turns() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 40));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    final w = _SlowWorld();
    final s = (await tester.runAsync(() => scene(world: w)))!;
    final repo = s.repo as FirestoreRepository;
    await tester.pumpWidget(UncontrolledProviderScope(
        container: s.phone.container,
        child: const RelayKeepalive(child: SizedBox())));
    await turns();

    var unsent = 0;
    repo.serverDocOverride = (doc) async {
      final snap = await doc.get();
      if (doc.path != w.bandDoc().path || !await w.db.waits()) return snap;
      unsent++;
      // Another device brings the old currency back meanwhile.
      s.page.profile = {...s.page.profile, 'currency': 'usd'};
      return _Unsent(snap);
    };
    w.db.held = Completer<void>();
    await tester.runAsync(() => s.save('nok'));
    await turns();
    expect(unsent, 1, reason: 'the refresh came while the save was on its way');
    expect(s.page.profile['currency'], 'usd');

    w.db.held!.complete();
    await turns();
    expect(s.page.profile['currency'], 'nok');
    expect(s.phone.local.readRelaySeenAt(band), isNotNull);
    expectSongsOff(s, 'nok');
    await tester.pumpWidget(const SizedBox());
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
        'Check the prices in Settings, under Song requests, then switch them on '
        'again.');
    final linkWarning = find.textContaining("Stripe can't change the currency of a link");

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

    for (final (old, method) in [
      (false, TipMethod.monzo),
      (false, TipMethod.revolut),
      (true, TipMethod.monzo),
    ]) {
      testWidgets(
          'a change that broke off, then ${method.name} is saved: no song is '
          'sold for the old number${old ? ', nor in a band from before' : ''}',
          (tester) async {
        final s = (await tester.runAsync(() async {
          final s = await scene();
          if (old) await s.forgetPriceCurrency();
          await s.breakOff();
          return s;
        }))!;
        await open(tester, s.phone.container, RelayMethodScreen(method: method));
        await tester.enterText(find.byType(TextField).first, 'neonfoxes');
        await tester.pump();
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(s.page.calls, contains('updateJarProfile'));
        expect(s.page.profile['currency'], 'nok');
        expect(s.page.wrongPrice, isFalse);
        expect(s.page.offers, isFalse);
        expect(s.phone.app.takesSongRequests, isFalse);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('"Set it up" after a disconnect starts with the currency of the '
        'band, and another one there switches the songs off', (tester) async {
      final s = (await tester.runAsync(() async {
        final s = await scene(currency: 'gbp');
        await s.phone.stripe.disconnect(band);
        await s.phone.container
            .read(appStateProvider.notifier)
            .clearRelayJar(s.repo, band);
        await pumpEventQueue();
        return s;
      }))!;
      await open(tester, s.phone.container, const OnboardingDetailsScreen());
      expect(find.textContaining('GBP — '), findsOneWidget);

      await pick(tester, 'GBP', 'NOK');
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      final told =
          find.textContaining('Your song prices were set in GBP.');
      expect(told, findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await turns(tester);
      expect(find.byType(OnboardingDetailsScreen), findsOneWidget);

      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Change currency'));
      await turns(tester);
      expect(find.byType(MethodSelectScreen), findsOneWidget);
      await tester.runAsync(() async {
        await s.phone.stripe.connect(key, draft: (
          currency: 'nok',
          displayName: 'Neon Foxes',
          thankYouMessage: 'T',
        ));
        await pumpEventQueue(times: 200);
      });
      expect(s.phone.app.songCurrency, 'nok');
      expect(s.phone.app.takesSongRequests, isFalse);
      expect(s.linksOn, [s.phone.app.tipJar!.paymentLinkId]);
      await tester.pumpWidget(const SizedBox());
    });

    for (final picks in ['EUR', 'NOK', 'USD']) {
      testWidgets('"Set it up" in a band whose old currency nobody knows: the '
          'songs go off, also with $picks', (tester) async {
        final s = (await tester.runAsync(() async {
          final s = await scene(currency: 'gbp');
          await s.phone.stripe.disconnect(band);
          await s.phone.container
              .read(appStateProvider.notifier)
              .clearRelayJar(s.repo, band);
          await pumpEventQueue();
          // An app from before noted it nowhere.
          await s.forgetPriceCurrency();
          await s.w.bandDoc().update({'currency': FieldValue.delete()});
          await pumpEventQueue();
          expect(s.phone.app.takesSongRequests, isTrue);
          return s;
        }))!;
        await open(tester, s.phone.container, const OnboardingDetailsScreen());
        if (picks != 'EUR') await pick(tester, 'EUR', picks);
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(
            find.text('Song requests will be switched off. Check your song '
                'prices in Settings, under Song requests, then switch them on '
                'again.'),
            findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Change currency'));
        await turns(tester);
        expect(find.byType(MethodSelectScreen), findsOneWidget);
        expect(s.requests.enabled, isFalse);
        final currency = picks.toLowerCase();
        await tester.runAsync(() async {
          await s.phone.stripe.connect(key, draft: (
            currency: currency,
            displayName: 'Neon Foxes',
            thankYouMessage: 'T',
          ));
          await pumpEventQueue(times: 200);
        });
        expect(s.phone.app.songCurrency, currency);
        expect(s.phone.app.takesSongRequests, isFalse);
        expect(s.linksOn, [s.phone.app.tipJar!.paymentLinkId]);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('the new first start asks, too, before the country brings '
        'another currency', (tester) async {
      final s = (await tester.runAsync(() async {
        final s = await scene(currency: 'gbp');
        await s.phone.stripe.disconnect(band);
        await s.phone.container
            .read(appStateProvider.notifier)
            .clearRelayJar(s.repo, band);
        await s.w.bandDoc().update({'country': 'FI'});
        await pumpEventQueue();
        return s;
      }))!;
      await open(tester, s.phone.container,
          const StartNameScreen(createsProfile: false, practice: false));
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      expect(find.textContaining('Your song prices were set in GBP.'),
          findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await turns(tester);
      expect(s.phone.app.currency, 'gbp');

      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Change currency'));
      await turns(tester);
      expect(s.phone.app.currency, 'eur');
      expect(s.phone.app.takesSongRequests, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    for (final country in ['FI', null]) {
      testWidgets('the new first start does not change the currency of a band '
          'without songs, ${country == null ? 'which has no country yet' : 'whose country has another one'}',
          (tester) async {
        final s = (await tester.runAsync(() async {
          final s = await scene(currency: 'gbp');
          await s.phone.saveSongs(const SongRequestSettings());
          await s.phone.stripe.disconnect(band);
          await s.phone.container
              .read(appStateProvider.notifier)
              .clearRelayJar(s.repo, band);
          await s.w.bandDoc().update({'country': ?country});
          await pumpEventQueue();
          return s;
        }))!;
        expect(s.phone.app.currency, 'gbp');
        tester.platformDispatcher.localesTestValue = const [Locale('fi', 'FI')];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await open(tester, s.phone.container,
            const StartNameScreen(createsProfile: false, practice: false));
        expect(find.text('Finland'), findsOneWidget,
            reason: 'the row does not promise euros');
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(find.byType(AlertDialog), findsNothing);
        expect(s.phone.app.activeAccount!.country, 'FI');
        expect(s.phone.app.currency, 'gbp');
        expect(s.phone.container.read(onboardingDraftProvider)!.currency, 'gbp');
        await tester.pumpWidget(const SizedBox());
      });
    }

    for (final what in ['a new song', 'an edited song', 'the default price']) {
      testWidgets('$what, opened before the currency changed, does not switch '
          'requests on', (tester) async {
        final s = (await tester.runAsync(scene))!;
        await open(tester, s.phone.container, const SongRequestsScreen());
        await tester.tap(find.text(switch (what) {
          'a new song' => 'Add a song',
          'an edited song' => 'Blackbird',
          _ => 'Default price',
        }));
        await turns(tester);
        // Another device, or a save that was still under way.
        await tester.runAsync(() => s.save('nok'));
        await turns(tester);
        if (what == 'the default price') {
          await tester.enterText(find.byType(TextField).first, '9');
        } else {
          await tester.enterText(find.byType(TextField).first, 'Help');
        }
        await tester.pump();
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(s.requests.enabled, isFalse);
        expect(s.page.offers, isFalse);
        expect(s.page.wrongPrice, isFalse);
        expect(s.requests.songs, hasLength(what == 'a new song' ? 3 : 2));
        if (what == 'an edited song') {
          expect(s.requests.songs.first.title, 'Help');
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('a price that is too low by card is named, with what to do',
        (tester) async {
      final s = (await tester.runAsync(() async {
        final s = await scene();
        await s.save('nok');
        // Between its own price and the usual one of the other song.
        s.w.stripe.lowestPrice = 800;
        return s;
      }))!;
      await open(tester, s.phone.container, const SongRequestsScreen());
      await tester.tap(find.byType(Switch));
      await turns(tester);
      expect(
          find.text('Too low for card payments: Yesterday. '
              'Set a higher price.'),
          findsOneWidget);
      expect(s.requests.stripeLinkTargets, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the only ticked method leaves the tip page, and comes back: '
        'the songs go and come with it', (tester) async {
      final s = (await tester.runAsync(() async {
        final s = await scene(card: false);
        await s.repo.saveRelayJar(
            band, s.phone.app.relayJar!.copyWith(monzoUsername: 'foxes'));
        await pumpEventQueue();
        return s;
      }))!;
      Future<void> save(String name) async {
        await open(tester, s.phone.container,
            const RelayMethodScreen(method: TipMethod.revolut));
        await tester.enterText(find.byType(TextField).first, name);
        await tester.pump();
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
      }

      await save('');
      expect(s.phone.app.relayJar!.hasRevolut, isFalse);
      expect(s.page.offers, isFalse);
      await save('foxes');
      expect(s.page.offers, isTrue);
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

/// An account that is slow to confirm a save that takes the link from a song.
class _SlowWorld extends StripeWorld {
  final _slow = _SlowDb();

  @override
  _SlowDb get db => _slow;
}

class _SlowDb extends FakeFirebaseFirestore {
  Completer<void>? held;

  Future<bool> waits() async {
    if (held == null || held!.isCompleted) return false;
    final band = await doc('users/${StripeWorld.uid}/bands/${StripeWorld.band}')
        .get();
    final songs = SongRequestSettings.fromJson(Map<String, dynamic>.from(
        (band.data()!['bandSettings'] as Map)['songRequests'] as Map));
    return songs.songs.any((song) => song.stripe == null);
  }

  @override
  Future<void> waitForPendingWrites() async {
    if (await waits()) await held!.future;
  }
}

// Implementing the sealed class is deliberate, like fake_cloud_firestore's own
// fakes.
// ignore: subtype_of_sealed_class
class _Unsent extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Unsent(this._inner);
  final DocumentSnapshot<Map<String, dynamic>> _inner;

  @override
  Map<String, dynamic>? data() => _inner.data();

  @override
  SnapshotMetadata get metadata => _Pending();
}

class _Pending extends Fake implements SnapshotMetadata {
  @override
  bool get hasPendingWrites => true;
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
    final app = phone.app;
    if (next.enabled && !app.takesSongRequests) {
      next = next.copyWith(currency: app.songCurrency);
    }
    await phone.saveSongs(next);
    await phone.stripe.publishSongs(repo, app.accountId);
    await pumpEventQueue();
  }

  /// The settings as an app wrote them that did not note what currency the
  /// prices are in.
  Future<void> forgetPriceCurrency() async {
    await w.bandDoc().update(
        {'bandSettings.songRequests.currency': FieldValue.delete()});
    await pumpEventQueue();
    expect(requests.currency, isNull);
  }

  /// The change to NOK breaks off after the new tip link was made, and the page
  /// keeps its currency.
  Future<void> breakOff() async {
    page.refuses = 'updateJarProfile';
    await expectLater(save('nok'), throwsA(anything));
    await pumpEventQueue();
    expect(phone.app.tipJar!.currency, 'nok');
    expect(page.profile['currency'], 'usd');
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
  void Function()? onLost;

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
      onLost?.call();
      throw http.ClientException('connection closed');
    }
    return const {};
  }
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
