import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/app.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/home/setup_home_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/suggested_amounts_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// TIP-94: what an artist sets before there is a way to get tipped is on the
/// tip page that the first way makes.
void main() {
  const uid = 'uid_test';
  const own = 'Kiitos from the foxes!';
  const usual = 'Thank you! 💛';

  late LocalStore store;
  late FakeFirebaseFirestore db;
  late FakeSecureStore secure;
  late FakeCallables calls;

  for (final (who, signedIn) in [('on the phone', false), ('signed in', true)]) {
    group(who, () {
      Future<void> seed({String? country}) async {
        final band = BandAccount(
            id: kTestAccountId,
            name: 'The Midnight Foxes',
            createdAtMs: 7,
            country: country);
        store = await seededStore();
        db = FakeFirebaseFirestore();
        secure = FakeSecureStore();
        calls = FakeCallables({
          'createJar': (_) => {
                'jarId': 'jar_new',
                'secret': 'newsecret',
                'tipUrl': 'https://live.tips/t/jar_new',
              },
        });
        if (signedIn) {
          await store.saveAccountsDirectory(const AccountsDirectory(
            accounts: [
              AppAccount(id: uid, name: 'Casey', kind: AccountKind.google),
            ],
            activeAccountId: uid,
          ));
          await db.doc('users/$uid').set({
            'termsAcceptance': {'version': kTermsVersion},
          });
          await db
              .doc('users/$uid/bands/$kTestAccountId')
              .set(band.toJson()..remove('id'));
          await store.saveActiveCloudBand(uid, kTestAccountId);
        } else {
          await store.saveAccountsRegistry(
              AccountsRegistry(accounts: [band], activeId: kTestAccountId));
        }
      }

      /// Starts the app on what is stored. Again is a restart.
      Future<void> start(WidgetTester tester, NewFlow release) async {
        tester.view
          ..physicalSize = const Size(600, 1600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            localStoreProvider.overrideWithValue(store),
            secureStoreProvider.overrideWithValue(secure),
            initialApiKeyProvider.overrideWithValue(null),
            relayClientProvider.overrideWithValue(fakeRelayClient(calls)),
            newFlowReleaseProvider.overrideWithValue(release),
            firestoreProvider.overrideWithValue(db),
            authServiceProvider.overrideWithValue(FakeAuthService(
                user: signedIn
                    ? const AuthUser(uid: uid, kind: AccountKind.google)
                    : null)),
          ],
          child: const LiveTipsApp(),
        ));
        await tester.pumpAndSettle();
        expect(find.byType(SetupHomeScreen), findsOneWidget);
      }

      Future<void> tap(WidgetTester tester, String text) async {
        await tester.ensureVisible(find.text(text).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle();
      }

      Future<void> open(WidgetTester tester, Widget screen) async {
        Navigator.of(tester.element(find.byType(SetupHomeScreen)))
            .push(MaterialPageRoute<void>(builder: (_) => screen));
        await tester.pumpAndSettle();
      }

      Future<void> writeThanks(WidgetTester tester) async {
        await open(tester, const AccountDetailsScreen());
        await tester.enterText(find.byType(TextField).last, own);
        await tap(tester, 'Save changes');
        expect(find.byType(AccountDetailsScreen), findsNothing);
        // "Profile details updated" covers the button below it.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }

      Future<void> addRevolut(WidgetTester tester) async {
        await open(tester, const RelayMethodScreen(method: TipMethod.revolut));
        await tester.enterText(find.byType(TextField), 'foxy');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      Map<String, dynamic> page() =>
          calls.argsFor('createJar')['profile'] as Map<String, dynamic>;

      testWidgets('the first start of today: text, currency and amounts',
          (tester) async {
        await seed();
        await start(tester, NewFlow.off);
        await tap(tester, 'Set it up');
        await tester.enterText(find.byType(TextField).last, own);
        await tap(tester, 'Continue');
        await tap(tester, 'Stripe');
        await tap(tester, 'Continue');
        await tap(tester, 'Skip — set up later');
        await tap(tester, 'Go to Home');

        await start(tester, NewFlow.off);
        await open(tester, const SuggestedAmountsScreen());
        expect(find.textContaining('€'), findsWidgets);
        expect(find.textContaining(r'$'), findsNothing);
        for (final (i, amount) in ['3', '7', '15'].indexed) {
          await tester.enterText(find.byType(TextField).at(i), amount);
        }
        await tap(tester, 'Save amounts');

        await start(tester, NewFlow.off);
        await tap(tester, 'Set it up');
        expect(find.byType(OnboardingDetailsScreen), findsOneWidget);
        expect(find.text(own), findsOneWidget);
        await tap(tester, 'Continue');
        await tap(tester, 'Revolut');
        await tap(tester, 'Continue');
        await tester.enterText(find.byType(TextField), 'foxy');
        await tester.pump();
        await tap(tester, 'Save');

        expect(page()['message'], own);
        expect(page()['currency'], 'eur');
        expect(calls.argsFor('createJar')['suggestedAmounts'], {
          'currency': 'eur',
          'amounts': [300, 700, 1500],
        });
      });

      for (final release in [NewFlow.off, NewFlow.everyone]) {
        testWidgets('${release.name}: a text from "Profile details", then '
            '"Add a way"', (tester) async {
          await seed(country: 'FI');
          await start(tester, release);
          await writeThanks(tester);
          await start(tester, release);
          await addRevolut(tester);
          expect(page()['message'], own);
          expect(page()['currency'], 'eur');
        });

        testWidgets('${release.name}: without an own text, the default one',
            (tester) async {
          await seed(country: 'FI');
          await start(tester, release);
          await addRevolut(tester);
          expect(page()['message'], usual);
        });
      }

      testWidgets('the new first start does not write over the own text',
          (tester) async {
        await seed(country: 'FI');
        await start(tester, NewFlow.everyone);
        await writeThanks(tester);
        await tap(tester, 'Set up tips');
        await tap(tester, 'Continue');
        await tap(tester, 'Revolut');
        await tester.enterText(find.byType(TextField), 'foxy');
        await tester.pump();
        await tap(tester, 'Continue');
        expect(page()['message'], own);
        expect(page()['currency'], 'eur');
      });
    });
  }
}
