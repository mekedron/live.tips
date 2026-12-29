import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/rollover_math.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/jar_stage_view.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/live/stage/stage_types.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_bridge_codec.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_transport.dart';
import 'package:live_tips/features/live/stage/web_stage/web_stage.dart';
import 'package:live_tips/state/venue_providers.dart' show clockProvider;
import 'helpers.dart';

/// Records everything the widget sends; lets tests inject renderer messages.
class FakeStageTransport extends StageTransport {
  final sent = <Map<String, dynamic>>[];
  var reloads = 0;
  var disposed = false;

  @override
  Future<void> send(StageOutMessage msg) async {
    sent.add(jsonDecode(msg.encode()) as Map<String, dynamic>);
  }

  @override
  Future<void> reload() async {
    reloads++;
  }

  @override
  void dispose() => disposed = true;

  void receive(Map<String, dynamic> msg) {
    final decoded = StageInMessage.decode(jsonEncode({'v': 1, ...msg}));
    if (decoded != null) onMessage?.call(decoded);
  }

  List<Map<String, dynamic>> ofType(String type) =>
      sent.where((m) => m['type'] == type).toList();
}

StageSnapshot snap({
  int total = 5000,
  int goal = 10000,
  int? capacity,
  int banked = 0,
  int jars = 0,
}) {
  final cap = capacity ?? goal;
  return StageSnapshot(
    totalMinor: total,
    goalMinor: goal,
    capacityMinor: cap,
    currentJarMinor: total - banked,
    bankedMinor: banked,
    bankedJars: jars,
    jarPct: cap <= 0 ? 0 : ((total - banked) / cap).clamp(0.0, 1.0),
    count: 1,
    currency: 'eur',
    goalReached: total >= goal,
  );
}

JarTipAttribution tip(String id, double delta, double after, int rolls) =>
    JarTipAttribution(
      tip: Tip(
        id: id,
        amountMinor: 500,
        currency: 'eur',
        createdAt: DateTime.utc(2026, 7, 3),
        livemode: false,
      ),
      deltaPct: delta,
      goalDeltaPct: delta,
      jarPctAfter: after,
      rollovers: rolls,
      bankedJarsAfter: 0,
    );

// Riverpod v3 doesn't export the Override type, so the helper only wraps the
// Material shell — call sites build the ProviderScope (list type is inferred).
Widget shell(Widget child) => MaterialApp(
  localizationsDelegates: kTestL10nDelegates,

  locale: const Locale('en'),
  home: Scaffold(body: child),
);

