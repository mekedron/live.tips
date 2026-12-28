import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/screen_awake.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A browser: the file comes only with internet, and the screen is let go when
/// the tab is left.
class FakeLock extends ScreenLock {
  var online = true;
  var held = false;
  var loads = 0;

  /// Safari: no tap was seen lately.
  var refuses = false;
  final asked = <bool>[];

  /// Set to let a call of [hold] wait.
  Completer<void>? slow;

  @override
  Future<void> load() async {
    loads++;
    if (!online) throw StateError('offline');
  }

  @override
  Future<void> hold(bool on) async {
    await slow?.future;
    if (held == on) return;
    asked.add(on);
    if (on && refuses) throw StateError('NotAllowedError');
    held = on;
  }
}

/// A set that starts only when the test says so, as with a silent server.
class SlowStart extends LiveSessionController {
  final answer = Completer<void>();

  @override
  Future<void> start({required int goalMinor, bool? requestsOpen}) async {
    await answer.future;
    await super.start(goalMinor: goalMinor, requestsOpen: requestsOpen);
  }
}

class SilentSource extends TipSource {
  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async => const [];

  @override
  String? get cursor => null;
}

void main() {
  late FakeLock lock;
  late ScreenAwake awake;

  setUp(() {
    lock = FakeLock();
    awake = ScreenAwake(lock);
  });

  test('Home loads the file without keeping the screen on', () {
    fakeAsync((async) {
      awake.prepare();
      async.elapse(const Duration(hours: 1));
      expect(lock.loads, 1);
      expect(lock.asked, isEmpty);
    });
  });

  test('a set without internet keeps the screen on after Home had it', () {
    fakeAsync((async) {
      awake.prepare();
      async.flushMicrotasks();
      lock.online = false;
      final set = awake.hold();
      async.flushMicrotasks();
      expect(lock.held, isTrue);
      set.release();
      async.flushMicrotasks();
      expect(lock.held, isFalse);
    });
  });

  test('a failed load is tried again, and the open stage gets its screen', () {
    fakeAsync((async) {
      lock.online = false;
      awake.prepare();
      async.elapse(const Duration(minutes: 3));
      expect(lock.loads, 6, reason: 'after 5, 15, 30, 60 and 60 seconds');
      awake.hold();
      async.flushMicrotasks();
      expect(lock.held, isFalse);
      lock.online = true;
      async.elapse(const Duration(seconds: 5));
      expect(lock.held, isTrue);
    });
  });

  test('the internet is back: it loads at once', () {
    fakeAsync((async) {
      lock.online = false;
      awake.hold();
      async.elapse(const Duration(minutes: 3));
      lock.online = true;
      lock.onOnline!();
      async.flushMicrotasks();
      expect(lock.held, isTrue);
    });
  });

  test('a set that ended before the file came does not keep the screen on', () {
    fakeAsync((async) {
      lock.online = false;
      final set = awake.hold();
      async.flushMicrotasks();
      set.release();
      lock.online = true;
      async.elapse(const Duration(minutes: 2));
      expect(lock.held, isFalse);
      expect(lock.asked, isEmpty);
    });
  });

  test('a stop while the browser still answers is not lost', () {
    fakeAsync((async) {
      final slow = lock.slow = Completer<void>();
      final set = awake.hold();
      async.flushMicrotasks();
      set.release();
      async.flushMicrotasks();
      slow.complete();
      async.flushMicrotasks();
      expect(lock.asked, [true, false]);
      expect(lock.held, isFalse);
    });
  });

  test('after a refusal it asks at every tap until it is granted', () {
    fakeAsync((async) {
      lock.refuses = true;
      final set = awake.hold();
      async.elapse(const Duration(hours: 1));
      expect(lock.asked, [true], reason: 'only a tap can help');
      lock.onTap!();
      async.flushMicrotasks();
      expect(lock.held, isFalse);
      lock.refuses = false;
      lock.onTap!();
      async.flushMicrotasks();
      expect(lock.held, isTrue);
      lock.onTap!();
      async.flushMicrotasks();
      expect(lock.asked, [true, true, true]);
      set.release();
      async.flushMicrotasks();
      expect(lock.held, isFalse);
    });
  });

  test('a tap after the stage has closed asks for nothing', () {
    fakeAsync((async) {
      lock.refuses = true;
      awake.hold().release();
      async.flushMicrotasks();
      lock.asked.clear();
      lock.onTap!();
      async.flushMicrotasks();
      expect(lock.asked, isEmpty);
    });
  });

  test('the screen stays on until the last one has released it', () {
    fakeAsync((async) {
      final first = awake.hold(), second = awake.hold();
      async.flushMicrotasks();
      first
        ..release()
        ..release();
      async.flushMicrotasks();
      expect(lock.held, isTrue);
      second.release();
      async.flushMicrotasks();
      expect(lock.asked, [true, false]);
    });
  });

  Future<void> openHome(WidgetTester tester,
      {LiveSessionController Function()? controller}) async {
    final store = await seededStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(SecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        stageCapabilityProvider.overrideWithValue(false),
        tipSourceFactoryProvider.overrideWithValue(
            ({required demo, required apiKey, required jar}) =>
                SilentSource()),
        screenAwakeProvider.overrideWithValue(awake),
        if (controller != null) liveSessionProvider.overrideWith(controller),
      ],
      child: const LiveTipsApp(),
    ));
    final container =
        ProviderScope.containerOf(tester.element(find.byType(LiveTipsApp)));
    container.read(appStateProvider.notifier).enterDemo();
    await tester.pumpAndSettle();
  }

  testWidgets('Home loads the file, the stage holds the screen, also after the '
      'artist was in another tab', (tester) async {
    await openHome(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(lock.loads, 1);
    expect(lock.asked, isEmpty);

    final navigator =
        Navigator.of(tester.element(find.byType(HomeScreen)));
    unawaited(navigator
        .push(MaterialPageRoute<void>(builder: (_) => const LiveScreen())));
    await tester.pumpAndSettle();
    expect(lock.held, isTrue);

    void app(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    app(AppLifecycleState.inactive);
    app(AppLifecycleState.hidden);
    lock.held = false; // the browser let it go
    app(AppLifecycleState.inactive);
    app(AppLifecycleState.resumed);
    await tester.pump();
    expect(lock.held, isTrue);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(lock.held, isFalse);
    expect(lock.loads, 1);
  });

  // The clock of a set and its LIVE pill never settle.
  Future<void> run(WidgetTester tester, int milliseconds) async {
    for (var i = 0; i < milliseconds; i += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('"Go live" asks at the tap, and the stage goes on holding',
      (tester) async {
    final set = SlowStart();
    await openHome(tester, controller: () => set);
    await tester.tap(find.text('Go live'));
    await run(tester, 5000);
    expect(find.byType(LiveScreen), findsNothing);
    expect(lock.held, isTrue);

    set.answer.complete();
    await run(tester, 1000);
    expect(find.byType(LiveScreen), findsOneWidget);
    expect(lock.asked, [true], reason: 'never let go in between');

    // "Back to home" and at once "Return to session".
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await run(tester, 100);
    unawaited(Navigator.of(tester.element(find.byType(LiveScreen)))
        .push(MaterialPageRoute<void>(builder: (_) => const LiveScreen())));
    await run(tester, 2000);
    expect(lock.held, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(lock.held, isFalse);
  });

  testWidgets('a start that fails after the tap lets the screen go',
      (tester) async {
    final set = SlowStart();
    await openHome(tester, controller: () => set);
    await tester.tap(find.text('Go live'));
    await run(tester, 1000);
    expect(lock.held, isTrue);
    set.answer.completeError(StateError('refused'));
    await run(tester, 1000);
    expect(find.byType(LiveScreen), findsNothing);
    expect(lock.held, isFalse);
  });
}
