import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/features/account/signed_out.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/ended_account.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// TIP-147: the sign-in ends while something is being changed at Stripe. The
/// account could not learn of the change, so there is none.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final key = fakeKey('abcd');
  final other = fakeKey('wxyz');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<(StripeWorld, StripeDevice, AccountSessions)> connected(
      WidgetTester tester, {bool newFlow = true}) async {
    final sessions = twoAccountSessions();
    final w = StripeWorld()
      ..stripe.allow(key, account: 'A')
      ..stripe.allow(other, account: 'A');
    late StripeDevice phone;
    await tester.runAsync(() async {
      await sessions.restore();
      await w.addBand();
      phone = await w.device(sessions: sessions, also: [
        newFlowReleaseProvider
            .overrideWithValue(newFlow ? NewFlow.everyone : NewFlow.off),
      ]);
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
    });
    expect(phone.app.tipJar, isNotNull);
    return (w, phone, sessions);
  }

  Future<void> end(AccountSessions sessions) =>
      sessions.sessionFor(StripeWorld.uid)!.auth.signOut();

  /// What was changed at Stripe since [from].
  List<String> changes(StripeWorld w, int from) => [
        for (final request in w.stripe.requests.skip(from))
          if (request.method != 'GET') '${request.method} ${request.path}',
      ];

  Future<void> openSteps(WidgetTester tester, StripeDevice phone) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const Scaffold(body: Text('Home')),
      ),
    ));
    unawaited(tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(
            builder: (_) => const JarSetupScreen(recreate: true))));
    await settle(tester);
    expect(find.byType(TextField), findsWidgets);
  }

  void expectSignedOut(StripeDevice phone) {
    expect(phone.container.read(endedAccountProvider)?.id, StripeWorld.uid);
    expect(find.byType(SignedOutBody), findsOneWidget);
    expect(find.text('You are signed out'), findsOneWidget);
    // A page without a way back would be one more dead end.
    expect(find.byType(BackButton), findsOneWidget);
  }

  for (final newFlow in [true, false]) {
    group(newFlow ? 'with the new flow' : 'without the new flow', () {
      testWidgets('it ends while the steps are open', (tester) async {
        final (w, phone, sessions) = await connected(tester, newFlow: newFlow);
        await openSteps(tester, phone);
        final before = w.stripe.requests.length;
        await end(sessions);
        await settle(tester);
        expectSignedOut(phone);
        expect(find.byType(TextField), findsNothing);
        expect(changes(w, before), isEmpty);
        await tester.tap(find.byType(BackButton));
        await settle(tester);
        expect(find.text('Home'), findsOneWidget);
      });

      testWidgets('it ends while Stripe is asked whether the key fits',
          (tester) async {
        final (w, phone, sessions) = await connected(tester, newFlow: newFlow);
        await openSteps(tester, phone);
        final before = w.stripe.requests.length;
        var asked = false;
        w.stripe.fails = (path, _) {
          if (!asked) unawaited(end(sessions));
          asked = true;
          return false;
        };
        await tester.tap(find.byType(LtPrimaryButton));
        await settle(tester);
        expect(asked, isTrue);
        expectSignedOut(phone);
        expect(changes(w, before), isEmpty);
      });

      testWidgets('it ends when the new link is there, before "Done"',
          (tester) async {
        final (w, phone, sessions) = await connected(tester, newFlow: newFlow);
        await openSteps(tester, phone);
        await tester.tap(find.byType(LtPrimaryButton));
        await settle(tester);
        expect(find.text('Your tip link is live!'), findsOneWidget);
        final before = w.stripe.requests.length;
        await end(sessions);
        await settle(tester);
        expectSignedOut(phone);
        expect(find.text('Your tip link is live!'), findsNothing);
        expect(changes(w, before), isEmpty);
      });
    });
  }

  testWidgets('it ends while the key of another Stripe account is checked',
      (tester) async {
    final (w, phone, sessions) = await connected(tester);
    final before = w.stripe.requests.length;
    w.stripe.allow(other, account: 'B');
    var asked = false;
    w.stripe.fails = (path, _) {
      if (!asked) unawaited(end(sessions));
      asked = true;
      return false;
    };
    Object? failure;
    await tester.runAsync(() async {
      try {
        await phone.stripe
            .connect(other, draft: StripeDevice.draft, changeAccount: true);
      } catch (e) {
        failure = e;
      }
    });
    expect(asked, isTrue);
    expect(failure, isA<StripeConnectException>());
    expect(changes(w, before), isEmpty);
    expect(await phone.key, key, reason: 'the profile keeps its key');
  });

  testWidgets('it ends while another currency is saved', (tester) async {
    final (w, phone, sessions) = await connected(tester);
    final before = w.stripe.requests.length;
    var asked = false;
    w.stripe.fails = (path, _) {
      if (!asked) unawaited(end(sessions));
      asked = true;
      return false;
    };
    Object? failure;
    await tester.runAsync(() async {
      try {
        await phone.stripe.saveDetails(
            name: 'Neon Foxes', currency: 'nok', thankYouMessage: 'Thanks');
      } catch (e) {
        failure = e;
      }
    });
    expect(asked, isTrue);
    expect(failure, isA<DetailsNotSaved>());
    expect(changes(w, before), isEmpty);
  });
}
