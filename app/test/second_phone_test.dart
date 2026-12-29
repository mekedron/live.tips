import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/features/cards/cards_screen.dart';
import 'package:live_tips/features/first_start/open_profile_screen.dart';
import 'package:live_tips/features/first_start/start_welcome_screen.dart';
import 'package:live_tips/features/onboarding/profile_pick_screen.dart';
import 'package:live_tips/features/save/save_cards.dart';
import 'package:live_tips/features/settings/add_device_screen.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_added_notice.dart';
import 'package:live_tips/features/stripe/stripe_get_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_sheet.dart';
import 'package:live_tips/features/stripe/stripe_send_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_transfer_widgets.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/code_scanner.dart';
import 'package:live_tips/widgets/qr_card.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'helpers.dart';
import 'stripe_key_transfer_screens_test.dart' show FakeCamera;
import 'stripe_world.dart';

const _code = 'AbCd1234_-ZzYyXxWwVvQq';

class _Codes extends LinkCodeService {
  _Codes({this.refuses});

  final LinkCodeErrorKind? refuses;
  final states = StreamController<LinkCodeState>.broadcast();
  String? confirmed;
  bool tooLate = false;
  int made = 0;
  int redeemed = 0;

  @override
  Future<LinkCode> createLinkCode() async {
    made++;
    if (refuses case final kind?) throw LinkCodeError(kind);
    return LinkCode(
      code: _code,
      expiresAtMs:
          DateTime.now().add(const Duration(minutes: 2)).millisecondsSinceEpoch,
    );
  }

  @override
  Stream<LinkCodeState> watchLinkCode(String code) => states.stream;

  @override
  Future<void> confirmLinkCode(String code) async {
    if (tooLate) {
      throw const LinkCodeError(LinkCodeErrorKind.failedPrecondition);
    }
    confirmed = code;
  }

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    redeemed++;
    if (refuses case final kind?) throw LinkCodeError(kind);
    return 'nonce';
  }

  @override
  Future<String> awaitToken({
    required String code,
    required String nonce,
    Duration interval = const Duration(seconds: 2),
    Duration timeout = const Duration(minutes: 2),
    bool Function()? keepWaiting,
  }) =>
      Completer<String>().future;
}

