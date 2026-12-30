import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/core/stripe_onboarding.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/onboarding/account_step_screen.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_method_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/settings_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/legal_notice.dart';
import 'package:live_tips/widgets/sign_in_sheet.dart';

import 'helpers.dart';

/// Acceptance of the terms is something a person does in front of the sentence
/// that says so. These tests hold both halves: the sentence stands wherever an
/// account or a no-account tip page is created, and a record exists only when
/// it did.
const _user = AuthUser(
  uid: 'uid_test',
  kind: AccountKind.google,
  displayName: 'Casey',
);

const _signedIn = AccountsDirectory(
  accounts: [
    AppAccount(id: kLocalAccountId, name: '', kind: AccountKind.local),
    AppAccount(id: 'uid_test', name: 'Casey', kind: AccountKind.google),
  ],
  activeAccountId: 'uid_test',
);

typedef _World = ({
  ProviderContainer container,
  LocalStore local,
  FakeFirebaseFirestore db,
});

Future<_World> _world({
  bool signedIn = false,
  FirebaseFirestore? firestore,
  bool web = false,
  PendingRedirect? pending,
  BridgeResponse? bridge,
}) async {
  final local = await seededStore(bandName: 'Solo Act', termsAccepted: false);
  if (signedIn) await local.saveAccountsDirectory(_signedIn);
  if (pending != null) await local.savePendingRedirect(pending);
  final db = FakeFirebaseFirestore();
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(null),
    authServiceProvider
        .overrideWithValue(FakeAuthService(user: signedIn ? _user : null)),
    firestoreProvider.overrideWithValue(firestore ?? db),
    keyInBrowserStorageProvider.overrideWithValue(web),
    webRedirectSignInProvider.overrideWithValue(web),
    bridgeResponseProvider.overrideWithValue(bridge),
    bridgeLauncherProvider.overrideWithValue((_) async {}),
  ]);
  addTearDown(container.dispose);
  return (container: container, local: local, db: db);
}

