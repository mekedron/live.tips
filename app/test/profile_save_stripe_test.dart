import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/profile_save.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/profile_save.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_leftovers.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Save your profile" and what the profile has at Stripe.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  const uid = StripeWorld.uid;
  final key = fakeKey('abcd');
  final flow = newFlowReleaseProvider.overrideWithValue(NewFlow.everyone);

  /// A phone with a profile that takes cards. It is signed in, and nothing has
  /// moved. With [other] the account has that profile, and it is open.
  Future<StripeDevice> phone(StripeWorld w,
      {String? other, bool signedIn = true}) async {
    w.stripe.allow(key);
    final local = await seededStore(accountId: band, bandName: 'Neon Foxes');
    await local.saveTipJar(band, w.jar(w.stripe.addLink()));
    if (other != null) await w.addBand(id: other, name: 'Luna');
    await local.saveAccountsDirectory(AccountsDirectory(accounts: const [
      AppAccount(id: kLocalAccountId, name: '', kind: AccountKind.local),
      AppAccount(id: uid, name: 'Casey', kind: AccountKind.google),
    ], activeAccountId: other == null ? kLocalAccountId : uid));
    final secure = FakeSecureStore();
    await secure.writeApiKey(band, key);
    return w.device(
        local: local, stored: secure.values, signedIn: signedIn, also: [flow]);
  }

  Future<void> settle() => pumpEventQueue(times: 400);

  for (final adds in [false, true]) {
    test(
        'Stripe reports to exactly one address after '
        '"${adds ? 'Add it' : 'Save it'}"', () async {
      final w = StripeWorld();
      var device = await phone(w, other: adds ? 'acc_luna' : null);
      await settle();
      expect(w.stripe.endpoints, isEmpty);

      final save = device.container.read(profileSaveProvider.notifier);
      if (adds) {
        await save.add(band);
      } else {
        await device.local.saveProfileSave(
            const ProfileSaveRecord(uid: uid, step: SaveStep.move));
        await save.goOn();
      }
      await settle();
      expect(device.local.readProfileSave(), isNull, reason: 'it has moved');
      expect(device.container.read(accountsDirectoryProvider).activeAccountId,
          uid);
      expect(device.app.accountId, adds ? 'acc_luna' : band);
      if (adds) {
        await device.container
            .read(appStateProvider.notifier)
            .switchAccount(band);
      }
      // The fake forgets the rest of a document on `mergeFields`.
      await w.db.doc('users/$uid').set({
        'termsAcceptance': {'version': kTermsVersion},
      }, SetOptions(merge: true));
      // What the shell does for the open profile (StripeKeyGuard).
      await device.stripe.check();
      await settle();
      expect(w.stripe.endpoints, hasLength(1));
      final address = w.stripe.endpoints.keys.single;

      device = await w.device(restarts: device, also: [flow]);
      await settle();
      await device.stripe.check();
      await settle();
      expect(w.stripe.endpoints.keys, [address]);
    });
  }

  for (final signedIn in [true, false]) {
    testWidgets(
        signedIn
            ? 'a profile deleted during the move takes no more cards'
            : 'it takes cards on when nobody knows what the account has',
        (tester) async {
      final w = StripeWorld();
      Future<void> wait() async {
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(() => pumpEventQueue(times: 40));
          await tester.pumpAndSettle();
        }
      }

      final device = (await tester.runAsync(() async {
        final device = await phone(w, signedIn: signedIn);
        await device.local.saveProfileSave(const ProfileSaveRecord(
            uid: uid, step: SaveStep.move, sent: [band]));
        final sent = const SentProfile(uid: uid).sending({'name': 'x'});
        await device.local
            .saveSentProfile(band, signedIn ? sent.confirmed() : sent);
        await w.addBand(link: w.stripe.links.keys.single);
        return device;
      }))!;
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 0.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: const StripeLeftoversHost(child: AccountDetailsScreen()),
        ),
      ));
      await wait();
      await tester.tap(find.text('Delete this profile'));
      await wait();
      if (!signedIn) {
        expect(find.widgetWithText(FilledButton, 'Delete'), findsNothing);
        expect(find.textContaining('may also be in your account'),
            findsOneWidget);
        expect(device.app.accounts, hasLength(1));
        expect(w.stripe.links.values.single['active'], isTrue);
        return;
      }
      await tester.enterText(find.byType(TextField).last, 'DELETE');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await wait();
      expect((await w.bandDoc().get()).exists, isFalse);
      expect(w.stripe.links.values.single['active'], isFalse);
    });
  }

  test('a disconnect that was cut off during the move is finished', () async {
    final w = StripeWorld();
    var device = await phone(w);
    final leftovers = device.container.read(stripeLeftoversProvider.notifier);
    await device.local.saveProfileSave(
        const ProfileSaveRecord(uid: uid, step: SaveStep.move, sent: [band]));
    await device.local.saveSentProfile(
        band, const SentProfile(uid: uid).sending({'name': 'x'}).confirmed());
    await leftovers.begin(
        StripeLeaving.disconnect, [await device.stripe.cleanUpFor(band)]);
    expect(device.local.readStripeLeftovers(), hasLength(1));

    device = await w.device(restarts: device, also: [flow]);
    await device.container.read(stripeLeftoversProvider.notifier).show();
    await settle();
    expect(device.local.readTipJar(band), isNull);
    expect(await device.secure.readApiKey(band), isNull);
    expect(w.stripe.links.values.single['active'], isFalse);
    expect(device.local.readStripeLeftovers(), isEmpty);
  });
}
