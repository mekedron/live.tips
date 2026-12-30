import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// A tip counts in one set. Without a position in Stripe a poll reaches back a
/// minute before the set, and brings tips of the one before it.
void main() {
  List<String> onStage(Device d) =>
      [for (final tip in d.stage!.session.tips) tip.id]..sort();
  Tip before(String id, Device d) => card(id,
      at: d.stage!.session.startedAt.subtract(const Duration(seconds: 20)));

  /// A set with the card tip `cs_old`, still running.
  Future<(Device, String)> withFirstSet(OfflineWorld w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    a.stripe.next.add(card('cs_old'));
    await w.wait(const Duration(seconds: 10));
    expect(onStage(a), ['cs_old']);
    return (a, a.stage!.session.id);
  }

  group('a tip of the last set stays out, and one of no set counts', () {
    offlineTest('stop and "Go live" without internet', (w) async {
      for (final finished in [true, false]) {
        final (a, first) = await withFirstSet(w);
        // Otherwise the record of the first set waits all along.
        if (!finished) a.onSettle = (_) async => throw Exception('later');
        a.firestore.offline();
        await a.stop();
        await a.goLive();
        final second = a.stage!.session.id;
        expect(second, isNot(first));
        a.stripe.next.addAll(
            [before('cs_old', a), before('cs_free', a), card('cs_new')]);
        a.firestore.online();
        await w.wait(const Duration(seconds: 40));

        expect(onStage(a), ['cs_free', 'cs_new']);
        expect(a.store.readStoppedSets(), hasLength(finished ? 0 : 1));
        expect(await w.listOf(first), ['cs_old']);
        await a.stop();
        await w.wait(const Duration(seconds: 40));
        expect((await w.listOf(second))..sort(), ['cs_free', 'cs_new']);
        a.close();
        await w.live.delete();
        for (final id in [first, second]) {
          await w.setDoc(id).delete();
        }
      }
    });

    offlineTest('"Go live" while only Stripe is out of reach', (w) async {
      final (a, _) = await withFirstSet(w);
      await a.stop();
      await a.goLive();
      a.stripe.next.addAll(
          [before('cs_old', a), before('cs_free', a), card('cs_new')]);
      await w.wait(const Duration(seconds: 10));
      expect(onStage(a), ['cs_free', 'cs_new']);
    });

    offlineTest('"Resume session"', (w) async {
      var (a, _) = await withFirstSet(w);
      await a.stop();
      await a.goLive();
      a = await a.restart('dev_a');
      expect(await a.controller.resumeStored(), isTrue);
      a.stripe.next.addAll(
          [before('cs_old', a), before('cs_free', a), card('cs_new')]);
      await w.wait(const Duration(seconds: 10));
      expect(onStage(a), ['cs_free', 'cs_new']);
    });

    offlineTest('with a clock that says it was paid during this one',
        (w) async {
      final (a, _) = await withFirstSet(w);
      await a.stop();
      await a.goLive();
      a.stripe.next.add(card('cs_old'));
      await w.wait(const Duration(seconds: 10));
      expect(onStage(a), isEmpty);
    });

    offlineTest('on a device that has not heard of the last set yet',
        (w) async {
      final (a, _) = await withFirstSet(w);
      await a.stop();
      await a.goLive();
      (a.container.read(accountDataRepositoryProvider) as FirestoreRepository)
          .applySessionsSnapshot(band, const [], fromCache: true);
      a.firestore.setsUnread = true;
      a.stripe.next.addAll(
          [before('cs_old', a), before('cs_free', a), card('cs_new')]);
      await w.wait(const Duration(seconds: 10));
      expect(onStage(a), ['cs_new'],
          reason: 'nobody can tell yet whose the others are');
      Future<Object?> written() async => (await w
              .setDoc(a.stage!.session.id)
              .collection('tips')
              .doc('cs_new')
              .get())
          .data()!['updatedAtMs'];
      final once = await written();
      await w.moment();
      await w.wait(const Duration(seconds: 10));
      expect(await written(), once, reason: 'the next polls bring it again');

      a.firestore.setsUnread = false;
      await w.wait(const Duration(seconds: 10));
      expect(onStage(a), ['cs_free', 'cs_new']);
    });
  });

  offlineTest('a new tip does not wait until an early one is looked up',
      (w) async {
    final (a, _) = await withFirstSet(w);
    await a.stop();
    await a.goLive();
    final sets = a.firestore.slow['sessions'] = Gate();
    a.stripe.next.addAll([before('cs_free', a), card('cs_new')]);
    for (var i = 0; i < 20 && !sets.asked; i++) {
      await w.wait(OfflineWorld.second);
    }
    expect(sets.asked, isTrue);
    expect(onStage(a), ['cs_new']);

    sets.open.complete();
    await w.wait();
    expect(onStage(a), ['cs_free', 'cs_new']);
  });

  LocalSessionCoordinator withoutAccount(
          AccountDataRepository repo, TipSource source, List<Tip> came) =>
      LocalSessionCoordinator(
        accountId: band,
        repository: repo,
        source: source,
        relay: null,
        pollIntervalSec: 60,
        events: SessionEvents(
          onTips: came.addAll,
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
      );

  test('the second demo set has tips from the start, like the first', () async {
    final repo = LocalStoreRepository(await seededStore(), FakeSecureStore.new);
    for (var night = 1; night <= 3; night++) {
      final session = LiveSession(
          id: 'ses_$night',
          startedAt: DateTime.now(),
          currency: 'usd',
          goalMinor: 1000);
      final came = <Tip>[];
      final set_ = withoutAccount(repo, DemoTipSource(), came);
      await set_.start(session);
      await pumpEventQueue();
      expect(came, hasLength(1), reason: 'demo set $night');
      came.forEach(session.addTip);
      session.endedAt = DateTime.now();
      await set_.stop(session);
    }
    expect(repo.readSessionHistory(band), hasLength(3));
  });

  test('the same without an account', () async {
    final repo = LocalStoreRepository(await seededStore(), FakeSecureStore.new);
    final start = DateTime.now();
    await repo.appendSessionToHistory(
        band,
        LiveSession(
          id: 'ses_1',
          startedAt: start.subtract(const Duration(hours: 1)),
          endedAt: start,
          currency: 'usd',
          goalMinor: 1000,
          tips: [card('cs_old')],
        ));
    final stripe = ScriptedStripe()
      ..next.addAll([card('cs_old'), card('cs_free'), card('cs_new')]);
    final came = <Tip>[];
    final set_ = withoutAccount(repo, stripe, came);
    await set_.start(LiveSession(
        id: 'ses_2', startedAt: start, currency: 'usd', goalMinor: 1000));
    await pumpEventQueue();
    addTearDown(set_.dispose);
    expect([for (final tip in came) tip.id], ['cs_free', 'cs_new']);
  });
}
