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
      await goesOn(w, again, b, id);
      await b.stop();
      b.firestore.online();
      await w.wait(const Duration(seconds: 32));
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!['endedAt'], isNotNull);
      expect(b.store.readStoppedSets(), isEmpty);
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
        home: const Scaffold(body: HomeScreen()),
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
    expect(
        find.text('This set is still running on another device or in another '
            'tab, so it goes on there.'),
        findsOneWidget);
    await w.tester.pumpWidget(const SizedBox());
  }, follow: true);
}
