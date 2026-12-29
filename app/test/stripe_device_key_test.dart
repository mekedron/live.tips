import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';

import 'stripe_world.dart';

/// Scenario numbers are those of section 8 of the plan on DEV-1.
void main() {
  final key = fakeKey('abcd');
  final other = fakeKey('wxyz');

  const tipEvents = [
    'checkout.session.completed',
    'checkout.session.async_payment_succeeded',
    'charge.succeeded',
  ];

  Matcher failsWith(StripeConnectFailure failure) => throwsA(
      isA<StripeConnectException>().having((e) => e.failure, 'failure', failure));

  /// Nothing the server ever saw may contain one of the keys.
  void expectNoKeyAtTheServer(StripeWorld w) {
    for (final secret in w.stripe.keys.keys) {
      expect(w.everythingOnTheServer, isNot(contains(secret)));
    }
    expect(w.liveTips.argsOf('stripeConnect'), isEmpty);
    expect(w.liveTips.argsOf('stripeProxy'), isEmpty);
  }

  group('connecting', () {
    test('1: a new artist: link, webhook, key on this device only', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();

      final result = await phone.stripe.connect(key, draft: StripeDevice.draft);

      expect(result.hadTipLink, isFalse);
      expect(result.oldKeyTail, isNull);
      expect(await phone.key, key);
      expect(phone.app.canChangeStripe, isTrue);
      expect(phone.app.tipJar?.paymentLinkId, result.jar.paymentLinkId);
      expect(phone.app.stripeConnection?.verified, isFalse);

      expect(await phone.stripe.testConnection(), isTrue);
      await pumpEventQueue();
      expect(phone.app.stripeConnection?.verified, isTrue);
      expect(w.stripe.endpoints.values.single['enabled_events'], tipEvents,
          reason: 'the event of the test is gone again');
      expectNoKeyAtTheServer(w);
    });

    test('1: the server hears of the tip link before the band shows it',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      final result = await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(w.liveTips.argsOf('stripeHookActivate').single['paymentLinkId'],
          result.jar.paymentLinkId);
    });

    test('2: a key without the webhook permission creates nothing at Stripe',
        () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints'});
      await w.addBand();
      final phone = await w.device();

      await expectLater(
        phone.stripe.connect(key, draft: StripeDevice.draft),
        throwsA(isA<StripeConnectException>()
            .having((e) => e.failure, 'failure', StripeConnectFailure.permissions)
            .having(
                (e) => [
                      for (final c in e.checks!.checks)
                        if (!c.ok) c.label,
                    ],
                'missing',
                ['Webhook Endpoints, Event Destinations'])),
      );
      expect(w.stripe.writes, isEmpty);
      expect(await phone.key, isNull);
      expect(w.liveTips.calls, isEmpty);
    });

    test('2: a key that may only read webhooks fails the same way, and what '
        'was made goes', () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints:write'});
      await w.addBand();
      final phone = await w.device();

      await expectLater(
        phone.stripe.connect(key, draft: StripeDevice.draft),
        throwsA(isA<StripeConnectException>().having(
            (e) => [
                  for (final c in e.checks!.checks)
                    if (!c.ok) c.label,
                ],
            'missing',
            ['Webhook Endpoints, Event Destinations'])),
      );
      expect(w.stripe.links.values.single['active'], isFalse);
      expect(await phone.key, isNull);
      expect(phone.secure.values, isEmpty);
      expect((await w.bandData())['stripeConnection'], isNull);
    });

    test('3: a band that moves keeps its tip link and names its old key',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      final link = w.stripe.addLink();
      await w.addBand(link: link, connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      expect(phone.app.stripeOnServer, isTrue);

      final result = await phone.stripe.connect(key, draft: StripeDevice.draft);

      expect(result.newTipLink, isFalse);
      expect(result.jar.paymentLinkId, link);
      expect(result.oldKeyTail, 'wxyz');
      expect(phone.app.stripeMoved, isTrue);
      expect(await phone.key, key);
      expectNoKeyAtTheServer(w);
    });

    test('3: the links of its songs go along', () async {
      final w = StripeWorld()..stripe.allow(key);
      final link = w.stripe.addLink();
      final songs = SongRequestSettings(enabled: true, songs: [
        SongEntry(
          id: 'sng_1',
          title: 'Wonderwall',
          stripe: const StripeSongLink(
            productId: 'prod_s',
            priceId: 'price_s',
            paymentLinkId: 'plink_song',
            url: 'https://buy.stripe.com/s',
            priceMinor: 500,
            title: 'Wonderwall',
          ),
        ),
      ]);
      await w.addBand(link: link, connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      await phone.container
          .read(appStateProvider.notifier)
          .saveSongRequests(
              phone.container.read(accountDataRepositoryProvider),
              phone.app.storageId,
              songs);
      await pumpEventQueue();

      await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(w.liveTips.argsOf('stripeHookActivate').single['requestLinks'], {
        'plink_song': {'songId': 'sng_1', 'title': 'Wonderwall'},
      });
    });

    test('4: a guest needs six permissions, gets no webhook, and the server '
        'lets go of the key', () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints'});
      final link = w.stripe.addLink();
      await w.addBand(link: link, connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device(guest: true);

      final result = await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();

      expect(result.newTipLink, isFalse);
      expect(w.stripe.writes, isEmpty);
      expect([for (final c in w.liveTips.calls) c.name], ['stripeDisconnect']);
      expect((await w.bandData())['stripeConnection'], isNull);
      expect((await w.bandData())['tipJar'], isNotNull,
          reason: 'the tip page stays');
      expect(phone.app.canChangeStripe, isTrue);
      expect(phone.app.hasStripe, isTrue);
      expectNoKeyAtTheServer(w);
    });

    test('4: the guest keeps the old connection when the new key is refused',
        () async {
      final w = StripeWorld();
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device(guest: true);
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.invalid));
      expect(w.liveTips.calls, isEmpty);
    });

    test('another account or mode is refused, and nothing is touched',
        () async {
      final w = StripeWorld()
        ..stripe.allow(key, account: 'B')
        ..stripe.allow(fakeKey('live', live: true));
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.account));
      await expectLater(
          phone.stripe
              .connect(fakeKey('live', live: true), draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.mode));
      expect(w.stripe.writes, isEmpty);
      expect(w.liveTips.calls, isEmpty);
      expect(await phone.key, isNull);
    });

    test('changing the account on purpose makes a new link and retires the '
        'old one', () async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..stripe.allow(key, account: 'B');
      await w.addBand();
      final phone = await w.device();
      final first =
          await phone.stripe.connect(other, draft: StripeDevice.draft);
      final second = await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);

      expect(second.changedAccount, isTrue);
      expect(second.oldKeyTail, 'wxyz');
      expect(phone.app.tipJar?.paymentLinkId, second.jar.paymentLinkId);
      expect(w.stripe.links[first.jar.paymentLinkId]!['active'], isFalse);
      expect(await phone.key, key);
    });

    test('a Stripe message never comes through', () async {
      final w = StripeWorld();
      await w.addBand();
      final phone = await w.device();
      try {
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        fail('was accepted');
      } catch (e) {
        expect('$e', isNot(contains('abcd')));
      }
      final requests = StripeClient(key, httpClient: w.stripe.client());
      await expectLater(
          requests.get('events'),
          throwsA(isA<StripeApiException>()
              .having((e) => e.message, 'message', isNot(contains('abcd')))));
    });
  });

  group('interrupted', () {
    test('5: killed between the webhook and the server: one webhook, and it '
        'works', () async {
      final w = StripeWorld()..stripe.allow(key);
      final link = w.stripe.addLink();
      await w.addBand(link: link, connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeHookActivate';
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      expect(w.stripe.endpoints, hasLength(1));
      expect(await phone.key, isNull, reason: 'not confirmed yet');
      expect(phone.app.stripeOnServer, isTrue);

      w.liveTips.unreachable = null;
      await phone.stripe.check();
      await pumpEventQueue();

      expect(w.stripe.endpoints, hasLength(1));
      expect(phone.app.stripeConnection?.endpointId,
          w.stripe.endpoints.keys.single);
      expect(await phone.key, key);
      expect(w.stripe.links[link]!['active'], isTrue);
      expectNoKeyAtTheServer(w);
    });

    test('5: the answer of the server got lost: the retry is taken for the '
        'same connection', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      w.liveTips.losesAnswerOf = 'stripeHookActivate';
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(w.stripe.endpoints, hasLength(1));
      expect(await phone.key, key);
    });

    test('5: a first connect that was cut off makes no second tip link',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeHookActivate';
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      w.liveTips.unreachable = null;
      await phone.stripe.check();
      await pumpEventQueue();
      expect(w.stripe.links, hasLength(1));
      expect(phone.app.tipJar?.paymentLinkId, w.stripe.links.keys.single);
    });
  });

  /// Connected to account A with [other] and a song that has a link there.
  /// [key] belongs to account B.
  Future<(StripeWorld, StripeDevice)> leavingA(
      {Set<String> deniedLater = const {}}) async {
    final w = StripeWorld()
      ..stripe.allow(other)
      ..stripe.allow(key, account: 'B');
    await w.addBand();
    final phone = await w.device();
    await phone.stripe.connect(other, draft: StripeDevice.draft);
    final songLink = w.stripe.addLink();
    final app = phone.container.read(appStateProvider.notifier);
    await app.saveSongRequests(
        phone.container.read(accountDataRepositoryProvider),
        phone.app.storageId,
        SongRequestSettings(enabled: true, methods: const [
      'stripe'
    ], songs: [
      SongEntry(
        id: 'sng_1',
        title: 'Wonderwall',
        stripe: StripeSongLink(
          productId: 'prod_s',
          priceId: 'price_s',
          paymentLinkId: songLink,
          url: 'https://buy.stripe.com/s',
          priceMinor: 500,
          title: 'Wonderwall',
        ),
      ),
    ]));
    await pumpEventQueue();
    w.stripe.allow(other, denied: deniedLater);
    return (w, phone);
  }

  /// The band is in account B, and nothing of it works in account A any more.
  Future<void> expectMovedToB(StripeWorld w, StripeDevice phone) async {
    // The song links are made after the connect.
    await pumpEventQueue(times: 200);
    final links = {
      for (final link in w.stripe.links.entries)
        if (link.value['active'] == true) link.key: link.value['account'],
    };
    final song = phone.app.band.songRequests.songs.single.stripe;
    expect(links, {
      phone.app.tipJar!.paymentLinkId: 'B',
      song!.paymentLinkId: 'B',
    });
    expect(((await w.bandData())['tipJar'] as Map)['paymentLinkId'],
        phone.app.tipJar!.paymentLinkId);
    final hook = w.stripe.endpoints.values.single;
    expect(hook['account'], 'B');
    expect(phone.app.stripeConnection!.endpointId, hook['id']);
    expect(await phone.key, key);
    expect(phone.app.canChangeStripe, isTrue);
    expect(phone.secure.values.keys,
        isNot(contains(startsWith(SecureStore.kPendingKeyBase))));
    final notes = phone.local.readStripeDeviceState(StripeWorld.band);
    expect(notes.pendingJar, isNull);
    expect(notes.reservedId, isNull);
    expect(notes.leavingLinks, isEmpty);
  }

  /// The webhook, the tip link and the song link of account A.
  void expectEverythingLeft(StripeDevice phone, String connectionId) {
    final kept = phone.local.readStripeLeftovers().single;
    expect(kept.uid, StripeWorld.uid);
    expect(kept.left.webhook,
        'https://tip.live.tips/stripe/webhook/$connectionId');
    expect(kept.left.links, isTrue);
    expect(kept.left.songs, 1);
    expect(kept.left.pageName, 'Neon Foxes');
    expect(jsonEncode(kept.toJson()), isNot(contains('rk_')));
  }

  group('a cut-off connect, and then another key:', () {
    /// Tries to connect [first] and gets no further than the webhook.
    Future<void> cutOff(StripeWorld w, StripeDevice phone, String first) async {
      w.liveTips.unreachable = 'stripeHookActivate';
      await expectLater(phone.stripe.connect(first, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      w.liveTips.unreachable = null;
      expect(phone.local.readStripeDeviceState(StripeWorld.band).reservedId,
          isNotNull);
    }

    /// A band without Stripe whose connect to account A was cut off. [key] is
    /// of account [account].
    Future<(StripeWorld, StripeDevice)> firstCutOff(
        {String account = 'B'}) async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..stripe.allow(key, account: account);
      await w.addBand();
      final phone = await w.device();
      await cutOff(w, phone, other);
      expect(w.stripe.links.values.single['active'], isTrue);
      expect(w.stripe.endpoints, hasLength(1));
      return (w, phone);
    }

    /// The band is connected with [key], and nothing of the attempt is noted.
    /// [alone]: nothing of it is at Stripe either.
    Future<void> expectConnected(StripeWorld w, StripeDevice phone,
        {bool alone = true}) async {
      await pumpEventQueue();
      expect(await phone.key, key);
      final link = phone.app.tipJar!.paymentLinkId;
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(w.stripe.endpoints, contains(phone.app.stripeConnection!.endpointId));
      final notes = phone.local.readStripeDeviceState(StripeWorld.band);
      expect((notes.pendingJar, notes.reservedId), (null, null));
      expect(await phone.secure.readPendingKey(StripeWorld.band), isNull);
      if (!alone) return;
      expect([
        for (final e in w.stripe.links.entries)
          if (e.value['active'] == true) e.key,
      ], [link]);
      expect(w.stripe.endpoints, hasLength(1));
    }

    test('of another account: the webhook and the link of the first go',
        () async {
      final (w, phone) = await firstCutOff();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await expectConnected(w, phone);
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });

    test('of another account, for a band that was connected: only the new '
        'account has something', () async {
      final (w, phone) = await leavingA();
      final again = fakeKey('mnop');
      w.stripe.allow(again);
      await cutOff(w, phone, again);
      expect(w.stripe.endpoints, hasLength(2));
      await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);
      await expectMovedToB(w, phone);
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });

    for (final (what, stop) in <(String, void Function(StripeWorld))>[
      ('is gone', (w) => w.stripe.keys.remove(other)),
      (
        'gets no answer',
        (w) => w.stripe.onRequest = (_) async {
              if (w.stripe.requests.last.key == other) {
                throw const SocketException('offline');
              }
            }
      ),
    ]) {
      test('the first key $what: the band is connected, and the artist hears '
          'what stays', () async {
        final (w, phone) = await firstCutOff();
        final link = w.stripe.links.keys.single;
        final hook = w.stripe.endpoints.values.single['url'];
        stop(w);
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        await expectConnected(w, phone, alone: false);
        final kept = phone.container.read(stripeLeftoversProvider).single;
        expect(kept.id, link);
        expect(kept.uid, StripeWorld.uid);
        expect(kept.left.webhook, hook);
        expect(kept.left.links, isTrue);
        expect(kept.left.songs, 0);
        expect(kept.left.pageName, 'Neon Foxes');
        expect(kept.left.livemode, isFalse);
      });
    }

    test('the first key may not delete webhooks any more: only that stays',
        () async {
      final (w, phone) = await firstCutOff();
      final hook = w.stripe.endpoints.values.single['url'];
      w.stripe.allow(other, denied: {'webhook_endpoints:write'});
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await expectConnected(w, phone, alone: false);
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect(left.webhook, hook);
      expect(left.links, isFalse);
    });

    test('a repair that was cut off: its webhook goes, too', () async {
      final (w, phone) = await leavingA();
      w.stripe.endpoints.clear();
      w.liveTips.unreachable = 'stripeHookActivate';
      expect(await phone.stripe.check(), isFalse);
      w.liveTips.unreachable = null;
      expect(w.stripe.endpoints, hasLength(1));
      await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);
      await expectMovedToB(w, phone);
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });

    test('of the same account: it goes on with the link, also when the first '
        'key is gone', () async {
      final (w, phone) = await firstCutOff(account: 'A');
      w.stripe.keys.remove(other);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await expectConnected(w, phone);
      expect(w.stripe.links, hasLength(1));
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });

    test('of the same account with another name: the first link goes',
        () async {
      final (w, phone) = await firstCutOff(account: 'A');
      await phone.stripe.connect(key, draft: (
        currency: 'eur',
        displayName: 'Other Name',
        thankYouMessage: 'Thanks',
      ));
      await expectConnected(w, phone);
      expect(w.stripe.links, hasLength(2));
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });
  });

  group('an attempt that is given up:', () {
    /// A band without Stripe whose connect to account A was cut off: a tip link
    /// and a webhook are there, and nobody uses them.
    Future<(StripeWorld, StripeDevice)> firstCutOff() async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..stripe.allow(key, account: 'B');
      await w.addBand();
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeHookActivate';
      await expectLater(phone.stripe.connect(other, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      w.liveTips.unreachable = null;
      expect(w.stripe.links.values.single['active'], isTrue);
      expect(w.stripe.endpoints, hasLength(1));
      return (w, phone);
    }

    /// Connected to account A, where a repair of the phone was cut off: its
    /// webhook is there, and nobody uses it.
    Future<(StripeWorld, StripeDevice)> repairCutOff() async {
      final (w, phone) = await leavingA();
      w.stripe.endpoints.clear();
      w.liveTips.unreachable = 'stripeHookActivate';
      expect(await phone.stripe.check(), isFalse);
      w.liveTips.unreachable = null;
      expect(w.stripe.endpoints, hasLength(1));
      return (w, phone);
    }

    /// Another device brings the band to the account of [to].
    Future<StripeDevice> laptopMoves(StripeWorld w, {String? to}) async {
      final laptop = await w.device(id: 'laptop');
      await laptop.secure.writeDeviceKey(StripeWorld.band, other);
      await laptop.stripe.connect(to ?? key,
          draft: StripeDevice.draft, changeAccount: true);
      await pumpEventQueue();
      return laptop;
    }

    /// Nothing of the attempt is on [phone] any more.
    Future<void> expectForgotten(StripeDevice phone) async {
      final notes = phone.local.readStripeDeviceState(StripeWorld.band);
      expect((notes.pendingJar, notes.reservedId), (null, null));
      expect(notes.givenUp, isFalse);
      expect(await phone.secure.readPendingKey(StripeWorld.band), isNull);
    }

    /// What the band uses works, and it is all that does.
    Future<void> expectOnlyTheBands(StripeWorld w) async {
      final band = await w.bandData();
      expect(w.stripe.endpoints.keys,
          [(band['stripeConnection'] as Map)['endpointId']]);
      final songs = ((band['bandSettings'] as Map?)?['songRequests']
          as Map?)?['songs'] as List?;
      expect({
        for (final e in w.stripe.links.entries)
          if (e.value['active'] == true) e.key,
      }, {
        (band['tipJar'] as Map)['paymentLinkId'],
        for (final song in songs ?? const [])
          ?((song as Map)['stripe'] as Map?)?['paymentLinkId'],
      });
    }

    test('Stripe refuses the first key at the next start: the artist hears of '
        'the link and the webhook', () async {
      final (w, phone) = await firstCutOff();
      final link = w.stripe.links.keys.single;
      final hook = w.stripe.endpoints.values.single['url'];
      w.stripe.keys.remove(other);

      final again = await w.device(restarts: phone);
      await again.stripe.check();
      final kept = again.container.read(stripeLeftoversProvider).single;
      expect(kept.id, link);
      expect(kept.uid, StripeWorld.uid);
      expect(kept.left.webhook, hook);
      expect(kept.webhookIds, [w.stripe.endpoints.keys.single]);
      expect([for (final left in kept.left.linkList) left.id], [link]);
      expect(kept.left.pageName, 'Neon Foxes');
      expect(kept.left.livemode, isFalse);
      await expectForgotten(again);
    });

    for (final listed in [false, true]) {
      test('another device connects the band in the same account '
          '${listed ? 'after' : 'before'} the list is there: it names the old '
          'link, never the one in use', () async {
        final (w, phone) = await firstCutOff();
        final link = w.stripe.links.keys.single;
        final hook = w.stripe.endpoints.keys.single;
        w.stripe.keys.remove(other);
        var again = phone;
        Future<void> start() async {
          again = await w.device(restarts: again);
          await again.stripe.check();
        }

        if (listed) await start();
        w.stripe.allow(key);
        final laptop = await w.device(id: 'laptop');
        await laptop.stripe.connect(key, draft: StripeDevice.draft);
        await pumpEventQueue();
        await start();

        final band = await w.bandData();
        final live = (band['tipJar'] as Map)['paymentLinkId'];
        expect(live, isNot(link));
        expect(w.stripe.links[live]!['active'], isTrue);
        final shown = stillToCleanUp(
                again.container.read(stripeLeftoversProvider),
                stripeInUse(
                    again.container.read(accountDataRepositoryProvider)))
            .single;
        expect([for (final left in shown.left.linkList) left.id], [link]);
        expect(shown.webhookIds, [hook]);
      });
    }

    test('the first key may not see links any more: the webhook goes, the link '
        'is named', () async {
      final (w, phone) = await firstCutOff();
      w.stripe.allow(other, denied: {'payment_links'});
      await phone.stripe.check();
      expect(w.stripe.endpoints, isEmpty);
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.links, left.webhook), (true, null));
      await expectForgotten(phone);
    });

    test('no connection at the next start: everything stays, and the start '
        'after that finishes it', () async {
      final (w, phone) = await firstCutOff();
      w.stripe.offline = true;
      expect(await phone.stripe.check(), isFalse);
      final notes = phone.local.readStripeDeviceState(StripeWorld.band);
      expect(notes.pendingJar, isNotNull);
      expect(notes.reservedId, isNotNull);
      expect(await phone.secure.readPendingKey(StripeWorld.band), other);
      expect(phone.local.readStripeLeftovers(), isEmpty);

      w.stripe.offline = false;
      expect(await phone.stripe.check(), isTrue);
      await pumpEventQueue();
      await expectForgotten(phone);
      await expectOnlyTheBands(w);
    });

    test('another device connected the band meanwhile: only the attempt goes',
        () async {
      final (w, phone) = await firstCutOff();
      await laptopMoves(w);
      await phone.stripe.check();
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('the same, with a first key that may not delete webhooks: that is '
        'named', () async {
      final (w, phone) = await firstCutOff();
      final hook = w.stripe.endpoints.values.single['url'];
      await laptopMoves(w);
      w.stripe.allow(other, denied: {'webhook_endpoints:write'});
      await phone.stripe.check();
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.links, left.webhook), (false, hook));
      await expectForgotten(phone);
    });

    test('a new key for the same link was cut off, then the band moved: its '
        'webhook goes', () async {
      final (w, phone) = await leavingA();
      final again = fakeKey('mnop');
      w.stripe.allow(again);
      w.liveTips.unreachable = 'stripeHookActivate';
      await expectLater(phone.stripe.connect(again, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      w.liveTips.unreachable = null;
      await laptopMoves(w);
      expect(w.stripe.endpoints, hasLength(2));
      await phone.stripe.check();
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('another device disconnected a finished connect, and then the key was '
        'deleted: that device told the artist, this one names nothing',
        () async {
      final (w, phone) = await firstCutOff();
      await phone.stripe.check();
      await pumpEventQueue();
      final before = phone.local.readStripeDeviceState(StripeWorld.band);
      final connection =
          (await w.bandData())['stripeConnection'] as Map<String, dynamic>;
      // The database has the link and never confirmed the rest, so the notes
      // are still there.
      await phone.local.saveStripeDeviceState(
          StripeWorld.band,
          before.copyWith(
              connected: true,
              linkSaved: true,
              reservedId: connection['connectionId'],
              pendingJar: phone.app.tipJar));
      await phone.secure.writePendingKey(StripeWorld.band, other);
      final laptop = await w.device(id: 'laptop');
      await laptop.secure.writeDeviceKey(StripeWorld.band, other);
      await laptop.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      expect(w.stripe.endpoints, isEmpty);
      w.stripe.keys.remove(other);
      await phone.stripe.check();
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('the server took the connect late, while Stripe refused the key: what '
        'the band uses now stays', () async {
      final (w, phone) = await firstCutOff();
      final hook = w.stripe.endpoints.values.single;
      final notes = phone.local.readStripeDeviceState(StripeWorld.band);
      w.stripe.onRequest = (_) async {
        w.stripe.onRequest = null;
        w.stripe.allow(other, denied: {'payment_links'});
        await w.bandDoc().update({
          'stripeConnection': {
            'custody': 'device',
            'connectionId': notes.reservedId,
            'endpointId': hook['id'],
            'livemode': false,
            'keyHint': 'rk_test_…wxyz',
          },
        });
      };
      await phone.stripe.check();
      expect(w.stripe.endpoints, contains(hook['id']));
      expect(w.stripe.links.values.single['active'], isTrue);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      expect(await phone.secure.readPendingKey(StripeWorld.band), other);
    });

    test('a refused webhook was never made: it is not named', () async {
      final w = StripeWorld()..stripe.allow(other);
      await w.addBand();
      final phone = await w.device();
      w.stripe.onRequest = (path) async {
        if (path == 'webhook_endpoints' &&
            w.stripe.requests.last.method == 'POST') {
          w.stripe.keys.remove(other);
        }
      };
      await expectLater(phone.stripe.connect(other, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.invalid));
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.links, left.webhook), (true, null));
      await expectForgotten(phone);
    });

    /// A connect that failed for good. The connection broke while it was being
    /// undone: the link is off, and the app does not know it.
    Future<(StripeWorld, StripeDevice)> undoCutOff() async {
      final w = StripeWorld()
        ..stripe.allow(other, denied: {'webhook_endpoints:write'})
        ..stripe.allow(key, account: 'B');
      await w.addBand();
      final phone = await w.device();
      w.stripe.onRequest = (path) async {
        if (w.stripe.requests.last.method == 'POST' &&
            path.startsWith('payment_links/')) {
          // It arrives, and its answer does not.
          w.stripe.links.values.single['active'] = false;
          throw const SocketException('offline');
        }
      };
      await expectLater(phone.stripe.connect(other, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.permissions));
      w.stripe.onRequest = null;
      expect(phone.local.readStripeLeftovers(), isEmpty);
      expect(await phone.secure.readPendingKey(StripeWorld.band), other);
      return (w, phone);
    }

    /// The band is not connected, and nothing at Stripe works.
    Future<void> expectNothingOn(StripeWorld w) async {
      final band = await w.bandData();
      expect((band['stripeConnection'], band['tipJar']), (null, null));
      expect([for (final link in w.stripe.links.values) link['active']],
          everyElement(isFalse));
      expect(w.stripe.endpoints, isEmpty);
    }

    test('the connection breaks while a refused connect is undone: the next '
        'start only finishes that, also when the key could connect by then',
        () async {
      final (w, phone) = await undoCutOff();
      w.stripe.allow(other);
      final again = await w.device(restarts: phone);
      await again.stripe.check();
      await pumpEventQueue();
      await expectNothingOn(w);
      expect(again.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(again);
    });

    test('live.tips does not answer when a refused connect is to be undone: it '
        'is given up all the same', () async {
      final w = StripeWorld()
        ..stripe.allow(other, denied: {'webhook_endpoints:write'});
      await w.addBand();
      final phone = await w.device();
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      w.stripe.onRequest = (path) async {
        if (path == 'webhook_endpoints' &&
            w.stripe.requests.last.method == 'POST') {
          repo.serverDocOverride = (_) => throw Exception('offline');
        }
      };
      await expectLater(phone.stripe.connect(other, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.permissions));
      expect(w.stripe.links.values.single['active'], isTrue);
      w.stripe
        ..onRequest = null
        ..allow(other);
      final again = await w.device(restarts: phone);
      await again.stripe.check();
      await pumpEventQueue();
      await expectNothingOn(w);
      await expectForgotten(again);
    });

    test('the app is closed right before it deletes the key of a given-up '
        'attempt: that key does not connect the band later', () async {
      final (w, phone) = await leavingA();
      final again = fakeKey('mnop');
      w.stripe.allow(again, denied: {'webhook_endpoints:write'});
      Future<Object?> connection() async =>
          ((await w.bandData())['stripeConnection'] as Map)['connectionId'];
      final before = await connection();
      phone.secure.beforeDeletePendingKey = () => throw Exception('closed');
      await expectLater(phone.stripe.connect(again, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.permissions));
      phone.secure.beforeDeletePendingKey = null;
      expect(await phone.secure.readPendingKey(StripeWorld.band), again);
      w.stripe.allow(again);
      final next = await w.device(restarts: phone);
      await next.stripe.check();
      await pumpEventQueue();
      expect(await connection(), before);
      expect(await next.key, other);
      await expectForgotten(next);
    });

    test('the same, and the artist connects again: the link is on', () async {
      final (w, phone) = await undoCutOff();
      w.stripe.allow(other);
      await phone.stripe.connect(other, draft: StripeDevice.draft);
      await pumpEventQueue();
      expect(w.stripe.links, hasLength(1));
      await expectOnlyTheBands(w);
      await expectForgotten(phone);
      final again = await w.device(restarts: phone);
      expect(await again.stripe.check(), isTrue);
      await pumpEventQueue();
      await expectOnlyTheBands(w);
    });

    test('a connect that is being undone, and another device connects and '
        'disconnects the band: it stays disconnected', () async {
      final (w, phone) = await undoCutOff();
      final laptop = await laptopMoves(w);
      await laptop.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      w.stripe.allow(other);
      final again = await w.device(restarts: phone);
      await again.stripe.check();
      await pumpEventQueue();
      await expectNothingOn(w);
      expect(again.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(again);
    });

    test('the server took a connect and the phone could not save the key, then '
        'another device disconnects: it stays disconnected', () async {
      final w = StripeWorld()..stripe.allow(other);
      await w.addBand();
      final phone = await w.device();
      phone.secure.beforeWrite = (_) => throw Exception('keychain refuses');
      await expectLater(phone.stripe.connect(other, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      phone.secure.beforeWrite = null;
      await pumpEventQueue();
      final laptop = await w.device(id: 'laptop');
      await laptop.secure.writeDeviceKey(StripeWorld.band, other);
      await laptop.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      await expectNothingOn(w);

      final again = await w.device(restarts: phone);
      await again.stripe.check();
      await pumpEventQueue();
      await expectNothingOn(w);
      expect(again.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(again);
    });

    for (final off in [true, false]) {
      test('a connect that is being undone, and the key may not change links '
          'any more: that ends, and a link that is ${off ? 'off is not' : 'on is'} '
          'named', () async {
        final (w, phone) = await undoCutOff();
        final MapEntry(key: id, value: link) = w.stripe.links.entries.single;
        link['active'] = !off;
        w.stripe.allow(other,
            denied: {'webhook_endpoints:write', 'payment_links:write'});
        final again = await w.device(restarts: phone);
        await again.stripe.check();
        await pumpEventQueue();
        await expectForgotten(again);
        expect([
          for (final kept in again.local.readStripeLeftovers())
            (kept.id, kept.left.links, kept.left.webhook),
        ], [
          if (!off) (id, true, null),
        ]);
      });
    }

    for (final guest in [false, true]) {
      test('the tip link of a finished connect never reached the database, and '
          'the key is gone${guest ? ', a guest' : ''}: this device names the '
          'link', () async {
        final w = StripeWorld()..stripe.allow(other);
        await w.addBand();
        final phone = await w.device(guest: guest);
        await phone.stripe.connect(other, draft: StripeDevice.draft);
        await pumpEventQueue();
        final jar = phone.app.tipJar!;
        final connection = (await w.bandData())['stripeConnection'] as Map?;
        // The write of the link waited for a network, and was lost when the app
        // was closed.
        await w.bandDoc().update({'tipJar': FieldValue.delete()});
        await phone.local.saveStripeDeviceState(
            StripeWorld.band,
            phone.local.readStripeDeviceState(StripeWorld.band).copyWith(
                connected: true,
                pendingJar: jar,
                reservedJar: jar,
                reservedId: connection?['connectionId']));
        await phone.secure.writePendingKey(StripeWorld.band, other);
        phone.container.dispose();
        if (!guest) {
          final laptop = await w.device(id: 'laptop');
          final told = await laptop.stripe.disconnect(StripeWorld.band);
          expect(told!.left.links, isFalse);
          expect(told.left.webhook, isNotNull);
          await pumpEventQueue();
        }
        w.stripe.keys.remove(other);
        final again = await w.device(restarts: phone, guest: guest);
        await again.stripe.check();
        await pumpEventQueue();
        final kept = again.local.readStripeLeftovers().single;
        expect((kept.id, kept.left.links, kept.left.webhook),
            (jar.paymentLinkId, true, null));
        await expectForgotten(again);
      });
    }

    test('a repair was cut off, then the band moved: a key of the new account '
        'leaves no webhook in the old one', () async {
      final (w, phone) = await repairCutOff();
      await laptopMoves(w);
      expect(w.stripe.endpoints, hasLength(2));
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('the same, and the key of the old account is gone: the webhook is '
        'named', () async {
      final (w, phone) = await repairCutOff();
      final hook = w.stripe.endpoints.values.single['url'];
      await laptopMoves(w);
      w.stripe.keys.remove(other);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.links, left.webhook), (false, hook));
    });

    test('the same, and the new key comes from the other device', () async {
      final (w, phone) = await repairCutOff();
      await laptopMoves(w);
      await phone.stripe.receive(StripeWorld.band, key, transfer: 't');
      await pumpEventQueue();
      expect(await phone.key, key);
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('the same, and the old key is gone: the webhook is named', () async {
      final (w, phone) = await repairCutOff();
      final hook = w.stripe.endpoints.values.single['url'];
      await laptopMoves(w);
      w.stripe.keys.remove(other);
      await phone.stripe.receive(StripeWorld.band, key, transfer: 't');
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.links, left.webhook), (false, hook));
    });

    test('the band moved from test to live mode: the webhook in test mode is '
        'named as such', () async {
      final (w, phone) = await repairCutOff();
      final hook = w.stripe.endpoints.values.single['url'];
      final live = fakeKey('live', live: true);
      w.stripe.allow(live);
      await laptopMoves(w, to: live);
      w.stripe.keys.remove(other);
      await phone.stripe.connect(live, draft: StripeDevice.draft);
      final left = phone.container.read(stripeLeftoversProvider).single.left;
      expect((left.webhook, left.livemode), (hook, false));
    });

    test('a repair was cut off, and a new key of the same account follows: '
        'nothing is named, also when the old key is gone', () async {
      final (w, phone) = await repairCutOff();
      final again = fakeKey('mnop');
      w.stripe
        ..allow(again)
        ..keys.remove(other);
      await phone.stripe.connect(again, draft: StripeDevice.draft);
      await pumpEventQueue();
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectForgotten(phone);
    });

    test('a repair may not delete the webhook of the one before: it is not '
        'forgotten', () async {
      final (w, phone) = await repairCutOff();
      w.stripe.allow(other, denied: {'webhook_endpoints:write'});
      await phone.stripe.check();
      expect(phone.container.read(stripeKeyProvider),
          StripeCheckVerdict.needsPermission);
      w.stripe.allow(other);
      await phone.stripe.check();
      await pumpEventQueue();
      await expectOnlyTheBands(w);
      expect(phone.local.readStripeLeftovers(), isEmpty);
    });
  });

  group('finishing a connect', () {
    test('a change of the account leaves nothing behind in the old one',
        () async {
      final (w, phone) = await leavingA();
      await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await expectMovedToB(w, phone);
    });

    test('what the old key may not delete is named', () async {
      final (w, phone) =
          await leavingA(deniedLater: {'webhook_endpoints:write'});
      final before = phone.app.stripeConnection!.connectionId;
      await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);
      final left = phone.local.readStripeLeftovers().single.left;
      expect(left.webhook, 'https://tip.live.tips/stripe/webhook/$before');
      expect(left.links, isFalse);
      expect(w.stripe.endpoints, hasLength(2));
    });

    test('an old key that is gone leaves everything to the artist', () async {
      final (w, phone) = await leavingA();
      w.stripe.keys.remove(other);
      final before = phone.app.stripeConnection!.connectionId;
      await phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true);
      expectEverythingLeft(phone, before!);
    });

    for (final (moment, keySaved) in [
      ('before the key is saved', false),
      ('after the key is saved', true),
    ]) {
      test('an old key that is gone, and the app killed $moment: what stays is '
          'kept, once', () async {
        final (w, phone) = await leavingA();
        w.stripe.keys.remove(other);
        final before = phone.app.stripeConnection!.connectionId;
        final reached = Completer<void>();
        Future<void> killed([Object? _]) {
          if (!reached.isCompleted) reached.complete();
          return Completer<void>().future;
        }

        if (keySaved) {
          w.liveTips.before =
              (name) async => name == 'stripeLinksSync' ? await killed() : null;
        } else {
          phone.secure.beforeWrite = killed;
        }
        unawaited(phone.stripe
            .connect(key, draft: StripeDevice.draft, changeAccount: true));
        await reached.future;
        expect(await phone.key, keySaved ? key : other);
        expectEverythingLeft(phone, before!);

        w.liveTips.before = null;
        final again = await w.device(restarts: phone);
        expect(await again.stripe.check(), isTrue);
        expect(await again.key, key);
        expectEverythingLeft(again, before);
      });
    }

    test('killed before the key is saved: the band has the new link already, '
        'and the next start does the rest', () async {
      final (w, phone) = await leavingA();
      final reached = Completer<void>();
      phone.secure.beforeWrite = (_) {
        reached.complete();
        return Completer<void>().future;
      };
      unawaited(phone.stripe
          .connect(key, draft: StripeDevice.draft, changeAccount: true));
      await reached.future;
      final link =
          ((await w.bandData())['tipJar'] as Map)['paymentLinkId'] as String;
      expect(w.stripe.links[link]!['account'], 'B');

      final again = await w.device(restarts: phone);
      expect(await again.stripe.check(), isTrue);
      await expectMovedToB(w, again);
    });

    test('killed before it heard that the server took it: the same', () async {
      final (w, phone) = await leavingA();
      w.liveTips
        ..losesAnswerOf = 'stripeHookActivate'
        ..before = (name) async {
          if (name == 'stripeHookActivate') w.liveTips.unreachable = name;
        };
      await expectLater(
          phone.stripe
              .connect(key, draft: StripeDevice.draft, changeAccount: true),
          failsWith(StripeConnectFailure.server));
      expect(await phone.key, other);
      w.liveTips
        ..unreachable = null
        ..before = null;

      final again = await w.device(restarts: phone);
      expect(await again.stripe.check(), isTrue);
      await expectMovedToB(w, again);
    });

    test('a first connect that is resumed clears the simulated tips', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      final simulated = LiveSession(
        id: 'demo',
        startedAt: DateTime.utc(2026, 7, 3),
        endedAt: DateTime.utc(2026, 7, 3, 1),
        currency: 'eur',
        goalMinor: 10000,
        tips: [
          Tip(
            id: 'demo_1',
            amountMinor: 500,
            currency: 'eur',
            createdAt: DateTime.utc(2026, 7, 3),
            livemode: false,
          ),
        ],
      );
      await w
          .bandDoc()
          .collection('sessions')
          .doc('demo')
          .set(simulated.toJson());
      phone.secure.beforeWrite = (_) => throw Exception('keychain refuses');
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      phone.secure.beforeWrite = null;
      expect((await w.bandDoc().collection('sessions').get()).docs,
          hasLength(1));
      await phone.stripe.check();
      await pumpEventQueue();
      expect((await w.bandDoc().collection('sessions').get()).docs, isEmpty);
    });

    test('the keychain refuses after the server took the connection: nothing '
        'is dropped, and trying again finishes it', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      phone.secure.beforeWrite = (_) => throw Exception('keychain refuses');
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      expect(w.stripe.links.values.single['active'], isTrue);
      expect(w.stripe.endpoints, hasLength(1));
      expect(await phone.secure.readPendingKey(StripeWorld.band), key);
      expect((await w.bandData())['tipJar'], isNotNull);

      phone.secure.beforeWrite = null;
      final result = await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(result.newTipLink, isTrue);
      expect(await phone.key, key);
      expect(await phone.secure.readPendingKey(StripeWorld.band), isNull);
      expect(w.stripe.links, hasLength(1));
      expect(w.stripe.endpoints, hasLength(1));
    });

    test('a sign-out in the middle: no key arrives after it', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      w.liveTips.before = (name) async {
        if (name == 'stripeHookActivate') {
          await phone.container.read(signOutProvider)();
        }
      };
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          throwsA(isA<StripeConnectException>()));
      expect(phone.secure.values, isEmpty);
    });

    test('a revoke that has only just cleared the keychain: no key arrives '
        'after it', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      // Between the wipe and the end of the session.
      phone.secure.beforeWrite = (_) async {
        unawaited(phone.secure.wipeAccount(StripeWorld.band));
      };
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          throwsA(isA<StripeConnectException>()));
      expect(phone.secure.values, isEmpty);
    });

    test('a refusal after a lost answer: the webhook the server listens to '
        'stays', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      var calls = 0;
      w.liveTips
        ..losesAnswerOf = 'stripeHookActivate'
        ..before = (name) async {
          if (name == 'stripeHookActivate' && ++calls == 2) {
            throw hookRefusal('reservation-gone');
          }
        };
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      expect(w.stripe.endpoints.keys.single,
          phone.app.stripeConnection!.endpointId);
      expect([for (final r in w.stripe.writes) if (r.method == 'DELETE') r],
          isEmpty);
      expect(await phone.key, key);
    });

    test('a refusal that is one: the webhook goes and nothing is saved',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand(link: w.stripe.addLink());
      final phone = await w.device();
      w.liveTips.before = (name) async {
        if (name == 'stripeHookActivate') throw hookRefusal('replaced');
      };
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.elsewhere));
      expect(w.stripe.endpoints, isEmpty);
      expect(phone.secure.values, isEmpty);
    });
  });

  group('repairing', () {
    Future<(StripeWorld, StripeDevice)> connected() async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await pumpEventQueue();
      return (w, phone);
    }

    test('a good webhook is left alone', () async {
      final (w, phone) = await connected();
      final before = w.stripe.endpoints.keys.single;
      w.stripe.requests.clear();
      expect(await phone.stripe.check(), isTrue);
      await pumpEventQueue();
      expect(w.stripe.endpoints.keys.single, before);
      expect(w.stripe.writes, isEmpty);
    });

    test('13: a webhook deleted in the dashboard comes back', () async {
      final (w, phone) = await connected();
      final before = w.stripe.endpoints.keys.single;
      w.stripe.endpoints.clear();
      await phone.stripe.check();
      await pumpEventQueue();
      final now = w.stripe.endpoints.keys.single;
      expect(now, isNot(before));
      expect(phone.app.stripeConnection?.endpointId, now);
    });

    test('13: the payment it missed is handed over', () async {
      final (w, phone) = await connected();
      w.stripe.endpoints.clear();
      w.stripe.sessions.add({
        'account': 'A',
        'id': 'cs_missed',
        'payment_status': 'paid',
        'payment_link': {'id': phone.app.tipJar!.paymentLinkId},
        'amount_total': 500,
        'currency': 'eur',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'livemode': false,
      });
      await phone.stripe.check();
      await pumpEventQueue();
      expect([
        for (final args in w.liveTips.argsOf('stripeCatchUp'))
          for (final tip in args['tips'] as List) (tip as Map)['id'],
      ], ['cs_missed']);
    });

    test('18: a disabled webhook is replaced and the dead one deleted',
        () async {
      final (w, phone) = await connected();
      final before = w.stripe.endpoints.keys.single;
      w.stripe.endpoints[before]!['status'] = 'disabled';
      await phone.stripe.check();
      await pumpEventQueue();
      expect(w.stripe.endpoints.keys.single, isNot(before));
    });

    test('14: a device whose key no longer fits touches nothing at Stripe, '
        'keeps the key and stops using it', () async {
      final (w, tablet) = await connected();
      final phone = await w.device(id: 'phone2');
      w.stripe.allow(other, account: 'B');
      // The phone disconnects and connects the band to another account.
      await phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      await phone.stripe.connect(other, draft: StripeDevice.draft);
      await pumpEventQueue();
      w.stripe.requests.clear();

      await tablet.stripe.check();
      await pumpEventQueue();

      expect(w.stripe.writes, isEmpty);
      expect(tablet.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      expect(tablet.app.canChangeStripe, isFalse);
      expect(tablet.container.read(stripeRequestsFactoryProvider)(), isNull);
      expect(await tablet.key, key);
    });

    test('14: a device that hears of the new connection before the new tip '
        'link does not repair it with the old key', () async {
      final (w, _) = await connected();
      w.repairDelay = const Duration(milliseconds: 50);
      final tablet = await w.device(id: 'tablet2');
      await tablet.secure.writeDeviceKey(StripeWorld.band, key);
      final phone = await w.device(id: 'phone2');
      w.stripe.allow(other, account: 'B');
      final oldJar = (await w.bandData())['tipJar'];
      await phone.stripe.disconnect(StripeWorld.band);
      await phone.stripe.connect(other, draft: StripeDevice.draft);
      await pumpEventQueue();
      final newJar = (await w.bandData())['tipJar'];
      final connection = (await w.bandData())['stripeConnection'];
      await w.bandDoc().update({'tipJar': oldJar});
      await pumpEventQueue();

      final check = tablet.stripe.check();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await w.bandDoc().update({'tipJar': newJar});
      await check;
      await pumpEventQueue();
      expect(((await w.bandData())['stripeConnection'] as Map)['connectionId'],
          (connection as Map)['connectionId']);
      expect(tablet.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
    });

    test('14: an unreachable Stripe changes nothing, and a revoked key stays '
        'but is known', () async {
      final (w, phone) = await connected();
      w.stripe.offline = true;
      expect(await phone.stripe.check(), isFalse);
      expect(phone.app.canChangeStripe, isTrue);

      w.stripe.offline = false;
      w.stripe.keys.remove(key);
      expect(await phone.stripe.check(), isTrue);
      final asked = w.stripe.requests.length;
      expect(await phone.stripe.check(), isTrue);
      expect(w.stripe.requests, hasLength(asked));
      expect(phone.app.canChangeStripe, isFalse);
      expect(await phone.key, key);
      expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
    });

    test('15: a device with old data asks the server first, and a good webhook '
        'survives', () async {
      final (w, phone) = await connected();
      final tablet = await w.device(id: 'tablet');
      await tablet.secure.writeDeviceKey(StripeWorld.band, key);
      await tablet.container.read(appStateProvider.notifier).refreshStripe();
      // The phone replaces the webhook while the tablet cannot hear of it.
      final repo = tablet.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverDocOverride = (_) => throw Exception('offline');
      w.stripe.endpoints.clear();
      await phone.stripe.check();
      await pumpEventQueue();
      final good = w.stripe.endpoints.keys.single;

      expect(await tablet.stripe.check(), isFalse);
      expect(w.stripe.endpoints.keys.single, good);
      repo.serverDocOverride = null;
      expect(await tablet.stripe.check(), isTrue);
      await pumpEventQueue();
      expect(w.stripe.endpoints.keys.single, good);
    });

    test('a guest who became an artist with a sign-in: the key works on, the '
        'missing permission is reported', () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints'});
      await w.addBand(link: w.stripe.addLink());
      final phone = await w.device();
      await phone.secure.writeDeviceKey(StripeWorld.band, key);
      await phone.container.read(appStateProvider.notifier).refreshStripe();
      await phone.stripe.check();
      expect(phone.container.read(stripeKeyProvider),
          StripeCheckVerdict.needsPermission);
      expect(phone.app.canChangeStripe, isTrue);
      expect(w.stripe.writes, isEmpty);
      expect(w.liveTips.argsOf('stripeHookReserve'), isEmpty);
    });
  });

  group('leaving', () {
    test('33: disconnecting with the key leaves nothing at Stripe', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final left = await phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();

      expect(left, isNull);
      expect(w.stripe.endpoints, isEmpty);
      expect(w.stripe.links.values.single['active'], isFalse);
      expect(w.stripe.writes.last.method, 'DELETE',
          reason: 'the webhook goes last');
      expect(await phone.key, isNull);
      expect(phone.app.hasStripe, isFalse);
    });

    test('33: without the key it names the webhook and the links that stay',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final tablet = await w.device(id: 'tablet');
      final id = tablet.app.stripeConnection!.connectionId;

      final left = (await tablet.stripe.disconnect(StripeWorld.band))!.left;
      expect(left.webhook, 'https://tip.live.tips/stripe/webhook/$id');
      expect(left.links, isTrue);
      expect(left.bandName, 'Neon Foxes');
      expect(w.stripe.endpoints, hasLength(1));
    });

    test('33: when Stripe cannot be reached nothing happens', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      w.stripe.offline = true;
      await expectLater(phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
      expect(await phone.key, key);
      expect(phone.app.stripeMoved, isTrue);
    });

    test('28: a disconnect on one device leaves the key on the other until '
        'the artist removes it', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final tablet = await w.device(id: 'tablet');
      await tablet.secure.writeDeviceKey(StripeWorld.band, key);
      await tablet.container.read(appStateProvider.notifier).refreshStripe();

      await phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      expect(await tablet.key, key);
      expect(tablet.app.stripeKeyIdle, isTrue);
      expect(tablet.app.usableKey, isNull);
      expect(await tablet.stripe.check(), isTrue);
      expect(await tablet.key, key);

      await tablet.stripe.removeKey();
      expect(await tablet.key, isNull);
    });

    test('28: a disconnect is not undone by the other device, which hears of '
        'it before the tip link is gone', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final tablet = await w.device(id: 'tablet');
      await tablet.secure.writeDeviceKey(StripeWorld.band, key);
      await tablet.container.read(appStateProvider.notifier).refreshStripe();
      await tablet.stripe.check();
      await pumpEventQueue();
      w.liveTips.calls.clear();

      // What the server does; the phone clears the tip link in a second write.
      await w.db
          .doc('users/${StripeWorld.uid}/bands/${StripeWorld.band}')
          .update({'stripeConnection': FieldValue.delete()});
      await pumpEventQueue();
      expect(tablet.app.tipJar, isNotNull);
      expect(await tablet.stripe.check(), isTrue);
      expect(w.liveTips.argsOf('stripeHookReserve'), isEmpty);
    });

    test('28: a guest\'s key stays although the band has no connection',
        () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints'});
      await w.addBand();
      final phone = await w.device(guest: true);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.check();
      await pumpEventQueue();
      expect(await phone.key, key);
      expect(phone.app.stripeKeyIdle, isFalse);
      expect(phone.app.canChangeStripe, isTrue);
    });

    test('the device entry says which bands it has a key for, and only the '
        'end of the key', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      Future<Map<String, dynamic>> entry() async => (await w.db
              .doc('users/${StripeWorld.uid}/devices/phone')
              .get())
          .data()!;
      expect((await entry())['stripeKeyBands'], [StripeWorld.band]);
      expect((await entry())['stripeKeyHints'], {StripeWorld.band: 'abcd'});
      await phone.stripe.disconnect(StripeWorld.band);
      expect((await entry())['stripeKeyBands'], isEmpty);
    });
  });
}
