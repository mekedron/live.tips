import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// Hands out pre-scripted batches, one per pollNew() call.
class ScriptedSource extends TipSource {
  ScriptedSource(this.batches);
  final List<List<Tip>> batches;
  var _i = 0;

  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async =>
      _i < batches.length ? batches[_i++] : const [];

  @override
  String? get cursor => null;
}

Tip d(String id, int amountMinor) => Tip(
      id: id,
      amountMinor: amountMinor,
      currency: 'usd',
      createdAt: DateTime.utc(2026, 7, 3),
      livemode: false,
    );

Future<void> settle() async {
  // let the unawaited first _tick and its awaits run to completion
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Records the controller's publish seams instead of talking to any relay —
/// what matters here is WHEN the controller speaks, not the wire (the wire
/// shape is jar_requests_publisher_test.dart's and the relay variant's job).
class RecordingPublisher extends JarRequestsPublisher {
  RecordingPublisher()
      : super(
            client: fakeRelayClient(FakeCallables()), jar: null, secret: null);

  final events = <String>[];

  /// One entry per onOpenChanged, in step with its `open:` event — whether
  /// the controller asked for the fresh-session wholesale reset (#71 P3).
  final openResets = <bool>[];

  @override
  void onQueueChanged(LiveSession session) => events.add('queue');

  @override
  void onOpenChanged(LiveSession session, {bool resetQueue = false}) {
    events.add('open:${session.requestsOpen}');
    openResets.add(resetQueue);
  }

  @override
  Future<bool> onStop(LiveSession session) async {
    events.add('stop');
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late RecordingPublisher publisher;

  Future<void> setUpContainer(List<List<Tip>> batches) async {
    final store = await seededStore();
    publisher = RecordingPublisher();
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) =>
              ScriptedSource(batches)),
      jarRequestsPublisherFactoryProvider
          .overrideWithValue(({required serverComputesTotals}) => publisher),
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).enterDemo();
  }

  /// Flips the band's song-request master switch (the start() default).
  Future<void> enableRequests() async {
    final app = container.read(appStateProvider);
    await container.read(appStateProvider.notifier).saveSongRequests(
        container.read(accountDataRepositoryProvider),
        app.storageId,
        const SongRequestSettings(enabled: true));
  }

  test('a second stop, also one for a sign-out, keeps the set once', () async {
    await setUpContainer([
      [d('cs_1', 500)],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();
    final stops = await Future.wait([
      controller.stop(),
      controller.stop(),
      controller.stop(durable: true),
    ]);
    expect(stops.toSet().single!.totalMinor, 500);
    expect(container.read(liveSessionProvider), isNull);
    expect(container.read(storedSessionProvider), isNull);
    final storage = container.read(appStateProvider).storageId;
    expect(
        container
            .read(accountDataRepositoryProvider)
            .readSessionHistory(storage),
        hasLength(1));
  });

  test('a multi-tip poll tick surfaces EVERY tip in newTips',
      () async {
    await setUpContainer([
      [d('cs_1', 500), d('cs_2', 1200), d('cs_3', 300)],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final state = container.read(liveSessionProvider)!;
    expect(state.confettiTick, 3);
    expect(state.newTips.map((t) => t.tip.id),
        ['cs_1', 'cs_2', 'cs_3']); // arrival order preserved
    expect(state.lastTip!.id, 'cs_3');
    expect(state.newTips[1].deltaPct, closeTo(0.12, 1e-9));
    expect(state.session.totalMinor, 2000);
  });

  test(
      'an in-person tap pours into the jar and counts toward the goal like '
      'any other tip', () async {
    final tap = Tip(
      id: 'ch_tap',
      amountMinor: 2000,
      currency: 'usd',
      createdAt: DateTime.utc(2026, 7, 3),
      livemode: false,
      inPerson: true,
    );
    await setUpContainer([
      [d('cs_1', 500), tap],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final state = container.read(liveSessionProvider)!;
    expect(state.session.totalMinor, 2500);
    expect(state.session.count, 2);
    expect(state.confettiTick, 2, reason: 'the tap gets its celebration too');
    expect(state.newTips.last.tip.id, 'ch_tap');
    expect(state.newTips.last.deltaPct, closeTo(0.20, 1e-9));
    expect(state.lastTip!.inPerson, isTrue);

    // The relay archive is for tips that exist nowhere but this device. A tap
    // is a real Stripe charge in the artist's account, so it must NOT land
    // there — that archive is keyed on `verified == false`, and a tap is
    // verified.
    expect(
      container.read(localStoreProvider).readRelayHistory(kTestAccountId),
      isEmpty,
    );
  });

  test('rollovers are attributed inside the batch and persisted', () async {
    await setUpContainer([
      [d('cs_1', 15000), d('cs_2', 6000)],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final state = container.read(liveSessionProvider)!;
    expect(state.newTips[0].rollovers, 1); // 15000 fills a 10000 vessel
    expect(state.newTips[1].rollovers, 1); // 21000 total → second trophy
    expect(state.session.bankedJars, 2);
    expect(state.session.bankedMinor, 20000);
    expect(state.session.currentJarMinor, 1000);

    // The crash-recovery snapshot carries the banked fields — under DEMO's
    // namespace, because this set is a demo's (setUpContainer enters demo to
    // get a connected app). A demo's snapshot in the band's slot is a demo's
    // night in the artist's History (#52); the band's slot stays untouched.
    final store = container.read(localStoreProvider);
    expect(store.readActiveSession(kTestAccountId), isNull);
    final stored = store.readActiveSession(LocalStore.kDemoAccountId)!;
    expect(stored.bankedJars, 2);
    expect(stored.bankedMinor, 20000);
  });

  test('editGoal alone never moves the banking cadence (capacity rules)', () async {
    await setUpContainer([
      [d('cs_1', 15000)],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    // 15000 into a 10000-capacity vessel: one trophy, 5000 in the fresh one.
    controller.editGoal(3000);
    final state = container.read(liveSessionProvider)!;
    expect(state.session.bankedJars, 1);
    expect(state.session.currentJarMinor, 5000);
    expect(state.session.jarPct, closeTo(0.5, 1e-9),
        reason: 'fill is capacity-relative; the goal edit only moves the HUD');
    expect(state.session.goalReached, isTrue);
  });

  test('start seeds the session capacity from the stage settings', () async {
    await setUpContainer([[]]);
    await container.read(appStateProvider.notifier).updateSettings(
        (s) => s.copyWith(
            stage: s.stage.copyWith(
                vessel: JarVessel.pint, capacityOverrideMinor: 750)));
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final state = container.read(liveSessionProvider)!;
    expect(state.session.capacityMinor, 750,
        reason: 'this venue pours 7.50 pints — the override wins');
    expect(state.session.goalMinor, 10000);
  });

  test('under the Auto vessel a goal edit moves the capacity too', () async {
    await setUpContainer([[]]);
    await container.read(appStateProvider.notifier).updateSettings(
        (s) => s.copyWith(stage: s.stage.copyWith(vessel: JarVessel.auto)));
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();
    expect(container.read(liveSessionProvider)!.session.capacityMinor, 10000);

    controller.editGoal(4000);
    final state = container.read(liveSessionProvider)!;
    expect(state.session.capacityMinor, 4000,
        reason: 'Auto keeps one vessel = the whole goal');
  });

  test('a goal edit leaves the size of a vessel another device picked',
      () async {
    await setUpContainer([[]]);
    await container.read(appStateProvider.notifier).updateSettings(
        (s) => s.copyWith(stage: s.stage.copyWith(vessel: JarVessel.auto)));
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    // This screen still shows Auto. The other device sent the jar's size.
    final store = container.read(localStoreProvider);
    final newest = store.readSettings();
    await store.saveSettings(newest.copyWith(
        stage: newest.stage.copyWith(vessel: JarVessel.jar1)));
    controller.editCapacity(25000);
    controller.editGoal(4000);
    expect(
        container.read(liveSessionProvider)!.session.capacityMinor, 25000);
  });

  test('editCapacity downward banks owed rollovers on the spot', () async {
    await setUpContainer([
      [d('cs_1', 9000)],
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();
    expect(container.read(liveSessionProvider)!.session.bankedJars, 0);

    controller.editCapacity(2000);
    final state = container.read(liveSessionProvider)!;
    // 9000 against €20 glasses: four bank instantly, 1000 stays poured.
    expect(state.session.bankedJars, 4);
    expect(state.session.bankedMinor, 8000);
    expect(state.session.currentJarMinor, 1000);
    expect(state.session.jarPct, closeTo(0.5, 1e-9));
  });

  test('confettiTick is the batch serial — stale batches carry but do not grow',
      () async {
    await setUpContainer([
      [d('cs_1', 500)],
      [], // second poll: nothing new
    ]);
    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final s1 = container.read(liveSessionProvider)!;
    expect(s1.confettiTick, 1);
    expect(s1.newTips, hasLength(1));

    controller.setLocked(true); // any copyWith-based state change
    final s2 = container.read(liveSessionProvider)!;
    expect(s2.confettiTick, 1, reason: 'serial unchanged');
    expect(s2.newTips, hasLength(1),
        reason: 'batch is carried — consumers must gate on the serial');
  });

  test(
      'relay-only (no Stripe key, no tip jar): the session starts, polls the '
      'null source, and never sees a fake tip', () async {
    const relayJar = RelayJar(
      jarId: 'jar_relay',
      tipUrl: 'https://live.tips/t/jar_relay',
      artistName: 'Foxy Live',
      currency: 'eur',
      revolutUsername: 'foxy',
      createdAtMs: 1,
    );
    final store = await seededStore(accountValues: {
      LocalStore.kRelayJarBase: jsonEncode(relayJar.toJson()),
    });
    // Deliberately NOT overriding tipSourceFactoryProvider: the real
    // factory must hand out the silent NullTipSource here — the demo
    // source would pour fake tips into a real set.
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(container.dispose);

    final app = container.read(appStateProvider);
    expect(app.hasRelay, isTrue);
    expect(app.hasStripe, isFalse);
    expect(app.effectiveTipJar, isNull);
    expect(app.connected, isTrue);

    final controller = container.read(liveSessionProvider.notifier);
    await controller.start(goalMinor: 10000);
    await settle();

    final state = container.read(liveSessionProvider);
    expect(state, isNotNull, reason: 'the session must start without a jar');
    expect(state!.health, PollHealth.ok);
    expect(state.session.currency, 'eur',
        reason: 'currency comes from the relay jar');
    expect(state.session.tips, isEmpty,
        reason: 'no Stripe, no demo — nothing may appear on its own');
    expect(state.confettiTick, 0);
    expect(state.problem, isNull);
  });

  group('song requests (#64)', () {
    Tip requestTip(String id, int amount) => Tip(
          id: id,
          amountMinor: amount,
          currency: 'usd',
          createdAt: DateTime.utc(2026, 7, 3),
          livemode: false,
          songId: 'sng_1',
          songTitle: 'Wonderwall',
        );

    test('start() defaults requestsOpen to the band\'s master switch', () async {
      await setUpContainer([[]]);
      final controller = container.read(liveSessionProvider.notifier);

      // Feature off (the default): sessions start with requests shut, and
      // nothing at all is said to the fan page.
      await controller.start(goalMinor: 10000);
      expect(container.read(liveSessionProvider)!.session.requestsOpen,
          isFalse);
      expect(publisher.events, isEmpty,
          reason: 'a band without the feature costs no relay call per set');
      await controller.stop();

      // Feature on: open by default, and the window is armed at begin.
      await enableRequests();
      publisher.events.clear();
      await controller.start(goalMinor: 10000);
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isTrue);
      expect(publisher.events, ['open:true']);
      await controller.stop();

      // The Go-live toggle overrides the default, and going live with
      // requests OFF still publishes — it closes a leftover window.
      publisher.events.clear();
      await controller.start(goalMinor: 10000, requestsOpen: false);
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
      expect(publisher.events, ['open:false']);
    });

    test(
        'a FRESH start asks for the fan-page queue reset; a resume must not '
        '(#71 P3)', () async {
      await setUpContainer([[]]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);

      // A new set wholesale-clears the previous night's standings on a
      // routed jar — the reset rides the same publish that arms the window.
      await controller.start(goalMinor: 10000);
      expect(publisher.events, ['open:true']);
      expect(publisher.openResets, [true]);

      // The crash-resume path re-arms the window but must NOT reset: the
      // server's bumps ARE the running set's standings now.
      expect(await controller.resumeStored(), isTrue);
      expect(publisher.events, ['open:true', 'open:true']);
      expect(publisher.openResets, [true, false]);
    });

    test('toggleRequestsOpen flips the session and speaks immediately',
        () async {
      await setUpContainer([[]]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      publisher.events.clear();

      controller.toggleRequestsOpen();
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
      expect(publisher.events, ['open:false']);

      controller.toggleRequestsOpen();
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isTrue);
      expect(publisher.events, ['open:false', 'open:true']);
    });

    test(
        'setRequestsOpen arms a set that went live with the feature OFF — '
        'the mid-session settings-enable path', () async {
      await setUpContainer([[]]);
      final controller = container.read(liveSessionProvider.notifier);

      // Empty library, feature off — exactly the owner's go-live state.
      await controller.start(goalMinor: 10000);
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
      expect(publisher.events, isEmpty);

      // The artist enables the feature in settings mid-set: the running
      // session must open and the fan page must hear it, without a restart.
      controller.setRequestsOpen(true);
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isTrue);
      expect(publisher.events, ['open:true']);

      // Same state again is a no-op — settings echoes must not spam the
      // relay (the ~720/uid/hour quota is real).
      controller.setRequestsOpen(true);
      expect(publisher.events, ['open:true']);

      // And the symmetric close, for the artist who kills the feature.
      controller.setRequestsOpen(false);
      expect(
          container.read(liveSessionProvider)!.session.requestsOpen, isFalse);
      expect(publisher.events, ['open:true', 'open:false']);
    });

    test('a plain (non-request) tip never publishes the queue', () async {
      // The request-tip → queue-publish half lives in the relay variant
      // (live_session_controller_relay_test.dart), where a channel tip can
      // be pushed mid-session and the REAL publisher's wire is asserted.
      await setUpContainer([
        [d('cs_plain', 500)],
      ]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      await settle();
      expect(container.read(liveSessionProvider)!.session.count, 1);
      expect(publisher.events, isNot(contains('queue')),
          reason: 'a plain tip moves no request queue');
    });

    test('setSongStatus updates the session, persists, and publishes',
        () async {
      await setUpContainer([
        [requestTip('cs_req', 700)],
      ]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      await settle();
      publisher.events.clear();

      controller.setSongStatus('sng_1', LiveSession.statusPlayed);
      expect(container.read(liveSessionProvider)!.session.songStatuses,
          {'sng_1': LiveSession.statusPlayed});
      expect(publisher.events, ['queue']);

      controller.setSongStatus('sng_1', null);
      expect(container.read(liveSessionProvider)!.session.songStatuses,
          isEmpty);

      // The status rides the crash snapshot (demo namespace — see above).
      controller.setSongStatus('sng_1', LiveSession.statusSkipped);
      await settle();
      final stored = container
          .read(localStoreProvider)
          .readActiveSession(LocalStore.kDemoAccountId)!;
      expect(stored.songStatuses, {'sng_1': LiveSession.statusSkipped});
    });

    test('markVerified flips the tip in place and survives a restore',
        () async {
      final unverified = requestTip('relay_1', 700).copyWith(verified: false);
      await setUpContainer([
        [unverified],
      ]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      await settle();
      publisher.events.clear();

      controller.markVerified('relay_1');
      final session = container.read(liveSessionProvider)!.session;
      expect(session.tips.single.verified, isTrue);
      expect(session.count, 1, reason: 'replace, never a duplicate');
      expect(publisher.events, ['queue']);

      // A second call is a no-op — already verified.
      controller.markVerified('relay_1');
      expect(publisher.events, ['queue']);

      // The flip is in the crash snapshot: a restart cannot unverify it.
      await settle();
      final stored = container
          .read(localStoreProvider)
          .readActiveSession(LocalStore.kDemoAccountId)!;
      expect(stored.tips.single.verified, isTrue);
    });

    test('stop() tells the fan page the window is closed', () async {
      await setUpContainer([[]]);
      await enableRequests();
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      publisher.events.clear();

      await controller.stop();
      expect(publisher.events, ['stop']);
    });
  });

  group('storedSessionProvider (resume/discard banner reactivity)', () {
    test('starts null when nothing is stored', () async {
      await setUpContainer([[]]);
      expect(container.read(storedSessionProvider), isNull);
    });

    test('start() populates it immediately', () async {
      await setUpContainer([[]]);
      await container.read(liveSessionProvider.notifier).start(
            goalMinor: 10000,
          );
      expect(container.read(storedSessionProvider), isNotNull);
    });

    test('discardStored() clears it AND notifies listeners', () async {
      // A session left behind by a crash: nothing in this app run called
      // start() — it's just sitting on disk when the container boots, same
      // as "Resume interrupted session" finding it cold.
      final store = await seededStore();
      await store.saveActiveSession(
        kTestAccountId,
        LiveSession(
          id: 'ses_crashed',
          startedAt: DateTime.utc(2026, 7, 3),
          currency: 'usd',
          goalMinor: 10000,
          tips: [d('cs_1', 500)],
        ),
        'cur_1',
      );
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        tipSourceFactoryProvider.overrideWithValue(
            ({required demo, required apiKey, required jar}) =>
                ScriptedSource(const [])),
      ]);
      addTearDown(container.dispose);
      expect(container.read(storedSessionProvider)?.id, 'ses_crashed');

      // The bug this guards against: discarding used to leave every watcher
      // un-notified (LiveState stayed null throughout), so the "Resume
      // interrupted session" row only vanished after a full page reload.
      final notified = <LiveSession?>[];
      container.listen(storedSessionProvider, (_, next) => notified.add(next));

      await container.read(liveSessionProvider.notifier).discardStored();

      expect(notified, [null],
          reason: 'a watcher must be notified — that is what makes the '
              'banner disappear without a refresh');
      expect(container.read(storedSessionProvider), isNull);
      expect(store.readActiveSession(kTestAccountId), isNull);
    });

    test('stop() also clears it — no stale banner after a clean end',
        () async {
      await setUpContainer([
        [d('cs_1', 500)],
      ]);
      final controller = container.read(liveSessionProvider.notifier);
      await controller.start(goalMinor: 10000);
      await settle();
      expect(container.read(storedSessionProvider), isNotNull);

      await controller.stop();

      expect(container.read(storedSessionProvider), isNull);
    });
  });
}
