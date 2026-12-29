import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/features/first_start/practice_tip_screen.dart';
import 'package:live_tips/features/first_start/start_flow.dart';
import 'package:live_tips/features/first_start/start_name_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/onboarding/method_select_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_first_firestore.dart';
import 'helpers.dart';

/// Signed in and without internet, the name of a new profile leads on
/// (TIP-127). The account's database confirms nothing until the internet is
/// back, and has the change on the device at once.
const _uid = 'uid_1';

const _artist = AuthUser(
  uid: _uid,
  kind: AccountKind.google,
  displayName: 'Casey',
  email: 'casey@example.com',
);

const _nightShift = {'name': 'Night Shift', 'createdAtMs': 1};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CacheFirstFirestore db;
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, Widget screen,
      {required Map<String, Map<String, dynamic>> bands}) async {
    await tester.binding.setSurfaceSize(const Size(700, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    await local.saveAccountsDirectory(AccountsDirectory.initial()
        .withAccount(const AppAccount(
          id: _uid,
          name: 'Casey',
          kind: AccountKind.google,
          email: 'casey@example.com',
        ))
        .withActive(_uid));
    db = CacheFirstFirestore(_uid, emptyHistories: true);
    for (final MapEntry(key: id, value: band) in bands.entries) {
      await db.doc('users/$_uid/bands/$id').set(band);
    }
    db.report(bands, fromCache: false);
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      relayClientProvider.overrideWithValue(fakeRelayClient(FakeCallables())),
      timeZoneProvider.overrideWithValue('Europe/Helsinki'),
      stageCapabilityProvider.overrideWithValue(false),
      firestoreProvider.overrideWithValue(db),
      authServiceProvider.overrideWithValue(FakeAuthService(user: _artist)),
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
    db.offline = Completer<void>();
  }

  List<String> stored() => [
        for (final band
            in container.read(accountDataRepositoryProvider).listBands())
          band.name,
      ];
  List<String> shown() => [
        for (final BandAccount band
            in container.read(appStateProvider).accounts)
          band.name,
      ];

  /// The app may wait a moment for an answer, and an artist taps again.
  Future<void> tapContinue(WidgetTester tester) async {
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.byType(LtPrimaryButton).first,
          warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pump(const Duration(seconds: 2));
    // The next screen may move all the time.
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (name, screen, rename, next) in [
    (
      'new first start',
      const StartNameScreen(createsProfile: true),
      const StartNameScreen(),
      PracticeTipScreen,
    ),
    (
      'usual first step',
      const OnboardingDetailsScreen(createsProfile: true),
      const OnboardingDetailsScreen(),
      MethodSelectScreen,
    ),
  ]) {
    group(name, () {
      for (final (account, bands) in [
        ('the first profile', const <String, Map<String, dynamic>>{}),
        ('a second profile', const {'acc_other': _nightShift}),
      ]) {
        testWidgets('$account without internet: goes on, with one profile',
            (tester) async {
          await open(tester, screen, bands: bands);
          await tester.enterText(find.byType(TextField).first, 'The Foxes');
          await tapContinue(tester);

          final names = [
            for (final band in bands.values) band['name'],
            'The Foxes',
          ];
          expect(find.byType(next), findsOneWidget);
          expect(stored(), names);
          expect(shown(), names);
          final app = container.read(appStateProvider);
          expect(app.activeAccount?.name, 'The Foxes');
          expect(app.activeAccount?.currency, 'eur');
          expect(container.read(onboardingDraftProvider)?.name, 'The Foxes');

          // The internet is back.
          db.offline!.complete();
          db.offline = null;
          await tester.pump(const Duration(seconds: 6));
          expect(stored(), names);
          expect(shown(), names);
          final saved = await db.collection('users/$_uid/bands').get();
          expect(saved.docs.map((doc) => doc['name']), unorderedEquals(names));
          await tester.pumpWidget(const SizedBox());
        });
      }

      testWidgets('a new name for the open profile without internet: goes on',
          (tester) async {
        await open(tester, rename, bands: const {'acc_other': _nightShift});
        await tester.enterText(find.byType(TextField).first, 'The Foxes');
        await tapContinue(tester);
        expect(find.byType(next), findsOneWidget);
        expect(stored(), ['The Foxes']);
        expect(shown(), ['The Foxes']);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('a refused profile says so', (tester) async {
        await open(tester, screen, bands: const {'acc_other': _nightShift});
        await tester.enterText(find.byType(TextField).first, 'The Foxes');
        await tester.tap(find.byType(LtPrimaryButton).first);
        await tester.pump();
        db.offline!.completeError(StateError('refused'));
        await tester.pumpAndSettle();
        expect(find.byType(next), findsNothing);
        expect(find.textContaining('try again'), findsOneWidget);
      });
    });
  }
}
