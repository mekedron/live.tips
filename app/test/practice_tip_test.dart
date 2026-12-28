import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/features/first_start/practice_tip_screen.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_bridge_codec.dart';
import 'package:live_tips/features/live/stage/web_stage/stage_transport.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stage_switching_test.dart' show FakeStageTransport;

/// When the practice tip falls: once the jar can be seen, and in any case.
void main() {
  late FakeStageTransport stage;

  Future<void> open(WidgetTester tester) async {
    stage = FakeStageTransport();
    final store = await seededStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        stageCapabilityProvider.overrideWithValue(true),
        stageTransportFactoryProvider.overrideWithValue(() => stage),
      ],
      child: const MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: Locale('en'),
        home: PracticeTipScreen(currency: 'eur'),
      ),
    ));
    await tester.pump();
  }

  void fell(bool yes) {
    expect(stage.ofType('tip'), hasLength(yes ? 1 : 0));
    expect(find.textContaining('was only practice', findRichText: true),
        yes ? findsOneWidget : findsNothing);
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('it waits while the stage is still dark', (tester) async {
    await open(tester);
    stage.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
    stage.receive({'type': 'ready'});
    await tester.pump(const Duration(seconds: 10));
    fell(false);
    stage.receive({'type': 'drawn'});
    await tester.pump(const Duration(seconds: 1));
    fell(false);
    await tester.pump(const Duration(seconds: 1));
    fell(true);
    await close(tester);
  });

  testWidgets('it falls after 25 seconds when the stage is never drawn',
      (tester) async {
    await open(tester);
    stage.receive({'type': 'hello', 'protocol': kStageProtocolVersion});
    stage.receive({'type': 'ready'});
    await tester.pump(const Duration(seconds: 24));
    fell(false);
    await tester.pump(const Duration(seconds: 2));
    fell(true);
    // A picture that comes after all brings no second one.
    stage.receive({'type': 'drawn'});
    await tester.pump(const Duration(seconds: 5));
    fell(true);
    await close(tester);
  });

  testWidgets('it falls at once on the plain stage that takes over',
      (tester) async {
    await open(tester);
    for (var i = 0; i < 2; i++) {
      stage.receive({'type': 'error', 'message': 'boom', 'fatal': true});
      await tester.pump();
    }
    await tester.pump();
    expect(find.byType(ClassicStage), findsOneWidget);
    expect(find.textContaining('was only practice', findRichText: true),
        findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('was only practice', findRichText: true),
        findsOneWidget);
    await close(tester);
  });
}
