import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:http/testing.dart';
import 'package:live_tips/core/stripe_onboarding.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/domain/sign_in_method.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_connected_view.dart';
import 'package:live_tips/features/stripe/stripe_key_sheet.dart';
import 'package:live_tips/features/stripe/stripe_clean_up_list.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/stripe/stripe_widgets.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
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
      WidgetTester tester, StripeWorld w, StripeDevice device,
      {bool signedIn = true, bool guest = false}) async {
    await tester.pumpWidget(const SizedBox());
    late StripeDevice again;
    await tester.runAsync(() async => again = await w.device(
        restarts: device, signedIn: signedIn, guest: guest));
    await start(tester, again);
    return again;
  }

  final cleanUp = find.text('Clean up in Stripe');

  /// A band that has moved, and [withKey] a device that has its key.
  Future<(StripeWorld, StripeDevice)> moved(WidgetTester tester,
      {required bool withKey,
      _Account? account,
      AccountSessions? sessions}) async {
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
          sessions: sessions,
          also: [
            if (account != null)
              accountServiceProvider.overrideWithValue((_) => account),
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
      final url = stripeWebhookUrl(tablet.app.stripeConnection!.connectionId!);
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);

      expect(find.byType(SecurityScreen), findsNothing);
      expect(find.text('Clean up in Stripe'), findsOneWidget);
      expect(find.text('In Stripe: https://tip.live.tips/…${url.substring(url.length - 8)}'),
          findsOneWidget);

      // Whatever closes everything above the first screen once more.
      tester.state<NavigatorState>(find.byType(Navigator))
          .popUntil((route) => route.isFirst);
      await settle(tester);
      expect(find.text('Clean up in Stripe'), findsOneWidget);

      await tester.tap(find.text('Everything is done'));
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
            also: [accountServiceProvider.overrideWithValue((_) => _Account())]);
        await _keysOfUnknownBand(phone);
      });
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      expect(phone.secure.values, isEmpty);
    });
  });

  testWidgets('"Sign out everywhere else" that did not reach every device says '
      'so, and then still offers to replace the key', (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(also: [
        accountLinkCodesProvider.overrideWithValue((_) => _Unfinished()),
      ]);
      await w.db.doc('users/${StripeWorld.uid}/devices/old').set({
        'name': 'Old Pixel',
        'platform': 'android',
        'revoked': false,
        'stripeKeyBands': [StripeWorld.band],
      });
    });
    await open(tester, phone, const SecurityScreen());
    await askToSignOutOthers(tester, () => settle(tester));
    await tester.tap(find.text('Sign out others'));
    await settle(tester);
    final offer = find.text('Is Old Pixel lost or stolen?');
    expect(find.text('Not finished yet'), findsOneWidget);
    expect(offer, findsNothing);
    await tester.tap(find.text('Later'));
    await settle(tester);
    expect(offer, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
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
      await laptop.stripe.disconnect(StripeWorld.band);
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
              'Choose "Get the Stripe key" there.'),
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
      const change = 'To use another account or a new key';
      for (final withKey in [true, false]) {
        final (_, device) = await moved(tester, withKey: withKey);
        await open(tester, device, const StripeKeyScreen());
        expect(find.textContaining('Card tips go straight'), findsOneWidget);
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

    testWidgets('a refused disconnect does not say that the tip link is off '
        'when it is on again', (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      Future<void> disconnect() async {
        await tester.tap(find.byType(LtDangerButton));
        await settle(tester);
        await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
        await settle(tester);
      }

      await open(tester, phone, const StripeKeyScreen());
      // A first try leaves it off, and the page says so.
      w.liveTips.unreachable = 'stripeDisconnect';
      await disconnect();
      expect(find.textContaining('already switched off'), findsOneWidget);

      w.liveTips
        ..unreachable = null
        ..before = (name) async {
          if (name != 'stripeDisconnect') return;
          await w
              .bandDoc()
              .update({'stripeConnection.connectionId': 'conn_new'});
        };
      await disconnect();
      expect(w.stripe.links.values.single['active'], isTrue);
      expect(find.text('Stripe was not disconnected. Check the network, then '
          'try again.'), findsOneWidget);
      expect(find.textContaining('already switched off'), findsNothing);
      expect(phone.app.tipLinkOff, isFalse);
    });

    testWidgets('a disconnect that comes too late, because another device has '
        'connected the band again, does not say "disconnected"',
        (tester) async {
      final (w, phone) = await moved(tester, withKey: false);
      await open(tester, phone, const StripeKeyScreen());
      w.liveTips.before = (name) async {
        if (name != 'stripeDisconnect') return;
        await w.bandDoc().update({'stripeConnection.connectionId': 'conn_new'});
      };
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect anyway'));
      await settle(tester);
      expect(find.textContaining('Stripe was not disconnected'),
          findsOneWidget);
      expect(find.text('Stripe disconnected'), findsNothing);
      expect(find.byType(StripeKeyScreen), findsOneWidget);
      expect(phone.app.hasStripe, isTrue);
      expect(phone.local.readStripeLeftovers(), isEmpty);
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
      await tester.tap(find.text('Use this key'));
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
      await tester.tap(find.text('Everything is done'));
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
      await tester.tap(find.text('Everything is done'));
      await settle(tester);
      await restart(tester, w, again);
      expect(cleanUp, findsNothing);
    });

    testWidgets('after deleting the account until everything is done',
        (tester) async {
      final (w, tablet) =
          await moved(tester, withKey: false, account: _Account());
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);
      var again = await restart(tester, w, tablet);
      again = await restart(tester, w, again);
      expect(cleanUp, findsOneWidget);
      await tester.tap(find.text('Everything is done'));
      await settle(tester);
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
      await tester.tap(find.text('Everything is done'));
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
      await leftovers
          .confirm(await leftovers.begin(StripeLeaving.profile, cleanUps));
      await leftovers.show();
      expect(phone.local.readStripeLeftovers().single.left.links, isTrue);
      expect(phone.container.read(stripeLeftoversProvider), isEmpty);
      await leftovers.cleanUp(cleanUps);
      expect(phone.local.readStripeLeftovers(), isEmpty);
      expect(phone.container.read(stripeLeftoversProvider), isEmpty);
    });
  });

  group('the band went to another Stripe account, and this device did not hear '
      'of it:', () {
    /// The phone has the key of account A. Another device took the band to
    /// account B, and the phone's own look at it failed.
    Future<(StripeWorld, StripeDevice)> oldKey(WidgetTester tester,
        {_Account? account}) async {
      final (w, phone) = await moved(tester, withKey: true, account: account);
      w.stripe.allow(other, account: 'B');
      await tester.runAsync(() async {
        w.stripe.onRequest = (_) async {
          if (w.stripe.requests.last.key == key) {
            throw ClientException('offline');
          }
        };
        final laptop = await w.device(id: 'laptop');
        await laptop.stripe
            .connect(other, draft: StripeDevice.draft, changeAccount: true);
        await pumpEventQueue();
        w.stripe
          ..onRequest = null
          ..requests.clear();
      });
      expect(phone.app.stripeKeyTrouble, isNull);
      expect(await phone.key, key);
      return (w, phone);
    }

    final disconnected = find.text('Stripe is disconnected');

    /// The artist is told what stays in account B, where all of it still is.
    void expectTold(StripeWorld w, String link, {Finder? title}) {
      expect(title ?? cleanUp, findsOneWidget);
      expect(find.text('Tips — Neon Foxes'), findsOneWidget);
      expect(find.textContaining('In Stripe: https://tip.live.tips/…'),
          findsOneWidget);
      expect(w.stripe.links[link]!['active'], isTrue);
      expect(w.stripe.writes.where((r) => r.method == 'DELETE'), isEmpty,
          reason: 'nothing of it is in account A');
    }

    testWidgets('disconnecting says what stays', (tester) async {
      final (w, phone) = await oldKey(tester);
      final link = phone.app.tipJar!.paymentLinkId;
      await open(tester, phone, const StripeKeyScreen());
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect').last);
      await settle(tester);
      expect(phone.app.hasStripe, isFalse);
      expect((await w.bandData()).keys, isNot(contains('tipJar')));
      expectTold(w, link, title: disconnected);
    });

    testWidgets('a disconnect whose answer was lost says it, too',
        (tester) async {
      final (w, phone) = await oldKey(tester);
      final link = phone.app.tipJar!.paymentLinkId;
      w.liveTips.losesAnswerOf = 'stripeDisconnect';
      await open(tester, phone, const StripeKeyScreen());
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect').last);
      await settle(tester);
      expect((await w.bandData()).keys, isNot(contains('tipJar')));
      expectTold(w, link);
    });

    testWidgets('deleting the profile says what stays', (tester) async {
      final (w, phone) = await oldKey(tester);
      final link = phone.app.tipJar!.paymentLinkId;
      await open(tester, phone, const AccountDetailsScreen());
      await deleteProfile(tester);
      expect((await w.bandDoc().get()).exists, isFalse);
      expectTold(w, link);
    });

    testWidgets('deleting the account says what stays', (tester) async {
      final (w, phone) = await oldKey(tester, account: _Account());
      final link = phone.app.tipJar!.paymentLinkId;
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      expectTold(w, link);
    });

    testWidgets('a tip link that Stripe does not have any more is no obstacle '
        'to disconnecting', (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      w.stripe.links.clear();
      await open(tester, phone, const StripeKeyScreen());
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect').last);
      await settle(tester);
      expect(phone.app.hasStripe, isFalse);
      expect((await w.bandData()).keys, isNot(contains('tipJar')));
      expect(await phone.key, isNull);
      expect(disconnected, findsOneWidget);
    });

    testWidgets('an old key that may not change links says the same',
        (tester) async {
      final (w, phone) = await oldKey(tester);
      final link = phone.app.tipJar!.paymentLinkId;
      w.stripe.allow(key, denied: {'payment_links:write'});
      await open(tester, phone, const StripeKeyScreen());
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect').last);
      await settle(tester);
      expect(phone.app.hasStripe, isFalse);
      expectTold(w, link, title: disconnected);
    });
  });

  group('when the answer never comes', () {
    /// Everything of the account's bands is gone at the server.
    Future<void> erase(WidgetTester tester, StripeWorld w) =>
        tester.runAsync(() async {
          await w.bandDoc().delete();
          await w.db.doc('users/${StripeWorld.uid}').delete();
          await pumpEventQueue();
        });

    /// The lists, without the note that a deletion was tried.
    List<KeptLeftovers> lists(StripeDevice device) => [
          for (final kept in device.local.readStripeLeftovers())
            if (!kept.isAccountTry) kept,
        ];

    StripeLeftovers? saved(StripeDevice device) =>
        lists(device).singleOrNull?.left;

    bool linkWorks(StripeWorld w) =>
        w.stripe.links.values.single['active'] as bool;

    /// Nothing is left with the key, and everything is said without it.
    Future<void> expectCleanedUp(WidgetTester tester, StripeWorld w,
        StripeDevice device, {required bool withKey}) async {
      expect(cleanUp, withKey ? findsNothing : findsOneWidget);
      expect(linkWorks(w), !withKey);
      expect(w.stripe.endpoints, withKey ? isEmpty : hasLength(1));
      expect(await device.key, isNull);
      if (withKey) {
        expect(device.local.readStripeLeftovers(), isEmpty);
        return;
      }
      expect(find.text('Tips — Neon Foxes'), findsOneWidget);
      expect(find.textContaining('In Stripe: https://tip.live.tips/…'),
          findsOneWidget);
      await tester.tap(find.text('Everything is done'));
      await settle(tester);
      expect(cleanUp, findsNothing);
      expect(device.local.readStripeLeftovers(), isEmpty);
    }

    /// Nothing was shown, and nothing changed at Stripe.
    void expectUntouched(StripeWorld w) {
      expect(cleanUp, findsNothing);
      expect(linkWorks(w), isTrue);
      expect(w.stripe.endpoints, hasLength(1));
    }

    final unclear =
        find.textContaining('We could not check whether your account was');

    for (final withKey in [true, false]) {
      final which = withKey ? 'with the key' : 'without the key';

      testWidgets('account, $which: settled in the same run', (tester) async {
        final account = _Account()..fails = AccountCallErrorKind.network;
        final (w, device) =
            await moved(tester, withKey: withKey, account: account);
        await open(tester, device, const SecurityScreen());
        await deleteAccount(tester);
        expect(unclear, findsOneWidget);
        expectUntouched(w);

        await erase(tester, w);
        await settle(tester);
        await expectCleanedUp(tester, w, device, withKey: withKey);
      });

      testWidgets('account, $which: the app was closed', (tester) async {
        final account = _Account()..hangs = true;
        final (w, device) =
            await moved(tester, withKey: withKey, account: account);
        await open(tester, device, const SecurityScreen());
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(account.asked, 1);
        expect(saved(device)!.links, isTrue);
        expect(jsonEncode([
          for (final kept in device.local.readStripeLeftovers()) kept.toJson(),
        ]), isNot(contains('rk_')));

        await erase(tester, w);
        expectUntouched(w);
        final again = await restart(tester, w, device);
        await expectCleanedUp(tester, w, again, withKey: withKey);
      });

      testWidgets('account, $which: it still exists', (tester) async {
        final account = _Account()..fails = AccountCallErrorKind.network;
        final (w, device) =
            await moved(tester, withKey: withKey, account: account);
        await open(tester, device, const SecurityScreen());
        await deleteAccount(tester);
        final again = await restart(tester, w, device);
        expectUntouched(w);
        expect(await again.key, withKey ? key : isNull);
        expect(saved(again), isNotNull);

        // Signed out: nobody can ask any more, so the artist gets the list and
        // the app touches nothing.
        await tester.runAsync(() => again.container.read(signOutProvider)());
        await settle(tester);
        expect(cleanUp, findsOneWidget);
        expect(linkWorks(w), isTrue);
        expect(w.stripe.endpoints, hasLength(1));

        // And back in: the account is there.
        await tester.runAsync(() => again.container
            .read(authControllerProvider.notifier)
            .signInWithGoogle());
        await settle(tester);
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .popUntil((route) => route.isFirst);
        await settle(tester);
        expectUntouched(w);
        expect(saved(again), isNotNull);
      });

      testWidgets('profile, $which: the app was closed', (tester) async {
        final (w, device) = await moved(tester, withKey: withKey);
        final repo = device.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        final asked = Completer<void>();
        repo.serverGetOverride = (_) {
          if (!asked.isCompleted) asked.complete();
          return Completer<QuerySnapshot<Map<String, dynamic>>>().future;
        };
        await open(tester, device, const AccountDetailsScreen());
        await tester.tap(find.text('Delete this profile'));
        await settle(tester);
        await tester.enterText(
            find.descendant(
                of: find.byType(AlertDialog), matching: find.byType(TextField)),
            'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(asked.isCompleted, isTrue);
        expect(saved(device)!.links, isTrue);

        // Not there yet: the profile is in use.
        var again = await restart(tester, w, device);
        expectUntouched(w);
        await erase(tester, w);
        again = await restart(tester, w, again);
        await expectCleanedUp(tester, w, again, withKey: withKey);
      });

      testWidgets('profile, $which: the last step fails after the deletion',
          (tester) async {
        final (w, device) = await moved(tester, withKey: withKey);
        final leftovers =
            device.container.read(stripeLeftoversProvider.notifier);
        await start(tester, device);
        await tester.runAsync(() async {
          final attempt = await leftovers.begin(StripeLeaving.profile,
              [await device.stripe.cleanUpFor(StripeWorld.band)]);
          await w.bandDoc().delete();
          await pumpEventQueue();
          expect(device.container.read(stripeLeftoversProvider), isEmpty,
              reason: 'the answer may still come');
          await leftovers.unclear(attempt);
        });
        await settle(tester);
        await expectCleanedUp(tester, w, device, withKey: withKey);
      });

      Future<void> disconnect(WidgetTester tester) async {
        await tester.tap(find.byType(LtDangerButton));
        await settle(tester);
        await tester.tap(find.text(withKey ? 'Disconnect' : 'Disconnect anyway')
            .last);
      }

      /// The band as a completed disconnect leaves it.
      Future<void> expectDisconnected(StripeWorld w, StripeDevice device) async {
        expect(device.app.hasStripe, isFalse);
        expect((await w.bandData()).keys, isNot(contains('tipJar')));
      }

      testWidgets('disconnect, $which: settled in the same run',
          (tester) async {
        final (w, device) = await moved(tester, withKey: withKey);
        // Every answer: finishing must not depend on another one, or it goes
        // round in circles.
        w.liveTips.before = (name) async {
          if (name == 'stripeDisconnect') w.liveTips.losesAnswerOf = name;
        };
        await open(tester, device, const StripeKeyScreen());
        await disconnect(tester);
        await settle(tester);
        await expectCleanedUp(tester, w, device, withKey: withKey);
        expect(w.liveTips.argsOf('stripeDisconnect'), hasLength(1));
        expect(find.textContaining('Stripe was not disconnected'), findsNothing);
        expect(find.textContaining('already switched off'), findsNothing);
        await expectDisconnected(w, device);
      });

      testWidgets('disconnect, $which: the app was closed', (tester) async {
        final (w, device) = await moved(tester, withKey: withKey);
        // The server does it, and the app never hears.
        w.liveTips.before = (name) async {
          if (name != 'stripeDisconnect') return;
          await w.bandDoc().update({'stripeConnection': FieldValue.delete()});
          await Completer<void>().future;
        };
        await open(tester, device, const StripeKeyScreen());
        await disconnect(tester);
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(saved(device)!.isEmpty, withKey);

        w.liveTips.before = null;
        final again = await restart(tester, w, device);
        await expectCleanedUp(tester, w, again, withKey: withKey);
        await expectDisconnected(w, again);
        expect(again.local.readStripeLeftovers(), isEmpty);
      });

      testWidgets('disconnect, $which: the call never arrived',
          (tester) async {
        final (w, device) = await moved(tester, withKey: withKey);
        w.liveTips.unreachable = 'stripeDisconnect';
        await open(tester, device, const StripeKeyScreen());
        await disconnect(tester);
        await settle(tester);
        expect(cleanUp, findsNothing);
        final again = await restart(tester, w, device);
        expect(cleanUp, findsNothing);
        expect(again.app.hasStripe, isTrue);

        // Signing out says nothing about a disconnect.
        await tester.runAsync(() => again.container.read(signOutProvider)());
        await settle(tester);
        expect(cleanUp, findsNothing);
      });
    }

    testWidgets('without a network nothing is known, whatever this device '
        'remembers', (tester) async {
      final account = _Account()..fails = AccountCallErrorKind.network;
      final (w, phone) = await moved(tester, withKey: true, account: account);
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverGetOverride = (_) async => throw Exception('offline');
      await erase(tester, w);
      await settle(tester);
      expect(repo.listBands(), isEmpty);
      expectUntouched(w);
      expect(await phone.key, key);

      repo.serverGetOverride = null;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
      await expectCleanedUp(tester, w, phone, withKey: true);
    });

    testWidgets('one look at the server settles a list', (tester) async {
      final (w, tablet) = await moved(tester, withKey: false);
      final repo = tablet.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      var asked = 0;
      repo.serverGetOverride = (query) {
        asked++;
        return query.get();
      };
      w.liveTips.losesAnswerOf = 'stripeDisconnect';
      await open(tester, tablet, const StripeKeyScreen());
      asked = 0;
      await tester.tap(find.byType(LtDangerButton));
      await settle(tester);
      await tester.tap(find.text('Disconnect anyway'));
      await settle(tester);
      expect(cleanUp, findsOneWidget);
      await settle(tester);
      // The check of the key may look once more on its own.
      expect(asked, lessThanOrEqualTo(2));
    });

    testWidgets('a device memory without the band is no proof',
        (tester) async {
      final account = _Account()..fails = AccountCallErrorKind.network;
      final (w, phone) = await moved(tester, withKey: true, account: account);
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      await tester.runAsync(() async {
        repo.applyBandsSnapshot(const {}, fromCache: true);
        await pumpEventQueue();
      });
      await settle(tester);
      expectUntouched(w);
      expect(await phone.key, key);
    });

    testWidgets('what the key may not remove is shown', (tester) async {
      final account = _Account()..fails = AccountCallErrorKind.unknown;
      final (w, phone) = await moved(tester, withKey: true, account: account);
      await open(tester, phone, const SecurityScreen());
      await deleteAccount(tester);
      w.stripe.allow(key, denied: {'webhook_endpoints:write'});
      await erase(tester, w);
      await settle(tester);
      expect(cleanUp, findsOneWidget);
      expect(linkWorks(w), isFalse);
      expect(find.text('Tips — Neon Foxes'), findsNothing);
      expect(await phone.key, isNull);
    });

    testWidgets('a refusal removes the list, but not the one of an earlier try',
        (tester) async {
      final account = _Account()..fails = AccountCallErrorKind.unauthenticated;
      final (w, tablet) =
          await moved(tester, withKey: false, account: account);
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);
      expect(find.textContaining('you signed in too long ago'), findsOneWidget);
      expect(saved(tablet), isNull);

      account.fails = AccountCallErrorKind.network;
      await deleteAccount(tester);
      final first = lists(tablet).single.toJson();
      account.fails = AccountCallErrorKind.unauthenticated;
      await deleteAccount(tester);
      ScaffoldMessenger.of(tester.element(find.byType(SecurityScreen)))
          .clearSnackBars();
      expect(lists(tablet).single.toJson(), first);
      expect(cleanUp, findsNothing);

      await erase(tester, w);
      await settle(tester);
      expect(cleanUp, findsOneWidget);
    });

    testWidgets('a second try that comes through replaces the first list',
        (tester) async {
      final account = _Account()..fails = AccountCallErrorKind.network;
      final (w, tablet) =
          await moved(tester, withKey: false, account: account);
      await open(tester, tablet, const SecurityScreen());
      await deleteAccount(tester);
      account.fails = null;
      await deleteAccount(tester);
      expect(cleanUp, findsOneWidget);
      final kept = tablet.local.readStripeLeftovers().single;
      expect(kept.uid, isNull);
      expect(kept.unconfirmed, isNull);
      expect(w.stripe.endpoints, hasLength(1));
    });

    testWidgets('a profile that was refused leaves no list', (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      (phone.container.read(accountDataRepositoryProvider)
              as FirestoreRepository)
          .serverGetOverride = (_) async => throw Exception('offline');
      await open(tester, phone, const AccountDetailsScreen());
      await deleteProfile(tester);
      expect(find.textContaining("Can't delete this profile right now"),
          findsOneWidget);
      expect(saved(phone), isNull);
      expectUntouched(w);
    });

    // --- The artist goes on using the app ---

    final gone = find.text('Your account and everything in it are gone.');

    /// What another device, or this one, changes on the band meanwhile.
    Future<void> change(WidgetTester tester, StripeWorld w,
        {String? link, String? connection}) async {
      await tester.runAsync(() async {
        if (link != null) {
          w.stripe.links[link] = {'account': 'A', 'active': true};
        }
        await w.bandDoc().update({
          if (link != null) 'tipJar': w.jar(link).toJson(),
          'stripeConnection.connectionId': ?connection,
        });
        await pumpEventQueue();
      });
      await settle(tester);
    }

    /// The try was [ago].
    Future<void> age(StripeDevice device, Duration? ago) async {
      final all = [
        for (final kept in device.local.readStripeLeftovers())
          jsonDecode(jsonEncode(kept.toJson())) as Map<String, dynamic>,
      ];
      for (final kept in all) {
        final mark = kept['unconfirmed'] as Map;
        ago == null
            ? mark.remove('atMs')
            : mark['atMs'] =
                DateTime.now().subtract(ago).millisecondsSinceEpoch;
      }
      await device.local.replaceStripeLeftovers(
          {for (final kept in all) KeptLeftovers.fromJson(kept).key},
          [for (final kept in all) KeptLeftovers.fromJson(kept)]);
    }

    /// An account whose deletion got no answer, and which is still there.
    Future<(StripeWorld, StripeDevice, _Account)> tried(WidgetTester tester,
        {required bool withKey}) async {
      final account = _Account()..fails = AccountCallErrorKind.network;
      final (w, device) =
          await moved(tester, withKey: withKey, account: account);
      await open(tester, device, const SecurityScreen());
      await deleteAccount(tester);
      return (w, device, account);
    }

    for (final withKey in [true, false]) {
      final which = withKey ? 'with the key' : 'without the key';

      testWidgets('1. a guest, $which: a new tip link is no disconnect',
          (tester) async {
        final w = StripeWorld()
          ..stripe.allow(key, denied: {'webhook_endpoints'});
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand();
          phone = await w.device(guest: true);
          await phone.stripe.connect(key, draft: StripeDevice.draft);
          if (!withKey) await phone.stripe.removeKey();
          await pumpEventQueue();
        });
        await start(tester, phone);
        w.liveTips.unreachable = 'stripeDisconnect';
        await tester.runAsync(() => expectLater(
            phone.stripe.disconnect(StripeWorld.band), throwsA(anything)));
        await settle(tester);
        expect(lists(phone), hasLength(1));

        await change(tester, w, link: 'plink_new');
        await settle(tester);
        expect(lists(phone), isEmpty);
        expect(cleanUp, findsNothing);
        expect(await phone.key, withKey ? key : isNull);
        expect(phone.app.tipJar!.paymentLinkId, 'plink_new');
        expect(((await w.bandData())['tipJar'] as Map)['paymentLinkId'],
            'plink_new');
        expect(w.stripe.links['plink_new']!['active'], isTrue);
      });

      testWidgets('2. account, $which: the list follows the band',
          (tester) async {
        final (w, device, _) = await tried(tester, withKey: withKey);
        await change(tester, w, link: 'plink_new', connection: 'conn_new');
        expect(cleanUp, findsNothing);
        final kept = lists(device).single;
        expect(kept.id, 'plink_new');
        expect(kept.left.webhook, endsWith('/conn_new'));
        expect(kept.unconfirmed!.atMs, isNotNull);

        await erase(tester, w);
        await settle(tester);
        expect(w.stripe.links['plink_new']!['active'], !withKey);
        expect(await device.key, isNull);
        expect(cleanUp, withKey ? findsNothing : findsOneWidget);
        expect(find.textContaining('…conn_new'),
            withKey ? findsNothing : findsOneWidget);
      });

      testWidgets('3. $which: the session ends by itself', (tester) async {
        final (w, device, _) = await tried(tester, withKey: withKey);
        await erase(tester, w);
        final again = await restart(tester, w, device, signedIn: false);
        // Nobody can know, so the key stays and nothing is switched off.
        bool known() => again.container
            .read(accountsDirectoryProvider)
            .contains(StripeWorld.uid);
        expect(await again.key, withKey ? key : isNull);
        expect(known(), isTrue);
        expect(cleanUp, findsOneWidget);
        expect(linkWorks(w), isTrue);
        await tester.tap(find.text('Everything is done'));
        await settle(tester);
        expect(again.local.readStripeLeftovers(), isEmpty);
        // Now the server says that the account is gone.
        w.exists[StripeWorld.uid] = false;
        await tester.runAsync(
            () => again.container.read(deletedAccountsProvider).look());
        expect(again.secure.values, isEmpty);
        expect(again.local.readStripeKeyAccounts(), isEmpty);
        expect(known(), isFalse);
      });

      testWidgets('4. $which: a deleted account does not stay open',
          (tester) async {
        final (w, device, _) = await tried(tester, withKey: withKey);
        expect(unclear, findsOneWidget);
        await erase(tester, w);
        await settle(tester);
        expect(gone, findsOneWidget);
        expect(unclear, findsNothing);
        expect(device.container.read(authControllerProvider).user, isNull);
        expect(
            device.container
                .read(accountsDirectoryProvider)
                .contains(StripeWorld.uid),
            isFalse);
        await expectCleanedUp(tester, w, device, withKey: withKey);
      });

      testWidgets('4. $which: nor after a restart', (tester) async {
        final (w, device, _) = await tried(tester, withKey: withKey);
        // Closed before it hears of the deletion.
        await tester.pumpWidget(const SizedBox());
        await erase(tester, w);
        final again = await restart(tester, w, device);
        expect(gone, findsOneWidget);
        expect(again.container.read(authControllerProvider).user, isNull);
        await expectCleanedUp(tester, w, again, withKey: withKey);
      });
    }

    testWidgets('1. what a second device connects after the look at the server '
        'stays', (tester) async {
      final (w, phone) = await moved(tester, withKey: true);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      w.liveTips.losesAnswerOf = 'stripeDisconnect';
      final connection = (await w.bandData())['stripeConnection'] as Map;
      var raced = false;
      repo.serverGetOverride = (query) async {
        final answer = await query.get();
        final data = answer.docs.single.data() as Map;
        if (!raced && data['stripeConnection'] == null) {
          raced = true;
          await w.bandDoc().update({
            'tipJar': w.jar('plink_new').toJson(),
            'stripeConnection': {...connection, 'connectionId': 'conn_new'},
          });
        }
        return answer;
      };
      await start(tester, phone);
      await tester.runAsync(() => expectLater(
          phone.stripe.disconnect(StripeWorld.band), throwsA(anything)));
      await settle(tester);
      expect(raced, isTrue);
      final data = await w.bandData();
      expect((data['tipJar'] as Map)['paymentLinkId'], 'plink_new');
      expect((data['stripeConnection'] as Map)['connectionId'], 'conn_new');
      expect(await phone.key, key);
      expect(lists(phone), isEmpty);
      expect(cleanUp, findsNothing);
    });

    testWidgets('1. a disconnect: the list goes when Stripe is connected again',
        (tester) async {
      final (w, tablet) = await moved(tester, withKey: false);
      w.liveTips.unreachable = 'stripeDisconnect';
      await start(tester, tablet);
      await tester.runAsync(() => expectLater(
          tablet.stripe.disconnect(StripeWorld.band), throwsA(anything)));
      expect(lists(tablet), hasLength(1));
      await change(tester, w, connection: 'conn_new');
      expect(cleanUp, findsNothing);
      expect(lists(tablet), isEmpty);
    });

    testWidgets('2. profile: the list follows the band', (tester) async {
      final (w, tablet) = await moved(tester, withKey: false);
      final leftovers =
          tablet.container.read(stripeLeftoversProvider.notifier);
      await start(tester, tablet);
      await tester.runAsync(() async => leftovers.unclear(await leftovers.begin(
          StripeLeaving.profile,
          [await tablet.stripe.cleanUpFor(StripeWorld.band)])));
      await settle(tester);
      await change(tester, w, link: 'plink_new', connection: 'conn_new');
      expect(lists(tablet).single.id, 'plink_new');
      await tester.runAsync(() async {
        await w.bandDoc().delete();
        await pumpEventQueue();
      });
      await settle(tester);
      expect(cleanUp, findsOneWidget);
      expect(find.textContaining('…conn_new'), findsOneWidget);
      expect(gone, findsNothing);
    });

    testWidgets('2. a profile made after the try is in the list, too',
        (tester) async {
      final (w, tablet, _) = await tried(tester, withKey: false);
      await tester.runAsync(() async {
        await w.addBand(id: 'acc_two', name: 'Two', link: 'plink_two');
        await pumpEventQueue();
      });
      await settle(tester);
      expect({for (final kept in lists(tablet)) kept.left.bandName},
          {'Neon Foxes', 'Two'});
      expect(cleanUp, findsNothing);
      // The session ends: both are shown.
      await restart(tester, w, tablet, signedIn: false);
      expect(find.text('Tips — Neon Foxes'), findsWidgets);
      expect(lists(tablet), hasLength(2));
    });

    testWidgets('4. an account that never had Stripe', (tester) async {
      for (final restarts in [false, true]) {
        final w = StripeWorld();
        final account = _Account()..fails = AccountCallErrorKind.network;
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand();
          phone = await w.device(
              also: [accountServiceProvider.overrideWithValue((_) => account)]);
        });
        await open(tester, phone, const SecurityScreen());
        await deleteAccount(tester);
        expect(unclear, findsOneWidget);
        expect(phone.container.read(authControllerProvider).user, isNotNull);
        if (restarts) await tester.pumpWidget(const SizedBox());
        await erase(tester, w);
        if (restarts) phone = await restart(tester, w, phone);
        await settle(tester);
        expect(gone, findsOneWidget);
        expect(cleanUp, findsNothing);
        expect(phone.container.read(authControllerProvider).user, isNull);
        expect(phone.local.readStripeLeftovers(), isEmpty);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('4. one missing profile of two is no proof', (tester) async {
      final (w, phone, _) = await tried(tester, withKey: true);
      await tester.runAsync(() async {
        await w.addBand(id: 'acc_two', name: 'Two');
        await pumpEventQueue();
        await w.bandDoc().delete();
        // Not even when nothing else is left of the account.
        await w.db.doc('users/${StripeWorld.uid}').delete();
        await pumpEventQueue();
      });
      await settle(tester);
      expect(gone, findsNothing);
      expect(phone.container.read(authControllerProvider).user, isNotNull);
    });

    testWidgets('4. a failed read is no proof', (tester) async {
      final (w, phone, _) = await tried(tester, withKey: true);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverDocOverride = (_) async => throw Exception('offline');
      await erase(tester, w);
      await settle(tester);
      expect(gone, findsNothing);
      expect(phone.container.read(authControllerProvider).user, isNotNull);
      expect(await phone.key, key);
    });

    for (final here in [true, false]) {
      testWidgets(
          '4. the last profile was deleted by hand on '
          '${here ? 'this' : 'another'} device', (tester) async {
        final (w, phone, _) = await tried(tester, withKey: true);
        if (here) {
          await open(tester, phone, const AccountDetailsScreen());
          await deleteProfile(tester);
        } else {
          await tester.runAsync(() async {
            await w.bandDoc().delete();
            await pumpEventQueue();
          });
        }
        await settle(tester);
        expect(phone.container.read(accountDataRepositoryProvider).listBands(),
            isEmpty);
        final again = await restart(tester, w, phone);
        expect(gone, findsNothing);
        expect(again.container.read(authControllerProvider).user, isNotNull);
      });
    }

    testWidgets('4. the account goes a moment after its profiles',
        (tester) async {
      final (w, phone, _) = await tried(tester, withKey: true);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      var asked = 0;
      repo.serverDocOverride = (doc) async {
        if (doc.path == 'users/${StripeWorld.uid}' && ++asked == 3) {
          await doc.delete();
        }
        return doc.get();
      };
      await tester.runAsync(() async {
        await w.bandDoc().delete();
        await pumpEventQueue();
      });
      await settle(tester);
      expect(gone, findsOneWidget);
      expect(phone.container.read(authControllerProvider).user, isNull);
    });

    testWidgets('5. a day after the try the list goes, once the server shows '
        'the band', (tester) async {
      var (w, tablet, account) = await tried(tester, withKey: false);
      await age(tablet, const Duration(hours: 23));
      tablet = await restart(tester, w, tablet);
      expect(lists(tablet), hasLength(1), reason: 'not a day yet');

      // Without a network the server shows nothing, however old the list is.
      await age(tablet, const Duration(days: 21));
      final repo = tablet.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverGetOverride = (_) async => throw Exception('offline');
      Future<void> look() async {
        tester.binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
          ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await settle(tester);
      }

      await look();
      expect(lists(tablet), hasLength(1));

      // Nothing has changed on this device: the app asks all the same.
      repo.serverGetOverride = null;
      await look();
      expect(tablet.local.readStripeLeftovers(), isEmpty,
          reason: 'with the note of the try');

      // So a sign-out says nothing about a deletion any more.
      await tester.runAsync(() => tablet.container.read(signOutProvider)());
      await settle(tester);
      expect(cleanUp, findsNothing);
      expect(account.asked, 1);
    });

    testWidgets('5. signed out after three weeks the list is still shown',
        (tester) async {
      final (w, tablet, _) = await tried(tester, withKey: false);
      await age(tablet, const Duration(days: 21));
      await restart(tester, w, tablet, signedIn: false);
      expect(cleanUp, findsOneWidget);
    });

    testWidgets('5. a new try starts the day again', (tester) async {
      final (w, tablet, account) = await tried(tester, withKey: false);
      await age(tablet, const Duration(days: 2));
      await deleteAccount(tester);
      expect(account.asked, 2);
      final again = await restart(tester, w, tablet);
      expect(lists(again), hasLength(1));
    });

    testWidgets('5. a list without a time is not dropped by its age',
        (tester) async {
      final (w, tablet, _) = await tried(tester, withKey: false);
      await age(tablet, null);
      final again = await restart(tester, w, tablet);
      expect(lists(again), hasLength(1));
    });

    testWidgets('5. a disconnect and a profile, after a day', (tester) async {
      for (final leaving in [StripeLeaving.disconnect, StripeLeaving.profile]) {
        final (w, tablet) = await moved(tester, withKey: false);
        final leftovers =
            tablet.container.read(stripeLeftoversProvider.notifier);
        await tester.runAsync(() async => leftovers.unclear(
            await leftovers.begin(leaving,
                [await tablet.stripe.cleanUpFor(StripeWorld.band)])));
        await age(tablet, const Duration(hours: 25));
        await restart(tester, w, tablet);
        expect(lists(tablet), isEmpty, reason: '$leaving');
        expect(cleanUp, findsNothing);
      }
    });

    testWidgets('another account in front is not a sign-out', (tester) async {
      const left = StripeLeftovers(bandName: 'Neon Foxes', links: true);
      final w = StripeWorld();
      final auth = MockFirebaseAuth(
          signedIn: true, mockUser: MockUser(uid: 'the other one'));
      final sessions = AccountSessions(
        readSlots: () => const {'the other one': 'acct_slot_0'},
        saveSlots: (_) async {},
        openApp: (_) async => SessionHandles(auth: auth),
        closeApp: (_) async {},
      );
      late StripeDevice phone;
      await tester.runAsync(() async {
        await sessions.restore();
        await w.addBand();
        phone = await w.device(
            also: [accountSessionsProvider.overrideWithValue(sessions)]);
        await phone.local.keepStripeLeftovers(const KeptLeftovers('a', left,
            uid: 'the other one',
            unconfirmed:
                UnconfirmedLeaving(StripeLeaving.account, bandId: 'b')));
      });
      await start(tester, phone);
      expect(cleanUp, findsNothing);
      await tester.runAsync(() => sessions.remove('the other one'));
      await tester.runAsync(
          phone.container.read(stripeLeftoversProvider.notifier).show);
      await settle(tester);
      expect(cleanUp, findsOneWidget);
    });

    test('a list saved by the build before still loads', () {
      final old = KeptLeftovers.fromJson(const {
        'id': 'plink_1',
        'uid': 'u',
        'bandName': 'Neon Foxes',
        'links': true,
        'songs': 0,
        'livemode': true,
      });
      expect(old.unconfirmed, isNull);
      expect(KeptLeftovers.fromJson(old.toJson()).toJson(), old.toJson());
      const mark = UnconfirmedLeaving(StripeLeaving.disconnect,
          bandId: 'b',
          connectionId: 'c',
          endpointIds: ['we_1'],
          linkIds: ['plink_1'],
          atMs: 1);
      final kept = KeptLeftovers('a', old.left, uid: 'u', unconfirmed: mark);
      final loaded = KeptLeftovers.fromJson(
          jsonDecode(jsonEncode(kept.toJson())) as Map<String, dynamic>);
      expect(loaded.toJson(), kept.toJson());
    });
  });

  /// Two bands with Stripe, a song link each, and the first one open.
  Future<(StripeWorld, StripeDevice, FakeCallables)> twoBands() async {
    final w = StripeWorld()..stripe.allow(key);
    Map<String, dynamic> settings(String link) => {
          'songRequests': SongRequestSettings(enabled: true, songs: [
            SongEntry(
              id: 'sng_$link',
              title: 'Wonderwall',
              stripe: StripeSongLink(
                productId: 'prod_s',
                priceId: 'price_s',
                paymentLinkId: link,
                url: 'https://buy.stripe.com/$link',
                priceMinor: 500,
                title: 'Wonderwall',
              ),
            ),
          ]).toJson(),
        };
    await w.addBand(settings: settings('plink_song_a'));
    await w.addBand(id: 'acc_two', name: 'Two', settings: settings('plink_song_b'));
    for (final link in ['plink_song_a', 'plink_song_b']) {
      w.stripe.links[link] = {'account': 'A', 'active': true};
    }
    final pages = FakeCallables();
    final phone = await w.device(also: [
      relayClientProvider.overrideWithValue(fakeRelayClient(pages)),
    ]);
    final app = phone.container.read(appStateProvider.notifier);
    for (final id in ['acc_two', StripeWorld.band]) {
      await phone.secure.writeRelaySecret(id, 'secret');
      await phone.container.read(accountDataRepositoryProvider).saveRelayJar(
          id,
          RelayJar(
              jarId: 'jar_$id',
              tipUrl: 'https://tip.live.tips/t/$id',
              artistName: id,
              currency: 'eur',
              createdAtMs: 1));
      await app.switchAccount(id);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    }
    pages.calls.clear();
    return (w, phone, pages);
  }

  for (final at in ['Stripe', 'the server', 'the queue']) {
    test('6. another band opened while $at is asked is not touched', () async {
      final (w, phone, pages) = await twoBands();
      final app = phone.container.read(appStateProvider.notifier);
      expect(phone.app.accountId, StripeWorld.band);
      final before = await w.bandData('acc_two');
      final tipLink = phone.app.tipJar!.paymentLinkId;
      final connectionId = phone.app.stripeConnection!.connectionId;

      final Future<KeptLeftovers?> done;
      if (at == 'the queue') {
        final waiting = phone.stripe.check();
        done = phone.stripe.disconnect(StripeWorld.band);
        await app.switchAccount('acc_two');
        await waiting;
      } else {
        final here = Completer<void>();
        final go = Completer<void>();
        w.liveTips.before = (name) async {
          if (name != 'stripeDisconnect') return;
          here.complete();
          await go.future;
        };
        if (at == 'Stripe') {
          w.stripe.onWrite = () async {
            w.stripe.onWrite = null;
            await app.switchAccount('acc_two');
          };
          w.liveTips.before = null;
          done = phone.stripe.disconnect(StripeWorld.band);
        } else {
          done = phone.stripe.disconnect(StripeWorld.band);
          await here.future;
          await app.switchAccount('acc_two');
          go.complete();
        }
      }
      expect(await done, isNull);
      await pumpEventQueue();

      expect(phone.app.accountId, 'acc_two');
      expect(phone.app.hasStripe, isTrue);
      expect(phone.app.apiKey, key);
      expect(await phone.secure.readDeviceKey('acc_two'), key);
      final two = await w.bandData('acc_two');
      for (final field in ['tipJar', 'bandSettings']) {
        expect(two[field], before[field], reason: field);
      }
      expect((two['stripeConnection'] as Map)['connectionId'],
          (before['stripeConnection'] as Map)['connectionId']);
      expect(w.stripe.links['plink_song_b']!['active'], isTrue);
      expect(w.liveTips.argsOf('stripeDisconnect'),
          [{'bandId': StripeWorld.band, 'connectionId': connectionId}]);

      // And the band of the question is through with it.
      expect(await phone.key, isNull);
      final one = await w.bandData();
      expect(one.keys, isNot(contains('tipJar')));
      expect(one.keys, isNot(contains('stripeConnection')));
      expect(jsonEncode(one['bandSettings']), isNot(contains('paymentLinkId')));
      // Its card button and its song links go from its own fan page.
      expect([
        for (final call in pages.calls) (call.name, call.args['jarId']),
      ], [
        // The tip link goes, then the songs lose theirs.
        ('updateJarProfile', 'jar_${StripeWorld.band}'),
        ('updateJarProfile', 'jar_${StripeWorld.band}'),
        ('setJarRequests', 'jar_${StripeWorld.band}'),
      ]);
      expect(jsonEncode(pages.calls.last.args), isNot(contains('stripeUrl')));
      expect(w.stripe.links[tipLink]!['active'], isFalse);
      expect(w.stripe.links['plink_song_a']!['active'], isFalse);
    });
  }

  testWidgets('7. the screen is closed while the server deletes the account',
      (tester) async {
    final account = _Account()..answers = Completer<void>();
    final (w, phone) = await moved(tester, withKey: true, account: account);
    await open(tester, phone, const SecurityScreen());
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    Future<void> wait() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await wait();
    expect(account.asked, 1);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await wait();
    expect(find.byType(SecurityScreen), findsNothing);

    account.answers!.complete();
    await settle(tester);
    expect(phone.container.read(authControllerProvider).user, isNull);
    expect(phone.secure.values, isEmpty);
    expect(phone.local.readStripeLeftovers(), isEmpty);
    expect(w.stripe.links.values.single['active'], isFalse);
    expect(find.text('Your account and everything in it are gone.'),
        findsOneWidget);
  });

  for (final guest in [false, true]) {
    for (final (late, withKey) in [
      (false, true),
      (true, true),
      (false, false),
    ]) {
      testWidgets(
          '8. ${guest ? 'a guest' : 'an account'} opened '
          '${late ? 'while the app cleans up in Stripe' : 'before the answer'}'
          ' stays open${withKey ? '' : ', without the key'}', (tester) async {
        const uidB = 'uid_b';
        var slots = {StripeWorld.uid: 'acct_slot_0', uidB: 'acct_slot_1'};
        final sessions = AccountSessions(
          readSlots: () => slots,
          saveSlots: (next) async => slots = Map.of(next),
          openApp: (name) async {
            final first = name == 'acct_slot_0';
            return SessionHandles(
                auth: MockFirebaseAuth(
                    signedIn: true,
                    mockUser: MockUser(
                        uid: first ? StripeWorld.uid : uidB,
                        isAnonymous: !first && guest)));
          },
          closeApp: (_) async {},
        );
        await tester.runAsync(sessions.restore);
        final account = _Account();
        late
            ? account.fails = AccountCallErrorKind.network
            : account.answers = Completer<void>();
        final (w, phone) = await moved(tester,
            withKey: withKey, account: account, sessions: sessions);
        final directory =
            phone.container.read(accountsDirectoryProvider.notifier);
        await tester.runAsync(() async {
          await w.db.doc('users/$uidB/bands/acc_b').set(
              {'name': 'Second Act', 'createdAtMs': 1});
          await phone.local.noteStripeKeyBand(uidB, 'acc_b');
          await phone.secure.writeDeviceKey('acc_b', other);
          await directory.upsert(AppAccount(
              id: uidB,
              name: 'B',
              kind: guest ? AccountKind.anonymous : AccountKind.google));
        });
        Future<void> openB() async {
          await directory.setActive(uidB);
          await pumpEventQueue();
        }

        await open(tester, phone, const SecurityScreen());
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(account.asked, 1);
        if (late) {
          w.stripe.onWrite = () async {
            w.stripe.onWrite = null;
            await openB();
          };
          await tester.runAsync(() async {
            await w.bandDoc().delete();
            await w.db.doc('users/${StripeWorld.uid}').delete();
            await pumpEventQueue();
          });
        } else {
          await tester.runAsync(openB);
          account.answers!.complete();
        }
        await settle(tester);

        // What stays at Stripe is still said.
        expect(cleanUp, withKey ? findsNothing : findsOneWidget);
        if (!withKey) {
          await tester.tap(find.text('Everything is done'));
          await settle(tester);
        }
        // A is gone, with its session, its key and what it had at Stripe.
        expect(sessions.liveUids, [uidB]);
        expect(slots.keys, [uidB]);
        expect(await phone.key, isNull);
        expect(w.stripe.links.values.single['active'], !withKey);
        expect(w.stripe.endpoints, withKey ? isEmpty : hasLength(1));
        expect(phone.local.readStripeLeftovers(), isEmpty);
        // The message would read as if B were gone.
        expect(find.text('Your account and everything in it are gone.'),
            findsNothing);
        // B is as it was.
        final now = phone.container.read(accountsDirectoryProvider);
        expect(now.activeAccountId, uidB);
        expect(now.contains(StripeWorld.uid), isFalse);
        expect(phone.container.read(authControllerProvider).user?.uid, uidB);
        expect(phone.app.accountId, 'acc_b');
        expect(await phone.secure.readDeviceKey('acc_b'), other);
        // Nor does the profile chooser wait for the next account.
        await tester.runAsync(() async {
          await directory.setActive(kLocalAccountId);
          await pumpEventQueue();
        });
        expect(phone.app.accountId, kTestAccountId);
      });
    }
  }

  testWidgets('8. after a lost answer the profile chooser opens, also when the '
      'session takes a moment to close', (tester) async {
    var slots = {StripeWorld.uid: 'acct_slot_0'};
    final closes = Completer<void>();
    final sessions = AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (_) async => SessionHandles(
          auth: MockFirebaseAuth(
              signedIn: true, mockUser: MockUser(uid: StripeWorld.uid))),
      closeApp: (_) => closes.future,
    );
    await tester.runAsync(sessions.restore);
    final account = _Account()..fails = AccountCallErrorKind.network;
    final (w, phone) = await moved(tester,
        withKey: true, account: account, sessions: sessions);
    await open(tester, phone, const SecurityScreen());
    await deleteAccount(tester);
    await tester.runAsync(() async {
      await w.bandDoc().delete();
      await w.db.doc('users/${StripeWorld.uid}').delete();
      await pumpEventQueue();
    });
    await settle(tester);
    closes.complete();
    await settle(tester);

    expect(phone.container.read(accountsDirectoryProvider).activeAccountId,
        kLocalAccountId);
    expect(phone.app.accounts.map((band) => band.id), [kTestAccountId]);
    expect(phone.app.accountId, isEmpty);
    expect(find.text('Your account and everything in it are gone.'),
        findsOneWidget);
  });

  /// [twoBands], but Stripe is connected to neither.
  Future<(StripeWorld, StripeDevice, FakeCallables)> twoNewBands() async {
    final w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    await w.addBand(id: 'acc_two', name: 'Two');
    final pages = FakeCallables();
    final phone = await w.device(also: [
      relayClientProvider.overrideWithValue(fakeRelayClient(pages)),
    ]);
    for (final id in ['acc_two', StripeWorld.band]) {
      await phone.secure.writeRelaySecret(id, 'secret');
      await phone.container.read(accountDataRepositoryProvider).saveRelayJar(
          id,
          RelayJar(
              jarId: 'jar_$id',
              tipUrl: 'https://tip.live.tips/t/$id',
              artistName: id,
              currency: 'eur',
              createdAtMs: 1));
    }
    await phone.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await pumpEventQueue();
    pages.calls.clear();
    return (w, phone, pages);
  }

  test('9. a key pasted while the queue is busy goes to its own band',
      () async {
    final (w, phone, _) = await twoNewBands();
    final app = phone.container.read(appStateProvider.notifier);
    final before = await w.bandData('acc_two');
    final waiting = phone.stripe.check();
    final done = phone.stripe
        .connect(key, draft: StripeDevice.draft)
        .then<Object?>((_) => null, onError: (Object e) => e);
    await app.switchAccount('acc_two');
    await waiting;
    await done;
    await pumpEventQueue();
    expect(phone.app.accountId, 'acc_two');
    expect(phone.app.hasStripe, isFalse);
    expect(await w.bandData('acc_two'), before);
    expect(await phone.secure.readDeviceKey('acc_two'), isNull);
    expect(await phone.secure.readPendingKey('acc_two'), isNull);

    // The rest follows when the artist comes back to the band.
    await app.switchAccount(StripeWorld.band);
    expect(await phone.stripe.check(), isTrue);
    await pumpEventQueue();
    expect(await phone.key, key);
    expect(phone.app.hasStripe, isTrue);
  });

  test('9. a key pasted before another account was opened goes nowhere',
      () async {
    final (w, phone, _) = await twoNewBands();
    final waiting = phone.stripe.check();
    final done = expectLater(
        phone.stripe.connect(key, draft: StripeDevice.draft),
        throwsA(isA<StripeConnectException>()));
    await phone.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    await waiting;
    await done;
    expect(w.stripe.writes, isEmpty);
    expect(phone.secure.values.values, isNot(contains(key)));
  });

  test('9. removing the key: another band opened meanwhile keeps its own',
      () async {
    final (_, phone, _) = await twoBands();
    final waiting = phone.stripe.check();
    final done = phone.stripe.removeKey();
    await phone.container
        .read(appStateProvider.notifier)
        .switchAccount('acc_two');
    await waiting;
    await done;
    expect(await phone.key, isNull);
    expect(await phone.secure.readDeviceKey('acc_two'), key);
    expect(phone.app.apiKey, key);
  });

  test('10. another band opened late while connecting: the tip page of each '
      'band keeps its own link', () async {
    var late = 0;
    // The other band opens at each moment the new key is read, one by one.
    for (var moment = 1; moment <= 8; moment++) {
      final (_, phone, pages) = await twoNewBands();
      var reads = 0;
      phone.secure.onReadDeviceKey = (bandId) async {
        if (bandId != StripeWorld.band ||
            await phone.secure.readPendingKey(bandId) == null ||
            ++reads != moment) {
          return;
        }
        await phone.container
            .read(appStateProvider.notifier)
            .switchAccount('acc_two');
      };
      try {
        await phone.stripe.connect(key, draft: StripeDevice.draft);
      } on StripeConnectException {
        // Too early: finished when the band is opened again.
      }
      await pumpEventQueue();
      for (final call in pages.calls) {
        expect(call.args['jarId'], 'jar_${StripeWorld.band}',
            reason: 'moment $moment');
      }
      if (phone.app.accountId == 'acc_two' && pages.calls.isNotEmpty) late++;
      phone.container.dispose();
    }
    expect(late, isPositive, reason: 'the link went out with the other open');
  });

  testWidgets('10. without an account: another profile opened while Stripe is '
      'asked is not touched', (tester) async {
    final w = StripeWorld()..stripe.allow(key);
    late LocalStore local;
    late FakeSecureStore secure;
    late ProviderContainer container;
    await tester.runAsync(() async {
      local = await seededStore(accountId: 'acc_a', bandName: 'A');
      await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
        BandAccount(id: 'acc_a', name: 'A', createdAtMs: 0),
        BandAccount(id: 'acc_b', name: 'B', createdAtMs: 1),
      ], activeId: 'acc_a'));
      secure = FakeSecureStore();
      for (final id in ['acc_a', 'acc_b']) {
        w.stripe.links['plink_$id'] = {'account': 'A', 'active': true};
        await local.saveTipJar(id, w.jar('plink_$id'));
        await secure.writeApiKey(id, key);
      }
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(key),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
      ]);
      container.listen(appStateProvider, (_, _) {});
      await pumpEventQueue();
    });
    addTearDown(container.dispose);
    final go = Completer<void>();
    w.stripe.onWrite = () => go.future;
    await open(tester, StripeDevice(container, local, secure),
        const StripeKeyScreen());
    await tester.tap(find.textContaining('Disconnect').last);
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.runAsync(() async {
      await container.read(appStateProvider.notifier).switchAccount('acc_b');
      go.complete();
      await pumpEventQueue();
    });
    await settle(tester);
    expect(container.read(appStateProvider).accountId, 'acc_b');
    expect(container.read(appStateProvider).tipJar?.paymentLinkId,
        'plink_acc_b');
    expect(local.readTipJar('acc_b'), isNotNull);
    expect(await secure.readApiKey('acc_b'), key);
    expect(local.readTipJar('acc_a'), isNull);
    expect(await secure.readApiKey('acc_a'), isNull);
  });

  testWidgets('a list of the version before: the links are named as Stripe '
      'lists them, with the songs only when there are some', (tester) async {
    final w = StripeWorld();
    late StripeDevice phone;
    await tester.runAsync(() async => phone = await w.device());
    await start(tester, phone);
    unawaited(showStripeLeftovers(tester.element(find.text('open')), const [
      KeptLeftovers(
          'plink_1',
          StripeLeftovers(
              bandName: 'Profile', pageName: 'The Page', links: true),
          uid: null),
      KeptLeftovers(
          'plink_2', StripeLeftovers(bandName: 'Two', links: true, songs: 2),
          uid: null),
    ]));
    await settle(tester);
    expect(find.text('Tips — The Page'), findsOneWidget);
    expect(find.text('Tips — Two'), findsOneWidget);
    expect(find.text('Song links: 2'), findsOneWidget);
    expect(find.text('Song links: 0'), findsNothing);
  });

  for (final guest in [false, true]) {
    testWidgets(
        'questions about the key: the help says what it may do, '
        '${guest ? 'without' : 'with'} the reports to live.tips',
        (tester) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        if (!guest) await w.addBand();
        phone = await w.device(guest: guest);
      });
      await open(tester, phone, const StripeStepsScreen());
      await tester.tap(find.text('Questions about the key?'));
      await settle(tester);
      expect(find.text('About the key'), findsOneWidget);
      expect(
          find.text('Move your money, make refunds, or see your balance and '
              'payouts.'),
          findsOneWidget);
      expect(find.textContaining('tell live.tips about your payments'),
          guest ? findsNothing : findsOneWidget);
    });
  }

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
    await tester.tap(find.widgetWithText(LtPrimaryButton, 'Connect'));
    await settle(tester);
    expect(
        find.text('This key does not allow everything the app needs. Create a '
            "new one, and change nothing on Stripe's page."),
        findsOneWidget);
    // Only what is missing, in the words of Stripe's own form.
    expect(find.text("Missing, in Stripe's words"), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Payment Links'), findsNothing);
    final create = find.text('Create a new key in Stripe');
    expect(
        tester.getCenter(create).dy,
        lessThan(
            tester.getCenter(find.text("Missing, in Stripe's words")).dy));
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
        home: const StripeStepsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    for (final id in ['onboarding.connect.title', 'settings.stripe_key.open_form']) {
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

  /// How the call ends for the app. What the server did is another matter.
  AccountCallErrorKind? fails;
  bool hangs = false;
  Completer<void>? answers;
  int asked = 0;

  @override
  Future<List<String>> deleteAccount() async {
    asked++;
    if (hangs) await Completer<void>().future;
    await answers?.future;
    if (fails case final kind?) throw AccountCallError(kind);
    return stranded;
  }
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

class _Unfinished extends LinkCodeService {
  @override
  Future<RevokedSessions> revokeAllOtherDevices(String currentDeviceId,
          {List<SignInMethod> keep = const [],
          List<SignInMethod> remove = const []}) async =>
      const RevokedSessions(revokedCount: 0, token: 'token', unfinished: true);
}
