import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/features/stripe/stripe_settings_view.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/terms_notice.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/widgets/legal_notice.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// No webhook before the artist has accepted the current terms.
void main() {
  final key = fakeKey('abcd');

  Matcher failsWith(StripeConnectFailure failure) => throwsA(
      isA<StripeConnectException>().having((e) => e.failure, 'failure', failure));

  Future<Map<String, dynamic>?> acceptance(StripeWorld w) async =>
      (await w.db.doc('users/${StripeWorld.uid}').get())
          .data()!['termsAcceptance'] as Map<String, dynamic>?;

  /// The acceptance the server had each time something was created.
  List<String?> watchWrites(StripeWorld w) {
    final seen = <String?>[];
    Future<void> look() async =>
        seen.add((await acceptance(w))?['version'] as String?);
    w.stripe.onWrite = look;
    w.liveTips.before = (name) => look();
    return seen;
  }

  void expectNothingCreated(StripeWorld w) {
    expect(w.stripe.writes, isEmpty);
    expect(w.stripe.endpoints, isEmpty);
    expect(w.liveTips.calls, isEmpty);
  }

  Future<void> accept(StripeDevice device) async {
    await device.container
        .read(authControllerProvider.notifier)
        .recordTermsAcceptance(StripeWorld.uid, 'en');
    await pumpEventQueue();
  }

  StripeCheckVerdict? verdict(StripeDevice device) =>
      device.container.read(stripeKeyProvider);

  group('a button:', () {
    for (final terms in [null, '2020-01-01']) {
      test('with the line, after terms $terms: accepted first, then connected',
          () async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand();
        final phone = await w.device(terms: terms);
        final seen = watchWrites(w);
        await phone.stripe
            .connect(key, draft: StripeDevice.draft, termsLanguage: 'fi');
        expect(await acceptance(w),
            allOf(containsPair('version', kTermsVersion), containsPair('language', 'fi')));
        expect(seen, isNotEmpty);
        expect(seen, everyElement(kTermsVersion));
        expect(w.stripe.endpoints, hasLength(1));
        expect(await phone.key, key);
      });

      test('without the line, after terms $terms: nothing is created',
          () async {
        final w = StripeWorld()..stripe.allow(key);
        await w.addBand();
        final phone = await w.device(terms: terms);
        await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
            failsWith(StripeConnectFailure.terms));
        expectNothingCreated(w);
        expect(await phone.key, isNull);
        expect(phone.secure.values, isEmpty);
        expect((await acceptance(w))?['version'], terms);
      });
    }

    test('an acceptance that does not reach the server: nothing is created, '
        'and it is not called a no', () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device(terms: null, also: [
        termsWritePatienceProvider.overrideWithValue(Duration.zero),
      ]);
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      final before = await w.db.doc('users/${StripeWorld.uid}').get();
      repo.serverDocOverride = (ref) async =>
          ref.path == 'users/${StripeWorld.uid}' ? before : await ref.get();
      await expectLater(
          phone.stripe
              .connect(key, draft: StripeDevice.draft, termsLanguage: 'en'),
          failsWith(StripeConnectFailure.server));
      expectNothingCreated(w);
    });

    test('a guest has no webhook and is not asked', () async {
      final w = StripeWorld()
        ..stripe.allow(key, denied: {'webhook_endpoints'});
      await w.addBand();
      final phone = await w.device(guest: true, terms: null);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      expect(await phone.key, key);
      expect(await acceptance(w), isNull);
    });
  });

  group('no button:', () {
    test('a guest who adds a sign-in: the webhook waits for the acceptance',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device(guest: true, terms: null);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.container
          .read(authControllerProvider.notifier)
          .signInWithGoogle(
              linkTo: phone.container.read(authControllerProvider).user!.uid);
      await pumpEventQueue();
      expect(phone.app.artist, ArtistKind.signedIn);
      w.stripe.requests.clear();
      w.liveTips.calls.clear();

      await phone.stripe.check();
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expectNothingCreated(w);
      expect(await phone.key, key, reason: 'the key works on');

      await accept(phone);
      await phone.stripe.check();
      expect(w.stripe.endpoints, hasLength(1));
      expect(verdict(phone), isNot(StripeCheckVerdict.needsTerms));
    });

    test('an uploaded profile: the webhook waits for the acceptance',
        () async {
      // As the upload leaves it: a tip link, a key here, no connection.
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand(link: w.stripe.addLink());
      final phone = await w.device(terms: null);
      await phone.secure.writeDeviceKey(StripeWorld.band, key);
      await phone.container.read(appStateProvider.notifier).refreshStripe();

      await phone.stripe.check();
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expectNothingCreated(w);

      await accept(phone);
      await phone.stripe.check();
      expect(w.stripe.endpoints, hasLength(1));
    });

    /// Connected and working, and then the terms change.
    Future<(StripeWorld, StripeDevice)> connectedUnderOldTerms() async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await phone.stripe.testConnection();
      await w.db.doc('users/${StripeWorld.uid}').update({
        'termsAcceptance': {'version': '2020-01-01'},
      });
      await pumpEventQueue();
      w.stripe.requests.clear();
      w.liveTips.calls.clear();
      return (w, phone);
    }

    test('a working webhook goes on under the old terms', () async {
      final (w, phone) = await connectedUnderOldTerms();
      expect(await phone.stripe.check(), isTrue);
      expect(verdict(phone), isNot(StripeCheckVerdict.needsTerms));
      expect(w.stripe.writes, isEmpty);
      expect(w.stripe.endpoints, hasLength(1));
    });

    test('the repair waits for the acceptance', () async {
      final (w, phone) = await connectedUnderOldTerms();
      w.stripe.endpoints.clear();
      await phone.stripe.check();
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expectNothingCreated(w);

      await accept(phone);
      await phone.stripe.check();
      expect(w.stripe.endpoints, hasLength(1));
    });

    test('a repair that cannot ask creates nothing', () async {
      final (w, phone) = await connectedUnderOldTerms();
      w.stripe.endpoints.clear();
      final repo = phone.container.read(accountDataRepositoryProvider)
          as FirestoreRepository;
      repo.serverDocOverride = (ref) async =>
          ref.path == 'users/${StripeWorld.uid}'
              ? throw FirebaseException(plugin: 'firestore', code: 'unavailable')
              : await ref.get();
      await phone.stripe.check();
      expectNothingCreated(w);
    });

    test('a connect that was cut off waits with its notes, then finishes',
        () async {
      final w = StripeWorld()..stripe.allow(key);
      await w.addBand();
      final phone = await w.device();
      w.liveTips.unreachable = 'stripeHookReserve';
      await expectLater(phone.stripe.connect(key, draft: StripeDevice.draft),
          failsWith(StripeConnectFailure.server));
      w.liveTips.unreachable = null;
      await w.db
          .doc('users/${StripeWorld.uid}')
          .update({'termsAcceptance': FieldValue.delete()});
      w.stripe.requests.clear();
      w.liveTips.calls.clear();

      await phone.stripe.check();
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expectNothingCreated(w);

      await accept(phone);
      await phone.stripe.check();
      await pumpEventQueue();
      expect(w.stripe.links, hasLength(1));
      expect(w.stripe.endpoints, hasLength(1));
      expect(await phone.key, key);
    });

    testWidgets('accepting the notice is enough to go on', (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand(link: w.stripe.addLink());
        phone = await w.device(terms: null);
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
      });
      await tester.pumpWidget(UncontrolledProviderScope(
        container: phone.container,
        child: const StripeKeyGuard(child: SizedBox()),
      ));
      // The guard's own work runs in the test's zone.
      Future<void> settle() async {
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await settle();
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expectNothingCreated(w);

      await tester.runAsync(() => accept(phone));
      await settle();
      expect(w.stripe.endpoints, hasLength(1));
    });

    testWidgets('accepting while the check has just asked is enough too',
        (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice phone;
      var asked = 0;
      await tester.runAsync(() async {
        await w.addBand(link: w.stripe.addLink());
        phone = await w.device(terms: null);
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        // The first answer is older than the acceptance, but arrives later.
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        repo.serverDocOverride = (ref) async {
          final answer = await ref.get();
          if (ref.path == 'users/${StripeWorld.uid}' && asked++ == 0) {
            await accept(phone);
            expect(phone.container.read(termsAcceptedProvider).value, isTrue);
            expect(verdict(phone), isNull);
          }
          return answer;
        };
      });
      await tester.pumpWidget(UncontrolledProviderScope(
        container: phone.container,
        child: const StripeKeyGuard(child: SizedBox()),
      ));
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(asked, greaterThan(1));
      expect(w.stripe.endpoints, hasLength(1));
      expect(verdict(phone), isNot(StripeCheckVerdict.needsTerms));
    });

    testWidgets('a server that keeps saying no is not asked in a loop',
        (tester) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice phone;
      var asked = 0;
      await tester.runAsync(() async {
        await w.addBand(link: w.stripe.addLink());
        phone = await w.device(terms: null, also: [
          termsAcceptedProvider.overrideWith((ref) => Stream.value(true)),
        ]);
        await phone.secure.writeDeviceKey(StripeWorld.band, key);
        await phone.container.read(appStateProvider.notifier).refreshStripe();
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        repo.serverDocOverride = (ref) {
          if (ref.path == 'users/${StripeWorld.uid}') asked++;
          return ref.get();
        };
      });
      await tester.pumpWidget(UncontrolledProviderScope(
        container: phone.container,
        child: const StripeKeyGuard(child: SizedBox()),
      ));
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(verdict(phone), StripeCheckVerdict.needsTerms);
      expect(asked, 2);
      expectNothingCreated(w);
    });
  });

  group('the line beside the button:', () {
    Future<void> open(
        WidgetTester tester, StripeDevice device, Widget child) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      // The test font is twice as wide as the app's.
      tester.platformDispatcher.textScaleFactorTestValue = 0.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: device.container,
        child: MaterialApp(
          localizationsDelegates: kTestL10nDelegates,
          theme: buildLightTheme(),
          home: child,
        ),
      ));
      await tester.runAsync(pumpEventQueue);
      await tester.pumpAndSettle();
    }

    final screens = <String, Widget Function()>{
      'the first connection': () => const ConnectScreen(),
      'the three steps': () => const StripeStepsScreen(paste: true),
      'Settings': () => const StripeSettingsView(),
    };
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      Future<(StripeWorld, StripeDevice)> on(WidgetTester tester,
          {String? terms,
          bool guest = false,
          List<Override> also = const []}) async {
        final w = StripeWorld()..stripe.allow(key);
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand();
          phone = await w.device(terms: terms, guest: guest, also: also);
        });
        await open(tester, phone, screen());
        return (w, phone);
      }

      testWidgets('$name: shown, and the press accepts', (tester) async {
        final (w, phone) = await on(tester);
        expect(find.byType(LegalNotice), findsOneWidget);
        expect(
            tester.getBottomLeft(find.byType(LegalNotice)).dy,
            lessThanOrEqualTo(
                tester.getTopLeft(find.byType(LtPrimaryButton).last).dy));
        final seen = watchWrites(w);
        await tester.enterText(find.byType(TextField).last, key);
        await tester.pump();
        await tester.tap(find.byType(LtPrimaryButton).last);
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.runAsync(() async {
          expect(await acceptance(w), containsPair('version', kTermsVersion));
          expect(await phone.key, key);
        });
        expect(seen, isNotEmpty);
        expect(seen, everyElement(kTermsVersion));
      });

      Future<void> press(WidgetTester tester) async {
        await tester.tap(find.byType(LtPrimaryButton).last);
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      testWidgets('$name: an app that cannot tell shows it after the error, '
          'and only the next press accepts', (tester) async {
        // As after a failed watch of the account.
        final (w, phone) = await on(tester, also: [
          termsAcceptedProvider.overrideWith((ref) => Stream.value(null)),
        ]);
        expect(find.byType(LegalNotice), findsNothing);
        await tester.enterText(find.byType(TextField).last, key);
        await tester.pump();
        await press(tester);
        expect(find.textContaining('Read the line above the button'),
            findsOneWidget);
        expect(find.byType(LegalNotice), findsOneWidget);
        expectNothingCreated(w);
        await tester.runAsync(() async => expect(await acceptance(w), isNull));

        final seen = watchWrites(w);
        await press(tester);
        await tester.runAsync(() async {
          expect(await acceptance(w), containsPair('version', kTermsVersion));
          expect(await phone.key, key);
        });
        expect(seen, isNotEmpty);
        expect(seen, everyElement(kTermsVersion));
      });

      testWidgets('$name: the key on the keyboard does not accept',
          (tester) async {
        final (w, _) = await on(tester);
        await tester.enterText(find.byType(TextField).last, key);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(pumpEventQueue);
          await tester.pump(const Duration(milliseconds: 50));
        }
        expectNothingCreated(w);
        await tester.runAsync(() async => expect(await acceptance(w), isNull));
      });

      testWidgets('$name: not for an artist who has accepted', (tester) async {
        await on(tester, terms: kTermsVersion);
        expect(find.byType(LtPrimaryButton), findsWidgets);
        expect(find.byType(LegalNotice), findsNothing);
      });

      testWidgets('$name: not for a guest', (tester) async {
        await on(tester, guest: true);
        expect(find.byType(LtPrimaryButton), findsWidgets);
        expect(find.byType(LegalNotice), findsNothing);
      });
    }
  });
}
