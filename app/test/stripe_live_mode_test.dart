import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/stripe_onboarding.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/data/stripe/stripe_custody.dart';
import 'package:live_tips/data/stripe/stripe_hook_api.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/stripe_connection.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/onboarding/key_guide_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_connected_view.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/stripe/stripe_widgets.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/main.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:live_tips/widgets/test_mode_banner.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Nobody tests with a real live key, so every place where live and test mode
/// differ is held here, with invented keys and a Stripe that is not one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final live = fakeKey('abcd', live: true);
  final test_ = fakeKey('abcd');
  String keyOf(bool isLive) => isLive ? live : test_;

  Matcher refusedFor({required bool needsLive}) =>
      throwsA(isA<StripeConnectException>()
          .having((e) => e.failure, 'failure', StripeConnectFailure.mode)
          .having((e) => e.needsLive, 'needsLive', needsLive));

  Map<String, dynamic> paid(String id, String link, {bool? livemode}) => {
        'account': 'A',
        'id': id,
        'payment_status': 'paid',
        'payment_link': {
          'id': link,
          'metadata': {'managed_by': 'live.tips'},
        },
        'payment_intent': 'pi_$id',
        'amount_total': 500,
        'currency': 'eur',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'livemode': ?livemode,
      };

  Tip tip(String id, {required bool livemode}) => Tip(
        id: id,
        amountMinor: 500,
        currency: 'eur',
        createdAt: DateTime.utc(2026, 7, 3),
        livemode: livemode,
      );

  LiveSession set_(String id, List<Tip> tips) => LiveSession(
        id: id,
        startedAt: DateTime.utc(2026, 7, 3),
        endedAt: DateTime.utc(2026, 7, 3, 1),
        currency: 'eur',
        goalMinor: 10000,
        tips: tips,
      );

  const relayJar = RelayJar(
    jarId: 'jar_1',
    tipUrl: 'https://tip.live.tips/t/jar_1',
    artistName: 'Neon Foxes',
    currency: 'eur',
    createdAtMs: 1,
  );

  /// The mode has to come out right on both sides, so whatever is not about
  /// one side runs for both.
  for (final isLive in [true, false]) {
    final mode = isLive ? 'live' : 'test';

    group('$mode mode, start to end:', () {
      Future<(StripeWorld, StripeDevice, String)> moved() async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        final link = w.stripe.addLink();
        await w.addBand(
            link: link,
            livemode: isLive,
            connection: StripeWorld.onServer('wxyz', live: isLive));
        final phone = await w.device();
        expect(phone.app.isTestMode, !isLive, reason: 'before the move');
        final result = await phone.stripe
            .connect(keyOf(isLive), draft: StripeDevice.draft);
        expect(result.newTipLink, isFalse);
        expect(result.oldKeyLive, isLive);
        return (w, phone, link);
      }

      test('a move', () async {
        final (w, phone, link) = await moved();

        final sent = w.liveTips.argsOf('stripeHookActivate').single;
        expect(sent['livemode'], isLive);
        expect(sent['keyHint'], 'rk_${mode}_…abcd');
        expect(phone.app.isTestMode, !isLive);
        expect(phone.app.stripeKeyTrouble, isNull);

        expect(await phone.stripe.testConnection(), isTrue);
        await pumpEventQueue();
        final data = await w.bandData();
        expect((data['stripeConnection'] as Map)['livemode'], isLive);
        expect((data['tipJar'] as Map)['livemode'], isLive);
        expect(phone.app.tipJar!.paymentLinkId, link);
        expect(phone.app.isTestMode, !isLive);
        expect(phone.app.maskedStripeKey, 'rk_${mode}_…abcd');
        expect(w.everythingOnTheServer, isNot(contains(keyOf(isLive))));

        // A second device of the account has no key and shows the same mode.
        final tablet = await w.device(id: 'tablet');
        expect(tablet.app.apiKey, isNull);
        expect(tablet.app.isTestMode, !isLive);
      });

      test('a repair', () async {
        final (w, phone, _) = await moved();
        final before = w.stripe.endpoints.keys.single;
        w.stripe.endpoints.clear();
        expect(await phone.stripe.check(), isTrue);
        await pumpEventQueue();

        expect(w.stripe.endpoints.keys.single, isNot(before));
        final sent = w.liveTips.argsOf('stripeHookActivate').last;
        expect(sent['livemode'], isLive);
        expect(sent['keyHint'], 'rk_${mode}_…abcd');
        expect(phone.app.stripeConnection!.livemode, isLive);
        expect(phone.app.isTestMode, !isLive);
      });

      test('a tip, polled during a set and handed to the server', () async {
        final (w, phone, link) = await moved();
        final source = StripeTipSource(
            phone.container.read(stripeRequestsFactoryProvider)()!,
            paymentLinkId: link);
        addTearDown(source.dispose);
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        w.stripe.events.add({
          'account': 'A',
          'id': 'evt_1',
          'type': 'checkout.session.completed',
          'created': now,
          'data': {
            'object': {...paid('cs_1', link, livemode: isLive), 'payment_link': link},
          },
        });
        await source.prime(DateTime.now(), backfill: true);
        final polled = await source.pollNew();
        expect(polled.single.livemode, isLive);
        expect(polled.single.stripeDashboardUrl,
            'https://dashboard.stripe.com/${isLive ? '' : 'test/'}payments/pi_cs_1');

        w.stripe.sessions.add(paid('cs_2', link, livemode: isLive));
        w.stripe.endpoints.clear();
        w.liveTips.calls.clear();
        await phone.stripe.check();
        await pumpEventQueue();
        final handed = [
          for (final args in w.liveTips.argsOf('stripeCatchUp'))
            for (final t in args['tips'] as List) t as Map,
        ];
        expect({for (final t in handed) t['id']}, {'cs_1', 'cs_2'});
        expect(handed.every((t) => t['livemode'] == isLive), isTrue);
      });

      test('a new band gets a tip link of its key\'s mode', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand();
        final phone = await w.device();
        final result = await phone.stripe
            .connect(keyOf(isLive), draft: StripeDevice.draft);
        expect(result.jar.livemode, isLive);
        expect(result.oldKeyLive, isNull);
        expect(phone.app.isTestMode, !isLive);
      });

      test('a guest without a webhook', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(
            link: w.stripe.addLink(),
            livemode: isLive,
            connection: StripeWorld.onServer('wxyz', live: isLive));
        final phone = await w.device(guest: true);
        await phone.stripe.connect(keyOf(isLive), draft: StripeDevice.draft);
        await pumpEventQueue();
        expect(phone.app.stripeConnection, isNull);
        expect(phone.app.isTestMode, !isLive);
      });

      test('a half-made tip link of the other mode is not used', () async {
        final w = StripeWorld()
          ..stripe.allow(live)
          ..stripe.allow(test_);
        await w.addBand();
        final phone = await w.device();
        w.liveTips.unreachable = 'stripeHookActivate';
        await expectLater(
            phone.stripe.connect(keyOf(!isLive), draft: StripeDevice.draft),
            throwsA(isA<StripeConnectException>()));
        final half = phone.local
            .readStripeDeviceState(StripeWorld.band)
            .pendingJar!;
        expect(half.livemode, !isLive);
        w.liveTips.unreachable = null;
        final result = await phone.stripe
            .connect(keyOf(isLive), draft: StripeDevice.draft);
        expect(result.jar.livemode, isLive);
        expect(result.jar.paymentLinkId, isNot(half.paymentLinkId));
      });

      test('before the move the server is asked in the band\'s mode', () async {
        final w = StripeWorld();
        await w.addBand(
            link: w.stripe.addLink(),
            livemode: isLive,
            connection: StripeWorld.onServer('wxyz', live: isLive));
        final phone = await w.device();
        final requests = phone.container.read(stripeRequestsFactoryProvider)();
        expect((requests! as ProxyStripeRequests).livemode, isLive);
      });

      test('what stays after disconnecting before the move is in that mode',
          () async {
        final w = StripeWorld();
        await w.addBand(
            link: w.stripe.addLink(),
            livemode: isLive,
            connection: StripeWorld.onServer('wxyz', live: isLive));
        final phone = await w.device();
        w.liveTips.stranded = ['we_1'];
        final left = (await phone.stripe.disconnect(StripeWorld.band))!.left;
        expect(left.webhook, 'we_1');
        expect(left.livemode, isLive);
      });

      for (final toLive in [true, false]) {
        test('what stays after a change to an account in '
            '${toLive ? 'live' : 'test'} mode is in the mode of the old one',
            () async {
          final (w, phone, _) = await moved();
          final next = fakeKey('next', live: toLive);
          w.stripe
            ..keys.clear()
            ..allow(next, account: 'B');
          await phone.stripe
              .connect(next, draft: StripeDevice.draft, changeAccount: true);
          final left = phone.local.readStripeLeftovers().single.left;
          expect(left.links, isTrue);
          expect(left.livemode, isLive);
          expect(phone.app.isTestMode, !toLive);
        });
      }

      test('a key of the other mode is not used to clean up', () async {
        final (w, phone, link) = await moved();
        await phone.secure.writeDeviceKey(StripeWorld.band, keyOf(!isLive));
        w.stripe.allow(keyOf(!isLive));
        final cleanUp = await phone.stripe.cleanUpFor(StripeWorld.band);
        expect(cleanUp.possible, isFalse);
        expect(cleanUp.linkIds, [link]);
        expect(cleanUp.all.livemode, isLive);
      });

      test('disconnecting with a key that may not clean up names it, too',
          () async {
        final (w, phone, link) = await moved();
        final address = w.stripe.endpoints.values.single['url'];
        w.stripe.allow(keyOf(isLive),
            denied: {'webhook_endpoints:write', 'payment_links:write'});
        final left = (await phone.stripe.disconnect(StripeWorld.band))!.left;
        expect(w.stripe.links[link]!['active'], isTrue);
        expect(left.webhook, address);
        expect(left.links, isTrue);
        expect(left.livemode, isLive);
      });

      test('disconnecting without the key names the mode to look in',
          () async {
        final (w, _, _) = await moved();
        final tablet = await w.device(id: 'tablet');
        expect((await tablet.stripe.disconnect(StripeWorld.band))!.left.livemode, isLive);
      });
    });

    group('a $mode key and a link of the other mode:', () {
      test('the move is refused before Stripe is asked anything', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(
            link: w.stripe.addLink(),
            livemode: !isLive,
            connection: StripeWorld.onServer('wxyz', live: !isLive));
        final phone = await w.device();
        await expectLater(
            phone.stripe.connect(keyOf(isLive), draft: StripeDevice.draft),
            refusedFor(needsLive: !isLive));
        expect(w.stripe.requests, isEmpty);
        expect(w.liveTips.calls, isEmpty);
        expect(await phone.key, isNull);
        expect(phone.app.isTestMode, isLive);
      });

      test('the repair touches nothing, and the key is not used', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(link: w.stripe.addLink(), livemode: !isLive, connection: {
          ...StripeWorld.onServer('wxyz', live: !isLive),
          'custody': 'device',
          'connectionId': 'conn_x',
          'endpointId': 'we_gone',
        });
        final phone = await w.device();
        await phone.secure.writeDeviceKey(StripeWorld.band, keyOf(isLive));
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        expect(await phone.stripe.check(), isTrue);
        await pumpEventQueue();
        expect(phone.container.read(stripeKeyProvider), StripeCheckVerdict.unfit);
        expect(w.stripe.requests, isEmpty);
        expect(w.liveTips.calls, isEmpty);
        expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
        expect(phone.app.usableKey, isNull);
        expect(phone.app.isTestMode, isLive,
            reason: 'the band has a mode, not the key');
        expect((await phone.stripe.cleanUpFor(StripeWorld.band)).possible,
            isFalse);
      });

      test('at the start the key is not used, before anything is checked',
          () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(link: w.stripe.addLink(), livemode: !isLive, connection: {
          ...StripeWorld.onServer('wxyz', live: !isLive),
          'custody': 'device',
          'connectionId': 'conn_x',
          'endpointId': 'we_x',
        });
        final phone = await w.device();
        await phone.secure.writeDeviceKey(StripeWorld.band, keyOf(isLive));
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        expect(phone.app.apiKey, keyOf(isLive));
        expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
        expect(phone.app.usableKey, isNull);
        expect(w.stripe.requests, isEmpty);
      });

      test('an interrupted move with it is given up', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(link: w.stripe.addLink(), livemode: !isLive);
        final phone = await w.device();
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        await repo.writePendingKey(StripeWorld.band, keyOf(isLive));
        await phone.stripe.check();
        expect(await repo.readPendingKey(StripeWorld.band), isNull);
        expect(await phone.key, isNull);
        expect(w.stripe.requests, isEmpty);
      });

      test('changing on purpose makes a link of the new mode', () async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        await w.addBand(
            link: w.stripe.addLink(),
            livemode: !isLive,
            connection: StripeWorld.onServer('wxyz', live: !isLive));
        final phone = await w.device();
        final result = await phone.stripe.connect(keyOf(isLive),
            draft: StripeDevice.draft, changeAccount: true);
        expect(result.jar.livemode, isLive);
        expect(result.oldKeyLive, !isLive);
        expect(phone.app.isTestMode, !isLive);
      });
    });
  }

  test('a band of the other mode does not count as the same Stripe account',
      () async {
    final w = StripeWorld()..stripe.allow(live);
    await w.addBand(link: w.stripe.addLink(), livemode: true);
    await w.addBand(id: 'acc_live', link: w.stripe.addLink(), livemode: true);
    await w.addBand(id: 'acc_test', link: w.stripe.addLink());
    final phone = await w.device();
    await phone.container.read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await phone.stripe.connect(live, draft: StripeDevice.draft);
    expect(w.liveTips.argsOf('stripeHookActivate').single['sharesAccountWith'],
        ['acc_live']);
  });

  group('a missing livemode', () {
    test('of a payment is the key\'s', () async {
      for (final isLive in [true, false]) {
        final stripe = FakeStripe()..allow(keyOf(isLive));
        stripe.sessions.add(paid('cs_1', 'plink_1'));
        stripe.events.add({
          'account': 'A',
          'id': 'evt_1',
          'type': 'checkout.session.completed',
          'created': 1,
          'data': {'object': paid('cs_1', 'plink_1')},
        });
        final requests = StripeRequests(
            StripeClient(keyOf(isLive), httpClient: stripe.client()));
        expect((await requests.listTips()).tips.single.livemode, isLive);
        expect(
            Tip.fromCheckoutSession(
                    (await requests.listTipEvents()).events.single.object)
                .livemode,
            isLive);
        expect(
            (await requests.listPayments('checkout/sessions', createdGte: 0))
                .items
                .single['livemode'],
            isLive);
      }
    });

    test('of a card on the reader is the key\'s', () async {
      for (final isLive in [true, false]) {
        final charge = {
          'account': 'A',
          'id': 'ch_1',
          'status': 'succeeded',
          'paid': true,
          'amount': 500,
          'currency': 'eur',
          'created': 1,
          'payment_method_details': {
            'type': 'card_present',
            'card_present': {'brand': 'visa'},
          },
        };
        final stripe = FakeStripe()..allow(keyOf(isLive));
        stripe.charges.add(charge);
        stripe.events.add({
          'account': 'A',
          'id': 'evt_1',
          'type': 'charge.succeeded',
          'created': 1,
          'data': {'object': charge},
        });
        final requests = StripeRequests(
            StripeClient(keyOf(isLive), httpClient: stripe.client()));
        final event = (await requests.listTipEvents()).events.single;
        expect(StripeTipReport.fromEvent(event)!.tip.livemode, isLive);
        final listed =
            (await requests.listPayments('charges', createdGte: 0)).items.single;
        expect(
            StripeTipReport.fromObject(listed, checkout: false)!.tip.livemode,
            isLive);
      }
    });

    test('of a new tip link is the key\'s, here and at the server', () async {
      for (final isLive in [true, false]) {
        final direct = StripeRequests(_NoMode(keyOf(isLive)));
        final proxied = ProxyStripeRequests(
          invoke: FakeCallables({
            'stripeProxy': (_) => {
                  'productId': 'prod_1',
                  'priceId': 'price_1',
                  'paymentLinkId': 'plink_1',
                  'url': 'https://buy.stripe.com/1',
                },
          }).call,
          bandId: 'acc_1',
          livemode: isLive,
        );
        for (final requests in [direct, proxied]) {
          final jar = await requests.createTipJar(
              currency: 'eur', displayName: 'A', thankYouMessage: 'B');
          expect(jar.livemode, isLive);
        }
      }
    });

    test('of a stored tip or tip link is live, never test', () {
      final jar = StripeWorld().jar('plink_1', livemode: true).toJson()
        ..remove('livemode');
      expect(TipJar.fromJson(jar).livemode, isTrue);
      final json = tip('cs_1', livemode: true).toJson()..remove('livemode');
      expect(Tip.fromJson(json).livemode, isTrue);
    });

    test('of a connection is what its key hint says', () {
      for (final isLive in [true, false]) {
        final json = StripeWorld.onServer('wxyz', live: isLive)
          ..remove('livemode');
        expect(StripeConnection.fromJson(json).livemode, isLive);
      }
    });

    test('survives saving: neither mode turns into the other', () {
      for (final isLive in [true, false]) {
        final jar = StripeWorld().jar('plink_1', livemode: isLive);
        expect(TipJar.fromJson(jar.toJson()).livemode, isLive);
        final t = tip('cs_1', livemode: isLive);
        expect(Tip.fromJson(t.toJson()).livemode, isLive);
        expect(t.copyWith(songId: 'x').livemode, isLive);
      }
    });
  });

  test('isTestMode without a connection: the tip link counts, then the key',
      () {
    final w = StripeWorld();
    AppState state(ArtistKind artist, {String? key, bool? jarLive}) => AppState(
          settings: const AppSettings(),
          artist: artist,
          apiKey: key,
          tipJar: jarLive == null ? null : w.jar('plink_1', livemode: jarLive),
        );
    for (final artist in [ArtistKind.signedIn, ArtistKind.guest]) {
      expect(state(artist).isTestMode, isFalse);
      expect(state(artist, jarLive: true).isTestMode, isFalse);
      expect(state(artist, jarLive: false).isTestMode, isTrue);
      expect(state(artist, key: test_, jarLive: true).isTestMode, isFalse);
      expect(state(artist, key: live, jarLive: false).isTestMode, isTrue);
    }
    expect(state(ArtistKind.noAccount, key: live).isTestMode, isFalse);
    expect(state(ArtistKind.noAccount, key: test_).isTestMode, isTrue);
    expect(state(ArtistKind.noAccount, key: ['sk', 'test', 'x'].join('_'))
        .isTestMode, isTrue);
  });

  group('deleting simulated history', () {
    test('at the start: for a live key and a tip page, not for a test key',
        () async {
      for (final (key, relay, stays) in [
        (live, false, false),
        (test_, false, true),
        (null, false, true),
        (null, true, false),
      ]) {
        final store = await seededStore();
        await store.appendSessionToHistory(
            kTestAccountId, set_('test', [tip('a', livemode: false)]));
        await store.appendSessionToHistory(kTestAccountId,
            set_('mixed', [tip('b', livemode: false), tip('c', livemode: true)]));
        if (relay) await store.saveRelayJar(kTestAccountId, relayJar);
        await purgeSimulatedAtStart(store, kTestAccountId, key);
        expect(store.readSessionHistory(kTestAccountId).map((s) => s.id),
            [if (stays) 'test', 'mixed']);
      }
    });

    test('a set keeps its real tip, listed or only stored beside it',
        () async {
      final w = StripeWorld();
      await w.addBand();
      final phone = await w.device();
      final sets = w.bandDoc().collection('sessions');
      Future<void> add(String id, List<Tip> listed,
          {List<Map<String, dynamic>> beside = const []}) async {
        await sets.doc(id).set(set_(id, listed).toJson());
        for (final t in beside) {
          await sets.doc(id).collection('tips').doc(t['id'] as String).set(t);
        }
      }

      final fake = tip('t', livemode: false);
      final real = tip('r', livemode: true).toJson();
      await add('test', [fake], beside: [fake.toJson()]);
      await add('listed', [fake, tip('r', livemode: true)]);
      await add('beside', [fake], beside: [fake.toJson(), real]);
      await add('unsaid', [fake], beside: [{...real}..remove('livemode')]);
      await phone.container
          .read(appStateProvider.notifier)
          .purgeSimulatedData(StripeWorld.band);
      expect({for (final d in (await sets.get()).docs) d.id},
          {'listed', 'beside', 'unsaid'});
      expect((await sets.doc('beside').collection('tips').get()).docs,
          hasLength(2));
      expect((await sets.doc('test').collection('tips').get()).docs, isEmpty);
    });

    test('a move and a repair in live mode delete no set at all', () async {
      final w = StripeWorld()..stripe.allow(live);
      await w.addBand(
          link: w.stripe.addLink(),
          livemode: true,
          connection: StripeWorld.onServer('wxyz', live: true));
      final sets = w.bandDoc().collection('sessions');
      await sets.doc('real').set(set_('real', [tip('r', livemode: true)]).toJson());
      await sets.doc('test').set(set_('test', [tip('t', livemode: false)]).toJson());
      final phone = await w.device();
      await phone.stripe.connect(live, draft: StripeDevice.draft);
      w.stripe.endpoints.clear();
      await phone.stripe.check();
      await pumpEventQueue();
      expect((await sets.get()).docs, hasLength(2));
    });
  });

  test('the links into the dashboard have test/ only in test mode', () {
    const base = 'https://dashboard.stripe.com';
    for (final (isLive, path) in [(true, ''), (false, 'test/')]) {
      expect(apiKeysDashboardUrl(livemode: isLive), '$base/${path}apikeys');
      expect(webhooksDashboardUrl(livemode: isLive), '$base/${path}webhooks');
      expect(paymentLinksDashboardUrl(livemode: isLive),
          '$base/${path}payment-links');
      expect(StripeWorld().jar('p', livemode: isLive).stripePaymentsUrl,
          '$base/${path}payments');
      expect(
          tip('cs_1', livemode: isLive)
              .copyWith(paymentIntentId: 'pi_1')
              .stripeDashboardUrl,
          '$base/${path}payments/pi_1');
    }
    // The prefilled form names no mode: it opens in the one the artist is in.
    for (final webhook in [true, false]) {
      expect(createKeyUrl(webhook: webhook), startsWith('$base/apikeys/create?'));
    }
  });

  group('on screen:', () {
    Future<BuildContext> open(WidgetTester tester, Widget child,
        {StripeDevice? device, ProviderContainer? container}) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      // The test font is twice as wide as the app's.
      tester.platformDispatcher.textScaleFactorTestValue = 0.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      late BuildContext context;
      final app = MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Builder(builder: (c) {
          context = c;
          return child;
        }),
      );
      final scope = container ?? device?.container;
      await tester.pumpWidget(scope == null
          ? ProviderScope(child: app)
          : UncontrolledProviderScope(container: scope, child: app));
      await tester.pumpAndSettle();
      return context;
    }

    List<String> opened(WidgetTester tester) {
      final urls = <String>[];
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        if (call.method == 'launch') urls.add((call.arguments as Map)['url'] as String);
        return true;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      return urls;
    }

    testWidgets('which key formats are taken, with and without an account',
        (tester) async {
      final context = await open(tester, const SizedBox());
      final s = context.s;
      String? error(String kind, {bool local = false}) => stripeKeyFormatError(
          s, '${kind}_fake0000abcd', allowTestSecret: local);
      final secret = s.t('settings.stripe_key.error_secret');
      final format = s.t('settings.stripe_key.error_format');
      final public = s.t('settings.stripe_key.error_publishable');
      for (final local in [true, false]) {
        expect(error('rk_live', local: local), isNull);
        expect(error('rk_test', local: local), isNull);
        expect(error('rk_other', local: local), format);
        expect(error('sk_live', local: local), secret);
        expect(error('sk_test', local: local), local ? isNull : format);
        expect(error('pk_live', local: local), public);
        expect(error('pk_test', local: local), public);
      }
      expect(format, allOf(contains('rk_live_'), contains('rk_test_')));
    });

    for (final isLive in [true, false]) {
      final mode = isLive ? 'live' : 'test';

      testWidgets('the three steps refuse a key of the wrong mode and say that '
          'a $mode key is needed', (tester) async {
        final wrong = keyOf(!isLive);
        final w = StripeWorld()..stripe.allow(wrong);
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(
              link: w.stripe.addLink(),
              livemode: isLive,
              connection: StripeWorld.onServer('wxyz', live: isLive));
          phone = await w.device();
        });
        await open(tester, const StripeStepsScreen(move: true, paste: true),
            device: phone);
        await tester.enterText(find.byType(TextField), wrong);
        await tester.pump();
        expect(find.textContaining('Test / sandbox key'),
            isLive ? findsOneWidget : findsNothing);
        await tester.tap(find.byType(LtPrimaryButton));
        await tester.runAsync(() => pumpEventQueue(times: 50));
        await tester.pumpAndSettle();
        expect(find.textContaining('rk_${mode}_…'), findsWidgets);
        expect(find.textContaining(isLive ? 'Live key:' : 'Test key:'),
            findsOneWidget);
        expect(w.stripe.requests, isEmpty);
      });

      testWidgets('Settings shows a $mode key as one', (tester) async {
        final w = StripeWorld()..stripe.allow(keyOf(isLive));
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(link: w.stripe.addLink(), livemode: isLive);
          phone = await w.device();
          await phone.stripe
              .connect(keyOf(isLive), draft: StripeDevice.draft);
          await phone.stripe.testConnection();
          await pumpEventQueue();
        });
        await open(tester, const StripeKeyScreen(), device: phone);
        expect(find.text(isLive ? 'Live key' : 'Test key'), findsOneWidget);
        expect(find.text(isLive ? 'Test key' : 'Live key'), findsNothing);
      });

      testWidgets('the old key is deleted on the $mode keys page',
          (tester) async {
        final urls = opened(tester);
        final w = StripeWorld();
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(link: w.stripe.addLink(), livemode: !isLive);
          phone = await w.device(guest: true);
        });
        await open(
            tester,
            Scaffold(
              body: StripeConnectedView(
                connected: StripeConnected(
                  newKey: 'abcd',
                  oldTail: 'wxyz',
                  oldKeyLive: isLive,
                  hadTipLink: true,
                  changedAccount: true,
                ),
                onDone: () {},
              ),
            ),
            device: phone);
        await tester.tap(find.text('Open your keys in Stripe'));
        await tester.pump();
        expect(urls, [apiKeysDashboardUrl(livemode: isLive)]);
      });

      testWidgets('an old key of unknown mode is looked for on the $mode page '
          'of a $mode band', (tester) async {
        final urls = opened(tester);
        final w = StripeWorld();
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(link: w.stripe.addLink(), livemode: isLive);
          phone = await w.device(guest: true);
        });
        await open(
            tester,
            Scaffold(
              body: StripeConnectedView(
                connected: const StripeConnected(
                  newKey: 'abcd',
                  oldTail: 'wxyz',
                  hadTipLink: true,
                  changedAccount: false,
                ),
                onDone: () {},
              ),
            ),
            device: phone);
        await tester.tap(find.text('Open your keys in Stripe'));
        await tester.pump();
        expect(urls, [apiKeysDashboardUrl(livemode: isLive)]);
      });

      testWidgets('what stays at Stripe is opened in $mode mode',
          (tester) async {
        final urls = opened(tester);
        final context = await open(tester, const Scaffold());
        showStripeLeftovers(context, [
          StripeLeftovers(
              bandName: 'A', webhook: 'we_1', links: true, livemode: isLive),
        ]);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open "Webhooks" in Stripe'));
        await tester.tap(find.text('Open payment links in Stripe'));
        await tester.pump();
        expect(urls, [
          webhooksDashboardUrl(livemode: isLive),
          paymentLinksDashboardUrl(livemode: isLive),
        ]);
      });
    }

    /// A profile without an account, over a Stripe that takes [allowed].
    Future<(ProviderContainer, FakeStripe)> noAccount(
        {String? key, List<String> allowed = const [], TipJar? jar}) async {
      final stripe = FakeStripe();
      allowed.forEach(stripe.allow);
      final store = await seededStore();
      if (jar != null) await store.saveTipJar(kTestAccountId, jar);
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(key),
        stripeHttpClientProvider.overrideWithValue(stripe.client),
      ]);
      addTearDown(container.dispose);
      return (container, stripe);
    }

    for (final (name, screen) in [
      ('Settings', const StripeKeyScreen()),
      ('onboarding', const ConnectScreen()),
    ]) {
      testWidgets('without an account, $name takes a live and two test keys '
          'and refuses a full live key', (tester) async {
        final secretTest = ['sk', 'test', 'fake0000abcd'].join('_');
        final secretLive = ['sk', 'live', 'fake0000abcd'].join('_');
        for (final (key, taken) in [
          (live, true),
          (test_, true),
          (secretTest, true),
          (secretLive, false),
        ]) {
          final (container, stripe) = await noAccount(allowed: [key]);
          await open(tester, screen, container: container);
          await tester.enterText(find.byType(TextField), key);
          await tester.pump();
          expect(find.textContaining('Test / sandbox key'),
              key.contains('_test_') ? findsOneWidget : findsNothing);
          await tester.tap(find.byType(LtPrimaryButton));
          await tester.runAsync(() => pumpEventQueue(times: 50));
          await tester.pumpAndSettle();
          final app = container.read(appStateProvider);
          if (taken) {
            expect(app.apiKey, key);
            expect(app.isTestMode, key.contains('_test_'));
            expect(app.tipJar!.livemode, key == live);
          } else {
            expect(app.apiKey, isNull);
            expect(stripe.requests, isEmpty);
            expect(find.textContaining('full live secret key'), findsOneWidget);
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    for (final isLive in [true, false]) {
      final mode = isLive ? 'live' : 'test';

      testWidgets('the Stripe row in Settings and on the key page: $mode',
          (tester) async {
        final (container, _) = await noAccount(
            key: keyOf(isLive),
            jar: StripeWorld().jar('plink_1', livemode: isLive));
        for (final screen in const [
          Scaffold(body: SettingsScreen()),
          StripeKeyScreen(),
        ]) {
          await open(tester, screen, container: container);
          expect([
            for (final pill
                in tester.widgetList<StatusPill>(find.byType(StatusPill)))
              pill.status,
          ], [isLive ? LtKeyStatus.live : LtKeyStatus.test]);
          await tester.pumpWidget(const SizedBox());
        }
      });

      testWidgets('the guide and a key without a permission open the $mode '
          'keys page', (tester) async {
        final urls = opened(tester);
        final (container, _) = await noAccount(
            key: keyOf(isLive),
            jar: StripeWorld().jar('plink_1', livemode: isLive));
        await open(tester, const KeyGuideScreen(), container: container);
        double top(Finder finder) => tester.getTopLeft(finder).dy;
        final toKeysPage =
            find.widgetWithIcon(OutlinedButton, Icons.open_in_new_rounded);
        expect(top(find.text('Open form')),
            lessThan(top(find.text('Sign in to your Stripe dashboard'))));
        expect(top(toKeysPage), greaterThan(top(find.text('Open API keys'))));
        expect(top(toKeysPage), lessThan(top(find.text('Start a new key'))));
        await tester.scrollUntilVisible(
            find.widgetWithIcon(OutlinedButton, Icons.open_in_new_rounded), 300);
        await tester.tap(
            find.widgetWithIcon(OutlinedButton, Icons.open_in_new_rounded));
        await tester.pumpWidget(const SizedBox());

        final w = StripeWorld()
          ..stripe.allow(keyOf(isLive), denied: {'webhook_endpoints'});
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand();
          phone = await w.device();
        });
        await open(tester, const StripeStepsScreen(paste: true), device: phone);
        await tester.enterText(find.byType(TextField), keyOf(isLive));
        await tester.tap(find.byType(LtPrimaryButton));
        await tester.runAsync(() => pumpEventQueue(times: 50));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open dashboard.stripe.com/apikeys'));
        await tester.pump();

        expect(urls, List.filled(2, apiKeysDashboardUrl(livemode: isLive)));
      });
    }

    testWidgets('bands of both modes get a button each', (tester) async {
      final context = await open(tester, const Scaffold());
      showStripeLeftovers(context, const [
        StripeLeftovers(bandName: 'A', links: true),
        StripeLeftovers(bandName: 'B', links: true),
        StripeLeftovers(bandName: 'C', links: true, livemode: false),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Open payment links in Stripe'), findsNWidgets(2));
    });

    testWidgets('the banner says that payments are simulated', (tester) async {
      await open(tester, const TestModeBanner());
      expect(find.text('TEST MODE — payments are simulated'), findsOneWidget);
    });
  });
}

/// Stripe leaving the mode out of its answers.
class _NoMode extends StripeClient {
  _NoMode(super.apiKey);

  @override
  Future<Map<String, dynamic>> post(String path, Map<String, String> body) async =>
      {'id': '${path}_1', 'url': 'https://buy.stripe.com/1'};
}
