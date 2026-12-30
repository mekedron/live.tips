import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// TIP-171: the stage of a running set shows the profile's Stripe link. Nothing
/// that gives the profile another one switches that off before the set is over.
void main() {
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  final sameAccount = fakeKey('efgh');
  final other = fakeKey('wxyz');
  const refusal = 'This would switch off the QR code of your running set. Stop '
      'the set first, then try again.';

  late StripeWorld w;

  setUp(() => w = StripeWorld()
    ..stripe.allow(key)
    ..stripe.allow(sameAccount)
    ..stripe.allow(other, account: 'B'));

  bool on(String link) => w.stripe.links[link]!['active'] == true;

  /// The set of the stage: on another device, with the link the band has now.
  Future<void> setRuns(bool runs, {bool gone = false}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return w.db.doc('users/${StripeWorld.uid}/live/current').set({
      'active': runs,
      'bandId': band,
      'sessionId': 'set_1',
      'startedAtMs': now,
      'goalMinor': 10000,
      'currency': 'eur',
      'leaderDeviceId': 'tablet',
      'leaderLeaseUntilMs': gone ? now - 600000 : now + 45000,
    });
  }

  Future<StripeDevice> connected({List<Override> also = const []}) async {
    await w.addBand();
    final phone = await w.device(also: also);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await pumpEventQueue(times: 200);
    return phone;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> show(
      WidgetTester tester, ProviderContainer on, Widget page) async {
    tester.view
      ..physicalSize = const Size(700, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      key: UniqueKey(),
      container: on,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        locale: const Locale('en'),
        theme: buildLightTheme(),
        home: const Scaffold(body: Text('below')),
      ),
    ));
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.tap(what);
    await settle(tester);
  }

  Future<void> changeCurrency(WidgetTester tester) async {
    await tap(tester, find.textContaining('EUR —'));
    await tap(tester, find.textContaining('USD —'));
    await tap(tester, find.text('Save changes'));
  }

  /// What the artist does on each page.
  final ways = <String, (Widget, Future<void> Function(WidgetTester))>{
    'another currency': (const AccountDetailsScreen(), changeCurrency),
    '"Create new tip link"': (
      const JarSetupScreen(recreate: true),
      (tester) => tap(tester, find.text('Create my tip link')),
    ),
    'a key of another Stripe account': (
      const StripeKeyScreen(),
      (tester) async {
        await tester.enterText(find.byType(TextField), other);
        await tap(tester, find.text('Use this key'));
        await tap(tester, find.text('Change account'));
      }
    ),
  };

  for (final MapEntry(key: what, value: (page, act)) in ways.entries) {
    testWidgets('$what waits for the end of the set, and nothing is changed',
        (tester) async {
      final phone = (await tester.runAsync(connected))!;
      final tip = phone.app.tipJar!.paymentLinkId;
      await tester.runAsync(() => setRuns(true));
      final before = await tester.runAsync(w.bandData);
      final links = w.stripe.links.length;
      await show(tester, phone.container, page);
      await act(tester);
      expect(find.text('Replace your Stripe link?'), findsNothing);
      expect(find.text(refusal), findsOneWidget);
      expect(on(tip), isTrue);
      expect(w.stripe.links, hasLength(links));
      expect(await tester.runAsync(w.bandData), before);
      expect(await tester.runAsync(() => phone.key), key);
    });

    testWidgets('$what: nothing is changed without an answer about a set',
        (tester) async {
      final phone = (await tester.runAsync(() => connected(also: [
            setOnServerProvider.overrideWithValue((_) async =>
                throw FirebaseException(
                    plugin: 'firestore', code: 'unavailable')),
          ])))!;
      final tip = phone.app.tipJar!.paymentLinkId;
      final before = await tester.runAsync(w.bandData);
      final links = w.stripe.links.length;
      await show(tester, phone.container, page);
      await act(tester);
      expect(find.text('Replace your Stripe link?'), findsNothing);
      expect(find.textContaining('Check the network'), findsOneWidget);
      expect(on(tip), isTrue);
      expect(w.stripe.links, hasLength(links));
      expect(await tester.runAsync(w.bandData), before);
    });
  }

  group('"Create new tip link", when the link is made:', () {
    const live = 'Your tip link is live!';

    /// The page shows the new link, and the profile still has [tip].
    Future<({StripeDevice phone, String tip, String made})> created(
        WidgetTester tester) async {
      final phone = (await tester.runAsync(connected))!;
      final tip = phone.app.tipJar!.paymentLinkId;
      await show(
          tester, phone.container, const JarSetupScreen(recreate: true));
      await tap(tester, find.text('Create my tip link'));
      expect(find.text(live), findsOneWidget);
      final made = w.stripe.links.keys.last;
      expect(made, isNot(tip));
      expect(on(made), isTrue);
      return (phone: phone, tip: tip, made: made);
    }

    Future<void> back(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await settle(tester);
    }

    testWidgets('a set that starts then keeps the old one, and the artist can '
        'leave', (tester) async {
      final (:phone, :tip, :made) = await created(tester);
      await tester.runAsync(() => setRuns(true));
      await tap(tester, find.text('Done'));
      expect(find.text(refusal), findsOneWidget);
      expect(find.text(live), findsNothing);
      expect(on(made), isFalse);
      expect(on(tip), isTrue);
      expect(phone.app.tipJar!.paymentLinkId, tip);
      await tap(tester, find.byType(BackButton));
      expect(find.text('below'), findsOneWidget);
    });

    testWidgets('one that Stripe did not switch off then goes off later',
        (tester) async {
      final (:phone, :tip, :made) = await created(tester);
      await tester.runAsync(() => setRuns(true));
      w.stripe.lost = 'POST';
      await tap(tester, find.text('Done'));
      expect(find.text(live), findsNothing);
      expect(on(made), isTrue);
      w.stripe.lost = null;
      await tester.runAsync(() => setRuns(false));
      final again = (await tester.runAsync(() => w.device(restarts: phone)))!;
      await tester.runAsync(() async {
        await again.stripe.check();
        await pumpEventQueue(times: 200);
      });
      expect(on(made), isFalse);
      expect(on(tip), isTrue);
    });

    testWidgets('Back does what "Done" does', (tester) async {
      final (:phone, :tip, :made) = await created(tester);
      await back(tester);
      await settle(tester);
      expect(find.text('below'), findsOneWidget);
      expect(phone.app.tipJar!.paymentLinkId, made);
      expect(on(made), isTrue);
      expect(on(tip), isFalse);
    });

    testWidgets('Back during a set says why, and the next one leaves',
        (tester) async {
      final (:phone, :tip, :made) = await created(tester);
      await tester.runAsync(() => setRuns(true));
      await back(tester);
      expect(find.text(refusal), findsOneWidget);
      expect(on(made), isFalse);
      await back(tester);
      expect(find.text('below'), findsOneWidget);
      expect(phone.app.tipJar!.paymentLinkId, tip);
      expect(on(tip), isTrue);
    });

    for (final ms in [0, 20, 60, 100, 200, 600]) {
      testWidgets('Back twice closes only this page, with $ms ms for each answer',
          (tester) async {
        final (:phone, :tip, :made) = await created(tester);
        w.stripe.slow =
            (_, _) => Future<void>.delayed(Duration(milliseconds: ms));
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 10));
        await tester.binding.handlePopRoute();
        for (var i = 0; i < 300; i++) {
          await tester.runAsync(() => pumpEventQueue(times: 5));
          await tester.pump(const Duration(milliseconds: 10));
        }
        await settle(tester);
        expect(find.text('below'), findsOneWidget);
        expect(find.byType(JarSetupScreen), findsNothing);
        expect(phone.app.tipJar!.paymentLinkId, made);
        expect(on(made), isTrue);
        expect(on(tip), isFalse);
      });
    }

    testWidgets('"Done" closes the page also from under another one',
        (tester) async {
      final (:phone, tip: _, :made) = await created(tester);
      w.stripe.slow =
          (_, _) => Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.tap(find.text('Done'));
      await tester.pump(const Duration(milliseconds: 10));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('above'))));
      await settle(tester);
      await settle(tester);
      expect(phone.app.tipJar!.paymentLinkId, made);
      expect(find.text('above'), findsOneWidget);
      navigator.pop();
      await settle(tester);
      expect(find.text('below'), findsOneWidget);
    });

    group('the profile is deleted on another device:', () {
      Future<({StripeDevice phone, String tip, String made})> gone(
          WidgetTester tester) async {
        final all = await created(tester);
        await tester.runAsync(() async {
          await w.addBand(id: 'acc_other', name: 'Other');
          await pumpEventQueue(times: 200);
          await w.bandDoc().delete();
          await pumpEventQueue(times: 200);
        });
        await settle(tester);
        expect(all.phone.app.accountId, 'acc_other');
        return all;
      }

      for (final how in ['Back', 'Done']) {
        testWidgets('"$how" leaves, and the new link goes off',
            (tester) async {
          final (phone: _, tip: _, :made) = await gone(tester);
          how == 'Back'
              ? await back(tester)
              : await tap(tester, find.text('Done'));
          expect(find.text('below'), findsOneWidget);
          expect(on(made), isFalse);
        });
      }

      testWidgets('without Stripe the new link is remembered, and goes off '
          'later', (tester) async {
        final (:phone, tip: _, :made) = await gone(tester);
        w.stripe.lost = 'POST';
        await back(tester);
        expect(find.text('below'), findsOneWidget);
        expect(on(made), isTrue);
        w.stripe.lost = null;
        await tester.runAsync(() async {
          await phone.stripe.forgetDeletedBands();
          await pumpEventQueue(times: 200);
        });
        expect(on(made), isFalse);
      });
    });

    testWidgets('after "Done" has failed Back leaves, and the link goes off',
        (tester) async {
      final (:phone, :tip, :made) = await created(tester);
      w.liveTips.unreachable = 'stripeLinksSync';
      await tap(tester, find.text('Done'));
      expect(find.text(live), findsOneWidget);
      expect(find.textContaining('Check the network'), findsOneWidget);
      await back(tester);
      await settle(tester);
      expect(find.text('below'), findsOneWidget);
      expect(phone.app.tipJar!.paymentLinkId, tip);
      expect(on(made), isFalse);
      expect(on(tip), isTrue);
    });
  });

  testWidgets('another currency: a set that starts at the question refuses, too',
      (tester) async {
    final phone = (await tester.runAsync(connected))!;
    final tip = phone.app.tipJar!.paymentLinkId;
    await show(tester, phone.container, const AccountDetailsScreen());
    await changeCurrency(tester);
    expect(find.text('Replace your Stripe link?'), findsOneWidget);
    await tester.runAsync(() => setRuns(true));
    final links = w.stripe.links.length;
    await tap(tester, find.text('Replace link'));
    expect(find.text(refusal), findsOneWidget);
    expect(phone.app.tipJar!.paymentLinkId, tip);
    expect(on(tip), isTrue);
    expect(w.stripe.links, hasLength(links));
  });

  test('another currency works when the device of the set is gone', () async {
    final phone = await connected();
    final tip = phone.app.tipJar!.paymentLinkId;
    await setRuns(true, gone: true);
    await phone.stripe.saveDetails(
        name: 'Neon Foxes', currency: 'nok', thankYouMessage: 'Thanks');
    await pumpEventQueue(times: 200);
    expect(phone.app.currency, 'nok');
    expect(on(tip), isFalse);
  });

  test('the name can change, and a key of the same account can be connected',
      () async {
    final phone = await connected();
    final tip = phone.app.tipJar!.paymentLinkId;
    await setRuns(true);
    await phone.stripe.saveDetails(
        name: 'The Foxes', currency: 'eur', thankYouMessage: 'Thanks');
    await phone.stripe.connect(sameAccount, draft: StripeDevice.draft);
    await pumpEventQueue(times: 200);
    expect(phone.app.tipJar!.displayName, 'The Foxes');
    expect(phone.app.tipJar!.paymentLinkId, tip);
    expect(await phone.key, sameAccount);
    expect(on(tip), isTrue);
  });

  testWidgets('a link that waits to go off stays on until the set is over',
      (tester) async {
    final phone = (await tester.runAsync(connected))!;
    final tip = phone.app.tipJar!.paymentLinkId;
    // Stripe does not answer when the old link is to go off.
    w.stripe.onRequest = (path) async {
      if (path == 'payment_links/$tip' &&
          w.stripe.requests.last.method == 'POST') {
        throw http.ClientException('offline');
      }
    };
    await tester.runAsync(() async {
      await phone.stripe.saveDetails(
          name: 'Neon Foxes', currency: 'nok', thankYouMessage: 'Thanks');
      await pumpEventQueue(times: 200);
    });
    w.stripe.onRequest = null;
    expect(phone.app.tipJar!.paymentLinkId, isNot(tip));
    expect(on(tip), isTrue);

    // The tablet has not heard of the new link, and starts with the old one.
    await tester.runAsync(() => setRuns(true));
    final again = (await tester.runAsync(() => w.device(restarts: phone)))!;
    await show(
        tester, again.container, const StripeKeyGuard(child: Text('app')));
    await settle(tester);
    expect(on(tip), isTrue);

    await tester.runAsync(() => setRuns(false));
    await settle(tester);
    expect(on(tip), isFalse);
    expect(on(again.app.tipJar!.paymentLinkId), isTrue);
  });

  test('a change of the Stripe account that was cut off goes on after the set',
      () async {
    final phone = await connected();
    final tip = phone.app.tipJar!.paymentLinkId;
    w.liveTips.before = (name) async {
      if (name == 'stripeHookActivate') throw StateError('the app was closed');
    };
    await expectLater(
        phone.stripe
            .connect(other, draft: StripeDevice.draft, changeAccount: true),
        throwsA(anything));
    w.liveTips.before = null;

    await setRuns(true);
    final again = await w.device(restarts: phone);
    await again.stripe.check();
    await pumpEventQueue(times: 200);
    expect(on(tip), isTrue);
    expect(again.app.tipJar!.paymentLinkId, tip);

    await setRuns(false);
    await again.stripe.check();
    await pumpEventQueue(times: 200);
    expect(on(tip), isFalse);
    expect(await again.key, other);
  });

  group('without an account', () {
    late ProviderContainer container;

    setUp(() async {
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(
            await seededStore(accountId: band, bandName: 'Neon Foxes')),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        initialRelaySecretProvider.overrideWithValue(null),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        relayChannelFactoryProvider.overrideWithValue(
            ({required demo, required jar, required secret}) => null),
      ]);
      addTearDown(container.dispose);
      container.listen(appStateProvider, (_, _) {});
    });

    Future<void> connect(String key) async {
      final requests =
          StripeRequests(StripeClient(key, httpClient: w.stripe.client()));
      try {
        await container.read(stripeKeyProvider.notifier).connectWithoutAccount(
            requests, container.read(accountDataRepositoryProvider), band, key,
            draft: StripeDevice.draft);
      } finally {
        requests.close();
        await pumpEventQueue(times: 200);
      }
    }

    String tip() => container.read(appStateProvider).tipJar!.paymentLinkId;

    test('a key of another Stripe account waits for the end of the set',
        () async {
      await connect(key);
      final old = tip();
      final set = container.read(liveSessionProvider.notifier);
      await set.start(goalMinor: 10000);
      final links = w.stripe.links.length;
      await expectLater(connect(other), throwsA(isA<SetRuns>()));
      expect(tip(), old);
      expect(on(old), isTrue);
      expect(w.stripe.links, hasLength(links));

      await set.stop();
      await connect(other);
      expect(tip(), isNot(old));
      expect(on(old), isFalse);
    });

    testWidgets('a key of the same account is taken, and the old link goes off '
        'after the set', (tester) async {
      await tester.runAsync(() => connect(key));
      final old = tip();
      final set = container.read(liveSessionProvider.notifier);
      await show(tester, container, const StripeKeyGuard(child: Text('app')));
      await tester.runAsync(() => set.start(goalMinor: 10000));
      await tester.runAsync(() => connect(sameAccount));
      await settle(tester);
      expect(tip(), isNot(old));
      expect(on(old), isTrue);

      await tester.runAsync(set.stop);
      await settle(tester);
      expect(on(old), isFalse);
      expect(on(tip()), isTrue);
    });
  });
}
