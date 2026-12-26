import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:live_tips/core/stripe_onboarding.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_connected_view.dart';
import 'package:live_tips/features/stripe/stripe_key_sheet.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/stripe/stripe_widgets.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Leaving with and without the key, and what the screens say about it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  final other = fakeKey('wxyz');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pumpAndSettle();
    }
  }

  /// The app with its first screen, whose button opens [page] the way Settings
  /// opens its pages.
  Future<void> start(WidgetTester tester, StripeDevice device,
      {Widget page = const SizedBox(), Size size = const Size(800, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    // The test font is twice as wide as the app's.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: StripeLeftoversHost(
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context)
                    .push(RootBoundRoute<void>(builder: (_) => page)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, StripeDevice device, Widget page,
      {Size size = const Size(800, 2400)}) async {
    await start(tester, device, page: page, size: size);
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  /// The app is killed and starts again.
  Future<StripeDevice> restart(
      WidgetTester tester, StripeWorld w, StripeDevice device) async {
    await tester.pumpWidget(const SizedBox());
    late StripeDevice again;
    await tester.runAsync(() async => again = await w.device(restarts: device));
    await start(tester, again);
    return again;
  }

  final cleanUp = find.text('Clean up in Stripe');

  /// A band that has moved, and [withKey] a device that has its key.
  Future<(StripeWorld, StripeDevice)> moved(WidgetTester tester,
      {required bool withKey, _Account? account}) async {
    final w = StripeWorld()..stripe.allow(key);
    late StripeDevice device;
    await tester.runAsync(() async {
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await pumpEventQueue();
      account?.stranded = [phone.app.stripeConnection!.endpointId!];
      device = await w.device(
          id: withKey ? 'phone' : 'tablet',
          restarts: withKey ? phone : null,
          also: [
            if (account != null)
              accountServiceProvider.overrideWithValue(account),
          ]);
    });
    return (w, device);
  }

  Future<void> deleteAccount(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await settle(tester);
  }

  Future<void> deleteProfile(WidgetTester tester) async {
    await tester.tap(find.text('Delete this profile'));
    await settle(tester);
    await tester.enterText(
        find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
  }

  group('deleting the account', () {
    testWidgets('without the key: what stays is said, and it stays said when '
        'the account changes', (tester) async {
      final (w, tablet) =
          await moved(tester, withKey: false, account: _Account());
      final id = tablet.app.stripeConnection!.connectionId;
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);

      expect(find.byType(SecurityScreen), findsNothing);
      expect(find.text('Clean up in Stripe'), findsOneWidget);
      expect(find.text('https://tip.live.tips/stripe/webhook/$id'),
          findsOneWidget);

      // Whatever closes everything above the first screen once more.
      tester.state<NavigatorState>(find.byType(Navigator))
          .popUntil((route) => route.isFirst);
      await settle(tester);
      expect(find.text('Clean up in Stripe'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.text('Clean up in Stripe'), findsNothing);
      expect(w.stripe.endpoints, hasLength(1));
    });

    testWidgets('with the key: nothing is left, and nobody says otherwise',
        (tester) async {
      final (w, phone) = await moved(tester, withKey: true, account: _Account());
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      expect(w.stripe.endpoints, isEmpty);
      expect(find.text('Your account and everything in it are gone.'),
          findsOneWidget);
      expect(find.textContaining('could not be removed'), findsNothing);
      expect(find.text('Clean up in Stripe'), findsNothing);
      expect(phone.secure.values, isEmpty);
    });

    testWidgets('names the key on this device only when it is here',
        (tester) async {
      for (final withKey in [true, false]) {
        final (_, device) = await moved(tester, withKey: withKey);
        await open(tester, device, const SecurityScreen());
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        expect(
            find.textContaining('past sessions\n• the Stripe key on this '
                "device, and Stripe's reports to live.tips\n• every device"),
            withKey ? findsOneWidget : findsNothing);
        expect(find.textContaining('past sessions\n• every device'),
            withKey ? findsNothing : findsOneWidget);
        expect(find.textContaining('{key}'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('names the key we hold only while we hold one',
        (tester) async {
      for (final onServer in [true, false]) {
        final w = StripeWorld();
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(
              link: 'plink_1',
              connection: onServer ? StripeWorld.onServer('wxyz') : null);
          phone = await w.device();
        });
        await open(tester, phone, const SecurityScreen());
        final held = find.textContaining('the Stripe key we hold');
        expect(held, onServer ? findsOneWidget : findsNothing);
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        expect(find.textContaining('live in YOUR Stripe account'),
            findsOneWidget);
        expect(held, onServer ? findsNWidgets(2) : findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('before the bands are known: the keys go all the same',
        (tester) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        phone = await w.device(
            also: [accountServiceProvider.overrideWithValue(_Account())]);
        await _keysOfUnknownBand(phone);
      });
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      expect(phone.secure.values, isEmpty);
    });
  });

  testWidgets('deleting a profile without the key says what stays',
      (tester) async {
    final (_, tablet) = await moved(tester, withKey: false);
    await open(tester, tablet, const AccountDetailsScreen());
    await deleteProfile(tester);
    expect(find.text('Clean up in Stripe'), findsOneWidget);
  });

  test('a sign-out before the bands are known takes the keys', () async {
    final phone = await StripeWorld().device();
    await _keysOfUnknownBand(phone);
    await phone.container.read(signOutProvider)();
    expect(phone.secure.values, isEmpty);
  });

  testWidgets('a revoke before the bands are known takes the keys',
      (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async {
      phone = await w.device();
      await _keysOfUnknownBand(phone);
    });
    await open(tester, phone,
        const DeviceSessionGuard(child: Scaffold(body: SizedBox())));
    await tester.runAsync(() => w.db
        .doc('users/${StripeWorld.uid}/devices/phone')
        .update({'revoked': true}));
    await settle(tester);
    expect(phone.secure.values, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  test('removing the key takes the unconfirmed one too', () async {
    final w = StripeWorld();
    await w.addBand(link: 'plink_1');
    final phone = await w.device();
    await phone.secure.writeDeviceKey(StripeWorld.band, key);
    await phone.secure.writePendingKey(StripeWorld.band, other);
    await phone.stripe.removeKey();
    expect(phone.secure.values, isEmpty);
  });

  group('a key that does not fit', () {
    /// The band went to account B while [phone] still has the key of A.
    Future<(StripeWorld, StripeDevice, StripeDevice)> left() async {
      final w = StripeWorld()
        ..stripe.allow(key)
        ..stripe.allow(other, account: 'B');
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final laptop = await w.device(id: 'laptop');
      await laptop.stripe.disconnect();
      await pumpEventQueue();
      await laptop.stripe.connect(other, draft: StripeDevice.draft);
      await pumpEventQueue();
      await phone.stripe.check();
      await pumpEventQueue();
      return (w, phone, laptop);
    }

    Future<DeviceInfo> entry(StripeDevice of, String id) async =>
        (await of.container.read(devicesProvider.future))
            .singleWhere((device) => device.id == id);

    test('does not count for the other devices', () async {
      final (_, phone, laptop) = await left();
      laptop.container.listen(devicesProvider, (_, _) {});
      await pumpEventQueue();
      expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      expect(await phone.key, key);
      expect((await entry(laptop, 'phone')).hasStripeKey(StripeWorld.band),
          isFalse);
      expect((await entry(laptop, 'laptop')).hasStripeKey(StripeWorld.band),
          isTrue);
    });

    testWidgets('nobody is warned about losing it, only about the good one',
        (tester) async {
      late StripeDevice phone, laptop;
      await tester.runAsync(() async => (_, phone, laptop) = await left());
      for (final (device, atStake) in [(laptop, true), (phone, false)]) {
        // The phone is asked when nobody else has a key.
        if (device == phone) {
          await tester.runAsync(() async {
            await laptop.stripe.removeKey();
            await pumpEventQueue();
          });
        }
        late WidgetRef ref;
        await tester.pumpWidget(UncontrolledProviderScope(
          container: device.container,
          child: Consumer(builder: (_, r, _) {
            ref = r;
            ref.watch(devicesProvider);
            return const SizedBox();
          }),
        ));
        final stake = await tester.runAsync(() => stripeKeysAtStake(ref));
        expect(stake != null, atStake);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the sheet about it closes when the key fits again',
        (tester) async {
      late StripeWorld w;
      late StripeDevice phone;
      await tester.runAsync(() async {
        w = StripeWorld()
          ..stripe.allow(key)
          ..stripe.allow(other, account: 'B');
        final right = w.stripe.addLink();
        final wrong = w.stripe.addLink(account: 'B');
        await w.addBand(link: wrong);
        phone = await w.device();
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.stripe.check();
        await pumpEventQueue();
        expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
        w.stripe.links['right'] = w.stripe.links[right]!;
      });
      await open(
          tester,
          phone,
          Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () => showStripeKeySheet(context, ref),
                child: const Text('sheet'),
              ),
            ),
          ));
      await tester.tap(find.text('sheet'));
      await settle(tester);
      expect(find.text('Paste another key'), findsOneWidget);
      await tester.runAsync(() =>
          w.bandDoc().update({'tipJar': w.jar('right').toJson()}));
      await settle(tester);
      expect(find.text('sheet'), findsOneWidget);
      expect(find.text('Paste another key'), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('the old key', () {
    Future<void> show(WidgetTester tester,
        {required String onTablet, bool changedAccount = false}) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand(link: 'plink_1');
        phone = await w.device(guest: true);
        await w.db.doc('users/${StripeWorld.uid}/devices/tablet').set({
          'name': 'Tablet',
          'platform': 'ios',
          'revoked': false,
          ...DeviceRegistry.stripeKeyFields({StripeWorld.band: onTablet}),
        });
      });
      await open(
          tester,
          phone,
          Scaffold(
            body: StripeConnectedView(
              connected: StripeConnected(
                newKey: 'abcd',
                oldTail: 'wxyz',
                hadTipLink: true,
                changedAccount: changedAccount,
              ),
              onDone: () {},
            ),
          ));
    }

    final shared = find.textContaining('Still used on: Tablet.');

    testWidgets('is named with the devices that still use it', (tester) async {
      await show(tester, onTablet: 'wxyz');
      expect(shared, findsOneWidget);
      expect(
          find.textContaining(
              'Choose "Get the key from another device" there.'),
          findsOneWidget);
    });

    testWidgets('is nobody\'s when the others have the new one, or after a '
        'change of the account', (tester) async {
      await show(tester, onTablet: 'abcd');
      expect(shared, findsNothing);
      expect(find.textContaining('no longer uses it'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await show(tester, onTablet: 'wxyz', changedAccount: true);
      expect(shared, findsNothing);
    });
  });

  group('Settings, Stripe', () {
    testWidgets('a pasted key survives the notice that Stripe did not reach '
        'us', (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      await open(tester, phone, const StripeKeyScreen());
      await tester.enterText(find.byType(TextField), 'half a key');
      await tester.pump();
      Future<void> verified(int? at) async {
        await tester.runAsync(() => w.bandDoc().update({
              'stripeConnection.verifiedAtMs': at ?? FieldValue.delete(),
            }));
        await settle(tester);
      }

      final late_ = find.text('Stripe has not reached us yet');
      for (final (at, shown) in [(null, findsOneWidget), (2, findsNothing)]) {
        await verified(at);
        expect(late_, shown);
        expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
            'half a key');
      }
    });

    testWidgets('offers a change of the account only with a working key',
        (tester) async {
      const change = 'Paste a new key to move accounts';
      for (final withKey in [true, false]) {
        final (_, device) = await moved(tester, withKey: withKey);
        await open(tester, device, const StripeKeyScreen());
        expect(find.textContaining('Card tips settle straight'), findsOneWidget);
        expect(find.textContaining(change),
            withKey ? findsOneWidget : findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a disconnect that failed scrolls to its message',
        (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      await open(tester, phone, const StripeKeyScreen(),
          size: const Size(360, 640));
      final button = find.byType(LtDangerButton);
      await tester.scrollUntilVisible(button, 200,
          scrollable: find.byType(Scrollable).first);
      // The button at the lower edge, so what stands below it is out of sight.
      unawaited(Scrollable.ensureVisible(tester.element(button), alignment: 1));
      await settle(tester);
      w.stripe.offline = true;
      await tester.tap(button);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
      await settle(tester);
      expect(find.textContaining('Stripe was not disconnected').hitTestable(),
          findsOneWidget);
    });

    testWidgets('a disconnect that stopped after the tip link says that it is '
        'off, until it comes through', (tester) async {
      const off = 'Your tip link is already switched off. Check the network, '
          'then try again to finish.';
      Future<void> disconnect() async {
        await tester.tap(find.byType(LtDangerButton));
        await settle(tester);
        await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
        await settle(tester);
      }

      for (final atServer in [false, true]) {
        final (w, phone) = await moved(tester, withKey: true);
        await open(tester, phone, const StripeKeyScreen());
        atServer
            ? w.liveTips.unreachable = 'stripeDisconnect'
            : w.stripe.lost = 'DELETE';
        await disconnect();
        expect(w.stripe.links.values.single['active'], isFalse);
        expect(phone.app.hasStripe, isTrue);
        expect(find.text(off), findsOneWidget);

        w.stripe
          ..lost = null
          ..offline = true;
        await disconnect();
        expect(find.text(off), findsOneWidget);

        w.stripe.offline = false;
        w.liveTips.unreachable = null;
        await disconnect();
        expect(phone.app.hasStripe, isFalse);
        expect(w.stripe.endpoints, isEmpty);
        expect(find.byType(StripeKeyScreen), findsNothing);
      }
    });
  });

  group('"Clean up in Stripe" is kept', () {
    /// In account A with a key that Stripe no longer knows, and about to paste
    /// one of account B.
    Future<(StripeWorld, StripeDevice)> changing(WidgetTester tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      w.stripe
        ..keys.clear()
        ..allow(other, account: 'B');
      await open(tester, phone, const StripeKeyScreen());
      await tester.enterText(find.byType(TextField), other);
      await tester.pump();
      await tester.tap(find.text('Verify & update'));
      await settle(tester);
      return (w, phone);
    }

    final change = find.widgetWithText(FilledButton, 'Change account');

    testWidgets('after a change of the account, also when the artist left the '
        'page meanwhile', (tester) async {
      final (w, phone) = await changing(tester);
      final going = Completer<void>();
      w.liveTips.before = (_) => going.future;
      await tester.tap(change);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() => pumpEventQueue(times: 40));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(StripeKeyScreen), findsNothing);
      expect(cleanUp, findsNothing);

      going.complete();
      await settle(tester);
      expect(await phone.key, other);
      expect(cleanUp, findsOneWidget);
      expect(find.text('Tips — Neon Foxes'), findsOneWidget);
    });

    testWidgets('after a change of the account until it is closed, whatever '
        'restarts', (tester) async {
      final (w, phone) = await changing(tester);
      await tester.tap(change);
      await settle(tester);
      expect(cleanUp, findsOneWidget);

      var again = await restart(tester, w, phone);
      expect(cleanUp, findsOneWidget);
      again = await restart(tester, w, again);
      expect(cleanUp, findsOneWidget);
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(cleanUp, findsNothing);
      await restart(tester, w, again);
      expect(cleanUp, findsNothing);
    });

    testWidgets('after deleting a profile until it is closed', (tester) async {
      final (w, tablet) = await moved(tester, withKey: false);
      await open(tester, tablet, const AccountDetailsScreen());
      await deleteProfile(tester);
      expect(cleanUp, findsOneWidget);
      var again = await restart(tester, w, tablet);
      again = await restart(tester, w, again);
      expect(cleanUp, findsOneWidget);
      await tester.tap(find.text('Done'));
      await settle(tester);
      await restart(tester, w, again);
      expect(cleanUp, findsNothing);
    });

    testWidgets('after deleting the account: the next start shows it once',
        (tester) async {
      final (w, tablet) =
          await moved(tester, withKey: false, account: _Account());
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);
      final again = await restart(tester, w, tablet);
      expect(cleanUp, findsOneWidget);
      await restart(tester, w, again);
      expect(cleanUp, findsNothing);
    });

    testWidgets('after disconnecting without the key', (tester) async {
      final (w, tablet) = await moved(tester, withKey: false);
      await open(tester, tablet, const StripeKeyScreen());
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect anyway'));
      await settle(tester);
      expect(find.text('Stripe is disconnected'), findsOneWidget);
      expect(cleanUp, findsNothing, reason: 'one sheet is enough');

      final again = await restart(tester, w, tablet);
      expect(cleanUp, findsOneWidget);
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(again.local.readStripeLeftovers(), isEmpty);
    });

    const left = StripeLeftovers(bandName: 'Neon Foxes', links: true);

    testWidgets('for its own account only, over a sign-out', (tester) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand();
        phone = await w.device();
        await phone.local.keepStripeLeftovers(
            const KeptLeftovers('mine', left, uid: StripeWorld.uid));
        await phone.local.keepStripeLeftovers(
            const KeptLeftovers('theirs', left, uid: 'somebody else'));
      });
      await start(tester, phone);
      expect(phone.container.read(stripeLeftoversProvider).single.id, 'mine');
      expect(cleanUp, findsOneWidget);

      await tester.runAsync(() => phone.container.read(signOutProvider)());
      await tester.runAsync(pumpEventQueue);
      expect(phone.container.read(stripeLeftoversProvider), isEmpty);
      expect(phone.local.readStripeLeftovers(), hasLength(2));
      await tester.pumpWidget(const SizedBox());
    });

    test('until the device is wiped', () async {
      final local = await seededStore();
      await local
          .keepStripeLeftovers(const KeptLeftovers('a', left, uid: 'u'));
      expect(local.readStripeLeftovers(), hasLength(1));
      await local.wipeAll();
      expect(local.readStripeLeftovers(), isEmpty);
    });

    test('from the moment the band is deleted, and shown only when it is known '
        'what really stays', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      final leftovers = phone.container.read(stripeLeftoversProvider.notifier);
      final cleanUps = [await phone.stripe.cleanUpFor(StripeWorld.band)];
      await leftovers.expect(cleanUps);
      await leftovers.show();
      expect(phone.local.readStripeLeftovers().single.left.links, isTrue);
      expect(phone.container.read(stripeLeftoversProvider), isEmpty);
      await leftovers.cleanUp(cleanUps);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      expect(phone.container.read(stripeLeftoversProvider), isEmpty);
    });
  });

  testWidgets('the links are named as Stripe lists them, with the songs only '
      'when there are some', (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async => phone = await w.device());
    await start(tester, phone);
    unawaited(showStripeLeftovers(tester.element(find.text('open')), const [
      StripeLeftovers(bandName: 'Profile', pageName: 'The Page', links: true),
      StripeLeftovers(bandName: 'Two', links: true, songs: 2),
    ]));
    await settle(tester);
    expect(find.text('Tips — The Page'), findsOneWidget);
    expect(find.text('Tips — Two, songs: 2'), findsOneWidget);
    expect(find.textContaining('songs: 0'), findsNothing);
  });

  testWidgets('a key without a permission: a new key comes first',
      (tester) async {
    final urls = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') {
        urls.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final w = StripeWorld()..stripe.allow(key, denied: {'products'});
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device();
    });
    await open(tester, phone, const StripeKeyScreen());
    await tester.enterText(find.byType(TextField), key);
    await tester.pump();
    await tester.tap(find.text('Verify & connect'));
    await settle(tester);
    expect(
        find.text('This key is missing a permission, marked below. Create a '
            'new key in Stripe, then paste it here.'),
        findsOneWidget);
    final create = find.text('Create a new key in Stripe');
    expect(
        tester.getCenter(create).dy,
        lessThan(
            tester.getCenter(find.text('Open dashboard.stripe.com/apikeys')).dy));
    await tester.tap(create);
    await tester.pump();
    expect(urls, ['${Uri.parse(createKeyUrl(webhook: true))}']);
  });

  testWidgets('in German at 360 pixels the button and the title are whole',
      (tester) async {
    late StripeDevice phone;
    late AppLocalizations de;
    await tester.runAsync(() async {
      final w = StripeWorld();
      await w.addBand();
      phone = await w.device();
      de = await AppLocalizations.load(const Locale('de'));
    });
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: [
          _Loaded(de),
          ...kTestL10nDelegates.skip(1),
        ],
        theme: buildLightTheme(),
        home: const StripeStepsScreen(move: true),
      ),
    ));
    await tester.pumpAndSettle();
    for (final id in ['stripe.steps.title', 'settings.stripe_key.open_form']) {
      final text = find.text(de.t(id));
      final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: text, matching: find.byType(RichText)));
      expect(paragraph.didExceedMaxLines, isFalse, reason: id);
    }
  });

  test('no error of a request contains the key', () async {
    final broken = '$key\nabcd';
    for (final error in <Object>[
      FormatException('Invalid header value: Bearer $broken'),
      Exception('Bearer $broken'),
    ]) {
      final client = StripeClient(broken, httpClient: MockClient((_) async => throw error));
      await expectLater(
          client.get('events'),
          throwsA(isA<StripeNetworkException>()
              .having((e) => '$e', 'text', isNot(contains('abcd')))));
    }
  });

  testWidgets('a key with something else in it is refused at once',
      (tester) async {
    late AppLocalizations s;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      home: Builder(builder: (context) {
        s = context.s;
        return const SizedBox();
      }),
    ));
    for (final local in [true, false]) {
      expect(stripeKeyFormatError(s, key, allowTestSecret: local), isNull);
      for (final damaged in [
        '$key\n$key',
        '$key ',
        '$key…',
        '$key"',
        '$key-',
        'rk_test_',
      ]) {
        expect(stripeKeyFormatError(s, damaged, allowTestSecret: local),
            s.t('settings.stripe_key.error_format'),
            reason: damaged);
      }
    }
  });
}

/// Keys of a band this device has not heard of yet: nothing is loaded.
Future<void> _keysOfUnknownBand(StripeDevice phone) async {
  const band = 'acc_not_loaded';
  expect(
      phone.container.read(accountDataRepositoryProvider).listBands(), isEmpty);
  await phone.local.noteStripeKeyBand(StripeWorld.uid, band);
  await phone.secure.writeDeviceKey(band, fakeKey('abcd'));
  await phone.secure.writePendingKey(band, fakeKey('wxyz'));
  expect(phone.secure.values.keys, [
    '${SecureStore.kDeviceKeyBase}_$band',
    '${SecureStore.kPendingKeyBase}_$band',
  ]);
}

class _Account extends AccountService {
  /// The server has no key for a band that moved, so it always names these.
  List<String> stranded = const [];

  @override
  Future<List<String>> deleteAccount() async => stranded;
}

class _Loaded extends LocalizationsDelegate<AppLocalizations> {
  const _Loaded(this.table);

  final AppLocalizations table;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(table);

  @override
  bool shouldReload(_Loaded old) => false;
}
