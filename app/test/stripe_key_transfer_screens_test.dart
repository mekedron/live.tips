import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/stripe/key_transfer.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_added_notice.dart';
import 'package:live_tips/features/stripe/stripe_get_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_sheet.dart';
import 'package:live_tips/features/stripe/stripe_send_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_transfer_widgets.dart';
import 'package:live_tips/features/venue/venue_code_entry.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/code_scanner.dart';
import 'package:live_tips/widgets/profile_switcher.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'helpers.dart';
import 'stripe_world.dart';

const _uid = StripeWorld.uid;
const _band = StripeWorld.band;

/// Both devices of a move, side by side in one window, over one account.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  late _FakeCamera lens;
  setUp(() => MobileScannerPlatform.instance = lens = _FakeCamera());

  /// Not pumpAndSettle: a spinner never settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Finder on(StripeDevice device, Finder what) => find.descendant(
      of: find.byKey(ValueKey(device)), matching: what);
  Finder text(StripeDevice device, String text) =>
      on(device, find.textContaining(text));

  Future<void> tap(WidgetTester tester, StripeDevice device, String label) async {
    final target = text(device, label).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  /// The [pages] of the devices, each opened over a first screen.
  Future<void> show(
      WidgetTester tester, Map<StripeDevice, Widget Function()> pages) async {
    tester.view.physicalSize = Size(500.0 * pages.length, 2000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [
        for (final MapEntry(key: device, value: page) in pages.entries)
          Expanded(
            key: ValueKey(device),
            child: UncontrolledProviderScope(
              container: device.container,
              child: MaterialApp(
                localizationsDelegates: kTestL10nDelegates,
                theme: buildLightTheme(),
                home: Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(RootBoundRoute<void>(builder: (_) => page())),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    ));
    await settle(tester);
    for (final device in pages.keys) {
      await tap(tester, device, 'open');
    }
  }

  /// What a camera held at the other device's screen reads.
  String shown(WidgetTester tester, StripeDevice device) => tester
      .widget<TransferCodeCard>(on(device, find.byType(TransferCodeCard)))
      .code
      .text;

  Future<void> scan(
      WidgetTester tester, StripeDevice device, String code) async {
    tester
        .widget<CodeScanner>(on(device, find.byType(CodeScanner)))
        .onCode(code);
    await settle(tester);
  }

  Override camera({bool works = true}) =>
      scannerAvailableProvider.overrideWithValue(works);

  Future<(StripeWorld, StripeDevice, StripeDevice)> two(
    WidgetTester tester, {
    DeviceKind tabletKind = DeviceKind.performer,
    bool phoneCamera = true,
    bool tabletCamera = true,
    String phonePlatform = 'ios',
  }) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone, tablet;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(
          platform: phonePlatform, also: [camera(works: phoneCamera)]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await pumpEventQueue();
      tablet = await w.device(
          id: 'tablet', kind: tabletKind, also: [camera(works: tabletCamera)]);
      if (tabletKind == DeviceKind.venue) {
        await tablet.local.saveDeviceKind(DeviceKind.venue);
        tablet = await w.device(
            id: 'tablet',
            kind: tabletKind,
            restarts: tablet,
            also: [
              camera(works: tabletCamera),
              venueModeActiveProvider.overrideWithValue(true),
            ]);
      }
    });
    return (w, phone, tablet);
  }

  Future<List<Map<String, dynamic>>> transfers(
      WidgetTester tester, StripeWorld w) async {
    final snap = await tester
        .runAsync(() => w.db.collection('users/$_uid/keyTransfers').get());
    return [for (final doc in snap!.docs) doc.data()];
  }

  group('from phone to tablet', () {
    testWidgets('the tablet shows the code, from Settings to Settings',
        (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeKeyScreen(),
        tablet: () => const StripeKeyScreen(),
      });
      expect(text(phone, 'Get the Stripe key'), findsNothing);
      expect(text(tablet, 'Send the key to another device'), findsNothing);
      await tap(tester, tablet, 'Get the Stripe key');
      expect(
          text(tablet, 'On phone, open Settings, then Stripe, then "Send the '
              'key to another device". Scan this code there.'),
          findsOneWidget);
      final code = shown(tester, tablet);

      await tap(tester, phone, 'Send the key to another device');
      await scan(tester, phone, code);
      expect(text(phone, 'Send the Stripe key for Neon Foxes to tablet?'),
          findsOneWidget);
      // Nothing has left the phone before the yes.
      expect((await transfers(tester, w)).single, isNot(contains('sealed')));

      await tap(tester, phone, 'Send the key');
      expect(text(tablet, 'Your Stripe key is on this device'), findsOneWidget);
      expect(text(phone, 'Key sent'), findsOneWidget);
      expect(await tablet.key, key);
      expect(await transfers(tester, w), isEmpty);
      expect(w.everythingOnTheServer, isNot(contains(key)));

      await tap(tester, tablet, 'Done');
      expect(text(tablet, 'On this device'), findsOneWidget);
      expect(text(tablet, 'Send the key to another device'), findsOneWidget);
    });

    testWidgets('the phone shows the code and still asks', (tester) async {
      final (w, phone, tablet) = await two(tester, phoneCamera: false);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      // No camera, so no question about it.
      expect(on(phone, find.byType(CodeScanner)), findsNothing);
      await tap(tester, tablet, 'Scan with this device instead');
      expect(await transfers(tester, w), isEmpty);
      await scan(tester, tablet, shown(tester, phone));
      // The device that needs the key wrote the request here too.
      expect((await transfers(tester, w)).single['deviceId'], 'tablet');
      expect(text(tablet, 'Confirm on the other device'), findsOneWidget);
      expect(text(phone, 'to tablet?'), findsOneWidget);
      expect(await tablet.key, isNull);

      await tap(tester, phone, 'Send the key');
      expect(text(phone, 'Key sent'), findsOneWidget);
      expect(await tablet.key, key);
      expect(await transfers(tester, w), isEmpty);
    });

    testWidgets('a browser cannot scan, so the tablet starts with its camera',
        (tester) async {
      final (w, phone, tablet) =
          await two(tester, phonePlatform: 'web', phoneCamera: false);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeKeyScreen(),
      });
      await tap(tester, tablet, 'Get the Stripe key');
      expect(on(tablet, find.byType(TransferCodeCard)), findsNothing);
      await scan(tester, tablet, shown(tester, phone));
      await tap(tester, phone, 'Send the key');
      expect(await tablet.key, key);
      expect(await transfers(tester, w), isEmpty);
    });

    testWidgets('a browser is not named when a phone has the key too',
        (tester) async {
      final (w, phone, tablet) =
          await two(tester, phonePlatform: 'web', phoneCamera: false);
      await tester.runAsync(() async {
        final entry = w.db.doc('users/$_uid/devices/phone');
        await w.db
            .doc('users/$_uid/devices/zz')
            .set({
          ...(await entry.get()).data()!,
          'name': 'pocket',
          'platform': 'android',
        });
        await pumpEventQueue();
      });
      await show(tester, {tablet: () => const StripeGetKeyScreen()});
      expect(text(tablet, 'On pocket, open Settings'), findsOneWidget);
      expect(on(tablet, find.byType(TransferCodeCard)), findsOneWidget);
    });

    testWidgets('"Don\'t send" sends nothing', (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      await tap(tester, phone, "Don't send");
      expect(on(phone, find.byType(StripeSendKeyScreen)), findsNothing);
      expect((await transfers(tester, w)).single, isNot(contains('sealed')));
      expect(await tablet.key, isNull);
    });

    testWidgets('a key that does not fit is not saved, and the request goes',
        (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      w.stripe.allow(key, account: 'B');
      await tap(tester, phone, 'Send the key');
      expect(text(tablet, 'This key does not fit Neon Foxes. It was not saved.'),
          findsOneWidget);
      expect(tablet.secure.values, isEmpty);
      expect(await transfers(tester, w), isEmpty);
      // The phone does not claim what is not true.
      expect(text(phone, 'Key sent'), findsNothing);
      expect(text(phone, 'Waiting for tablet to save the key'), findsOneWidget);
    });

    testWidgets('a check without a network can be repeated without a new code',
        (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      w.stripe.offline = true;
      await tap(tester, phone, 'Send the key');
      expect(text(tablet, 'No connection to Stripe'), findsOneWidget);
      expect(tablet.secure.values, isEmpty);
      expect(await transfers(tester, w), isEmpty);
      w.stripe.offline = false;
      await tap(tester, tablet, 'Try again');
      expect(await tablet.key, key);
      expect(text(phone, 'Key sent'), findsOneWidget);
    });

    testWidgets('no confirmation for five minutes, and one that comes late',
        (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      w.stripe.offline = true;
      await tap(tester, phone, 'Send the key');
      await tester.pump(const Duration(minutes: 5));
      expect(text(phone, 'tablet did not confirm that it has the key'),
          findsOneWidget);
      expect(text(phone, 'Try again'), findsOneWidget);
      w.stripe.offline = false;
      await tap(tester, tablet, 'Try again');
      expect(text(phone, 'Key sent'), findsOneWidget);
      expect(text(phone, 'did not confirm'), findsNothing);
    });
  });

  group('the code', () {
    testWidgets('expires on both devices, and a new one takes its place',
        (tester) async {
      final (w, phone, tablet) = await two(tester, phoneCamera: false);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      final (old, sent) = (shown(tester, tablet), shown(tester, phone));
      await tester.pump(const Duration(minutes: 5));
      await settle(tester);
      for (final device in [phone, tablet]) {
        expect(text(device, 'This code expired.'), findsOneWidget);
      }
      expect(await transfers(tester, w), isEmpty);
      await tap(tester, tablet, 'New code');
      await tap(tester, phone, 'Try again');
      expect(shown(tester, tablet), isNot(old));
      expect(shown(tester, phone), isNot(sent));
    });

    testWidgets('takes its request along when the artist leaves',
        (tester) async {
      final (w, _, tablet) = await two(tester);
      await show(tester, {tablet: () => const StripeGetKeyScreen()});
      expect(await transfers(tester, w), hasLength(1));
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(await transfers(tester, w), isEmpty);
    });

    testWidgets('of another kind is refused with what to do', (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      const add = 'https://tip.live.tips/link#c=AbCd1234_-ZzYyXxWwVvQq';
      await scan(tester, phone, add);
      expect(text(phone, 'This is not a code for a Stripe key.'),
          findsOneWidget);
      await tap(tester, tablet, 'Scan with this device instead');
      await scan(tester, tablet, add);
      expect(text(tablet, 'This is not a code for a Stripe key.'),
          findsOneWidget);
      expect(await transfers(tester, w), isEmpty);
    });

    testWidgets('of another account is refused', (tester) async {
      final (_, phone, _) = await two(tester);
      await show(tester, {phone: () => const StripeSendKeyScreen()});
      await scan(tester, phone, KeyTransferCode.fresh().text);
      expect(text(phone, 'both devices use the same account'), findsOneWidget);
    });

    testWidgets('for a band whose key is not here says which', (tester) async {
      final (w, phone, tablet) = await two(tester);
      await tester.runAsync(() => phone.secure.deleteDeviceKey(_band));
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      expect(text(phone, 'This device has no key for Neon Foxes.'),
          findsOneWidget);
      expect((await transfers(tester, w)).single, isNot(contains('sealed')));
    });

    testWidgets('can be shown when the camera does not open', (tester) async {
      final (_, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await tap(tester, tablet, 'Scan with this device instead');
      for (final device in [phone, tablet]) {
        tester
            .widget<CodeScanner>(on(device, find.byType(CodeScanner)))
            .onUnavailable();
        await settle(tester);
        expect(text(device, "The camera isn't available."), findsOneWidget);
        await tap(tester, device, 'Show a code');
        expect(on(device, find.byType(TransferCodeCard)), findsOneWidget);
      }
    });
  });

  group('a venue tablet', () {
    testWidgets('gets nothing from the phone', (tester) async {
      final (w, phone, tablet) =
          await two(tester, tabletKind: DeviceKind.venue);
      final code = KeyTransferCode.fresh();
      await tester.runAsync(() => tablet.container
          .read(keyTransfersProvider)!
          .request(code, bandId: _band));
      await show(tester, {phone: () => const StripeSendKeyScreen()});
      await scan(tester, phone, code.text);
      expect(
          text(phone,
              'tablet is a venue device. A venue device never gets a Stripe key.'),
          findsOneWidget);
      expect((await transfers(tester, w)).single, isNot(contains('sealed')));
    });

    testWidgets('that became one after the question gets nothing either',
        (tester) async {
      final (w, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => const StripeGetKeyScreen(),
      });
      await scan(tester, phone, shown(tester, tablet));
      await tester.runAsync(() => w.db
          .doc('users/$_uid/devices/tablet')
          .update({'kind': 'venue'}));
      await tap(tester, phone, 'Send the key');
      expect(text(phone, 'is a venue device'), findsOneWidget);
      expect((await transfers(tester, w)).single, isNot(contains('sealed')));
    });

    testWidgets('offers no way to a key', (tester) async {
      final (_, _, tablet) = await two(tester, tabletKind: DeviceKind.venue);
      await show(tester, {tablet: () => const StripeKeyScreen()});
      expect(text(tablet, 'Get the Stripe key'), findsNothing);
      expect(text(tablet, 'Paste a key'), findsNothing);
      expect(text(tablet, 'Verify'), findsNothing);
      await show(tester, {tablet: () => const _Opens(showStripeKeySheet)});
      await tap(tester, tablet, 'go');
      expect(text(tablet, 'Ask the artist'), findsOneWidget);
      expect(text(tablet, 'Get the key'), findsNothing);
      await tap(tester, tablet, 'OK');
      // The doors themselves are shut too.
      for (final open in [openGetStripeKey, openSendStripeKey]) {
        await show(tester, {tablet: () => _Opens(open)});
        await tap(tester, tablet, 'go');
        expect(text(tablet, 'Ask the artist'), findsOneWidget);
        await tap(tester, tablet, 'OK');
      }
    });
  });

  group('the scanners for adding a device', () {
    for (final (name, page, error, submit) in [
      (
        'on a phone',
        const ScanDeviceScreen() as Widget,
        "That isn't a live.tips add-device code.",
        'Continue'
      ),
      (
        'on a venue tablet',
        Scaffold(
            body: SingleChildScrollView(
                child: VenueCodeEntry(onToken: (_) async => null))),
        "code",
        'Continue'
      ),
    ]) {
      testWidgets('$name send a Stripe key code nowhere', (tester) async {
        final service = _NoCalls();
        final w = StripeWorld();
        late StripeDevice device;
        await tester.runAsync(() async {
          await w.addBand();
          device = await w.device(also: [
            linkCodeServiceProvider.overrideWithValue(service),
          ]);
        });
        await show(tester, {device: () => page});
        lens.see(KeyTransferCode.fresh().text);
        await settle(tester);
        expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
        expect(text(device, error), findsWidgets);
        await tester.tap(find.byIcon(Icons.refresh_rounded));
        await settle(tester);
        if (find.byType(TextField).evaluate().isEmpty) {
          await tester.tap(find.byType(TextButton).last);
          await settle(tester);
        }
        await tester.enterText(
            find.byType(TextField), KeyTransferCode.fresh().text);
        await tap(tester, device, submit);
        expect(text(device, error), findsWidgets);
        expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
        expect(service.calls, 0);
      });
    }
  });

  group('the sheet', () {
    testWidgets('offers the way to the key, and the old one below',
        (tester) async {
      final (_, _, tablet) = await two(tester);
      await show(tester, {tablet: () => const _Opens(showStripeKeySheet)});
      await tap(tester, tablet, 'go');
      expect(text(tablet, 'Paste a key'), findsOneWidget);
      await tap(tester, tablet, 'Get the key from another device');
      expect(on(tablet, find.byType(StripeGetKeyScreen)), findsOneWidget);
    });

    testWidgets('does not when no other device has it', (tester) async {
      final (w, _, tablet) = await two(tester);
      await tester.runAsync(
          () => w.db.doc('users/$_uid/devices/phone').update({'revoked': true}));
      await show(tester, {tablet: () => const _Opens(showStripeKeySheet)});
      await tap(tester, tablet, 'go');
      expect(text(tablet, 'Get the key'), findsNothing);
      expect(text(tablet, 'Paste a key'), findsOneWidget);
    });

    testWidgets('with a key Stripe turned down: only from a device with '
        'another one', (tester) async {
      final (w, phone, _) = await two(tester);
      final tablet = w.db.doc('users/$_uid/devices/tablet');
      phone.container.read(appStateProvider.notifier).stripeKeyRefused();
      for (final (tail, offered) in [('abcd', false), ('wxyz', true)]) {
        await tester.runAsync(() =>
            tablet.update(DeviceRegistry.stripeKeyFields({_band: tail})));
        await show(tester, {phone: () => const _Opens(showStripeKeySheet)});
        await tap(tester, phone, 'go');
        expect(text(phone, 'Stripe no longer accepts this key'),
            findsOneWidget);
        expect(text(phone, 'Get the key from another device'),
            offered ? findsOneWidget : findsNothing);
        expect(text(phone, 'Paste another key'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('before the only key goes', () {
    for (final (name, page, question) in [
      ('"Sign out"', () => const _Opens(confirmSignOut), 'Sign out?'),
      ('a change of what the device is', () => const SettingsRouteScreen(), 'Wipe this device?'),
    ]) {
      testWidgets('$name: it can be sent first, and the question comes back '
          'without the warning', (tester) async {
        final (_, phone, tablet) = await two(tester);
        await show(tester, {
          phone: page,
          tablet: () => const StripeGetKeyScreen(),
        });
        await _ask(tester, on(phone, find.byType(Scaffold)), settle);
        expect(text(phone, question), findsWidgets);
        expect(text(phone, 'The only device with your Stripe key'),
            findsOneWidget);
        await tap(tester, phone, 'Send the key to another device');
        expect(text(phone, question).hitTestable(), findsNothing);
        lens.see(shown(tester, tablet));
        await settle(tester);
        await tap(tester, phone, 'Send the key');
        await tap(tester, phone, 'Done');
        expect(on(phone, find.byType(AlertDialog)), findsOneWidget);
        expect(text(phone, 'The only device with your Stripe key'),
            findsNothing);
        expect(await phone.key, key);
      });
    }

    testWidgets('unsent it warns again', (tester) async {
      final (_, phone, _) = await two(tester);
      await show(tester, {phone: () => const _Opens(confirmSignOut)});
      await tap(tester, phone, 'go');
      await tap(tester, phone, 'Send the key to another device');
      await tester.tap(on(phone, find.byType(BackButton)));
      await settle(tester);
      expect(text(phone, 'The only device with your Stripe key'),
          findsOneWidget);
      await tap(tester, phone, 'Cancel');
      expect(await phone.key, key);
    });
  });

  testWidgets('"Disconnect Stripe" without the key offers to get it first',
      (tester) async {
    final (w, _, tablet) = await two(tester);
    await show(tester, {tablet: () => const StripeKeyScreen()});
    await tap(tester, tablet, 'Disconnect Stripe');
    expect(
        find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Create a new key')),
        findsNothing);
    await tap(tester, tablet, 'Get the key first');
    expect(on(tablet, find.byType(StripeGetKeyScreen)), findsOneWidget);
    expect((await tester.runAsync(w.bandData))!['stripeConnection'], isNotNull);
  });

  testWidgets('"Disconnect Stripe" offers a new key when nobody has the old',
      (tester) async {
    final (w, _, tablet) = await two(tester);
    await tester.runAsync(() => w.db.doc('users/$_uid/devices/phone').delete());
    await show(tester, {tablet: () => const StripeKeyScreen()});
    await tap(tester, tablet, 'Disconnect Stripe');
    expect(text(tablet, 'Get the key first'), findsNothing);
    expect(
        on(tablet,
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.text('Create a new key'))),
        findsOneWidget);
  });

  group('a device just added', () {
    const home = Scaffold(body: StripeAddedNotice(active: true));

    testWidgets('is offered the key once', (tester) async {
      final (_, phone, tablet) = await two(tester);
      await show(tester, {
        phone: () => const StripeSendKeyScreen(),
        tablet: () => home,
      });
      expect(text(tablet, 'Signed in'), findsNothing);
      tablet.container.read(deviceJustAddedProvider.notifier).set();
      await settle(tester);
      expect(text(tablet, 'it also needs your Stripe key'), findsOneWidget);
      await tap(tester, tablet, 'Get the Stripe key');
      await scan(tester, phone, shown(tester, tablet));
      await tap(tester, phone, 'Send the key');
      await tap(tester, tablet, 'Done');
      expect(text(tablet, 'Signed in'), findsNothing);
      expect(on(tablet, find.byType(StripeAddedNotice)), findsOneWidget);
      expect(tablet.app.canChangeStripe, isTrue);
    });

    testWidgets('is left alone when there is nothing to offer', (tester) async {
      final (w, _, tablet) = await two(tester);
      await tester.runAsync(() => w.db
          .doc('users/$_uid/devices/phone')
          .update({'stripeKeyBands': FieldValue.delete()}));
      await show(tester, {tablet: () => home});
      tablet.container.read(deviceJustAddedProvider.notifier).set();
      await settle(tester);
      expect(text(tablet, 'Signed in'), findsNothing);
    });

    testWidgets('is left alone when it is a venue tablet', (tester) async {
      final (_, _, tablet) = await two(tester, tabletKind: DeviceKind.venue);
      await show(tester, {tablet: () => home});
      tablet.container.read(deviceJustAddedProvider.notifier).set();
      await settle(tester);
      expect(text(tablet, 'Signed in'), findsNothing);
    });
  });

  testWidgets('a guest has nobody to send it to', (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(guest: true);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    await show(tester, {phone: () => const StripeKeyScreen()});
    expect(text(phone, 'On this device'), findsOneWidget);
    expect(text(phone, 'Send the key to another device'), findsNothing);
  });
}

/// Reaches the question on whichever page is open.
Future<void> _ask(WidgetTester tester, Finder page,
    Future<void> Function(WidgetTester) settle) async {
  for (final label in ['go', 'Change what this device is — this wipes it']) {
    final button = find.descendant(of: page, matching: find.text(label));
    if (button.evaluate().isEmpty) continue;
    await tester.ensureVisible(button.first);
    await tester.pump();
    await tester.tap(button.first);
    await settle(tester);
    return;
  }
  fail('no way to the question');
}

class _Opens extends ConsumerWidget {
  const _Opens(this.what);

  final Future<Object?> Function(BuildContext, WidgetRef) what;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: TextButton(
          onPressed: () => what(context, ref),
          child: const Text('go'),
        ),
      );
}

/// A camera that opens and sees what a test holds in front of it.
class _FakeCamera extends MobileScannerPlatform {
  final _seen = StreamController<BarcodeCapture?>.broadcast();

  void see(String text) =>
      _seen.add(BarcodeCapture(barcodes: [Barcode(rawValue: text)]));

  @override
  Stream<BarcodeCapture?> get barcodesStream => _seen.stream;
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions _) async =>
      const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.unavailable,
        size: Size(100, 100),
      );
  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

class _NoCalls extends LinkCodeService {
  int calls = 0;

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    calls++;
    throw const LinkCodeError(LinkCodeErrorKind.notFound, 'no');
  }
}
