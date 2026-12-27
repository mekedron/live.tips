import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/features/account/device_session_guard.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/onboarding/method_select_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/venue_providers.dart';

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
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
  Future<(StripeWorld, StripeDevice)> connected(WidgetTester tester) async {
    final w = StripeWorld()..stripe.allow(key);
    w.exists[uid] = true;
    late StripeDevice phone;
    await tester.runAsync(() async {
      await w.addBand();
      phone = await w.device(
          also: [stageCapabilityProvider.overrideWithValue(false)]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    expect(await phone.key, key);
    return (w, phone);
  }

  Future<StripeDevice> restart(
      WidgetTester tester, StripeWorld w, StripeDevice device,
      {bool signedIn = true}) async {
    await tester.pumpWidget(const SizedBox());
    late StripeDevice again;
    await tester.runAsync(() async {
      again = await w.device(restarts: device, signedIn: signedIn);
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

      await deleteElsewhere(tester, w);
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await settle(tester);
      expect(gone, findsOneWidget);
      await expectLeft(tester, w, phone);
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
          'when the session ended: signed out everywhere else, or expired '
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
          leaveDeletedAccountProvider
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

    /// Account [uid] opens the profile, which gives its key the new name.
    Future<void> opened(StripeDevice phone) async {
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      await pumpEventQueue();
      expect(repo.listBands().map((b) => b.id), contains(own));
      expect(await phone.secure.readDeviceKey(own), key);
      expect(await phone.secure.readApiKey(own), isNull);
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
    bool? answer = true;
    var now = DateTime(2026, 12, 27, 20);
    final phone = await w.device();
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(phone.local),
      accountExistsProvider.overrideWithValue((_) async {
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
    Future<bool?> ask(Future<http.Response> Function(http.Request) server) =>
        http.runWithClient(
            () => fetchAccountExists(_Functions(), uid), () => MockClient(server));
    http.Response json(Object? body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    test('is answered by a clear yes or no', () async {
      late http.Request sent;
      expect(await ask((request) async {
        sent = request;
        return json({
          'result': {'exists': false}
        });
      }), isFalse);
      expect(sent.url.path, '/accountExists');
      expect(jsonDecode(sent.body), {
        'data': {'uid': uid}
      });
      expect(sent.headers.keys.map((h) => h.toLowerCase()),
          isNot(contains('authorization')));
      expect(
          await ask((_) async => json({
                'result': {'exists': true}
              })),
          isTrue);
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
        'a login page': (_) async => http.Response('<html>', 200),
      };
      for (final MapEntry(key: name, value: server) in others.entries) {
        expect(await ask(server), isNull, reason: name);
      }
      expect(await fetchAccountExists(null, uid), isNull);
    });

    test('goes through the default app, with the session gone', () async {
      final container = ProviderContainer(overrides: [
        accountSessionsProvider.overrideWithValue(AccountSessions(
          defaultHandles: SessionHandles(
              auth: MockFirebaseAuth(), functionsFor: (_) => _Functions()),
          readSlots: () => const {},
          saveSlots: (_) async {},
        )),
      ]);
      addTearDown(container.dispose);
      final answer = await http.runWithClient(
          () => container.read(accountExistsProvider)(uid),
          () => MockClient((_) async => json({
                'result': {'exists': false}
              })));
      expect(answer, isFalse);
    });
  });
}

class _Functions extends Fake implements FirebaseFunctions {
  @override
  FirebaseApp get app => _App();
}

class _App extends Fake implements FirebaseApp {
  @override
  FirebaseOptions get options => const FirebaseOptions(
      apiKey: 'a', appId: 'a', messagingSenderId: 'a', projectId: 'demo');
}
