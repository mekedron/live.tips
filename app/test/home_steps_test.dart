import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/push_service.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/features/cards/cards_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/settings/notification_settings_screen.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/profile_save.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

class _Push extends PushService {
  _Push({this.token = 'tok_test', this.allowed = PushPermission.notDetermined})
      : super(messaging: null);

  final String? token;
  PushPermission allowed;

  @override
  Future<PushSupport> support() async => PushSupport.supported;

  @override
  Future<PushPermission> permission() async => allowed;

  @override
  Future<PushPermission> requestPermission() async =>
      allowed = PushPermission.granted;

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
}

const _save = 'Save your profile';
const _trouble = "Card tips don't show here now";
const _notify = 'Hear about tips off stage';
const _cards = 'Let every fan tip you';
const _today = "Don't miss a tip";

/// The steps on Home come one at a time: trouble with Stripe, the profile, the
/// notifications, cards.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await settle(tester);
  }

  void step(String? wanted) {
    for (final card in [_save, _trouble, _notify, _cards, _today]) {
      expect(find.text(card), card == wanted ? findsOneWidget : findsNothing,
          reason: card);
    }
  }

  late StripeWorld w;
  late StripeDevice phone;

  /// Home of a profile with Revolut, or with cards alone.
  Future<void> home(
    WidgetTester tester, {
    bool on = true,
    bool guest = false,
    bool cards = false,
    int sets = 0,
    String method = 'revolutUsername',
    Size size = const Size(390, 1600),
    _Push? push,
    Widget page = const HomeScreen(),
  }) async {
    await tester.runAsync(() async {
      w = StripeWorld()..stripe.allow(key);
      await w.addBand(link: cards ? w.stripe.addLink() : null);
      if (!cards) {
        await w.bandDoc().update({
          'relayJar': RelayJar.fromJson({
            'jarId': 'jar_1',
            'tipUrl': 'https://live.tips/t/jar_1',
            'artistName': 'Neon Foxes',
            'currency': 'eur',
            method: 'foxy',
            'createdAtMs': 1,
          }).toJson(),
        });
      }
      phone = await w.device(guest: guest, also: [
        newFlowReleaseProvider
            .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
        pushServiceProvider.overrideWithValue(push ?? _Push()),
      ]);
      if (cards) {
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
      }
      for (var i = 0; i < sets; i++) {
        await phone.container.read(laterCardsProvider.notifier).setEnded();
      }
    });
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    // The test font is twice as wide as the app's.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(body: page),
      ),
    ));
    await settle(tester);
  }

  Future<void> setEnded(WidgetTester tester) async {
    await phone.container.read(laterCardsProvider.notifier).setEnded();
    await settle(tester);
  }

  testWidgets('nothing before the first set, then notifications, then cards',
      (tester) async {
    await home(tester);
    step(null);
    await setEnded(tester);
    step(_notify);
    await tap(tester, 'Turn on');
    step(_cards);
    expect(
        find.text('Not every fan has Revolut. Add cards, Apple Pay and Google '
            'Pay. Your QR code stays the same.'),
        findsOneWidget);
    await tap(tester, 'Add cards');
    expect(find.byType(CardsScreen), findsOneWidget);
  });

  testWidgets('"Not now" to notifications is for good', (tester) async {
    await home(tester, sets: 1);
    await tap(tester, 'Not now');
    step(_cards);
    for (var i = 0; i < 4; i++) {
      await setEnded(tester);
      step(_cards);
    }
  });

  testWidgets('"Not now" to cards: once more after the third set, then never',
      (tester) async {
    await home(tester,
        sets: 1, push: _Push(allowed: PushPermission.denied));
    step(_cards);
    await tap(tester, 'Not now');
    step(null);
    await setEnded(tester);
    step(null);
    await setEnded(tester);
    step(_cards);
    await tap(tester, 'Not now');
    for (var i = 0; i < 3; i++) {
      await setEnded(tester);
      step(null);
    }
  });

  testWidgets('the profile comes before both', (tester) async {
    await home(tester, guest: true, sets: 1);
    step(_save);
    await tap(tester, 'Not now');
    // A guest gets no notifications.
    step(_cards);
  });

  testWidgets('trouble with Stripe comes before the notifications',
      (tester) async {
    await home(tester, cards: true, sets: 1);
    step(_notify);
    await tester.runAsync(() async {
      w.stripe.expired.add(key);
      await phone.stripe.check();
    });
    await settle(tester);
    step(_trouble);
  });

  testWidgets('with cards nothing is left to add', (tester) async {
    await home(tester, cards: true, sets: 1);
    await tap(tester, 'Turn on');
    step(null);
  });

  testWidgets('the fan app is called by its name', (tester) async {
    await home(tester,
        sets: 1,
        method: 'monzoUsername',
        push: _Push(allowed: PushPermission.denied));
    expect(find.textContaining('Not every fan has Monzo.'), findsOneWidget);
  });

  testWidgets('a tablet sideways has the same steps', (tester) async {
    await home(tester, sets: 1, size: const Size(1180, 1400));
    step(_notify);
  });

  testWidgets('the browser says no: what to do', (tester) async {
    await home(tester, sets: 1, push: _Push(token: null));
    await tap(tester, 'Turn on');
    expect(
        find.text("Notifications don't work in this browser. Put live.tips on "
            'your Home Screen and open it from there.'),
        findsOneWidget);
  });

  testWidgets('the switch is off: the offer of today, at once and alone',
      (tester) async {
    await home(tester, on: false);
    step(_today);
    await tap(tester, 'Not now');
    step(null);
    for (var i = 0; i < 3; i++) {
      await setEnded(tester);
      step(null);
    }
  });

  for (final on in [true, false]) {
    testWidgets('a guest in the settings, flow ${on ? 'on' : 'off'}',
        (tester) async {
      await home(tester,
          on: on, guest: true, page: const NotificationSettingsScreen());
      expect(find.text('Save your profile first'),
          on ? findsOneWidget : findsNothing);
      expect(find.text('Save it'), on ? findsOneWidget : findsNothing);
      expect(find.text("Guest accounts don't get tip notifications"),
          on ? findsNothing : findsOneWidget);
    });

    testWidgets('switched on in the settings, flow ${on ? 'on' : 'off'}',
        (tester) async {
      await home(tester, on: on, page: const NotificationSettingsScreen());
      await tap(tester, 'Enable notifications');
      expect(
          find.textContaining('You will hear about tips and song requests here.'),
          on ? findsOneWidget : findsNothing);
      expect(find.textContaining('Registered'),
          on ? findsNothing : findsOneWidget);
    });
  }
}