Future<void> _pump(WidgetTester tester, _World w, Widget home) async {
  await tester.binding.setSurfaceSize(const Size(600, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: w.container,
    child: MaterialApp(
      localizationsDelegates: kTestL10nDelegates,
      locale: const Locale('en'),
      theme: buildLightTheme(),
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<Map<String, dynamic>?> _acceptance(FirebaseFirestore db) async =>
    (await db.doc('users/uid_test').get()).data()?['termsAcceptance']
        as Map<String, dynamic>?;

/// A Firestore that refuses everything, like a denied or broken write.
class _BrokenFirestore extends Fake implements FirebaseFirestore {
  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      throw StateError('denied');
}

void main() {
  test('legal pages: English at the root, other languages under their code',
      () {
    expect(legalUrl(LegalDoc.terms, 'en'), 'https://live.tips/terms/');
    expect(legalUrl(LegalDoc.dpa, 'en'), 'https://live.tips/dpa/');
    expect(legalUrl(LegalDoc.privacy, 'fi'), 'https://live.tips/fi/privacy/');
  });

  testWidgets('the line reads as one sentence and each name opens its page',
      (tester) async {
    final opened = <String>[];
    final w = await _world();
    await _pump(tester, w, Scaffold(body: LegalNotice(onOpen: opened.add)));

    expect(
      find.text(
        'By continuing you accept the Terms of Use, including the Data '
        'Processing Agreement, and confirm you have read the Privacy Policy.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    for (final label in [
      'Terms of Use',
      'Data Processing Agreement',
      'Privacy Policy',
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring(label));
    }
    expect(opened, [
      'https://live.tips/terms/',
      'https://live.tips/dpa/',
      'https://live.tips/privacy/',
    ]);
  });

  testWidgets('signing in on the account step records version, language, time',
      (tester) async {
    final w = await _world();
    await _pump(tester, w, const AccountStepScreen());
    expect(find.byType(LegalNotice), findsOneWidget);
    expect(await _acceptance(w.db), isNull);

    await tester.tap(find.text('Sign in with Google'));
    await tester.pumpAndSettle();

    final accepted = await _acceptance(w.db);
    expect(accepted?['version'], kTermsVersion);
    expect(accepted?['language'], 'en');
    expect(accepted?['acceptedAt'], isA<Timestamp>());
    // Merged beside the profile fields, not over them.
    final doc = (await w.db.doc('users/uid_test').get()).data()!;
    expect(doc['name'], 'Casey');
  });

  testWidgets('the sign-in sheet shows the line and a guest accepts too, on '
      'a small phone', (tester) async {
    final w = await _world();
    await _pump(
      tester,
      w,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showSignInSheet(context),
          child: const Text('open'),
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(LegalNotice).hitTestable(), findsOneWidget);

    await tester.tap(find.text('Anonymous cloud account'));
    await tester.pumpAndSettle();
    expect((await _acceptance(w.db))?['version'], kTermsVersion);
  });

  testWidgets('a failing record never fails the sign-in', (tester) async {
    final w = await _world(firestore: _BrokenFirestore());
    final user = await w.container
        .read(authControllerProvider.notifier)
        .signInWithGoogle(termsLanguage: 'en');
    await tester.pump();
    expect(user?.uid, 'uid_test');
    expect(w.container.read(authControllerProvider).error, isNull);
  });

  test('a running session, a link and a re-seat accept nothing', () async {
    final w = await _world(signedIn: true);
    final auth = w.container.read(authControllerProvider.notifier);
    await pumpEventQueue();
    expect(await _acceptance(w.db), isNull);

    await auth.signInWithGoogle(linkTo: 'uid_test');
    await auth.signInAgain(
        w.container.read(authServiceProvider), 'uid_test', 't');
    await pumpEventQueue();
    expect(await _acceptance(w.db), isNull);
  });

  test('the web return leg records what the departing button showed', () async {
    PendingRedirect record({String? termsLanguage}) => PendingRedirect(
          appName: 'default',
          provider: 'google',
          link: false,
          nonce: 'n1',
          termsLanguage: termsLanguage,
        );
    const bridge = BridgeResponse(nonce: 'n1', token: 't');

    final shown = await _world(
        web: true, pending: record(termsLanguage: 'fi'), bridge: bridge);
    await shown.container
        .read(authControllerProvider.notifier)
        .consumePendingRedirect();
    await pumpEventQueue();
    expect((await _acceptance(shown.db))?['language'], 'fi');

    final notShown =
        await _world(web: true, pending: record(), bridge: bridge);
    await notShown.container
        .read(authControllerProvider.notifier)
        .consumePendingRedirect();
    await pumpEventQueue();
    expect(await _acceptance(notShown.db), isNull);
  });

  test('the departing leg writes the language down', () async {
    final w = await _world(web: true);
    await w.container
        .read(authControllerProvider.notifier)
        .signInWithApple(termsLanguage: 'de');
    expect(w.local.readPendingRedirect()?.termsLanguage, 'de');
  });

  group('tip page setup', () {
    testWidgets('no account: the handle step shows the line and keeps the '
        'acceptance on the device', (tester) async {
      final w = await _world();
      w.container.read(onboardingDraftProvider.notifier).set(
            const OnboardingDraft(
              name: 'Solo Act',
              currency: 'eur',
              thankYouMessage: '',
              methods: {TipMethod.revolut, TipMethod.monzo},
            ),
          );
      await _pump(tester, w,
          const OnboardingMethodScreen(method: TipMethod.revolut));
      expect(find.byType(LegalNotice), findsOneWidget);
      expect(find.textContaining('Personal accounts are for private use.'),
          findsOneWidget);

      // Skipping creates no tip page, so it accepts nothing.
      expect(w.local.readTermsAcceptance(), isNull);
      await tester.enterText(find.byType(TextField), 'foxy');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final accepted = w.local.readTermsAcceptance();
      expect(accepted?['version'], kTermsVersion);
      expect(accepted?['language'], 'en');
      expect(accepted?['acceptedAtMs'], isA<int>());
    });

    testWidgets('Settings: the line for no account only, the MobilePay '
        'warning for everybody', (tester) async {
      const warning = 'MobilePay allows Box for private use only, not for '
          'business. If you perform for income, take MobilePay through Stripe '
          'instead.';
      final local = await _world();
      await _pump(tester, local,
          const RelayMethodScreen(method: TipMethod.mobilepay));
      expect(find.byType(LegalNotice), findsOneWidget);
      expect(find.text(warning), findsOneWidget);

      final cloud = await _world(signedIn: true);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, cloud,
          const RelayMethodScreen(method: TipMethod.mobilepay));
      expect(find.byType(LegalNotice), findsNothing);
      expect(find.text(warning), findsOneWidget);
    });
  });

  group('where the Stripe key is kept', () {
    testWidgets('installed app, no account', (tester) async {
      await _pump(tester, await _world(), const ConnectScreen());
      expect(find.textContaining('The key is saved on this device.'),
          findsOneWidget);
    });

    testWidgets('browser, no account: browser storage, trusted device',
        (tester) async {
      await _pump(tester, await _world(web: true), const ConnectScreen());
      expect(find.textContaining('The key is saved in this browser.'), findsOneWidget);
      expect(find.textContaining('Use a device you trust'), findsOneWidget);
      expect(find.textContaining('saved on this device'), findsNothing);
    });

    testWidgets('with an account: on this device, never on the server',
        (tester) async {
      await _pump(tester, await _world(signedIn: true), const ConnectScreen());
      expect(
          find.text('The key is saved on this device. Only Stripe gets it. We '
              'never see it.'),
          findsOneWidget);
    });

    testWidgets('with an account, in a browser', (tester) async {
      await _pump(
          tester, await _world(signedIn: true, web: true), const ConnectScreen());
      expect(
          find.textContaining('The key is saved in this browser. Only Stripe gets '
              'it. We never see it.'),
          findsOneWidget);
    });
  });

  testWidgets('Settings links the documents, support and the real repository',
      (tester) async {
    await _pump(
        tester, await _world(), const Scaffold(body: SettingsScreen()));
    for (final label in [
      'Terms of Use',
      'Privacy Policy',
      'Data Processing Agreement',
      'Report a problem',
      'Source code',
    ]) {
      expect(find.widgetWithText(TextButton, label), findsOneWidget);
    }
    expect(kSupportEmailUrl, 'mailto:contact@live.tips');
    expect(kProjectUrl, 'https://github.com/mekedron/live.tips');
  });
}
