import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/state/providers.dart';

import 'offline_world.dart';

/// Goal and vessel change on two devices while one of them has no internet.
/// The news of the settings always arrive here, those of the set do not.
void lookTest(String name, Future<void> Function(OfflineWorld w) body) =>
    offlineTest(name, body, follow: true);

void main() {
  /// Every size the account's set was given, in order.
  Future<List<int>> open(OfflineWorld w) async {
    await w.db.doc('users/$uid/settings/app').set(
        const AppSettings(stage: StageSettings(vessel: JarVessel.jar1))
            .toJson());
    final sizes = <int>[];
    final sub = w.live.snapshots().listen((snap) {
      final size = snap.data()?['capacityMinor'] as int?;
      if (size != null && (sizes.isEmpty || sizes.last != size)) {
        sizes.add(size);
      }
    });
    addTearDown(sub.cancel);
    return sizes;
  }

  Future<void> pick(OfflineWorld w, Device d, JarVessel vessel) async {
    d.container.read(appStateProvider.notifier).updateSettings((s) =>
        s.copyWith(
            stage: s.stage.copyWith(vessel: vessel, clearCapacityOverride: true)));
    d.controller.fitVessel();
    await w.wait();
  }

  JarVessel vessel(Device d) =>
      d.container.read(appStateProvider).settings.stage.vessel;

  Future<void> backOnline(OfflineWorld w, Device d) async {
    d.firestore.online();
    await d.firestore.hear(fromCache: false);
    await w.wait(const Duration(seconds: 20));
  }

  Future<void> expectSet(OfflineWorld w, List<Device> devices,
      {required int goal, required int size}) async {
    final live = await w.liveData();
    expect((live['goalMinor'], live['capacityMinor']), (goal, size));
    for (final d in devices) {
      final session = d.stage!.session;
      expect((session.goalMinor, session.capacityMinor), (goal, size));
    }
  }

  // The goal in Auto is the size. Every other vessel has its own.
  for (final (picked, atOldGoal, atNewGoal) in [
    (JarVessel.auto, 50000, 80000),
    (JarVessel.hat, 10000, 10000),
  ]) {
    group('the goal changes without internet, ${picked.name} is picked on '
        'another device meanwhile:', () {
      lookTest('the vessel is known before the goal is sent', (w) async {
        final sizes = await open(w);
        final tablet = await w.device('tablet');
        final phone = await w.device('phone');
        await tablet.goLive(goal: 50000);
        await phone.join();
        tablet.firestore.offline();
        await tablet.firestore.hear(fromCache: true);
        tablet.controller.editGoal(80000);
        await pick(w, phone, picked);
        await expectSet(w, [phone], goal: 50000, size: atOldGoal);

        await backOnline(w, tablet);
        expect(vessel(tablet), picked);
        await expectSet(w, [tablet, phone], goal: 80000, size: atNewGoal);
        expect(sizes, [...{25000, atOldGoal, atNewGoal}]);
      });

      lookTest('the goal is sent before the vessel is known', (w) async {
        final sizes = await open(w);
        final tablet = await w.device('tablet');
        final outside = await w.device('outside');
        await tablet.goLive(goal: 50000);
        tablet.firestore.offline();
        await tablet.firestore.hear(fromCache: true);
        tablet.controller.editGoal(80000);
        await w.wait();
        // What the other device made of its pick.
        await w.live.update({'capacityMinor': atOldGoal});
        await backOnline(w, tablet);
        expect(vessel(tablet), JarVessel.jar1);
        await expectSet(w, [tablet], goal: 80000, size: atOldGoal);

        // Now the news of the pick itself.
        await pick(w, outside, picked);
        expect(vessel(tablet), picked);
        await expectSet(w, [tablet], goal: 80000, size: atNewGoal);
        expect(sizes, [...{25000, atOldGoal, atNewGoal}],
            reason: 'the old jar never comes back');
      });
    });
  }

  lookTest(
      'a vessel picked without internet gives way to one picked elsewhere '
      'before it was sent', (w) async {
    final sizes = await open(w);
    final tablet = await w.device('tablet');
    final outside = await w.device('outside');
    await tablet.goLive(goal: 50000);
    tablet.firestore.offline();
    await tablet.firestore.hear(fromCache: true);
    await pick(w, tablet, JarVessel.jar2);
    expect(tablet.stage!.session.capacityMinor, 50000, reason: 'here at once');
    await pick(w, outside, JarVessel.hat);
    expect(sizes, [25000]);

    await backOnline(w, tablet);
    await expectSet(w, [tablet], goal: 50000, size: 10000);
    expect(sizes, [25000, 10000]);
  });

  for (final here in [true, false]) {
    lookTest(
        'a set starts without internet and the vessel changes '
        '${here ? 'on it' : 'elsewhere'} before the account knows the set',
        (w) async {
      final sizes = await open(w);
      final tablet = await w.device('tablet');
      final outside = await w.device('outside');
      tablet.firestore.offline();
      await tablet.goLive(goal: 50000);
      await pick(w, here ? tablet : outside, JarVessel.hat);
      tablet.controller.editGoal(80000);
      await w.wait(const Duration(seconds: 20));
      expect((await w.live.get()).exists, isFalse);

      await backOnline(w, tablet);
      expect(vessel(tablet), JarVessel.hat);
      expect((await w.liveData())['sessionId'], tablet.stage!.session.id);
      await expectSet(w, [tablet], goal: 80000, size: 10000);
      expect(sizes.last, 10000);
    });
  }

  lookTest(
      'a set started without internet leaves the one that runs by then alone',
      (w) async {
    await open(w);
    final tablet = await w.device('tablet');
    tablet.firestore.offline();
    await tablet.goLive(goal: 50000);
    await w.moment();
    final now = DateTime.now().millisecondsSinceEpoch;
    final other = {
      'active': true,
      'bandId': band,
      'sessionId': 'ses_other',
      'startedAtMs': now,
      'currency': 'usd',
      'goalMinor': 7700,
      'capacityMinor': 7700,
      'leaderDeviceId': 'phone',
      'leaderLeaseUntilMs': now + 45000,
    };
    await w.live.set(other);
    await pick(w, tablet, JarVessel.hat);
    tablet.controller.editGoal(80000);
    await backOnline(w, tablet);
    expect(tablet.stage, isNull);
    expect(await w.liveData(), other);
  });

  lookTest('a size that was refused goes with the next renewal of the lease',
      (w) async {
    final sizes = await open(w);
    final tablet = await w.device('tablet');
    final outside = await w.device('outside');
    await tablet.goLive(goal: 50000);
    tablet.firestore.offline();
    await pick(w, outside, JarVessel.hat);
    final tries = tablet.firestore.transactions;
    await w.wait(const Duration(seconds: 20));
    expect(tablet.firestore.transactions - tries, lessThanOrEqualTo(6),
        reason: 'one with each beat of 4 s, not again and again');
    tablet.firestore.online();
    await w.wait(const Duration(seconds: 5));
    await expectSet(w, [tablet], goal: 50000, size: 10000);
    expect(sizes, [25000, 10000]);
  });

  lookTest('a size the set already has still reaches this device', (w) async {
    await open(w);
    final tablet = await w.device('tablet');
    final outside = await w.device('outside');
    await tablet.goLive(goal: 50000);
    tablet.firestore.offline();
    await pick(w, outside, JarVessel.hat);
    // Another device in the set was faster, and its news were skipped here.
    await w.live.update({'capacityMinor': 10000, 'capacityUpdatedAtMs': 1});
    tablet.firestore.deaf = true;
    tablet.firestore.online();
    await w.wait(const Duration(seconds: 5));
    await expectSet(w, [tablet], goal: 50000, size: 10000);
    expect((await w.liveData())['capacityUpdatedAtMs'], 1,
        reason: 'nothing to write');
  });

  offlineTest('with Auto a new goal and its size arrive in one step', (w) async {
    await open(w);
    final tablet = await w.device('tablet');
    await tablet.goLive(goal: 50000);
    await pick(w, tablet, JarVessel.auto);
    final seen = <(Object?, Object?)>{};
    final sub = w.live.snapshots().listen((snap) =>
        seen.add((snap.data()?['goalMinor'], snap.data()?['capacityMinor'])));
    addTearDown(sub.cancel);
    await w.wait();
    tablet.controller.editGoal(80000);
    await w.wait();
    expect(seen, {(50000, 50000), (80000, 80000)});
  });
}
