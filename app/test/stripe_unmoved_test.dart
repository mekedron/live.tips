import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/security_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/root_world.dart';
import 'package:live_tips/state/stripe_move.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
import 'stripe_world.dart';

/// A band that was connected in an earlier version and has not moved. Its key
/// is deleted and no server function would use one, so everything leads to a
/// new key. A webhook it may have goes on reporting tips.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const askTitle = 'Connect Stripe again';
  const sheetTitle = 'This needs your Stripe key';

  /// The rows of "Clean up in Stripe" that open a webhook.
  final hookRow = find.text("Stripe's reports to live.tips");

  /// What the list shows of the webhook's [address].
  Finder named(String address) => find.textContaining('In Stripe: '
      'https://tip.live.tips/…${address.substring(address.length - 8)}');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pumpAndSettle();
    }
  }

  Future<void> show(WidgetTester tester, StripeDevice device, Widget page,
      {bool settles = true}) async {
    tester.view.physicalSize = const Size(800, 2400);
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
        home: StripeLeftoversHost(
            child: Scaffold(body: page is SecurityScreen ? null : page)),
      ),
    ));
    if (page is SecurityScreen) {
      // As the app opens it: the page goes when its account does.
      unawaited(tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(RootBoundRoute<void>(builder: (_) => page)));
      await tester.pump();
    }
    if (settles) await settle(tester);
  }

  /// Taps each of [buttons] and returns the pages that opened.
  Future<List<String>> opened(WidgetTester tester, Finder buttons) async {
    final urls = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') {
        urls.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (var i = 0; i < tester.widgetList(buttons).length; i++) {
      await tester.tap(buttons.at(i));
    }
    await tester.pump();
    return urls;
  }

  for (final isLive in [true, false]) {
    final mode = isLive ? 'live' : 'test';
    final key = fakeKey('abcd', live: isLive);
    final dashboard = 'https://dashboard.stripe.com/${isLive ? '' : 'test/'}';

    Future<(StripeWorld, StripeDevice)> unmoved(WidgetTester tester,
        {bool jar = true,
        SongRequestSettings? songs,
        List<Override> also = const []}) async {
      final w = StripeWorld()..stripe.allow(key);
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand(
            link: jar ? w.stripe.addLink() : null,
            livemode: isLive,
            connection: StripeWorld.onServer('wxyz', live: isLive),
            settings: songs == null ? null : {'songRequests': songs.toJson()});
        phone = await w.device(also: also);
      });
      expect(phone.app.stripeUnmoved, isTrue);
      return (w, phone);
    }

    Tip webhookTip(String id, {String name = 'Ann'}) => Tip(
          id: id,
          amountMinor: 700,
          currency: 'eur',
          name: name,
          createdAt: DateTime.now(),
          livemode: isLive,
        );

    Future<void> storedBetweenSets(StripeWorld w, String id) => w
        .bandDoc()
        .collection('relayTips')
        .doc(id)
        .set(webhookTip(id).toJson());

    Future<void> storedInASet(StripeWorld w, String id) =>
        w.bandDoc().collection('sessions').doc('set_1').set((LiveSession(
              id: 'set_1',
              startedAt: DateTime.now().subtract(const Duration(hours: 2)),
              currency: 'eur',
              goalMinor: 10000,
              tips: [webhookTip(id, name: 'Ben')],
            )..endedAt = DateTime.now())
                .toJson());

    /// Every way to Stripe ends here, and nothing was changed or asked before.
    Future<void> expectMove(
        WidgetTester tester, StripeWorld w, StripeDevice phone) async {
      expect(find.text(sheetTitle), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(BottomSheet),
              matching: find.textContaining(
                  'None of your signed-in devices has the key')),
          findsOneWidget);
      expect(w.stripe.requests, isEmpty);
      expect(w.liveTips.calls, isEmpty);
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('Connect Stripe')));
      await settle(tester);
      expect(find.byType(StripeStepsScreen), findsOneWidget);
    }

    group('$mode mode:', () {
      testWidgets('Home asks for a new key, with and without the last day',
          (tester) async {
        for (final (ends, says) in [
          (null, 'None of your signed-in devices has the key'),
          (DateTime(2026, 12, 1), 'The last day for this was December\u00A01,\u00A02026'),
        ]) {
          final (_, phone) = await unmoved(tester,
              also: [stripeMoveEndsProvider.overrideWithValue(ends)]);
          await show(tester, phone, const HomeScreen());
          expect(find.text(askTitle), findsOneWidget);
          expect(find.textContaining(says), findsOneWidget);
          await tester
              .tap(find.widgetWithText(FilledButton, 'Connect Stripe'));
          await settle(tester);
          expect(find.byType(StripeStepsScreen), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        }
      });

      for (final jar in [true, false]) {
        testWidgets('the move works, ${jar ? 'and keeps' : 'without'} a tip '
            'link', (tester) async {
          final (w, phone) = await unmoved(tester, jar: jar);
          final before = phone.app.tipJar?.paymentLinkId;
          expect(phone.app.stripeNeedsJar, isFalse,
              reason: 'the page that makes a tip link needs a key');
          await show(tester, phone, const StripeStepsScreen());
          await tester.tap(find.text('I have copied the key'));
          await settle(tester);
          await tester.enterText(find.byType(TextField), key);
          await tester.pump();
          await tester.tap(find.byType(LtPrimaryButton));
          await settle(tester);

          expect(find.text('Stripe is connected'), findsOneWidget);
          expect(phone.app.stripeMoved, isTrue);
          expect(phone.app.canChangeStripe, isTrue);
          expect(await phone.key, key);
          expect(phone.app.isTestMode, !isLive);
          if (jar) expect(phone.app.tipJar!.paymentLinkId, before);
          expect(phone.app.tipJar!.livemode, isLive);
          expect(w.stripe.endpoints, hasLength(1));
          expect(w.everythingOnTheServer, isNot(contains(key)));
        });
      }

      testWidgets('a dead key left on this device: only the move is asked for',
          (tester) async {
        final (w, phone) = await unmoved(tester);
        w.stripe.expired.add(key);
        late StripeDevice again;
        await tester.runAsync(() async {
          await phone.secure.writeDeviceKey(StripeWorld.band, key);
          again = await w.device(restarts: phone);
          await again.stripe.check();
          await again.container.read(appStateProvider.notifier).refreshStripe();
        });
        expect(again.app.apiKey, isNull, reason: 'it is not the band\'s key');
        expect(again.app.usableKey, isNull);
        expect(again.app.keyInUse, isNull);
        expect(again.app.canChangeStripe, isFalse);
        await show(tester, again, const HomeScreen());
        expect(find.text(askTitle), findsOneWidget);
        expect(find.text('Connect Stripe'), findsOneWidget);
        expect(find.textContaining('no longer accepts'), findsNothing);
        expect(w.stripe.requests, isEmpty);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('Settings, Stripe: the card instead of a form',
          (tester) async {
        final (_, phone) = await unmoved(tester);
        await show(tester, phone, const StripeKeyScreen());
        expect(find.text(askTitle), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(LtDangerButton), findsOneWidget);
      });

      testWidgets('a new tip link leads to the move', (tester) async {
        final (w, phone) = await unmoved(tester);
        await show(tester, phone, const HomeScreen());
        final button = find.text('Create new tip link');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await settle(tester);
        await expectMove(tester, w, phone);
      });

      testWidgets('the payment page leads to the move, and nothing is saved',
          (tester) async {
        final (w, phone) = await unmoved(tester);
        await show(tester, phone, const AccountDetailsScreen());
        await tester.enterText(find.byType(TextField).first, 'New Name');
        await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
        await settle(tester);
        expect(phone.app.displayName, 'Neon Foxes');
        await expectMove(tester, w, phone);
      });

      testWidgets('a song price leads to the move', (tester) async {
        final (w, phone) = await unmoved(tester,
            songs: const SongRequestSettings(
                enabled: true,
                methods: ['stripe'],
                songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
        await show(tester, phone, const SongRequestsScreen());
        await tester.tap(find.byType(LtRow).at(1)); // the default price
        await settle(tester);
        await expectMove(tester, w, phone);
      });

      for (final webhook in [true, false]) {
        final has = webhook ? 'with a webhook' : 'without one';

        testWidgets('the stage is calm $has', (tester) async {
          mockWakelock();
          final (w, phone) = await unmoved(tester,
              also: [stageCapabilityProvider.overrideWithValue(false)]);
          final live = phone.container.read(liveSessionProvider.notifier);
          await tester.runAsync(() async {
            await live.start(goalMinor: 10000);
            await pumpEventQueue();
          });
          final id = phone.container.read(liveSessionProvider)!.session.id;
          await show(tester, phone, const LiveScreen(), settles: false);
          if (webhook) {
            await tester.runAsync(() async {
              await w
                  .bandDoc()
                  .collection('sessions')
                  .doc(id)
                  .collection('tips')
                  .doc('cs_1')
                  .set(webhookTip('cs_1').toJson());
              await pumpEventQueue();
            });
          }
          await tester.pump(const Duration(seconds: 1));
          final state = phone.container.read(liveSessionProvider)!;
          expect(state.health, PollHealth.ok);
          expect(state.problem, isNull);
          expect([for (final tip in state.session.tips) tip.id],
              webhook ? ['cs_1'] : isEmpty);
          expect(find.text('Set running'), findsOneWidget);
          expect(find.text('Watching Stripe'), findsNothing,
              reason: 'nobody knows whether anything is');
          expect(find.textContaining('retrying'), findsNothing);
          expect(w.stripe.requests, isEmpty);
          expect([for (final call in w.liveTips.calls) call.name],
              isNot(contains('stripeProxy')));
          await tester.runAsync(live.stop);
          await tester.pumpWidget(const SizedBox());
          // What the stage still had on a timer.
          await tester.pump(const Duration(seconds: 30));
        });

        testWidgets('Home and History show what is stored $has',
            (tester) async {
          final (w, phone) = await unmoved(tester);
          if (webhook) {
            await tester.runAsync(() async {
              await storedBetweenSets(w, 'cs_1');
              await storedInASet(w, 'cs_2');
            });
          }
          await show(tester, phone, const HomeScreen());
          for (final name in ['Ann', 'Ben']) {
            expect(find.textContaining(name),
                webhook ? findsOneWidget : findsNothing);
          }
          expect(find.textContaining('No tips yet'),
              webhook ? findsNothing : findsOneWidget);
          await tester.pumpWidget(const SizedBox());

          await show(tester, phone, const HistoryScreen());
          await tester.tap(find.text('Tips'));
          await settle(tester);
          for (final name in ['Ann', 'Ben']) {
            expect(find.textContaining(name),
                webhook ? findsOneWidget : findsNothing);
          }
          expect(find.textContaining('No tips yet'),
              webhook ? findsNothing : findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(w.liveTips.calls, isEmpty);
        });

        /// The sheet about what stays: the links, and the webhook if any.
        Future<void> expectLeft(WidgetTester tester, StripeWorld w) async {
          expect(find.textContaining('we_old'), findsNothing,
              reason: "Stripe's list does not show it");
          expect(hookRow, webhook ? findsOneWidget : findsNothing);
          if (webhook) {
            final MapEntry(key: id, value: endpoint) =
                w.stripe.endpoints.entries.single;
            expect(named(endpoint['url'] as String), findsOneWidget);
            expect(await opened(tester, hookRow),
                ['${dashboard}webhooks/$id']);
          }
          expect(await opened(tester, find.text('Tips — Neon Foxes')),
              ['${dashboard}payment-links/plink_1']);
          expect(await opened(tester, find.text('Request — Blackbird')),
              ['${dashboard}payment-links/plink_song']);
          await tester.tap(find.text('Everything is done'));
          await settle(tester);
          expect(w.stripe.requests, isEmpty);
        }

        const songs = SongRequestSettings(enabled: true, methods: [
          'stripe'
        ], songs: [
          SongEntry(
              id: 'sng_a',
              title: 'Blackbird',
              stripe: StripeSongLink(
                  productId: 'prod_9',
                  priceId: 'price_9',
                  paymentLinkId: 'plink_song',
                  url: 'https://buy.stripe.com/song',
                  priceMinor: 500,
                  title: 'Blackbird')),
        ]);

        testWidgets('disconnecting works $has and says what stays',
            (tester) async {
          final (w, phone) = await unmoved(tester, songs: songs);
          if (webhook) w.addOldWebhook();
          await show(tester, phone, const StripeKeyScreen());
          await tester.tap(find.byType(LtDangerButton));
          await settle(tester);
          expect(find.text('Disconnect Stripe without the key?'), findsOneWidget);
          expect(find.textContaining('Your payment links'), findsOneWidget);
          await tester.tap(find.text('Disconnect anyway'));
          await settle(tester);
          await expectLeft(tester, w);
          expect(phone.app.hasStripe, isFalse);
          expect((await w.bandData())['stripeConnection'], isNull);
        });

        testWidgets('deleting the band works $has and says what stays',
            (tester) async {
          final (w, phone) = await unmoved(tester, songs: songs);
          if (webhook) w.addOldWebhook();
          await show(tester, phone, const AccountDetailsScreen());
          await tester.tap(find.text('Delete this profile'));
          await settle(tester);
          expect(find.textContaining('no working Stripe key for Neon Foxes'),
              findsOneWidget);
          await tester.enterText(
              find.descendant(
                  of: find.byType(AlertDialog),
                  matching: find.byType(TextField)),
              'DELETE');
          await tester.pump();
          await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
          await settle(tester);
          expect((await w.bandDoc().get()).exists, isFalse);
          await expectLeft(tester, w);
        });

        testWidgets('deleting the account works $has and says what stays',
            (tester) async {
          final account = _Account();
          final (w, phone) = await unmoved(tester, songs: songs, also: [
            accountServiceProvider.overrideWithValue((_) => account),
          ]);
          account.world = w;
          if (webhook) w.addOldWebhook();
          await show(tester, phone, const SecurityScreen());
          expect(find.textContaining('key we hold'), findsNothing);
          await tester
              .tap(find.widgetWithText(OutlinedButton, 'Delete account'));
          await settle(tester);
          expect(find.textContaining('key we hold'), findsNothing);
          expect(find.textContaining('no working Stripe key for Neon Foxes'),
              findsOneWidget);
          await tester.enterText(find.byType(TextField), 'DELETE');
          await tester.pump();
          await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
          await settle(tester);
          expect(find.textContaining('Stripe may still tell live.tips'), findsNothing,
              reason: 'the sheet names it');
          await expectLeft(tester, w);
        });
      }
    });
  }

  for (final isLive in [true, false]) {
    group('${isLive ? 'live' : 'test'} mode, leaving breaks off:', () {
      final dashboard = 'https://dashboard.stripe.com/${isLive ? '' : 'test/'}';
      final cleanUp = find.text('Clean up in Stripe');

      Future<(StripeWorld, StripeDevice, String)> about(
          WidgetTester tester, Widget page,
          {_Account? account, AccountSessions? sessions}) async {
        final w = StripeWorld();
        account?.world = w;
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(
              link: 'plink_1',
              livemode: isLive,
              connection: StripeWorld.onServer('wxyz', live: isLive));
          phone = await w.device(sessions: sessions, also: [
            if (account != null)
              accountServiceProvider.overrideWithValue((_) => account),
          ]);
        });
        final address = w.addOldWebhook();
        await show(tester, phone, page);
        return (w, phone, address);
      }

      Future<void> disconnect(WidgetTester tester) async {
        await tester.tap(find.byType(LtDangerButton));
        await settle(tester);
        await tester.tap(find.text('Disconnect anyway'));
        await settle(tester);
      }

      Future<void> deleteBand(WidgetTester tester) async {
        await tester.tap(find.text('Delete this profile'));
        await settle(tester);
        await tester.enterText(
            find.descendant(
                of: find.byType(AlertDialog), matching: find.byType(TextField)),
            'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
        await settle(tester);
      }

      Future<void> deleteAccount(WidgetTester tester) async {
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
        await settle(tester);
      }

      /// Everything the server and Stripe hold is as it was. After a [tried]
      /// deletion of unknown outcome the app keeps its list, unseen.
      Future<void> expectUntouched(StripeWorld w, StripeDevice phone,
          {bool tried = false}) async {
        expect(phone.app.stripeUnmoved, isTrue);
        expect((await w.bandData())['stripeConnection'], isNotNull);
        expect((await w.bandData())['tipJar'], isNotNull);
        expect(w.liveTips.oldWebhooks, hasLength(1));
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
        expect(w.stripe.requests, isEmpty);
        expect([for (final kept in phone.local.readStripeLeftovers())
          kept.unconfirmed != null], tried ? everyElement(isTrue) : isEmpty);
        expect(cleanUp, findsNothing);
      }

      final account = _Account();
      for (final (what, page, leave, says) in [
        (
          'disconnecting',
          const StripeKeyScreen(),
          disconnect,
          'Stripe was not disconnected. Check the network'
        ),
        (
          'deleting the band',
          const AccountDetailsScreen(),
          deleteBand,
          'Nothing was deleted; try again online.'
        ),
        (
          'deleting the account',
          const SecurityScreen(),
          deleteAccount,
          'Your account was not deleted. Check your internet and try again.'
        ),
      ]) {
        testWidgets('$what stops before anything changes when the server does '
            'not name the webhook, and works the next time', (tester) async {
          account.calls = 0;
          final (w, phone, address) =
              await about(tester, page, account: account);
          for (final lost in [false, true]) {
            w.liveTips.unreachable = lost ? null : 'stripeWebhookAddress';
            w.liveTips.losesAnswerOf = lost ? 'stripeWebhookAddress' : null;
            await leave(tester);
            await expectUntouched(w, phone);
            expect(account.calls, 0);
            expect(find.textContaining(says), findsOneWidget);
            // The message goes, and the button is free again.
            await tester.pump(const Duration(seconds: 10));
            await tester.pumpAndSettle();
          }
          await leave(tester);
          expect(named(address), findsOneWidget);
          expect(await opened(tester, hookRow), [startsWith('${dashboard}webhooks')]);
        });
      }

      testWidgets('deleting the account again while the first try has no '
          'answer: nobody knows whether it is deleted', (tester) async {
        final account = _Account();
        final (w, _, _) =
            await about(tester, const SecurityScreen(), account: account);
        final navigator =
            tester.state<NavigatorState>(find.byType(Navigator).first);
        // The server got it, and its answer does not come.
        final answer = Completer<void>();
        account.then = () => answer.future;
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
        // Not until it settles: the page is busy.
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => pumpEventQueue(times: 40));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(account.calls, 1);
        // The artist leaves the page, comes back and confirms again.
        navigator.pop();
        await settle(tester);
        unawaited(navigator
            .push(RootBoundRoute<void>(builder: (_) => const SecurityScreen())));
        await settle(tester);
        w.liveTips.unreachable = 'stripeWebhookAddress';
        await deleteAccount(tester);
        expect(account.calls, 1);
        expect(find.textContaining('Your account was not deleted'), findsNothing);
        expect(
            find.textContaining(
                'We could not check whether your account was deleted.'),
            findsOneWidget);
        // The answer comes after all, and the page is done.
        answer.complete();
        await tester.pump(const Duration(seconds: 10));
        await settle(tester);
        expect(find.byType(SecurityScreen), findsNothing);
        expect(find.text('Your account and everything in it are gone.'),
            findsOneWidget);
      });

      /// The app is killed and starts again.
      Future<StripeDevice> restart(
          WidgetTester tester, StripeWorld w, StripeDevice phone) async {
        await tester.pumpWidget(const SizedBox());
        late StripeDevice again;
        await tester
            .runAsync(() async => again = await w.device(restarts: phone));
        await show(tester, again, const SizedBox());
        return again;
      }

      /// The sheet names the webhook of the band and opens the right mode.
      Future<void> expectNamed(WidgetTester tester, String address) async {
        expect(cleanUp, findsOneWidget);
        expect(named(address), findsOneWidget);
        expect(await opened(tester, hookRow),
            [startsWith('${dashboard}webhooks')]);
        await tester.tap(find.text('Everything is done'));
        await settle(tester);
        expect(cleanUp, findsNothing);
      }

      for (final closed in [false, true]) {
        final how = closed ? 'the app was closed' : 'settled in the same run';

        testWidgets('the answer to the disconnect is lost, $how: the webhook is '
            'named', (tester) async {
          var (w, phone, address) = await about(tester, const StripeKeyScreen());
          if (closed) {
            w.liveTips.before = (name) async {
              if (name != 'stripeDisconnect') return;
              w.liveTips.oldWebhooks.clear();
              await w
                  .bandDoc()
                  .update({'stripeConnection': FieldValue.delete()});
              await Completer<void>().future;
            };
            await tester.tap(find.byType(LtDangerButton));
            await settle(tester);
            await tester.tap(find.text('Disconnect anyway'));
            for (var i = 0; i < 6; i++) {
              await tester.runAsync(pumpEventQueue);
              await tester.pump(const Duration(milliseconds: 200));
            }
            expect(cleanUp, findsNothing);
            w.liveTips.before = null;
            phone = await restart(tester, w, phone);
          } else {
            w.liveTips.losesAnswerOf = 'stripeDisconnect';
            await disconnect(tester);
          }
          expect(w.liveTips.oldWebhooks, isEmpty, reason: 'it did get there');
          await expectNamed(tester, address);
          expect(phone.app.hasStripe, isFalse);
          expect((await w.bandData()).keys, isNot(contains('tipJar')));
          expect(phone.local.readStripeLeftovers(), isEmpty);
          expect(
              phone.local.readStripeDeviceState(StripeWorld.band).leftWebhook,
              isNull);
        });

        testWidgets('the answer to the account deletion is lost, $how: the '
            'webhook is named', (tester) async {
          final account = _Account();
          var (w, phone, address) =
              await about(tester, const SecurityScreen(), account: account);
          final erased = Completer<void>();
          account.then = () async {
            if (closed) await Completer<void>().future;
            // Known only after a look that finds everything still there.
            unawaited(Future<void>.delayed(Duration.zero, () async {
              await w.bandDoc().delete();
              await w.db.doc('users/${StripeWorld.uid}').delete();
              erased.complete();
            }));
            throw const AccountCallError(AccountCallErrorKind.network);
          };
          if (closed) {
            await tester
                .tap(find.widgetWithText(OutlinedButton, 'Delete account'));
            await settle(tester);
            await tester.enterText(find.byType(TextField), 'DELETE');
            await tester.pump();
            await tester
                .tap(find.widgetWithText(FilledButton, 'Delete forever'));
            for (var i = 0; i < 6; i++) {
              await tester.runAsync(pumpEventQueue);
              await tester.pump(const Duration(milliseconds: 200));
            }
            expect(account.calls, 1);
            // The bands are still there at first, and the list follows them.
            phone = await restart(tester, w, phone);
            expect(cleanUp, findsNothing);
            await tester.runAsync(() async {
              await w.bandDoc().delete();
              await w.db.doc('users/${StripeWorld.uid}').delete();
              await pumpEventQueue();
            });
            phone = await restart(tester, w, phone);
          } else {
            await deleteAccount(tester);
            await settle(tester);
            expect(erased.isCompleted, isTrue);
          }
          await expectNamed(tester, address);
          expect(phone.container.read(authControllerProvider).user, isNull);
          expect(phone.local.readStripeLeftovers(), isEmpty);
        });
      }

      testWidgets('another band is opened while the server is asked for the '
          'webhook: only the chosen one is disconnected', (tester) async {
        final (w, phone, address) = await about(tester, const StripeKeyScreen());
        late Map<String, dynamic> two;
        await tester.runAsync(() async {
          await w.addBand(
              id: 'acc_two',
              name: 'Two',
              link: 'plink_two',
              livemode: isLive,
              connection: StripeWorld.onServer('wxyz', live: isLive),
              settings: {
                'songRequests': const SongRequestSettings(enabled: true, songs: [
                  SongEntry(
                      id: 'sng_b',
                      title: 'Blackbird',
                      stripe: StripeSongLink(
                          productId: 'prod_9',
                          priceId: 'price_9',
                          paymentLinkId: 'plink_song',
                          url: 'https://buy.stripe.com/song',
                          priceMinor: 500,
                          title: 'Blackbird')),
                ]).toJson(),
              });
          await pumpEventQueue();
          two = await w.bandData('acc_two');
          final other = w.addOldWebhook('acc_two');
          w.liveTips.before = (name) async {
            if (name != 'stripeWebhookAddress') return;
            await phone.container
                .read(appStateProvider.notifier)
                .switchAccount('acc_two');
          };
          final kept = await phone.stripe.disconnect(StripeWorld.band);
          expect(kept!.left.webhook, address);
          await pumpEventQueue();
          expect(w.liveTips.oldWebhooks.values.single.url, other);
        });
        expect(phone.app.accountId, 'acc_two');
        expect(phone.app.stripeUnmoved, isTrue);
        final now = await w.bandData('acc_two');
        for (final field in ['stripeConnection', 'tipJar', 'bandSettings']) {
          expect(now[field], two[field], reason: field);
        }
        for (final call in w.liveTips.calls) {
          expect(call.args['bandId'], StripeWorld.band, reason: call.name);
        }
        final one = await w.bandData();
        expect(one.keys, isNot(contains('stripeConnection')));
        expect(one.keys, isNot(contains('tipJar')));
      });

      testWidgets('the screen is closed while the server is asked for the '
          'webhook: the account is deleted all the same', (tester) async {
        final account = _Account();
        final (w, phone, address) =
            await about(tester, const SizedBox(), account: account);
        await phone.secure.writeRelaySecret(StripeWorld.band, 'secret');
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        unawaited(navigator.push(MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: SecurityScreen()))));
        await settle(tester);
        final answers = Completer<void>();
        w.liveTips.before = (_) => answers.future;
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
        Future<void> wait() async {
          for (var i = 0; i < 4; i++) {
            await tester.runAsync(pumpEventQueue);
            await tester.pump(const Duration(milliseconds: 300));
          }
        }

        await wait();
        navigator.pop();
        await wait();
        expect(find.byType(SecurityScreen), findsNothing);
        expect(account.calls, 0);

        answers.complete();
        await settle(tester);
        expect(account.calls, 1);
        expect(phone.container.read(authControllerProvider).user, isNull);
        expect(phone.secure.values, isEmpty);
        expect(tester.takeException(), isNull);
        await expectNamed(tester, address);
      });

      testWidgets('another account is opened while the server is asked for the '
          'webhook: the chosen one is deleted, and only that one',
          (tester) async {
        const uidB = 'uid_b';
        final account = _Account();
        final sessions = twoAccountSessions();
        await tester.runAsync(sessions.restore);
        final (w, phone, address) = await about(tester, const SizedBox(),
            account: account, sessions: sessions);
        unawaited(tester.state<NavigatorState>(find.byType(Navigator)).push(
            MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: SecurityScreen()))));
        await settle(tester);
        final directory =
            phone.container.read(accountsDirectoryProvider.notifier);
        await tester.runAsync(() async {
          await w.db
              .doc('users/$uidB/bands/acc_b')
              .set({'name': 'Second Act', 'createdAtMs': 1});
          await directory.upsert(
              const AppAccount(id: uidB, name: 'B', kind: AccountKind.google));
        });
        w.liveTips.before = (name) async {
          if (name != 'stripeWebhookAddress') return;
          await directory.setActive(uidB);
          await pumpEventQueue();
        };
        final saved = <String?>{};
        account.then = () async => saved.addAll([
              for (final kept in phone.local.readStripeLeftovers()) kept.uid,
            ]);
        await deleteAccount(tester);
        expect(account.calls, 1);
        expect(saved, {StripeWorld.uid});
        await expectNamed(tester, address);
        final accounts = phone.container.read(accountsDirectoryProvider);
        expect(accounts.contains(StripeWorld.uid), isFalse);
        expect(accounts.activeAccountId, uidB);
        expect(phone.app.accountId, 'acc_b');
        expect(
            (await w.db.doc('users/$uidB/bands/acc_b').get()).exists, isTrue);
      });

      testWidgets('the band moves on another device after a disconnect that '
          'failed: the noted address goes', (tester) async {
        for (final open in [true, false]) {
          final (w, phone, address) =
              await about(tester, const StripeKeyScreen());
          final key = fakeKey('abcd', live: isLive);
          String? noted() => phone.local
              .readStripeDeviceState(StripeWorld.band)
              .leftWebhook;
          w.liveTips.unreachable = 'stripeDisconnect';
          await disconnect(tester);
          expect(noted(), address);
          w.liveTips.unreachable = null;
          await tester.runAsync(() async {
            await phone.stripe.check();
            expect(noted(), address, reason: 'the band has not moved');
            w.stripe
              ..allow(key)
              ..links['plink_1'] = {'account': 'A', 'active': true};
            final laptop = await w.device(id: 'laptop');
            await laptop.stripe.connect(key, draft: StripeDevice.draft);
            await pumpEventQueue();
            if (!open) {
              await w.addBand(id: 'acc_two', name: 'Two');
              await pumpEventQueue();
              await phone.container
                  .read(appStateProvider.notifier)
                  .switchAccount('acc_two');
            }
            await phone.stripe.check();
          });
          expect(noted(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
      });

      testWidgets('the bands go before the account does: no noted address '
          'stays', (tester) async {
        final account = _Account();
        final (w, phone, address) =
            await about(tester, const SecurityScreen(), account: account);
        late String second;
        await tester.runAsync(() async {
          await w.addBand(
              id: 'acc_two',
              name: 'Two',
              link: 'plink_two',
              livemode: isLive,
              connection: StripeWorld.onServer('wxyz', live: isLive));
          await pumpEventQueue();
          second = w.addOldWebhook('acc_two');
        });
        final noted = <String?>[];
        String? note(String id) =>
            phone.local.readStripeDeviceState(id).leftWebhook;
        account.then = () async {
          noted.addAll([note(StripeWorld.band), note('acc_two')]);
          await w.bandDoc().delete();
          await w.bandDoc('acc_two').delete();
          await pumpEventQueue();
          expect(
              phone.container.read(accountDataRepositoryProvider).listBands(),
              isEmpty);
        };
        await deleteAccount(tester);
        expect(noted, [address, second]);
        expect(named(address), findsOneWidget);
        expect(named(second), findsOneWidget);
        expect([note(StripeWorld.band), note('acc_two')], [null, null]);
      });

      testWidgets('the band cannot be deleted: it keeps its connection, and '
          'nothing says otherwise', (tester) async {
        final (w, phone, address) =
            await about(tester, const AccountDetailsScreen());
        final repo = phone.container.read(accountDataRepositoryProvider)
            as FirestoreRepository;
        repo.serverGetOverride = (_) => throw Exception('offline');
        await deleteBand(tester);
        await expectUntouched(w, phone);
        expect(find.textContaining('Nothing was deleted'), findsOneWidget);

        repo.serverGetOverride = null;
        await deleteBand(tester);
        expect((await w.bandDoc().get()).exists, isFalse);
        expect(named(address), findsOneWidget);
      });

      testWidgets('a set that starts on another device while the server is '
          'asked: the band keeps its connection', (tester) async {
        final (w, phone, _) = await about(tester, const AccountDetailsScreen());
        // Home always listens to it in the app.
        phone.container.listen(activeSessionProvider, (_, _) {});
        await settle(tester);
        w.liveTips.before = (name) async {
          await w.db.doc('users/${StripeWorld.uid}/live/current').set({
            'active': true,
            'bandId': StripeWorld.band,
            'sessionId': 'set_1',
            'startedAtMs': DateTime.now().millisecondsSinceEpoch,
            'startedByDeviceId': 'tablet',
            'leaderDeviceId': 'tablet',
            'leaderLeaseUntilMs': DateTime.now()
                .add(const Duration(minutes: 1))
                .millisecondsSinceEpoch,
          });
          await pumpEventQueue();
        };
        await deleteBand(tester);
        expect(phone.container.read(appStateProvider.notifier)
            .accountActionsBlocked, isTrue, reason: 'the set counts');
        await expectUntouched(w, phone);
      });

      testWidgets('the account is not deleted: every band keeps its '
          'connection, and the next try names the webhooks', (tester) async {
        final account = _Account()
          ..error =
              const AccountCallError(AccountCallErrorKind.unknown, 'internal');
        final (w, phone, address) =
            await about(tester, const SecurityScreen(), account: account);
        await deleteAccount(tester);
        await expectUntouched(w, phone, tried: true);

        // The next one stops after the server let go of the connections.
        w.liveTips.oldWebhooks.clear();
        account
          ..error = null
          ..finds = ['we_old_${StripeWorld.band}'];
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await deleteAccount(tester);
        expect(named(address), findsOneWidget);
        expect(find.textContaining('Stripe may still tell live.tips'), findsNothing);
      });
    });
  }

  testWidgets('deleting an account with bands in both modes: each webhook '
      'stands under its own band and opens its own mode', (tester) async {
    final w = StripeWorld();
    final account = _Account()..world = w;
    late StripeDevice phone;
    final addresses = <String, String>{};
    await tester.runAsync(() async {
      for (final (id, name, live) in [
        (StripeWorld.band, 'Neon Foxes', true),
        ('acc_two', 'Second Set', false),
        ('acc_three', 'No Hook', true),
      ]) {
        await w.addBand(
            id: id,
            name: name,
            link: 'plink_$id',
            livemode: live,
            connection: StripeWorld.onServer('wxyz', live: live));
        await w.bandDoc(id).update({'tipJar.displayName': name});
        if (name != 'No Hook') addresses[id] = w.addOldWebhook(id);
      }
      phone = await w.device(
          also: [accountServiceProvider.overrideWithValue((_) => account)]);
    });
    await show(tester, phone, const SecurityScreen());
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await settle(tester);

    double top(Finder what) => tester.getTopLeft(what).dy;
    expect(hookRow, findsNWidgets(2));
    final urls = await opened(tester, hookRow);
    for (final (i, name, id, url) in [
      (0, 'Neon Foxes', StripeWorld.band, 'https://dashboard.stripe.com/web'),
      (1, 'Second Set', 'acc_two', 'https://dashboard.stripe.com/test/web'),
    ]) {
      final row = top(hookRow.at(i));
      expect(top(find.text(name.toUpperCase()).last), lessThan(row));
      expect(top(named(addresses[id]!)), greaterThan(row));
      expect(urls[i], '${url}hooks/we_old_$id');
      if (i > 0) expect(top(find.text(name.toUpperCase()).last), greaterThan(top(hookRow.first)));
    }
    // Every payment link opens in the mode of its own band.
    for (final (name, id, url) in [
      ('Neon Foxes', StripeWorld.band, 'https://dashboard.stripe.com/'),
      ('No Hook', 'acc_three', 'https://dashboard.stripe.com/'),
      ('Second Set', 'acc_two', 'https://dashboard.stripe.com/test/'),
    ]) {
      expect(await opened(tester, find.text('Tips — $name')),
          ['${url}payment-links/plink_$id']);
    }
    final kept = {
      for (final kept in phone.local.readStripeLeftovers())
        kept.left.bandName: (kept.left.webhook, kept.left.livemode),
    };
    expect(kept, {
      'Neon Foxes': (addresses[StripeWorld.band], true),
      'Second Set': (addresses['acc_two'], false),
      'No Hook': (null, true),
    });
  });
}

class _Account extends AccountService {
  StripeWorld? world;
  AccountCallError? error;

  /// What the server had noted in a deletion that broke off.
  List<String> finds = const [];
  int calls = 0;

  /// What happens after the server let go of the connections and before it
  /// answers.
  Future<void> Function()? then;

  @override
  Future<List<String>> deleteAccount() async {
    calls++;
    if (error case final error?) throw error;
    final known = world!.liveTips.oldWebhooks;
    final stranded = [for (final webhook in known.values) webhook.endpointId];
    known.clear();
    await then?.call();
    return [...finds, ...stranded];
  }
}