/// Every shape a page has to fit.
const _screens = [
  ('a phone', Size(390, 844), 1.0),
  ('a phone sideways', Size(844, 390), 1.0),
  ('a small phone', Size(320, 568), 1.0),
  ('a phone with large text', Size(390, 844), 2.0),
  ('a tablet', Size(820, 1180), 1.0),
  ('a tablet sideways', Size(1180, 820), 1.0),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  setUp(() => MobileScannerPlatform.instance = FakeCamera());

  Finder text(String part) => find.textContaining(part, findRichText: true);

  /// Not pumpAndSettle: a spinner and the countdown never settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = text(label).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  void shape(WidgetTester tester, Size size, [double scale = 1]) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
  }

  Widget app(Widget home) => MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: home,
      );

  /// A page without an account's data behind it.
  Future<ProviderContainer> open(
    WidgetTester tester,
    Widget page, {
    bool on = true,
    ArtistKind kind = ArtistKind.signedIn,
    _Codes? codes,
    List<Override> also = const [],
  }) async {
    final store = await seededStore();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      linkCodeServiceProvider.overrideWithValue(codes ??= _Codes()),
      accountLinkCodesProvider.overrideWithValue((_) => codes!),
      newFlowReleaseProvider
          .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
      artistKindProvider.overrideWithValue(kind),
      ...also,
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: app(page)));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await settle(tester);
    return container;
  }

  /// The second device of an account whose band takes cards.
  Future<(StripeWorld, StripeDevice, StripeDevice)> two(
    WidgetTester tester, {
    bool on = true,
  }) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice first, second;
    final also = [
      scannerAvailableProvider.overrideWithValue(true),
      newFlowReleaseProvider
          .overrideWithValue(on ? NewFlow.everyone : NewFlow.off),
    ];
    await tester.runAsync(() async {
      await w.addBand();
      first = await w.device(canScan: true, also: also);
      await first.stripe.connect(key, draft: StripeDevice.draft);
      await first.stripe.testConnection();
      await pumpEventQueue();
      second = await w.device(id: 'second', canScan: true, also: also);
    });
    return (w, first, second);
  }

  Future<void> showOn(
      WidgetTester tester, StripeDevice device, Widget page) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container, child: app(page)));
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await settle(tester);
  }

  group('"I already use live.tips"', () {
    testWidgets('offers the sign-in and a code', (tester) async {
      shape(tester, const Size(390, 1200));
      await open(tester, const OpenProfileScreen());
      expect(find.text('Open your profile on this phone'), findsOneWidget);
      expect(find.text('Sign in with Apple'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(text('Never signed in before?'), findsOneWidget);
      await tap(tester, 'Use a code from my first phone');
      expect(find.text('Take both phones'), findsOneWidget);
      await tap(tester, 'Back to sign-in');
      expect(find.text('Take both phones'), findsNothing);
      expect(find.text('Open your profile on this phone'), findsOneWidget);
    });

    testWidgets('opens the page, not the sheet', (tester) async {
      shape(tester, const Size(390, 1600));
      await open(tester, const StartWelcomeScreen(),
          kind: ArtistKind.noAccount,
          also: [
            authServiceProvider.overrideWithValue(FakeAuthService(
                nextUser: const AuthUser(
                    uid: 'u1', kind: AccountKind.google, displayName: 'Casey'))),
          ]);
      await tap(tester, 'I already use live.tips');
      expect(find.byType(OpenProfileScreen), findsOneWidget);
      await tap(tester, 'Sign in with Google');
      // This account has no profile yet. The first page of the app says so.
      expect(find.byType(OpenProfileScreen), findsNothing);
      expect(find.text('What is your artist or band name?'), findsNothing);
    });
  });

  group('the steps name buttons that exist', () {
    testWidgets('Settings, Security, Add a phone, Sign it in', (tester) async {
      final (_, first, _) = await two(tester);
      shape(tester, const Size(500, 3000));
      await showOn(tester, first, const Scaffold(body: SettingsScreen()));
      await tap(tester, 'Security');
      expect(find.byType(SecurityScreen), findsOneWidget);
      expect(find.text('Scan QR'), findsNothing);
      await tap(tester, 'Add a phone');
      expect(find.byType(AddDeviceScreen), findsOneWidget);
    });

    testWidgets('with the switch off they are where they were',
        (tester) async {
      final (_, first, _) = await two(tester, on: false);
      shape(tester, const Size(500, 3000));
      await showOn(tester, first, const Scaffold(body: SettingsScreen()));
      expect(find.text('Security'), findsNothing);
      expect(find.text('Add a phone'), findsNothing);
      await showOn(tester, first, const SecurityScreen());
      expect(find.text('Add device'), findsOneWidget);
      expect(find.text('Scan QR'), findsOneWidget);
    });
  });

  group('"Add a phone"', () {
    testWidgets('shows the code, asks, and tells the end', (tester) async {
      shape(tester, const Size(390, 844));
      final codes = _Codes();
      await open(tester, const AddDeviceScreen(), codes: codes);
      expect(tester.widget<QrBlock>(find.byType(QrBlock)).data,
          'https://tip.live.tips/link#c=$_code');
      expect(text('open the camera and point it at this code'), findsOneWidget);
      expect(text(' left'), findsOneWidget);
      expect(text('Show this code only to your own phone.'), findsOneWidget);

      codes.states.add(const LinkCodeState(
        status: LinkCodeStatus.claimed,
        requesterName: 'Safari on iPhone',
        requesterPlatform: 'web',
      ));
      await settle(tester);
      expect(find.byType(QrBlock), findsNothing);
      expect(find.text('Sign in Safari on iPhone?'), findsOneWidget);
      expect(text('Is this phone yours and in front of you?'), findsOneWidget);
      expect(codes.confirmed, isNull);
      await tap(tester, 'Sign it in');
      expect(codes.confirmed, _code);

      codes.states.add(const LinkCodeState(
          status: LinkCodeStatus.used, requesterName: 'Safari on iPhone'));
      await settle(tester);
      expect(find.text('Your other phone is signed in'), findsOneWidget);
    });

    testWidgets('"Sign it in" too late is about the code, not the sign-in',
        (tester) async {
      shape(tester, const Size(390, 844));
      final codes = _Codes()..tooLate = true;
      await open(tester, const AddDeviceScreen(), codes: codes);
      codes.states.add(const LinkCodeState(status: LinkCodeStatus.claimed));
      await settle(tester);
      await tap(tester, 'Sign it in');
      expect(text('This code no longer works. Make a new one.'),
          findsOneWidget);
      expect(text('signed out'), findsNothing);
      await tap(tester, 'New code');
      expect(find.byType(QrBlock), findsOneWidget);
    });

    testWidgets('lets nobody in after "This is not my phone"', (tester) async {
      shape(tester, const Size(390, 844));
      final codes = _Codes();
      await open(tester, const AddDeviceScreen(), codes: codes);
      codes.states.add(const LinkCodeState(status: LinkCodeStatus.claimed));
      await settle(tester);
      await tap(tester, 'This is not my phone');
      expect(codes.confirmed, isNull);
      expect(text('The other phone was not signed in.'), findsOneWidget);
      await tap(tester, 'New code');
      expect(codes.made, 2);
    });

    for (final (kind, says) in [
      (LinkCodeErrorKind.resourceExhausted, 'Wait a minute, then try again.'),
      (LinkCodeErrorKind.unauthenticated, 'You are signed out.'),
      (LinkCodeErrorKind.network, 'Check your internet, then try again.'),
    ]) {
      testWidgets('says what to do after ${kind.name}', (tester) async {
        await open(tester, const AddDeviceScreen(), codes: _Codes(refuses: kind));
        expect(text(says), findsOneWidget);
      });
    }

    for (final kind in [ArtistKind.noAccount, ArtistKind.guest]) {
      testWidgets('asks ${kind.name} to save the profile first',
          (tester) async {
        final codes = _Codes();
        await open(tester, const AddDeviceScreen(), codes: codes, kind: kind);
        expect(find.text('Save your profile first'), findsOneWidget);
        expect(find.text('Sign in with Apple'), findsOneWidget);
        expect(codes.made, 0);
      });
    }
  });

  group('the link on the new phone', () {
    testWidgets('says what to do on the first phone', (tester) async {
      await open(tester, const ScanDeviceScreen(initialCode: _code),
          kind: ArtistKind.noAccount);
      expect(find.text('Now take your first phone'), findsOneWidget);
      expect(text('Sign it in'), findsOneWidget);
    });

    testWidgets('tries the same code again after a lost connection',
        (tester) async {
      final codes = _Codes(refuses: LinkCodeErrorKind.network);
      await open(tester, const ScanDeviceScreen(initialCode: _code),
          codes: codes, kind: ArtistKind.noAccount);
      expect(text('Check your internet'), findsOneWidget);
      await tap(tester, 'Try again');
      expect(codes.redeemed, 2);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('sends the artist back for a new code', (tester) async {
      await open(tester, const ScanDeviceScreen(initialCode: _code),
          codes: _Codes(refuses: LinkCodeErrorKind.failedPrecondition),
          kind: ArtistKind.noAccount);
      expect(text('Make a new code on your first phone.'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('has the texts of today with the switch off', (tester) async {
      await open(tester, const ScanDeviceScreen(initialCode: _code),
          kind: ArtistKind.noAccount, on: false);
      expect(find.text('Waiting for confirmation'), findsOneWidget);
    });
  });

  group('after the sign-in', () {
    testWidgets('Home says that all is well, and nothing opens by itself',
        (tester) async {
      final (_, _, second) = await two(tester);
      second.container.read(deviceJustAddedProvider.notifier).set();
      await showOn(
          tester,
          second,
          const Scaffold(
            body: Column(
              children: [HomeStepCard(), StripeAddedNotice(active: true)],
            ),
          ));
      expect(find.text('You are ready to play'), findsOneWidget);
      expect(find.byType(StripeAddedDeviceScreen), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await settle(tester);
      expect(find.text('You are ready to play'), findsNothing);
    });

    testWidgets('a picked profile counts as just added', (tester) async {
      final (_, _, second) = await two(tester);
      await showOn(tester, second, const ProfilePickScreen());
      expect(second.container.read(deviceJustAddedProvider), isNull);
      await tap(tester, 'Neon Foxes');
      expect(second.container.read(deviceJustAddedProvider), isNotNull);
    });
  });

  group('the key from Stripe', () {
    testWidgets('two ways side by side, and only when something needs it',
        (tester) async {
      final (_, _, second) = await two(tester);
      shape(tester, const Size(390, 1200));
      await showOn(tester, second, const StripeKeyScreen());
      expect(find.text('Card tips work on this phone'), findsOneWidget);
      expect(find.text('Get the key from my other phone'), findsOneWidget);
      expect(find.text('Create a new key at Stripe'), findsOneWidget);
      expect(find.text('Disconnect Stripe'), findsOneWidget);
      await tap(tester, 'Create a new key at Stripe');
      expect(find.byType(CardsScreen), findsOneWidget);
    });

    testWidgets('the sheet has the same two ways', (tester) async {
      final (_, _, second) = await two(tester);
      shape(tester, const Size(390, 1200));
      await showOn(
          tester,
          second,
          Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => ensureStripeKey(context, ref),
                child: const Text('change prices'),
              ),
            ),
          ));
      await tap(tester, 'change prices');
      expect(find.text('For this you need the key from Stripe'), findsOneWidget);
      expect(find.text('Create a new key at Stripe'), findsOneWidget);
      await tap(tester, 'Get the key from my other phone');
      expect(find.byType(StripeGetKeyScreen), findsOneWidget);
    });

    testWidgets('no key on the other phone: there is a way on', (tester) async {
      final (_, _, second) = await two(tester);
      shape(tester, const Size(390, 1200));
      await showOn(tester, second, const StripeKeyScreen());
      expect(find.text('You need the phone where you pasted the key.'),
          findsOneWidget);
      Future<void> creates() async {
        await tap(tester, 'Create a new key at Stripe');
        expect(find.byType(CardsScreen), findsOneWidget);
        expect(find.text('Cards'), findsOneWidget);
        Navigator.of(tester.element(find.byType(CardsScreen))).pop();
        await settle(tester);
      }

      await showOn(tester, second, const StripeGetKeyScreen());
      expect(text("You don't see this button there?"), findsOneWidget);
      await creates();
      await tap(tester, 'Scan with this phone instead');
      expect(text("You don't see this button there?"), findsOneWidget);
      await creates();
      tester.widget<CodeScanner>(find.byType(CodeScanner)).onCode('nonsense');
      await settle(tester);
      expect(text('This is not the right code.'), findsOneWidget);
      await creates();
    });

    testWidgets('a tablet sideways: the way on is in sight below the camera',
        (tester) async {
      final (_, _, second) = await two(tester);
      shape(tester, const Size(1180, 820), 0.6);
      await showOn(tester, second, const StripeGetKeyScreen());
      await tap(tester, 'Scan with this phone instead');
      expect(tester.getRect(find.text('Create a new key at Stripe')).bottom,
          lessThan(820));
    });

    testWidgets('goes from the first phone to the second', (tester) async {
      final (w, first, second) = await two(tester);
      shape(tester, const Size(1000, 1600));
      Finder on(StripeDevice device, Finder what) => find.descendant(
          of: find.byKey(ValueKey(device)), matching: what);
      Finder says(StripeDevice device, String part) => on(device, text(part));
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [
          for (final (device, page) in [
            (first, const StripeSendKeyScreen() as Widget),
            (second, const StripeGetKeyScreen()),
          ])
            Expanded(
              key: ValueKey(device),
              child: UncontrolledProviderScope(
                  container: device.container, child: app(page)),
            ),
        ]),
      ));
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await settle(tester);
      expect(says(second, 'Take your other phone and open live.tips.'),
          findsOneWidget);
      expect(says(second, 'Scan with this phone instead'), findsOneWidget);
      expect(says(first, 'Point the camera at the code on the other phone.'),
          findsOneWidget);

      tester.widget<CodeScanner>(on(first, find.byType(CodeScanner))).onCode(
          tester
              .widget<TransferCodeCard>(
                  on(second, find.byType(TransferCodeCard)))
              .code
              .text);
      await settle(tester);
      expect(says(first, 'Send the Stripe key to second?'), findsOneWidget);
      expect(says(first, 'Send it only to a phone that is yours'),
          findsOneWidget);
      expect(await second.key, isNull);
      await tester.tap(says(first, 'Send the key').last);
      await settle(tester);
      expect(says(second, 'The key is on this phone'), findsOneWidget);
      expect(await second.key, key);
      expect(w.everythingOnTheServer, isNot(contains(key)));
    });

    testWidgets('with the switch off the page of today stays', (tester) async {
      final (_, _, second) = await two(tester, on: false);
      shape(tester, const Size(500, 2000));
      await showOn(tester, second, const StripeKeyScreen());
      expect(find.text('Get the Stripe key'), findsOneWidget);
      expect(find.text('Card tips work on this phone'), findsNothing);
      await tap(tester, 'Get the Stripe key');
      expect(text('Scan this code there.'), findsOneWidget);
    });
  });

  for (final (name, size, scale) in _screens) {
    testWidgets('the pages fit $name', (tester) async {
      shape(tester, size, scale);
      await open(tester, const OpenProfileScreen());
      await open(tester, const UseCodeScreen());
      await open(tester, const AddDeviceScreen(), kind: ArtistKind.noAccount);
      final codes = _Codes();
      await open(tester, const AddDeviceScreen(), codes: codes);
      codes.states.add(const LinkCodeState(
          status: LinkCodeStatus.claimed,
          requesterName: 'The very long name of somebody\'s phone'));
      await settle(tester);
      expect(text('Sign in The very long'), findsOneWidget);
      await open(tester, const ScanDeviceScreen(initialCode: _code),
          kind: ArtistKind.noAccount);
      final (_, _, second) = await two(tester);
      await showOn(tester, second, const StripeKeyScreen());
      await showOn(tester, second, const StripeGetKeyScreen());
      expect(tester.takeException(), isNull);
    });
  }
}
