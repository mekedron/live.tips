import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/widgets/live_session_banner.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// "Discard it" for a set that was left without a Stop.
void main() {
  List<LiveSession> sets(Device d) => d.container
      .read(accountDataRepositoryProvider)
      .readSessionHistory(band)
      .toList();
  List<String> singles(Device d) =>
      [for (final tip in d.container.read(relayHistoryProvider)) tip.id];

  Future<Discarded?> discard(OfflineWorld w, Device d,
      {Duration time = const Duration(seconds: 7)}) async {
    Discarded? answer;
    await d.controller.discardStored(onAnswer: (how) => answer = how);
    await w.wait(time);
    return answer;
  }

  /// A device whose app was closed during its set, open again.
  Future<(Device, String)> reopened(OfflineWorld w,
      {List<Tip> tips = const [], bool offline = false}) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final id = a.stage!.session.id;
    for (final tip in tips) {
      await w.setDoc(id).collection('tips').doc(tip.id).set(tip.toJson());
    }
    await w.wait();
    final again = await a.restart('dev_a', offline: offline);
    sets(again);
    singles(again);
    await w.wait();
    return (again, id);
  }

  Future<List<String>> listed(OfflineWorld w) async => [
        for (final tip
            in (await w.db.collection('users/$uid/bands/$band/relayTips').get())
                .docs)
          tip.id,
      ];

  offlineTest(
      'ends the set for every device, takes it out of History and closes the '
      'tip page', (w) async {
    await w.db.doc('users/$uid/bands/$band').update({
      'relayJar': const RelayJar(
        jarId: 'jar_1',
        tipUrl: 'https://live.tips/t/jar_1',
        artistName: 'The Sondheims',
        currency: 'usd',
        createdAtMs: 1,
      ).toJson(),
    });
    w.pages = TipPages(w.db)..open['jar_1'] = true;
    final (a, id) = await reopened(w);
    final other = await w.device('dev_b');
    sets(other);
    await w.wait();
    expect(sets(other), hasLength(1));

    expect(await discard(w, a), Discarded.ended);
    expect((await w.liveData())['active'], isFalse);
    for (final d in [a, other]) {
      expect(sets(d), isEmpty);
      expect(d.container.read(storedSessionProvider), isNull);
    }
    expect(w.pages!.open['jar_1'], isFalse);
    expect(w.pages!.heard.last['closeOf'], id);
    expect(a.store.readStoppedSets(), isEmpty);
  }, follow: true);

  offlineTest('keeps every tip in History, one by one', (w) async {
    final (a, id) = await reopened(w, tips: [fanTip('relay_1'), card('cs_1')]);
    // One that came while the app was closed.
    await w
        .setDoc(id)
        .collection('tips')
        .doc('relay_2')
        .set(fanTip('relay_2').toJson());
    await w.wait();

    a.firestore.offline();
    await discard(w, a);
    expect(sets(a), isEmpty);
    expect(singles(a), unorderedEquals(['relay_1', 'cs_1', 'relay_2']));

    a.firestore.online();
    await w.wait(const Duration(seconds: 32));
    expect(sets(a), isEmpty);
    expect(singles(a), unorderedEquals(['relay_1', 'cs_1', 'relay_2']));
    expect(await listed(w), unorderedEquals(['relay_1', 'cs_1', 'relay_2']));
    expect((await w.setDoc(id).collection('tips').get()).docs, isEmpty);
    expect(a.store.readStoppedSets(), isEmpty);
  }, follow: true);

  offlineTest('without internet is finished later, also after a restart',
      (w) async {
    for (final restart in [false, true]) {
      var (a, id) = await reopened(w, offline: true);
      expect(await discard(w, a), Discarded.later);
      expect(a.container.read(storedSessionProvider), isNull);
      expect(a.container.read(stoppedSetsProvider), {id},
          reason: 'nobody is asked to join it');
      expect((await w.liveData())['active'], isTrue);
      if (restart) {
        a = await a.restart('dev_a', offline: true);
        unawaited(a.container.read(setSettlerProvider).run());
        await w.wait();
      }
      a.firestore.online();
      await w.wait(const Duration(seconds: 32));
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!.containsKey('startedAt'), isFalse);
      expect(sets(a), isEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
      a.close();
    }
  }, follow: true);

  offlineTest('is still a discard after a sign-out and the next sign-in',
      (w) async {
    var (a, id) =
        await reopened(w, tips: [fanTip('relay_1')], offline: true);
    await discard(w, a);
    await a.store.forgetStoppedSets(uid, leaveNotes: true);
    expect(a.store.readStoppedSets(), isEmpty);
    a = await a.restart('dev_a');
    unawaited(a.container.read(setSettlerProvider).run());
    await w.wait(const Duration(seconds: 2));
    expect((await w.liveData())['active'], isFalse);
    expect((await w.setData(id))!.containsKey('startedAt'), isFalse);
    expect(await listed(w), ['relay_1']);
    expect(a.store.readStoppedSetNotes(), isEmpty);
  }, follow: true);

  group('clears only this device while the set is played', () {
    Future<void> goesOn(OfflineWorld w, Device a, Device b, String id) async {
      expect(await discard(w, a), Discarded.playsOn);
      expect(a.container.read(storedSessionProvider), isNull);
      expect(a.store.readStoppedSets(), isEmpty);
      expect(b.stage?.session.id, id);
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData(id))!['startedAt'], isNotNull);
      expect(sets(a), hasLength(1));
    }

    offlineTest('by a device that leads it', (w) async {
      final b = await w.device('dev_b');
      await b.goLive();
      final id = b.stage!.session.id;
      var a = await w.device('dev_a');
      await a.join();
      a = await a.restart('dev_a');
      sets(a);
      await w.wait();
      await goesOn(w, a, b, id);
    }, follow: true);

    offlineTest('by a device that has only joined', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      final b = await w.device('dev_b');
      await b.join();
      await w.wait(const Duration(seconds: 5));
      final again = await a.restart('dev_a');
      sets(again);
      await w.wait();
      await goesOn(w, again, b, id);
    }, follow: true);

    offlineTest('and the device that is left can end it at once', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      final b = await w.device('dev_b');
      await b.join();
      await w.wait(const Duration(seconds: 5));
      final again = await a.restart('dev_a');
      sets(again);
      b.firestore.offline();
      Discarded? answer;
      await again.controller.discardStored(onAnswer: (how) => answer = how);
      await w.wait(const Duration(seconds: 7));
      expect(answer, isNull, reason: 'nobody has shown up yet');
      await b.stop();
      b.firestore.online();
      await w.wait(const Duration(seconds: 65));
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!['endedAt'], isNotNull);
      expect(answer, Discarded.alreadyStopped);
      for (final d in [again, b]) {
        expect(d.store.readStoppedSets(), isEmpty);
        expect(sets(d), hasLength(1));
      }
    }, follow: true);

    offlineTest('and the device that is left leads it', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      final b = await w.device('dev_b');
      await b.join();
      await w.wait(const Duration(seconds: 5));
      final again = await a.restart('dev_a');
      sets(again);
      await w.wait();
      await goesOn(w, again, b, id);
      await w.wait(const Duration(seconds: 50));
      final live = await w.liveData();
      expect(live['leaderDeviceId'], 'dev_b');
      expect(live['leaderLeaseUntilMs'],
          greaterThan(DateTime.now().millisecondsSinceEpoch));
    }, follow: true);

    offlineTest('in another tab of this browser', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      final tab = await w.device('dev_a', prefs: a.prefs);
      sets(tab);
      await w.wait();
      await goesOn(w, tab, a, id);
    }, follow: true);

    offlineTest('but not by a device that left it long ago', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      await w.wait(const Duration(seconds: 5));
      b.close();
      final again = await a.restart('dev_a');
      final live = await w.liveData();
      expect(live['watchers'], contains('dev_b'));
      await w.live.update({'watchers.dev_b': 1});
      expect(await discard(w, again), Discarded.ended);
    }, follow: true);
  });

  group('ends the set when nobody plays it any more', () {
    /// Until now, nobody has shown up again.
    Future<void> timeRunsOut(OfflineWorld w) async {
      final live = await w.liveData();
      await w.live.update({
        'leaderLeaseUntilMs': 1,
        for (final id in (live['watchers'] as Map? ?? const {}).keys)
          'watchers.$id': 1,
      });
      await w.wait(const Duration(seconds: 32));
    }

    Future<(Device, Device, String)> bothReopened(OfflineWorld w) async {
      final phone = await w.device('phone');
      await phone.goLive();
      final id = phone.stage!.session.id;
      final tablet = await w.device('tablet');
      await tablet.join();
      await w.wait(const Duration(seconds: 5));
      return (await phone.restart('phone'), await tablet.restart('tablet'), id);
    }

    Future<void> isOver(OfflineWorld w, String id, List<Device> devices) async {
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!.containsKey('startedAt'), isFalse);
      for (final d in devices) {
        expect(sets(d), isEmpty);
        expect(d.store.readStoppedSets(), isEmpty);
      }
    }

    for (final phoneFirst in [false, true]) {
      offlineTest(
          'because both devices discarded it, the '
          '${phoneFirst ? 'leader' : 'joined one'} first', (w) async {
        final (phone, tablet, id) = await bothReopened(w);
        final [first, second] = phoneFirst ? [phone, tablet] : [tablet, phone];
        final answers = <Discarded>[];
        await first.controller.discardStored(onAnswer: answers.add);
        await w.wait(const Duration(seconds: 7));
        expect(answers, isNot(contains(Discarded.playsOn)));
        expect((await w.liveData())['active'], isTrue);
        expect(first.container.read(stoppedSetsProvider), {id});
        await second.controller.discardStored(onAnswer: answers.add);
        await w.wait(const Duration(seconds: 32));
        expect(answers, [Discarded.ended, Discarded.ended]);
        await isOver(w, id, [phone, tablet]);
      }, follow: true);
    }

    offlineTest('because the other device was only closed', (w) async {
      final (phone, tablet, id) = await bothReopened(w);
      tablet.close();
      final answers = <Discarded>[];
      await phone.controller.discardStored(onAnswer: answers.add);
      await w.wait(const Duration(seconds: 40));
      expect(answers, isEmpty);
      expect((await w.liveData())['active'], isTrue);
      await timeRunsOut(w);
      expect(answers, [Discarded.ended]);
      await isOver(w, id, [phone]);
    }, follow: true);

    offlineTest('also when this app was closed while it waited', (w) async {
      var (phone, tablet, id) = await bothReopened(w);
      tablet.close();
      await phone.controller.discardStored();
      await w.wait(const Duration(seconds: 7));
      phone = await phone.restart('phone');
      unawaited(phone.container.read(setSettlerProvider).run());
      await w.wait(const Duration(seconds: 7));
      expect((await w.liveData())['active'], isTrue);
      await timeRunsOut(w);
      await isOver(w, id, [phone]);
    }, follow: true);

    for (final reopened in [false, true]) {
      offlineTest(
          'because the other one was offline for too long. Its tips stay'
          '${reopened ? ', also when it was closed' : ''}', (w) async {
        var b = await w.device('dev_b');
        await b.goLive();
        final id = b.stage!.session.id;
        var a = await w.device('dev_a');
        await a.join();
        a = await a.restart('dev_a');
        b.firestore.offline();
        await discard(w, a);
        expect((await w.liveData())['active'], isTrue);
        await timeRunsOut(w);
        await isOver(w, id, [a]);
        // Paid after the discard, and only this device knows of it.
        b.stage!.session.addTip(card('cs_late'));
        if (reopened) {
          await b.store.saveActiveSession(band, b.stage!.session, null);
          b = await b.restart('dev_b');
          unawaited(b.controller.resumeStored().then((_) {}, onError: (_) {}));
        } else {
          b.firestore.online();
          await w.live.update({'touched': 1});
        }
        await w.wait(const Duration(seconds: 7));
        expect(b.stage, isNull);
        expect(await listed(w), ['cs_late']);
        expect(sets(b), isEmpty);
        expect(b.store.readStoppedSets(), isEmpty);
      }, follow: true);
    }
  });

  offlineTest('a tip of a discarded set does not count in the next one, too',
      (w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final old = card('cs_old',
        at: DateTime.now().subtract(const Duration(seconds: 20)));
    a.stripe.next.add(old);
    await w.wait(const Duration(seconds: 5));
    final again = await a.restart('dev_a');
    again.firestore.offline();
    await discard(w, again);
    await again.goLive();
    final id = again.stage!.session.id;
    again.firestore.online();
    await w.wait(const Duration(seconds: 40));
    expect(await listed(w), ['cs_old']);
    // Stripe names it again: the poll starts a minute before the set.
    again.stripe.next.add(old);
    await w.wait(const Duration(seconds: 7));
    expect(again.stage!.session.id, id);
    expect(again.stage!.session.tips, isEmpty);
    expect((await w.setDoc(id).collection('tips').get()).docs, isEmpty);
    expect(await listed(w), ['cs_old']);
  }, follow: true);

  offlineTest('leaves a set alone that was stopped on another device',
      (w) async {
    final (a, id) = await reopened(w, tips: [fanTip('relay_1')], offline: true);
    final b = await w.device('dev_b');
    await b.join();
    await b.stop();
    a.firestore.online();
    expect(await discard(w, a), Discarded.alreadyStopped);
    expect((await w.setData(id))!['endedAt'], isNotNull);
    expect(await w.listOf(id), ['relay_1']);
    expect(sets(a), hasLength(1));
    expect(a.store.readStoppedSets(), isEmpty);
  }, follow: true);

  offlineTest('stays discarded when a device that was away comes back',
      (w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final id = a.stage!.session.id;
    var b = await w.device('dev_b');
    await b.join();
    b.close();
    await w.live.update({'watchers.dev_b': 1});
    final again = await a.restart('dev_a');
    expect(await discard(w, again), Discarded.ended);

    // Its own copy has a tip.
    b = await w.device('dev_b', prefs: b.prefs);
    final copy = b.store.readActiveSession(band)!;
    copy.addTip(fanTip('relay_b', at: copy.startedAt));
    await b.store.saveActiveSession(band, copy, null);
    Object? error;
    unawaited(b.controller.resumeStored().then((_) {}, onError: (Object e) {
      error = e;
    }));
    await w.wait(const Duration(seconds: 7));
    expect(error, isA<SessionSupersededException>());
    expect((await w.setData(id))!.containsKey('startedAt'), isFalse);
    expect(await listed(w), ['relay_b']);
    expect(b.store.readStoppedSets(), isEmpty);
  }, follow: true);

  Future<void> home(OfflineWorld w, Device d) async {
    w.tester.view.physicalSize = const Size(800, 2400);
    w.tester.view.devicePixelRatio = 1;
    addTearDown(w.tester.view.reset);
    await w.tester.pumpWidget(UncontrolledProviderScope(
      container: d.container,
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: kTestL10nDelegates,
        home: Scaffold(
          body: Column(children: [
            LiveSessionBanner(onJoined: (_) {}),
            const Expanded(child: HomeScreen()),
          ]),
        ),
      ),
    ));
    await w.wait();
  }

  Future<void> tap(OfflineWorld w, Finder what) async {
    await w.tester.tap(what);
    await w.wait(const Duration(seconds: 2));
  }

  offlineTest('"Discard & start new" on Home ends the old set, too',
      (w) async {
    final (a, old) = await reopened(w, tips: [fanTip('relay_1')]);
    await home(w, a);
    await w.moment();
    await tap(w, find.text('Go live'));
    expect(find.textContaining('Only its tips stay in your history'), findsOneWidget);
    await tap(w, find.text('Discard & start new'));
    final live = await w.liveData();
    expect(live['active'], isTrue);
    expect(live['sessionId'], isNot(old));
    expect(live['sessionId'], a.stage!.session.id);
    expect((await w.setData(old))!.containsKey('startedAt'), isFalse);
    expect(await listed(w), ['relay_1']);
    expect(sets(a).map((set) => set.id), [live['sessionId']]);
    await w.tester.pumpWidget(const SizedBox());
  }, follow: true);

  offlineTest('the question knows the tips that came while the app was closed',
      (w) async {
    var (a, id) = await reopened(w);
    a = await a.restart('dev_a');
    await home(w, a);
    for (final name in ['relay_1', 'relay_2']) {
      await w.setDoc(id).collection('tips').doc(name).set(fanTip(name).toJson());
    }
    await tap(w, find.byTooltip('Discard it'));
    expect(
        find.descendant(
            of: find.byType(AlertDialog),
            matching: find.textContaining('with 2 tips')),
        findsOneWidget);
    expect(find.textContaining('Only its tips stay'), findsOneWidget);
    expect(find.textContaining('with 2 tips'), findsNWidgets(2),
        reason: 'Home itself says so, too');
    await w.tester.pumpWidget(const SizedBox());
  }, follow: true);

  offlineTest('the question names no number that it does not know', (w) async {
    final (a, _) = await reopened(w);
    await home(w, a);
    expect(find.textContaining('no tips'), findsNothing);
    a.firestore.missesTips = true;
    a.firestore.offline();
    await tap(w, find.byTooltip('Discard it'));
    await w.wait(const Duration(seconds: 3));
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.textContaining('no tips')),
        findsNothing);
    expect(find.textContaining('Only its tips stay'), findsOneWidget);
    await w.tester.pumpWidget(const SizedBox());
  }, follow: true);

  group('while the discard waits for another device', () {
    final bar = find.text('Join');

    /// The other device is closed, and this app was opened again.
    Future<(Device, String)> leftAlone(OfflineWorld w,
        {bool led = true}) async {
      var a = await w.device('dev_a');
      final b = await w.device('dev_b');
      final [first, second] = led ? [a, b] : [b, a];
      await first.goLive();
      final id = first.stage!.session.id;
      await second.join();
      await w.setDoc(id).collection('tips').doc('relay_1').set(
          fanTip('relay_1').toJson());
      await w.wait(const Duration(seconds: 5));
      b.close();
      a = await a.restart('dev_a');
      return (a, id);
    }

    /// Nobody has shown up again.
    Future<void> timeRunsOut(OfflineWorld w) async {
      final live = await w.liveData();
      await w.live.update({
        if (live['leaderDeviceId'] == 'dev_b') 'leaderLeaseUntilMs': 1,
        'watchers.dev_b': 1,
      });
      await w.wait(const Duration(seconds: 40));
    }

    Future<void> runsHere(OfflineWorld w, Device a, String id) async {
      expect(a.stage!.session.id, id);
      expect((await w.liveData())['sessionId'], id);
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData(id))!['startedAt'], isNotNull);
      expect(a.store.readStoppedSets(), isEmpty);
    }

    for (final led in [true, false]) {
      offlineTest(
          '"Join" and "Stop" lead to a new set at once, '
          '${led ? 'as the leader' : 'as one that had joined'}', (w) async {
        final (a, old) = await leftAlone(w, led: led);
        await home(w, a);
        await w.moment();
        await tap(w, find.text('Go live'));
        await tap(w, find.text('Discard & start new'));
        await w.wait(const Duration(seconds: 3));
        expect(a.stage, isNull);
        expect(find.textContaining('Tap “Join” above and stop it'),
            findsOneWidget);
        expect(bar, findsOneWidget);

        await tap(w, bar);
        await runsHere(w, a, old);
        expect((await w.liveData())['leaderDeviceId'], led ? 'dev_a' : 'dev_b');
        expect(bar, findsNothing);
        await timeRunsOut(w);
        await runsHere(w, a, old);

        await a.stop();
        await w.wait(const Duration(seconds: 2));
        await a.goLive();
        final next = a.stage!.session.id;
        expect(next, isNot(old));
        expect((await w.liveData())['sessionId'], next);
        await w.wait(const Duration(seconds: 40));
        expect((await w.liveData())['active'], isTrue);
        expect((await w.setData(old))!['endedAt'], isNotNull);
        expect(await w.listOf(old), ['relay_1']);
        expect(sets(a).map((set) => set.id), containsAll([old, next]));
        await w.tester.pumpWidget(const SizedBox());
      }, follow: true);
    }

    offlineTest('the bar stays, also after a restart, until the set is over',
        (w) async {
      var (a, _) = await leftAlone(w);
      await home(w, a);
      await tap(w, find.byTooltip('Discard it'));
      await tap(w, find.text('Discard'));
      await w.wait(const Duration(seconds: 5));
      expect(bar, findsOneWidget);
      await w.tester.pumpWidget(const SizedBox());

      a = await a.restart('dev_a');
      unawaited(a.container.read(setSettlerProvider).run());
      await home(w, a);
      expect(bar, findsOneWidget);
      await timeRunsOut(w);
      expect((await w.liveData())['active'], isFalse);
      expect(bar, findsNothing);
      await w.tester.pumpWidget(const SizedBox());
    }, follow: true);

    offlineTest('"Join" wins over a try that is on its way, also after "Stop"',
        (w) async {
      final (a, id) = await leftAlone(w);
      await discard(w, a);
      final live = await w.liveData();
      expect(live['leaderDeviceId'], 'dev_b');
      // The next try finds nobody and would end the set, but its connection
      // hangs.
      await w.live.update({'leaderLeaseUntilMs': 1, 'watchers.dev_b': 1});
      final hangs = a.firestore.silence = Completer<void>();
      unawaited(a.container.read(setSettlerProvider).run());
      await w.moment();
      a.firestore.silence = null;
      await a.join();
      await runsHere(w, a, id);
      await a.stop();
      hangs.complete();
      await w.wait(const Duration(seconds: 40));
      final set = (await w.setData(id))!;
      expect(set['endedAt'], isNotNull);
      expect(set['discarded'], isNull);
      expect(await listed(w), isEmpty);
      expect(await w.listOf(id), ['relay_1']);
      expect(a.store.readStoppedSets(), isEmpty);
    }, follow: true);

    offlineTest('the set that was joined goes on after a restart', (w) async {
      var (a, id) = await leftAlone(w);
      await discard(w, a);
      await a.join();
      a = await a.restart('dev_a');
      unawaited(a.container.read(setSettlerProvider).run());
      await timeRunsOut(w);
      expect((await w.liveData())['active'], isTrue);
      expect((await w.setData(id))!['startedAt'], isNotNull);
      expect(a.container.read(storedSessionProvider)?.id, id);
    }, follow: true);

    offlineTest('"Join" says so when the set has ended meanwhile', (w) async {
      final (a, id) = await leftAlone(w);
      await discard(w, a);
      // Its own try has ended it. The answer got lost.
      final info = ActiveSessionInfo.fromData(await w.liveData())!;
      await w.live.update({
        'active': false,
        'endedAtMs': DateTime.now().millisecondsSinceEpoch,
        'discarded': true,
      });
      await w.setDoc(id).set({'id': id, 'discarded': true});
      await a.controller.join(info);
      await w.wait(const Duration(seconds: 7));
      expect(a.stage, isNull);
      expect(await listed(w), ['relay_1']);
      expect(a.store.readStoppedSets(), isEmpty);
    }, follow: true);

    offlineTest('"Join" can be tried again when the account did not answer',
        (w) async {
      final (a, id) = await leftAlone(w);
      await home(w, a);
      await discard(w, a);
      a.firestore.offline();
      await tap(w, bar);
      expect(a.stage, isNull);
      expect(find.textContaining('Try again in a moment'), findsOneWidget);
      expect(a.store.isSetDiscarded(uid, id), isTrue);
      a.firestore.online();
      await tap(w, bar);
      await runsHere(w, a, id);
      await w.tester.pumpWidget(const SizedBox());
    }, follow: true);

    offlineTest('another account never hears of it', (w) async {
      final (a, id) = await leftAlone(w);
      await discard(w, a);
      final settler = a.container.read(setSettlerProvider);
      expect(settler.waitsForOthers(uid), isTrue);
      expect(settler.waitsForOthers('uid_other'), isFalse);
      unawaited(settler.finish(uid, patience: const Duration(seconds: 1)));
      await w.wait(const Duration(seconds: 2));
      settler.left(uid);
      expect(settler.waitsForOthers(uid), isFalse);
      expect(settler.discards(uid, id), isTrue, reason: 'it goes on');
      await timeRunsOut(w);
      expect((await w.liveData())['active'], isFalse);
    }, follow: true);
  });

  offlineTest('Home says when the set goes on elsewhere', (w) async {
    final b = await w.device('dev_b');
    await b.goLive();
    var a = await w.device('dev_a');
    await a.join();
    a = await a.restart('dev_a');
    await home(w, a);
    await tap(w, find.byTooltip('Discard it'));
    expect(find.textContaining('Only its tips stay'), findsNothing);
    await tap(w, find.text('Discard'));
    await w.wait(const Duration(seconds: 5));
    expect(
        find.text('This set is still running on another device or in another '
            'tab, so it goes on there.'),
        findsOneWidget);
    await w.tester.pumpWidget(const SizedBox());
  }, follow: true);
}
