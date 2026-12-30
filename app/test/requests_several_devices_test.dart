import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/poster.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/features/requests/requests_screen.dart';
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
      'a price changed on the tablet during the set of the phone: a change of '
      'the songs or the goal on the phone keeps it', (w, p) async {
    final phone = await w.device('dev_a');
    await phone.goLive();
    await w.db.doc('users/$uid/bands/$band').update(
        {'bandSettings.songRequests.defaultPriceMinor': 5900});
    await w.wait();
    final app = phone.container.read(appStateProvider.notifier);
    AppState shown() => phone.container.read(appStateProvider);
    expect(shown().band.songRequests.defaultPriceMinor, 5900);

    // Ticking Card in "Song requests".
    await app.saveSongRequests(
        phone.container.read(accountDataRepositoryProvider),
        shown().storageId,
        shown().band.songRequests.copyWith(methods: ['revolut', 'stripe']));
    phone.controller.editGoal(20000);
    await w.wait();
    final stored = (await w.db.doc('users/$uid/bands/$band').get())
        .data()!['bandSettings'] as Map;
    expect((stored['songRequests'] as Map)['defaultPriceMinor'], 5900);
    expect((stored['songRequests'] as Map)['methods'], ['revolut', 'stripe']);
    expect(stored['lastGoalMinor'], 20000);

    await phone.controller.stop();
    await w.wait();
    expect(shown().band.songRequests.defaultPriceMinor, 5900,
        reason: 'also after the set, without a restart');
  }, follow: true);

  group('the band is changed on the tablet during the set of the phone, and '
      'the phone', () {
    final amounts =
        SuggestedAmounts(currency: 'usd', amounts: [1000, 3000, 5000]);

    /// Runs [onPhone] after the tablet's change, and gives what is stored then.
    void phoneTest(
            String name,
            Future<void> Function(Device phone, AppStateNotifier app) onPhone,
            void Function(BandSettings stored) check,
            {BandSettings? before,
            Map<String, Object?> theirs = const {}}) =>
        accountTest(name, (w, p) async {
          final doc = w.db.doc('users/$uid/bands/$band');
          if (before != null) {
            await doc.update({
              'bandSettings': before.copyWith(songRequests: _songs).toJson(),
            });
          }
          final phone = await w.device('dev_a');
          await phone.goLive();
          await doc.update({
            'bandSettings.suggestedAmounts': amounts.toJson(),
            'bandSettings.qrMode': QrMode.stripe.wire,
            'bandSettings.poster.headline': 'Tip the band',
            'bandSettings.songRequests.defaultPriceMinor': 5900,
            ...theirs,
          });
          await w.wait();
          await onPhone(
              phone, phone.container.read(appStateProvider.notifier));
          await w.wait();
          final stored = BandSettings.fromJson(
              ((await doc.get()).data()!['bandSettings'] as Map).cast());
          expect(stored.songRequests.defaultPriceMinor, 5900);
          check(stored);
        }, follow: true);

    BandSettings shown(Device phone) =>
        phone.container.read(appStateProvider).band;

    phoneTest('changes the goal: the amounts, the QR code and the poster stay',
        (phone, app) async => phone.controller.editGoal(20000), (stored) {
      expect(stored.lastGoalMinor, 20000);
      expect(stored.suggestedAmounts, amounts);
      expect(stored.qrMode, QrMode.stripe);
      expect(stored.poster.headline, 'Tip the band');
    });

    phoneTest('changes the look of the poster: the tablet\'s words stay on it',
        (phone, app) async {
      await app.updateBand((band) => band.copyWith(
          poster: band.poster.copyWith(theme: PosterTheme.goldOnBlack)));
    }, (stored) {
      expect(stored.poster.theme, PosterTheme.goldOnBlack);
      expect(stored.poster.headline, 'Tip the band');
      expect(stored.suggestedAmounts, amounts);
      expect(stored.qrMode, QrMode.stripe);
    });

    phoneTest('changes what the QR code opens: the rest stays',
        (phone, app) =>
            app.updateBand((band) => band.copyWith(qrMode: QrMode.stripe)),
        (stored) {
      expect(stored.qrMode, QrMode.stripe);
      expect(stored.suggestedAmounts, amounts);
      expect(stored.poster.headline, 'Tip the band');
      expect(stored.lastGoalMinor, 30000);
    }, theirs: {
      'bandSettings.qrMode': QrMode.connected.wire,
      'bandSettings.lastGoalMinor': 30000,
    });

    phoneTest('clears the amounts and the words of the poster: they stay '
        'cleared', (phone, app) async {
      expect(shown(phone).suggestedAmounts, isNotNull);
      await app.updateBand((band) => band.copyWith(
          suggestedAmounts: null, poster: band.poster.copyWith(headline: '')));
      phone.controller.editGoal(20000);
    }, (stored) {
      expect(stored.suggestedAmounts, isNull);
      expect(stored.poster.headline, '');
      expect(stored.poster.footer, 'See you soon');
      expect(stored.lastGoalMinor, 20000);
    },
        before: BandSettings(
            suggestedAmounts:
                SuggestedAmounts(currency: 'usd', amounts: [200, 500, 900]),
            poster: const PosterSettings(headline: 'Our first words')),
        theirs: {'bandSettings.poster.footer': 'See you soon'});

    phoneTest('sets the QR code back to what it was before the set: that is '
        'saved', (phone, app) async {
      expect(shown(phone).qrMode, QrMode.connected);
      await app.updateBand((band) => band.copyWith(qrMode: QrMode.connected));
    }, (stored) {
      expect(stored.qrMode, QrMode.connected);
      expect(stored.suggestedAmounts, amounts);
    }, before: const BandSettings(qrMode: QrMode.connected));

    phoneTest('sets the poster back to what it was before the set: that is '
        'saved', (phone, app) async {
      await app.updateBand((band) => band.copyWith(
          poster: band.poster.copyWith(
              headline: 'Our first words', theme: PosterTheme.goldOnBlack)));
    }, (stored) {
      expect(stored.poster.headline, 'Our first words');
      expect(stored.poster.theme, PosterTheme.goldOnBlack);
      expect(stored.poster.footer, 'See you soon');
      expect(stored.qrMode, QrMode.stripe);
    },
        before: const BandSettings(
            poster: PosterSettings(
                headline: 'Our first words', theme: PosterTheme.goldOnBlack)),
        theirs: {
          'bandSettings.poster.theme': PosterTheme.values
              .firstWhere((theme) => theme != PosterTheme.goldOnBlack)
              .wire,
          'bandSettings.poster.footer': 'See you soon',
        });
  });

  accountTest(
      'the tablet raises the goal of the set, and the phone sets it back: the '
      'next set starts from that', (w, p) async {
    final phone = await w.device('dev_a');
    final tablet = await w.device('dev_b');
    AppState app() => phone.container.read(appStateProvider);
    phone.container.listen(appStateProvider, (_, _) {});
    await phone.goLive(goal: 6000);
    await tablet.join();
    tablet.controller.editGoal(8000);
    await w.wait();
    expect(phone.stage!.session.goalMinor, 8000);

    phone.controller.editGoal(6000);
    await w.wait();
    expect(phone.stage!.session.goalMinor, 6000);
    final doc = (await w.db.doc('users/$uid/bands/$band').get()).data()!;
    expect((doc['bandSettings'] as Map)['lastGoalMinor'], 6000);

    unawaited(phone.controller.stop());
    await w.wait(const Duration(seconds: 60));
    expect(phone.stage, isNull);
    expect(app().goalMinor, 6000);
  }, follow: true);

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
