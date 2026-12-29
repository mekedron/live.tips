import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/app.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/profile_save.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/cards/cards_screen.dart';
import 'package:live_tips/features/first_start/qr_ready_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/save/home_screen_step.dart';
import 'package:live_tips/features/save/saved_profiles_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/cards_trip.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/terms_notice.dart';
import 'package:live_tips/state/stripe_leftovers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Cards in the new flow: to Stripe and back with one button. The whole app
/// runs, and Stripe and our server are the ones of [StripeWorld].

const _band = StripeWorld.band;
final _key = fakeKey('abcd');
final _next = fakeKey('wxyz');

/// The phone's side: what was copied, and the pages that were opened.
class _Phone {
  _Phone(this.world, this.device, this.opened);

  final StripeWorld world;
  StripeDevice device;
  final List<String> opened;

  /// Null refuses, as Safari does when the artist taps beside "Paste".
  String? copied;
  VoidCallback? online;

  AppState get app => device.container.read(appStateProvider);
}

final _logged = <String>[];
DebugPrintCallback? _print;

Future<_Phone> _start(
  WidgetTester tester, {
  StripeWorld? world,
  LocalStore? local,
  Map<String, String>? stored,
  bool signedIn = false,
  bool guest = false,
  StripeDevice? device,
  NewFlow release = NewFlow.everyone,
  Size size = const Size(390, 844),
  double textScale = 1,
  StripeReturn back = StripeReturn.tab,
  BridgeResponse? bridge,
  bool redirects = false,
  String? terms,
  _Phone? restarts,
  void Function()? onTipPage,
}) async {
  _print ??= debugPrint;
  debugPrint = (message, {wrapWidth}) => _logged.add('$message');
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final w = world ?? restarts?.world ?? StripeWorld();
  final opened = restarts?.opened ?? <String>[];
  late _Phone phone;
  final also = [
    newFlowReleaseProvider.overrideWithValue(release),
    stageCapabilityProvider.overrideWithValue(false),
    relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables({
      'updateJarProfile': (_) {
        onTipPage?.call();
        return const {};
      },
    }))),
    openPageProvider.overrideWithValue(opened.add),
    stripeReturnProvider.overrideWithValue(back),
    asksToPasteProvider.overrideWithValue(true),
    onlineNewsProvider.overrideWithValue((heard) {
      phone.online = heard;
      return () {};
    }),
    webRedirectSignInProvider.overrideWithValue(redirects),
    bridgeResponseProvider.overrideWithValue(bridge),
    bridgeLauncherProvider.overrideWithValue((uri) async => true),
  ];
  if (!signedIn && !guest && device == null && restarts == null) {
    local ??= await seededStore(accountId: _band, bandName: 'Neon Foxes');
  }
  final made = (await tester.runAsync(() async {
    if ((signedIn || guest) && restarts == null) {
      if (!(await w.bandDoc().get()).exists) await w.addBand();
    }
    return w.device(
      local: local,
      stored: stored,
      restarts: device ?? restarts?.device,
      signedIn: signedIn || guest,
      guest: guest,
      terms: terms ?? kTermsVersion,
      also: also,
    );
  }))!;
  phone = _Phone(w, made, opened)..copied = restarts?.copied;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform, (call) async {
    if (call.method != 'Clipboard.getData') return null;
    final text = phone.copied;
    if (text == null) throw PlatformException(code: 'NotAllowedError');
    return {'text': text};
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, null));
  await tester.pumpWidget(UncontrolledProviderScope(
      container: made.container, child: const LiveTipsApp()));
  await _wait(tester);
  return phone;
}

/// A spinner never settles.
Future<void> _wait(WidgetTester tester, [int seconds = 2]) async {
  for (var i = 0; i < seconds * 5; i++) {
    await tester.runAsync(() => pumpEventQueue(times: 30));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isEmpty) {
    await tester.scrollUntilVisible(find.text(text), 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
  }
  await tester.ensureVisible(find.text(text).last);
  await tester.pump();
  await tester.tap(find.text(text).last);
  await _wait(tester);
}

Future<void> _open(WidgetTester tester, {bool paste = false}) async {
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(openStripeSteps(context, paste: paste));
  await _wait(tester);
}

Finder _says(String text) => find.textContaining(text, findRichText: true);

/// Closes the app. No test may have written a key into the log.
Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await _wait(tester, 1);
  debugPrint = _print!;
  expect(_logged.join(), isNot(contains('fake0000')));
  _logged.clear();
}

