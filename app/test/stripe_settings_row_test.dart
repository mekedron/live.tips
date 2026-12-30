import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// The Stripe row in Settings and the page behind it say the same about the key.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  final verified = find.textContaining('verified card tips');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> show(WidgetTester tester, StripeDevice device) async {
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    device.container.listen(unreadNotificationsProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const Scaffold(body: SettingsScreen()),
      ),
    ));
    await settle(tester);
  }

  Future<StripeWorld> connected(WidgetTester tester) async {
    final w = StripeWorld()..stripe.allow(key);
    await tester.runAsync(() async {
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    return w;
  }

  /// Stripe's first report about the band.
  Future<void> report(StripeWorld w) =>
      w.bandDoc().update({'stripeConnection.verifiedAtMs': 1});

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  for (final (name, id, status, row) in [
    (
      'not on this device',
      'tablet',
      'Not on this device',
      'Card tips arrive. The key is not on this device.',
    ),
    (
      'refused by Stripe',
      'phone',
      'Stripe no longer accepts it',
      '…\u2060abcd — Stripe no longer accepts it',
    ),
  ]) {
    testWidgets('a key that is $name', (tester) async {
      final w = await connected(tester);
      late StripeDevice device;
      await tester.runAsync(() async {
        device = await w.device(id: id);
        if (id == 'phone') {
          await device.stripe.connect(key, draft: StripeDevice.draft);
          device.container
              .read(appStateProvider.notifier)
              .stripeKeyRefused(device.app.keyInUse);
        }
        await report(w);
        await pumpEventQueue();
      });
      expect(device.app.hasStripe, isTrue);
      await show(tester, device);
      expect(find.text('Stripe'), findsOneWidget);
      expect(verified, findsNothing);
      expect(find.text(row), findsOneWidget);

      await tester.tap(find.text('Stripe'));
      await settle(tester);
      expect(find.byType(StripeKeyScreen), findsOneWidget);
      expect(find.text('…\u2060abcd'), findsOneWidget);
      expect(find.text(status), findsOneWidget);
      await close(tester);
    });
  }

  for (final id in ['phone', 'tablet']) {
    testWidgets('Stripe has not reached live.tips yet: $id', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice device;
      await tester.runAsync(() async {
        await w.addBand();
        device = await w.device();
        await device.stripe.connect(key, draft: StripeDevice.draft);
        await w
            .bandDoc()
            .update({'stripeConnection.verifiedAtMs': FieldValue.delete()});
        if (id == 'tablet') device = await w.device(id: id);
        await pumpEventQueue();
      });
      expect(device.app.stripeMoved, isTrue);
      await show(tester, device);
      final late_ = find.text('Stripe has not reached us yet');
      expect(late_, findsOneWidget);
      expect(verified, findsNothing);
      expect(find.textContaining('Card tips arrive'), findsNothing);
      await tester.tap(find.text('Stripe'));
      await settle(tester);
      expect(find.byType(StripeKeyScreen), findsOneWidget);
      expect(late_, findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('a key that works here', (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await report(w);
      await pumpEventQueue();
    });
    await show(tester, phone);
    expect(verified, findsOneWidget);
    await close(tester);
  });

  testWidgets('a key that live.tips holds is on no device, and nothing is wrong',
      (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand(
          link: 'plink_1', connection: StripeWorld.onServer('wxyz'));
      phone = await w.device();
      await pumpEventQueue();
    });
    expect(phone.app.stripeOnServer, isTrue);
    await show(tester, phone);
    expect(verified, findsOneWidget);
    await close(tester);
  });
}
