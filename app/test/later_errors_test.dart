import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/account_data_repository.dart'
    show AccountDataRepository;
import 'package:live_tips/data/stripe/stripe_clean_up.dart';
import 'package:live_tips/data/stripe/stripe_problem.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/first_start/choose_way_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_chrome.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/card_tips.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/features/stripe/stripe_move_card.dart';
import 'package:live_tips/features/stripe/stripe_settings_view.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart' show askFirestoreProvider;
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'cache_first_firestore.dart';
import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
import 'stripe_world.dart';

/// A set whose tips arrive only in part, or not at all.
class _Set extends LiveSessionController {
  _Set(this.relay, this.problem);

  final RelayHealth? relay;
  final StripeProblem? problem;

  @override
  LiveState? build() => LiveState(
        session: LiveSession(
            id: 'set_1',
            startedAt: DateTime(2026, 12, 1),
            currency: 'eur',
            goalMinor: 1000,
            tips: []),
        health: problem == null ? PollHealth.ok : PollHealth.error,
        problem: problem,
        relay: relay,
      );
}

/// Nothing can be switched off at Stripe.
class _Refusing extends StripeKeyController {
  @override
  Future<StripeCleanUp> cleanUpFor(String bandId,
          {AccountDataRepository? data,
          Set<String> gone = const {},
          bool unsure = false}) =>
      throw StateError('storage');
}

