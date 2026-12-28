import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/stripe/stripe_catch_up.dart';
import 'package:live_tips/data/stripe/stripe_hook_api.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';

import 'stripe_world.dart';

/// A running set of a band whose key is on this device: it reads the tips from
/// Stripe, shows them and hands them to the server.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  late StripeWorld w;
  late StripeDevice phone;
  late StripeTipSource source;
  late CloudSessionCoordinator set_;
  late LiveSession session;
  late List<String> onStage;
  late List<List<String>> handed;

  /// What the server answers to the next hand-overs.
  late Future<int> Function() answer;

  void paid(String id) => w.stripe.events.insert(0, {
        'account': 'A',
        'id': 'evt_$id',
        'type': 'checkout.session.completed',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'data': {
          'object': {
            'id': id,
            'payment_status': 'paid',
            'payment_link': phone.app.tipJar!.paymentLinkId,
            'amount_total': 500,
            'currency': 'eur',
            'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
            'livemode': false,
          },
        },
      });

  setUp(() async {
    w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    phone = await w.device();
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    source = StripeTipSource(
        phone.container.read(stripeRequestsFactoryProvider)()!,
        paymentLinkId: phone.app.tipJar!.paymentLinkId);
    onStage = [];
    handed = [];
    answer = () async => 0;
    session = LiveSession(
      id: 'set_1',
      startedAt: DateTime.now(),
      currency: 'eur',
      goalMinor: 10000,
      tips: [],
    );
    set_ = CloudSessionCoordinator(
      db: w.db,
      uid: StripeWorld.uid,
      bandId: StripeWorld.band,
      deviceId: 'phone',
      repository: phone.container.read(accountDataRepositoryProvider),
      source: source,
      claimer: null,
      pollIntervalSec: 60,
      events: SessionEvents(
        onTips: (tips) => onStage.addAll([for (final tip in tips) tip.id]),
        onPollOk: () {},
        onPollError: (_) {},
        onRelayHealth: (_) {},
        onRemoteGoal: (_) {},
        onRemoteCapacity: (_) {},
        onRemoteRequests: (_, _) {},
        onTipsUpdated: (_) {},
        onRemoteEnded: () {},
        onLeadershipTaken: () {},
      ),
      settler: phone.container.read(setSettlerProvider),
      handOver: (tips) {
        handed.add([for (final report in tips) report.tip.id]);
        return answer();
      },
    );
    await set_.start(session);
    await pumpEventQueue();
    addTearDown(set_.dispose);
  });

  test('a slow server does not keep the next tip from the stage', () async {
    final slow = Completer<int>();
    answer = () => slow.future;
    paid('cs_1');
    await set_.pollNow();
    expect(onStage, ['cs_1']);

    paid('cs_2');
    await set_.pollNow();
    expect(onStage, contains('cs_2'));
    expect(handed, [
      ['cs_1'],
    ], reason: 'one delivery at a time');
    expect(source.cursor, isNull, reason: 'the server has nothing yet');

    slow.complete(0);
    await pumpEventQueue();
    expect(source.cursor, 'evt_cs_1',
        reason: 'only what was handed over is accepted');

    answer = () async => 0;
    await set_.pollNow();
    await pumpEventQueue();
    expect(handed.last, ['cs_2']);
    expect(source.cursor, 'evt_cs_2');
  });

  test('tips the server is not ready for: the position stays, and they are '
      'offered again', () async {
    answer = () async => 1;
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(onStage, ['cs_1']);
    expect(source.cursor, isNull);

    answer = () async => 0;
    paid('cs_2');
    await set_.pollNow();
    await pumpEventQueue();
    expect(handed.last, ['cs_1', 'cs_2']);
    expect(source.cursor, 'evt_cs_2');
  });

  test('a server that cannot be reached: the same', () async {
    answer = () async => throw Exception('offline');
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(source.cursor, isNull);
  });

  test('"Stop" takes along the tip the server stored a moment before',
      () async {
    final stopping = set_.stop(session);
    // This device no longer listens to the set.
    await w
        .bandDoc()
        .collection('sessions')
        .doc('set_1')
        .collection('tips')
        .doc('cs_last')
        .set(Tip(
          id: 'cs_last',
          amountMinor: 700,
          currency: 'eur',
          createdAt: session.startedAt,
          livemode: false,
        ).toJson());
    await stopping;
    await pumpEventQueue();
    expect(onStage, ['cs_last']);
    final doc = await w.bandDoc().collection('sessions').doc('set_1').get();
    expect([for (final tip in doc.data()!['tips'] as List) (tip as Map)['id']],
        ['cs_last']);
  });

  group('the catch-up', () {
    StripeCatchUp catchUp() {
      final api =
          StripeHookApi(w.liveTips.forUser(StripeWorld.uid));
      return StripeCatchUp(
        requests: phone.container.read(stripeRequestsFactoryProvider)()!,
        api: api,
        bandId: StripeWorld.band,
        jar: phone.app.tipJar!,
        songLinks: const [],
        pause: Duration.zero,
      );
    }

    test('repeats what the server is not ready for', () async {
      paid('cs_1');
      w.liveTips
        ..calls.clear()
        ..waiting = 2;
      expect(await catchUp().run(since: 0), isNotNull);
      expect(w.liveTips.argsOf('stripeCatchUp'), hasLength(3));
    });

    test('is not done while the server still waits', () async {
      paid('cs_1');
      w.liveTips.waiting = 100;
      expect(await catchUp().run(since: 0), isNull);
    });
  });
}
