import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/vessel_count.dart';
import 'package:live_tips/state/providers.dart';

import 'offline_world.dart';

/// All devices of a set show the same number of full vessels and the same fill,
/// whatever each of them missed. In dollars: a tin holds 50, a mug 100, a jar of
/// two litres 500.
void main() {
  const tin = 5000, mug = 10000, jar2 = 50000;

  void countTest(String name, Future<void> Function(OfflineWorld w) body) =>
      offlineTest(name, (w) async {
        await w.db.doc('users/$uid/settings/app').set(
            const AppSettings(stage: StageSettings(vessel: JarVessel.jar2))
                .toJson());
        await body(w);
      }, follow: true);

  Future<Device> device(OfflineWorld w, String id) async =>
      (await w.device(id))..firestore.missesTips = true;

  /// A set on the phone, and the tablet in it.
  Future<(Device, Device, String)> twoDevices(OfflineWorld w,
      {int goal = 60000}) async {
    final phone = await device(w, 'phone');
    final tablet = await device(w, 'tablet');
    await phone.goLive(goal: goal);
    await tablet.join();
    return (phone, tablet, phone.stage!.session.id);
  }

  Future<void> tip(OfflineWorld w, String set, String id, int amount,
      {DateTime? at}) async {
    await w
        .setDoc(set)
        .collection('tips')
        .doc(id)
        .set(fanTip(id, amount: amount, at: at).toJson());
    await w.wait();
  }

  Future<void> pick(OfflineWorld w, Device d, JarVessel vessel) async {
    d.container.read(appStateProvider.notifier).updateSettings((s) =>
        s.copyWith(
            stage:
                s.stage.copyWith(vessel: vessel, clearCapacityOverride: true)));
    d.controller.fitVessel();
    await w.wait();
  }

  Future<void> offline(OfflineWorld w, Device d) async {
    d.firestore.offline();
    await d.firestore.hear(fromCache: true);
    await w.wait();
  }

  Future<void> online(OfflineWorld w, Device d) async {
    d.firestore.online();
    await d.firestore.hear(fromCache: false);
    await w.wait(const Duration(seconds: 10));
    d.firestore.tipsArrive();
    await w.wait(const Duration(seconds: 10));
  }

  /// An app from before this count: the size and nothing else.
  Future<void> olderApp(OfflineWorld w, int size, {int? goal}) async {
    await w.live.update({
      'goalMinor': ?goal,
      'capacityMinor': size,
      'capacityUpdatedAtMs': DateTime.now().millisecondsSinceEpoch,
    });
    await w.wait(const Duration(seconds: 5));
  }

  void expectCount(List<Device> devices,
      {required int size,
      required int total,
      required int full,
      required int open}) {
    for (final (i, d) in devices.indexed) {
      final set = d.stage!.session;
      expect(
          (set.capacityMinor, set.totalMinor, set.bankedJars,
              set.currentJarMinor, set.jarPct),
          (size, total, full, open, open / size),
          reason: 'device ${i + 1}');
    }
  }

  countTest('one device misses a small vessel and back on the other', (w) async {
    final (phone, tablet, set) = await twoDevices(w);
    await tip(w, set, 'a', 13000);
    await offline(w, tablet);
    await pick(w, phone, JarVessel.tin);
    await pick(w, phone, JarVessel.jar2);
    await tip(w, set, 'b', 1000);
    expectCount([phone], size: jar2, total: 14000, full: 2, open: 4000);
    expect(tablet.stage!.session.bankedJars, 0);

    await online(w, tablet);
    expectCount([phone, tablet], size: jar2, total: 14000, full: 2, open: 4000);
  });

  group('after a change of size', () {
    countTest('"Join" and "Resume session" count as the stage does', (w) async {
      var (phone, tablet, set) = await twoDevices(w);
      await tip(w, set, 'a', 6500);
      await pick(w, phone, JarVessel.tin);
      await pick(w, phone, JarVessel.mug);
      expectCount([phone, tablet], size: mug, total: 6500, full: 1, open: 1500);

      tablet = await tablet.restart('tablet');
      await tablet.join();
      expectCount([phone, tablet], size: mug, total: 6500, full: 1, open: 1500);

      phone = await phone.restart('phone');
      expect(await phone.controller.resumeStored(), isTrue);
      await w.wait(const Duration(seconds: 5));
      expectCount([phone, tablet], size: mug, total: 6500, full: 1, open: 1500);
    });

    countTest('a device resumes a set whose size changed without it', (w) async {
      var (phone, tablet, set) = await twoDevices(w);
      await tip(w, set, 'a', 13000);
      phone.close();
      await pick(w, tablet, JarVessel.tin);
      await pick(w, tablet, JarVessel.jar2);

      phone = await w.device('phone', prefs: phone.prefs);
      expect(await phone.controller.resumeStored(), isTrue);
      await w.wait(const Duration(seconds: 5));
      expectCount([phone, tablet],
          size: jar2, total: 13000, full: 2, open: 3000);
    });
  });

  group('both devices change the size while one is offline', () {
    countTest('and the one that was away is the last to send it', (w) async {
      final (phone, tablet, set) = await twoDevices(w);
      await tip(w, set, 'a', 4000);
      await offline(w, tablet);
      // The settings always arrive here, so the tablet picks last.
      await pick(w, phone, JarVessel.tin);
      await tip(w, set, 'b', 9000);
      await pick(w, tablet, JarVessel.mug);
      expect(tablet.stage!.session.totalMinor, 4000);

      await online(w, tablet);
      expectCount([phone, tablet], size: mug, total: 13000, full: 2, open: 3000);
    });

    countTest('and it lacks tips when it sends its size', (w) async {
      var (phone, tablet, set) = await twoDevices(w);
      await pick(w, phone, JarVessel.tin);
      await offline(w, tablet);
      await tip(w, set, 'a', 6500);
      expect(phone.stage!.session.bankedJars, 1);
      // Or the phone would send the size as well, and it knows the tip.
      phone.close();
      await pick(w, tablet, JarVessel.jar2);

      // It can write and ask again, and its listeners are not back yet.
      tablet.firestore.online();
      await w.wait(const Duration(seconds: 10));
      final live = await w.liveData();
      expect((live['capacityMinor'], live['bankedJars']), (jar2, 1));
      await online(w, tablet);
      phone = await w.device('phone', prefs: phone.prefs);
      expect(await phone.controller.resumeStored(), isTrue);
      await w.wait(const Duration(seconds: 5));
      expectCount([phone, tablet], size: jar2, total: 6500, full: 1, open: 1500);
    });

    countTest('and the lease goes on while it cannot hear the tips', (w) async {
      // Alone, or the other one would send the size.
      final phone = await device(w, 'phone');
      await phone.goLive(goal: 60000);
      phone.firestore.deaf = true;
      await pick(w, phone, JarVessel.tin);
      final before = await w.liveData();
      expect(before['capacityMinor'], jar2);
      await w.moment();
      await w.wait(const Duration(seconds: 10));
      final live = await w.liveData();
      expect(live['leaderLeaseUntilMs'],
          greaterThan(before['leaderLeaseUntilMs'] as int));
      expect(live['capacityMinor'], jar2);

      phone.firestore.deaf = false;
      await w.wait(const Duration(seconds: 10));
      expect((await w.liveData())['capacityMinor'], tin);
    });
  });

  group('several vessels are picked before a size can be sent', () {
    for (final tipsOnly in [false, true]) {
      countTest(
          'and stay full on one phone, ${tipsOnly ? 'when only the tips cannot '
              'be read' : 'offline'}', (w) async {
        final phone = await device(w, 'phone');
        await phone.goLive(goal: 60000);
        final set = phone.stage!.session.id;
        await tip(w, set, 'a', 13000);
        tipsOnly ? phone.firestore.deaf = true : await offline(w, phone);
        await pick(w, phone, JarVessel.tin);
        await pick(w, phone, JarVessel.jar2);
        await w.wait(const Duration(seconds: 10));
        expectCount([phone], size: jar2, total: 13000, full: 2, open: 3000);
        expect((await w.liveData())['bankedJars'], 0);

        phone.firestore.deaf = false;
        await online(w, phone);
        expectCount([phone], size: jar2, total: 13000, full: 2, open: 3000);
        final tablet = await device(w, 'tablet');
        await tablet.join();
        expectCount([tablet], size: jar2, total: 13000, full: 2, open: 3000);
      });
    }

    for (final (more, vessels, full, open) in [
      // The tablet has three tins, the phone one mug.
      ('offline', [JarVessel.tin, JarVessel.jar2], 3, 3000),
      // The tablet has one mug, the phone three tins.
      ('online', [JarVessel.mug, JarVessel.jar2], 3, 3000),
    ]) {
      countTest('on two devices, and the one $more has more full ones',
          (w) async {
        final (phone, tablet, set) = await twoDevices(w);
        await tip(w, set, 'a', 18000);
        await offline(w, tablet);
        for (final vessel in more == 'offline'
            ? [JarVessel.mug, JarVessel.jar2]
            : [JarVessel.tin, JarVessel.jar2]) {
          await pick(w, phone, vessel);
        }
        for (final vessel in vessels) {
          await pick(w, tablet, vessel);
        }
        expect(tablet.stage!.session.bankedJars, more == 'offline' ? 3 : 1);

        // The first tries fail. Later ones do not count anything again.
        tablet.firestore.failNext = 2;
        await online(w, tablet);
        expectCount([phone, tablet],
            size: jar2, total: 18000, full: full, open: open);
        await tip(w, set, 'b', 50000);
        expectCount([phone, tablet],
            size: jar2, total: 68000, full: full + 1, open: open);
      });
    }

    for (final own in [false, true]) {
      countTest(
          'and a device that was away adds no vessel that was never full, '
          '${own ? 'after a pick of its own' : 'without one'}', (w) async {
        final (phone, tablet, set) = await twoDevices(w);
        await pick(w, phone, JarVessel.tin);
        await tip(w, set, 'a', 4000);
        await offline(w, tablet);
        if (own) await pick(w, tablet, JarVessel.mug);
        await pick(w, phone, JarVessel.jar2);
        await tip(w, set, 'b', 10000);
        expectCount([phone], size: jar2, total: 14000, full: 0, open: 14000);

        // The settings with the other vessel arrive before the set does.
        tablet.firestore.online();
        tablet.controller.followVessel();
        await online(w, tablet);
        final size = phone.stage!.session.capacityMinor;
        final full = size == jar2 ? 0 : 1;
        expectCount([phone, tablet],
            size: size, total: 14000, full: full, open: 14000 - full * size);
      });
    }

    countTest('and a write that arrived without an answer counts once',
        (w) async {
      final (phone, tablet, set) = await twoDevices(w);
      await tip(w, set, 'a', 13000);
      phone.firestore.loseAnswers = 1;
      await pick(w, phone, JarVessel.tin);
      await pick(w, phone, JarVessel.jar2);
      await w.wait(const Duration(seconds: 15));
      expect(phone.firestore.loseAnswers, 0);
      expectCount([phone, tablet], size: jar2, total: 13000, full: 2, open: 3000);
    });
  });

  countTest('song requests do not wait for the size', (w) async {
    final phone = await device(w, 'phone');
    await phone.goLive(goal: 60000);
    phone.firestore.deaf = true;
    await pick(w, phone, JarVessel.tin);
    phone.controller.editGoal(70000);
    phone.controller.setRequestsOpen(true);
    await w.wait();
    var live = await w.liveData();
    expect((live['requests'] as Map)['open'], isTrue);
    expect((live['capacityMinor'], live['goalMinor']), (jar2, 60000));

    phone.firestore.deaf = false;
    await w.wait(const Duration(seconds: 10));
    live = await w.liveData();
    expect((live['capacityMinor'], live['goalMinor']), (tin, 70000));
  });

  group('tips around a change of size', () {
    countTest('arrive late on one device', (w) async {
      final (phone, tablet, set) = await twoDevices(w);
      tablet.firestore.deaf = true;
      await tip(w, set, 'a', 8000);
      await pick(w, phone, JarVessel.tin);
      await tip(w, set, 'b', 4000);
      tablet.firestore.deaf = false;
      await w.wait(const Duration(seconds: 5));
      tablet.firestore.tipsArrive();
      await w.wait();
      expectCount([phone, tablet], size: tin, total: 12000, full: 2, open: 2000);
    });

    countTest('are waited for while the listener is dead and transactions work',
        (w) async {
      final phone = await device(w, 'phone');
      await phone.goLive(goal: 60000);
      await pick(w, phone, JarVessel.tin);
      phone.firestore.deaf = true;
      await tip(w, phone.stage!.session.id, 'a', 12000);
      expect(phone.stage!.session.totalMinor, 0);
      await pick(w, phone, JarVessel.jar2);
      await w.wait(const Duration(seconds: 10));

      phone.firestore.deaf = false;
      phone.firestore.tipsArrive();
      await w.wait(const Duration(seconds: 10));
      expectCount([phone], size: jar2, total: 12000, full: 2, open: 2000);
      expect((await w.liveData())['bankedJars'], 2);
    });

    countTest('arrive after it, paid before it, in another order', (w) async {
      var (phone, tablet, set) = await twoDevices(w);
      final early = DateTime.now();
      await tip(w, set, 'a', 6000);
      await pick(w, phone, JarVessel.tin);
      await pick(w, phone, JarVessel.mug);
      await tip(w, set, 'c', 7000);
      await tip(w, set, 'b', 5000, at: early);
      // It hears of all tips at once, sorted by their time.
      tablet = await tablet.restart('tablet');
      await tablet.join();
      expectCount([phone, tablet], size: mug, total: 18000, full: 2, open: 3000);
    });
  });

  test('the count is the same in whatever order the tips arrive', () {
    const count = VesselCount(sizeMinor: mug, bankedMinor: tin, bankedJars: 1);
    final tips = [
      for (final (i, amount) in [6500, 200, 14000, 3000].indexed)
        fanTip('t$i', amount: amount),
    ];
    for (var first = 0; first < tips.length; first++) {
      final set = LiveSession(
          id: 's', startedAt: DateTime(2026), currency: 'usd', goalMinor: jar2)
        ..countFrom(count);
      expect((set.jarPct, set.bankedJars), (0, 1), reason: 'no tip here yet');
      for (final tip in [...tips.skip(first), ...tips.take(first)]) {
        set.addTipAttributed(tip);
      }
      expect((set.bankedJars, set.currentJarMinor, set.totalMinor),
          (2, 8700, 23700));
    }
  });

  group('with Auto', () {
    countTest('a new goal is a new size, also for a device that was away',
        (w) async {
      final (phone, tablet, set) = await twoDevices(w, goal: 50000);
      await pick(w, phone, JarVessel.auto);
      await tip(w, set, 'a', 13000);
      await offline(w, tablet);
      phone.controller.editGoal(4000);
      await w.wait();
      phone.controller.editGoal(80000);
      await w.wait();
      await online(w, tablet);
      expectCount([phone, tablet],
          size: 80000, total: 13000, full: 3, open: 1000);
    });

    countTest('the device that was away sets the goal', (w) async {
      final (phone, tablet, set) = await twoDevices(w, goal: 4000);
      await pick(w, phone, JarVessel.auto);
      await offline(w, tablet);
      await tip(w, set, 'a', 9000);
      tablet.controller.editGoal(80000);
      await online(w, tablet);
      expectCount([phone, tablet],
          size: 80000, total: 9000, full: 2, open: 1000);
    });
  });

  group('an older app', () {
    countTest('changes the size, and one device misses it', (w) async {
      final (phone, tablet, set) = await twoDevices(w);
      await tip(w, set, 'a', 13000);
      await offline(w, tablet);
      await olderApp(w, tin);
      await olderApp(w, jar2);
      await online(w, tablet);
      expectCount([phone, tablet],
          size: jar2, total: 13000, full: 2, open: 3000);
      expect((await w.liveData())['capacityMinor'], jar2);

      final third = await device(w, 'third');
      await third.join();
      expectCount([third], size: jar2, total: 13000, full: 2, open: 3000);
    });

    countTest('changes the size while no new one is in the set', (w) async {
      var (phone, tablet, set) = await twoDevices(w);
      await pick(w, phone, JarVessel.tin);
      await tip(w, set, 'a', 13000);
      phone.close();
      tablet.close();
      await w.live.update({'capacityMinor': jar2});
      await w.db.doc('users/$uid/settings/app').set(
          const AppSettings(stage: StageSettings(vessel: JarVessel.jar2))
              .toJson());

      phone = await w.device('phone', prefs: phone.prefs);
      expect(await phone.controller.resumeStored(), isTrue);
      tablet = await device(w, 'tablet');
      await tablet.join();
      await w.wait(const Duration(seconds: 5));
      expectCount([phone, tablet],
          size: jar2, total: 13000, full: 2, open: 3000);
    });

    countTest('started the set', (w) async {
      const set = 'ses_old';
      final start = DateTime.now().subtract(const Duration(minutes: 5));
      await w.setDoc(set).set({
        ...LiveSession(
                id: set, startedAt: start, currency: 'usd', goalMinor: 60000)
            .toJson(),
        'capacityMinor': tin,
      });
      await w.live.set({
        'active': true,
        'bandId': band,
        'sessionId': set,
        'startedAtMs': start.millisecondsSinceEpoch,
        'currency': 'usd',
        'goalMinor': 60000,
        'capacityMinor': tin,
        'leaderDeviceId': 'older',
        'leaderLeaseUntilMs':
            start.add(const Duration(days: 1)).millisecondsSinceEpoch,
      });
      await w.db.doc('users/$uid/settings/app').set(
          const AppSettings(stage: StageSettings(vessel: JarVessel.tin))
              .toJson());
      await tip(w, set, 'a', 6500);
      final phone = await device(w, 'phone');
      final tablet = await device(w, 'tablet');
      await phone.join();
      await tablet.join();
      expectCount([phone, tablet], size: tin, total: 6500, full: 1, open: 1500);

      await offline(w, tablet);
      await olderApp(w, jar2);
      await tip(w, set, 'b', 1000);
      await online(w, tablet);
      expectCount([phone, tablet], size: jar2, total: 7500, full: 1, open: 2500);
    });
  });

  group('a set resumed without a connection', () {
    Future<(Device, FirestoreRepository, String)> resumed(OfflineWorld w) async {
      var phone = await device(w, 'phone');
      await phone.goLive(goal: 60000);
      final set = phone.stage!.session.id;
      await tip(w, set, 'a', 6500);
      phone.close();
      final outside = await w.device('outside');
      await outside.container.read(appStateProvider.notifier).updateSettings(
          (s) => s.copyWith(stage: s.stage.copyWith(vessel: JarVessel.tin)));
      await w.wait();

      phone = await w.device('phone', prefs: phone.prefs);
      phone.firestore.offline();
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      final app = (await w.db.doc('users/$uid/settings/app').get()).data()!;
      repo.applySettingsSnapshot({'app': app}, fromCache: true);
      var back = false;
      final resume = phone.controller.resumeStored().then((_) => back = true);
      while (!back) {
        await w.wait(OfflineWorld.second);
      }
      await resume;
      return (phone, repo, set);
    }

    Future<void> confirm(OfflineWorld w, FirestoreRepository repo) async {
      final app = (await w.db.doc('users/$uid/settings/app').get()).data()!;
      repo.applySettingsSnapshot({'app': app}, fromCache: false);
      await w.wait(const Duration(seconds: 10));
    }

    for (final settingsFirst in [true, false]) {
      countTest(
          'has the size of the new vessel once it is back, the '
          '${settingsFirst ? 'settings' : 'set'} first', (w) async {
        final (phone, repo, _) = await resumed(w);
        expect(phone.container.read(appStateProvider).settings.stage.vessel,
            JarVessel.tin);
        expect(phone.stage!.session.capacityMinor, jar2);

        if (settingsFirst) await confirm(w, repo);
        await online(w, phone);
        if (!settingsFirst) await confirm(w, repo);
        // Before anybody else joins, who would send the size as well.
        expectCount([phone], size: tin, total: 6500, full: 1, open: 1500);
        final tablet = await device(w, 'tablet');
        await tablet.join();
        expectCount([phone, tablet],
            size: tin, total: 6500, full: 1, open: 1500);
      });
    }

    countTest('leaves a size that comes later alone', (w) async {
      final (phone, repo, _) = await resumed(w);
      await online(w, phone);
      await confirm(w, repo);
      await olderApp(w, 7000);
      repo.applySettingsSnapshot({
        'app': (await w.db.doc('users/$uid/settings/app').get()).data()!,
      }, fromCache: true);
      await confirm(w, repo);
      expect((await w.liveData())['capacityMinor'], 7000);
    });
  });

  group('History', () {
    for (final stopper in ['phone', 'tablet']) {
      countTest('has the count of the stage after a stop on the $stopper',
          (w) async {
        final (phone, tablet, set) = await twoDevices(w);
        await tip(w, set, 'a', 13000);
        await offline(w, tablet);
        await pick(w, phone, JarVessel.tin);
        await pick(w, phone, JarVessel.jar2);
        await online(w, tablet);
        expectCount([phone, tablet],
            size: jar2, total: 13000, full: 2, open: 3000);

        final summary = await (stopper == 'phone' ? phone : tablet).stop();
        await w.wait(const Duration(seconds: 5));
        expect(summary!.bankedJars, 2);
        final saved = LiveSession.fromJson((await w.setData(set))!);
        expect((saved.bankedJars, saved.totalMinor, saved.currentJarMinor),
            (2, 13000, 3000));
      });
    }

    test('keeps the full vessels when the last tips are not in the set', () {
      final start = DateTime(2026);
      final set = LiveSession(
          id: 's', startedAt: start, currency: 'usd', goalMinor: jar2);
      DateTime at(int minute) => start.add(Duration(minutes: minute));
      set.addTipAttributed(card('a', amount: 13000, at: at(1)));
      set.resize(tin);
      set.resize(jar2);
      set.addTipAttributed(card('b', amount: 60000, at: at(9)));
      expect(set.bankedJars, 3);

      // Also after the app was closed.
      final ended = endSession(LiveSession.fromJson(set.toJson()), at(5));
      expect((ended.bankedJars, ended.totalMinor, ended.currentJarMinor),
          (2, 13000, 3000));
    });
  });
}
