import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/stripe/stripe_get_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:live_tips/widgets/qr_card.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Disconnect Stripe" that stopped after the tip link was switched off, and
/// the app started again.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  final other = fakeKey('wxyz');

  bool linkWorks(StripeWorld w) =>
      w.stripe.links.values.first['active'] as bool;

  Future<bool> connectedAtServer(StripeWorld w) async {
    final band = await w.bandData();
    return band.containsKey('tipJar') || band.containsKey('stripeConnection');
  }

  /// The app starts: it looks at the key and at what is not finished.
  Future<StripeDevice> restart(StripeWorld w, StripeDevice device,
      {bool guest = false}) async {
    final again = await w.device(restarts: device, guest: guest);
    await Future.wait([
      again.stripe.check(),
      again.stripe.settleLeftovers(ask: true),
    ]);
    await pumpEventQueue();
    return again;
  }

  /// A band on Stripe whose disconnect is cut off. [at] is what does not get
  /// through any more after the tip link.
  Future<(StripeWorld, StripeDevice)> cutOff(
      {bool guest = false, String at = 'the server'}) async {
    final w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    final phone = await w.device(guest: guest);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await pumpEventQueue();
    at == 'the server'
        ? w.liveTips.unreachable = 'stripeDisconnect'
        : w.stripe.lost = 'DELETE';
    await expectLater(phone.stripe.disconnect(StripeWorld.band),
        throwsA(isA<StripeTipLinkOff>()));
    await pumpEventQueue();
    expect(linkWorks(w), isFalse);
    expect(await connectedAtServer(w), isTrue);
    expect(phone.app.tipLinkOff, isTrue);
    return (w, phone);
  }

  void online(StripeWorld w) {
    w.stripe
      ..lost = null
      ..offline = false;
    w.liveTips.unreachable = null;
  }

  Future<void> expectFinished(StripeWorld w, StripeDevice device) async {
    expect(device.app.hasStripe, isFalse);
    expect(device.app.tipLinkOff, isFalse);
    expect(await connectedAtServer(w), isFalse);
    expect(await device.key, isNull);
    expect(w.stripe.endpoints, isEmpty);
    expect(device.local.readStripeLeftovers(), isEmpty);
  }

  Future<void> expectConnected(StripeWorld w, StripeDevice device) async {
    expect(linkWorks(w), isTrue);
    expect(await connectedAtServer(w), isTrue);
    expect(device.app.hasStripe, isTrue);
    expect(device.app.tipLinkOff, isFalse);
    expect(device.app.activeQrUrl, isNotNull);
    expect(device.local.readStripeLeftovers(), isEmpty);
  }

  group('the app finishes by itself', () {
    for (final (who, guest, at) in [
      ('an account', false, 'Stripe'),
      ('an account', false, 'the server'),
      ('a guest', true, 'the server'),
    ]) {
      test('$who, cut off before $at', () async {
        final (w, phone) = await cutOff(guest: guest, at: at);
        // Still without a network: nothing changes, and it stays known.
        w.stripe.offline = true;
        final offline = await restart(w, phone, guest: guest);
        expect(offline.app.tipLinkOff, isTrue);
        expect(offline.app.activeQrUrl, isNull);

        online(w);
        await expectFinished(w, await restart(w, offline, guest: guest));
      });
    }

    test('an artist without an account is never half-way: nothing is asked',
        () async {
      final local = await seededStore(bandName: 'Neon Foxes');
      final secure = FakeSecureStore({'stripe_api_key_$kTestAccountId': key});
      ProviderContainer start(String? key) {
        final container = ProviderContainer(overrides: [
          localStoreProvider.overrideWithValue(local),
          secureStoreProvider.overrideWithValue(secure),
          initialApiKeyProvider.overrideWithValue(key),
          stripeHttpClientProvider.overrideWithValue(() => MockClient(
              (_) async => throw http.ClientException('offline'))),
        ]);
        addTearDown(container.dispose);
        return container;
      }

      await local.saveTipJar(kTestAccountId, StripeWorld().jar('plink_1'));
      final phone = start(key);
      expect(phone.read(appStateProvider).activeQrUrl, isNotNull);
      await phone.read(stripeKeyProvider.notifier).disconnect(kTestAccountId);
      expect(phone.read(appStateProvider).hasStripe, isFalse);
      expect(secure.values, isEmpty);
      final again = start(null).read(appStateProvider);
      expect(again.hasStripe, isFalse);
      expect(again.activeQrUrl, isNull);
    });

    test('a key the server still holds', () async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..liveTips.serverKey = other;
      final link = w.stripe.addLink();
      await w.addBand(link: link, connection: {
        ...StripeWorld.onServer('wxyz'),
        'connectedAtMs': 5,
      });
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeDisconnect';
      await expectLater(phone.stripe.disconnect(StripeWorld.band),
          throwsA(isA<StripeTipLinkOff>()));
      final offline = await restart(w, phone);
      expect(offline.app.tipLinkOff, isTrue);
      online(w);
      await expectFinished(w, await restart(w, offline));
    });

    test('the answer about the tip link was lost', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      // Stripe does it, and the app never hears.
      w.stripe.onRequest = (path) async {
        if (!path.startsWith('payment_links/')) return;
        w.stripe.links.values.single['active'] = false;
        w.stripe.offline = true;
        throw http.ClientException('connection closed');
      };
      await expectLater(
          phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
      w.stripe.onRequest = null;
      online(w);
      await expectFinished(w, await restart(w, phone));
    });

    test('also when it was cut off days ago', () async {
      final (w, phone) = await cutOff();
      final kept = phone.local.readStripeLeftovers().single.toJson();
      (kept['unconfirmed'] as Map)['atMs'] = DateTime.now()
          .subtract(const Duration(days: 9))
          .millisecondsSinceEpoch;
      await phone.local.keepStripeLeftovers(KeptLeftovers.fromJson(kept));
      final offline = await restart(w, phone);
      expect(offline.app.tipLinkOff, isTrue);
      online(w);
      await expectFinished(w, await restart(w, offline));
    });

    test('after the key came from another device', () async {
      final (w, phone) = await cutOff(at: 'Stripe');
      await phone.stripe.removeKey();
      online(w);
      final again = await restart(w, phone);
      expect(again.app.tipLinkOff, isTrue, reason: 'no key to finish with');
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
      await again.stripe.receive(StripeWorld.band, key, transfer: 't');
      await pumpEventQueue(times: 60);
      await expectFinished(w, again);
    });
  });

  for (final status in [500, 429]) {
    test('Stripe answers the retry with $status: one try, no loop', () async {
      final (w, phone) = await cutOff();
      online(w);
      w.stripe.refusesChanges = status;
      w.stripe.requests.clear();
      final again = await w.device(restarts: phone);
      await again.stripe.settleLeftovers(ask: true);
      await pumpEventQueue(times: 200);
      expect([for (final r in w.stripe.requests) r.method], ['GET', 'POST']);
      expect(again.app.tipLinkOff, isTrue);

      w.stripe.refusesChanges = null;
      await expectFinished(w, await restart(w, again));
    });
  }

  test('during a set nothing asks Stripe about it', () async {
    final (w, phone) = await cutOff();
    online(w);
    final again = await w.device(restarts: phone);
    await again.container
        .read(liveSessionProvider.notifier)
        .start(goalMinor: 1000);
    await pumpEventQueue();
    w.stripe.requests.clear();
    for (var i = 0; i < 3; i++) {
      await again.stripe.settleLeftovers(ask: true);
    }
    // Another connection on the same dead link is no reason to ask either.
    await w.bandDoc().update({'stripeConnection.connectionId': 'conn_new'});
    await pumpEventQueue();
    await again.stripe.settleLeftovers(ask: true);
    expect(w.stripe.requests.where((r) => r.path.startsWith('payment_links')),
        isEmpty);
    expect(again.app.tipLinkOff, isTrue);
    expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
  });

  group('nobody is disconnected against their will', () {
    for (final guest in [false, true]) {
      test('connecting again failed, ${guest ? 'a guest' : 'an account'}: only '
          'the artist finishes, and the printed QR code can work again',
          () async {
        final (w, phone) = await cutOff(guest: guest);
        final printed = phone.app.tipJar!.url;
        online(w);
        // The network goes before the link is on again.
        w.stripe.lost = 'POST';
        await expectLater(
            phone.stripe.connect(key, draft: StripeDevice.draft),
            throwsA(isA<StripeConnectException>()));
        expect(linkWorks(w), isFalse);
        online(w);
        await phone.stripe.settleLeftovers(ask: true);
        expect(phone.app.tipLinkOff, isTrue);
        expect(phone.app.hasStripe, isTrue);
        final again = await restart(w, phone, guest: guest);
        expect(again.app.tipLinkOff, isTrue);
        expect(again.app.hasStripe, isTrue);
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);

        await again.stripe.connect(key, draft: StripeDevice.draft);
        await pumpEventQueue();
        await expectConnected(w, again);
        expect(again.app.activeQrUrl, printed);
        expect(w.stripe.links, hasLength(1));
      });
    }

    test('connecting again failed, then "Finish disconnecting"', () async {
      final (w, phone) = await cutOff();
      online(w);
      w.stripe.lost = 'POST';
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          throwsA(isA<StripeConnectException>()));
      online(w);
      final again = await restart(w, phone);
      await again.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      await expectFinished(w, again);
    });

    test('"Connect" pressed while the app is finishing', () async {
      final (w, phone) = await cutOff(at: 'Stripe');
      online(w);
      Future<void>? connecting;
      w.stripe.onRequest = (path) async {
        if (!path.startsWith('webhook_endpoints/we_')) return;
        w.stripe.onRequest = null;
        connecting = phone.stripe.connect(key, draft: StripeDevice.draft);
        await pumpEventQueue();
      };
      await phone.stripe.settleLeftovers(ask: true);
      await connecting!;
      await pumpEventQueue();
      await expectConnected(w, phone);
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    test('a disconnect that did not reach Stripe at all', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      w.stripe.offline = true;
      await expectLater(phone.stripe.disconnect(StripeWorld.band),
          throwsA(isNot(isA<StripeTipLinkOff>())));
      online(w);
      await expectConnected(w, await restart(w, phone));
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    for (final guest in [false, true]) {
      test('connected again here, ${guest ? 'a guest' : 'an account'}: fans '
          'can pay again', () async {
        final (w, phone) = await cutOff(guest: guest);
        final offline = await restart(w, phone, guest: guest);
        online(w);
        await offline.stripe.connect(key, draft: StripeDevice.draft);
        await pumpEventQueue();
        await expectConnected(w, offline);
        await expectConnected(w, await restart(w, offline, guest: guest));
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
      });
    }

    test('connected again on another device', () async {
      final (w, phone) = await cutOff();
      online(w);
      final laptop = await w.device(id: 'laptop');
      await laptop.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      final now = (await w.bandData())['stripeConnection'];
      await expectConnected(w, await restart(w, phone));
      expect((await w.bandData())['stripeConnection'], now);
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    test('connected again on another device while this one finishes', () async {
      final (w, phone) = await cutOff(at: 'Stripe');
      online(w);
      // Right after the webhook is gone.
      w.stripe.onRequest = (path) async {
        if (!path.startsWith('webhook_endpoints/we_')) return;
        w.stripe.onRequest = null;
        await w.bandDoc().update({
          'stripeConnection': {
            'custody': 'device',
            'connectionId': 'conn_new',
            'endpointId': 'we_new',
            'livemode': false,
            'keyHint': 'rk_test_…abcd',
            'connectedAtMs': 9,
          },
        });
      };
      await restart(w, phone);
      expect(((await w.bandData())['stripeConnection'] as Map)['connectionId'],
          'conn_new');
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    test('another connection, but the link is still off: it is switched on',
        () async {
      final (w, phone) = await cutOff();
      online(w);
      await w.bandDoc().update({'stripeConnection.connectionId': 'conn_new'});
      await expectConnected(w, await restart(w, phone));
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    test('no device makes the webhook again meanwhile', () async {
      final (w, phone) = await cutOff();
      expect(w.stripe.endpoints, isEmpty);
      final laptop = await w.device(id: 'laptop');
      await laptop.secure.writeDeviceKey(StripeWorld.band, key);
      await laptop.stripe.check();
      expect(laptop.container.read(stripeKeyProvider),
          StripeCheckVerdict.nothing);
      final again = await restart(w, phone);
      expect(w.stripe.endpoints, isEmpty);
      expect(again.app.tipLinkOff, isTrue);
    });
  });

  group('another device connects the band again at the same moment', () {
    /// Connected on the phone, and a laptop that has the key, too.
    Future<(StripeWorld, StripeDevice, StripeDevice)> two() async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      return (w, phone, await w.device(id: 'laptop'));
    }

    Future<String?> connectionNow(StripeWorld w) async =>
        ((await w.bandData())['stripeConnection'] as Map?)?['connectionId']
            as String?;

    /// Right before the server gets the disconnect.
    void connectsBeforeTheCall(StripeWorld w, StripeDevice laptop) {
      w.liveTips.before = (name) async {
        if (name != 'stripeDisconnect') return;
        w.liveTips.before = null;
        await laptop.stripe.connect(key, draft: StripeDevice.draft);
      };
    }

    test('the new connection stays, and the phone changes nothing', () async {
      final (w, phone, laptop) = await two();
      final before = await connectionNow(w);
      connectsBeforeTheCall(w, laptop);

      await expectLater(
          phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
      await pumpEventQueue(times: 60);

      expect(w.liveTips.argsOf('stripeDisconnect'),
          [{'bandId': StripeWorld.band, 'connectionId': before}]);
      expect(await connectionNow(w), allOf(isNotNull, isNot(before)));
      expect(phone.app.stripeConnection?.connectionId, await connectionNow(w));
      expect(await phone.key, key);
      expect(w.stripe.endpoints, hasLength(1));
      // The laptop has switched the same link on again.
      await expectConnected(w, phone);
      await expectConnected(w, laptop);

      // The next one is about the new connection.
      await phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue();
      await expectFinished(w, phone);
    });

    /// Every link of the band, as fans meet it.
    List<bool> links(StripeWorld w) =>
        [for (final link in w.stripe.links.values) link['active'] as bool];

    final isRefused = throwsA(isNot(isA<StripeTipLinkOff>()));

    for (final during in [true, false]) {
      test('the phone switches the shared link off '
          '${during ? 'while the laptop connects' : 'just after'}: it is on '
          'again, and nobody reads a notice', () async {
        final (w, phone, laptop) = await two();
        final before = await connectionNow(w);
        if (during) {
          // The laptop's last call waits for the phone's disconnect.
          final here = Completer<void>();
          final go = Completer<void>();
          w.liveTips.before = (name) async {
            if (name == 'stripeHookActivate') {
              here.complete();
              await go.future;
            }
          };
          final connecting =
              laptop.stripe.connect(key, draft: StripeDevice.draft);
          await here.future;
          w.liveTips.before = (name) async {
            if (name != 'stripeDisconnect') return;
            expect(linkWorks(w), isFalse);
            go.complete();
            await connecting;
          };
        } else {
          w.stripe.onWrite = () async {
            w.stripe.onWrite = null;
            await laptop.stripe.connect(key, draft: StripeDevice.draft);
          };
        }

        await expectLater(
            phone.stripe.disconnect(StripeWorld.band), isRefused);
        await pumpEventQueue(times: 60);

        expect(await connectionNow(w), allOf(isNotNull, isNot(before)));
        expect(await phone.key, key);
        await expectConnected(w, phone);
        await expectConnected(w, laptop);
        expect(w.liveTips.argsOf('stripeDisconnect'), hasLength(1));
      });
    }

    /// The same with a song. [phone] is not connected again yet.
    Future<(StripeWorld, StripeDevice, StripeDevice)> withSong() async {
      final (w, phone, laptop) = await two();
      w.stripe.links['plink_song'] = {'account': 'A', 'active': true};
      await w.bandDoc().update({
        'bandSettings': {
          'songRequests': const SongRequestSettings(enabled: true, songs: [
            SongEntry(
              id: 'sng_1',
              title: 'Wonderwall',
              stripe: StripeSongLink(
                productId: 'prod_s',
                priceId: 'price_s',
                paymentLinkId: 'plink_song',
                url: 'https://buy.stripe.com/plink_song',
                priceMinor: 500,
                title: 'Wonderwall',
              ),
            ),
          ]).toJson(),
        },
      });
      await pumpEventQueue();
      return (w, phone, laptop);
    }

    /// The laptop connects after the phone has switched the tip link off, and
    /// before the song link.
    void connectsBetweenTheLinks(StripeWorld w, StripeDevice laptop) {
      w.stripe.onRequest = (path) async {
        if (path != 'payment_links/plink_song') return;
        w.stripe.onRequest = null;
        await laptop.stripe.connect(key, draft: StripeDevice.draft);
      };
    }

    test('between the tip link and a song: both are on', () async {
      final (w, phone, laptop) = await withSong();
      connectsBetweenTheLinks(w, laptop);
      await expectLater(phone.stripe.disconnect(StripeWorld.band), isRefused);
      await pumpEventQueue(times: 60);
      expect(links(w), [true, true]);
      await expectConnected(w, phone);
      await expectConnected(w, laptop);
    });

    for (final song in [false, true]) {
      test('switching ${song ? 'the song' : 'the tip link'} on fails: the next '
          'look tries again', () async {
        final (w, phone, laptop) = await withSong();
        connectsBetweenTheLinks(w, laptop);
        // Between the refusal and the undoing, the app is closed.
        w.liveTips.before = (name) async {
          if (name != 'stripeDisconnect') return;
          w.liveTips.before = null;
          if (!song) w.stripe.links.values.first['active'] = false;
          w.stripe.refusesChanges = 500;
        };
        await expectLater(phone.stripe.disconnect(StripeWorld.band),
            throwsA(isA<StripeTipLinkOff>()));
        await pumpEventQueue(times: 60);
        expect(links(w), [song, false]);
        expect(phone.app.tipLinkOff, isTrue);
        expect(phone.app.hasStripe, isTrue);

        w.stripe.refusesChanges = null;
        final again = await restart(w, phone);
        expect(links(w), [true, true]);
        await expectConnected(w, again);
        expect(w.liveTips.argsOf('stripeDisconnect'), hasLength(1));
      });
    }

    test('during a set it waits', () async {
      final (w, phone) = await cutOff();
      online(w);
      final again = await w.device(restarts: phone);
      await again.container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 1000);
      await w.bandDoc().update({'stripeConnection.connectionId': 'conn_new'});
      await pumpEventQueue();
      await again.stripe.settleLeftovers(ask: true);
      expect(linkWorks(w), isFalse);
      expect(again.app.tipLinkOff, isTrue);
    });

    for (final gone in ['nothing', 'the network', 'Stripe']) {
      test('disconnected for real while the phone switches links on, and '
          '$gone goes away: nothing stays on in silence', () async {
        final (w, phone, laptop) = await withSong();
        w.stripe.onWrite = () async {
          w.stripe.onWrite = null;
          await laptop.stripe.connect(key, draft: StripeDevice.draft);
        };
        var on = 0;
        w.liveTips.before = (name) async {
          if (name != 'stripeDisconnect') return;
          w.liveTips.before = null;
          w.stripe.onRequest = (path) async {
            if (!path.startsWith('payment_links/') ||
                w.stripe.requests.last.method != 'POST' ||
                ++on != 2) {
              return;
            }
            // The laptop is through with its own disconnect.
            w.stripe.onRequest = null;
            await w.bandDoc().update({
              'stripeConnection': FieldValue.delete(),
              'tipJar': FieldValue.delete(),
            });
            if (gone == 'nothing') return;
            w.stripe.onRequest = (path) async {
              w.stripe
                ..onRequest = null
                ..offline = true;
              throw http.ClientException('offline');
            };
            if (gone == 'Stripe') return;
            final repo = phone.container.read(accountDataRepositoryProvider)
                as FirestoreRepository;
            repo.serverGetOverride = (_) async => throw Exception('offline');
          };
        };
        await expectLater(
            phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
        await pumpEventQueue(times: 60);
        expect(on, 2);
        if (gone == 'Stripe') {
          // The server has said that the band is disconnected: "Clean up in
          // Stripe" names what this device could not switch off.
          final left = phone.local.readStripeLeftovers().single;
          expect(left.unconfirmed, isNull);
          expect((left.left.links, left.left.songs), (true, 1));
          return;
        }
        if (gone == 'the network') {
          expect(links(w), [true, true]);
          w.stripe.offline = false;
          await restart(w, phone);
        }
        expect(links(w), [false, false]);
        expect(phone.local.readStripeLeftovers(), isEmpty);
      });
    }

    test('the app finishes by itself, and switches the link off after the '
        'laptop has connected: it is on again', () async {
      final (w, phone) = await cutOff(at: 'Stripe');
      online(w);
      final laptop = await w.device(id: 'laptop');
      final before = await connectionNow(w);
      // Right before the phone switches the link off once more.
      w.stripe.onWrite = () async {
        w.stripe.onWrite = null;
        await laptop.stripe.connect(key, draft: StripeDevice.draft);
      };
      final again = await restart(w, phone);
      await pumpEventQueue(times: 60);
      expect(await connectionNow(w), allOf(isNotNull, isNot(before)));
      await expectConnected(w, again);
      await expectConnected(w, laptop);
    });

    for (final (what, works) in [
      ('is revoked', false),
      ('has expired', false),
      ('may not change links any more', true),
    ]) {
      test('with a new key, and the old one here $what: no notice stays',
          () async {
        final (w, phone) = await cutOff();
        online(w);
        w.stripe.allow(other);
        final laptop = await w.device(id: 'laptop');
        await laptop.stripe.connect(other, draft: StripeDevice.draft);
        await pumpEventQueue();
        expect(linkWorks(w), isTrue);
        switch (what) {
          case 'is revoked':
            w.stripe.keys.remove(key);
          case 'has expired':
            w.stripe.expired.add(key);
          default:
            w.stripe.allow(key, denied: {'payment_links:write'});
        }

        final again = await restart(w, phone);
        await pumpEventQueue(times: 60);
        await expectConnected(w, again);
        expect(again.app.stripeKeyTrouble,
            works ? isNull : StripeKeyTrouble.dead);
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
      });
    }

    test('nobody connects: a disconnect leaves every link off', () async {
      final (w, phone, _) = await withSong();
      await phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue(times: 60);
      expect(links(w), [false, false]);
      await expectFinished(w, phone);
    });

    test('while the app finishes by itself: one try, no loop', () async {
      final (w, phone) = await cutOff();
      online(w);
      final laptop = await w.device(id: 'laptop');
      final before = await connectionNow(w);
      connectsBeforeTheCall(w, laptop);

      final again = await restart(w, phone);
      await pumpEventQueue(times: 200);
      expect(w.liveTips.argsOf('stripeDisconnect'), hasLength(1));
      expect(await connectionNow(w), allOf(isNotNull, isNot(before)));

      await again.stripe.settleLeftovers(ask: true);
      final last = await restart(w, again);
      expect(w.liveTips.argsOf('stripeDisconnect'), hasLength(1));
      await expectConnected(w, last);
    });

    test('a key the server still holds has no id to name', () async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..liveTips.serverKey = other;
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('wxyz'));
      final phone = await w.device();
      await phone.stripe.disconnect(StripeWorld.band);
      expect(w.liveTips.argsOf('stripeDisconnect'),
          [{'bandId': StripeWorld.band}]);
    });

    test('a guest names the connection the new key takes the place of',
        () async {
      final (w, _, _) = await two();
      final before = await connectionNow(w);
      final guest = await w.device(id: 'guest', guest: true);
      await guest.stripe.connect(key, draft: StripeDevice.draft);
      expect(w.liveTips.argsOf('stripeDisconnect'),
          [{'bandId': StripeWorld.band, 'connectionId': before}]);
    });
  });

  group('an artist who goes for a key', () {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 60));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    /// The app, with a button that opens [page] over it.
    Future<void> open(WidgetTester tester, StripeDevice device,
        void Function(BuildContext, WidgetRef) page) async {
      tester.view.physicalSize = const Size(600, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(launcher, (_) async => true);
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(launcher, null));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: StripeLeftoversHost(
            child: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                    onPressed: () => page(context, ref),
                    child: const Text('open')),
              ),
            ),
          ),
        ),
      ));
      await settle(tester);
      await tester.tap(find.text('open'));
      await settle(tester);
    }

    void steps(BuildContext context, WidgetRef _) =>
        unawaited(openStripeSteps(context));

    /// To Stripe's page and back.
    Future<void> awayAndBack(WidgetTester tester, StripeWorld w) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      online(w);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
    }

    Future<(StripeWorld, StripeDevice)> cutOffOnServer() async {
      final w = StripeWorld()
        ..stripe.allow(other)
        ..stripe.allow(key)
        ..liveTips.serverKey = other;
      await w.addBand(link: w.stripe.addLink(), connection: {
        ...StripeWorld.onServer('wxyz'),
        'connectedAtMs': 5,
      });
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeDisconnect';
      await expectLater(phone.stripe.disconnect(StripeWorld.band),
          throwsA(isA<StripeTipLinkOff>()));
      return (w, phone);
    }

    for (final (who, guest, onServer) in [
      ('an account', false, false),
      ('a guest', true, false),
      ('a key the server still holds', false, true),
    ]) {
      testWidgets('$who: back from Stripe with a network, "Connect" brings the '
          'printed QR code back', (tester) async {
        late StripeWorld w;
        late StripeDevice phone;
        await tester.runAsync(() async {
          final (world, before) =
              await (onServer ? cutOffOnServer() : cutOff(guest: guest));
          w = world..stripe.offline = true;
          phone = await restart(w, before, guest: guest);
        });
        final printed = phone.app.tipJar!.url;
        await open(tester, phone, steps);
        await tester.tap(find.text('Open Stripe'));
        await awayAndBack(tester, w);
        expect(phone.app.hasStripe, isTrue);

        // The system closed the app meanwhile, and no such page is open.
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() async {
          phone = await restart(w, phone, guest: guest);
          expect(phone.app.hasStripe, isTrue);
        });
        expect(phone.app.tipLinkOff, isTrue);
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);

        await open(tester, phone, steps);
        await tester.tap(find.text('I have copied the key'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), key);
        await tester.tap(find.byType(LtPrimaryButton));
        await settle(tester);
        await tester.runAsync(() => expectConnected(w, phone));
        expect(phone.app.activeQrUrl, printed);
        expect(w.stripe.links, hasLength(1));
        // The last step waits for Stripe's first report. The fake Firestore does
        // not always tell of a change made between two frames, one more write
        // does.
        await tester.runAsync(() => w.bandDoc().update({'seen': true}));
        await settle(tester);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('only a look at the page: nothing is finished while it is '
        'open, and later the app goes on', (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (world, before) = await cutOff();
        w = world..stripe.offline = true;
        phone = await restart(w, before);
      });
      await open(tester, phone, steps);
      await awayAndBack(tester, w);
      expect(phone.app.hasStripe, isTrue);
      await tester.tap(find.text('I have copied the key'));
      await settle(tester);
      await awayAndBack(tester, w);
      expect(phone.app.hasStripe, isTrue);
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);

      await tester.tap(find.byType(BackButton));
      await settle(tester);
      await awayAndBack(tester, w);
      await tester.runAsync(() => expectFinished(w, phone));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the page opens while the app is finishing', (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (world, before) = await cutOff(at: 'Stripe');
        w = world..stripe.offline = true;
        phone = await restart(w, before);
        online(w);
        w.stripe.onRequest = (path) async {
          if (!path.startsWith('webhook_endpoints/we_')) return;
          w.stripe.onRequest = null;
          phone.stripe.keyPageOpened();
        };
        await phone.stripe.settleLeftovers(ask: true);
      });
      expect(phone.app.hasStripe, isTrue);
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    testWidgets('"Create a new key in Stripe" counts too', (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (world, before) = await cutOff();
        w = world..stripe.offline = true;
        phone = await restart(w, before);
      });
      await open(tester, phone,
          (context, _) => unawaited(openStripeSteps(context, paste: true)));
      await tester.tap(find.text('Create a new key in Stripe'));
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
      online(w);
      await tester.runAsync(() => restart(w, phone));
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });

    for (final toDisconnect in [false, true]) {
      testWidgets(
          'the key from another device, '
          '${toDisconnect ? 'to disconnect: the app finishes' : 'to connect: the app does not finish'}',
          (tester) async {
        late StripeWorld w;
        late StripeDevice phone;
        await tester.runAsync(() async {
          final (world, before) = await cutOff(at: 'Stripe');
          await before.stripe.removeKey();
          w = world;
          online(w);
          phone = await restart(w, before);
        });
        await open(
            tester,
            phone,
            (context, ref) => unawaited(
                openGetStripeKey(context, ref, toDisconnect: toDisconnect)));
        await tester.runAsync(() async {
          await phone.stripe.receive(StripeWorld.band, key, transfer: 't');
          await pumpEventQueue(times: 60);
        });
        await tester.pumpWidget(const SizedBox());
        expect(phone.app.hasStripe, !toDisconnect);
        expect(w.liveTips.argsOf('stripeDisconnect'),
            toDisconnect ? isNotEmpty : isEmpty);
      });
    }

    test('during a retry that Stripe refuses: it stays known', () async {
      final (w, phone) = await cutOff();
      online(w);
      w.stripe.refusesChanges = 429;
      final again = await w.device(restarts: phone);
      var asked = 0;
      w.stripe.onRequest = (path) async {
        // The second request is the change that is refused.
        if (++asked == 2) await again.stripe.goesForKey();
      };
      await again.stripe.settleLeftovers(ask: true);
      await pumpEventQueue(times: 60);
      expect(asked, 2);
      w.stripe
        ..onRequest = null
        ..refusesChanges = null;
      expect((await restart(w, again)).app.hasStripe, isTrue);
      expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
    });
  });

  group('Home', () {
    final card = find.text('Stripe is not fully disconnected');
    final finish = find.text('Finish disconnecting');
    final goLive = find.text('Go live');

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => pumpEventQueue(times: 40));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> show(WidgetTester tester, StripeDevice device,
        {Size size = const Size(390, 1400)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: const StripeLeftoversHost(
              child: Scaffold(body: SafeArea(child: HomeScreen()))),
        ),
      ));
      await settle(tester);
    }

    testWidgets('says so instead of the QR code and "Go live", until it is '
        'done', (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (world, before) = await cutOff();
        w = world;
        phone = await restart(w, before);
      });
      await show(tester, phone);
      expect(card, findsOneWidget);
      expect(goLive, findsNothing);
      expect(find.byType(QrBlock), findsNothing);

      // Still no network.
      await tester.tap(finish);
      await settle(tester);
      expect(find.textContaining('already switched off. Check the network, '
          'then try again'), findsOneWidget);
      expect(card, findsOneWidget);

      online(w);
      await tester.tap(finish);
      await settle(tester);
      expect(card, findsNothing);
      expect(find.text('Stripe disconnected'), findsOneWidget);
      await tester.runAsync(() => expectFinished(w, phone));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"Connect Stripe" on the card leads to the steps',
        (tester) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (w, before) = await cutOff();
        phone = await restart(w, before);
      });
      await show(tester, phone);
      await tester.tap(find.text('Connect Stripe'));
      await settle(tester);
      expect(find.byType(StripeStepsScreen), findsOneWidget);
      await tester.tap(find.text('I have copied the key'));
      await settle(tester);
      expect(find.text('Paste the new key'), findsOneWidget);
      await tester.tap(find.text('Questions about the key?'));
      await settle(tester);
      expect(find.text('About the key'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('with a key that Stripe refuses: the question what to do',
        (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (world, before) = await cutOff(at: 'Stripe');
        w = world;
        online(w);
        w.stripe.keys.clear();
        phone = await restart(w, before);
      });
      await show(tester, phone);
      expect(card, findsOneWidget);
      expect(find.text('Connect Stripe again'), findsNothing);
      await tester.tap(finish);
      await settle(tester);
      expect(find.text('Disconnect Stripe without the key?'), findsOneWidget);
      // That link is off already.
      expect(find.textContaining('Fans with an old QR code can still pay'),
          findsNothing);
      await tester.tap(find.text('Disconnect anyway'));
      await settle(tester);
      expect(find.text("Stripe's reports to live.tips"), findsOneWidget);
      expect(find.text('Tips — Neon Foxes'), findsNothing);
      await tester.tap(find.text('Everything is done'));
      await settle(tester);
      expect(card, findsNothing);
      expect(await tester.runAsync(() => connectedAtServer(w)), isFalse);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });

    test('a guest with such a key: nothing else is at Stripe, so it is done',
        () async {
      final (w, phone) = await cutOff(guest: true);
      online(w);
      w.stripe.keys.clear();
      await expectFinished(w, await restart(w, phone, guest: true));
    });

    testWidgets('with a tip page: its code and "Go live" stay',
        (tester) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (w, before) = await cutOff();
        phone = await restart(w, before);
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        await repo.saveRelayJar(
            StripeWorld.band,
            const RelayJar(
                jarId: 'jar_1',
                tipUrl: 'https://tip.live.tips/t/jar_1',
                artistName: 'Neon Foxes',
                currency: 'eur',
                createdAtMs: 1));
        await pumpEventQueue();
      });
      expect(phone.app.activeQrUrl, 'https://tip.live.tips/t/jar_1');
      expect(phone.app.hasBothQrModes, isFalse);
      await show(tester, phone);
      expect(card, findsOneWidget);
      expect(goLive, findsOneWidget);
      expect(find.byType(QrBlock), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('on a wide screen', (tester) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final (w, before) = await cutOff();
        phone = await restart(w, before);
      });
      await show(tester, phone, size: const Size(1440, 1000));
      expect(card, findsOneWidget);
      expect(goLive, findsNothing);
      expect(find.byType(QrBlock), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    for (final size in const [Size(820, 1180), Size(1440, 1000)]) {
      testWidgets('"Recent tips" only with tips, ${size.width.round()} wide',
          (tester) async {
        for (final tips in [false, true]) {
          late StripeDevice tablet;
          await tester.runAsync(() async {
            final (w, before) = await cutOff();
            tablet = await restart(w, before);
          });
          if (tips) {
            await tester.runAsync(() => tablet.container
                .read(accountDataRepositoryProvider)
                .appendRelayHistory(StripeWorld.band, [
                    Tip(
                        id: 'tip_1',
                        amountMinor: 500,
                        currency: 'eur',
                        createdAt: DateTime(2026, 12, 1),
                        name: 'Maya'),
                  ]));
          }
          await show(tester, tablet, size: size);
          expect(card, findsOneWidget);
          expect(find.text('Recent tips'),
              tips ? findsOneWidget : findsNothing);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  });
}
