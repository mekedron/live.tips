import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/cloud_migrator.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/stripe_device_state.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/shell/app_shell.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';
import 'stripe_world.dart';

String _t(String key) => kEnStrings[key]!;

/// Takes a band, and none of its history.
class _NoHistory extends Fake implements FirebaseFirestore {
  _NoHistory(this._inner);

  final FirebaseFirestore _inner;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _inner.collection(path);

  @override
  WriteBatch batch() => throw Exception('cut off');
}

/// An upload was cut off, so the band is in the account and in the profile
/// without one. What the setup of the tip link and the deletion then do and say.
void main() {
  const band = StripeWorld.band;
  final key = fakeKey('aaaa');
  final other = fakeKey('bbbb');

  late StripeWorld w;
  late StripeDevice phone;

  LocalStoreRepository without() =>
      LocalStoreRepository(phone.local, () => phone.secure);

  AppStateNotifier notifier() =>
      phone.container.read(appStateProvider.notifier);

  Future<void> signOut() async {
    await phone.container.read(signOutProvider)();
    await pumpEventQueue();
    await notifier().switchAccount(band);
    await pumpEventQueue();
  }

  /// The profile without an account is open, and the account stays signed in.
  Future<void> openWithout() async {
    await phone.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(kLocalAccountId);
    await pumpEventQueue();
    await notifier().switchAccount(band);
    await pumpEventQueue();
  }

  /// The account has the band with [link], and [key] is on the device. The
  /// profile without an account has the band without a link.
  Future<void> cutOff({String? link, bool live = false}) async {
    w = StripeWorld()..stripe.allow(key);
    await w.addBand(link: link, livemode: live, connection: {
      'custody': 'device',
      'connectionId': 'conn_1',
      'endpointId': 'we_1',
      'livemode': live,
      'keyHint': 'rk_test_…aaaa',
    });
    phone = await w.device();
    await phone.local.saveAccountsRegistry(const AccountsRegistry(accounts: [
      BandAccount(id: band, name: 'Neon Foxes', createdAtMs: 1),
    ], activeId: band));
    await phone.container
        .read(accountDataRepositoryProvider)
        .writeApiKey(band, live ? fakeKey('aaaa', live: true) : key);
    await pumpEventQueue();
  }

  group('after the sign-out', () {
    for (final live in [false, true]) {
      test('the key brings its tip link along, ${live ? 'live' : 'test'} mode',
          () async {
        await cutOff(link: 'plink_a', live: live);
        await signOut();
        expect(phone.app.artist, ArtistKind.noAccount);
        expect(phone.app.apiKey, isNotNull);
        expect(phone.app.tipJar?.paymentLinkId, 'plink_a');
        expect(phone.app.tipJar?.livemode, live);
        expect(phone.app.opensStripeSetup, isFalse);
      });
    }

    test('signed out from another device: the link comes along, too', () async {
      await cutOff(link: 'plink_a');
      await phone.container
          .read(deletedAccountsProvider)
          .signedOut(StripeWorld.uid);
      await pumpEventQueue();
      expect(phone.local.readTipJar(band)?.paymentLinkId, 'plink_a');
      expect(phone.local.accountHasToo(band), isTrue);
    });

    test('a deleted account leaves no link and no claim to the band', () async {
      await cutOff(link: 'plink_a');
      await phone.local.noteInAccount(StripeWorld.uid, band);
      await phone.container
          .read(stripeKeyProvider.notifier)
          .leaveAccount(StripeWorld.uid);
      await pumpEventQueue();
      expect(phone.local.readTipJar(band), isNull);
      expect(phone.local.accountHasToo(band), isFalse);
    });

    test('a link the profile has stays', () async {
      await cutOff(link: 'plink_a');
      await phone.local.saveTipJar(band, w.jar('plink_own'));
      await signOut();
      expect(phone.app.tipJar?.paymentLinkId, 'plink_own');
    });

    test('no link comes to a key of another Stripe account', () async {
      await cutOff(link: 'plink_a');
      await without().writeApiKey(band, other);
      await signOut();
      expect(phone.app.apiKey, other);
      expect(phone.app.tipJar, isNull);
    });

    test('no link comes to a key that is known not to fit it', () async {
      await cutOff(link: 'plink_a');
      await phone.local.saveStripeDeviceState(
          band, const StripeDeviceState(unfitFor: 'plink_a'));
      await signOut();
      expect(phone.app.apiKey, key);
      expect(phone.app.tipJar, isNull);
      expect(phone.app.opensStripeSetup, isTrue);
    });

    test('no live link comes to a test key', () async {
      await cutOff();
      await w.bandDoc().update({'tipJar': w.jar('plink_a', livemode: true).toJson()});
      await pumpEventQueue();
      await signOut();
      expect(phone.app.apiKey, key);
      expect(phone.app.tipJar, isNull);
      expect(phone.app.opensStripeSetup, isTrue);
    });

    group('while it waits for a stopped set', () {
      /// The sign-out waits for the end of a set, and [change] happens.
      Future<void> during(Future<void> Function() change) async {
        final settler = phone.container.read(setSettlerProvider);
        await settler.add(
            StoppedSet(
              uid: StripeWorld.uid,
              bandId: band,
              session: LiveSession(
                id: 'ses_1',
                startedAt: DateTime.now().subtract(const Duration(hours: 1)),
                endedAt: DateTime.now(),
                currency: 'eur',
                goalMinor: 1000,
                tips: const [],
              ),
              led: true,
              serverKeepsCards: false,
            ),
            hold: true);
        var done = false;
        final out =
            phone.container.read(signOutProvider)().then((_) => done = true);
        await pumpEventQueue();
        expect(done, isFalse);
        await change();
        await pumpEventQueue();
        expect(done, isFalse, reason: 'the change comes during the wait');
        await phone.local.forgetStoppedSets(StripeWorld.uid);
        settler.release('ses_1');
        await out;
        await pumpEventQueue();
      }

      test('the link that stayed the same comes along', () async {
        await cutOff(link: 'plink_a');
        await during(() async {});
        expect(phone.local.readTipJar(band)?.paymentLinkId, 'plink_a');
      });

      test('no link comes when the account gets another one', () async {
        await cutOff(link: 'plink_a');
        await during(
            () => w.bandDoc().update({'tipJar': w.jar('plink_b').toJson()}));
        expect(await phone.secure.readApiKey(band), key);
        expect(phone.local.readTipJar(band), isNull);
        expect(phone.local.accountHasToo(band), isTrue);
      });

      test('no link comes when the account loses its own', () async {
        await cutOff(link: 'plink_a');
        await during(() => w.bandDoc().update({'tipJar': FieldValue.delete()}));
        expect(phone.local.readTipJar(band), isNull);
      });

      test('a band deleted in the account leaves no link and no claim',
          () async {
        await cutOff(link: 'plink_a');
        await during(() => w.bandDoc().delete());
        expect(phone.local.readTipJar(band), isNull);
        expect(phone.local.accountHasToo(band), isFalse);
      });

      test('a key replaced in the account comes back, not the older one',
          () async {
        await cutOff(link: 'plink_a');
        await during(() => phone.container
            .read(accountDataRepositoryProvider)
            .writeApiKey(band, other));
        expect(await phone.secure.readApiKey(band), other);
      });
    });

    test('no link comes when its key cannot be saved', () async {
      await cutOff(link: 'plink_a');
      await without().writeApiKey(band, other);
      await phone.container
          .read(accountDataRepositoryProvider)
          .writeApiKey(band, key);
      phone.secure.beforeWrite = (_) async => throw Exception('no keychain');
      await phone.container.read(signOutProvider)();
      await pumpEventQueue();
      expect(await phone.secure.readApiKey(band), other);
      expect(phone.local.readTipJar(band), isNull);
      expect(await phone.secure.readDeviceKey(band), key,
          reason: 'it is not lost');
    });

    test('a deletion leaves the link of the account on', () async {
      await cutOff();
      final link = w.stripe.addLink();
      await w.bandDoc().update({'tipJar': w.jar(link).toJson()});
      await pumpEventQueue();
      await signOut();
      expect(phone.app.tipJar?.paymentLinkId, link);
      final cleanUp =
          await phone.container.read(stripeKeyProvider.notifier).cleanUpFor(band);
      cleanUp.requests?.close();
      expect(cleanUp.linkIds, isEmpty);
      expect(cleanUp.all.isEmpty, isTrue);
    });
  });

  test('the upload notes only the bands that arrived', () async {
    await cutOff();
    await phone.local.clearStripeKeyBands(StripeWorld.uid);
    await phone.local.saveCloudUploadPending(StripeWorld.uid, [band]);
    expect(phone.local.accountHasToo(band), isTrue);
    expect(phone.local.accountsThatTookAll(band), isEmpty);
    var noted = false;
    await CloudMigrator(local: phone.local, secure: phone.secure, db: w.db)
        .uploadLocalBands(StripeWorld.uid,
            onProgress: (_, done, _) =>
                noted = noted ||
                    done == 1 &&
                        phone.local.accountsThatTookAll(band).isNotEmpty);
    expect(noted, isTrue);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> show(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: home,
      ),
    ));
    await settle(tester);
  }

  /// The profile without an account has [key] and no link.
  Future<void> oldKey(WidgetTester tester) async {
    await tester.runAsync(() async {
      await cutOff();
      await signOut();
    });
    expect(phone.app.apiKey, key);
    expect(phone.app.opensStripeSetup, isTrue);
  }

  Future<void> cancel(WidgetTester tester,
      {required String says, required String button}) async {
    await tester.tap(find.text(_t('setup.cancel')));
    await settle(tester);
    expect(find.text(_t(says)), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, _t(button)));
    await settle(tester);
  }

  group('"Cancel" in the setup', () {
    testWidgets('an older key stays, the setup stays closed, and Settings '
        'opens it again', (tester) async {
      await oldKey(tester);
      await show(tester, const RootGate());
      expect(find.byType(JarSetupScreen), findsOneWidget);
      await cancel(tester, says: 'setup.leave_body', button: 'setup.leave');
      expect(await tester.runAsync(() => phone.secure.readApiKey(band)), key);
      expect(phone.app.apiKey, key);
      expect(find.byType(JarSetupScreen), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);

      // Also after the app was closed.
      expect(phone.local.readStripeDeviceState(band).setupLeft, isTrue);
      phone.container.invalidate(appStateProvider);
      expect(phone.app.stripeSetupLeft, isTrue);
      await tester.runAsync(() => notifier().refreshStripe());
      await settle(tester);
      expect(phone.app.stripeNeedsJar, isTrue);
      expect(find.byType(JarSetupScreen), findsNothing);

      tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen()));
      await settle(tester);
      expect(find.text(_t('settings.stripe_key.disconnect_button')),
          findsOneWidget);
      await tester.tap(find.text(_t('setup.create_button')));
      await settle(tester);
      expect(find.byType(StripeKeyScreen), findsNothing);
      expect(find.byType(JarSetupScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a key that was connected just now goes', (tester) async {
      await oldKey(tester);
      await tester.runAsync(() => notifier().connect(
          phone.container.read(accountDataRepositoryProvider), band, other));
      await show(tester, const JarSetupScreen());
      await cancel(tester,
          says: 'setup.cancel_body',
          button: 'settings.stripe_key.disconnect_confirm');
      expect(await tester.runAsync(() => phone.secure.readApiKey(band)), isNull);
      expect(phone.app.apiKey, isNull);
    });

    testWidgets('in an account the key and the connection stay',
        (tester) async {
      await tester.runAsync(() async {
        await cutOff();
        await notifier().refreshStripe();
      });
      expect(phone.app.artist, ArtistKind.signedIn);
      expect(phone.app.opensStripeSetup, isTrue);
      await show(tester, const JarSetupScreen());
      await cancel(tester, says: 'setup.leave_body', button: 'setup.leave');
      expect(phone.app.apiKey, key);
      expect(phone.app.opensStripeSetup, isFalse);
      expect(await tester.runAsync(() => phone.secure.readDeviceKey(band)), key);
      final data = await tester.runAsync(w.bandData);
      expect(data!['stripeConnection'], isNotNull);
      expect([for (final call in w.liveTips.calls) call.name],
          isNot(contains('stripeDisconnect')));
      await tester.pumpWidget(const SizedBox());
      await show(tester, const StripeKeyScreen());
      expect(find.text(_t('setup.create_button')), findsOneWidget);
    });
  });

  test('a key is new until its band has a tip link', () async {
    await cutOff();
    await signOut();
    final repo = phone.container.read(accountDataRepositoryProvider);
    expect(notifier().stripeKeyIsNew, isFalse);
    await notifier().leaveStripeSetup();
    await notifier().connect(repo, band, other);
    expect(notifier().stripeKeyIsNew, isTrue);
    expect(phone.app.opensStripeSetup, isTrue, reason: 'a new key, a new setup');
    await notifier().setTipJar(repo, band, w.jar('plink_b'));
    expect(notifier().stripeKeyIsNew, isFalse);
  });

  group('the deletion of the profile without an account', () {
    final tip = Tip(
        id: 'tip_1',
        amountMinor: 500,
        currency: 'eur',
        createdAt: DateTime(2026, 12, 1));

    /// The upload takes [band] and stops before the next one. With
    /// [historyRefused] it stops before the history of [band].
    Future<void> cutOffUpload({bool historyRefused = false}) async {
      await cutOff(link: 'plink_a');
      await phone.local.appendRelayHistory(band, [tip]);
      await phone.local.saveAccountsRegistry(const AccountsRegistry(accounts: [
        BandAccount(id: band, name: 'Neon Foxes', createdAtMs: 1),
        BandAccount(id: 'acc_second', name: 'Second', createdAtMs: 2),
      ], activeId: band));
      await expectLater(
          CloudMigrator(
              local: phone.local,
              secure: phone.secure,
              db: historyRefused ? _NoHistory(w.db) : w.db).uploadLocalBands(
              StripeWorld.uid,
              onProgress: (_, done, _) =>
                  done == 1 ? throw Exception('cut off') : null),
          throwsA(isA<CloudUploadException>()));
      expect((await w.bandDoc().collection('relayTips').get()).docs,
          hasLength(historyRefused ? 0 : 1));
    }

    Future<void> ask(WidgetTester tester) async {
      await show(tester, const AccountDetailsScreen());
      await tester.tap(find.text(_t('settings.main.delete_profile_row')));
      await settle(tester);
    }

    /// The account has all of it, or perhaps only a part.
    void expectSofter(bool softer) {
      Matcher shown(bool yes) => yes ? findsOneWidget : findsNothing;
      expect(
          find.textContaining(_t('settings.main.delete_body_part_in_account')),
          shown(!softer));
      expect(find.text(_t('settings.main.delete_profile_subtitle_local')),
          findsNothing);
      expect(find.byType(TextField).hitTestable(), shown(!softer));
      expect(
          find.textContaining(_t('settings.main.delete_body_in_account')
              .replaceAll('{name}', 'Neon Foxes')),
          shown(softer));
    }

    testWidgets('says that an account has it, too, after the upload took all '
        'of it', (tester) async {
      await tester.runAsync(() async {
        await cutOffUpload();
        await openWithout();
      });
      await ask(tester);
      expectSofter(true);
    });

    testWidgets('promises nothing after the sign-out', (tester) async {
      await tester.runAsync(() async {
        await cutOffUpload();
        await signOut();
      });
      await ask(tester);
      expect(find.textContaining('is in your account, too, and stays'),
          findsNothing);
      expect(
          find.textContaining(_t('settings.main.delete_body_not_checked')
              .replaceAll('{name}', 'Neon Foxes')),
          findsOneWidget);
      expect(
          tester
              .widget<FilledButton>(find.widgetWithText(
                  FilledButton, _t('common.delete')))
              .onPressed,
          isNull);
    });

    testWidgets('says nothing about the live.tips page, which stays',
        (tester) async {
      await tester.runAsync(() async {
        await cutOffUpload();
        await phone.local.saveRelayJar(
            band,
            const RelayJar(
              jarId: 'jar_1',
              tipUrl: 'https://live.tips/t/jar_1',
              artistName: 'Neon Foxes',
              currency: 'eur',
              revolutUsername: 'foxy',
              createdAtMs: 1,
            ));
        await openWithout();
      });
      await ask(tester);
      expectSofter(true);
      expect(find.textContaining('stops working'), findsNothing);
    });

    testWidgets('keeps the strong warning when the upload stopped before the '
        'history', (tester) async {
      await tester.runAsync(() async {
        await cutOffUpload(historyRefused: true);
        await openWithout();
      });
      expect(phone.local.accountHasToo(band), isTrue);
      await ask(tester);
      expectSofter(false);
    });

    testWidgets('keeps the strong warning when the account only took over the '
        'key', (tester) async {
      await tester.runAsync(() async {
        await cutOff(link: 'plink_a');
        await phone.local.saveCloudUploadPending(StripeWorld.uid, [band]);
        await openWithout();
      });
      expect(phone.local.readStripeKeyBands(StripeWorld.uid), contains(band));
      await ask(tester);
      expectSofter(false);
    });

    testWidgets('keeps the strong warning when a tip came after the upload',
        (tester) async {
      await tester.runAsync(() async {
        await cutOffUpload();
        await openWithout();
        await phone.local.appendRelayHistory(band, [
          Tip(
              id: 'tip_2',
              amountMinor: 700,
              currency: 'eur',
              createdAt: DateTime(2026, 12, 2)),
        ]);
      });
      await ask(tester);
      expectSofter(false);
    });
  });
}
