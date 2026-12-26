import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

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
                ['Webhook Endpoints'])),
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
            ['Webhook Endpoints'])),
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
          .updateBand(phone.app.band.copyWith(songRequests: songs));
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
      await phone.stripe.disconnect();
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
      await phone.stripe.disconnect();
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

    test('14: neither an unreachable Stripe nor a revoked key changes '
        'anything', () async {
      final (w, phone) = await connected();
      w.stripe.offline = true;
      expect(await phone.stripe.check(), isFalse);
      expect(phone.app.canChangeStripe, isTrue);

      w.stripe.offline = false;
      w.stripe.keys.remove(key);
      expect(await phone.stripe.check(), isFalse);
      expect(phone.app.canChangeStripe, isTrue);
      expect(await phone.key, key);
      expect(phone.app.stripeKeyTrouble, isNull);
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
      final left = await phone.stripe.disconnect();
      await pumpEventQueue();

      expect(left.isEmpty, isTrue);
      expect(w.stripe.endpoints, isEmpty);
      expect(w.stripe.links.values.single['active'], isFalse);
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

      final left = await tablet.stripe.disconnect();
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
      await expectLater(phone.stripe.disconnect(), throwsA(anything));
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

      await phone.stripe.disconnect();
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
      await phone.stripe.disconnect();
      expect((await entry())['stripeKeyBands'], isEmpty);
    });
  });
}
