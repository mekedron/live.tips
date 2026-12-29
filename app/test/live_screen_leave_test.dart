import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';
import 'live_session_banner_test.dart' show FakeCoordinator;

/// A tip source with nothing to say — these tests are about the doors of the
/// stage, not the money coming through it.
class _SilentSource extends TipSource {
  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async => const [];

  @override
  String? get cursor => null;
}

/// The first "Stop" ends the set only when the test says so, as a cloud set does
/// while it waits for its last tips. Another one meanwhile ends it at once, and
/// the first still answers with the set.
class _SlowStop extends LiveSessionController {
  Completer<void> release = Completer<void>();
  bool _waiting = false;

  /// What the first "Stop" fails with, once the set is over.
  Object? failure;

  @override
  Future<LiveSession?> stop({bool durable = false}) async {
    if (_waiting) return super.stop(durable: durable);
    _waiting = true;
    final session = state?.session;
    await release.future;
    _waiting = false;
    await super.stop(durable: durable);
    final failure = this.failure;
    if (failure != null) throw failure;
    return session;
  }
}

/// LiveScreen keeps the screen awake via wakelock_plus, whose pigeon channel
/// has no host in a widget test — an unanswered call becomes an uncaught
/// async error in initState/dispose. Answer `toggle` with a success envelope.
void mockWakelock() {
  const codec = StandardMessageCodec();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler(
    'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
    (message) async => codec.encodeMessage(<Object?>[null]),
  );
}