/// Everything the phone has stored outside its keychain.
Future<String> _disk(_Phone phone) async {
  final prefs = phone.device.local;
  return [prefs.readStripeTrip(), prefs.readStripeDeviceState(_band).toJson()]
      .join();
}

/// A profile without an account that takes cards.
Future<(StripeWorld, LocalStore, Map<String, String>, String)> _connected(
    WidgetTester tester,
    {bool page = false}) async {
  final w = StripeWorld();
  w.stripe
    ..allow(_key)
    ..allow(_next);
  final link = w.stripe.addLink();
  final local = await seededStore(accountId: _band, bandName: 'Neon Foxes');
  await local.saveTipJar(_band, w.jar(link));
  if (page) {
    await local.saveRelayJar(
        _band,
        RelayJar(
          jarId: 'jar_1',
          tipUrl: 'https://tip.live.tips/t/jar_1',
          artistName: 'Neon Foxes',
          currency: 'eur',
          revolutUsername: 'neon',
          createdAtMs: 1,
        ));
  }
  final secure = FakeSecureStore();
  await secure.writeApiKey(_band, _key);
  if (page) await secure.writeRelaySecret(_band, 'secret');
  return (w, local, secure.values, link);
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [
      ('Outfit', 'Outfit-700'),
      ('Noto Sans', 'NotoSans-Regular'),
    ]) {
      await (FontLoader(family)
            ..addFont(rootBundle.load('assets/fonts/$file.ttf')))
          .load();
    }
  });

  testWidgets('"Not now": six rights, one paste, and the QR code',
      (tester) async {
    final phone = await _start(tester);
    phone.world.stripe.allow(_key);
    await _open(tester);
    expect(find.text('Save your profile'), findsOneWidget);
    expect(_says('card tips show only on this phone'), findsOneWidget);
    await _tap(tester, 'Not now');
    expect(find.text('Get a key from Stripe'), findsOneWidget);
    expect(_says("Close Stripe's tab"), findsOneWidget);

    await _tap(tester, 'Open Stripe');
    expect(phone.opened.single, contains('apikeys/create'));
    expect(phone.opened.single, contains('permissions[5]'));
    expect(phone.opened.single, isNot(contains('webhook')));
    expect(find.text('Now paste the key'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(phone.device.local.readStripeTrip()!.bandId, _band);

    phone.copied = ' $_key\n';
    await _tap(tester, 'Paste the key');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    expect(await phone.device.secure.readApiKey(_band), _key);
    expect(phone.app.tipJar!.url, contains('plink_'));
    expect(phone.world.stripe.endpoints, isEmpty);
    expect(phone.device.local.readStripeTrip(), isNull);
    await _end(tester);
  });

  testWidgets('every page of the steps is called "Cards"', (tester) async {
    final phone = await _start(tester);
    phone.world.stripe.allow(_key);
    final title = find.descendant(
        of: find.byType(AppBar).last, matching: find.text('Cards'));
    await _open(tester);
    expect(title, findsOneWidget);
    await _tap(tester, 'Not now');
    expect(title, findsOneWidget);
    await _tap(tester, 'Open Stripe');
    expect(title, findsOneWidget);
    expect(find.text('Let every fan tip you'), findsNothing);
    await _end(tester);
  });

  testWidgets('a sign-in: the profile is saved first, then seven rights',
      (tester) async {
    final phone = await _start(tester);
    phone.world.stripe.allow(_key);
    await _open(tester);
    await _tap(tester, 'Sign in with Google');
    await _wait(tester, 4);
    expect(phone.app.artist, ArtistKind.signedIn,
        reason: 'the page about cards must not hold the move up');
    expect((await tester.runAsync(phone.world.bandData))!['name'],
        'Neon Foxes');
    expect(find.text('Get a key from Stripe'), findsOneWidget);
    await _tap(tester, 'Open Stripe');
    expect(phone.opened.single, contains('rak_webhook_write'));
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    expect(phone.world.stripe.endpoints, hasLength(1));
    expect(await phone.device.secure.readDeviceKey(_band), _key);
    expect(phone.world.everythingOnTheServer, isNot(contains(_key)));
    await _end(tester);
  });

  testWidgets('a guest of today keeps the account and gets seven rights',
      (tester) async {
    final phone = await _start(tester, guest: true);
    phone.world.stripe.allow(_key);
    await _open(tester);
    expect(find.text('Save your profile'), findsOneWidget);
    await _tap(tester, 'Sign in with Apple');
    expect(find.text('Get a key from Stripe'), findsOneWidget);
    await _tap(tester, 'Open Stripe');
    expect(phone.opened.single, contains('rak_webhook_write'));
    expect(phone.app.accountId, _band);
    await _end(tester);
  });

  testWidgets('no seventh right while the profile is still on its way',
      (tester) async {
    final phone = await _start(tester);
    await phone.device.local.saveProfileSave(
        const ProfileSaveRecord(uid: 'nobody', step: SaveStep.move));
    await _open(tester);
    expect(phone.app.artist, ArtistKind.noAccount);
    // Whatever page that is, Stripe is never asked for the seventh.
    if (find.text('Not now').evaluate().isNotEmpty) {
      await _tap(tester, 'Not now');
    }
    if (find.text('Open Stripe').evaluate().isNotEmpty) {
      await _tap(tester, 'Open Stripe');
      expect(phone.opened.single, isNot(contains('webhook')));
    }
    await _end(tester);
  });

  testWidgets('the sign-in left the page: cards go on where they were',
      (tester) async {
    var phone = await _start(tester, redirects: true);
    phone.world.stripe.allow(_key);
    await _open(tester);
    await _tap(tester, 'Sign in with Google');
    final pending = phone.device.local.readPendingRedirect()!;
    expect(pending.origin, RedirectOrigin.cards);
    await _end(tester);

    phone = await _start(tester,
        restarts: phone,
        redirects: true,
        bridge: BridgeResponse(nonce: pending.nonce, token: 'token'));
    await _wait(tester, 4);
    expect(find.byType(CardsScreen), findsOneWidget);
    expect(find.text('Get a key from Stripe'), findsOneWidget);
    expect(phone.app.artist, ArtistKind.signedIn);
    await _end(tester);
  });

  testWidgets('the sign-in was cancelled: cards ask again', (tester) async {
    var phone = await _start(tester, redirects: true);
    await _open(tester);
    await _tap(tester, 'Sign in with Google');
    await _end(tester);
    phone = await _start(tester, restarts: phone, redirects: true);
    expect(find.byType(CardsScreen), findsOneWidget);
    expect(find.text('Save your profile'), findsOneWidget);
    expect(phone.app.artist, ArtistKind.noAccount);
    await _end(tester);
  });

  group('the phone closed the page while the artist was at Stripe', () {
    Future<_Phone> away(WidgetTester tester) async {
      final phone = await _start(tester);
      phone.world.stripe.allow(_key);
      await _open(tester);
      await _tap(tester, 'Not now');
      await _tap(tester, 'Open Stripe');
      await _end(tester);
      return phone;
    }

    testWidgets('it opens "Now paste the key" by itself', (tester) async {
      var phone = await away(tester);
      expect(phone.device.local.readStripeTrip()!.bandId, _band);
      phone = await _start(tester, restarts: phone);
      expect(find.text('Now paste the key'), findsOneWidget);
      phone.copied = _key;
      await _tap(tester, 'Paste the key');
      expect(find.byType(QrReadyScreen), findsOneWidget);
      await _end(tester);
    });

    testWidgets('signed in: before the Home Screen step, also when the account '
        'names its profiles late', (tester) async {
      var phone = await _start(tester, signedIn: true);
      phone.world.stripe.allow(_key);
      await _open(tester);
      await _tap(tester, 'Open Stripe');
      await _end(tester);
      final late = (await tester.runAsync(phone.world.bandData))!;
      await tester.runAsync(() => phone.world.bandDoc().delete());
      await phone.device.local.saveHomeScreenStepDue(true);
      phone = await _start(tester, restarts: phone, signedIn: true);
      expect(find.byType(HomeScreenStep), findsNothing);
      await tester.runAsync(() => phone.world.bandDoc().set(late));
      await _wait(tester);
      expect(find.text('Now paste the key'), findsOneWidget);
      phone.copied = _key;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Later, go to Home');
      expect(find.byType(HomeScreenStep), findsOneWidget,
          reason: 'it only waited');
      await _end(tester);
    });

    testWidgets('not when the app has the key and is about to finish',
        (tester) async {
      final phone = await _start(tester, signedIn: true);
      phone.world.stripe.allow(_key);
      phone.world.liveTips.unreachable = 'stripeHookActivate';
      await _open(tester);
      await _tap(tester, 'Open Stripe');
      phone.copied = _key;
      await _tap(tester, 'Paste the key');
      expect(await phone.device.secure.readPendingKey(_band), _key);
      await _end(tester);
      final again = await _start(tester, restarts: phone, signedIn: true);
      expect(find.byType(CardsScreen), findsNothing);
      again.world.liveTips.unreachable = null;
      await _end(tester);
    });

    testWidgets('not after half an hour', (tester) async {
      final phone = await away(tester);
      await phone.device.local.saveStripeTrip(
          _band,
          DateTime.now()
              .subtract(const Duration(minutes: 31))
              .millisecondsSinceEpoch);
      await _start(tester, restarts: phone);
      expect(find.byType(CardsScreen), findsNothing);
      await _end(tester);
    });

    testWidgets('not when the artist said "Do this later"', (tester) async {
      final phone = await _start(tester);
      await _open(tester);
      await _tap(tester, 'Not now');
      await _tap(tester, 'Open Stripe');
      await _tap(tester, "I don't have the key");
      expect(find.text('No key? No problem'), findsOneWidget);
      await _tap(tester, 'Do this later');
      expect(find.byType(CardsScreen), findsNothing);
      expect(phone.device.local.readStripeTrip(), isNull);
      await _end(tester);
    });

    testWidgets('not without the new flow', (tester) async {
      final phone = await away(tester);
      await _start(tester, restarts: phone, release: NewFlow.off);
      expect(find.byType(CardsScreen), findsNothing);
      await _end(tester);
    });

    testWidgets('the key goes to the profile it was fetched for',
        (tester) async {
      var phone = await away(tester);
      final registry = phone.device.local.readAccountsRegistry()!;
      await phone.device.local.saveAccountsRegistry(AccountsRegistry(
        accounts: [
          ...registry.accounts,
          const BandAccount(id: 'acc_luna', name: 'Luna', createdAtMs: 2),
        ],
        activeId: 'acc_luna',
      ));
      phone = await _start(tester, restarts: phone);
      await _wait(tester);
      expect(find.text('Now paste the key'), findsOneWidget);
      expect(phone.app.accountId, _band);
      phone.copied = _key;
      await _tap(tester, 'Paste the key');
      expect(await phone.device.secure.readApiKey(_band), _key);
      expect(await phone.device.secure.readApiKey('acc_luna'), isNull);
      await _end(tester);
    });
  });

  for (final signedIn in [false, true]) {
    testWidgets(
        '"Back" while it connects${signedIn ? ', signed in' : ''}: '
        'nothing asks for the key again', (tester) async {
      final phone = await _start(tester, signedIn: signedIn);
      phone.world.stripe.allow(_key);
      final answer = Completer<void>();
      await _open(tester);
      if (!signedIn) await _tap(tester, 'Not now');
      await _tap(tester, 'Open Stripe');
      phone.world.stripe.slow = (_, _) => answer.future;
      phone.copied = _key;
      await _tap(tester, 'Paste the key');
      expect(find.text('Connecting to Stripe…'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await _wait(tester);
      expect(find.byType(CardsScreen), findsNothing);
      expect(phone.device.local.readStripeTrip(), isNull);
      answer.complete();
      await _wait(tester, 4);
      expect(phone.app.hasStripe, isTrue);
      expect(find.byType(CardsScreen), findsNothing);
      await _end(tester);
    });

    testWidgets(
        'the saved key ends the trip${signedIn ? ', signed in' : ''}, '
        'also when nothing after it happens', (tester) async {
      final phone = await _start(tester, signedIn: signedIn);
      phone.world.stripe.allow(_key);
      await _open(tester);
      if (!signedIn) await _tap(tester, 'Not now');
      await _tap(tester, 'Open Stripe');
      await _end(tester);
      expect(phone.device.local.readStripeTrip(), isNotNull);
      await tester.runAsync(() => signedIn
          ? phone.device.stripe.connect(_key, draft: StripeDevice.draft)
          : phone.device.stripe.connectHere(_key, draft: StripeDevice.draft));
      expect(phone.device.local.readStripeTrip(), isNull);
    });
  }

  testWidgets('the sign-in has a profile: the page asks, and never only spins',
      (tester) async {
    final w = StripeWorld();
    await tester.runAsync(() => w.addBand(id: 'acc_luna', name: 'Luna'));
    await _start(tester, world: w);
    await _open(tester);
    await _tap(tester, 'Sign in with Google');
    expect(find.byType(SavedProfilesScreen), findsOneWidget);
    // As after "no internet", which the artist closed.
    Navigator.of(tester.element(find.byType(SavedProfilesScreen))).pop();
    await _wait(tester);
    expect(find.byType(SavedProfilesScreen), findsOneWidget);
    expect(_says('You already have'), findsWidgets);
    await _end(tester);
  });

  testWidgets('another profile opens: the page goes, and takes no key along',
      (tester) async {
    final local = await seededStore(accountId: _band, bandName: 'Neon Foxes');
    await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: _band, name: 'Neon Foxes', createdAtMs: 0),
      BandAccount(id: 'acc_luna', name: 'Luna', createdAtMs: 1),
    ], activeId: _band));
    final phone = await _start(tester, local: local);
    await _open(tester, paste: true);
    expect(find.text('Now paste the key'), findsOneWidget);
    await tester.runAsync(() => phone.device.container
        .read(appStateProvider.notifier)
        .switchAccount('acc_luna'));
    await _wait(tester);
    expect(find.byType(CardsScreen), findsNothing);
    await _end(tester);
  });

  testWidgets('the phone does not let the app read: a field', (tester) async {
    final phone = await _start(tester);
    phone.world.stripe.allow(_key);
    await _open(tester, paste: true);
    phone.copied = null;
    await _tap(tester, 'Paste the key');
    expect(find.text('Paste the key here'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue);
    await tester.enterText(find.byType(TextField), _key);
    await tester.pump();
    await _tap(tester, 'Connect');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    await _end(tester);
  });

  group('a key that does not work is not kept:', () {
    Future<_Phone> paste(WidgetTester tester, String text,
        [void Function(FakeStripe)? stripe]) async {
      final phone = await _start(tester);
      stripe?.call(phone.world.stripe);
      await _open(tester, paste: true);
      phone.copied = text;
      await _tap(tester, 'Paste the key');
      expect(await phone.device.secure.readApiKey(_band), isNull);
      expect(phone.device.secure.values.toString(), isNot(contains(text)));
      expect(await _disk(phone), isNot(contains(text)));
      expect(phone.app.hasStripe, isFalse);
      return phone;
    }

    testWidgets('something else was copied', (tester) async {
      final phone = await paste(tester, 'my shopping list');
      expect(find.text('This is not the key from Stripe'), findsOneWidget);
      expect(_says('shopping'), findsNothing);
      expect(phone.world.stripe.sent, isEmpty);
      await _tap(tester, 'Open Stripe again');
      expect(phone.opened, hasLength(1));
      expect(find.text('Now paste the key'), findsOneWidget);
      await _end(tester);
    });

    testWidgets('Stripe does not know it', (tester) async {
      await paste(tester, _key);
      expect(find.text('This is not the key from Stripe'), findsOneWidget);
      await _end(tester);
    });

    for (final prefix in ['pk', 'sk']) {
      testWidgets('a ${prefix}_ key', (tester) async {
        final phone = await paste(tester, '${prefix}_live_fake00001234');
        expect(find.text('This is a different key from Stripe'),
            findsOneWidget);
        expect(phone.world.stripe.sent, isEmpty);
        await _end(tester);
      });
    }

    testWidgets('a right is missing', (tester) async {
      await paste(tester, _key,
          (stripe) => stripe.allow(_key, denied: {'charges'}));
      expect(find.text('With this key we cannot show your tips'),
          findsOneWidget);
      expect(find.text('Charges and Refunds'), findsNothing);
      await _tap(tester, 'What is missing?');
      expect(_says('Charges and Refunds'), findsOneWidget);
      await _end(tester);
    });
  });

  testWidgets('without internet it goes on by itself, and keeps nothing before',
      (tester) async {
    final phone = await _start(tester);
    phone.world.stripe
      ..allow(_key)
      ..offline = true;
    await _open(tester, paste: true);
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    expect(find.text('Waiting for the internet'), findsOneWidget);
    expect(phone.device.secure.values.toString(), isNot(contains(_key)));
    phone.world.stripe.offline = false;
    phone.online!();
    await _wait(tester);
    expect(find.byType(QrReadyScreen), findsOneWidget);
    await _end(tester);
  });

  testWidgets('without internet, "Do this later" ends it', (tester) async {
    final phone = await _start(tester);
    phone.world.stripe
      ..allow(_key)
      ..offline = true;
    await _open(tester, paste: true);
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    await _tap(tester, 'Do this later');
    phone.world.stripe.offline = false;
    await _wait(tester, 12);
    expect(await phone.device.secure.readApiKey(_band), isNull);
    expect(phone.app.hasStripe, isFalse);
    await _end(tester);
  });

  for (final signedIn in [false, true]) {
    testWidgets(
        'Stripe is down${signedIn ? ', signed in' : ''}: '
        'three tries, then "Try again" with the same key', (tester) async {
      final phone = await _start(tester, signedIn: signedIn);
      phone.world.stripe
        ..allow(_key)
        ..outage = true;
      await _open(tester, paste: true);
      phone.copied = _key;
      await tester.tap(find.text('Paste the key'));
      await _wait(tester, 1);
      expect(find.text('Connecting to Stripe…'), findsOneWidget,
          reason: 'the first failures are nobody\'s business');
      await _wait(tester, 6);
      expect(find.text('Stripe is not answering right now'), findsOneWidget);
      phone.world.stripe.outage = false;
      await _tap(tester, 'Try again');
      expect(find.byType(QrReadyScreen), findsOneWidget);
      await _end(tester);
    });
  }

  testWidgets('our server is down: it says so', (tester) async {
    final phone = await _start(tester, signedIn: true);
    phone.world.stripe.allow(_key);
    phone.world.liveTips.unreachable = 'stripeHookReserve';
    await _open(tester, paste: true);
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    await _wait(tester, 6);
    expect(find.text('Something went wrong on our side'), findsOneWidget);
    phone.world.liveTips.unreachable = null;
    await _tap(tester, 'Try again');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    await _end(tester);
  });

  group('without an account a new key', () {
    testWidgets('of the same Stripe account keeps the QR code',
        (tester) async {
      final (w, local, stored, link) = await _connected(tester);
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      expect(find.text('Cards work now'), findsOneWidget);
      expect(find.text('Your QR code stays the same.', findRichText: true),
          findsOneWidget);
      expect(_says('delete the old key'), findsOneWidget);
      expect(phone.app.tipJar!.paymentLinkId, link);
      expect(w.stripe.links.keys, [link]);
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(await phone.device.secure.readApiKey(_band), _next);
      await _tap(tester, 'Done');
      expect(find.byType(CardsScreen), findsNothing);
      await _end(tester);
    });

    testWidgets('switches the link on again after a disconnect was cut off',
        (tester) async {
      final (w, local, stored, link) = await _connected(tester);
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      w.stripe.links[link]!['active'] = false;
      await local.keepStripeLeftovers(KeptLeftovers(
        link,
        const StripeLeftovers(bandName: 'Neon Foxes', links: true),
        uid: null,
        unconfirmed: const UnconfirmedLeaving(StripeLeaving.disconnect,
            bandId: _band, tipLinkOff: true),
      ));
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(local.readStripeLeftovers(), isEmpty,
          reason: 'or the next start would disconnect it');
      await tester.runAsync(
          phone.device.container.read(stripeLeftoversProvider.notifier).show);
      await _wait(tester);
      expect(phone.app.tipJar!.paymentLinkId, link);
      await _end(tester);
    });

    testWidgets('of another account asks first, and the old link goes off',
        (tester) async {
      final (w, local, stored, link) = await _connected(tester);
      w.stripe.allow(_next, account: 'B');
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      expect(find.text('This key is from another Stripe account'),
          findsOneWidget);
      expect(await phone.device.secure.readApiKey(_band), _key);
      expect(w.stripe.links.keys, [link]);
      await _tap(tester, 'Use this Stripe account from now on');
      expect(_says('The QR code of your tip page stays the same.'), findsNothing,
          reason: 'there is no tip page');
      await _tap(tester, 'Change account');
      expect(_says('Please print the new one. The old one takes no more cards.'),
          findsOneWidget);
      expect(await phone.device.secure.readApiKey(_band), _next);
      expect(w.stripe.links[link]!['active'], isFalse);
      expect(phone.app.tipJar!.paymentLinkId, isNot(link));
      expect(local.readStripeLeftovers(), isEmpty);
      await _tap(tester, 'Show my new QR code');
      expect(find.byType(QrReadyScreen), findsOneWidget);
      await _end(tester);
    });

    testWidgets('of another account lists what the old key cannot switch off',
        (tester) async {
      final (w, local, stored, link) = await _connected(tester);
      w.stripe
        ..keys.remove(_key)
        ..allow(_next, account: 'B');
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Use this Stripe account from now on');
      await _tap(tester, 'Change account');
      expect(phone.app.tipJar!.paymentLinkId, isNot(link));
      expect(local.readStripeLeftovers().single.id, link);
      expect(
          _says('Please print the new one. The old one may still take cards '
              'for your old Stripe account.'),
          findsOneWidget);
      await _end(tester);
    });

    testWidgets('of another account notes the old link before our server '
        'answers', (tester) async {
      final (w, local, stored, link) = await _connected(tester, page: true);
      w.stripe.allow(_next, account: 'B');
      final noted = <String>[];
      final phone = await _start(tester,
          world: w,
          local: local,
          stored: stored,
          onTipPage: () => noted
              .addAll(local.readStripeLeftovers().map((kept) => kept.id)));
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Use this Stripe account from now on');
      await _tap(tester, 'Change account');
      expect(phone.app.tipJar!.paymentLinkId, isNot(link));
      expect(noted, contains(link));
      expect(local.readStripeLeftovers(), isEmpty);
      await _end(tester);
    });

    testWidgets('from Settings: the new QR code leads Home', (tester) async {
      final (w, local, stored, _) = await _connected(tester);
      w.stripe.allow(_next, account: 'B');
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      await _tap(tester, 'Settings');
      expect(find.byType(SettingsScreen), findsOneWidget);
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Use this Stripe account from now on');
      await _tap(tester, 'Change account');
      await _tap(tester, 'Show my new QR code');
      await _tap(tester, 'Later, go to Home');
      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      await _end(tester);
    });

    testWidgets('next to Revolut keeps the QR code of the tip page',
        (tester) async {
      final (w, local, stored, _) = await _connected(tester, page: true);
      w.stripe.allow(_next, account: 'B');
      final phone =
          await _start(tester, world: w, local: local, stored: stored);
      final code = phone.app.activeQrUrl;
      expect(code, contains('tip.live.tips'));
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Use this Stripe account from now on');
      expect(_says('The QR code of your tip page stays the same.'),
          findsOneWidget);
      await _tap(tester, 'Change account');
      expect(phone.app.activeQrUrl, code);
      expect(find.text('Your QR code stays the same.', findRichText: true),
          findsOneWidget);
      await _end(tester);
    });

    testWidgets('of another account, and the tip page cannot be reached: the '
        'old link stays on, and the page says what to do', (tester) async {
      final (w, local, stored, link) = await _connected(tester, page: true);
      w.stripe.allow(_next, account: 'B');
      var online = false;
      final phone = await _start(tester,
          world: w,
          local: local,
          stored: stored,
          onTipPage: () {
            if (!online) throw http.ClientException('offline');
          });
      await _open(tester, paste: true);
      phone.copied = _next;
      await _tap(tester, 'Paste the key');
      await _tap(tester, 'Use this Stripe account from now on');
      await _tap(tester, 'Change account');
      expect(find.text('Cards work now'), findsOneWidget);
      expect(_says('Your tip page still uses your old Stripe account.'),
          findsOneWidget);
      expect(
          _says('Until then, card tips go to your old Stripe account and do not '
              'show in live.tips.'),
          findsOneWidget);
      expect(phone.app.tipJar!.paymentLinkId, isNot(link));
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(find.text('Clean up in Stripe'), findsNothing);

      // The artist comes back to the app, now with internet.
      await _tap(tester, 'Done');
      online = true;
      await tester.runAsync(
          phone.device.container.read(stripeLeftoversProvider.notifier).show);
      await _wait(tester);
      expect(find.text('Clean up in Stripe'), findsWidgets);
      await _end(tester);
    });
  });

  testWidgets('the current terms are accepted with one more tap',
      (tester) async {
    final phone = await _start(tester, signedIn: true, terms: '2020-01-01');
    phone.world.stripe.allow(_key);
    await _open(tester, paste: true);
    expect(_says('By continuing you accept'), findsOneWidget);
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    await _end(tester);
  });

  testWidgets('"Try again" accepts no terms: that page does not show the line',
      (tester) async {
    final phone = await _start(tester, signedIn: true);
    phone.world.stripe
      ..allow(_key)
      ..outage = true;
    await _open(tester, paste: true);
    phone.copied = _key;
    await _tap(tester, 'Paste the key');
    await _wait(tester, 6);
    final account = phone.world.db.doc('users/${StripeWorld.uid}');
    await tester.runAsync(() => account.update({
          'termsAcceptance': {'version': '2020-01-01'},
        }));
    phone.device.container.invalidate(termsAcceptedProvider);
    await _wait(tester);
    phone.world.stripe.outage = false;
    await _tap(tester, 'Try again');
    expect(find.text('One more tap'), findsOneWidget);
    expect(_says('By continuing you accept'), findsOneWidget);
    expect(
        ((await tester.runAsync(account.get))!.data()!['termsAcceptance']
            as Map)['version'],
        '2020-01-01');
    await _tap(tester, 'Connect');
    expect(find.byType(QrReadyScreen), findsOneWidget);
    await _end(tester);
  });

  testWidgets("Stripe's own buttons look like buttons", (tester) async {
    await _start(tester, signedIn: true);
    await _open(tester);
    expect(find.text('Create key'), findsOneWidget);
    expect(find.text('Copy and close'), findsOneWidget);
    expect(_says('['), findsNothing);
    await _end(tester);
  });

  testWidgets('no new key while Stripe is being disconnected', (tester) async {
    final (w, local, stored, _) = await _connected(tester);
    await _start(tester, world: w, local: local, stored: stored);
    unawaited(Navigator.of(tester.element(find.byType(Scaffold).first)).push(
        MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen())));
    await _wait(tester);
    final answer = Completer<void>();
    w.stripe.onRequest = (_) => answer.future;
    await _tap(tester, 'Disconnect Stripe');
    await _tap(tester, 'Disconnect');
    expect(find.byType(StripeKeyScreen), findsOneWidget);
    await tester.tap(find.text('Create a new key'));
    await _wait(tester);
    expect(find.byType(CardsScreen), findsNothing);
    answer.complete();
    await _wait(tester);
    await _end(tester);
  });

  testWidgets('no Stripe account yet', (tester) async {
    final phone = await _start(tester);
    await _open(tester);
    await _tap(tester, 'Not now');
    await _tap(tester, 'I have no Stripe account yet');
    expect(find.text('First, create your Stripe account'), findsOneWidget);
    expect(_says('Revolut'), findsOneWidget);
    await _tap(tester, 'Create account');
    expect(phone.opened, [kStripeSignUpUrl]);
    expect(phone.device.local.readStripeTrip(), isNull,
        reason: 'there is no key to paste after that');
    await _tap(tester, 'I have an account now');
    expect(find.text('Get a key from Stripe'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('the way back is said for the place the app runs in',
      (tester) async {
    for (final (back, text) in [
      (StripeReturn.homeScreen, 'from your Home Screen'),
      (StripeReturn.overlay, 'at the top. You are back here.'),
    ]) {
      await _start(tester, back: back, signedIn: true);
      await _open(tester);
      expect(_says(text), findsOneWidget);
      await _end(tester);
    }
  });

  testWidgets('Settings has one button for a new key', (tester) async {
    final (w, local, stored, _) = await _connected(tester);
    await _start(tester, world: w, local: local, stored: stored);
    unawaited(Navigator.of(tester.element(find.byType(Scaffold).first)).push(
        MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen())));
    await _wait(tester);
    expect(find.byType(TextField), findsNothing);
    await _tap(tester, 'Create a new key');
    expect(find.byType(CardsScreen), findsOneWidget);
    await _end(tester);
  });

  testWidgets('without the new flow everything is as today', (tester) async {
    final (w, local, stored, _) = await _connected(tester);
    await _start(tester,
        world: w, local: local, stored: stored, release: NewFlow.off);
    final home = tester.element(find.byType(Scaffold).first);
    unawaited(openStripeSteps(home));
    await _wait(tester);
    expect(find.byType(StripeStepsScreen), findsOneWidget);
    expect(find.byType(CardsScreen), findsNothing);
    unawaited(Navigator.of(home).push(
        MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen())));
    await _wait(tester);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Create a new key'), findsNothing);
    await _end(tester);
  });

  for (final (name, size, scale) in [
    ('a small phone', const Size(320, 568), 1.0),
    ('a phone', const Size(390, 844), 1.0),
    ('a phone with large text', const Size(390, 844), 1.6),
    ('a phone sideways', const Size(844, 390), 1.0),
    ('a tablet', const Size(820, 1180), 1.0),
    ('a tablet sideways', const Size(1180, 820), 1.0),
  ]) {
    testWidgets('every page fits $name', (tester) async {
      final onError = FlutterError.onError;
      final errors = <String>[];
      FlutterError.onError = (details) {
        final text = details.toString();
        if (!text.contains('home_screen.dart')) errors.add(text);
      };
      try {
        final phone = await _start(tester, size: size, textScale: scale);
        await _open(tester);
        await _tap(tester, 'Not now');
        await _tap(tester, 'I have no Stripe account yet');
        await _tap(tester, 'I have an account now');
        await _tap(tester, 'Open Stripe');
        await _tap(tester, "I don't have the key");
        await _tap(tester, 'Open Stripe again');
        await _tap(tester, 'Paste the key');
        await tester.enterText(find.byType(TextField), 'something else');
        await tester.pump();
        await _tap(tester, 'Connect');
        phone.copied = _key;
        phone.world.stripe
          ..allow(_key)
          ..offline = true;
        await _tap(tester, 'Paste the key');
        expect(find.text('Waiting for the internet'), findsOneWidget);
        phone.world.stripe
          ..offline = false
          ..outage = true;
        phone.online!();
        await _wait(tester, 7);
        expect(find.text('Stripe is not answering right now'), findsOneWidget);
        await _end(tester);
      } finally {
        FlutterError.onError = onError;
      }
      expect(errors, isEmpty);
    });
  }
}
