import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';
import 'offline_world.dart';

int inFuture(Duration by) =>
    DateTime.now().add(by).millisecondsSinceEpoch;

/// Another device's set, running or not.
Map<String, dynamic> otherSet({
  required int startedAtMs,
  bool active = true,
  String device = 'dev_b',
  int? leaseUntilMs,
}) =>
    {
      'active': active,
      'bandId': band,
      'sessionId': 'ses_other',
      'startedAtMs': startedAtMs,
      'currency': 'usd',
      'goalMinor': 7700,
      'capacityMinor': 7700,
      'leaderDeviceId': device,
      'leaderLeaseUntilMs':
          leaseUntilMs ?? inFuture(const Duration(seconds: 45)),
    };

void main() {
  group('Go live without internet', () {
    offlineTest(
        'opens the stage with an error status, writes nothing, and takes the '
        'set to the account when the internet is back', (w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await a.goLive();

      expect(a.published, isEmpty);
      expect(a.stage, isNotNull);
      expect(a.stage!.health, PollHealth.error);
      expect((await w.live.get()).exists, isFalse);
      final id = a.stage!.session.id;
      expect(await w.setData(id), isNull);
      a.controller.editGoal(12000);
      a.controller.setRequestsOpen(true);
      a.published.clear();
      await w.wait(const Duration(seconds: 20));
      expect((await w.live.get()).exists, isFalse);
      expect(a.stripe.primed, isEmpty);
      expect(a.settled, isEmpty);

      Map<String, dynamic>? setThen;
      a.onSettle = (_) async {
        setThen = await w.setData(id);
        return {'more': false};
      };
      a.firestore.online();
      await w.wait(const Duration(seconds: 20));

      final live = await w.liveData();
      expect(live['sessionId'], id);
      expect(live['active'], isTrue);
      expect(live['leaderDeviceId'], 'dev_a');
      expect(live['goalMinor'], 12000);
      expect(a.stage!.health, PollHealth.ok);
      expect(a.stripe.primed.single.startedAt, a.stage!.session.startedAt);
      expect(a.stripe.primed.single.backfill, isTrue,
          reason: 'only what was paid since the start of the set (TIP-30)');
      expect(a.published, [true],
          reason: 'the fan page hears of the set, and forgets the last one');
      expect(a.settled, hasLength(1));
      expect(a.settled.single['sessionId'], id);
      expect(setThen, isNotNull, reason: 'the server refuses an unknown set');

      // The listeners are attached: a tip of the server comes to the stage.
      await w.setDoc(id).collection('tips').doc('relay_1').set(
          fanTip('relay_1').toJson());
      await w.wait();
      expect(a.stage!.session.totalMinor, 700);
    });

    offlineTest('also when the connection breaks in the middle of the claim',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.refuse = firestoreError('unknown');
      await a.goLive();
      expect(a.stage!.health, PollHealth.error);
    });

    offlineTest('a refused claim opens no stage', (w) async {
      for (final code in ['permission-denied', 'unauthenticated']) {
        final a = await w.device('dev_$code');
        a.firestore.refuse = firestoreError(code);
        await expectLater(a.goLive(), throwsA(isA<FirebaseException>()));
        expect(a.stage, isNull);
        expect(a.store.readActiveSession(band), isNull);
        expect(a.store.readStoppedSets(), isEmpty);
      }
    });

    offlineTest('a claim without an answer holds the stage up for 5 s',
        (w) async {
      final a = await w.device('dev_a');
      final silence = a.firestore.silence = Completer<void>();
      unawaited(a.controller.start(goalMinor: 10000));
      await w.wait(const Duration(seconds: 3));
      expect(a.stage!.health, isNot(PollHealth.error));
      await w.wait(const Duration(seconds: 3));
      expect(a.stage!.health, PollHealth.error);

      // The answer comes after all, when nobody waits: it writes nothing.
      a.firestore.silence = null;
      silence.complete();
      await w.wait();
      expect((await w.live.get()).exists, isFalse);
      await w.wait(const Duration(seconds: 10));
      expect((await w.liveData())['sessionId'], a.stage!.session.id);
    });

    offlineTest(
        'the account runs another set by then: this one ends where that one '
        'began, and is finished when it holds a tip or a fan paid during it',
        (w) async {
      for (final (withTip, fanPaid) in [
        (true, false),
        (false, true),
        (false, false),
      ]) {
        final a = await w.device('dev_${withTip}_$fanPaid');
        a.firestore.offline();
        await a.goLive();
        final id = a.stage!.session.id;
        await w.moment();
        final paid = card('cs_mine');
        if (withTip) a.stage!.session.addTip(paid);
        await w.moment();
        final began = DateTime.now().millisecondsSinceEpoch;
        a.stage!.session.addTip(
            card('cs_later', at: DateTime.now().add(OfflineWorld.second)));
        await w.live.set(otherSet(startedAtMs: began));
        // One from before the set, and one that has a set, are no reason.
        final general = w.db.collection('users/$uid/bands/$band/relayTips');
        await general.doc('before').set({'unassignedAtMs': 5});
        await general.doc('placed').set({'createdAt': began - 1});
        if (fanPaid) {
          await general.doc('during').set({'unassignedAtMs': began - 1});
        }

        a.firestore.online();
        await w.wait(const Duration(seconds: 20));
        await general.doc('during').delete();
        expect(a.stage, isNull);
        expect(a.store.readActiveSession(band), isNull);
        expect(a.store.readStoppedSets(), isEmpty);
        expect((await w.liveData())['sessionId'], 'ses_other');
        expect((await w.liveData())['goalMinor'], 7700);
        if (withTip) {
          expect((await w.setData(id))!['endedAt'], began);
          expect(await w.listOf(id), ['cs_mine']);
          expect(a.settled.map((s) => s['sessionId']), [id]);
        } else if (fanPaid) {
          expect((await w.setData(id))!['endedAt'], began);
          expect(a.settled.map((s) => s['sessionId']), [id],
              reason: 'the server moves the tip into the set');
        } else {
          expect(await w.setData(id), isNull);
          expect(a.settled, isEmpty);
        }
        a.close();
      }
    });

    offlineTest('a sign-out while the general list is read leaves no record',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await a.goLive();
      await w.moment();
      final began = DateTime.now().millisecondsSinceEpoch;
      await w.live.set(otherSet(startedAtMs: began));
      await w.db
          .collection('users/$uid/bands/$band/relayTips')
          .doc('during')
          .set({'unassignedAtMs': began - 1});
      final list = a.firestore.slow['relayTips'] = Gate();
      a.firestore.online();
      for (var i = 0; i < 20 && !list.asked; i++) {
        await w.wait(OfflineWorld.second);
      }
      expect(list.asked, isTrue);

      unawaited(a.container.read(signOutProvider)());
      await w.wait();
      list.open.complete();
      await w.wait();
      expect(a.store.readStoppedSets(), isEmpty);
    });

    offlineTest(
        'resuming a set the account never saw installs it with its start',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await a.goLive();
      final session = a.stage!.session;
      final again = await a.restart('dev_a');
      // An older set of the account, long over.
      await w.live.set(otherSet(startedAtMs: 1, active: false));

      expect(await again.controller.resumeStored(), isTrue);
      await w.wait();
      final live = await w.liveData();
      expect(live['sessionId'], session.id);
      expect(live['startedAtMs'], session.startedAt.millisecondsSinceEpoch);
      expect(await w.setData(session.id), isNotNull);
      expect(again.settled.single['sessionId'], session.id);
    });

    offlineTest('a set the account never saw is not resumed over a newer one',
        (w) async {
      for (final active in [true, false]) {
        final a = await w.device('dev_a');
        a.firestore.offline();
        await a.goLive();
        final id = a.stage!.session.id;
        final again = await a.restart('dev_a');
        await w.moment();
        final began = DateTime.now().millisecondsSinceEpoch;
        await w.live.set(otherSet(startedAtMs: began, active: active));

        if (active) {
          await expectLater(again.controller.resumeStored(),
              throwsA(isA<SessionAlreadyActiveException>()));
        } else {
          await expectLater(again.controller.resumeStored(),
              throwsA(isA<SessionSupersededException>()));
        }
        await w.wait();
        expect(again.stage, isNull);
        expect((await w.liveData())['sessionId'], 'ses_other');
        expect(await w.setData(id), isNull);
        expect(again.store.readActiveSession(band), isNull,
            reason: 'nothing to resume any more');
        again.close();
      }
    });

    offlineTest('a refused "Go live" keeps the set that can be resumed',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await a.goLive();
      final id = a.stage!.session.id;
      final again = await a.restart('dev_a');
      await w.live.set(otherSet(startedAtMs: 1));
      await expectLater(
          again.goLive(), throwsA(isA<SessionAlreadyActiveException>()));
      expect(again.store.readActiveSession(band)!.id, id);
    });
  });

  group('one running set per account', () {
    offlineTest(
        'a second start is refused with the exception Home knows, also in a '
        'second tab with the same device id', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      for (final id in ['dev_b', 'dev_a']) {
        final other = await w.device(id);
        await expectLater(
            other.goLive(), throwsA(isA<SessionAlreadyActiveException>()));
        expect(other.stage, isNull);
      }
      expect((await w.liveData())['sessionId'], a.stage!.session.id);
    });

    offlineTest('a start replaces a running set that was stopped here',
        (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final first = a.stage!.session.id;
      a.firestore.offline();
      await a.stop();
      expect((await w.liveData())['active'], isTrue);
      // The older set cannot be finished in time, but the claim works.
      a.firestore.online();
      a.firestore.failNext = 1;
      await a.goLive();

      final live = await w.liveData();
      expect(live['sessionId'], a.stage!.session.id);
      expect(live['sessionId'], isNot(first));
      expect(a.stage!.health, PollHealth.ok);
    });

    offlineTest(
        'a device whose set was replaced writes nothing into the next one, '
        'and finishes its own', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      a.stripe.next.add(card('cs_1'));
      await w.wait(const Duration(seconds: 20));
      a.firestore.offline();
      await w.moment();
      final began = DateTime.now().millisecondsSinceEpoch;
      final other = otherSet(startedAtMs: began);
      await w.live.set(other);
      a.controller.editGoal(5000);
      a.controller.editCapacity(900);
      a.controller.setRequestsOpen(true);
      await w.wait(const Duration(seconds: 20));

      // Transactions work before the listener has the news.
      a.firestore.online();
      await w.wait(const Duration(seconds: 20));
      expect(await w.liveData(), other);

      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(seconds: 5));
      expect(a.stage, isNull);
      expect(a.container.read(storedSessionProvider), isNull,
          reason: 'Home offers no ended set to resume');
      expect(await w.liveData(), other);
      expect((await w.setData(id))!['endedAt'], began);
      expect(await w.listOf(id), ['cs_1']);
      expect(a.settled.last['sessionId'], id);
    });
  });

  group('the internet drops during a set', () {
    offlineTest(
        'the status follows Firestore, but not its first word from the cache',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.silence = null;
      await a.goLive();
      expect(a.stage!.health, PollHealth.ok);
      final b = await w.device('dev_b');
      a.firestore.offline();
      await a.firestore.hear(fromCache: true);
      await w.wait();
      expect(a.stage!.health, PollHealth.error);
      // Stripe answers, and that is not enough.
      await w.wait(const Duration(seconds: 20));
      expect(a.stage!.health, PollHealth.error);

      // The lease can be renewed before Firestore listens again, and until it
      // does no tip reaches this screen.
      a.firestore.deaf = true;
      a.firestore.online();
      await w.wait(const Duration(seconds: 20));
      expect(a.stage!.health, PollHealth.error);
      a.firestore.deaf = false;
      await a.firestore.hear(fromCache: false);
      await w.wait();
      expect(a.stage!.health, PollHealth.ok);

      // A follower whose listener has only spoken from the cache.
      b.firestore.offline();
      await b.join();
      await b.firestore.hear(fromCache: true);
      await w.wait();
      expect(b.stage!.health, isNot(PollHealth.error));
    });

    offlineTest(
        'a connection that goes silent shows after two failed renewals of the '
        'lease', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      await w.wait(const Duration(seconds: 10));
      a.firestore.silence = Completer<void>();
      await w.wait(const Duration(seconds: 30));
      expect(a.stage!.health, PollHealth.error);

      a.firestore.silence!.complete();
      a.firestore.silence = null;
      await w.wait(const Duration(seconds: 20));
      expect(a.stage!.health, PollHealth.ok);
    });

    offlineTest(
        'back online, the leader settles after a renewed lease, sends what was '
        'edited meanwhile, and a follower settles nothing', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      a.settled.clear();
      for (final device in [a, b]) {
        device.firestore.offline();
        await device.firestore.hear(fromCache: true);
      }
      a.controller.editGoal(5000);
      await a.firestore.hear(fromCache: true);
      await w.wait();
      expect(a.stage!.session.goalMinor, 5000,
          reason: 'the old value in the doc does not undo the edit');
      b.controller.setRequestsOpen(true);
      await w.wait(const Duration(seconds: 20));
      expect((await w.liveData())['goalMinor'], 10000);
      expect(a.settled, isEmpty);

      final lease = (await w.liveData())['leaderLeaseUntilMs'] as int;
      var leaseThen = 0;
      a.onSettle = (_) async {
        leaseThen = (await w.liveData())['leaderLeaseUntilMs'] as int;
        return {'more': false};
      };
      for (final device in [a, b]) {
        device.firestore.online();
        await device.firestore.hear(fromCache: false);
      }
      await w.wait(const Duration(seconds: 20));
      expect(a.settled, hasLength(1));
      expect(leaseThen, greaterThan(lease));
      expect(b.settled, isEmpty);
      final live = await w.liveData();
      expect(live['goalMinor'], 5000);
      expect((live['requests'] as Map)['open'], isTrue);
      expect(a.stage!.session.goalMinor, 5000);
      expect(b.stage!.session.goalMinor, 5000);
    });

    offlineTest(
        'the set hears the server again at once when Firestore itself would '
        'still wait', (w) async {
      final a = await w.device('dev_a');
      // The longest pause between two renewals.
      a.container
          .read(appStateProvider.notifier)
          .updateSettings((s) => s.copyWith(pollIntervalSec: 15));
      a.serverAnswers = true;
      await a.goLive();
      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(minutes: 5));
      expect(a.redials, 0, reason: 'never in a healthy set');

      a.serverAnswers = false;
      a.firestore.offline();
      a.firestore.deaf = true;
      await a.firestore.hear(fromCache: true);
      await w.wait(const Duration(minutes: 5));
      expect(a.redials, 0);
      expect(a.stage!.health, PollHealth.error);

      a.serverAnswers = true;
      a.firestore.online();
      final settled = a.settled.length;
      await w.wait(const Duration(seconds: 10));
      expect(a.redials, 1);
      expect(a.stage!.health, PollHealth.ok);
      expect(a.settled.length, settled + 1);
      await w.wait(const Duration(minutes: 5));
      expect(a.redials, 1);
    });

    /// [a] led a set with requests open, was cut off, and [b] took over.
    Future<Device> cutOff(OfflineWorld w) async {
      final a = await w.device('dev_a', realPublisher: true);
      final app = a.container.read(appStateProvider);
      unawaited(a.container.read(appStateProvider.notifier).updateBand(app.band
          .copyWith(songRequests: const SongRequestSettings(enabled: true))));
      await w.wait();
      await a.goLive();
      expect(a.saidOpen, [true]);
      a.firestore.offline();
      await a.firestore.hear(fromCache: true);
      await w.live.update({
        'leaderDeviceId': 'dev_b',
        'leaderLeaseUntilMs': inFuture(const Duration(seconds: 45)),
      });
      a.controller.setRequestsOpen(false);
      await w.wait(const Duration(seconds: 20));
      return a;
    }

    Future<void> back(OfflineWorld w, Device a) async {
      a.firestore.online();
      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(seconds: 30));
    }

    offlineTest('over a dead connection nobody can say who leads', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final set = a.stage!.session.id;
      Future<Object> ask() async {
        Object? answer;
        unawaited(whereSetIs(a.firestore, uid, set, deviceId: 'dev_a').then(
            (where) => answer = where,
            onError: (Object e) => answer = e));
        await w.wait(const Duration(seconds: 6));
        return answer!;
      }

      expect(await ask(), SetInAccount.ledHere);
      a.firestore.silence = Completer<void>();
      await w.live.update({'leaderDeviceId': 'dev_b'});
      expect(await ask(), isA<TimeoutException>());
      a.firestore.silence!.complete();
      a.firestore.silence = null;
      expect(await ask(), SetInAccount.ledElsewhere);
    });

    offlineTest(
        'over a dead connection nobody can say that no set runs in the account',
        (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      // Stopped, as this phone heard last.
      await w.live.update({'active': false});
      await a.firestore.hear(fromCache: false);
      await w.wait();
      a.firestore.silence = Completer<void>();
      // Another device goes live.
      await w.live.update({'active': true, 'leaderDeviceId': 'dev_b'});
      Object? answer;
      unawaited(a.container.read(setOnServerProvider)(uid).then(
          (set) => answer = 'active: ${set?.active}',
          onError: (Object e) => answer = e));
      await w.wait(kSetOnServerPatience + const Duration(seconds: 1));
      expect(answer, isA<TimeoutException>());
    });

    offlineTest('a former leader does not renew the lease of the new one',
        (w) async {
      final a = await cutOff(w);
      final lease = (await w.liveData())['leaderLeaseUntilMs'];
      await back(w, a);

      final live = await w.liveData();
      expect(live['leaderDeviceId'], 'dev_b');
      expect(live['leaderLeaseUntilMs'], lease);
      expect((live['requests'] as Map)['open'], isFalse,
          reason: 'the new leader hears of the pause and tells the page');
      expect(a.saidOpen, [true]);
      expect(a.stage!.health, PollHealth.ok);
    });

    offlineTest(
        'a former leader that is left alone leads again, and its offline pause '
        'reaches the fan page', (w) async {
      final a = await cutOff(w);
      await back(w, a);
      expect(a.saidOpen, [true]);
      final settled = a.settled.length;

      // The other device is gone, and its lease runs out.
      await w.live.update({
        'leaderLeaseUntilMs': inFuture(-const Duration(minutes: 3)),
      });
      await w.wait(const Duration(seconds: 20));

      final live = await w.liveData();
      expect(live['leaderDeviceId'], 'dev_a');
      expect(live['leaderLeaseUntilMs'], greaterThan(inFuture(Duration.zero)));
      expect(a.saidOpen, [true, false]);
      expect(a.settled.length, settled + 1,
          reason: 'nobody led for a while: once, not with every renewal');
    });

    offlineTest(
        'a former leader tells the fan page of its own presses, not of those on '
        'the new one', (w) async {
      final a = await cutOff(w);
      await back(w, a);
      final live = await w.liveData();
      a.saidOpen.clear();

      Future<void> pressOnB(bool open) async {
        await w.live.update({
          'requests': {...live['requests'] as Map, 'open': open},
        });
        await w.wait();
        expect(a.stage!.session.requestsOpen, open);
      }

      await pressOnB(true);
      await pressOnB(false);
      await w.wait(const Duration(seconds: 20));
      expect(a.saidOpen, isEmpty);

      a.controller.setRequestsOpen(true);
      await w.wait();
      expect(a.saidOpen, [true]);
      expect((await w.liveData())['leaderDeviceId'], 'dev_b');

      // It leads again, and passes on what it hears.
      await w.live.update({
        'leaderLeaseUntilMs': inFuture(-const Duration(minutes: 3)),
      });
      await w.wait(const Duration(seconds: 20));
      a.saidOpen.clear();
      await pressOnB(false);
      expect(a.saidOpen, [false]);
    });

    offlineTest(
        'a former leader that leads again without hearing of it tells the fan '
        'page with the next renewal', (w) async {
      final a = await cutOff(w);
      await back(w, a);
      a.firestore.loseLeads = 1;
      await w.live.update({
        'leaderLeaseUntilMs': inFuture(-const Duration(minutes: 3)),
      });
      await w.wait(const Duration(seconds: 40));

      expect(a.firestore.loseLeads, 0);
      expect((await w.liveData())['leaderDeviceId'], 'dev_a');
      expect(a.saidOpen, [true, false]);
      await w.wait(const Duration(minutes: 1));
      expect(a.saidOpen, [true, false], reason: 'once');
    });

    offlineTest('so does a set started without internet, until it ends',
        (w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await a.goLive();
      a.serverAnswers = true;
      await w.wait(const Duration(seconds: 4));
      expect(a.redials, 1);
      await a.stop();
      final then = a.redials;
      await w.wait(const Duration(minutes: 5));
      expect(a.redials, then);
    });

    offlineTest(
        'a lease that cannot be renewed while the listener works is shown once, '
        'and Firestore is not cut off again and again', (w) async {
      final a = await w.device('dev_a');
      a.serverAnswers = true;
      await a.goLive();
      await a.firestore.hear(fromCache: false);
      await w.wait();
      final seen = <PollHealth>[];
      a.container.listen(liveSessionProvider.select((s) => s!.health),
          (_, health) => seen.add(health));
      a.firestore.offline();
      await w.wait(const Duration(minutes: 5));
      expect(seen, [PollHealth.error]);
      expect(a.redials, inInclusiveRange(1, 8));

      a.firestore.online();
      await w.wait(const Duration(seconds: 20));
      expect(seen, [PollHealth.error, PollHealth.ok]);
    });

    offlineTest(
        'opening the app shows no warning, and neither does the answer from the '
        'cache that comes with a redial', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      await a.firestore.hear(fromCache: false);
      await w.wait();
      final seen = <PollHealth>[];
      a.container.listen(liveSessionProvider.select((s) => s!.health),
          (_, health) => seen.add(health));

      leaveApp(w.tester);
      await a.firestore.hear(fromCache: true);
      await w.wait(const Duration(seconds: 30));
      openApp(w.tester);
      await w.wait(const Duration(seconds: 1));
      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(seconds: 20));
      expect(seen, isEmpty);

      // An outage that is still there is shown.
      leaveApp(w.tester);
      a.firestore.offline();
      await a.firestore.hear(fromCache: true);
      await w.wait(const Duration(seconds: 30));
      openApp(w.tester);
      await w.wait(const Duration(seconds: 9));
      expect(seen, [PollHealth.error]);

      // After the redial Firestore answers from the cache once more.
      a.firestore.deaf = true;
      a.serverAnswers = true;
      a.firestore.online();
      final redials = a.redials;
      await w.wait(FirestoreRedialer.every);
      expect(a.redials, redials + 1);
      await a.firestore.hear(fromCache: true);
      await w.wait();
      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(seconds: 20));
      expect(seen, [PollHealth.error, PollHealth.ok]);
    });

    offlineTest('a settle that fails is tried again', (w) async {
      final a = await w.device('dev_a');
      a.onSettle = (_) => throw Exception('no answer');
      await a.goLive();
      expect(a.settled, hasLength(1));
      await w.wait(const Duration(seconds: 20));
      expect(a.settled, hasLength(1), reason: 'not with every renewal');
      a.onSettle = (_) async => {'more': false};
      await w.wait(const Duration(seconds: 60));
      expect(a.settled, hasLength(2));
      expect(a.stage!.health, PollHealth.ok);
    });
  });
}
