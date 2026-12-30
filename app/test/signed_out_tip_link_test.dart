import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException, UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/account/signed_out.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/stripe/stripe_connected_view.dart';
import 'package:live_tips/features/stripe/stripe_move_card.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/tip_page/tip_page_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/new_flow.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// TIP-148: the account's sign-in has ended by itself. It could not keep a new
/// link, so none is made, and the artist reads what to do. The pages say it
/// themselves ([SignedInOnly]), and no dialog comes on top of them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 30));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  AccountSessions session() {
    var slots = {StripeWorld.uid: 'acct_slot_0'};
    return AccountSessions(
      readSlots: () => slots,
      saveSlots: (next) async => slots = Map.of(next),
      openApp: (name) async => SessionHandles(
          auth: MockFirebaseAuth(
              // A slot of a new sign-in is empty.
              signedIn: name == 'acct_slot_0',
              mockUser: _Artist([
                UserInfo.fromJson(const {
                  'providerId': 'google.com',
                  'uid': 'g',
                  'isAnonymous': false,
                  'isEmailVerified': true,
                }),
              ]))),
      closeApp: (_) async {},
    );
  }

  /// The server ends the sign-in, and this device does not hear of it before it
  /// asks. The library then signs the user out, and only after that says why.
  void endUnheard(_Scene s) {
    final auth = s.sessions.sessionFor(StripeWorld.uid)!.auth;
    (auth.currentUser! as _Artist).ends = () async {
      await auth.signOut();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    };
  }

  /// What was changed at Stripe since [from].
  List<String> changes(StripeWorld w, int from) => [
        for (final request in w.stripe.requests.skip(from))
          if (request.method != 'GET') '${request.method} ${request.path}',
      ];

  /// Home of an artist with a Stripe link, or with a tip page. Riverpod's debug
  /// check refuses a [page] that is covered during a sign-in and wakes up later.
  Future<_Scene> home(WidgetTester tester,
      {required bool stripe,
      bool guest = false,
      bool newFlow = false,
      Widget page = const HomeScreen()}) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sessions = session();
    final w = StripeWorld()..stripe.allow(key);
    final pages = FakeCallables({
      'createJar': (_) => const {
            'jarId': 'jar_2',
            'secret': 's2',
            'tipUrl': 'https://tip.live.tips/t/jar_2',
          },
    });
    late StripeDevice phone;
    await tester.runAsync(() async {
      await sessions.restore();
      await w.addBand();
      phone = await w.device(guest: guest, sessions: sessions, also: [
        relayClientProvider.overrideWithValue(fakeRelayClient(pages)),
        if (newFlow)
          newFlowReleaseProvider.overrideWithValue(NewFlow.everyone),
        slotAuthServiceFactoryProvider.overrideWith((ref) => _AsBefore.new),
      ]);
      if (stripe) {
        await phone.stripe.connect(key, draft: StripeDevice.draft);
      } else {
        await phone.container.read(appStateProvider.notifier).setRelayJar(
            phone.container.read(accountDataRepositoryProvider),
            StripeWorld.band,
            const RelayJar(
                jarId: 'jar_1',
                tipUrl: 'https://tip.live.tips/t/jar_1',
                artistName: 'Neon Foxes',
                currency: 'eur',
                revolutUsername: 'foxes',
                createdAtMs: 1),
            's1');
      }
      await pumpEventQueue();
    });
    // The bell on Home would wake this up inside of a frame.
    phone.container.listen(unreadNotificationsProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(body: page),
      ),
    ));
    await settle(tester);
    return (w: w, phone: phone, sessions: sessions, pages: pages);
  }

  Future<void> end(WidgetTester tester, _Scene s) async {
    await tester.runAsync(
        () => s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut());
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await settle(tester);
  }

  /// The second tap comes before the button is built anew.
  Future<void> twice(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.tap(what, warnIfMissed: false);
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  final newLink = find.text('Create new tip link').last;
  final newPage = find.text('New tip page link').last;
  final signedOut = find.text('You are signed out');
  final live = find.text('Your tip link is live!');
  final dialog = find.byType(AlertDialog);
  final signedOutDialog = find.descendant(of: dialog, matching: signedOut);

  void expectPageSaysSo() {
    expect(find.byType(SignedOutBody), findsOneWidget);
    expect(signedOut, findsOneWidget);
    expect(dialog, findsNothing);
  }

  testWidgets('"Create new tip link" asks for the sign-in, and then makes one',
      (tester) async {
    final s = await home(tester, stripe: true);
    final before = s.w.stripe.requests.length;
    final old = s.phone.app.tipJar!.paymentLinkId;
    await end(tester, s);
    expect(signedOut, findsOneWidget);
    expect(find.text('Create new tip link'), findsNothing);
    expect(changes(s.w, before), isEmpty);

    await tap(tester, find.text('Sign in with Google'));
    expect(s.sessions.isSignedIn(StripeWorld.uid), isTrue);
    await tap(tester, newLink);
    await tap(tester, find.byType(LtPrimaryButton).last);
    expect(live, findsOneWidget);
    await tap(tester, find.text('Done'));
    expect(find.byType(JarSetupScreen), findsNothing);
    final link = s.phone.app.tipJar!.paymentLinkId;
    expect(link, isNot(old));
    expect(s.w.stripe.links[link]!['active'], isTrue);
    await close(tester);
  });

  testWidgets('the sign-in ends while the steps are open', (tester) async {
    final s = await home(tester, stripe: true);
    await tap(tester, newLink);
    final before = s.w.stripe.requests.length;
    await end(tester, s);
    expectPageSaysSo();
    expect(live, findsNothing);
    expect(changes(s.w, before), isEmpty);
    await close(tester);
  });

  testWidgets('it ends while Stripe is asked about the key', (tester) async {
    final s = await home(tester, stripe: true);
    await tap(tester, newLink);
    final before = s.w.stripe.requests.length;
    var asked = false;
    s.w.stripe.fails = (path, _) {
      if (!asked) {
        s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut().ignore();
      }
      asked = true;
      return false;
    };
    await tap(tester, find.byType(LtPrimaryButton).last);
    expect(asked, isTrue);
    expectPageSaysSo();
    expect(changes(s.w, before), isEmpty);
    await close(tester);
  });

  testWidgets('it ends before "Done": the band keeps its link, and the page '
      'starts afresh after the sign-in', (tester) async {
    final s = await home(tester, stripe: true, page: const Text('Home'));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(
            builder: (_) => const JarSetupScreen(recreate: true)));
    await settle(tester);
    await tap(tester, find.byType(LtPrimaryButton).last);
    expect(live, findsOneWidget);
    final before = s.w.stripe.requests.length;
    final link = s.phone.app.tipJar!.paymentLinkId;
    await end(tester, s);
    expectPageSaysSo();
    expect(changes(s.w, before), isEmpty);

    await tap(tester, find.text('Sign in with Google'));
    expect(live, findsNothing);
    expect(s.phone.app.tipJar!.paymentLinkId, link);
    expect(s.w.stripe.links[link]!['active'], isTrue);
    await tap(tester, find.byType(LtPrimaryButton).last);
    await tap(tester, find.text('Done'));
    expect(find.byType(JarSetupScreen), findsNothing);
    expect(s.phone.app.tipJar!.paymentLinkId, s.w.stripe.links.keys.last);
    await close(tester);
  });

  testWidgets('"New tip page link" goes with the sign-in', (tester) async {
    final s = await home(tester, stripe: false);
    await end(tester, s);
    expect(find.text('New tip page link'), findsNothing);
    expect(signedOut, findsOneWidget);
    expect(s.pages.names, isNot(contains('createJar')));
    await close(tester);
  });

  testWidgets('it ends while "New tip page link?" is open', (tester) async {
    final s = await home(tester, stripe: false);
    await tap(tester, newPage);
    await end(tester, s);
    await tap(tester, find.byType(FilledButton).last);
    expect(dialog, findsNothing);
    expect(signedOut, findsOneWidget, reason: 'Home says it');
    expect(s.pages.names, isNot(contains('createJar')));
    await close(tester);
  });

  testWidgets('it turns out to have ended while the new page is made',
      (tester) async {
    final s = await home(tester, stripe: false);
    s.pages.routes['createJar'] = (_) {
      s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut().ignore();
      throw const RelayApiException(
          code: 'unauthenticated', message: 'the sign-in is no longer good');
    };
    await tap(tester, newPage);
    await tap(tester, find.byType(FilledButton).last);
    expect(s.pages.names, contains('createJar'));
    expect(signedOutDialog, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(s.phone.app.relayJar!.jarId, 'jar_1');
    await close(tester);
  });

  testWidgets('it ends while "Done" gives the band the new link: the link '
      'stays on', (tester) async {
    final s = await home(tester, stripe: true, page: const Text('Home'));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(
            builder: (_) => const JarSetupScreen(recreate: true)));
    await settle(tester);
    await tap(tester, find.byType(LtPrimaryButton).last);
    expect(live, findsOneWidget);
    final before = s.w.stripe.requests.length;
    var asked = false;
    s.w.stripe.fails = (path, _) {
      if (!asked) {
        s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut().ignore();
      }
      return asked = true;
    };
    await tap(tester, find.text('Done'));
    expect(asked, isTrue);
    expectPageSaysSo();
    expect(changes(s.w, before), isEmpty);
    await close(tester);
  });

  testWidgets('it has ended and only the server knows: no link is made',
      (tester) async {
    final s = await home(tester, stripe: true);
    await tap(tester, newLink);
    final before = s.w.stripe.requests.length;
    endUnheard(s);
    await tap(tester, find.byType(LtPrimaryButton).last);
    expectPageSaysSo();
    expect(live, findsNothing);
    expect(changes(s.w, before), isEmpty);
    await close(tester);
  });

  for (final (what, page, on) in [
    ('switching the own page on', false, false),
    ('switching it off', true, true),
    ('"Delete tip page"', true, false),
  ]) {
    testWidgets('it has ended and only the server knows: $what changes nothing',
        (tester) async {
      final s = await home(tester,
          stripe: true, newFlow: true, page: const TipPageScreen());
      await tester.runAsync(() async {
        final notifier = s.phone.container.read(appStateProvider.notifier);
        final repo = s.phone.container.read(accountDataRepositoryProvider);
        if (page) {
          await notifier.setRelayJar(
              repo,
              StripeWorld.band,
              const RelayJar(
                  jarId: 'jar_1',
                  tipUrl: 'https://tip.live.tips/t/jar_1',
                  artistName: 'Neon Foxes',
                  currency: 'eur',
                  createdAtMs: 1),
              's1');
        }
        if (!on) {
          await notifier.saveQrMode(repo, StripeWorld.band, QrMode.stripe);
        }
      });
      await settle(tester);
      final before = s.phone.app;
      final asked = s.pages.names.length;
      final delete = what.contains('Delete');
      if (delete) await tap(tester, find.text('Delete tip page'));
      endUnheard(s);
      await tap(tester, delete ? find.text('Delete') : find.byType(Switch));
      expectPageSaysSo();
      expect(s.pages.names.skip(asked), isEmpty);
      expect(s.phone.app.relayJar?.jarId, before.relayJar?.jarId);
      expect(s.phone.app.band.qrMode, before.band.qrMode);
      await close(tester);
    });
  }

  testWidgets('two taps in one instant make one link, and keep it on',
      (tester) async {
    final s = await home(tester, stripe: true, page: const Text('Home'));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(
            builder: (_) => const JarSetupScreen(recreate: true)));
    await settle(tester);
    final before = s.w.stripe.requests.length;
    await twice(tester, find.byType(LtPrimaryButton).last);
    expect(live, findsOneWidget);
    expect(changes(s.w, before).where((c) => c.endsWith('payment_links')),
        hasLength(1));
    await twice(tester, find.text('Done'));
    expect(find.byType(JarSetupScreen), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    final link = s.phone.app.tipJar!.paymentLinkId;
    expect(link, s.w.stripe.links.keys.last);
    expect(s.w.stripe.links[link]!['active'], isTrue);
    await close(tester);
  });

  for (final (name, page) in [
    ('Settings', const StripeKeyScreen()),
    ('the first setup', const ConnectScreen()),
  ]) {
    testWidgets('a key in $name makes no link', (tester) async {
      final s = await home(tester, stripe: true, page: page);
      final before = s.w.stripe.requests.length;
      await end(tester, s);
      expectPageSaysSo();
      expect(find.byType(TextField), findsNothing);
      expect(changes(s.w, before), isEmpty);
      await close(tester);
    });
  }

  testWidgets('"Disconnect Stripe" takes nothing off', (tester) async {
    final s = await home(tester, stripe: true, page: const StripeKeyScreen());
    await end(tester, s);
    final link = s.phone.app.tipJar!.paymentLinkId;
    final before = s.w.stripe.requests.length;
    expectPageSaysSo();
    expect(find.text('Disconnect Stripe'), findsNothing);
    expect(changes(s.w, before), isEmpty);
    expect(s.phone.app.tipJar?.paymentLinkId, link);
    await close(tester);
  });

  group('only the server knows that it has ended:', () {
    final other = fakeKey('wxyz');

    for (final (name, button, guest, page) in [
      ('Settings', 'Use this key', false, const StripeKeyScreen()),
      ('the first setup', 'Connect', false, const ConnectScreen()),
      ('the steps', 'Connect', false,
          const StripeStepsScreen(paste: true)),
      ('the first setup of a guest', 'Connect', true,
          const ConnectScreen()),
    ]) {
      testWidgets('"$button" in $name makes no link', (tester) async {
        final s = await home(tester, stripe: true, guest: guest, page: page);
        s.w.stripe.allow(other);
        endUnheard(s);
        final before = s.w.stripe.requests.length;
        await tester.enterText(find.byType(TextField).last, other);
        await tap(tester, find.text(button));
        expect(guest ? find.text('This guest profile is closed') : signedOut,
            findsOneWidget);
        expect(find.byType(SignedOutBody), findsOneWidget);
        expect(dialog, findsNothing);
        expect(s.w.stripe.requests.skip(before), isEmpty);
        await close(tester);
      });
    }

    testWidgets('the way back in works from there, and then the key does',
        (tester) async {
      final s = await home(tester, stripe: true, page: const StripeKeyScreen());
      s.w.stripe.allow(other);
      endUnheard(s);
      // The page would wake this up inside of a frame.
      s.phone.container.listen(newFlowProvider, (_, _) {});
      await tester.enterText(find.byType(TextField).last, other);
      await tap(tester, find.text('Use this key'));
      await tap(tester, find.text('Sign in with Google'));
      expect(s.sessions.isSignedIn(StripeWorld.uid), isTrue);
      await tester.enterText(find.byType(TextField).last, other);
      await tap(tester, find.text('Use this key'));
      expect(find.byType(StripeConnectedView), findsOneWidget);
      await close(tester);
    });

    testWidgets('"Disconnect Stripe" switches nothing off', (tester) async {
      final s = await home(tester, stripe: true, page: const StripeKeyScreen());
      endUnheard(s);
      final before = s.w.stripe.requests.length;
      await tap(tester, find.text('Disconnect Stripe'));
      expectPageSaysSo();
      expect(s.w.stripe.requests.skip(before), isEmpty);
      await close(tester);
    });

    testWidgets('it ended while "Disconnect Stripe?" was open', (tester) async {
      final s = await home(tester, stripe: true, page: const StripeKeyScreen());
      await tap(tester, find.text('Disconnect Stripe'));
      expect(signedOut, findsNothing);
      endUnheard(s);
      final before = s.w.stripe.requests.length;
      await tap(tester, find.byType(FilledButton).last);
      expectPageSaysSo();
      expect(changes(s.w, before), isEmpty);
      await close(tester);
    });

    testWidgets('"Finish disconnecting" says so, too', (tester) async {
      final s = await home(tester,
          stripe: true, page: const Center(child: StripeHomeCard()));
      await tester.runAsync(() async {
        s.w.liveTips.unreachable = 'stripeDisconnect';
        await expectLater(s.phone.stripe.disconnect(StripeWorld.band),
            throwsA(isA<StripeTipLinkOff>()));
      });
      await settle(tester);
      endUnheard(s);
      final before = s.w.stripe.requests.length;
      await tap(tester, find.text('Finish disconnecting'));
      expect(signedOut, findsOneWidget);
      expect(s.w.stripe.requests.skip(before), isEmpty);
      await close(tester);
    });

    testWidgets('without an answer from the account the work goes on',
        (tester) async {
      final s = await home(tester, stripe: true, page: const StripeKeyScreen());
      s.w.stripe.allow(other);
      (s.sessions.sessionFor(StripeWorld.uid)!.auth.currentUser! as _Artist)
          .offline = true;
      await tester.enterText(find.byType(TextField).last, other);
      await tap(tester, find.text('Use this key'));
      expect(signedOut, findsNothing);
      expect(find.byType(StripeConnectedView), findsOneWidget);
      await close(tester);
    });
  });

  testWidgets('an artist who confirms "Disconnect Stripe" and goes back at once '
      'is disconnected', (tester) async {
    final s = await home(tester, stripe: true, page: const Text('Home'));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator))
      ..push(MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen()));
    await settle(tester);
    await tap(tester, find.text('Disconnect Stripe'));
    // The account takes a moment to answer.
    (s.sessions.sessionFor(StripeWorld.uid)!.auth.currentUser! as _Artist)
        .answersAfter = const Duration(seconds: 1);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pump();
    navigator.pop();
    await tester.pump(const Duration(milliseconds: 500));
    expect(s.phone.app.hasStripe, isTrue);
    await settle(tester);
    expect(find.byType(StripeKeyScreen), findsNothing);
    expect(s.phone.app.hasStripe, isFalse);
    await close(tester);
  });

  testWidgets('two taps on "Disconnect Stripe" in one instant ask once and '
      'close one page', (tester) async {
    final s = await home(tester, stripe: true, page: const Text('Home'));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen()));
    await settle(tester);
    final at = tester.getCenter(find.text('Disconnect Stripe'));
    for (final pointer in [TestPointer(1), TestPointer(2)]) {
      tester.binding
        ..handlePointerEvent(pointer.down(at))
        ..handlePointerEvent(pointer.up());
    }
    await settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tap(tester, find.byType(FilledButton).last);
    expect(s.phone.app.hasStripe, isFalse);
    expect(find.text('Home'), findsOneWidget);
    await close(tester);
  });

  for (final before in [true, false]) {
    testWidgets(
        'a payment method is not saved, and the artist reads why: it ended '
        '${before ? 'before' : 'during'} the save', (tester) async {
      final s = await home(tester,
          stripe: false,
          page: const RelayMethodScreen(method: TipMethod.revolut));
      if (before) {
        await end(tester, s);
      } else {
        s.pages.routes['updateJarProfile'] = (_) {
          s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut().ignore();
          throw const RelayApiException(
              code: 'unauthenticated', message: 'the sign-in is over');
        };
      }
      if (!before) {
        await tester.enterText(find.byType(TextField), 'newfoxes');
        await tap(tester, find.text('Save'));
      }
      expectPageSaysSo();
      expect(find.byType(SnackBar), findsNothing);
      expect(s.phone.app.relayJar!.revolutUsername, 'foxes');
      expect(s.pages.names.contains('updateJarProfile'), !before);
      await close(tester);
    });
  }

  testWidgets('a guest reads what is left to do', (tester) async {
    final s = await home(tester, stripe: false, guest: true);
    s.pages.routes['createJar'] = (_) {
      s.sessions.sessionFor(StripeWorld.uid)!.auth.signOut().ignore();
      throw const RelayApiException(
          code: 'unauthenticated', message: 'the sign-in is no longer good');
    };
    await tap(tester, newPage);
    await tap(tester, find.byType(FilledButton).last);
    expect(
        find.descendant(
            of: dialog, matching: find.text('This guest profile is closed')),
        findsOneWidget);
    await tap(
        tester,
        find.descendant(
            of: dialog, matching: find.text('Remove it and start new')));
    expect(find.byTooltip('Remove from this device'), findsOneWidget);
    await close(tester);
  });

  testWidgets('signed in, nothing asks', (tester) async {
    final s = await home(tester, stripe: false);
    await tap(tester, newPage);
    await tap(tester, find.byType(FilledButton).last);
    expect(signedOut, findsNothing);
    expect(s.pages.names, contains('createJar'));
    await close(tester);
  });
}

typedef _Scene = ({
  StripeWorld w,
  StripeDevice phone,
  AccountSessions sessions,
  FakeCallables pages,
});

// ignore: must_be_immutable
class _Artist extends MockUser {
  _Artist(List<UserInfo> providers)
      : super(uid: StripeWorld.uid, providerData: providers);

  /// What happens here when the server says that the sign-in is over.
  Future<void> Function()? ends;

  Duration answersAfter = Duration.zero;

  /// Asked, the server does not answer.
  bool offline = false;

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async {
    if (forceRefresh && answersAfter > Duration.zero) {
      await Future<void>.delayed(answersAfter);
    }
    if (offline && forceRefresh) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    if (ends case final ends?) {
      await ends();
      throw FirebaseAuthException(code: 'user-disabled');
    }
    return 'token';
  }
}

/// The same artist signs in again.
class _AsBefore extends AuthService {
  _AsBefore(FirebaseAuth super.auth) : _slot = auth;

  final FirebaseAuth _slot;

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async {
    await _slot.signInWithCustomToken('t');
    return const AuthUser(
        uid: StripeWorld.uid,
        kind: AccountKind.google,
        providers: [AccountKind.google]);
  }
}
