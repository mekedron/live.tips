import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/migrations.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/onboarding/method_select_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/settings/scan_device_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/venue/venue_code_entry.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';
import 'package:live_tips/widgets/code_scanner.dart';
import 'package:mobile_scanner/mobile_scanner.dart' show MobileScannerPlatform;

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
import 'stripe_key_transfer_screens_test.dart' show FakeCamera;
import 'stripe_world.dart';

/// What a device does about an account, or a profile, that was deleted on
/// another one. Its Stripe key may be the artist's only one: it goes when the
/// server says that the account is gone, and stays after everything else.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uid = StripeWorld.uid;
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  final gone = find.text('Your account and everything in it are gone.');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      for (var j = 0; j < 4; j++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }
  }

  /// The app as app.dart nests it, as far as this is about it.
  Future<void> start(WidgetTester tester, StripeDevice device,
      {Widget page = const LiveScreen()}) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The guard's heartbeat ends with it.
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: DeviceSessionGuard(
          child: StripeKeyGuard(
            child: StripeLeftoversHost(
              child: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => page)),
                    child: const Text('home'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(tester);
  }

  /// An account with one band, whose key this device has.
  Future<(StripeWorld, StripeDevice)> connected(WidgetTester tester,
      {EndableSession Function(StripeWorld)? through,
      List<Override> Function(StripeWorld)? also}) async {
    final w = StripeWorld()..stripe.allow(key);
    w.exists[uid] = true;
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(
          through: through?.call(w),
          also: [
            stageCapabilityProvider.overrideWithValue(false),
            ...?also?.call(w),
          ]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    expect(await phone.key, key);
    return (w, phone);
  }

  Future<StripeDevice> restart(
      WidgetTester tester, StripeWorld w, StripeDevice device,
      {bool signedIn = true, EndableSession? through}) async {
    await tester.pumpWidget(const SizedBox());
    late StripeDevice again;
    await tester.runAsync(() async {
      again = await w.device(
          restarts: device, signedIn: signedIn, through: through);
      // The helper writes the entry of the device, which a start does not.
      if (w.exists[uid] == false) {
        await w.db.doc('users/$uid/devices/phone').delete();
      }
    });
    await start(tester, again);
    return again;
  }

  /// All documents of the account go, as the server removes them.
  Future<void> erase(StripeWorld w) async {
    for (final path in ['bands', 'devices', 'settings', 'live']) {
      for (final doc
          in (await w.db.collection('users/$uid/$path').get()).docs) {
        await doc.reference.delete();
      }
    }
    await w.db.doc('users/$uid').delete();
    await pumpEventQueue();
  }

  /// The deletion on another device. The sign-in goes last.
  Future<void> deleteElsewhere(WidgetTester tester, StripeWorld w) async {
    await tester.runAsync(() => erase(w));
    w.exists[uid] = false;
  }

  bool known(StripeDevice device, [String id = uid]) =>
      device.container.read(accountsDirectoryProvider).contains(id);

  /// The fake keeps an empty shell of every document that was deleted.
  Iterable<Object?> values(Object? node) => switch (node) {
        Map() => node.values.expand(values),
        List() => node.expand(values),
        _ => [node],
      };

  Future<void> expectLeft(
      WidgetTester tester, StripeWorld w, StripeDevice device) async {
    expect(known(device), isFalse);
    expect(device.container.read(authControllerProvider).user, isNull);
    expect(await device.key, isNull);
    expect(device.local.readStripeKeyAccounts(), isEmpty);
    // And later nothing of it comes back, neither here nor there.
    await tester.pump(const Duration(minutes: 11));
    await settle(tester);
    expect(values(jsonDecode(w.db.dump())), isEmpty);
  }

  List<String> ownProfiles(StripeDevice device) => [
        for (final band in device.local.readAccountsRegistry()!.accounts)
          band.id,
      ];

  Future<void> expectStays(StripeDevice device) async {
    expect(gone, findsNothing);
    expect(known(device), isTrue);
    expect(await device.key, key);
    expect(device.local.readStripeKeyBands(uid), [band]);
  }

  group('the account was deleted on another device', () {
    testWidgets('while this one is open', (tester) async {
      final (w, phone) = await connected(tester);
      await start(tester, phone);
      await expectStays(phone);
      await deleteElsewhere(tester, w);
      await settle(tester);
      expect(gone, findsOneWidget);
      await expectLeft(tester, w, phone);
    });

    testWidgets('and its sign-in goes a moment after the rest',
        (tester) async {
      final (w, phone) = await connected(tester);
      await start(tester, phone);
      await tester.runAsync(() => erase(w));
      await tester.pump(const Duration(seconds: 1));
      await expectStays(phone);
      w.exists[uid] = false;
      await tester.pump(const Duration(seconds: 15));
      await settle(tester);
      expect(gone, findsOneWidget);
      expect(await phone.key, isNull);
    });

    for (final signedIn in [true, false]) {
      testWidgets(
          'while this one is closed, session ${signedIn ? 'alive' : 'dead'}',
          (tester) async {
        final (w, phone) = await connected(tester);
        await deleteElsewhere(tester, w);
        final again = await restart(tester, w, phone, signedIn: signedIn);
        expect(gone, findsOneWidget);
        await expectLeft(tester, w, again);
      });
    }

    testWidgets('while this one is offline: it leaves once it is back',
        (tester) async {
      final (w, phone) = await connected(tester);
      w.exists.remove(uid);
      await start(tester, phone);
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      await expectStays(phone);
      // A look picked meanwhile, which the server does not have.
      await phone.local.saveHeldSettings(
          uid, (from: const AppSettings(), to: const AppSettings()));

      await deleteElsewhere(tester, w);
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      expect(gone, findsOneWidget);
      await expectLeft(tester, w, phone);
      expect(phone.local.readHeldSettings(uid), isNull);
    });

    testWidgets('during a set: the stage closes, and only the message is left',
        (tester) async {
      mockWakelock();
      final (w, phone) = await connected(tester);
      await start(tester, phone);
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() => set.start(goalMinor: 1000));
      await tester.tap(find.text('home'));
      await settle(tester);
      expect(find.byType(LiveScreen), findsOneWidget);

      await tester.runAsync(() async {
        for (final doc
            in (await w.db.collection('users/$uid/bands/$band/sessions').get())
                .docs) {
          await doc.reference.delete();
        }
      });
      await deleteElsewhere(tester, w);
      await settle(tester);
      expect(phone.container.read(liveSessionProvider), isNull);
      expect(find.byType(LiveScreen), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(gone, findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await expectLeft(tester, w, phone);
    });

    testWidgets('while another one is open here: only its own key goes',
        (tester) async {
      final (w, phone) = await connected(tester);
      w.exists['uid_other'] = false;
      await phone.container.read(accountsDirectoryProvider.notifier).upsert(
          const AppAccount(
              id: 'uid_other', name: 'Ana', kind: AccountKind.google));
      await phone.local.noteStripeKeyBand('uid_other', 'band_other');
      phone.secure.values['${SecureStore.kDeviceKeyBase}_band_other'] = key;
      await start(tester, phone);
      expect(known(phone, 'uid_other'), isFalse);
      expect(await phone.secure.readDeviceKey('band_other'), isNull);
      // It says nothing about the open one.
      await expectStays(phone);
    });

    testWidgets('and only its key is left here', (tester) async {
      final (w, phone) = await connected(tester);
      w.exists['uid_other'] = false;
      await phone.local.noteStripeKeyBand('uid_other', 'band_other');
      phone.secure.values['${SecureStore.kDeviceKeyBase}_band_other'] = key;
      await start(tester, phone);
      expect(await phone.secure.readDeviceKey('band_other'), isNull);
      expect(phone.local.readStripeKeyAccounts(), {uid});
      await expectStays(phone);
    });

    testWidgets('the profile without an account keeps its bands and keys',
        (tester) async {
      final (w, phone) = await connected(tester);
      const own = '${SecureStore.kDeviceKeyBase}_$kTestAccountId';
      phone.secure.values[own] = fakeKey('mine');
      await deleteElsewhere(tester, w);
      final again = await restart(tester, w, phone, signedIn: false);
      expect(again.secure.values, {own: fakeKey('mine')});
      expect(again.local.readAccountsRegistry()!.accounts.single.id,
          kTestAccountId);
      expect(known(again), isFalse);
    });
  });

  group('the artist signed this device out from another one', () {
    final notice = find.textContaining('This device was signed out');
    late EndableSession session;

    Future<(StripeWorld, StripeDevice)> signedIn(WidgetTester tester) =>
        connected(tester,
            through: (w) => session = EndableSession(w.db));

    Future<void> mark(StripeWorld w, [String device = 'phone']) =>
        w.db.doc('users/$uid/devices/$device').update({'revoked': true});

    /// "Revoke" marks the entry of the device. "Sign out everywhere else" ends
    /// its session, too, so that it never gets to see the mark.
    final ways = <String, Future<void> Function(StripeWorld)>{
      '"Revoke"': mark,
      '"Sign out everywhere else"': (w) async {
        session.end();
        await mark(w);
      },
    };

    /// It is out, its keys are gone, and the account itself is untouched.
    Future<void> expectOut(StripeWorld w, StripeDevice device) async {
      expect(known(device), isFalse);
      expect(device.container.read(authControllerProvider).user, isNull);
      expect(device.secure.values, isEmpty);
      expect(device.local.readStripeKeyAccounts(), isEmpty);
      expect(gone, findsNothing);
      expect((await w.bandData())['stripeConnection'], isNotNull);
      expect((await w.db.doc('users/$uid').get()).exists, isTrue);
    }

    for (final MapEntry(key: way, value: signOut) in ways.entries) {
      testWidgets('$way, while this one is open', (tester) async {
        final (w, phone) = await signedIn(tester);
        await start(tester, phone);
        await expectStays(phone);
        await tester.runAsync(() => signOut(w));
        await settle(tester);
        expect(notice, findsOneWidget);
        await expectOut(w, phone);
      });

      for (final alive in [true, false]) {
        testWidgets(
            '$way, while this one is closed, session '
            '${alive ? 'there' : 'gone'}', (tester) async {
          final (w, phone) = await signedIn(tester);
          await tester.runAsync(() => signOut(w));
          final again = await restart(tester, w, phone,
              signedIn: alive, through: session);
          expect(notice, findsOneWidget);
          await expectOut(w, again);
        });
      }

      testWidgets('$way, during a set: it is over, and the stage closes',
          (tester) async {
        mockWakelock();
        final (w, phone) = await signedIn(tester);
        await start(tester, phone);
        final set = phone.container.read(liveSessionProvider.notifier);
        await tester.runAsync(() => set.start(goalMinor: 1000));
        await tester.tap(find.text('home'));
        await settle(tester);
        expect(find.byType(LiveScreen), findsOneWidget);
        await tester.runAsync(() => signOut(w));
        await settle(tester);
        expect(phone.container.read(liveSessionProvider), isNull);
        expect(find.byType(LiveScreen), findsNothing);
        expect(notice, findsOneWidget);
        await expectOut(w, phone);
        final sets = await w.db
            .collection('users/$uid/bands/$band/sessions')
            .get();
        expect(sets.docs.single.data()['endedAt'],
            session.failing ? isNull : isNotNull);
      });

      testWidgets('$way, while another account is open here: that one stays',
          (tester) async {
        mockWakelock();
        final (w, phone) = await signedIn(tester);
        w.exists['uid_other'] = true;
        await w.db
            .doc('users/uid_other/devices/phone')
            .set({'revoked': true});
        await phone.container.read(accountsDirectoryProvider.notifier).upsert(
            const AppAccount(
                id: 'uid_other', name: 'Ana', kind: AccountKind.google));
        await phone.local.noteStripeKeyBand('uid_other', 'band_other');
        phone.secure.values['${SecureStore.kDeviceKeyBase}_band_other'] = key;
        final set = phone.container.read(liveSessionProvider.notifier);
        await tester.runAsync(() => set.start(goalMinor: 1000));
        await start(tester, phone);
        expect(known(phone, 'uid_other'), isFalse);
        expect(await phone.secure.readDeviceKey('band_other'), isNull);
        expect(notice, findsNothing);
        expect(phone.container.read(liveSessionProvider), isNotNull);
        await expectStays(phone);
        await tester.runAsync(set.stop);
      });
    }

    testWidgets('while this one is offline: it removes the key once it is back',
        (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      w.exists.remove(uid);
      await tester.runAsync(() => ways.values.last(w));
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
      await expectStays(phone);
      w.exists[uid] = true;
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      expect(notice, findsOneWidget);
      await expectOut(w, phone);
    });

    testWidgets('a demo set of the open account ends with it', (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      await tester.runAsync(() async {
        phone.container.read(appStateProvider.notifier).enterDemo();
        await phone.container
            .read(liveSessionProvider.notifier)
            .start(goalMinor: 1000);
      });
      expect(phone.container.read(liveSessionProvider), isNotNull);
      await tester.runAsync(() => mark(w));
      await settle(tester);
      expect(phone.container.read(liveSessionProvider), isNull);
      await expectOut(w, phone);
    });

    testWidgets('on a venue tablet the visit ends', (tester) async {
      final (w, phone) = await signedIn(tester);
      await tester.runAsync(
          () => phone.container.read(venueSessionProvider.notifier).start(uid));
      await start(tester, phone);
      await tester.runAsync(() => ways.values.last(w));
      await settle(tester);
      expect(phone.container.read(venueSessionProvider), isNull);
      await expectOut(w, phone);
    });

    testWidgets('during a set whose end is never answered: the key does not '
        'wait for it', (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() => set.start(goalMinor: 1000));
      session.silent = true;
      await tester.runAsync(() => mark(w));
      await settle(tester);
      expect(phone.secure.values, isEmpty);
      expect(known(phone), isTrue, reason: 'the set may still be saved');
      await tester.pump(const Duration(seconds: 20));
      await settle(tester);
      expect(phone.container.read(liveSessionProvider), isNull);
      expect(notice, findsOneWidget);
      await expectOut(w, phone);
    });

    testWidgets('during a set whose end is answered late: a new set goes on',
        (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() => set.start(goalMinor: 1000));
      session.silent = true;
      await tester.runAsync(() => mark(w));
      await settle(tester);
      await tester.pump(const Duration(seconds: 20));
      await settle(tester);
      await expectOut(w, phone);
      await tester.runAsync(() async {
        phone.container.read(appStateProvider.notifier).enterDemo();
        await set.start(goalMinor: 500);
        session.answered.complete();
      });
      await settle(tester);
      expect(phone.container.read(liveSessionProvider)?.session.goalMinor, 500);
      await tester.runAsync(set.stop);
      expect(phone.container.read(liveSessionProvider), isNull);
    });

    testWidgets('with its key storage locked: the next start removes the key',
        (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      phone.secure.failing = true;
      await tester.runAsync(() => ways.values.last(w));
      await settle(tester);
      phone.secure.failing = false;
      expect(known(phone), isFalse);
      expect(await phone.key, key);
      await migrateKeychainIfNeeded(
          phone.local, phone.secure, phone.local.readAccountsRegistry()!);
      expect(phone.secure.values, isEmpty);
    });

    testWidgets('the one that did it keeps its key, also while its own session '
        'is replaced', (tester) async {
      final (w, phone) = await signedIn(tester);
      await start(tester, phone);
      session.end();
      await tester.runAsync(() async {
        await w.db.doc('users/$uid/devices/tablet').set({'revoked': false});
        await mark(w, 'tablet');
      });
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
      await expectStays(phone);
      session.resume();
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      expect(notice, findsNothing);
      await expectStays(phone);
      // And it still hears when it is its turn.
      await tester.runAsync(() => mark(w));
      await settle(tester);
      expect(notice, findsOneWidget);
      await expectOut(w, phone);
    });

    testWidgets('a key the profile without an account has, too, stays with '
        'that one', (tester) async {
      final (w, phone) = await signedIn(tester);
      const own = kTestAccountId;
      await phone.local.noteStripeKeyBand(uid, own);
      phone.secure.values['${SecureStore.kDeviceKeyBase}_$own'] = key;
      await start(tester, phone);
      await tester.runAsync(() => mark(w));
      await settle(tester);
      expect(known(phone), isFalse);
      expect(phone.secure.values, {'${SecureStore.kApiKeyBase}_$own': key});
      expect(ownProfiles(phone), [own]);
    });

    group('and they have signed in on it again since:', () {
      final asked = <String>[];
      Object? answer = true;
      setUp(() {
        asked.clear();
        answer = true;
      });

      /// The server takes the mark away with its yes. Null: it says nothing.
      Override server(StripeWorld w) =>
          mayStayProvider.overrideWithValue((uid) async {
            asked.add(uid);
            switch (answer) {
              case true:
                await w.db
                    .doc('users/$uid/devices/phone')
                    .update({'revoked': false});
                return true;
              case false:
                return false;
              case null:
                return Completer<bool>().future;
              case final error:
                throw error;
            }
          });

      Future<(StripeWorld, StripeDevice)> signedInAgain(WidgetTester tester) =>
          connected(tester,
              through: (w) => session = EndableSession(w.db),
              also: (w) => [server(w)]);

      /// It stays, without any of its keys, and says so to the others.
      Future<void> expectIn(StripeWorld w, StripeDevice device) async {
        expect(notice, findsNothing);
        expect(find.byType(MaterialBanner), findsNothing);
        expect(known(device), isTrue);
        expect(device.container.read(authControllerProvider).user?.uid, uid);
        expect(device.container.read(accountsDirectoryProvider).activeAccountId,
            uid);
        expect(device.secure.values, isEmpty);
        expect(device.local.readStripeKeyAccounts(), isEmpty);
        final entry =
            (await w.db.doc('users/$uid/devices/phone').get()).data()!;
        expect(entry['revoked'], isFalse);
        expect(entry['stripeKeyBands'], isEmpty);
        expect(asked, [uid]);
        expect((await w.bandData())['stripeConnection'], isNotNull);
      }

      testWidgets('it stays, only its keys go, also a half-connected one',
          (tester) async {
        final (w, phone) = await signedInAgain(tester);
        await start(tester, phone);
        await tester.runAsync(() async {
          await phone.secure.writePendingKey(band, key);
          await phone.local.saveActiveCloudBand(uid, band);
          await phone.container
              .read(liveSessionProvider.notifier)
              .start(goalMinor: 1000);
          await mark(w);
        });
        // Not for a moment.
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 100));
          expect(notice, findsNothing);
        }
        await settle(tester);
        await expectIn(w, phone);
        expect(phone.local.readActiveCloudBand(uid), band);
        final set = phone.container.read(liveSessionProvider);
        expect(set?.session.endedAt, isNull);
        expect(set?.session.goalMinor, 1000);
        await tester.runAsync(
            phone.container.read(liveSessionProvider.notifier).stop);

        // It still hears when it is its turn.
        answer = false;
        await tester.runAsync(() => mark(w));
        await settle(tester);
        expect(notice, findsOneWidget);
        await expectOut(w, phone);
      });

      for (final again in [false, true]) {
        testWidgets(
            'marked again before the app saw the mark go: it is asked once '
            'more, and ${again ? 'stays' : 'leaves'}', (tester) async {
          late StripeWorld world;
          final (w, phone) = await connected(tester,
              through: (w) => session = EndableSession(w.db),
              also: (w) => [
                    mayStayProvider.overrideWithValue((uid) async {
                      asked.add(uid);
                      final first = asked.length == 1;
                      if (!first && !again) return false;
                      session.deaf = first;
                      await world.db
                          .doc('users/$uid/devices/phone')
                          .update({'revoked': false});
                      await pumpEventQueue();
                      session.deaf = false;
                      if (first) await mark(world);
                      return true;
                    }),
                  ]);
          world = w;
          await start(tester, phone);
          await tester.runAsync(() => mark(w));
          await settle(tester);
          expect(asked, [uid, uid]);
          await tester.pump(const Duration(minutes: 20));
          await settle(tester);
          expect(asked, [uid, uid], reason: 'it does not go on asking');
          if (again) {
            expect(notice, findsNothing);
            expect(known(phone), isTrue);
            expect(phone.secure.values, isEmpty);
          } else {
            expect(notice, findsOneWidget);
            await expectOut(w, phone);
          }
        });
      }

      testWidgets('it stays when only the hourly question finds it',
          (tester) async {
        final (w, phone) = await signedInAgain(tester);
        await tester.runAsync(() => mark(w));
        await tester.runAsync(
            () => phone.container.read(deletedAccountsProvider).look());
        await start(tester, phone);
        await expectIn(w, phone);
      });

      testWidgets('a key the profile without an account has, too, stays with '
          'that one', (tester) async {
        final (w, phone) = await signedInAgain(tester);
        const own = kTestAccountId;
        await phone.local.noteStripeKeyBand(uid, own);
        phone.secure.values['${SecureStore.kDeviceKeyBase}_$own'] = key;
        await start(tester, phone);
        await tester.runAsync(() => mark(w));
        await settle(tester);
        expect(known(phone), isTrue);
        expect(phone.secure.values, {'${SecureStore.kApiKeyBase}_$own': key});
        expect(phone.local.readStripeKeyAccounts(), isEmpty);
        expect(ownProfiles(phone), [own]);
      });

      for (final (name, value) in [
        ('no', false),
        ('an error', StateError('offline')),
        ('nothing for 10 seconds', null),
      ]) {
        testWidgets('the server says $name: signed out', (tester) async {
          final (w, phone) = await signedInAgain(tester);
          answer = value;
          await start(tester, phone);
          await tester.runAsync(() => mark(w));
          await settle(tester);
          if (value == null) {
            expect(phone.secure.values, isEmpty, reason: 'the keys go first');
            expect(known(phone), isTrue);
            await tester.pump(const Duration(seconds: 10));
            await settle(tester);
          }
          expect(asked, [uid]);
          expect(notice, findsOneWidget);
          await expectOut(w, phone);
        });
      }

      testWidgets('without a session there is no question', (tester) async {
        final (w, phone) = await signedInAgain(tester);
        await tester.runAsync(() => mark(w));
        final again = (await tester.runAsync(() => w.device(
            restarts: phone,
            signedIn: false,
            through: session,
            also: [server(w)])))!;
        await start(tester, again);
        expect(asked, isEmpty);
        expect(notice, findsOneWidget);
        await expectOut(w, again);
      });

      testWidgets('with its key storage locked there is no question',
          (tester) async {
        final (w, phone) = await signedInAgain(tester);
        await start(tester, phone);
        phone.secure.failing = true;
        await tester.runAsync(() => mark(w));
        await settle(tester);
        expect(asked, isEmpty);
        expect(known(phone), isFalse);
        expect(notice, findsOneWidget);
      });
    });

    group('and lets it in again with a code:', () {
      for (final (name, page) in [
        ('"Add device"', const ScanDeviceScreen() as Widget),
        (
          'a venue tablet',
          Scaffold(
              body: SingleChildScrollView(
                  child: VenueCodeEntry(onToken: (_) async => null)))
        ),
      ]) {
        for (final (answer, outcome) in [
          ('signed out', 'the old key goes before the code is used'),
          ('nothing', 'the code is not used'),
          ('not signed out', 'the key stays'),
        ]) {
          testWidgets('$name, the server says $answer: $outcome',
              (tester) async {
            final (w, phone) = await signedIn(tester);
            MobileScannerPlatform.instance = FakeCamera();
            // It has not asked yet.
            if (answer == 'signed out') await tester.runAsync(() => mark(w));
            if (answer == 'nothing') w.exists.remove(uid);
            String? keyAtUse = 'not used';
            final again = (await tester.runAsync(() => w.device(
                    restarts: phone,
                    signedIn: false,
                    through: session,
                    also: [
                      scannerAvailableProvider.overrideWithValue(false),
                      describeDeviceProvider.overrideWithValue(() async =>
                          const DeviceDescription(
                              name: 'Phone', platform: 'ios')),
                      linkCodeServiceProvider.overrideWith((ref) {
                        // It speaks through the open account, and is of no
                        // use after that one was left.
                        ref.watch(accountsDirectoryProvider
                            .select((directory) => directory.activeAccountId));
                        var works = true;
                        ref.onDispose(() => works = false);
                        final store = ref.read(secureStoreProvider);
                        return _Codes(() async {
                          if (works) keyAtUse = await store.readDeviceKey(band);
                        });
                      }),
                    ])))!;
            tester.view.physicalSize = const Size(1200, 2400);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(UncontrolledProviderScope(
              container: again.container,
              child: MaterialApp(
                localizationsDelegates: kTestL10nDelegates,
                theme: buildLightTheme(),
                home: page,
              ),
            ));
            await settle(tester);
            if (find.byType(TextField).evaluate().isEmpty) {
              await tester.tap(find.byType(TextButton).last);
              await settle(tester);
            }
            await tester.enterText(find.byType(TextField).first, 'A' * 22);
            await tester.tap(find.text('Continue'));
            await settle(tester);
            expect(keyAtUse, switch (answer) {
              'signed out' => isNull,
              'nothing' => 'not used',
              _ => key,
            });
            expect(await again.key, answer == 'signed out' ? isNull : key);
            await tester.pumpWidget(const SizedBox());
          });
        }
      }
    });
  });

  group('a profile that this device has twice', () {
    const own = kTestAccountId;
    const ownKey = '${SecureStore.kApiKeyBase}_$own';
    const accountKey = '${SecureStore.kDeviceKeyBase}_$own';

    /// In the account and in the profile without an account, after an upload
    /// that did not finish.
    Future<(StripeWorld, StripeDevice)> twice(WidgetTester tester) async {
      final (w, phone) = await connected(tester);
      await tester.runAsync(() async {
        await w.addBand(id: own, name: 'Mine');
        await phone.local.noteStripeKeyBand(uid, own);
        await pumpEventQueue();
      });
      phone.secure.values[accountKey] = key;
      await phone.local.saveTipJar(own, w.jar('plink_mine'));
      return (w, phone);
    }

    testWidgets('keeps its key after "Sign out"', (tester) async {
      final (_, phone) = await twice(tester);
      await tester.runAsync(() => phone.container.read(signOutProvider)());
      expect(phone.secure.values, {ownKey: key});
      expect(ownProfiles(phone), [own]);
      expect(known(phone), isFalse);
    });

    testWidgets('keeps its key when it is deleted from the account here',
        (tester) async {
      final (_, phone) = await twice(tester);
      expect(
          await tester.runAsync(() => phone.container
              .read(appStateProvider.notifier)
              .removeAccount(own)),
          isTrue);
      expect(phone.secure.values[ownKey], key);
      expect(phone.secure.values[accountKey], isNull);
      expect(ownProfiles(phone), [own]);
      expect(phone.local.readTipJar(own), isNotNull);
      await tester.runAsync(phone.stripe.forgetDeletedBands);
      expect(phone.secure.values[ownKey], key);
      await expectStays(phone);
    });
  });

  test('a new key outlives an unfinished removal of the old one', () async {
    final w = StripeWorld()..stripe.allow(key);
    await w.addBand();
    final phone = await w.device();
    await phone.local.addPendingSecretWipe(band);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await migrateKeychainIfNeeded(
        phone.local, phone.secure, phone.local.readAccountsRegistry()!);
    expect(await phone.key, key);
  });

  test('a code waits until a sign-out that is under way is over', () async {
    final w = StripeWorld();
    final end = Completer<void>();
    final phone = await w.device(also: [
      ...leavingBy((ref, uid) async {
            await ref.read(accountsDirectoryProvider.notifier).remove(uid);
            // Its session is still there.
            await end.future;
            return true;
          }),
    ]);
    final accounts = phone.container.read(deletedAccountsProvider);
    final out = accounts.signedOut(uid);
    await pumpEventQueue();
    expect(phone.container.read(accountsDirectoryProvider).contains(uid), isFalse);
    var cleared = false;
    final code = accounts.clearedForCode().then((ok) => cleared = ok);
    await pumpEventQueue();
    expect(cleared, isFalse);
    end.complete();
    await out;
    expect(await code, isTrue);
  });

  test('a failed connect does not bring back a key whose removal is not '
      'finished', () async {
    final next = fakeKey('ef01');
    final w = StripeWorld()
      ..stripe.allow(key)
      ..stripe.allow(next);
    await w.addBand();
    final phone = await w.device();
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await phone.local.addPendingSecretWipe(band);
    w.stripe.lost = 'POST';
    await expectLater(
        phone.stripe.connect(next, draft: StripeDevice.draft), throwsA(anything));
    expect(await phone.key, key);
    expect(
        await phone.container
            .read(accountDataRepositoryProvider)
            .readApiKey(band),
        isNot(key));
    await migrateKeychainIfNeeded(
        phone.local, phone.secure, phone.local.readAccountsRegistry()!);
    expect(phone.secure.values, isEmpty);
  });

  group('the key stays', () {
    testWidgets('when nobody can say, whatever is missing', (tester) async {
      final (w, phone) = await connected(tester);
      await start(tester, phone);
      w.exists.remove(uid);
      await tester.runAsync(() => erase(w));
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
      expect(gone, findsNothing);
      expect(known(phone), isTrue);
      expect(await phone.key, key);
    });

    testWidgets('when the deletion is only half done', (tester) async {
      final (w, phone) = await connected(tester);
      await start(tester, phone);
      // The bands and the devices are gone; the account and its sign-in stand,
      // and the server takes no write (firestore.rules), which here is the
      // missing entry of this device.
      await tester.runAsync(() async {
        await w.db.doc('users/$uid/devices/phone').delete();
        await w.bandDoc().delete();
      });
      await settle(tester);
      expect(await phone.key, key);
      expect(known(phone), isTrue);
    });

    for (final there in [true, null]) {
      testWidgets(
          'when the session ended by itself '
          '(${there == null ? 'no answer' : 'the account is there'})',
          (tester) async {
        final (w, phone) = await connected(tester);
        there == null ? w.exists.remove(uid) : w.exists[uid] = there;
        final again = await restart(tester, w, phone, signedIn: false);
        await expectStays(again);
      });
    }

    testWidgets('and an account without profiles stays open', (tester) async {
      final w = StripeWorld();
      w.exists[uid] = true;
      late StripeDevice phone;
      await tester.runAsync(() async => phone = await w.device());
      await start(tester, phone);
      await tester.pump(const Duration(hours: 2));
      await settle(tester);
      expect(gone, findsNothing);
      expect(phone.container.read(authControllerProvider).user?.uid, uid);
    });

    testWidgets('while this device itself deletes the account',
        (tester) async {
      final (w, phone) = await connected(tester);
      w.exists[uid] = false;
      final accounts = phone.container.read(deletedAccountsProvider);
      await accounts.exceptWhile(uid, accounts.look);
      expect(known(phone), isTrue);
      await tester.runAsync(accounts.look);
      expect(known(phone), isFalse);
    });
  });

  group('a page that is open', () {
    const pages = {
      'Stripe': StripeKeyScreen(),
      'Step 1 of a new profile': OnboardingDetailsScreen(createsProfile: true),
    };
    for (final MapEntry(key: name, value: page) in pages.entries) {
      testWidgets('$name: closes with the account it is about',
          (tester) async {
        final (w, phone) = await connected(tester);
        final before = ownProfiles(phone);
        await start(tester, phone, page: page);
        await tester.tap(find.text('home'));
        await settle(tester);
        expect(find.byWidget(page), findsOneWidget);
        await deleteElsewhere(tester, w);
        await settle(tester);
        expect(find.byWidget(page), findsNothing);
        expect(find.text('home'), findsOneWidget);
        expect(gone, findsOneWidget);
        expect(phone.secure.values, isEmpty);
        expect(ownProfiles(phone), before);
      });

      testWidgets('$name: stays when another account was deleted',
          (tester) async {
        final (w, phone) = await connected(tester);
        await start(tester, phone, page: page);
        await tester.tap(find.text('home'));
        await settle(tester);
        w.exists['uid_other'] = false;
        await phone.container.read(accountsDirectoryProvider.notifier).upsert(
            const AppAccount(
                id: 'uid_other', name: 'Ana', kind: AccountKind.google));
        await tester.runAsync(
            () => phone.container.read(deletedAccountsProvider).look());
        await settle(tester);
        expect(known(phone, 'uid_other'), isFalse);
        expect(find.byWidget(page), findsOneWidget);
        await expectStays(phone);
      });
    }

    testWidgets('Step 1: "Continue" as the account goes makes no profile here',
        (tester) async {
      final (w, phone) = await connected(tester);
      final before = ownProfiles(phone);
      await start(tester, phone,
          page: const OnboardingDetailsScreen(createsProfile: true));
      await tester.tap(find.text('home'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'New one');
      w.exists[uid] = false;
      await tester.tap(find.text('Continue'));
      unawaited(
          phone.container.read(deletedAccountsProvider).look(suspect: uid));
      await settle(tester);
      expect(find.byType(OnboardingDetailsScreen), findsNothing);
      expect(find.byType(MethodSelectScreen), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(ownProfiles(phone), before);
      expect(phone.app.accountId, isEmpty);
    });
  });

  test('a profile that is named as the account goes is not opened', () async {
    final phone = await StripeWorld().device();
    final creating =
        phone.container.read(appStateProvider.notifier).createFirstBand();
    await phone.container.read(accountsDirectoryProvider.notifier).remove(uid);
    expect(await creating, isNull);
    await pumpEventQueue();
    expect(ownProfiles(phone), contains(phone.app.accountId));
  });

  group('a key that is saved as the account goes', () {
    final next = fakeKey('next');

    for (final step in ['stripeHookReserve', 'stripeHookActivate']) {
      testWidgets('is not left behind, at $step', (tester) async {
        final (w, phone) = await connected(tester);
        w.stripe.allow(next);
        await tester.runAsync(() async {
          w.liveTips.before = (name) async {
            if (name != step) return;
            w.exists[uid] = false;
            await phone.container
                .read(deletedAccountsProvider)
                .look(suspect: uid);
          };
          await expectLater(
              phone.stripe.connect(next, draft: StripeDevice.draft),
              throwsA(anything));
          await pumpEventQueue();
        });
        expect(phone.secure.values, isEmpty);
        expect(phone.local.readStripeKeyAccounts(), isEmpty);
      });
    }

    testWidgets('is not left behind, between the last check and the storage',
        (tester) async {
      final (w, phone) = await connected(tester);
      w.stripe.allow(next);
      await tester.runAsync(() async {
        Future<void>? leaving;
        phone.secure.beforeWrite = (base) async {
          if (base != SecureStore.kDeviceKeyBase) return;
          leaving = phone.stripe.leaveAccount(uid);
          // The wipe is through, and the app has not left the account yet.
          for (var i = 0; i < 100 && phone.secure.values.isNotEmpty; i++) {
            await Future<void>.microtask(() {});
          }
          expect(phone.secure.values, isEmpty);
          expect(known(phone), isTrue);
        };
        await expectLater(
            phone.stripe.connect(next, draft: StripeDevice.draft),
            throwsA(anything));
        await leaving;
        await pumpEventQueue();
      });
      expect(phone.secure.values, isEmpty);
      expect(known(phone), isFalse);
    });

    testWidgets('is not taken any more once the keys are wiped',
        (tester) async {
      final w = StripeWorld()..stripe.allow(next);
      await tester.runAsync(() async {
        await w.addBand();
        final signOut = Completer<bool>();
        final phone = await w.device(also: [
          leaveAccountProvider
              .overrideWithValue((uid) => signOut.future),
        ]);
        final leaving = phone.stripe.leaveAccount(uid);
        await expectLater(
            phone.stripe.connect(next, draft: StripeDevice.draft),
            throwsA(anything));
        signOut.complete(true);
        await leaving;
        expect(phone.secure.values, isEmpty);
      });
    });

    testWidgets('and is not taken for a profile that is gone', (tester) async {
      final (w, phone) = await connected(tester);
      w.exists[uid] = false;
      await tester.runAsync(
          () => phone.container.read(deletedAccountsProvider).look());
      await expectLater(
          phone.container.read(appStateProvider.notifier).connect(
              phone.container.read(accountDataRepositoryProvider),
              phone.app.accountId,
              next),
          throwsA(isA<StripeNetworkException>()));
      expect(phone.secure.values, isEmpty);
    });
  });

  group('a profile that was uploaded, but not to the end', () {
    const own = kTestAccountId;

    /// The profile without an account, with its key, goes into account [to].
    /// Unless [done], the upload stops for good right after this profile.
    Future<void> upload(StripeWorld w, StripeDevice phone, String to,
        {bool done = false}) async {
      final run = CloudMigrator(
              local: phone.local, secure: phone.secure, db: w.db)
          .uploadLocalBands(to, onProgress: (_, finished, _) {
        if (!done && finished == 1) throw StateError('refused');
      });
      done ? await run : await expectLater(run, throwsA(anything));
    }

    Future<(StripeWorld, StripeDevice)> withOwn(WidgetTester tester) async {
      final (w, phone) = await connected(tester);
      phone.secure.values['${SecureStore.kApiKeyBase}_$own'] = key;
      return (w, phone);
    }

    /// Account [uid] opens the profile, which gives its key the new name. The
    /// copy under the old one stays; it goes here by hand, because earlier
    /// versions took it and left devices without it.
    Future<void> opened(StripeDevice phone) async {
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      await pumpEventQueue();
      expect(repo.listBands().map((b) => b.id), contains(own));
      expect(await phone.secure.readDeviceKey(own), key);
      expect(await phone.secure.readApiKey(own), key);
      await phone.secure.deleteApiKey(own);
    }

    testWidgets('and then to another account: that one keeps the key when the '
        'first is deleted', (tester) async {
      final (w, phone) = await withOwn(tester);
      w.exists['uid_first'] = false;
      await tester.runAsync(() async {
        await upload(w, phone, 'uid_first');
        await upload(w, phone, uid, done: true);
        await opened(phone);
        await phone.container.read(deletedAccountsProvider).look();
      });
      expect(phone.local.readStripeKeyAccounts(), {uid});
      expect(phone.local.readStripeKeyBands(uid), containsAll([band, own]));
      expect(await phone.secure.readDeviceKey(own), key);
    });

    testWidgets('and then to another account: that one keeps the key when the '
        'copy in the first is deleted', (tester) async {
      final (w, phone) = await withOwn(tester);
      await tester.runAsync(() async {
        await upload(w, phone, uid);
        await opened(phone);
        await upload(w, phone, 'uid_second', done: true);
        expect(phone.local.readAccountsRegistry()!.accounts, isEmpty);
        expect(phone.local.readStripeKeyBands('uid_second'), [own]);
        await w.bandDoc(own).delete();
        await pumpEventQueue();
        await phone.stripe.forgetDeletedBands();
      });
      expect(await phone.secure.readDeviceKey(own), key);
      // Once that account is gone, too, nobody uses it any more.
      w.exists['uid_second'] = false;
      await tester.runAsync(() async {
        await phone.container.read(deletedAccountsProvider).look();
        await phone.stripe.forgetDeletedBands();
      });
      expect(await phone.secure.readDeviceKey(own), isNull);
      await expectStays(phone);
    });

    testWidgets('the profile finds its key again when the copy in the account '
        'is deleted', (tester) async {
      final (w, phone) = await withOwn(tester);
      await tester.runAsync(() async {
        await upload(w, phone, uid);
        await opened(phone);
        await w.bandDoc(own).delete();
        await pumpEventQueue();
        await phone.stripe.forgetDeletedBands();
      });
      expect(await phone.secure.readApiKey(own), key);
      expect(await phone.secure.readDeviceKey(own), isNull);
      await expectStays(phone);
    });

    testWidgets('and to another account, neither to the end: both find the key '
        'when the first is deleted', (tester) async {
      final (w, phone) = await withOwn(tester);
      w.exists['uid_first'] = false;
      await tester.runAsync(() async {
        await upload(w, phone, 'uid_first');
        await upload(w, phone, uid);
        await opened(phone);
        await phone.container.read(deletedAccountsProvider).look();
      });
      expect(await phone.secure.readApiKey(own), key);
      expect(await phone.secure.readDeviceKey(own), key);
      expect(phone.local.readStripeKeyAccounts(), {uid});
    });

    for (final locked in [false, true]) {
      testWidgets(
          'the profile finds its key again when the account is deleted'
          '${locked ? ', also after a locked keychain' : ''}', (tester) async {
        final (w, phone) = await withOwn(tester);
        await tester.runAsync(() async {
          await upload(w, phone, uid);
          await opened(phone);
        });
        w.exists[uid] = false;
        final accounts = phone.container.read(deletedAccountsProvider);
        phone.secure.failing = locked;
        await tester.runAsync(accounts.look);
        phone.secure.failing = false;
        if (locked) await tester.runAsync(accounts.look);
        expect(known(phone), isFalse);
        expect(phone.local.readStripeKeyAccounts(), isEmpty);
        expect(await phone.secure.readDeviceKey(own), isNull);
        await tester.runAsync(() async {
          await phone.container
              .read(appStateProvider.notifier)
              .switchAccount(own);
          await pumpEventQueue();
        });
        expect(phone.app.accountId, own);
        expect(phone.app.apiKey, key);
      });
    }
  });

  test('an account that is there is asked about once an hour', () async {
    final w = StripeWorld();
    var asked = 0;
    AccountStanding? answer = AccountStanding.stands;
    var now = DateTime(2026, 12, 27, 20);
    final phone = await w.device();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(phone.local),
      accountStandingProvider.overrideWithValue((_) async {
        asked++;
        return answer;
      }),
      clockProvider.overrideWithValue(() => now),
    ]);
    addTearDown(container.dispose);
    final accounts = container.read(deletedAccountsProvider);
    await accounts.look();
    await accounts.look();
    expect(asked, 1);
    await accounts.look(suspect: uid);
    expect(asked, 2);
    now = now.add(const Duration(minutes: 61));
    answer = null;
    await accounts.look();
    await accounts.look();
    expect(asked, 4, reason: 'no answer is asked for again at the next look');
  });

  group('a profile was deleted on another device', () {
    /// A second band whose key is here as well.
    Future<(StripeWorld, StripeDevice)> two(WidgetTester tester) async {
      final (w, phone) = await connected(tester);
      await tester.runAsync(() async {
        await w.addBand(id: 'band_2', name: 'Second');
        await phone.local.noteStripeKeyBand(uid, 'band_2');
        await pumpEventQueue();
      });
      phone.secure.values['${SecureStore.kDeviceKeyBase}_band_2'] = key;
      return (w, phone);
    }

    Future<String?> second(StripeDevice d) => d.secure.readDeviceKey('band_2');

    testWidgets('its key goes, the others stay', (tester) async {
      final (w, phone) = await two(tester);
      await start(tester, phone);
      expect(await second(phone), key);
      await tester.runAsync(() => w.bandDoc('band_2').delete());
      await settle(tester);
      expect(await second(phone), isNull);
      await expectStays(phone);
    });

    testWidgets('while this one was closed: at the next start',
        (tester) async {
      final (w, phone) = await two(tester);
      await tester.runAsync(() => w.bandDoc('band_2').delete());
      final again = await restart(tester, w, phone);
      expect(await second(again), isNull);
      await expectStays(again);
    });

    testWidgets('its key stays while the server cannot be read',
        (tester) async {
      final (w, phone) = await two(tester);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverGetOverride = (_) async => throw Exception('refused');
      await start(tester, phone);
      await tester.runAsync(() => w.bandDoc('band_2').delete());
      await settle(tester);
      expect(await second(phone), key);
      repo.serverGetOverride = null;
      await tester.runAsync(phone.stripe.forgetDeletedBands);
      expect(await second(phone), isNull);
    });

    testWidgets('its key stays while the server still has the profile',
        (tester) async {
      final (w, phone) = await two(tester);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      final both = await tester.runAsync(
          () => w.db.collection('users/$uid/bands').get());
      repo.serverGetOverride = (_) async => both!;
      await start(tester, phone);
      await tester.runAsync(() => w.bandDoc('band_2').delete());
      await settle(tester);
      expect(await second(phone), key);
    });

    testWidgets('its key stays during a set, and goes after it',
        (tester) async {
      final (w, phone) = await two(tester);
      await start(tester, phone);
      final set = phone.container.read(liveSessionProvider.notifier);
      await tester.runAsync(() => set.start(goalMinor: 1000));
      await tester.runAsync(() => w.bandDoc('band_2').delete());
      await settle(tester);
      expect(await second(phone), key);
      await tester.runAsync(set.stop);
      await settle(tester);
      expect(await second(phone), isNull);
      await expectStays(phone);
    });
  });

  group('the question', () {
    Future<AccountStanding?> ask(
            Future<http.Response> Function(http.Request) server) =>
        http.runWithClient(
            () => fetchAccountStanding(_Functions(), uid, 'dev_phone'),
            () => MockClient(server));
    http.Response json(Object? body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    test('is answered by a clear yes or no', () async {
      late http.Request sent;
      expect(await ask((request) async {
        sent = request;
        return json({
          'result': {'exists': false, 'signedOut': false}
        });
      }), AccountStanding.gone);
      expect(sent.url.path, '/accountExists');
      expect(jsonDecode(sent.body), {
        'data': {'uid': uid, 'deviceId': 'dev_phone'}
      });
      expect(sent.headers.keys.map((h) => h.toLowerCase()),
          isNot(contains('authorization')));
      for (final (signedOut, standing) in [
        (true, AccountStanding.signedOut),
        (false, AccountStanding.stands),
        // A server that does not say it yet, and no clear yes.
        (null, AccountStanding.stands),
        ('true', AccountStanding.stands),
      ]) {
        expect(
            await ask((_) async => json({
                  'result': {'exists': true, 'signedOut': ?signedOut}
                })),
            standing,
            reason: '$signedOut');
      }
    });

    test('has no answer in anything else', () async {
      final others = <String, Future<http.Response> Function(http.Request)>{
        'no network': (_) async => throw http.ClientException('offline'),
        'no such function': (_) async => http.Response('<html>404</html>', 404),
        'the deleted user by another road': (_) async => json({
              'error': {'status': 'NOT_FOUND', 'message': 'no user'}
            }, 404),
        'too often': (_) async => json({
              'error': {'status': 'RESOURCE_EXHAUSTED'}
            }, 429),
        'the sign-in service is down': (_) async => json({
              'error': {'status': 'UNAVAILABLE'}
            }, 503),
        'nothing': (_) async => json({'result': null}),
        'another shape': (_) async => json({
              'result': {'exists': 'false'}
            }),
        'signed out of nobody knows what': (_) async => json({
              'result': {'signedOut': true}
            }),
        'a login page': (_) async => http.Response('<html>', 200),
      };
      for (final MapEntry(key: name, value: server) in others.entries) {
        expect(await ask(server), isNull, reason: name);
      }
      expect(await fetchAccountStanding(null, uid, 'dev_phone'), isNull);
    });

    test('whether the device may stay: only a clear yes counts', () async {
      final before = FirebaseAuthPlatform.instance;
      FirebaseAuthPlatform.instance = _NobodyAuth();
      addTearDown(() => FirebaseAuthPlatform.instance = before);
      Future<bool> ask(Future<http.Response> Function(http.Request) server) =>
          http.runWithClient(() => fetchMayStay(_Functions(), 'dev_phone'),
              () => MockClient(server));
      late http.Request sent;
      expect(await ask((request) async {
        sent = request;
        return json({
          'result': {'signedOut': false}
        });
      }), isTrue);
      expect(sent.url.path, '/readmitDevice');
      expect(jsonDecode(sent.body), {
        'data': {'deviceId': 'dev_phone'}
      });
      for (final other in [
        {'signedOut': true},
        {'signedOut': 'false'},
        <String, Object?>{},
        null,
      ]) {
        expect(await ask((_) async => json({'result': other})), isFalse,
            reason: '$other');
      }
      expect(await ask((_) async => throw http.ClientException('offline')),
          isFalse);
      expect(await ask((_) async => http.Response('<html>404</html>', 404)),
          isFalse);
      expect(await fetchMayStay(null, 'dev_phone'), isFalse);
    });

    test('goes through the default app, with the session gone', () async {
      final container = ProviderContainer(overrides: [
        deviceIdProvider.overrideWithValue('dev_phone'),
        accountSessionsProvider.overrideWithValue(AccountSessions(
          defaultHandles: SessionHandles(
              auth: MockFirebaseAuth(), functionsFor: (_) => _Functions()),
          readSlots: () => const {},
          saveSlots: (_) async {},
        )),
      ]);
      addTearDown(container.dispose);
      final answer = await http.runWithClient(
          () => container.read(accountStandingProvider)(uid),
          () => MockClient((_) async => json({
                'result': {'exists': false}
              })));
      expect(answer, AccountStanding.gone);
    });
  });
}

