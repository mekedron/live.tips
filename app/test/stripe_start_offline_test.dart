import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_custody.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// A set that starts while Stripe cannot be asked where to begin.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  int secondsNow() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  void pay(FakeStripe stripe, String id, String link, {required int at}) =>
      stripe.events.insert(0, {
        'account': 'A',
        'id': 'evt_$id',
        'type': 'checkout.session.completed',
        'created': at,
        'data': {
          'object': {
            'id': id,
            'payment_status': 'paid',
            'payment_link': link,
            'amount_total': 500,
            'currency': 'eur',
            'created': at,
            'livemode': false,
          },
        },
      });

  group('only what was paid after the start is counted, on the stage and in '
      'the history:', () {
    /// Each profile with its app, and the link its fans pay through.
    final profiles =
        <String, Future<(ProviderContainer, FakeStripe)> Function()>{
      'without an account': () async {
        final stripe = FakeStripe()..allow(key);
        final container = ProviderContainer(overrides: [
          localStoreProvider.overrideWithValue(await seededStore(
              accountValues: {
                LocalStore.kTipJarBase:
                    jsonEncode(StripeWorld().jar(stripe.addLink()).toJson()),
              })),
          secureStoreProvider.overrideWithValue(FakeSecureStore()),
          initialApiKeyProvider.overrideWithValue(key),
          stripeHttpClientProvider.overrideWithValue(stripe.client),
        ]);
        addTearDown(container.dispose);
        return (container, stripe);
      },
      'with an account, key on the device': () async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand();
        final phone = await w.device();
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        await pumpEventQueue();
        return (phone.container, w.stripe);
      },
      'with an account, key on the server': () async {
        final w = StripeWorld()..stripe.allow(key);
        w.liveTips.serverKey = key;
        await w.addBand(
            link: w.stripe.addLink(), connection: StripeWorld.onServer('abcd'));
        return ((await w.device()).container, w.stripe);
      },
    };
    final outages = <String,
        ({void Function(FakeStripe) begin, void Function(FakeStripe) end})>{
      'a refused key': (
        begin: (stripe) => stripe.keys.clear(),
        end: (stripe) => stripe.allow(key),
      ),
      'no connection': (
        begin: (stripe) => stripe.offline = true,
        end: (stripe) => stripe.offline = false,
      ),
    };

    for (final MapEntry(key: profile, value: open) in profiles.entries) {
      for (final MapEntry(key: name, value: outage) in outages.entries) {
        test('$profile, $name', () async {
          final (container, stripe) = await open();
          final app = container.read(appStateProvider);
          final link = app.tipJar!.paymentLinkId;
          await container
              .read(appStateProvider.notifier)
              .updateSettings(app.settings.copyWith(pollIntervalSec: 2));
          final sub = container.listen(liveSessionProvider, (_, _) {});
          List<String> onStage() =>
              [for (final tip in sub.read()!.session.tips) tip.id];

          pay(stripe, 'cs_long_ago', link, at: secondsNow() - 86400);
          pay(stripe, 'cs_before', link, at: secondsNow() - 600);
          outage.begin(stripe);
          final set_ = container.read(liveSessionProvider.notifier);
          await set_.start(goalMinor: 10000);
          await pumpEventQueue();
          expect(sub.read()!.health, isNot(PollHealth.ok));

          pay(stripe, 'cs_meanwhile', link, at: secondsNow());
          outage.end(stripe);
          final waited = Stopwatch()..start();
          while (onStage().isEmpty && waited.elapsed.inSeconds < 10) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
          expect(onStage(), ['cs_meanwhile']);
          expect(sub.read()!.session.totalMinor, 500);

          await set_.stop();
          final repo = container.read(accountDataRepositoryProvider);
          // An account's history is there once its listener has answered.
          repo.readSessionHistory(app.storageId);
          await pumpEventQueue();
          expect([
            for (final night in repo.readSessionHistory(app.storageId))
              [for (final tip in night.tips) tip.id],
          ], [
            ['cs_meanwhile'],
          ]);
        });
      }
    }
  });

  group('the poller', () {
    late StripeWorld w;
    late StripeTipSource source;
    final start = DateTime.now();
    final startedAt = start.millisecondsSinceEpoch ~/ 1000;

    StripeTipSource over(StripeRequests requests) =>
        StripeTipSource(requests, paymentLinkId: 'plink_1');

    setUp(() {
      w = StripeWorld()..stripe.allow(key);
      source = over(StripeRequests(
          StripeClient(key, httpClient: w.stripe.client())));
    });

    Future<List<String>> poll() async {
      final tips = await source.pollNew();
      source.accept();
      return [for (final tip in tips) tip.id];
    }

    Future<void> primeOffline() async {
      w.stripe.offline = true;
      await expectLater(
          source.prime(start), throwsA(isA<StripeNetworkException>()));
      w.stripe.offline = false;
    }

    test('after a failed start begins a minute before the set', () async {
      pay(w.stripe, 'cs_too_old', 'plink_1', at: startedAt - 61);
      pay(w.stripe, 'cs_margin', 'plink_1', at: startedAt - 60);
      await primeOffline();
      expect(await poll(), ['cs_margin']);
    });

    test('after a failed start waits for the first tip of the set', () async {
      pay(w.stripe, 'cs_too_old', 'plink_1', at: startedAt - 600);
      await primeOffline();
      expect(await poll(), isEmpty);
      pay(w.stripe, 'cs_1', 'plink_1', at: startedAt + 5);
      expect(await poll(), ['cs_1']);
      expect(source.cursor, 'evt_cs_1');
    });

    for (final onServer in [false, true]) {
      test(
          'reads all of more than 100 events, key on the '
          '${onServer ? 'server' : 'device'}', () async {
        if (onServer) {
          w.liveTips.serverKey = key;
          await w.addBand();
          source = over(ProxyStripeRequests(
              invoke: w.liveTips.forUser(StripeWorld.uid),
              bandId: StripeWorld.band));
        }
        pay(w.stripe, 'cs_too_old', 'plink_1', at: startedAt - 600);
        await source.prime(start, backfill: true);
        for (var i = 0; i < 750; i++) {
          pay(w.stripe, 'cs_$i', 'plink_1', at: startedAt + i);
        }
        expect(await poll(), [for (var i = 0; i < 750; i++) 'cs_$i']);

        pay(w.stripe, 'cs_next', 'plink_1', at: startedAt + 750);
        expect(await poll(), ['cs_next']);
      });
    }

    test('a page that fails loses nothing', () async {
      await source.prime(start, backfill: true);
      for (var i = 0; i < 150; i++) {
        pay(w.stripe, 'cs_$i', 'plink_1', at: startedAt + i);
      }
      var asked = 0;
      w.stripe.onRequest = (_) async => w.stripe.outage = ++asked == 2;
      await expectLater(source.pollNew(), throwsA(isA<StripeApiException>()));
      expect(source.lastPoll, isNull);
      expect(source.cursor, isNull);
      expect(await poll(), hasLength(150));
    });

    test('a tip paid before the first answer arrives is counted', () async {
      pay(w.stripe, 'cs_too_old', 'plink_1', at: startedAt - 600);
      final answer = Completer<void>();
      w.stripe.slow = (_, _) => answer.future;
      final primed = source.prime(start);
      await pumpEventQueue();
      pay(w.stripe, 'cs_early', 'plink_1', at: startedAt + 5);
      answer.complete();
      await primed;
      expect(await poll(), ['cs_early']);
    });

    test('a tip from just before a start that Stripe answers is not counted',
        () async {
      pay(w.stripe, 'cs_test_tip', 'plink_1', at: startedAt - 30);
      await source.prime(start);
      expect(await poll(), isEmpty);
      pay(w.stripe, 'cs_1', 'plink_1', at: startedAt + 5);
      expect(await poll(), ['cs_1']);
    });

    test('a start that Stripe answers begins after the newest event',
        () async {
      pay(w.stripe, 'cs_too_old', 'plink_1', at: startedAt - 600);
      await source.prime(start);
      expect(source.cursor, 'evt_cs_too_old');
    });
  });
}