/// The shell stand-in the stage pops back to: one button that re-enters the
/// stage the same way Home's "Return to session" does (push LiveScreen).
class _FakeHome extends StatelessWidget {
  const _FakeHome();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            key: const Key('open-stage'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LiveScreen())),
            child: const Text('Return to session'),
          ),
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A container whose [liveSessionProvider] runs a real (demo) session —
  /// classic stage forced (no WebView in a test), no tips scripted.
  Future<ProviderContainer> liveContainer(
      {LiveSessionController Function()? controller,
      SessionCoordinatorFactory? coordinator,
      bool sharedDevice = false,
      NewFlow release = NewFlow.link}) async {
    final store = await seededStore(
        values: {if (sharedDevice) LocalStore.kDeviceKind: 'venue'});
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) =>
              _SilentSource()),
      stageCapabilityProvider.overrideWithValue(false),
      newFlowReleaseProvider.overrideWithValue(release),
      if (coordinator != null)
        sessionCoordinatorFactoryProvider.overrideWithValue(coordinator),
      if (controller != null) liveSessionProvider.overrideWith(controller),
      if (sharedDevice) ...[
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        authServiceProvider.overrideWithValue(FakeAuthService(
            user: const AuthUser(uid: 'uid_v', kind: AccountKind.google))),
      ],
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider.notifier).enterDemo();
    return container;
  }

  Widget app(ProviderContainer container) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: kTestL10nDelegates,
          locale: const Locale('en'),
          home: const _FakeHome(),
        ),
      );

  /// The stage's LIVE pill pulses forever, so pumpAndSettle never settles —
  /// pump the route animation through by hand.
  Future<void> pumpRoute(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets(
      'the back arrow sits beside Stop, leaves the stage with the session '
      'untouched, and the stage can be re-entered', (tester) async {
    mockWakelock();
    final container = await liveContainer();
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    final sessionId = container.read(liveSessionProvider)!.session.id;

    await tester.pumpWidget(app(container));
    await tester.tap(find.byKey(const Key('open-stage')));
    await pumpRoute(tester);

    // Both doors are on stage, the arrow immediately beside Stop.
    final arrow = find.byIcon(Icons.arrow_back_rounded);
    final stop = find.byIcon(Icons.stop_rounded);
    expect(arrow, findsOneWidget);
    expect(stop, findsOneWidget);
    expect(tester.getCenter(arrow).dy, tester.getCenter(stop).dy,
        reason: 'the arrow lives in the same control row as Stop');
    expect(tester.getCenter(arrow).dx, lessThan(tester.getCenter(stop).dx),
        reason: 'back leads, Stop follows');

    // The arrow leaves — no dialog, no questions — and the session survives.
    await tester.tap(arrow);
    await pumpRoute(tester);
    expect(find.byKey(const Key('open-stage')), findsOneWidget,
        reason: 'back on the home stand-in');
    final live = container.read(liveSessionProvider);
    expect(live, isNotNull, reason: 'leaving the stage must not stop the set');
    expect(live!.session.id, sessionId,
        reason: 'the same session, not a restarted one');

    // The way back: re-entering the stage finds the same running session.
    await tester.tap(find.byKey(const Key('open-stage')));
    await pumpRoute(tester);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(container.read(liveSessionProvider)!.session.id, sessionId);

    // Wind the night down: the session's poll timer and the stage clock must
    // not outlive the test body (testWidgets' pending-timer invariant).
    await tester.pumpWidget(const SizedBox());
    await container.read(liveSessionProvider.notifier).stop();
  });

  testWidgets('Stop still stops: confirm → summary → home, session gone',
      (tester) async {
    mockWakelock();
    final container = await liveContainer();
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);

    await tester.pumpWidget(app(container));
    await tester.tap(find.byKey(const Key('open-stage')));
    await pumpRoute(tester);

    await tester.tap(find.byIcon(Icons.stop_rounded));
    await pumpRoute(tester);
    expect(find.text('Stop this session?'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await pumpRoute(tester);
    expect(container.read(liveSessionProvider), isNull,
        reason: 'Stop is still the door that ends the set');
    expect(find.text('Session done'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await pumpRoute(tester);
    expect(find.byKey(const Key('open-stage')), findsOneWidget,
        reason: 'the summary pops the stage back to home');
  });

  testWidgets('in the new flow the summary is the new one', (tester) async {
    mockWakelock();
    final container = await liveContainer(release: NewFlow.everyone);
    await container.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await tester.pumpWidget(app(container));
    await tester.tap(find.byKey(const Key('open-stage')));
    await pumpRoute(tester);
    await tester.tap(find.byIcon(Icons.stop_rounded));
    await pumpRoute(tester);
    await tester.tap(find.text('Stop'));
    await pumpRoute(tester);

    expect(find.text('Well played!'), findsOneWidget);
    expect(find.text('Session done'), findsNothing);
    expect(find.text('Average tip'), findsNothing, reason: 'no tips came');
    await tester.tap(find.text('Done'));
    await pumpRoute(tester);
    expect(find.byKey(const Key('open-stage')), findsOneWidget);
  });

  group('a set that ends on another device', () {
    late SessionEvents events;
    late NavigatorState navigator;

    /// The stage is open, and [above] lies on top of it.
    Future<void> openUnder(WidgetTester tester, Route<void> above) async {
      mockWakelock();
      final container = await liveContainer(coordinator: (e) {
        events = e;
        return FakeCoordinator();
      });
      await container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 10000);
      await tester.pumpWidget(app(container));
      await tester.tap(find.byKey(const Key('open-stage')));
      await pumpRoute(tester);
      navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(navigator.push(above));
      await pumpRoute(tester);
      expect(find.text('above'), findsOneWidget);
      events.onRemoteEnded();
      await pumpRoute(tester);
      expect(container.read(liveSessionProvider), isNull);
      expect(find.byType(LiveScreen, skipOffstage: false), findsNothing);
      // The message about it lies on top of what is left.
      expect(find.text('This set is over'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await pumpRoute(tester);
      expect(find.text('This set is over'), findsNothing);
    }

    testWidgets('closes the stage and the page above it', (tester) async {
      await openUnder(tester,
          MaterialPageRoute(builder: (_) => const Scaffold(body: Text('above'))));
      expect(find.text('above'), findsNothing);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget);
    });

    testWidgets('closes the stage under the page of a code, which stays',
        (tester) async {
      await openUnder(tester,
          CodeEntryRoute(builder: (_) => const Scaffold(body: Text('above'))));
      expect(find.text('above'), findsOneWidget);
      navigator.pop();
      await pumpRoute(tester);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget);
    });
  });

  group('leaving the stage while the set is being stopped', () {
    late _SlowStop controller;
    late ProviderContainer container;

    /// On the stage, "Stop" confirmed, the set not over yet.
    Future<void> stopping(WidgetTester tester,
        {bool sharedDevice = false}) async {
      mockWakelock();
      controller = _SlowStop();
      container = await liveContainer(
          controller: () => controller, sharedDevice: sharedDevice);
      if (sharedDevice) {
        final accounts = container.read(accountsDirectoryProvider.notifier);
        await accounts.upsert(const AppAccount(
            id: 'uid_v', name: 'Vera', kind: AccountKind.google));
        await accounts.setActive('uid_v');
        await container.read(venueSessionProvider.notifier).start('uid_v');
        container.read(appStateProvider.notifier).enterDemo();
      }
      await container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 10000);
      await tester.pumpWidget(app(container));
      await tester.tap(find.byKey(const Key('open-stage')));
      await pumpRoute(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await pumpRoute(tester);
      await tester.tap(find.text('Stop'));
      await pumpRoute(tester);
    }

    /// The summary shows, "Done" closes it, and Home is there and usable.
    Future<void> summaryThenHome(WidgetTester tester) async {
      await pumpRoute(tester);
      expect(find.text('Session done'), findsOneWidget,
          reason: 'the artist sees the summary once');
      await tester.tap(find.text('Done'));
      await pumpRoute(tester);
      expect(find.text('Session done'), findsNothing);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget,
          reason: 'never a blank app');
    }

    testWidgets('"Back to home" before the summary', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await pumpRoute(tester);
      expect(find.byKey(const Key('open-stage')), findsOneWidget);
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('"Back to home", and the set ends while the page closes',
        (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('"Back to home" in the frame in which the summary opens',
        (tester) async {
      await stopping(tester);
      controller.release.complete();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await summaryThenHome(tester);
    });

    testWidgets('the system back gesture before the summary', (tester) async {
      await stopping(tester);
      await tester.binding.handlePopRoute();
      await pumpRoute(tester);
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('"Done" while the stage is still closing', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      controller.release.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(LiveScreen), findsOneWidget,
          reason: 'the stage is on its way out');
      await tester.tap(find.text('Done'));
      await pumpRoute(tester);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget,
          reason: 'never a blank app');
    });

    testWidgets('the set ends under an open sheet', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.flag_rounded));
      await pumpRoute(tester);
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('"Stop" again on a stage that was reopened', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await pumpRoute(tester);
      await tester.tap(find.byKey(const Key('open-stage')));
      await pumpRoute(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await pumpRoute(tester);
      await tester.tap(find.text('Stop'));
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('the set ends on a stage that was reopened', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await pumpRoute(tester);
      await tester.tap(find.byKey(const Key('open-stage')));
      await pumpRoute(tester);
      expect(find.byType(LiveScreen), findsOneWidget);
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('the system back gesture closes the summary', (tester) async {
      await stopping(tester);
      controller.release.complete();
      await pumpRoute(tester);
      expect(find.text('Session done'), findsOneWidget);
      await tester.binding.handlePopRoute();
      // A second one while the summary closes.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.binding.handlePopRoute();
      await pumpRoute(tester);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget);
    });

    testWidgets('a second "Stop" shows the summary once', (tester) async {
      await stopping(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await pumpRoute(tester);
      final stop = find.text('Stop');
      if (stop.evaluate().isNotEmpty) await tester.tap(stop);
      await pumpRoute(tester);
      controller.release.complete();
      await summaryThenHome(tester);
    });

    testWidgets('the set could not be saved: the stage closes all the same',
        (tester) async {
      await stopping(tester);
      controller.failure = StateError('storage is full');
      controller.release.complete();
      await pumpRoute(tester);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget,
          reason: 'never a blank app');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a set that was joined again gets its own summary',
        (tester) async {
      await stopping(tester);
      final first = container.read(liveSessionProvider)!.session;
      controller.release.complete();
      await summaryThenHome(tester);

      controller.release = Completer()..complete();
      await controller.join(ActiveSessionInfo(
        active: true,
        goalUpdatedAtMs: 0,
        bandId: kTestAccountId,
        sessionId: first.id,
        startedAtMs: first.startedAt.millisecondsSinceEpoch,
        currency: first.currency,
        goalMinor: first.goalMinor,
        capacityMinor: first.capacityMinor,
        leaderDeviceId: 'other',
        leaderLeaseUntilMs: 0,
      ));
      await tester.tap(find.byKey(const Key('open-stage')));
      await pumpRoute(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await pumpRoute(tester);
      await tester.tap(find.text('Stop'));
      await summaryThenHome(tester);
    });

    group('"End session" on a shared device', () {
      /// Ends the artist's stay, and proves that it did.
      Future<void> endSession(WidgetTester tester) async {
        await tester.runAsync(
            () => container.read(venueSessionProvider.notifier).endSession());
        expect(container.read(accountsDirectoryProvider).activeAccountId,
            kLocalAccountId);
      }

      void expectNothingLeft() {
        expect(find.text('Session done'), findsNothing,
            reason: 'it names a fan of the artist who left');
        expect(find.byType(LiveScreen), findsNothing);
        expect(
            find.byKey(const Key('open-stage')).hitTestable(), findsOneWidget);
      }

      testWidgets('after "Back to home": no summary', (tester) async {
        await stopping(tester, sharedDevice: true);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await pumpRoute(tester);
        await endSession(tester);
        controller.release.complete();
        await pumpRoute(tester);
        expectNothingLeft();
      });

      testWidgets('while the stage waits: it closes without a summary',
          (tester) async {
        await stopping(tester, sharedDevice: true);
        await endSession(tester);
        controller.release.complete();
        await pumpRoute(tester);
        expectNothingLeft();
      });

      testWidgets('while the summary is open: it closes', (tester) async {
        await stopping(tester, sharedDevice: true);
        controller.release.complete();
        await pumpRoute(tester);
        expect(find.text('Session done'), findsOneWidget);
        await endSession(tester);
        await pumpRoute(tester);
        expectNothingLeft();
      });
    });
  });
}