/// Takes any code, and tells [onUse] when.
class _Codes extends LinkCodeService {
  _Codes(this.onUse);

  final Future<void> Function() onUse;

  @override
  Future<String> redeemLinkCode({
    required String code,
    required String deviceName,
    required String devicePlatform,
    String? deviceId,
  }) async {
    await onUse();
    throw const LinkCodeError(LinkCodeErrorKind.notFound, 'no');
  }
}

class _Functions extends Fake implements FirebaseFunctions {
  @override
  FirebaseApp get app => _App();
}

/// Nobody is signed in, and nobody asks the phone about it.
class _NobodyAuth extends FirebaseAuthPlatform {
  @override
  FirebaseAuthPlatform delegateFor(
          {required FirebaseApp app, Persistence? persistence}) =>
      this;

  @override
  FirebaseAuthPlatform setInitialValues(
          {InternalUserDetails? currentUser, String? languageCode}) =>
      this;

  @override
  UserPlatform? get currentUser => null;
}

class _App extends Fake implements FirebaseApp {
  @override
  String get name => 'app';

  @override
  T? getService<T extends FirebaseService>() => null;

  @override
  void registerService<T extends FirebaseService>(T service,
      {Future<void> Function(T service)? dispose}) {}

  @override
  FirebaseOptions get options => const FirebaseOptions(
      apiKey: 'a', appId: 'a', messagingSenderId: 'a', projectId: 'demo');
}