void main() {
  group('resolveEffectiveStyle', () {
    test('fallback chain', () {
      const ok = StageHealth();
      expect(
        resolveEffectiveStyle(
          StageStyle.jar3d,
          webViewSupported: true,
          health: ok,
        ),
        StageStyle.jar3d,
      );
      expect(
        resolveEffectiveStyle(
          StageStyle.jar3d,
          webViewSupported: false,
          health: ok,
        ),
        StageStyle.classic,
      );
      expect(
        resolveEffectiveStyle(
          StageStyle.jar3d,
          webViewSupported: true,
          health: const StageHealth(webViewBroken: true),
        ),
        StageStyle.classic,
      );
      expect(
        resolveEffectiveStyle(
          StageStyle.jar2d,
          webViewSupported: true,
          health: ok,
        ),
        StageStyle.jar2d,
      );
      expect(
        resolveEffectiveStyle(
          StageStyle.classic,
          webViewSupported: true,
          health: ok,
        ),
        StageStyle.classic,
      );
    });
  });

  group('JarStageView switching', () {
    testWidgets('classic style renders ClassicStage', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: shell(
            JarStageView(
              snapshot: snap(),
              tips: const [],
              tipSerial: 0,
              config: const StageSettings(style: StageStyle.classic),
            ),
          ),
        ),
      );
      expect(find.byType(ClassicStage), findsOneWidget);
      expect(find.byType(WebStage), findsNothing);
    });

    testWidgets('jar3d without WebView support falls back to classic', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [stageCapabilityProvider.overrideWithValue(false)],
          child: shell(
            JarStageView(
              snapshot: snap(),
              tips: const [],
              tipSerial: 0,
              config: const StageSettings(),
            ),
          ),
        ),
      );
      expect(find.byType(ClassicStage), findsOneWidget);
    });

    testWidgets('jar3d with support mounts WebStage with the 3d renderer', (
      tester,
    ) async {
      final transport = FakeStageTransport();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            stageCapabilityProvider.overrideWithValue(true),
            stageTransportFactoryProvider.overrideWithValue(() => transport),
          ],
          child: shell(
            JarStageView(
              snapshot: snap(),
              tips: const [],
              tipSerial: 0,
              config: const StageSettings(),
            ),
          ),
        ),
      );
      final stage = tester.widget<WebStage>(find.byType(WebStage));
      expect(stage.renderer, '3d');
    });
  });

  group('WebStage bridge behavior', () {
    late FakeStageTransport transport;

    Widget stage({
      StageSnapshot? s,
      List<JarTipAttribution> tips = const [],
      int serial = 0,
      StageSettings config = const StageSettings(),
      int pulse = 0,
    }) => ProviderScope(
      overrides: [
        stageTransportFactoryProvider.overrideWithValue(() => transport),
      ],
      child: shell(
        WebStage(
          renderer: '3d',
          snapshot: s ?? snap(),
          tips: tips,
          tipSerial: serial,
          config: config,
          demoPulseTick: pulse,
        ),
      ),
    );

    setUp(() => transport = FakeStageTransport());

    testWidgets('handshake: hello → init(config+state), ready → poster gone', (
      tester,
    ) async {
      await tester.pumpWidget(stage(s: snap(total: 13000, jars: 2)));
      expect(transport.ofType('init'), isEmpty, reason: 'init waits for hello');

      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      final init = transport.ofType('init').single;
      expect(init['renderer'], '3d');
      expect(init['state']['jarPct'], closeTo(1.0, 1e-9),
          reason: 'v2 fill fractions cap at 1.0 of capacity');
      expect(init['state']['bankedJars'], 2);
      expect(init['config']['vessel'], 'mug');
      expect(init['config']['drink'], 'lager');
      expect(init['config']['currency'], 'eur');
      expect(init['config']['money'], 'auto');
      expect(init['config']['notes'], isFalse);
      expect(init['config']['theme'], 'golden-hour');
      expect(init['config']['sound'], isFalse);
      expect(init['config']['tipSound'], isTrue);
      expect(init['config']['insets']['top'], greaterThan(0));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      transport.receive({'type': 'ready'});
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget,
          reason: 'nothing is drawn yet');
      transport.receive({'type': 'drawn'});
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a stage from before `drawn` existed is uncovered too', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      transport.receive({'type': 'perf', 'fps': 0, 'quality': 'high'});
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget,
          reason: 'one report can come before the first picture');
      transport.receive({'type': 'perf', 'fps': 60, 'quality': 'high'});
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a restarted stage is covered until it draws again', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      transport.receive({'type': 'drawn'});
      await tester.pump();
      transport.receive({'type': 'error', 'message': 'boom', 'fatal': true});
      await tester.pump();
      expect(transport.reloads, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('tips are forwarded once per serial, in order', (tester) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();

      final batch = [tip('cs_1', 0.05, 0.55, 0), tip('cs_2', 1.6, 0.15, 1)];
      await tester.pumpWidget(
        stage(s: snap(total: 21500), tips: batch, serial: 2),
      );
      final sentTips = transport.ofType('tip');
      expect(sentTips, hasLength(2));
      expect(sentTips[0]['id'], 'cs_1');
      expect(sentTips[1]['id'], 'cs_2');
      expect(sentTips[1]['rollovers'], 1);
      expect(sentTips[1]['jarPctAfter'], closeTo(0.15, 1e-9));

      // same serial re-pumped → no duplicates
      await tester.pumpWidget(
        stage(s: snap(total: 21500), tips: batch, serial: 2),
      );
      expect(transport.ofType('tip'), hasLength(2));
    });

    testWidgets('another count of full vessels alone reaches the stage', (
      tester,
    ) async {
      await tester.pumpWidget(stage(s: snap(jars: 5)));
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();
      await tester.pumpWidget(stage(s: snap(jars: 5)));
      expect(transport.ofType('syncState'), isEmpty);
      await tester.pumpWidget(stage(s: snap(jars: 2)));
      expect(transport.ofType('syncState').single['state']['bankedJars'], 2);
    });

    testWidgets('another count goes before the tips of the same frame', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();
      transport.sent.clear();
      await tester.pumpWidget(stage(
        s: snap(total: 7000, banked: 6000, jars: 3),
        tips: [tip('cs_1', 0.2, 0.1, 1)],
        serial: 1,
      ));
      expect([for (final m in transport.sent) m['type']],
          containsAllInOrder(['syncState', 'tip']));
      expect(transport.ofType('syncState').single['state']['bankedJars'], 2);

      await tester.pumpWidget(stage(
        s: snap(total: 9000, banked: 6000, jars: 3),
        tips: [tip('cs_2', 0.2, 0.3, 0)],
        serial: 2,
      ));
      expect(transport.ofType('syncState'), hasLength(1));
    });

    testWidgets('a level that changes after a tip in the same frame counts', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();
      await tester.pumpWidget(stage(
        s: snap(total: 7000, capacity: 50000),
        tips: [tip('cs_1', 0.2, 0.7, 0)],
        serial: 1,
      ));
      expect(transport.sent.last['type'], 'syncState');
      expect(transport.sent.last['state']['jarPct'], closeTo(0.14, 1e-9));
    });

    testWidgets('goal edit without tips sends an absolute syncState', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();

      await tester.pumpWidget(stage(s: snap(total: 5000, goal: 4000)));
      final sync = transport.ofType('syncState').single;
      expect(sync['state']['jarPct'], closeTo(1.0, 1e-9),
          reason: 'fill fractions cap at 1.0 of capacity in protocol v2');
      // total 5000 crossed the new 4000 goal → the host commands the
      // celebration (the renderer can't see goals), exactly once
      expect(transport.ofType('celebrate'), hasLength(1));
      await tester.pumpWidget(stage(s: snap(total: 5100, goal: 4000)));
      expect(transport.ofType('celebrate'), hasLength(1),
          reason: 'still past the goal — no re-celebration');
    });

    testWidgets('the fair, the hat and gold coins reach the stage by name', (
      tester,
    ) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();

      await tester.pumpWidget(
        stage(
          config: const StageSettings(
            scene: JarScene.fair,
            vessel: JarVessel.hat,
            money: StageMoney.gold,
          ),
        ),
      );
      final patch = transport.ofType('setConfig').single['config'];
      expect(patch, {'vessel': 'hat', 'scene': 'fair', 'money': 'gold'});
    });

    testWidgets('config change diffs into one partial setConfig', (
      tester,
    ) async {
      await tester.pumpWidget(
        stage(
          config: const StageSettings(
            soundEnabled: false,
            tipSoundEnabled: false,
          ),
        ),
      );
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();

      await tester.pumpWidget(
        stage(
          config: const StageSettings(
            scene: JarScene.pub,
            soundEnabled: true,
            tipSoundEnabled: true,
          ),
        ),
      );
      final patch = transport.ofType('setConfig').single['config'];
      expect(patch, {'scene': 'pub', 'sound': true, 'tipSound': true});
    });

    testWidgets(
      'fatal error → one reload; second fatal → webViewBroken health',
      (tester) async {
        late ProviderContainer container;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              stageTransportFactoryProvider.overrideWithValue(() => transport),
            ],
            child: shell(
              Consumer(
                builder: (context, ref, _) {
                  container = ProviderScope.containerOf(context);
                  return WebStage(
                    renderer: '3d',
                    snapshot: snap(),
                    tips: const [],
                    tipSerial: 0,
                    config: const StageSettings(),
                  );
                },
              ),
            ),
          ),
        );

        transport.receive({'type': 'error', 'message': 'boom', 'fatal': true});
        expect(transport.reloads, 1);
        expect(container.read(stageHealthProvider).webViewBroken, isFalse);

        transport.receive({'type': 'error', 'message': 'boom2', 'fatal': true});
        await tester.pump();
        expect(container.read(stageHealthProvider).webViewBroken, isTrue);
        // watchdog timers were cancelled on give-up; nothing left pending
        await tester.pump(const Duration(seconds: 30));
      },
    );

    group('a stage that takes long', () {
      late ProviderContainer container;

      Future<void> open(WidgetTester tester) => tester.pumpWidget(
        ProviderScope(
          overrides: [
            stageTransportFactoryProvider.overrideWithValue(() => transport),
          ],
          child: shell(
            Consumer(
              builder: (context, ref, _) {
                container = ProviderScope.containerOf(context);
                return WebStage(
                  renderer: '3d',
                  snapshot: snap(),
                  tips: const [],
                  tipSerial: 0,
                  config: const StageSettings(),
                );
              },
            ),
          ),
        ),
      );

      Future<void> load(WidgetTester tester, int seconds) async {
        for (var i = 0; i < seconds; i += 2) {
          await tester.pump(const Duration(seconds: 2));
          transport.receive({'type': 'loading'});
        }
      }

      testWidgets('is not started again while its file arrives', (
        tester,
      ) async {
        await open(tester);
        await load(tester, 40);
        transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
        await tester.pump(const Duration(seconds: 7));
        transport.receive({'type': 'ready'});
        for (var i = 0; i < 30; i += 5) {
          await tester.pump(const Duration(seconds: 5));
          transport.receive({'type': 'perf', 'fps': 60, 'quality': 'high'});
        }
        expect(transport.reloads, 0);
        expect(container.read(stageHealthProvider).webViewBroken, isFalse);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('has that time also after it waited for its vessel', (
        tester,
      ) async {
        await open(tester);
        transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
        await load(tester, 2);
        await tester.pump(const Duration(seconds: 20));
        expect(transport.reloads, 0);
        await tester.pump(const Duration(seconds: 6));
        expect(transport.reloads, 1, reason: 'silent for 25 s');
        // The page starts from the beginning, with the short time for it.
        await load(tester, 2);
        await tester.pump(const Duration(seconds: 9));
        expect(container.read(stageHealthProvider).webViewBroken, isTrue);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('has time to prepare the graphics after an install', (
        tester,
      ) async {
        await open(tester);
        transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
        await tester.pump(const Duration(seconds: 20));
        expect(transport.reloads, 0);
        transport.receive({'type': 'ready'});
        await tester.pump(const Duration(seconds: 20));
        expect(transport.reloads, 0);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('is started again when it hangs after its hello', (
        tester,
      ) async {
        await open(tester);
        transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
        await tester.pump(const Duration(seconds: 26));
        expect(transport.reloads, 1);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('is given up when the file stays away', (tester) async {
        await open(tester);
        await load(tester, 60);
        expect(transport.reloads, 0);
        await load(tester, 8);
        expect(transport.reloads, 1);
        await load(tester, 8);
        expect(container.read(stageHealthProvider).webViewBroken, isTrue);
      });

      testWidgets('without a word is started again after 8 seconds', (
        tester,
      ) async {
        await open(tester);
        await tester.pump(const Duration(seconds: 8));
        expect(transport.reloads, 1);
        await tester.pump(const Duration(seconds: 8));
        expect(container.read(stageHealthProvider).webViewBroken, isTrue);
      });
    });

    group('a set that is interrupted', () {
      late ProviderContainer container;
      late DateTime now;

      Future<void> open(WidgetTester tester, {StageSnapshot? s}) =>
          tester.pumpWidget(
            ProviderScope(
              overrides: [
                stageTransportFactoryProvider.overrideWithValue(
                  () => transport,
                ),
                clockProvider.overrideWithValue(() => now),
              ],
              child: shell(
                Consumer(
                  builder: (context, ref, _) {
                    container = ProviderScope.containerOf(context);
                    return WebStage(
                      renderer: '3d',
                      snapshot: s ?? snap(),
                      tips: const [],
                      tipSerial: 0,
                      config: const StageSettings(),
                    );
                  },
                ),
              ),
            ),
          );

      bool broken() => container.read(stageHealthProvider).webViewBroken;

      void start() {
        transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
        transport.receive({'type': 'ready'});
        transport.receive({'type': 'drawn'});
      }

      void die() =>
          transport.receive({'type': 'error', 'message': 'x', 'fatal': true});

      /// The app runs for [seconds], and a living stage reports every 5 s.
      Future<void> run(
        WidgetTester tester,
        int seconds, {
        bool alive = true,
      }) async {
        for (var i = 1; i <= seconds; i++) {
          now = now.add(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          if (alive && i % 5 == 0) {
            transport.receive({'type': 'perf', 'fps': 60, 'quality': 'high'});
          }
        }
      }

      void leave(WidgetTester tester) {
        for (final s in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
      }

      void comeBack(WidgetTester tester) {
        for (final s in [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
      }

      setUp(() => now = DateTime(2026, 7, 3, 21));

      testWidgets('gets the stage back every time, with the right level', (
        tester,
      ) async {
        await open(tester);
        start();
        for (var i = 1; i <= 4; i++) {
          await run(tester, 10);
          leave(tester);
          now = now.add(const Duration(minutes: 3));
          // The system stopped the page. A tip comes in meanwhile.
          final s = snap(total: 5000 + i * 700, jars: i);
          await open(tester, s: s);
          comeBack(tester);
          await run(tester, 17, alive: false);
          expect(transport.reloads, i);
          expect(broken(), isFalse);
          start();
          await tester.pump();
          expect(find.byType(CircularProgressIndicator), findsNothing);
          final state = transport.ofType('init').last['state'];
          expect(state['jarPct'], closeTo(s.jarPct, 1e-9));
          expect(state['bankedJars'], i);
        }
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('also when the device sleeps without telling the app', (
        tester,
      ) async {
        await open(tester);
        start();
        for (var i = 1; i <= 3; i++) {
          await run(tester, 10);
          now = now.add(const Duration(minutes: 20));
          await run(tester, 10, alive: false);
          expect(transport.reloads, i - 1, reason: 'sleep is not silence');
          await run(tester, 7, alive: false);
          expect(transport.reloads, i, reason: 'the page is really gone');
          expect(broken(), isFalse);
          start();
        }
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('starts again in full after a sleep during a reload', (
        tester,
      ) async {
        await open(tester);
        start();
        die();
        expect(transport.reloads, 1);
        await run(tester, 6, alive: false);
        leave(tester);
        await run(tester, 60, alive: false);
        expect(broken(), isFalse, reason: 'no time runs while it sleeps');
        comeBack(tester);
        await run(tester, 7, alive: false);
        expect(transport.reloads, 1);
        start();
        await run(tester, 10);
        expect(broken(), isFalse);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('waits with the reload until the app is back', (
        tester,
      ) async {
        await open(tester);
        start();
        leave(tester);
        die();
        die();
        expect(transport.reloads, 0);
        expect(broken(), isFalse);
        comeBack(tester);
        expect(transport.reloads, 1);
        start();
        await run(tester, 10);
        expect(broken(), isFalse);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('ends on the simple screen when the stage never starts', (
        tester,
      ) async {
        await open(tester);
        leave(tester);
        now = now.add(const Duration(minutes: 3));
        comeBack(tester);
        await run(tester, 15, alive: false);
        expect(broken(), isFalse);
        await run(tester, 1, alive: false);
        expect(transport.reloads, 1);
        expect(broken(), isTrue);
      });

      testWidgets('a stage that keeps dying after it starts is given up', (
        tester,
      ) async {
        await open(tester);
        start();
        await run(tester, 60);
        die();
        start();
        await run(tester, 60);
        expect(broken(), isFalse);
        die();
        expect(transport.reloads, 1);
        expect(broken(), isTrue);
      });

      testWidgets('a stage that ran well for long gets a new try', (
        tester,
      ) async {
        await open(tester);
        start();
        die();
        start();
        await run(tester, 5 * 60);
        die();
        expect(transport.reloads, 2);
        expect(broken(), isFalse);
        await tester.pumpWidget(const SizedBox());
      });
    });

    testWidgets('an auto vessel crosses the bridge resolved, never as "auto"', (
      tester,
    ) async {
      // snap() defaults to a 10000-minor (€100) goal → the beer mug.
      await tester.pumpWidget(
        stage(config: const StageSettings(vessel: JarVessel.auto)),
      );
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      final init = transport.ofType('init').single;
      expect(init['config']['vessel'], 'mug');
      transport.receive({'type': 'ready'});
      await tester.pump();

      // Goal drops to €30 mid-show → same config, but the auto pick now means
      // the tin: one vessel patch rides along with the goal's syncState.
      await tester.pumpWidget(
        stage(
          s: snap(goal: 3000),
          config: const StageSettings(vessel: JarVessel.auto),
        ),
      );
      final patch = transport.ofType('setConfig').single['config'];
      expect(patch, {'vessel': 'tin'});
      expect(transport.ofType('syncState'), hasLength(1));

      // Same goal re-pumped → no duplicate patches.
      await tester.pumpWidget(
        stage(
          s: snap(goal: 3000),
          config: const StageSettings(vessel: JarVessel.auto),
        ),
      );
      expect(transport.ofType('setConfig'), hasLength(1));
    });

    testWidgets('a goal edit leaves a manual vessel pick alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        stage(config: const StageSettings(vessel: JarVessel.bowl)),
      );
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();

      await tester.pumpWidget(
        stage(
          s: snap(goal: 3000),
          config: const StageSettings(vessel: JarVessel.bowl),
        ),
      );
      expect(transport.ofType('setConfig'), isEmpty,
          reason: 'the performer picked the bowl; the goal edit only resyncs');
      expect(transport.ofType('syncState'), hasLength(1));
    });

    testWidgets('demoPulse fires when the tick advances', (tester) async {
      await tester.pumpWidget(stage());
      transport.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
      transport.receive({'type': 'ready'});
      await tester.pump();
      await tester.pumpWidget(stage(pulse: 1));
      expect(transport.ofType('demoPulse'), hasLength(1));
    });
  });

  group('codec', () {
    test('unknown incoming types and garbage decode to null', () {
      expect(StageInMessage.decode('not json'), isNull);
      expect(StageInMessage.decode('{"v":1,"type":"mystery"}'), isNull);
      expect(
        StageInMessage.decode('{"v":1,"type":"event","kind":"dance"}'),
        isNull,
      );
    });

    test('events decode with kind and jarPct', () {
      final e =
          StageInMessage.decode(
                '{"v":1,"type":"event","kind":"rolloverDone","jarPct":0}',
              )
              as StageEvent;
      expect(e.kind, StageEventKind.rolloverDone);
      expect(e.jarPct, 0);
    });

    test('stageConfigJson refuses the unresolved auto sentinel', () {
      expect(
        () => stageConfigJson(
          const StageSettings(vessel: JarVessel.auto),
          currency: 'eur',
          reducedMotion: false,
          insetTop: 0,
          insetBottom: 0,
        ),
        throwsAssertionError,
      );
    });

    test('outgoing messages carry the protocol version', () {
      final json =
          jsonDecode(StageSetPaused(true).encode()) as Map<String, dynamic>;
      expect(json['v'], kStageProtocolVersion);
      expect(json['type'], 'setPaused');
      expect(json['paused'], isTrue);
    });
  });
}
