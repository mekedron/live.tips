import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/currencies.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/suggested_amounts.dart';
import 'package:live_tips/state/providers.dart';

import 'offline_world.dart';

/// How much a vessel holds in every currency, and that a running set keeps the
/// size it has.
void main() {
  final vessels = [
    for (final v in JarVessel.values)
      if (v != JarVessel.auto) v,
  ];

  int size(JarVessel v, String currency) => StageSettings(vessel: v)
      .resolvedCapacityMinor(goalMinor: 1, currency: currency);

  group('the size of a vessel', () {
    test('euro, dollar and pound', () {
      const today = {
        'caviar': 2000,
        'tin': 5000,
        'mug': 10000,
        'hat': 10000,
        'jar05': 12500,
        'guitar-case': 12500,
        'jar1': 25000,
        'cauldron': 25000,
        'jar2': 50000,
        'chest': 50000,
        'stage': 50000,
        'jar3': 100000,
        'jar5': 150000,
        'bucket': 300000,
        'bowl': 600000,
        'pint': 1000,
      };
      for (final currency in ['eur', 'usd', 'gbp']) {
        expect({for (final v in vessels) v.wire: size(v, currency)}, today);
      }
    });

    test('a beer mug in forint, baht and yen', () {
      expect(size(JarVessel.mug, 'huf'), 40000 * 100);
      expect(size(JarVessel.mug, 'thb'), 2000 * 100);
      expect(size(JarVessel.mug, 'jpy'), 10000);
      expect(size(JarVessel.mug, 'HUF'), 40000 * 100);
    });

    test('a small tip fills the same part of it in every currency', () {
      for (final currency in kNewFlowCurrencies) {
        for (final v in vessels) {
          expect(smallTip(currency) / size(v, currency),
              500 / size(v, 'eur'),
              reason: '$currency, ${v.wire}');
        }
      }
    });

    int sizeOf(StageSettings s, String currency) =>
        s.resolvedCapacityMinor(goalMinor: 777, currency: currency);

    test('is the goal under Auto', () {
      const auto = StageSettings(vessel: JarVessel.auto);
      for (final currency in ['huf', 'jpy', 'eur']) {
        expect(sizeOf(auto, currency), 777);
      }
    });

    test('that the artist chose counts only where the number means as much',
        () {
      const euros = StageSettings(
          capacityOverrideMinor: 11000, capacityCurrency: 'eur');
      for (final currency in ['eur', 'EUR', 'usd', 'gbp']) {
        expect(sizeOf(euros, currency), 11000, reason: currency);
      }
      expect(sizeOf(euros, 'huf'), 40000 * 100);
      expect(sizeOf(euros, 'sek'), 1000 * 100);

      const forint = StageSettings(
          capacityOverrideMinor: 100000 * 100, capacityCurrency: 'huf');
      expect(sizeOf(forint, 'huf'), 100000 * 100);
      expect(sizeOf(forint, 'eur'), 10000);
      const small = StageSettings(
          capacityOverrideMinor: 1500 * 100, capacityCurrency: 'huf');
      expect(sizeOf(small, 'huf'), 1500 * 100, reason: 'chosen in forint');
    });

    test('that an older app saved without a currency stays, unless one small '
        'tip fills it', () {
      const hundredTen = StageSettings(capacityOverrideMinor: 11000);
      expect(sizeOf(hundredTen, 'huf'), 40000 * 100);
      const large = StageSettings(capacityOverrideMinor: 100000 * 100);
      expect(sizeOf(large, 'huf'), 100000 * 100);
      // A beer for 5, or for less.
      for (final minor in [500, 450]) {
        final beer = StageSettings(
            vessel: JarVessel.pint, capacityOverrideMinor: minor);
        for (final currency in ['eur', 'usd', 'gbp']) {
          expect(sizeOf(beer, currency), minor, reason: currency);
        }
      }
    });
  });

  test('an older size is one that this app would not give', () {
    bool older(StageSettings s, int minor, String currency) =>
        s.isOlderSize(minor, currency);
    const mug = StageSettings();
    expect(older(mug, 10000, 'huf'), isTrue);
    expect(older(mug, 100, 'jpy'), isTrue);
    expect(older(mug, 5000, 'huf'), isFalse, reason: 'the size of a tin');
    for (final currency in ['eur', 'usd', 'gbp']) {
      for (final v in vessels) {
        expect(older(StageSettings(vessel: v), size(v, currency), currency),
            isFalse);
      }
    }
    expect(
        older(const StageSettings(capacityOverrideMinor: 11000), 11000, 'huf'),
        isTrue,
        reason: 'an older app gives a vessel in forint the 110 euros');
    expect(
        older(const StageSettings(capacityOverrideMinor: 11000), 10000, 'huf'),
        isFalse);
    expect(
        older(const StageSettings(capacityOverrideMinor: 11000), 11000, 'eur'),
        isFalse);
    expect(older(const StageSettings(vessel: JarVessel.auto), 0, 'huf'),
        isFalse);
  });

  test('"Auto" picks the same vessel for the same goal in every currency', () {
    expect(JarVessel.forGoal(40000 * 100, 'huf'), JarVessel.mug);
    expect(JarVessel.forGoal(40001 * 100, 'huf'), JarVessel.jar05);
    for (final currency in kNewFlowCurrencies) {
      for (final euros in [0, 5, 20, 45, 100, 120, 200, 500, 2500, 100000]) {
        expect(JarVessel.forGoal(likeEuros(euros, currency), currency),
            JarVessel.forGoal(euros * 100, 'eur'),
            reason: '$currency, $euros euros');
      }
    }
  });

  group('a set in forint', () {
    /// A device of a Hungarian artist.
    Future<Device> device(OfflineWorld w, String id) async {
      await w.db
          .doc('users/$uid/bands/$band')
          .set({'name': 'The Sondheims', 'createdAtMs': 1, 'currency': 'huf'});
      final device = await w.device(id);
      expect(device.container.read(appStateProvider).currency, 'huf');
      return device;
    }

    offlineTest('has a fitting goal after a saved 100, and saves it at the start',
        (w) async {
      final doc = w.db.doc('users/$uid/bands/$band');
      await doc.set({
        'name': 'The Sondheims',
        'createdAtMs': 1,
        'currency': 'huf',
        'bandSettings': {'lastGoalMinor': 10000},
      });
      Future<Object?> saved() async =>
          ((await doc.get()).data()!['bandSettings'] as Map)['lastGoalMinor'];
      final a = await w.device('dev_a');
      AppState app() => a.container.read(appStateProvider);
      expect(app().activeAccount!.country, isNull);
      expect(app().goalMinor, 4000000);
      expect((app().band.lastGoalMinor, await saved()), (10000, 10000),
          reason: 'reading it writes nothing');

      await a.goLive(goal: app().goalMinor);
      expect(a.stage!.session.goalMinor, 4000000);
      expect(await saved(), 4000000);

      // 100 typed during the set is the goal of this set.
      a.controller.editGoal(10000);
      await w.wait();
      expect(a.stage!.session.goalMinor, 10000);
      expect((await w.liveData())['goalMinor'], 10000);
    });

    offlineTest(
        'keeps its goal when the band changes to euro, and a goal saved then is '
        'still one in forint', follow: true, (w) async {
      final doc = w.db.doc('users/$uid/bands/$band');
      final a = await device(w, 'dev_a');
      AppState app() => a.container.read(appStateProvider);
      a.container.listen(appStateProvider, (_, _) {});
      await a.goLive(goal: 6000000);

      await doc.update({'currency': 'eur'});
      await w.wait();
      expect(a.stage!.session.goalMinor, 6000000);
      a.controller.editGoal(8000000);
      await w.wait();
      expect(a.stage!.session.goalMinor, 8000000);
      expect((await w.liveData())['goalMinor'], 8000000);
      await a.controller.stop();
      await w.wait(const Duration(seconds: 5));

      expect((app().currency, app().goalMinor), ('eur', 10000));
      await doc.update({'currency': 'huf'});
      await w.wait();
      expect((app().currency, app().goalMinor), ('huf', 8000000));
    });

    for (final (how, end, :joins, :offline) in <(
      String,
      Future<void> Function(Device here, Device there), {
      bool joins,
      bool offline,
    })>[
      (
        'here',
        (here, _) => here.controller.stop(),
        joins: false,
        offline: false,
      ),
      (
        'on the other device',
        (_, there) => there.controller.stop(),
        joins: false,
        offline: false,
      ),
      (
        // No other news comes with the end.
        'on the other device, and its record comes later',
        (here, _) => here.world.live.update({'active': false}),
        joins: true,
        offline: false,
      ),
      (
        'here without a connection',
        (here, _) => here.controller.stop(),
        joins: false,
        offline: true,
      ),
    ]) {
      offlineTest(
          'ends $how, after the other device changed the band to euro: the next '
          'one is in euro, and what was changed here stays', follow: true,
          (w) async {
        final doc = w.db.doc('users/$uid/bands/$band');
        final here = await device(w, 'dev_a');
        final there = await w.device('dev_b');
        AppState app() => here.container.read(appStateProvider);
        here.container.listen(appStateProvider, (_, _) {});
        final (first, second) = joins ? (there, here) : (here, there);
        await first.goLive(goal: 6000000);
        await second.join();

        await doc.update({'currency': 'eur', 'name': 'Duna Duo'});
        await w.wait();
        if (offline) here.firestore.offline();
        final notifier = here.container.read(appStateProvider.notifier);
        await notifier
            .updateBand((band) => band.copyWith(qrMode: QrMode.stripe));
        here.controller.editGoal(8000000);
        await w.wait(const Duration(seconds: 5));
        unawaited(end(here, there));
        await w.wait(const Duration(seconds: 60));

        expect(here.stage, isNull);
        expect((app().currency, app().goalMinor), ('eur', 10000));
        expect(app().activeAccount!.name, 'Duna Duo');
        expect(app().band.qrMode, QrMode.stripe);
        expect(app().band.lastGoalMinor, 8000000);

        here.firestore.online();
        await w.wait(const Duration(seconds: 30));
        await here.goLive(goal: app().goalMinor);
        expect(here.stage!.session.currency, 'eur');
        expect(here.stage!.session.goalMinor, 10000);
      });
    }

    Future<void> tip(OfflineWorld w, String set, String id, int forint) async {
      await w.setDoc(set).collection('tips').doc(id).set({
        ...fanTip(id, amount: forint * 100).toJson(),
        'currency': 'huf',
      });
      await w.wait();
    }

    Future<void> look(Device d, StageSettings Function(StageSettings) change) =>
        d.container.read(appStateProvider.notifier).updateSettings(
            (s) => s.copyWith(stage: change(s.stage)));

    offlineTest(
        'that an older app started keeps its size, total and full jars when '
        'this app joins it, changes the colours, and comes back to it',
        (w) async {
      // What an older app writes: a beer mug of 100 forint.
      const id = 'ses_old';
      await w.setDoc(id).set({
        'id': id,
        'startedAtMs': inThePast,
        'currency': 'huf',
        'goalMinor': 4000000,
        'capacityMinor': 10000,
      });
      await w.live.set({
        'active': true,
        'bandId': band,
        'sessionId': id,
        'startedAtMs': inThePast,
        'currency': 'huf',
        'goalMinor': 4000000,
        'capacityMinor': 10000,
        'leaderDeviceId': 'dev_old',
        'leaderLeaseUntilMs': DateTime.now()
            .add(const Duration(days: 1))
            .millisecondsSinceEpoch,
      });
      var a = await device(w, 'dev_a');
      await a.join();
      await tip(w, id, 'relay_1', 2050);

      Future<void> unchanged(String when) async {
        await w.wait(const Duration(seconds: 5));
        final set = a.stage!.session;
        expect(
            (set.capacityMinor, set.totalMinor, set.bankedJars,
                set.currentJarMinor),
            (10000, 205000, 20, 5000),
            reason: when);
        expect((await w.liveData())['capacityMinor'], 10000, reason: when);
      }

      await unchanged('joined');
      await look(a, (s) => s.copyWith(theme: JarTheme.nordSky));
      await unchanged('other colours');
      a.controller.editGoal(5000000);
      await unchanged('another goal, which is not the size of a mug');
      a = await a.restart('dev_a');
      expect(await a.controller.resumeStored(), isTrue);
      await unchanged('resumed');
      await look(a, (s) => s.copyWith(theme: JarTheme.rosePulse));
      await unchanged('other colours after that');
    });

    offlineTest(
        'has the usual size after 110 euros were chosen for another profile, '
        'and one that runs with 110 forint keeps its count', (w) async {
      final a = await device(w, 'dev_a');
      await look(
          a,
          (s) => s.copyWith(
              capacityOverrideMinor: 11000, capacityCurrency: 'eur'));
      await a.goLive(goal: 4000000);
      expect((await w.liveData())['capacityMinor'], 4000000);

      // The set of an app that did not know better.
      final id = a.stage!.session.id;
      await w.live.update({'capacityMinor': 11000});
      await w.wait();
      await tip(w, id, 'relay_1', 2000);
      final set = a.stage!.session;
      expect((set.capacityMinor, set.bankedJars), (11000, 18));
      await look(a, (s) => s.copyWith(theme: JarTheme.nordSky));
      await w.wait(const Duration(seconds: 5));
      final b = await a.restart('dev_a');
      expect(await b.controller.resumeStored(), isTrue);
      await w.wait(const Duration(seconds: 5));
      final back = b.stage!.session;
      expect((back.capacityMinor, back.bankedJars), (11000, 18));
      expect((await w.liveData())['capacityMinor'], 11000);
    });

    offlineTest('that this app starts has the same full jars in an older app',
        (w) async {
      final a = await device(w, 'dev_a');
      await a.goLive(goal: 4000000);
      final id = a.stage!.session.id;
      expect((await w.liveData())['capacityMinor'], 4000000);
      for (var i = 0; i < 5; i++) {
        await tip(w, id, 'relay_$i', 20000);
      }
      expect(a.stage!.session.bankedJars, 2);

      // An older app takes the size from the set and never asks its vessel.
      final live = await w.liveData();
      final older = LiveSession(
        id: id,
        startedAt: DateTime.now(),
        currency: live['currency'] as String,
        goalMinor: live['goalMinor'] as int,
        capacityMinor: live['capacityMinor'] as int?,
      );
      a.stage!.session.tips.forEach(older.addTipAttributed);
      expect(older.bankedJars, 2);
      expect(older.jarPct, a.stage!.session.jarPct);
    });

    offlineTest(
        'follows an older app that changes the vessel, and does not answer',
        (w) async {
      final a = await device(w, 'dev_a');
      await a.goLive(goal: 4000000);
      final id = a.stage!.session.id;
      await tip(w, id, 'relay_1', 2000);
      expect(a.stage!.session.bankedJars, 0);

      // The tin of an older app: 50 forint.
      await w.live.update({'capacityMinor': 5000});
      await w.wait(const Duration(seconds: 30));
      expect((await w.liveData())['capacityMinor'], 5000);
      expect(a.stage!.session.capacityMinor, 5000);
      expect(a.stage!.session.bankedJars, 40);
      expect(a.stage!.session.totalMinor, 200000);
    });
  });
}

final inThePast =
    DateTime.now().subtract(const Duration(minutes: 5)).millisecondsSinceEpoch;
