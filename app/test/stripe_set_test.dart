import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_catch_up.dart';
import 'package:live_tips/data/stripe/stripe_hook_api.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';

import 'offline_world.dart' show DeviceFirestore;
import 'stripe_world.dart';

/// A running set of a band whose key is on this device: it reads the tips from
/// Stripe, shows them and hands them to the server.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  late StripeWorld w;
  late StripeDevice phone;
  late DeviceFirestore db;
  late StripeTipSource source;
  late CloudSessionCoordinator set_;
  late LiveSession session;
  late List<String> onStage;
  late List<List<String>> handed;

  /// What the server answers to the next hand-overs.
  late Future<int> Function() answer;

  void paid(String id, {int secondsAgo = 0}) => w.stripe.events.insert(0, {
        'account': 'A',
        'id': 'evt_$id',
        'type': 'checkout.session.completed',
        'created':
            DateTime.now().millisecondsSinceEpoch ~/ 1000 - secondsAgo,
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
      // Stripe counts whole seconds.
      startedAt: DateTime.now().subtract(const Duration(seconds: 1)),
      currency: 'eur',
      goalMinor: 10000,
      tips: [],
    );
    db = DeviceFirestore(w.db);
    set_ = CloudSessionCoordinator(
      db: db,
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
        onRemoteRequests: (_, _, _) {},
        onTipsUpdated: (_) {},
        onRemoteEnded: () {},
        onRefused: ({required playsOn}) {},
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

  StoppedSet earlier(List<Tip> tips) => StoppedSet(
        uid: StripeWorld.uid,
        bandId: StripeWorld.band,
        led: true,
        serverKeepsCards: true,
        session: LiveSession(
          id: 'set_0',
          startedAt: session.startedAt.subtract(const Duration(hours: 1)),
          endedAt: session.startedAt.subtract(const Duration(seconds: 1)),
          currency: 'eur',
          goalMinor: 10000,
          tips: tips,
        ),
      );
  Tip tip(String id) => Tip(
        id: id,
        amountMinor: 500,
        currency: 'eur',
        createdAt: session.startedAt,
        livemode: false,
      );

  test('a tip from before the set comes to the stage when the server has put '
      'it into the set, and not before', () async {
    paid('cs_early', secondsAgo: 20);
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(onStage, ['cs_1']);
    expect(handed.single, ['cs_early', 'cs_1']);

    await w
        .bandDoc()
        .collection('sessions')
        .doc('set_1')
        .collection('tips')
        .doc('cs_early')
        .set(tip('cs_early').toJson());
    await pumpEventQueue();
    expect(onStage, ['cs_1', 'cs_early']);
  });

  test('a tip from before the set that the server keeps in no set is taken in, '
      'and one that it keeps elsewhere is not', () async {
    Future<void> archived(String id, {required bool inNoSet}) => w
        .bandDoc()
        .collection('relayTips')
        .doc(id)
        .set({...tip(id).toJson(), if (inNoSet) 'unassignedAtMs': 1});
    await archived('cs_free', inNoSet: true);
    await archived('cs_adopted', inNoSet: false);
    await archived('cs_taken', inNoSet: true);
    // Nothing of this one is in the band: a tap can belong to another band.
    for (final id in ['cs_free', 'cs_adopted', 'cs_taken', 'ch_other_band']) {
      paid(id, secondsAgo: 20);
    }
    final last = earlier([tip('cs_taken')]).session;
    await w.bandDoc().collection('sessions').doc(last.id).set({
      ...last.toJson(),
      'startedAt': last.startedAt.millisecondsSinceEpoch,
      'endedAt': last.endedAt!.millisecondsSinceEpoch,
    });
    await pumpEventQueue();
    (phone.container.read(accountDataRepositoryProvider) as FirestoreRepository)
        .applySessionsSnapshot(StripeWorld.band, const [], fromCache: true);

    answer = () async => 1;
    await set_.pollNow();
    await pumpEventQueue();
    expect(onStage, isEmpty, reason: 'the server is not ready for them');

    answer = () async => 0;
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(onStage, unorderedEquals(['cs_1', 'cs_free']));
    expect(source.cursor, 'evt_cs_1');

    // `settleSet` gives a marked tip to an older set. This one is taken.
    final general = w.bandDoc().collection('relayTips');
    final left = (await general.doc('cs_free').get()).data()!;
    expect(left, isNot(contains('unassignedAtMs')));
    expect((await general.doc('cs_taken').get()).data(),
        contains('unassignedAtMs'));
    final taken = (await w
            .bandDoc()
            .collection('sessions/set_1/tips')
            .doc('cs_free')
            .get())
        .data()!;
    expect(taken, isNot(contains('unassignedAtMs')));
    expect(taken['amountMinor'], 500);
  });

  test('a copy that is in the set by then stays as it is', () async {
    final free = w.bandDoc().collection('relayTips').doc('cs_free');
    await free.set({...tip('cs_free').toJson(), 'unassignedAtMs': 1});
    final copy =
        w.bandDoc().collection('sessions/set_1/tips').doc('cs_free');
    answer = () async {
      db.beforeTransaction = () async {
        db.beforeTransaction = null;
        await copy.set({...tip('cs_free').toJson(), 'name': 'Verified'});
      };
      return 0;
    };
    paid('cs_free', secondsAgo: 20);
    await set_.pollNow();
    await pumpEventQueue();
    expect((await copy.get()).data()!['name'], 'Verified');
    expect((await free.get()).data(), isNot(contains('unassignedAtMs')));
    expect(onStage, ['cs_free']);
  });

  test('an older set that takes the tip a moment earlier has it alone',
      () async {
    final free = w.bandDoc().collection('relayTips').doc('cs_free');
    await free.set({...tip('cs_free').toJson(), 'unassignedAtMs': 1});
    paid('cs_free', secondsAgo: 20);
    final looked = Completer<void>();
    answer = () async {
      // `settleSet` for the set of another device, after the first look.
      db.beforeTransaction = () async {
        await free.update({'unassignedAtMs': FieldValue.delete()});
        looked.complete();
        db.beforeTransaction = null;
      };
      return 0;
    };
    await set_.pollNow();
    await pumpEventQueue();
    expect(looked.isCompleted, isTrue);
    expect(onStage, isEmpty);
    expect(source.cursor, 'evt_cs_free');
  });

  test('the server gets a tip from before the set only when it knows the end '
      'of the set before', () async {
    final settler = phone.container.read(setSettlerProvider);
    await settler.add(earlier([]), hold: true);
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(handed.single, ['cs_1']);

    paid('cs_early', secondsAgo: 20);
    await set_.pollNow();
    await pumpEventQueue();
    expect(handed, hasLength(1));

    await phone.container
        .read(localStoreProvider)
        .removeStoppedSet(StripeWorld.uid, 'set_0');
    await set_.pollNow();
    await pumpEventQueue();
    expect(handed.last, ['cs_early']);
  });

  test('a tip another set has does not come to the stage, whatever the clocks '
      'say', () async {
    await phone.container
        .read(setSettlerProvider)
        .add(earlier([tip('cs_theirs')]), hold: true);
    paid('cs_theirs');
    paid('cs_1');
    await set_.pollNow();
    await pumpEventQueue();
    expect(onStage, ['cs_1']);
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
