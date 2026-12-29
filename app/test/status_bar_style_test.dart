import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/stage_preview_screen.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;

/// No tips: the demo's random ones make a different screen on every run.
class _SilentSource extends TipSource {
  @override
  Future<void> prime(DateTime startedAt,
      {String? resumeCursor, bool backfill = false}) async {}

  @override
  Future<List<Tip>> pollNew() async => const [];

  @override
  String? get cursor => null;
}

/// The clock and battery as the phone was last told to draw them. Read from
/// SystemChrome, so it covers whatever region really lies under the status bar.
void expectIcons(Brightness icons, String where) {
  final style = SystemChrome.latestStyle;
  final background =
      icons == Brightness.dark ? Brightness.light : Brightness.dark;
  expect(style?.statusBarIconBrightness, icons, reason: '$where, Android');
  expect(style?.statusBarBrightness, background, reason: '$where, iPhone');
}

/// The stage pulses forever, so pumpAndSettle never settles there.
Future<void> pumpRoute(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  // The app's own setting is what counts, so the phone is always the opposite.
  for (final (mode, phone, icons) in [
    (AppThemeMode.light, Brightness.dark, Brightness.dark),
    (AppThemeMode.dark, Brightness.light, Brightness.light),
    (AppThemeMode.system, Brightness.light, Brightness.dark),
    (AppThemeMode.system, Brightness.dark, Brightness.light),
  ]) {
    testWidgets('app ${mode.name} on a ${phone.name} phone', (tester) async {
      mockWakelock();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 50, bottom: 30);
      tester.platformDispatcher.platformBrightnessTestValue = phone;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final store = await seededStore();
      await store.saveSettings(AppSettings(themeMode: mode));
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(SecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        stageCapabilityProvider.overrideWithValue(false),
        tipSourceFactoryProvider.overrideWithValue(
            ({required demo, required apiKey, required jar}) =>
                _SilentSource()),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const LiveTipsApp()));
      await tester.pumpAndSettle();
      expect(find.text('Try the demo'), findsOneWidget);
      expectIcons(icons, 'start screen');

      await tester.ensureVisible(find.text('Try the demo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try the demo'));
      await tester.pumpAndSettle();
      expect(find.text('Go live'), findsOneWidget);
      expectIcons(icons, 'Home');

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
          MaterialPageRoute<void>(builder: (_) => const StagePreviewScreen()));
      await pumpRoute(tester);
      expectIcons(Brightness.light, 'stage preview');
      navigator.pop();
      await pumpRoute(tester);
      expectIcons(icons, 'Home after the preview');

      await container
          .read(liveSessionProvider.notifier)
          .start(goalMinor: 10000);
      navigator
          .push(MaterialPageRoute<void>(builder: (_) => const LiveScreen()));
      await pumpRoute(tester);
      expectIcons(Brightness.light, 'stage');
      navigator.pop();
      await pumpRoute(tester);
      expectIcons(icons, 'Home after the stage');

      await tester.pumpWidget(const SizedBox());
      await container.read(liveSessionProvider.notifier).stop();
    });
  }
}
