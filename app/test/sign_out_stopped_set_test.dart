import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/live_session_banner.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// "Stop", then "Sign out" before the account has heard of the end.

const _notePrefix = 'set_to_end_v1_';

final _start = DateTime.now().subtract(const Duration(hours: 1));
DateTime _after(int minutes) => _start.add(Duration(minutes: minutes));

Tip _fromMarja(String id, DateTime at) => Tip(
      id: id,
      amountMinor: 500,
      currency: 'usd',
      createdAt: at,
      livemode: false,
      name: 'Marja',
      message: 'Encore!',
      songId: 'sng_a',
      songTitle: 'Wonderwall',
    );

void main() {
  SetSettler settlerOf(Device d) => d.container.read(setSettlerProvider);

  Map<String, dynamic>? noteOf(Device d) {
    final keys = d.prefs.values.keys.where((k) => k.startsWith(_notePrefix));
    return keys.isEmpty
        ? null
        : jsonDecode(d.prefs.values[keys.single]! as String)
            as Map<String, dynamic>;
  }

  /// Nothing a fan wrote or paid is in the device's storage.
  void expectNoFans(Device d) {
    final all = jsonEncode(d.prefs.values);
    for (final word in ['Marja', 'Encore!', 'Wonderwall', 'cs_1']) {
      expect(all, isNot(contains(word)));
    }
    expect(d.store.readStoppedSets(), isEmpty);
  }

  /// Signs out, and says how many seconds it took.
  /// [after] so many of them, [then] happens.
  Future<int> signOut(OfflineWorld w, Device d,
      {int after = 0, void Function()? then}) async {
    var done = false;
    unawaited(d.container.read(signOutProvider)().then((_) => done = true));
    await w.wait();
    var seconds = 0;
    while (!done && seconds < 30) {
      if (seconds == after) then?.call();
      await w.wait(OfflineWorld.second);
      seconds++;
    }
    expect(done, isTrue, reason: 'the sign-out never came back');
    await w.wait();
    expect(d.container.read(authControllerProvider).user, isNull);
    return seconds;
  }

  /// The artist signs in to the same account again.
  Future<Device> signInAgain(OfflineWorld w, Device d) =>
      d.restart('dev_a');

  /// A set with one card tip that only this device knows, stopped without
  /// internet.
  Future<(Device, LiveSession)> stopOffline(OfflineWorld w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    a.stripe.next.add(_fromMarja('cs_1', DateTime.now()));
    await w.wait(const Duration(seconds: 10));
    a.firestore.offline();
    final session = (await a.stop())!;
    a.settled.clear();
    return (a, session);
  }

  Future<void> running(OfflineWorld w, String device, {bool alive = true}) =>
      w.live.set({
        'active': true,
        'bandId': band,
        'sessionId': 'ses_1',
        'startedAtMs': _start.millisecondsSinceEpoch,
        'leaderDeviceId': device,
        'leaderLeaseUntilMs': DateTime.now()
            .add(Duration(minutes: alive ? 1 : -30))
            .millisecondsSinceEpoch,
      });

  LiveSession session({DateTime? end, List<String> tips = const []}) =>
      LiveSession(
        id: 'ses_1',
        startedAt: _start,
        endedAt: end,
        currency: 'usd',
        goalMinor: 1000,
        tips: [for (final id in tips) _fromMarja(id, _after(1))],
      );

  /// Signs out without internet while the set `ses_1`, stopped here after ten
  /// minutes, waits.
  Future<Device> leftBehind(OfflineWorld w,
      {bool led = true, List<String> tips = const []}) async {
    final a = await w.device('dev_a');
    a.firestore.offline();
    await settlerOf(a).add(StoppedSet(
      uid: uid,
      bandId: band,
      session: session(end: _after(10), tips: tips),
      led: led,
      serverKeepsCards: false,
    ));
    await signOut(w, a);
    expect(noteOf(a), isNotNull);
    return a;
  }

  group('with a connection the sign-out finishes the set first', () {
    offlineTest('right after the internet is back', (w) async {
      final (a, set) = await stopOffline(w);
      a.firestore.online();
      expect(await signOut(w, a), lessThan(3));
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(set.id))!['endedAt'],
          set.endedAt!.millisecondsSinceEpoch);
      expect(await w.listOf(set.id), ['cs_1']);
      expect(a.settled.single['sessionId'], set.id);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });

    offlineTest('also when the internet returns during the sign-out',
        (w) async {
      final (a, set) = await stopOffline(w);
      expect(await signOut(w, a, after: 2, then: a.firestore.online),
          inInclusiveRange(3, 4));
      expect(await w.listOf(set.id), ['cs_1']);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });

    offlineTest('also while the stop itself is still under way', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      a.stripe.next.add(card('cs_1'));
      await w.wait(const Duration(seconds: 10));
      final slow = a.firestore.silence = Completer<void>();
      await w.moment();
      unawaited(a.controller.stop());
      await w.wait();
      final took = await signOut(w, a, after: 2, then: () {
        a.firestore.silence = null;
        slow.complete();
      });
      expect(took, 3);
      expect((await w.setData(id))!['endedAt'], isNotNull);
      expect(await w.listOf(id), ['cs_1']);
      expect((await w.liveData())['active'], isFalse);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });

    offlineTest('and in its own account when another one is opened meanwhile',
        (w) async {
      final own = DeviceFirestore(w.db);
      w.others[uid] = own;
      final asked = <String>[];
      w.onSettleOther = (account, _) async {
        asked.add(account);
        return {'more': false};
      };
      final a = await w.device('dev_a');
      final slow = own.silence = Completer<void>();
      await settlerOf(a).add(StoppedSet(
        uid: uid,
        bandId: band,
        session: session(end: _after(10), tips: ['cs_1']),
        led: true,
        serverKeepsCards: false,
      ));
      var done = false;
      unawaited(a.container.read(signOutProvider)().then((_) => done = true));
      await w.wait(OfflineWorld.second);
      expect(done, isFalse);
      await a.container
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
      own.silence = null;
      slow.complete();
      await w.wait(const Duration(seconds: 2));
      expect(done, isTrue);
      expect(await w.listOf('ses_1'), ['cs_1']);
      expect(asked, [uid]);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });
  });

  group('without a connection', () {
    offlineTest(
        'a note without names stays, and the next sign-in ends the set',
        (w) async {
      final (a, set) = await stopOffline(w);
      expect(jsonEncode(a.prefs.values), contains('Marja'));
      final before = (await w.setData(set.id))!;
      expect(await signOut(w, a), lessThanOrEqualTo(6));
      expectNoFans(a);
      expect(noteOf(a), {
        'uid': uid,
        'bandId': band,
        'sessionId': set.id,
        'startedAt': set.startedAt.millisecondsSinceEpoch,
        'endedAt': set.endedAt!.millisecondsSinceEpoch,
        'led': true,
      });
      await w.wait(const Duration(minutes: 1));
      expect((await w.liveData())['active'], isTrue);

      final again = await signInAgain(w, a);
      again.firestore.offline();
      again.container.listen(activeSessionProvider, (_, _) {});
      await w.wait();
      final app = again.container.read(appStateProvider.notifier);
      // At once, before the account has heard of the end.
      expect(app.accountActionBlock, AccountActionBlock.remoteSession);
      expect(app.accountActionBlockAfterStop, isNull);
      await _expectNoBanner(w, again);

      again.firestore.online();
      unawaited(settlerOf(again).run());
      await w.wait();
      expect((await w.liveData())['active'], isFalse);
      expect((await w.liveData())['endedAtMs'],
          set.endedAt!.millisecondsSinceEpoch);
      final after = (await w.setData(set.id))!;
      expect({...after}..remove('updatedAtMs'), {
        ...before,
        'endedAt': set.endedAt!.millisecondsSinceEpoch,
      }..remove('updatedAtMs'));
      expect(again.settled.single['sessionId'], set.id,
          reason: 'the server completes the list');
      expect(noteOf(again), isNull);
      expect(app.accountActionBlock, isNull);
    });

    offlineTest('an answer after the limit writes nothing and brings nothing '
        'back', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      a.stripe.next.add(card('cs_1'));
      await w.wait(const Duration(seconds: 10));
      final slow = a.firestore.silence = Completer<void>();
      await w.moment();
      unawaited(a.controller.stop());
      await w.wait();
      a.settled.clear();
      expect(await signOut(w, a), lessThanOrEqualTo(6));
      expectNoFans(a);
      final note = noteOf(a);
      expect(note, isNotNull);

      a.firestore.silence = null;
      slow.complete();
      await w.wait(const Duration(minutes: 1));
      expectNoFans(a);
      expect(noteOf(a), note);
      expect((await w.setData(id))!['endedAt'], isNull);
      expect(a.settled, isEmpty);
    });

    offlineTest('nothing is asked of Firestore during the sign-out',
        (w) async {
      final (a, _) = await stopOffline(w);
      // An attempt from before may still be going on.
      await w.wait(const Duration(seconds: 1));
      final before = a.firestore.transactions;
      var done = false;
      unawaited(a.container.read(signOutProvider)().then((_) => done = true));
      for (var i = 0; i < 12; i++) {
        // The timer, the return of the app and "Go live" all come this way.
        unawaited(settlerOf(a).run());
        await w.wait(OfflineWorld.second);
      }
      expect(done, isTrue);
      expect(a.firestore.transactions, before);
    });

    offlineTest('a full storage takes no note, and the names go all the same',
        (w) async {
      final (a, _) = await stopOffline(w);
      a.prefs.full = true;
      await signOut(w, a);
      a.prefs.full = false;
      expect(noteOf(a), isNull);
      expectNoFans(a);
      expect(a.store.readActiveCloudBand(uid), isNull);
    });

    offlineTest('the note waits until the server has completed the list',
        (w) async {
      await running(w, 'dev_a');
      await w.setDoc('ses_1').set(session().toJson());
      final a = await signInAgain(w, await leftBehind(w));
      a.onSettle = (_) => throw FakeFunctionsException('unavailable');
      unawaited(settlerOf(a).run());
      await w.wait();
      expect((await w.setData('ses_1'))!['endedAt'], isNotNull);
      expect(noteOf(a), isNotNull);
      a.onSettle = (_) async => {'more': false};
      await w.wait(const Duration(seconds: 32));
      expect(noteOf(a), isNull);
    });
  });

  group('at the next sign-in', () {
    Future<Device> back(OfflineWorld w, Device a) async {
      final again = await signInAgain(w, a);
      unawaited(settlerOf(again).run());
      await w.wait();
      expect(noteOf(again), isNull);
      return again;
    }

    offlineTest('a set that plays on elsewhere stays alone', (w) async {
      await running(w, 'dev_b');
      await w.setDoc('ses_1').set(session().toJson());
      final a = await back(w, await leftBehind(w));
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData('ses_1'))!['endedAt'], isNull);
      expect(a.settled, isEmpty);
      expect(a.container.read(stoppedSetsProvider), isEmpty);
    });

    offlineTest('an end that is there stays, unless this device played on',
        (w) async {
      for (final led in [false, true]) {
        await running(w, 'dev_a');
        await w
            .setDoc('ses_1')
            .set(session(end: _after(5), tips: ['cs_0']).toJson());
        final a = await back(w, await leftBehind(w, led: led, tips: ['cs_1']));
        final end = _after(led ? 10 : 5).millisecondsSinceEpoch;
        expect((await w.setData('ses_1'))!['endedAt'], end);
        expect((await w.liveData())['endedAtMs'], end);
        expect((await w.liveData())['active'], isFalse);
        expect(await w.listOf('ses_1'), ['cs_0']);
        a.close();
      }
    });

    offlineTest('a set ends where the next one began', (w) async {
      await running(w, 'dev_a');
      final next = _after(7).millisecondsSinceEpoch;
      await w.live.update({'sessionId': 'ses_2', 'startedAtMs': next});
      await w.setDoc('ses_1').set(session().toJson());
      await back(w, await leftBehind(w));
      expect((await w.setData('ses_1'))!['endedAt'], next);
      expect((await w.liveData())['active'], isTrue);
    });

    offlineTest('a set the account never heard of is not made up', (w) async {
      final a = await back(w, await leftBehind(w));
      expect(await w.setData('ses_1'), isNull);
      expect(a.settled, isEmpty);
    });

    offlineTest('"Go live" does not take the old set for a running one',
        (w) async {
      await running(w, 'dev_a');
      await w.setDoc('ses_1').set(session().toJson());
      final a = await signInAgain(w, await leftBehind(w));
      // The end does not get through, and the claim does.
      a.firestore.failNext = 1;
      await a.goLive();
      expect((await w.liveData())['sessionId'], a.stage!.session.id);
    });

    for (final (name, trouble) in [
      ('the answer about the old set is slow', (Device a) {
        var first = true;
        a.firestore.beforeTransaction = () async {
          if (!first) return;
          first = false;
          await Future<void>.delayed(const Duration(seconds: 4));
        };
      }),
      ('the first request fails', (Device a) => a.firestore.failNext = 1),
    ]) {
      offlineTest('"Go live" leaves a set that plays on elsewhere: $name',
          (w) async {
        await running(w, 'dev_b');
        await w.setDoc('ses_1').set(session().toJson());
        final a = await signInAgain(w, await leftBehind(w));
        trouble(a);
        await expectLater(
            a.goLive(), throwsA(isA<SessionAlreadyActiveException>()));
        expect((await w.liveData())['sessionId'], 'ses_1');
        expect((await w.liveData())['active'], isTrue);
        expect((await w.liveData())['leaderDeviceId'], 'dev_b');
      });
    }

    offlineTest('the app does it by itself', (w) async {
      await running(w, 'dev_a');
      await w.setDoc('ses_1').set(session().toJson());
      final a = await leftBehind(w);
      a.firestore.online();
      await w.tester.pumpWidget(UncontrolledProviderScope(
        container: a.container,
        child: MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: kTestL10nDelegates,
          home: const DeviceSessionGuard(child: Scaffold()),
        ),
      ));
      await w.wait(const Duration(seconds: 35));
      expect(noteOf(a), isNotNull, reason: 'nobody is signed in');

      final auth =
          a.container.read(authServiceProvider) as FakeAuthService;
      auth.nextUser = const AuthUser(uid: uid, kind: AccountKind.google);
      await a.container.read(authControllerProvider.notifier).signInWithGoogle();
      await w.wait();
      expect((await w.setData('ses_1'))!['endedAt'],
          _after(10).millisecondsSinceEpoch);
      expect(noteOf(a), isNull);
      await w.tester.pumpWidget(const SizedBox());
    });
  });

  group('no note stays', () {
    Future<Device> waiting(OfflineWorld w) async {
      final a = await w.device('dev_a');
      a.firestore.offline();
      await settlerOf(a).add(StoppedSet(
        uid: uid,
        bandId: band,
        session: session(end: _after(10), tips: ['cs_1']),
        led: true,
        serverKeepsCards: false,
      ));
      return a;
    }

    offlineTest('on a venue device', (w) async {
      final a = await waiting(w);
      await a.container
          .read(deviceKindProvider.notifier)
          .choose(DeviceKind.venue);
      await signOut(w, a);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });

    offlineTest('of a guest, who cannot sign in again', (w) async {
      w.guest = true;
      final a = await waiting(w);
      await signOut(w, a);
      expect(noteOf(a), isNull);
      expectNoFans(a);
    });

    offlineTest('of an account that was deleted or signed out from elsewhere, '
        'not even an older one', (w) async {
      final a = await waiting(w);
      await signOut(w, a);
      expect(noteOf(a), isNotNull);
      final again = await signInAgain(w, a);
      again.firestore.offline();
      await again.container.read(leaveAccountProvider)(uid);
      await w.wait();
      expect(noteOf(again), isNull);
    });
  });

  group('a card tip that only this device knows, in a set that another device '
      'has ended', () {
    Future<Device> endedElsewhere(OfflineWorld w) async {
      await running(w, 'dev_b');
      await w.live.update({'active': false});
      await w.setDoc('ses_1').set(session(end: _after(10)).toJson());
      final a = await w.device('dev_a');
      a.firestore.offline();
      await settlerOf(a).add(StoppedSet(
        uid: uid,
        bandId: band,
        session: session(end: _after(10), tips: ['cs_1']),
        led: false,
        serverKeepsCards: false,
      ));
      await w.wait();
      return a;
    }

    Future<bool> inAccount(OfflineWorld w) async =>
        (await w.setDoc('ses_1').collection('tips').doc('cs_1').get()).exists;

    offlineTest('gets into the set when the server answers', (w) async {
      final a = await endedElsewhere(w);
      a.firestore.online();
      await signOut(w, a);
      expect(await inAccount(w), isTrue);
      expect(a.settled.single['sessionId'], 'ses_1');
    });

    offlineTest('stays out of it when no answer comes: Stripe has it',
        (w) async {
      final a = await endedElsewhere(w);
      await signOut(w, a);
      final again = await signInAgain(w, a);
      unawaited(settlerOf(again).run());
      await w.wait();
      expect(noteOf(again), isNull);
      expect(await inAccount(w), isFalse);
    });
  });
}

Future<void> _expectNoBanner(OfflineWorld w, Device a) async {
  await w.tester.pumpWidget(UncontrolledProviderScope(
    container: a.container,
    child: MaterialApp(
      theme: buildLightTheme(),
      localizationsDelegates: kTestL10nDelegates,
      home: const Scaffold(body: LiveSessionBanner()),
    ),
  ));
  await w.wait();
  expect(find.byType(TextButton), findsNothing);
  await w.tester.pumpWidget(const SizedBox());
}
