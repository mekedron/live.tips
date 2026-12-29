// "Return to session" is on Home while the set still waits for the server. The
// artist who taps it has the stage already when the wait ends.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';

import 'helpers.dart';

/// The set runs on this device, and the server has not answered yet.
class _SlowCoordinator extends Fake implements SessionCoordinator {
  final answer = Completer<void>();

  @override
  RelayHealth? get relayHealthSeed => null;
  @override
  bool get replaysTips => false;
  @override
  bool get publishesRequests => false;

  @override
  bool get passesOnRequests => false;
  @override
  bool get serverComputesRequestTotals => false;

  @override
  Future<void> start(LiveSession session,
          {String? resumeCursor,
          SessionStartMode mode = SessionStartMode.fresh}) =>
      answer.future;

  @override
  void reconnectNow() {}
  @override
  Future<void> dispose() async {}
}

const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'The Midnight Foxes',
  currency: 'eur',
  revolutUsername: 'foxy',
  createdAtMs: 1,
);

const _elsewhere = ActiveSessionInfo(
  active: true,
  bandId: kTestAccountId,
  sessionId: 'ses_remote',
  startedAtMs: 1751500000000,
  currency: 'eur',
  goalMinor: 12000,
  capacityMinor: 12000,
  goalUpdatedAtMs: 1751500000000,
  leaderDeviceId: 'dev_far_away',
  leaderLeaseUntilMs: 9999999999999,
);

void main() {
  late _SlowCoordinator server;

  Future<void> openHome(WidgetTester tester,
      {bool stored = false, bool elsewhere = false}) async {
    server = _SlowCoordinator();
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1000);
    addTearDown(tester.view.reset);
    final store = await seededStore(accountValues: {
      LocalStore.kRelayJarBase: jsonEncode(_jar.toJson()),
      if (stored)
        LocalStore.kActiveSessionBase: jsonEncode(LiveSession(
          id: 'ses_stored',
          startedAt: DateTime.now().subtract(const Duration(hours: 2)),
          currency: 'eur',
          goalMinor: 10000,
        ).toJson()),
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        stageCapabilityProvider.overrideWithValue(false),
        sessionCoordinatorFactoryProvider.overrideWithValue((_) => server),
        activeSessionProvider.overrideWith(
            (ref) => Stream.value(elsewhere ? _elsewhere : null)),
      ],
      child: const LiveTipsApp(),
    ));
    await tester.pumpAndSettle();
  }

  // The clock of a set and its LIVE pill never settle.
  Future<void> run(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final stages = find.byType(LiveScreen, skipOffstage: false);
  final toSession = find.textContaining('Return to session');

  Future<void> tap(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await run(tester);
  }

  Future<void> back(WidgetTester tester) =>
      tap(tester, find.byIcon(Icons.arrow_back_rounded));

  for (final (button, stored, elsewhere) in [
    ('Go live', false, false),
    ('Resume session', true, false),
    ('Join', false, true),
  ]) {
    testWidgets('"$button", then "Return to session" during the wait: one stage',
        (tester) async {
      await openHome(tester, stored: stored, elsewhere: elsewhere);
      await tap(tester, find.text(button));
      expect(stages, findsNothing);
      await tap(tester, toSession);
      expect(stages, findsOneWidget);

      server.answer.complete();
      await run(tester);
      expect(stages, findsOneWidget);
      await back(tester);
      expect(stages, findsNothing);
      expect(toSession, findsOneWidget);
    });

    testWidgets('"$button" alone opens the stage when the wait ends',
        (tester) async {
      await openHome(tester, stored: stored, elsewhere: elsewhere);
      await tap(tester, find.text(button));
      server.answer.complete();
      await run(tester);
      expect(stages, findsOneWidget);
    });
  }

  testWidgets(
      'an artist who left the stage during the wait stays on Home, and can '
      'return', (tester) async {
    await openHome(tester);
    await tap(tester, find.text('Go live'));
    await tap(tester, toSession);
    await back(tester);
    server.answer.complete();
    await run(tester);
    expect(stages, findsNothing);
    for (var i = 0; i < 2; i++) {
      await tap(tester, toSession);
      expect(stages, findsOneWidget);
      await back(tester);
      expect(stages, findsNothing);
    }
  });
}
