import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/features/requests/requests_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// TIP-157: the votes on the fan page, and whether it takes requests, in a set
/// with several devices.

const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
  currency: 'usd',
);
const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'The Sondheims',
  currency: 'usd',
  revolutUsername: 'maya',
  createdAtMs: 1,
);
const _paid = {
  'sng_1': {'t': 700, 'c': 1, 's': 'q'},
};

void main() {
  void accountTest(
          String name, Future<void> Function(OfflineWorld w, TipPages p) body,
          {bool requests = true, bool follow = false}) =>
      offlineTest(name, follow: follow, (w) async {
        final pages = w.pages = TipPages(w.db);
        pages.songs['jar_1'] = {
          'last_night': {'t': 900, 'c': 3, 's': 'q'},
        };
        w.keys['${SecureStore.kRelaySecretBase}_$band'] = 'sec_1';
        await w.db.doc('users/$uid/bands/$band').update({
          'relayJar': _jar.toJson(),
          if (requests)
            'bandSettings': const BandSettings(songRequests: _songs).toJson(),
        });
        await body(w, pages);
      });

  /// The leader has been silent for so long that another device may lead.
  Future<void> leadRunsOut(OfflineWorld w) => w.live.update({
        'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch -
            CloudSessionCoordinator.staleMs -
            60000,
      });

  accountTest(
      'requests switched on by a second device: last night\'s songs go, and '
      'the paid one stays when the first device leads again', (w, p) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    await a.goLive();
    final set = a.stage!.session.id;
    final b = await w.device('dev_b');
    await b.join();

    a.firestore.offline();
    await leadRunsOut(w);
    await w.wait(const Duration(seconds: 10));
    expect((await w.liveData())['leaderDeviceId'], 'dev_b');
    b.controller.setRequestsOpen(true);
    await w.wait();
    expect(p.open['jar_1'], isTrue);
    expect(p.songs['jar_1'], isEmpty);
    await p.request('jar_1', set, 'relay_1');
    await w.wait();

    b.close();
    await leadRunsOut(w);
    a.firestore.online();
    await w.wait(const Duration(seconds: 20));
    expect((await w.liveData())['leaderDeviceId'], 'dev_a');
    expect(p.heard.last['resetBy'], set);
    expect(p.songs['jar_1'], _paid);
    expect(p.open['jar_1'], isTrue);
  }, requests: false);

  accountTest(
      'the first message of a set fails and the lead is lost: a press from '
      'another device does not bring the old queue', (w, p) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    p.refuses = 'internal';
    await a.goLive();
    final set = a.stage!.session.id;
    // Another device leads now, and a fan pays. A has heard of neither.
    a.firestore.deaf = true;
    await w.live.update({
      'leaderDeviceId': 'dev_b',
      'leaderLeaseUntilMs': DateTime.now()
          .add(const Duration(minutes: 5))
          .millisecondsSinceEpoch,
    });
    a.firestore.offline();
    await p.request('jar_1', set, 'relay_1');
    a.firestore.online();
    p.refuses = null;
    p.heard.clear();
    // Requests are paused there, and A hears of that press first of all.
    a.firestore.deaf = false;
    await w.live.update({
      'requests': {'open': false, 'statuses': <String>[], 'updatedAtMs': 1},
    });
    for (var i = 0; i < 40; i++) {
      await w.tester.pump();
    }
    expect(a.stage!.session.tips, isEmpty);
    expect(p.heard.single['resetBy'], set);
    expect(p.heard.single['queue'], isEmpty);
    expect(p.songs['jar_1'], _paid);
    expect(p.open['jar_1'], isFalse);
  });

  group('"Stop" after the sign-in has ended', () {
    for (final joined in [true, false]) {
      accountTest(
          joined
              ? 'on a device that only joined leaves the page as it is'
              : 'on the device that runs the set alone closes the page',
          (w, p) async {
        final a = await w.device('dev_a', ownSession: true);
        await a.goLive();
        final stops = joined ? await w.device('dev_b', ownSession: true) : a;
        if (joined) await stops.join();
        p.heard.clear();
        stops.signInEnds();
        await stops.stop();
        await w.wait(const Duration(seconds: 40));
        expect(p.open['jar_1'], joined);
        if (!joined) return;
        expect(p.heard.where((m) => m['open'] == false), isEmpty);
        expect(a.stage?.session.requestsOpen, isTrue);
        // Its own Stop still works.
        await a.stop();
        expect(p.open['jar_1'], isFalse);
      });
    }
  });

  accountTest(
      'requests switched on by a second device: the "Requests" tab comes on the '
      'first one while the set runs, with the paid songs', (w, p) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final set = a.stage!.session.id;
    final b = await w.device('dev_b');
    await b.join();
    final tab = find.byIcon(Icons.queue_music_outlined);
    await w.tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => w.tester.binding.setSurfaceSize(null));
    await w.tester.pumpWidget(UncontrolledProviderScope(
      container: a.container,
      child: MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: kTestL10nDelegates,
        home: const AppShell(),
      ),
    ));
    await w.wait();
    expect(tab, findsNothing);

    // As the switch in the settings of B does it.
    await b.container.read(appStateProvider.notifier).saveSongRequests(
        b.container.read(accountDataRepositoryProvider), band, _songs);
    b.controller.setRequestsOpen(true);
    await p.request('jar_1', set, 'relay_1');
    await w.wait(const Duration(seconds: 6));
    await w.tester.tap(tab);
    await w.wait(OfflineWorld.second);
    expect(find.text('Wonderwall'), findsOneWidget);

    b.controller.setRequestsOpen(false);
    await w.wait(OfflineWorld.second);
    expect(find.byType(RequestsScreen), findsOneWidget);
    expect(find.byIcon(Icons.queue_music_rounded), findsWidgets);

    // A saves its own goal, and the songs stay switched on for the account.
    a.controller.editGoal(20000);
    await w.wait();
    final doc = await w.db.doc('users/$uid/bands/$band').get();
    final settings = doc.data()!['bandSettings'] as Map;
    expect((settings['songRequests'] as Map)['enabled'], isTrue);
    await w.tester.pumpWidget(const SizedBox());
  }, requests: false, follow: true);

  group('the switch in the settings of a device that is not in the set', () {
    /// A plays the set, and the settings of B are on the screen.
    Future<(Device, Device)> settingsOnB(OfflineWorld w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await w.tester.binding.setSurfaceSize(const Size(600, 1600));
      addTearDown(() => w.tester.binding.setSurfaceSize(null));
      await w.tester.pumpWidget(UncontrolledProviderScope(
        container: b.container,
        child: MaterialApp(
          theme: buildLightTheme(),
          locale: const Locale('en'),
          localizationsDelegates: kTestL10nDelegates,
          home: const SongRequestsScreen(),
        ),
      ));
      await w.wait();
      return (a, b);
    }

    Future<void> flip(OfflineWorld w) async {
      await w.tester.tap(find.byType(Switch).first);
      await w.wait(OfflineWorld.second);
    }

    void switchTest(String name,
            Future<void> Function(OfflineWorld w, TipPages p) body) =>
        accountTest(name, follow: true, (w, p) async {
          await body(w, p);
          await w.tester.pumpWidget(const SizedBox());
        });

    /// The set, the page and the account's settings all say [open].
    Future<void> expectOpen(OfflineWorld w, TipPages p, Device a, bool open,
        {bool? settings}) async {
      expect(a.stage!.session.requestsOpen, open);
      expect(((await w.liveData())['requests'] as Map)['open'], open);
      expect(p.open['jar_1'], open);
      final doc = await w.db.doc('users/$uid/bands/$band').get();
      final songs = (doc.data()!['bandSettings'] as Map)['songRequests'] as Map;
      expect(songs['enabled'], settings ?? open);
    }

    switchTest('opens and closes the requests of the running set', (w, p)
        async {
      final (a, b) = await settingsOnB(w);
      a.controller.setSongStatus('sng_1', 'p');
      await w.wait();
      await flip(w);
      await expectOpen(w, p, a, false);

      await flip(w);
      expect(b.stage, isNull);
      await expectOpen(w, p, a, true);
      expect(a.stage!.session.songStatuses, {'sng_1': 'p'});
    });

    switchTest('reaches the set over a connection too slow for a transaction',
        (w, p) async {
      final (a, b) = await settingsOnB(w);
      b.firestore.savesTake = const Duration(seconds: 8);
      b.firestore.silence = Completer();
      for (final open in [false, true, false]) {
        await flip(w);
        await w.wait(const Duration(seconds: 10));
        await expectOpen(w, p, a, open);
      }
    });

    for (final taps in [2, 3]) {
      switchTest('$taps quick taps: the last one counts, also when what the '
          'first one started takes longer', (w, p) async {
        final (a, b) = await settingsOnB(w);
        final first = Completer<void>();
        b.firestore.beforeTransaction = () {
          b.firestore.beforeTransaction = null;
          return first.future;
        };
        for (var i = 0; i < taps; i++) {
          await w.tester.tap(find.byType(Switch).first);
          await w.tester.pump(const Duration(milliseconds: 100));
        }
        await w.wait(const Duration(seconds: 3));
        first.complete();
        await w.wait(const Duration(seconds: 10));
        await expectOpen(w, p, a, taps == 2);
      });
    }

    switchTest('a tap without internet reaches the set when it is back', (w, p)
        async {
      final (a, b) = await settingsOnB(w);
      b.firestore.offline();
      await flip(w);
      await w.wait(const Duration(seconds: 40));
      expect(a.stage!.session.requestsOpen, isTrue);
      b.firestore.online();
      await w.wait(const Duration(seconds: 5));
      await expectOpen(w, p, a, false);
    });

    switchTest('a tap without internet does not end a newer pause in the set',
        (w, p) async {
      final (a, b) = await settingsOnB(w);
      await flip(w);
      expect(a.stage!.session.requestsOpen, isFalse);
      b.firestore.offline();
      await w.moment();
      await flip(w);
      await w.moment();
      a.controller.setRequestsOpen(true);
      await w.wait();
      a.controller.setRequestsOpen(false);
      await w.wait();
      b.firestore.online();
      await w.wait(const Duration(seconds: 10));
      await expectOpen(w, p, a, false, settings: true);
    });

    switchTest('a pause without internet in the set does not end a newer tap',
        (w, p) async {
      final (a, _) = await settingsOnB(w);
      await flip(w);
      a.firestore.offline();
      a.controller.setRequestsOpen(true);
      a.controller.setRequestsOpen(false);
      final paused = a.stage!.session.requestsOpenAtMs!;
      // The other device in the set, which has internet, took over the tap.
      await w.live.update({
        'requests.open': true,
        'requests.openAtMs': paused + 1000,
      });
      a.firestore.online();
      await a.firestore.hear(fromCache: false);
      await w.wait(const Duration(seconds: 10));
      expect(a.stage!.session.requestsOpen, isTrue);
      expect(((await w.liveData())['requests'] as Map)['open'], isTrue);
      expect(p.open['jar_1'], isTrue);
    });

    switchTest('a set that is joined or resumed keeps its pause from after the '
        'switch', (w, p) async {
      final (a, b) = await settingsOnB(w);
      await flip(w);
      await flip(w);
      await w.moment();
      a.controller.setRequestsOpen(false);
      await w.wait();
      await b.join();
      expect(b.stage!.session.requestsOpen, isFalse);
      await w.tester.pumpWidget(const SizedBox());

      final again = await a.restart('dev_a');
      unawaited(again.controller.resumeStored());
      await w.wait(const Duration(seconds: 10));
      expect(again.stage, isNotNull);
      await expectOpen(w, p, again, false, settings: true);
    });

    switchTest('a set that is resumed takes over a switch from meanwhile',
        (w, p) async {
      final (a, _) = await settingsOnB(w);
      final id = a.stage!.session.id;
      a.close();
      await w.moment();
      await flip(w);
      final again = await w.device('dev_a', prefs: a.prefs);
      unawaited(again.controller.resumeStored());
      await w.wait(const Duration(seconds: 10));
      expect(again.stage!.session.id, id);
      await expectOpen(w, p, again, false);
    });

    switchTest('a pause in the set stays when a song is deleted there', (w, p)
        async {
      final (a, _) = await settingsOnB(w);
      a.controller.setRequestsOpen(false);
      await w.wait();
      await w.tester.tap(find.byTooltip('Delete song'));
      await w.wait(OfflineWorld.second);
      final doc = await w.db.doc('users/$uid/bands/$band').get();
      final settings = doc.data()!['bandSettings'] as Map;
      expect((settings['songRequests'] as Map)['songs'], isEmpty);
      await expectOpen(w, p, a, false, settings: true);
    });

    switchTest('an app that does not note the time of a press: the pause it '
        'wrote stays', (w, p) async {
      final (a, _) = await settingsOnB(w);
      await flip(w);
      await flip(w);
      await w.live.update({'requests': FieldValue.delete()});
      await w.live.update({
        'requests': {'open': false, 'statuses': <String>[], 'updatedAtMs': 1},
      });
      await w.wait(const Duration(seconds: 10));
      expect(a.stage!.session.requestsOpen, isFalse);
      expect(p.open['jar_1'], isFalse);
      await flip(w);
      await flip(w);
      await expectOpen(w, p, a, true);
    });

    switchTest('leaves the set of another band alone', (w, p) async {
      final (a, b) = await settingsOnB(w);
      await w.db.doc('users/$uid/bands/band_2').set({
        'name': 'Second',
        'createdAtMs': 2,
        'bandSettings': const BandSettings(songRequests: _songs).toJson(),
      });
      await w.wait();
      await b.container.read(appStateProvider.notifier).saveSongRequests(
          b.container.read(accountDataRepositoryProvider),
          'band_2',
          _songs.copyWith(enabled: false).switchedAt(DateTime.now()));
      await w.wait();
      expect(a.stage!.session.requestsOpen, isTrue);
      expect(((await w.liveData())['requests'] as Map)['open'], isTrue);
    });
  });

  for (final revoked in [true, false]) {
    accountTest(
        revoked
            ? '"Revoke" on a device that only joined ends the set of a leader '
                'without internet: the page is closed'
            : '"Stop" on a device that only joined, while the leader has no '
                'internet, closes the page', (w, p) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      a.firestore.offline();
      p.heard.clear();
      // The sign-in still works while the app ends the set.
      if (revoked) {
        await b.controller.accountSignedOut(uid, open: true);
      } else {
        await b.stop();
      }
      expect((await w.liveData())['active'], isFalse);
      expect(p.open['jar_1'], isFalse);
    });
  }

  accountTest(
      'a device that only joined closes the page as soon as the set is over, '
      'and not after the last tips', (w, p) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final b = await w.device('dev_b');
    b.firestore.missesTips = true;
    await b.join();
    a.firestore.offline();
    final tips = b.firestore.slow['tips'] = Gate();
    p.heard.clear();
    var stopped = false;
    unawaited(b.controller.stop().whenComplete(() => stopped = true));
    await w.wait(const Duration(seconds: 1));
    expect(tips.asked, isTrue);
    expect(stopped, isFalse);
    expect((await w.liveData())['active'], isFalse);
    expect(p.open['jar_1'], isFalse);
    tips.open.complete();
    await w.wait(const Duration(seconds: 5));
    expect(stopped, isTrue);
  });

  group('the app itself notices that the artist signed this device out', () {
    for (final joined in [true, false]) {
      accountTest(
          joined
              ? 'where it only joined, the page stays as it is'
              : 'where it runs the set, the page is closed', (w, p) async {
        final a = await w.device('dev_a');
        await a.goLive();
        final out = joined ? await w.device('dev_b') : a;
        if (joined) await out.join();
        p.heard.clear();
        // Its sign-in ends only after the set.
        out.firestore.refuse = firestoreError('permission-denied');
        await out.controller
            .accountSignedOut(uid, open: true)
            .catchError((Object _) {});
        await w.wait(const Duration(seconds: 40));
        expect(out.stage, isNull);
        expect(p.open['jar_1'], joined);
        if (joined) expect(p.heard.where((m) => m['open'] == false), isEmpty);
      });
    }
  });
}