/// What goes wrong after the first start, in the words of the new flow. With
/// the switch off every page keeps the words it had.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  /// The test font is twice as wide as the app's.
  void narrowFont(WidgetTester tester) {
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> show(
      WidgetTester tester, ProviderContainer container, Widget home,
      {Size size = const Size(390, 844)}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    narrowFont(tester);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(body: home),
      ),
    ));
    await settle(tester);
  }

  /// A profile of this device alone.
  Future<ProviderContainer> local(
    WidgetTester tester, {
    bool cards = false,
    bool on = true,
    bool page = false,
    LiveSessionController Function()? set,
    StripeKeyController Function()? keys,
  }) async {
    late ProviderContainer container;
    await tester.runAsync(() async {
      final store = await seededStore();
      if (page) {
        await store.saveRelayJar(
            kTestAccountId,
            const RelayJar(
              jarId: 'jar_1',
              tipUrl: 'https://tip.live.tips/t/jar_1',
              artistName: 'The Midnight Foxes',
              currency: 'eur',
              revolutUsername: 'foxes',
              createdAtMs: 1,
            ));
      }
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(cards ? key : null),
        stageCapabilityProvider.overrideWithValue(false),
        newFlowReleaseProvider
            .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
        if (set != null) liveSessionProvider.overrideWith(set),
        if (keys != null) stripeKeyProvider.overrideWith(keys),
      ]);
    });
    addTearDown(container.dispose);
    return container;
  }

  group('the line above the stage', () {
    const lines = {
      'offline':
          'No internet. Fans can still pay you. Tips show here later.',
      'code_stopped':
          'Your QR code stopped working. Make a new one after the set.',
      'many_devices': 'Your tips are open on too many devices. Tips may not '
          'show here.',
      'cards': 'Card tips may not show here. Fans can still pay you. You can '
          'fix it after the set.',
    };
    for (final (what, cards, relay, problem, line) in [
      ('all is well', true, RelayHealth.ok, null, null),
      ('no internet, no cards', false, RelayHealth.down, null, 'offline'),
      (
        'no internet, cards too',
        true,
        RelayHealth.down,
        StripeProblem.offline,
        'offline'
      ),
      (
        'no internet, cards alone',
        true,
        null,
        StripeProblem.offline,
        'offline'
      ),
      (
        'only Stripe does not answer',
        true,
        RelayHealth.ok,
        StripeProblem.busy,
        null
      ),
      (
        'no internet, with an account and without cards',
        false,
        null,
        StripeProblem.offline,
        'offline'
      ),
      ('Stripe is out of order', true, null, StripeProblem.busy, null),
      ('only the page is down', true, RelayHealth.down, null, null),
      ('a dead code', false, RelayHealth.unauthorized, null, 'code_stopped'),
      ('too many devices', false, RelayHealth.deviceLimit, null, 'many_devices'),
      (
        'a dead key',
        true,
        RelayHealth.ok,
        StripeProblem.dead,
        'cards'
      ),
      (
        'a dead key and no internet',
        true,
        RelayHealth.down,
        StripeProblem.dead,
        'cards'
      ),
    ]) {
      testWidgets(what, (tester) async {
        mockWakelock();
        final container = await local(tester,
            cards: cards, set: () => _Set(relay, problem));
        await show(tester, container, const LiveScreen(),
            size: const Size(1180, 820));
        for (final MapEntry(:key, :value) in lines.entries) {
          expect(find.text(value), key == line ? findsOneWidget : findsNothing,
              reason: key);
        }
        for (final old in ['relay_down', 'stripe_dead']) {
          expect(find.text(kEnStrings['live.${old}_banner']!), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    for (final size in [const Size(844, 390), const Size(932, 430)]) {
      testWidgets('a phone sideways, ${size.width}: the panel with the code is '
          'whole and does not move', (tester) async {
        mockWakelock();
        Future<Rect> panel(RelayHealth relay) async {
          final container = await local(tester,
              cards: true,
              page: true,
              set: () => _Set(relay,
                  relay == RelayHealth.ok ? null : StripeProblem.dead));
          await show(tester, container, const LiveScreen(), size: size);
          expect(tester.takeException(), isNull);
          expect(find.text('Scan to tip').hitTestable(), findsOneWidget);
          final rect = tester.getRect(find.byType(StageQrPanel));
          if (relay != RelayHealth.ok) {
            expect(tester.getRect(find.text(lines['cards']!)).right,
                lessThan(rect.left));
          }
          await tester.pumpWidget(const SizedBox());
          return rect;
        }

        expect(await panel(RelayHealth.down), await panel(RelayHealth.ok));
      });
    }

    for (final (relay, problem, banner) in [
      (RelayHealth.down, null, 'live.relay_down_banner'),
      (null, StripeProblem.dead, 'live.stripe_dead_banner'),
    ]) {
      testWidgets('with the switch off stays $banner', (tester) async {
        mockWakelock();
        final container = await local(tester,
            cards: problem != null,
            on: false,
            set: () => _Set(relay, problem));
        await show(tester, container, const LiveScreen(),
            size: const Size(1180, 820));
        expect(find.text(kEnStrings[banner]!), findsOneWidget);
        for (final line in lines.values) {
          expect(find.text(line), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  testWidgets('a refused key while Stripe told us about tips before: nobody '
      'knows, and nothing says that all is well', (tester) async {
    late StripeDevice phone;
    await tester.runAsync(() async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      phone = await w.device(also: [
        newFlowReleaseProvider.overrideWithValue(NewFlow.everyone),
      ]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await pumpEventQueue();
      w.stripe.keys.remove(key);
      phone.container
          .read(appStateProvider.notifier)
          .stripeKeyRefused(phone.app.keyInUse);
    });
    expect(phone.app.stripeReports, isTrue);
    expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
    await show(tester, phone.container,
        const SingleChildScrollView(child: StripeHomeCard()));
    expect(find.text('Card tips may not show here'), findsOneWidget);
    expect(find.text('Connect again'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, phone.container, const StripeSettingsView());
    expect(find.text('Card tips work on this phone'), findsNothing);
    expect(find.text('Card tips may not show here'), findsOneWidget);
    expect(find.text('Create a new key at Stripe'), findsOneWidget);
    // Away from the thumb, at the end of the page.
    expect(tester.getRect(find.text('Disconnect Stripe')).bottom,
        greaterThan(780));
  });

  group('the row "Stripe"', () {
    /// A phone with the key, or the second one of the account without it.
    Future<StripeDevice> phoneOf(
      WidgetTester tester, {
      bool on = true,
      bool here = true,
      bool told = true,
      bool refused = false,
    }) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand();
        final also = [
          newFlowReleaseProvider
              .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
        ];
        phone = await w.device(also: also);
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        if (told) await phone.stripe.testConnection();
        await pumpEventQueue();
        if (!here) phone = await w.device(id: 'second', also: also);
        if (refused) {
          w.stripe.keys.remove(key);
          phone.container
              .read(appStateProvider.notifier)
              .stripeKeyRefused(phone.app.keyInUse);
        }
      });
      expect(phone.app.stripeReports, told);
      return phone;
    }

    final row = find.ancestor(
        of: find.text('Stripe'), matching: find.byType(LtRow));

    Future<void> list(WidgetTester tester, StripeDevice phone,
        {bool on = true}) async {
      await show(tester, phone.container,
          on ? const TipPageScreen() : const SettingsScreen(),
          size: const Size(390, 2400));
      expect(row, findsOneWidget);
    }

    void says(WidgetTester tester, String? line, {required bool dot}) {
      expect(
          find.descendant(
              of: row,
              matching: line == null
                  ? find.textContaining('ard tips')
                  : find.text(line)),
          line == null ? findsNothing : findsOneWidget);
      final green = tester
          .widgetList<Container>(
              find.descendant(of: row, matching: find.byType(Container)))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where((box) => box.color == LtColors.light.success);
      expect(green, hasLength(dot ? 1 : 0));
    }

    for (final (what, here, told, refused, line, dot) in [
      ('tips arrive, key here', true, true, false,
          'Card tips work on this phone', true),
      ('tips arrive, no key here', false, true, false,
          'Card tips work on this phone', true),
      ('refused key, nobody knows', true, true, true,
          'Card tips may not show here', false),
      ('refused key, tips never arrived', true, false, true,
          "Card tips don't show here now", false),
      ('no key here, tips never arrived', false, false, false,
          "Card tips don't show here now", false),
      ('key here, no word from Stripe yet', true, false, false,
          'Stripe has not reached us yet', false),
    ]) {
      testWidgets(what, (tester) async {
        final phone =
            await phoneOf(tester, here: here, told: told, refused: refused);
        await list(tester, phone);
        // Where card tips work the green dot says enough.
        says(tester, dot ? null : line, dot: dot);
        expect(find.descendant(of: row, matching: find.textContaining('abcd')),
            findsNothing);
        await tester.pumpWidget(const SizedBox());
        // The page behind it never says something else.
        await show(tester, phone.container, const StripeSettingsView(),
            size: const Size(390, 2400));
        for (final other in CardTips.values) {
          final text = find.text(kEnStrings[other.title]!);
          if (kEnStrings[other.title] != line) {
            expect(text, findsNothing);
          } else if (!(here && other == CardTips.arrive)) {
            // With a key that works the page has no need to say so.
            expect(text, findsOneWidget);
          }
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('with the switch off it stays', (tester) async {
      final phone = await phoneOf(tester, on: false, refused: true);
      await list(tester, phone, on: false);
      expect(find.textContaining('Card tips'), findsNothing);
      says(
          tester,
          kEnStrings['settings.main.stripe_connected_subtitle']!
              .replaceAll('{key}', phone.app.maskedStripeKey),
          dot: true);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a profile without an account, refused key: row and page agree',
        (tester) async {
      final container = await local(tester, cards: true);
      final app = container.read(appStateProvider.notifier);
      app.stripeKeyRefused(container.read(appStateProvider).keyInUse);
      await show(tester, container, const TipPageScreen(),
          size: const Size(390, 2400));
      says(tester, "Card tips don't show here now", dot: false);
      await tester.pumpWidget(const SizedBox());
      await show(tester, container, const StripeKeyScreen());
      expect(find.text("Card tips don't show here now"), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('a disconnect without an account that failed is said below the '
      'button', (tester) async {
    final container = await local(tester, cards: true, keys: _Refusing.new);
    await show(tester, container, const StripeKeyScreen());
    final button = find.text('Disconnect Stripe');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle(tester);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await settle(tester);
    final said = find.text(kEnStrings['stripe.disconnect_failed']!);
    expect(said, findsOneWidget);
    expect(tester.getTopLeft(said).dy,
        greaterThan(tester.getBottomLeft(button).dy));
    expect(tester.getBottomLeft(said).dy, lessThanOrEqualTo(844));
    await tester.pumpWidget(const SizedBox());
  });

  for (final account in [true, false]) {
    testWidgets('the same key again, ${account ? 'with' : 'without'} an '
        'account: Home is quiet at once', (tester) async {
      late StripeDevice phone;
      late StripeWorld w;
      await tester.runAsync(() async {
        w = StripeWorld()..stripe.allow(key);
        final also = [
          newFlowReleaseProvider.overrideWithValue(NewFlow.everyone),
          stageCapabilityProvider.overrideWithValue(false),
        ];
        if (account) {
          await w.addBand();
          phone = await w.device(also: also);
          await phone.stripe.connect(key, draft: StripeDevice.draft);
          await phone.stripe.testConnection();
        } else {
          final link = w.stripe.addLink();
          final store = await seededStore();
          await store.saveTipJar(kTestAccountId, w.jar(link));
          phone = await w.device(
              local: store, stored: {}, signedIn: false, also: also);
          await phone.stripe.connectHere(key, draft: StripeDevice.draft);
        }
        await pumpEventQueue();
        w.stripe.keys.remove(key);
      });
      await show(tester, phone.container, const AppShell());
      final card = find.text(account
          ? 'Card tips may not show here'
          : "Card tips don't show here now");
      expect(card, findsOneWidget);
      await tester.runAsync(() async {
        w.stripe.allow(key);
        await (account
            ? phone.stripe.connect(key, draft: StripeDevice.draft)
            : phone.stripe.connectHere(key, draft: StripeDevice.draft));
      });
      await settle(tester);
      for (final title in [
        'Card tips may not show here',
        "Card tips don't show here now",
      ]) {
        expect(find.text(title), findsNothing);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final size in [const Size(390, 844), const Size(1180, 820)]) {
    testWidgets('Home itself says so, ${size.width.round()} wide',
        (tester) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand();
        phone = await w.device(also: [
          newFlowReleaseProvider.overrideWithValue(NewFlow.everyone),
          stageCapabilityProvider.overrideWithValue(false),
        ]);
        await phone.stripe.connect(key, draft: StripeDevice.draft);
        await phone.stripe.testConnection();
        await pumpEventQueue();
        w.stripe.keys.remove(key);
        await phone.stripe.testConnection();
      });
      await show(tester, phone.container, const AppShell(), size: size);
      expect(find.text('Card tips may not show here'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final on in [true, false]) {
    testWidgets('a key Stripe refuses, on Home, flow ${on ? 'on' : 'off'}',
        (tester) async {
      late StripeDevice phone;
      await tester.runAsync(() async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand(link: w.stripe.addLink());
        phone = await w.device(also: [
          newFlowReleaseProvider
              .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
        ]);
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        w.stripe.expired.add(key);
        await phone.stripe.check();
      });
      await show(
          tester,
          phone.container,
          const SingleChildScrollView(
              child: StripeHomeCard(otherwise: Text('the next card'))));
      expect(find.text("Card tips don't show here now"),
          on ? findsOneWidget : findsNothing);
      expect(find.text('Connect again'), on ? findsOneWidget : findsNothing);
      expect(find.text('Not now'), findsNothing);
      expect(find.text('the next card'), findsNothing);
    });

    testWidgets(
        'opened again without internet: Home says what it waits for, flow '
        '${on ? 'on' : 'off'}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      await acceptCurrentTerms(store);
      await readAllNews(store);
      await store.saveAccountsDirectory(AccountsDirectory.initial()
          .withAccount(const AppAccount(
              id: 'uid_cloud', name: 'Casey', kind: AccountKind.google))
          .withActive('uid_cloud'));
      final db = CacheFirstFirestore('uid_cloud')
        ..report(const {}, fromCache: true);
      narrowFont(tester);
      var gone = true;
      await tester.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(store),
          secureStoreProvider.overrideWithValue(FakeSecureStore()),
          initialApiKeyProvider.overrideWithValue(null),
          newFlowReleaseProvider
              .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
          askFirestoreProvider.overrideWithValue((_) async {
            if (gone) throw Exception('no internet');
          }),
          authServiceProvider.overrideWithValue(FakeAuthService(
              user:
                  const AuthUser(uid: 'uid_cloud', kind: AccountKind.google))),
          firestoreProvider.overrideWithValue(db),
          tipSourceFactoryProvider.overrideWithValue(
              ({required demo, required apiKey, required jar}) =>
                  NullTipSource()),
          relayChannelFactoryProvider.overrideWithValue(
              ({required demo, required jar, required secret}) => null),
        ],
        child: const LiveTipsApp(),
      ));
      final waiting = find.text('Waiting for the internet');
      final slow = find.text('Opening your profile…');
      await tester.pump(const Duration(seconds: 1));
      expect(waiting, findsNothing);
      expect(slow, findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(slow, on ? findsOneWidget : findsNothing);
      expect(waiting, findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(waiting, on ? findsOneWidget : findsNothing);
      expect(slow, findsNothing);
      gone = false;
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(waiting, findsNothing);
      expect(slow, on ? findsOneWidget : findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      db.report(const {
        'band_1': {'name': 'The Foxes', 'createdAtMs': 1}
      }, fromCache: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(waiting, findsNothing);
      expect(find.byType(SetupHomeScreen), findsOneWidget);
    });

    testWidgets('a wrong Revolut name in Settings, flow ${on ? 'on' : 'off'}',
        (tester) async {
      final container = await local(tester, on: on);
      await show(tester, container,
          const RelayMethodScreen(method: TipMethod.revolut));
      await tester.enterText(find.byType(TextField).first, 'no spaces !');
      await tester.tap(find.text(kEnStrings['settings.relay_method.save_button']!));
      await settle(tester);
      expect(find.text(kEnStrings['settings.relay_method.error_revolut_invalid']!),
          on ? findsNothing : findsOneWidget);
      expect(
          find.text(
              kEnStrings['start.field.revolut_error']!
                  .replaceAll('{app}', 'Revolut')),
          on ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('"Choose one to start" follows cards that begin to work',
      (tester) async {
    final container = await local(tester);
    await show(tester, container, 
        const ChooseWayScreen(ways: [TipMethod.stripe, TipMethod.revolut]));
    expect(find.text('Choose one to start. You can add the others later.'),
        findsOneWidget);
    expect(find.text('Connected'), findsNothing);
    expect(find.text('Not now'), findsOneWidget);

    await tester.runAsync(() async {
      final repo = container.read(accountDataRepositoryProvider);
      await container
          .read(appStateProvider.notifier)
          .connect(repo, kTestAccountId, key);
      await pumpEventQueue();
    });
    await settle(tester);
    expect(find.text('Connected'), findsNothing,
        reason: 'the link is not made yet');
    await tester.runAsync(() => container
        .read(appStateProvider.notifier)
        .setTipJar(container.read(accountDataRepositoryProvider), kTestAccountId,
            StripeWorld().jar('plink_1')));
    await settle(tester);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Cards work already. You can add another way, now or later.'),
        findsOneWidget);
    expect(find.text('Not now'), findsNothing);
    await tester.tap(find.text('See my QR code'));
    await settle(tester);
    expect(find.byType(QrReadyScreen), findsOneWidget);
  });
}
