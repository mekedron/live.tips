import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/widgets/live_session_banner.dart';

import 'helpers.dart';
import 'offline_world.dart';

const _retry = Duration(seconds: 32);

final _start = DateTime.now().subtract(const Duration(hours: 1));
DateTime _after(int minutes) => _start.add(Duration(minutes: minutes));

/// A set that began an hour ago and was stopped here after [minutes].
StoppedSet _stopped(
  int minutes, {
  List<Tip> tips = const [],
  bool led = true,
  bool serverKeepsCards = false,
  String account = uid,
  String bandId = band,
}) =>
    StoppedSet(
      uid: account,
      bandId: bandId,
      led: led,
      serverKeepsCards: serverKeepsCards,
      session: LiveSession(
        id: 'ses_1',
        startedAt: _start,
        endedAt: _after(minutes),
        currency: 'usd',
        goalMinor: 1000,
        tips: tips,
      )..applyRollovers(),
    );

final _forget = FutureProvider.family<void, String>(
    (ref, account) => forgetAccountBands(ref, account, const []));

void main() {
  SetSettler settlerOf(Device d) => d.container.read(setSettlerProvider);

  /// `live/current` of the set `ses_1`.
  Future<void> running(OfflineWorld w, String device,
          {bool active = true, bool alive = true, int? endedAtMs}) =>
      w.live.set({
        'active': active,
        'bandId': band,
        'sessionId': 'ses_1',
        'startedAtMs': _start.millisecondsSinceEpoch,
        'leaderDeviceId': device,
        'leaderLeaseUntilMs': DateTime.now()
            .add(Duration(minutes: alive ? 1 : -30))
            .millisecondsSinceEpoch,
        'endedAtMs': ?endedAtMs,
      });

  Future<void> skeleton(OfflineWorld w,
          {DateTime? end, List<Tip> tips = const []}) =>
      w.setDoc('ses_1').set({
        ...LiveSession(
          id: 'ses_1',
          startedAt: _start,
          endedAt: end,
          currency: 'usd',
          goalMinor: 1000,
          tips: tips,
        ).toJson(),
        'updatedAtMs': 1,
      });

  group('a stop', () {
    offlineTest(
        'without internet is finished later, also after a restart, and Home '
        'does not offer to join the set meanwhile', (w) async {
      for (final restart in [false, true]) {
        var a = await w.device('dev_a');
        await a.goLive();
        final id = a.stage!.session.id;
        a.stripe.next.add(card('cs_$restart'));
        await w.wait(const Duration(seconds: 10));
        a.firestore.offline();
        a.settled.clear();

        final summary = await a.stop();
        expect(summary!.totalMinor, 500);
        expect(a.stage, isNull);
        expect(a.store.readActiveSession(band), isNull);
        expect(a.store.readStoppedSets().single.session.id, id);
        expect((await w.liveData())['active'], isTrue);
        expect(a.settled, isEmpty);
        await _showBanner(w, a, shown: false);

        if (restart) {
          a = await a.restart('dev_a');
          a.firestore.offline();
          await _showBanner(w, a, shown: false);
          unawaited(settlerOf(a).run());
          await w.wait();
          expect(a.store.readStoppedSets(), hasLength(1));
        }
        Map<String, dynamic>? setThen;
        a.onSettle = (_) async {
          setThen = await w.setData(id);
          return {'more': a.settled.length == 1};
        };
        a.firestore.online();
        await w.wait(_retry);

        expect((await w.liveData())['active'], isFalse);
        expect((await w.liveData())['endedAtMs'],
            summary.endedAt!.millisecondsSinceEpoch);
        expect(await w.listOf(id), ['cs_$restart']);
        expect(a.settled, hasLength(2), reason: 'again while there is more');
        expect(a.settled.first['sessionId'], id);
        expect(a.settled.first['bandId'], band);
        expect(a.settled.first['deviceNowMs'], isA<int>());
        expect(setThen!['endedAt'], isNotNull,
            reason: 'the server reads the end from there');
        expect(a.store.readStoppedSets(), isEmpty);
        expect(a.container.read(stoppedSetsProvider), isEmpty);
        a.close();
      }
    });

    offlineTest('counts at once for signing out and a new profile, and not for '
        'deleting', (w) async {
      final a = await w.device('dev_a');
      a.container.listen(activeSessionProvider, (_, _) {});
      final app = a.container.read(appStateProvider.notifier);
      await a.goLive();
      expect(app.accountActionBlockAfterStop, AccountActionBlock.localSession);
      a.firestore.offline();
      await a.stop();
      expect(app.accountActionBlockAfterStop, isNull);
      expect(app.accountActionBlock, AccountActionBlock.remoteSession);

      // A set of another device still refuses.
      await w.live.update({'sessionId': 'ses_other'});
      await w.wait();
      expect(app.accountActionBlockAfterStop, AccountActionBlock.remoteSession);
    });

    offlineTest('leaves nothing behind when the artist signs out during it',
        (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      a.firestore.silence = Completer<void>();
      unawaited(a.controller.stop());
      await w.wait(const Duration(seconds: 1));
      expect(a.store.readStoppedSets(), hasLength(1));
      await a.container.read(_forget(uid).future);
      expect(a.store.readStoppedSets(), isEmpty);
      await w.wait(const Duration(seconds: 15));
      expect(a.store.readStoppedSets(), isEmpty);
      expect(a.store.readActiveSession(band), isNull);
    });

    offlineTest('with internet takes the same way, at once', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      a.settled.clear();
      // Stored by the server a moment before and after Stop.
      final tips = w.setDoc(id).collection('tips');
      final before = fanTip('relay_in', at: a.stage!.session.startedAt);
      final after = fanTip('relay_out',
          at: DateTime.now().add(const Duration(minutes: 1)));
      // It is stored when this device no longer listens to the set.
      final stop = a.controller.stop();
      unawaited(tips.doc(before.id).set(before.toJson()));
      unawaited(tips.doc(after.id).set(after.toJson()));
      await w.wait(OfflineWorld.second);
      expect((await stop)!.tips.map((t) => t.id), ['relay_in']);
      expect(await w.listOf(id), ['relay_in']);
      expect((await w.liveData())['active'], isFalse);
      expect(a.settled.single['sessionId'], id);
      expect(a.store.readStoppedSets(), isEmpty);
    });

    offlineTest('on a second screen ends the set for everybody', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      await b.stop();
      expect((await w.liveData())['active'], isFalse);
      expect(a.stage, isNull);
      expect(a.store.readStoppedSets(), isEmpty);
    });

    offlineTest('for a sign-out leaves nothing on the device', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      await a.controller.stop(durable: true);
      await w.wait();
      expect(a.prefs.values.keys.where((k) => k.contains(id)), isEmpty);
      expect((await w.setData(id))!['endedAt'], isNotNull);
    });
  });

  group('a stop without internet while another device leads', () {
    /// B has joined the set of A, and is stopped when it has no internet.
    Future<(Device, Device, String)> stoppedOnB(OfflineWorld w,
        {required bool aIsClosed}) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      final b = await w.device('dev_b');
      await b.join();
      if (aIsClosed) a.close();
      b.firestore.offline();
      await b.stop();
      return (a, b, id);
    }

    /// Nobody has shown up again.
    Future<void> timeRunsOut(OfflineWorld w) async {
      await w.live.update({'leaderLeaseUntilMs': 1});
      await w.wait(_retry);
    }

    for (final restart in [false, true]) {
      offlineTest(
          'ends the set when that one was closed before'
          '${restart ? ', also after a restart' : ''}', (w) async {
        var (_, b, id) = await stoppedOnB(w, aIsClosed: true);
        final end = b.store.readStoppedSets().single.session.endedAt!;
        b.firestore.online();
        await w.wait(_retry);
        expect((await w.liveData())['active'], isTrue,
            reason: 'nobody knows yet whether it is still there');
        expect(b.store.readStoppedSets(), hasLength(1));
        if (restart) {
          b = await b.restart('dev_b');
          unawaited(settlerOf(b).run());
        }
        await timeRunsOut(w);
        expect((await w.liveData())['active'], isFalse);
        expect((await w.setData(id))!['endedAt'], end.millisecondsSinceEpoch);
        expect(b.store.readStoppedSets(), isEmpty);
      });
    }

    offlineTest('leaves the set alone when that one still plays it', (w) async {
      final (a, b, id) = await stoppedOnB(w, aIsClosed: false);
      b.firestore.online();
      await w.wait(_retry * 2);
      expect(b.store.readStoppedSets(), isEmpty);
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData(id))!['endedAt'], isNull);
      expect(a.stage!.session.id, id);
    });

    offlineTest('leaves the set alone when that one played it long after the '
        'stop', (w) async {
      final (_, b, _) = await stoppedOnB(w, aIsClosed: true);
      await w.live.update({
        'leaderLeaseUntilMs': DateTime.now()
            .add(const Duration(minutes: 2))
            .millisecondsSinceEpoch,
      });
      b.firestore.online();
      await w.wait(_retry);
      expect(b.store.readStoppedSets(), isEmpty);
      expect((await w.liveData())['active'], isTrue);
    });

    offlineTest('"Join" leads back into the set meanwhile, and its "Stop" to a '
        'new one at once', (w) async {
      final (_, b, id) = await stoppedOnB(w, aIsClosed: true);
      b.firestore.online();
      await w.wait(_retry);
      expect(b.container.read(leftSetsProvider), isEmpty,
          reason: 'the bar with "Join" is there');
      await b.join();
      expect(b.stage!.session.id, id);
      expect(b.store.readStoppedSets(), isEmpty);
      await timeRunsOut(w);
      expect(b.stage!.session.id, id);
      expect((await w.liveData())['active'], isTrue);

      await b.stop();
      expect((await w.liveData())['active'], isFalse);
      await b.goLive();
      expect(b.stage!.session.id, isNot(id));
    });
  });

  group('a new set, begun without internet after a stop without internet', () {
    /// B has joined the set of A, stops it without internet and goes live.
    Future<(Device, Device, String)> newSetOnB(OfflineWorld w,
        {required bool aIsClosed}) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final old = a.stage!.session.id;
      final b = await w.device('dev_b');
      await b.join();
      if (aIsClosed) a.close();
      b.firestore.offline();
      await b.stop();
      await b.goLive();
      return (a, b, old);
    }

    offlineTest('goes on when the leading device was closed, and is in the '
        'account once the old set is over', (w) async {
      final (_, b, old) = await newSetOnB(w, aIsClosed: true);
      final end = b.store.readStoppedSets().single.session.endedAt!;
      final id = b.stage!.session.id;
      b.firestore.online();
      await w.wait(const Duration(minutes: 1));
      expect(b.stage?.session.id, id);
      expect((await w.liveData())['sessionId'], old,
          reason: 'nobody knows yet whether A is still there');

      await w.live.update({'leaderLeaseUntilMs': 1});
      await w.wait(const Duration(seconds: 10));
      final live = await w.liveData();
      expect(live['sessionId'], id);
      expect(live['active'], isTrue);
      expect(live['leaderDeviceId'], 'dev_b');
      expect((await w.setData(old))!['endedAt'], end.millisecondsSinceEpoch);
      b.stripe.next.add(card('cs_new'));
      await w.wait(const Duration(seconds: 10));
      expect(b.stage!.session.tips.single.id, 'cs_new');
      expect(b.stage!.health, PollHealth.ok);

      await b.stop();
      expect((await w.liveData())['active'], isFalse);
      expect(await w.listOf(id), ['cs_new']);
    });

    offlineTest('ends when the other device still plays the old one', (w) async {
      final (a, b, old) = await newSetOnB(w, aIsClosed: false);
      b.firestore.online();
      await w.wait(const Duration(seconds: 30));
      expect(b.stage, isNull);
      expect(a.stage!.session.id, old);
      expect((await w.liveData())['sessionId'], old);
      expect((await w.setData(old))!['endedAt'], isNull);
    });
  });

  /// `settleSet`, for the tips of fans. A tip in the general list has the time
  /// it was paid as its mark.
  Future<Map<String, dynamic>> settle(
      OfflineWorld w, Map<String, dynamic> args) async {
    final doc = w.setDoc(args['sessionId'] as String);
    final all = w.db.collection('users/$uid/bands/$band/relayTips');
    final set = (await doc.get()).data()!;
    final live = await w.liveData();
    final end = live['active'] == true && live['sessionId'] == doc.id
        ? null
        : set['endedAt'] as int?;
    if (end == null) return {'more': false};
    final listed = [...set['tips'] as List];
    for (final tip in (await all.get()).docs) {
      final data = {...tip.data()};
      final paid = data.remove('unassignedAtMs') as int?;
      if (paid == null || paid < (set['startedAt'] as int) || paid > end) {
        continue;
      }
      await doc.collection('tips').doc(tip.id).set(data);
      await tip.reference.update({'unassignedAtMs': FieldValue.delete()});
      listed.add(data);
    }
    for (final tip in (await doc.collection('tips').get()).docs) {
      if (listed.any((t) => (t as Map)['id'] == tip.id)) continue;
      final paid = tip.data()['createdAt'] as int;
      if (paid <= end) {
        listed.add(tip.data());
      } else {
        await tip.reference.delete();
        await all.doc(tip.id).set({...tip.data(), 'unassignedAtMs': paid});
      }
    }
    await doc.update({'tips': listed});
    return {'more': false};
  }

  Future<List<String>> alone(OfflineWorld w) async => [
        for (final tip in (await w.db
                .collection('users/$uid/bands/$band/relayTips')
                .where('unassignedAtMs', isGreaterThan: 0)
                .get())
            .docs)
          tip.id,
      ];

  group('a new set, begun and stopped before the old one is over', () {
    /// B stops the set of A without internet, plays a short one and stops that,
    /// too. For the server the old one still ran when a fan paid.
    Future<(Device, String, String)> shortSet(OfflineWorld w,
        {required bool aIsClosed}) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final old = a.stage!.session.id;
      final b = await w.device('dev_b');
      b.onSettle = (args) => settle(w, args);
      await b.join();
      if (aIsClosed) a.close();
      b.firestore.offline();
      await b.stop();
      await b.goLive();
      final id = b.stage!.session.id;
      final tip = fanTip('relay_1', at: b.stage!.session.startedAt);
      await w.setDoc(old).collection('tips').doc(tip.id).set(tip.toJson());
      await b.stop();
      b.firestore.online();
      await w.wait(_retry);
      expect((await w.setData(id))!['endedAt'], isNotNull,
          reason: 'the set itself does not wait');
      return (b, old, id);
    }

    for (final restart in [false, true]) {
      offlineTest(
          'has the tips paid during it once the old one is over'
          '${restart ? ', also after a restart' : ''}', (w) async {
        var (b, old, id) = await shortSet(w, aIsClosed: true);
        expect(b.store.readStoppedSets(), hasLength(2));
        if (restart) {
          b = await b.restart('dev_b');
          b.onSettle = (args) => settle(w, args);
        }
        await w.live.update({'leaderLeaseUntilMs': 1});
        unawaited(settlerOf(b).run());
        await w.wait(_retry);
        expect(await w.listOf(id), ['relay_1']);
        expect(await w.listOf(old), isEmpty);
        expect(await alone(w), isEmpty);
        expect(b.store.readStoppedSets(), isEmpty);
      });
    }

    offlineTest('waits no longer when the old one plays on', (w) async {
      final (b, old, _) = await shortSet(w, aIsClosed: false);
      await w.wait(_retry);
      expect(b.store.readStoppedSets(), isEmpty);
      expect((await w.liveData())['sessionId'], old);
      expect((await w.liveData())['active'], isTrue);
      final settled = b.settled.length;
      await w.wait(_retry * 2);
      expect(b.settled, hasLength(settled));
    });

    offlineTest('waits only for a set of its own profile', (w) async {
      final a = await w.device('dev_a');
      await w.db
          .doc('users/$uid/bands/band_2')
          .set({'name': 'Second', 'createdAtMs': 2});
      await skeleton(w);
      await running(w, 'dev_other');
      final settler = settlerOf(a);
      await settler.add(_stopped(60, led: false));
      await settler.add(StoppedSet(
        uid: uid,
        bandId: 'band_2',
        led: true,
        serverKeepsCards: false,
        session: LiveSession(
          id: 'ses_2',
          startedAt: _after(60),
          endedAt: _after(61),
          currency: 'usd',
          goalMinor: 1000,
        ),
      ));
      await w.wait(OfflineWorld.second);
      expect(a.store.readStoppedSets().map((set) => set.session.id), ['ses_1']);
    });
  });

  group('a new set after "Discard" without internet has the tips paid during it, '
      'and those from before stay on their own', () {
    for (final others in [false, true]) {
      for (final short in [true, false]) {
        offlineTest(
            '${others ? 'two devices' : 'one device'}, '
            '${short ? 'stopped before the old one is over' : 'played on'}',
            (w) async {
          final a = await w.device('dev_a');
          await a.goLive();
          final old = a.stage!.session.id;
          var b = a;
          if (others) {
            b = await w.device('dev_b');
            await b.join();
            a.close();
          }
          Future<void> pays(String id) => w
              .setDoc(old)
              .collection('tips')
              .doc(id)
              .set(fanTip(id).toJson());
          await pays('relay_before');
          await w.wait();
          b = await b.restart(others ? 'dev_b' : 'dev_a', offline: true);
          b.onSettle = (args) => settle(w, args);
          await b.controller.discardStored();
          await w.wait(OfflineWorld.second);
          await b.goLive();
          final id = b.stage!.session.id;
          await pays('relay_during');
          await w.wait(OfflineWorld.second);
          if (short) await b.stop();

          b.firestore.online();
          await w.wait(_retry);
          // The time of the device that was closed runs out.
          if (others) {
            await w.live.update({
              'leaderLeaseUntilMs': 1,
              'watchers.dev_a': FieldValue.delete(),
            });
          }
          unawaited(settlerOf(b).run());
          await w.wait(_retry * 2);
          if (!short) await b.stop();
          await w.wait(_retry * 2);

          expect(await w.listOf(id), ['relay_during']);
          expect(await alone(w), isEmpty);
          final single = await w.db
              .collection('users/$uid/bands/$band/relayTips')
              .get();
          expect([for (final tip in single.docs) tip.id],
              contains('relay_before'));
          expect(b.store.readStoppedSets(), isEmpty);
        });
      }
    }
  });

  group('a set that waits', () {
    offlineTest('and plays on elsewhere is left alone', (w) async {
      final a = await w.device('dev_a');
      await running(w, 'dev_b');
      await skeleton(w);
      final live = await w.liveData();
      final doc = await w.setData('ses_1');
      await settlerOf(a).add(_stopped(5, tips: [card('cs_1', at: _after(1))]));
      await w.wait();
      expect(await w.liveData(), live);
      expect(await w.setData('ses_1'), doc);
      expect(a.settled, isEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
    });

    offlineTest('is ended when the other device is long gone', (w) async {
      final a = await w.device('dev_a');
      await running(w, 'dev_b', alive: false);
      await skeleton(w);
      await settlerOf(a).add(_stopped(5));
      await w.wait();
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData('ses_1'))!['endedAt'],
          _after(5).millisecondsSinceEpoch);
    });

    offlineTest(
        'and has an end already keeps it and its list; tips only this device '
        'knows go into the collection', (w) async {
      final a = await w.device('dev_a');
      final end = _after(5).millisecondsSinceEpoch;
      await running(w, 'dev_b', active: false, endedAtMs: end);
      await skeleton(w, end: _after(5), tips: [card('cs_old', at: _after(1))]);
      final doc = await w.setData('ses_1');
      await settlerOf(a).add(_stopped(9, led: false, tips: [
        card('cs_mine', at: _after(2)),
        card('cs_late', at: _after(7)),
        fanTip('relay_moved', at: _after(3)),
      ]));
      await w.wait();
      expect(await w.setData('ses_1'), doc);
      final there = await w.setDoc('ses_1').collection('tips').get();
      expect(there.docs.map((d) => d.id), ['cs_mine'],
          reason: 'what the server writes and is not there, it moved');
      expect(a.settled, hasLength(1));

      // With a webhook the server is the one to write card tips, too.
      await there.docs.single.reference.delete();
      await settlerOf(a).add(_stopped(9,
          led: false,
          serverKeepsCards: true,
          tips: [card('cs_mine', at: _after(2))]));
      await w.wait();
      expect((await w.setDoc('ses_1').collection('tips').get()).docs, isEmpty);
    });

    offlineTest(
        'and was led here until a later Stop gets that end; the tips of the '
        'earlier list stay, and the server settles only then', (w) async {
      final a = await w.device('dev_a');
      await running(w, 'dev_a',
          active: false, endedAtMs: _after(5).millisecondsSinceEpoch);
      await skeleton(w, end: _after(5), tips: [card('cs_old', at: _after(1))]);
      Object? endThen;
      a.onSettle = (_) async {
        endThen = (await w.setData('ses_1'))!['endedAt'];
        return {'more': false};
      };
      await settlerOf(a).add(_stopped(9, tips: [
        card('cs_late', at: _after(7), amount: 1200),
      ]));
      await w.wait();
      expect(await w.listOf('ses_1'), unorderedEquals(['cs_old', 'cs_late']));
      final doc = (await w.setData('ses_1'))!;
      expect(doc['endedAt'], _after(9).millisecondsSinceEpoch);
      expect(doc['bankedJars'], 1);
      expect((await w.liveData())['endedAtMs'],
          _after(9).millisecondsSinceEpoch);
      expect(endThen, _after(9).millisecondsSinceEpoch);

      // Not when another device had taken the set over and ended it.
      await running(w, 'dev_b',
          active: false, endedAtMs: _after(5).millisecondsSinceEpoch);
      await skeleton(w, end: _after(5));
      await settlerOf(a).add(_stopped(9));
      await w.wait();
      expect((await w.setData('ses_1'))!['endedAt'],
          _after(5).millisecondsSinceEpoch);
    });

    offlineTest('and was followed by another set ends where that one began',
        (w) async {
      final a = await w.device('dev_a');
      await w.live.set({
        'active': true,
        'bandId': band,
        'sessionId': 'ses_2',
        'startedAtMs': _after(6).millisecondsSinceEpoch,
        'leaderDeviceId': 'dev_b',
        'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch,
      });
      final live = await w.liveData();
      await skeleton(w);
      await settlerOf(a).add(_stopped(9, tips: [
        card('cs_1', at: _after(2)),
        card('cs_2', at: _after(7)),
      ]));
      await w.wait();
      expect(await w.liveData(), live);
      expect((await w.setData('ses_1'))!['endedAt'],
          _after(6).millisecondsSinceEpoch);
      expect(await w.listOf('ses_1'), ['cs_1']);

      // An end that is there may be the one of a device that took over.
      await skeleton(w, end: _after(5), tips: [card('cs_1', at: _after(2))]);
      await settlerOf(a).add(_stopped(9));
      await w.wait();
      expect((await w.setData('ses_1'))!['endedAt'],
          _after(5).millisecondsSinceEpoch);
    });

    offlineTest('goes with its band, writing nothing', (w) async {
      final a = await w.device('dev_a');
      await settlerOf(a).add(_stopped(5));
      await w.wait();
      expect(await w.setData('ses_1'), isNotNull);

      await settlerOf(a)
          .add(_stopped(5, bandId: 'band_gone', tips: [card('cs_1')]));
      await w.wait();
      final gone = w.db.doc('users/$uid/bands/band_gone/sessions/ses_1');
      expect((await gone.get()).exists, isFalse);
      expect(a.store.readStoppedSets(), isEmpty);
      expect(a.settled, hasLength(1));
    });

    offlineTest('of another account waits for that account', (w) async {
      final a = await w.device('dev_a');
      await settlerOf(a).add(_stopped(5, account: 'uid_other'));
      await w.wait(_retry);
      expect(a.firestore.transactions, 0);
      expect(a.settled, isEmpty);
      expect(await w.setData('ses_1'), isNull);
      expect(a.store.readStoppedSets(), hasLength(1));
    });

    offlineTest(
        'is deleted with its account, also while it is being finished, and '
        'then writes nothing', (w) async {
      final a = await w.device('dev_a');
      final silence = a.firestore.silence = Completer<void>();
      await settlerOf(a).add(_stopped(5));
      final other = _stopped(5, account: 'uid_other');
      await settlerOf(a).add(other);
      await w.wait();
      expect(a.firestore.transactions, 1);
      await a.container.read(_forget(uid).future);
      expect(a.store.readStoppedSets().single.uid, 'uid_other');
      a.firestore.silence = null;
      silence.complete();
      await w.wait();
      expect(await w.setData('ses_1'), isNull);
      expect(a.settled, isEmpty);
    });
  });

  group('settleSet says', () {
    for (final (code, kept) in [
      ('unavailable', true),
      ('deadline-exceeded', true),
      ('aborted', true),
      ('resource-exhausted', true),
      ('internal', true),
      ('permission-denied', false),
      ('unauthenticated', false),
      ('failed-precondition', false),
      ('not-found', false),
    ]) {
      offlineTest('$code: the set ${kept ? 'stays for later' : 'goes'}, with '
          'its list written', (w) async {
        final a = await w.device('dev_a');
        a.onSettle = (_) => throw FakeFunctionsException(code);
        await settlerOf(a).add(_stopped(5, tips: [
          card('cs_1', at: _after(1)),
        ]));
        await w.wait();
        expect(await w.listOf('ses_1'), ['cs_1']);
        expect(a.store.readStoppedSets(), hasLength(kept ? 1 : 0));
        if (!kept) return;
        a.onSettle = (_) async => {'more': false};
        await w.wait(_retry);
        expect(a.settled, hasLength(2));
        expect(a.store.readStoppedSets(), isEmpty);
      });
    }

    offlineTest('nothing, because Firestore refuses: the set goes', (w) async {
      final a = await w.device('dev_a');
      a.firestore.refuse = firestoreError('permission-denied');
      await settlerOf(a).add(_stopped(5));
      await w.wait();
      expect(a.settled, isEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
    });
  });

  group('the sign-in ended during the set', () {
    Future<(Device, String)> stopped(OfflineWorld w) async {
      w.others[uid] = w.db;
      w.onSettleOther = (_, _) async => {'more': false};
      final a = await w.device('dev_a');
      w.others[uid] = a.firestore;
      await a.goLive();
      final id = a.stage!.session.id;
      a.stripe.next.add(card('cs_1'));
      await w.wait(const Duration(seconds: 10));
      expect(a.stage!.session.totalMinor, 500);
      w.ended.add(uid);
      a.firestore.refuse = firestoreError('permission-denied');
      await a.stop();
      await w.wait(_retry);
      expect((await w.liveData())['active'], isTrue);
      expect(a.store.readStoppedSets(), hasLength(1));
      return (a, id);
    }

    Future<void> signInAgain(OfflineWorld w, Device a) async {
      w.ended.clear();
      a.firestore.online();
      unawaited(settlerOf(a).run());
      await w.wait();
    }

    offlineTest('a set stopped then is over after the next one', (w) async {
      final (a, id) = await stopped(w);
      expect(a.container.read(stoppedSetsProvider), {id});
      await signInAgain(w, a);
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!['endedAt'], isNotNull);
      expect(await w.listOf(id), ['cs_1']);
    });

    offlineTest('but not when it runs on another device', (w) async {
      final (a, id) = await stopped(w);
      await w.live.update({
        'leaderDeviceId': 'dev_b',
        'leaderLeaseUntilMs': DateTime.now()
            .add(const Duration(seconds: 45))
            .millisecondsSinceEpoch,
      });
      await signInAgain(w, a);
      await w.live.update({'leaderLeaseUntilMs': FieldValue.increment(4000)});
      await w.wait(_retry);
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData(id))!['endedAt'], isNull);
      expect(a.store.readStoppedSets(), isEmpty);
    });
  });
}

Future<void> _showBanner(OfflineWorld w, Device a, {required bool shown}) async {
  await w.tester.pumpWidget(UncontrolledProviderScope(
    container: a.container,
    child: MaterialApp(
      theme: buildLightTheme(),
      localizationsDelegates: kTestL10nDelegates,
      home: const Scaffold(body: LiveSessionBanner()),
    ),
  ));
  await w.wait();
  expect(find.byType(TextButton), shown ? findsOneWidget : findsNothing);
  if (!shown) {
    // It is this rule that hides it.
    final sets = a.store.readStoppedSets();
    for (final set in sets) {
      await a.store.removeStoppedSet(set.uid, set.session.id);
    }
    a.container.read(stoppedSetsProvider.notifier).refresh();
    await w.wait();
    expect(find.byType(TextButton), findsOneWidget);
    for (final set in sets) {
      await a.store.saveStoppedSet(set);
    }
    a.container.read(stoppedSetsProvider.notifier).refresh();
  }
  await w.tester.pumpWidget(const SizedBox());
}
