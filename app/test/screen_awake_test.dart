import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/screen_awake.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// A browser: the file comes only with internet, and the screen is let go when
/// the tab is left.
class FakeLock extends ScreenLock {
  var online = true;
  var held = false;
  var loads = 0;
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
    held = on;
  }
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
      awake.on();
      async.flushMicrotasks();
      expect(lock.held, isTrue);
      awake.off();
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
      awake.on();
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
      awake.on();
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
      awake.on();
      async.flushMicrotasks();
      awake.off();
      lock.online = true;
      async.elapse(const Duration(minutes: 2));
      expect(lock.held, isFalse);
      expect(lock.asked, isEmpty);
    });
  });

  test('a stop while the browser still answers is not lost', () {
    fakeAsync((async) {
      final slow = lock.slow = Completer<void>();
      awake.on();
      async.flushMicrotasks();
      awake.off();
      async.flushMicrotasks();
      slow.complete();
      async.flushMicrotasks();
      expect(lock.asked, [true, false]);
      expect(lock.held, isFalse);
    });
  });

  testWidgets('Home loads the file, the stage holds the screen, also after the '
      'artist was in another tab', (tester) async {
    final store = await seededStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(SecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        screenAwakeProvider.overrideWithValue(awake),
      ],
      child: const LiveTipsApp(),
    ));
    ProviderScope.containerOf(tester.element(find.byType(LiveTipsApp)))
        .read(appStateProvider.notifier)
        .enterDemo();
    await tester.pumpAndSettle();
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
}
