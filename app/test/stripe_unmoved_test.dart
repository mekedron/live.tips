import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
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
        home: StripeLeftoversHost(child: Scaffold(body: page)),
      ),
    ));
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
          of: find.byType(BottomSheet), matching: find.text('Create a new key')));
      await settle(tester);
      expect(
          tester.widget<StripeStepsScreen>(find.byType(StripeStepsScreen)).move,
          isTrue);
    }

    group('$mode mode:', () {
      testWidgets('Home asks for a new key, with and without the last day',
          (tester) async {
        for (final (ends, says) in [
          (null, 'None of your signed-in devices has the key'),
          (DateTime(2026, 12, 1), 'ended on December\u00A01,\u00A02026'),
        ]) {
          final (_, phone) = await unmoved(tester,
              also: [stripeMoveEndsProvider.overrideWithValue(ends)]);
          await show(tester, phone, const HomeScreen());
          expect(find.text(askTitle), findsOneWidget);
          expect(find.textContaining(says), findsOneWidget);
          await tester
              .tap(find.widgetWithText(FilledButton, 'Create a new key'));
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
          await show(tester, phone, const StripeStepsScreen(move: true));
          await tester.tap(find.text('I have the new key'));
          await settle(tester);
          await tester.enterText(find.byType(TextField), key);
          await tester.pump();
          await tester.tap(find.widgetWithText(FilledButton, 'Verify & connect'));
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
          expect(state.lastError, isNull);
          expect([for (final tip in state.session.tips) tip.id],
              webhook ? ['cs_1'] : isEmpty);
          expect(find.text('Session running'), findsOneWidget);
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
          expect(find.textContaining('/stripe/webhook/'),
              webhook ? findsOneWidget : findsNothing);
          if (webhook) {
            expect(find.text(w.stripe.endpoints.values.single['url'] as String),
                findsOneWidget);
          }
          expect(find.text('Tips — Neon Foxes, songs: 1'), findsOneWidget);
          expect(await opened(tester, find.text('Open payment links in Stripe')),
              ['${dashboard}payment-links']);
          expect(await opened(tester, find.text('Open "Webhooks" in Stripe')),
              [if (webhook) startsWith('${dashboard}webhooks')]);
          await tester.tap(find.text('Done'));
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
            accountServiceProvider.overrideWithValue(account),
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
          expect(find.textContaining('could not be removed'), findsNothing,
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
          {_Account? account}) async {
        final w = StripeWorld();
        account?.world = w;
        late StripeDevice phone;
        await tester.runAsync(() async {
          await w.addBand(
              link: 'plink_1',
              livemode: isLive,
              connection: StripeWorld.onServer('wxyz', live: isLive));
          phone = await w.device(also: [
            if (account != null)
              accountServiceProvider.overrideWithValue(account),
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

      /// Everything the server and Stripe hold is as it was.
      Future<void> expectUntouched(StripeWorld w, StripeDevice phone) async {
        expect(phone.app.stripeUnmoved, isTrue);
        expect((await w.bandData())['stripeConnection'], isNotNull);
        expect((await w.bandData())['tipJar'], isNotNull);
        expect(w.liveTips.oldWebhooks, hasLength(1));
        expect(w.liveTips.argsOf('stripeDisconnect'), isEmpty);
        expect(w.stripe.requests, isEmpty);
        expect(phone.local.readStripeLeftovers(), isEmpty);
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
          'The account was NOT deleted.'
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
          expect(find.text(address), findsOneWidget);
          expect(await opened(tester, find.text('Open "Webhooks" in Stripe')), [startsWith('${dashboard}webhooks')]);
        });
      }

      testWidgets('the answer to the disconnect is lost: the next try still '
          'names the webhook, also after a restart', (tester) async {
        for (final restart in [false, true]) {
          var (w, phone, address) = await about(tester, const StripeKeyScreen());
          w.liveTips.losesAnswerOf = 'stripeDisconnect';
          await disconnect(tester);
          expect(w.liveTips.oldWebhooks, isEmpty, reason: 'it did get there');
          expect(find.text(address), findsNothing);
          expect(phone.app.hasStripe, isTrue);
          if (restart) {
            await tester.pumpWidget(const SizedBox());
            await tester.runAsync(
                () async => phone = await w.device(restarts: phone));
            await show(tester, phone, const StripeKeyScreen());
          }
          await disconnect(tester);
          expect(find.text(address), findsOneWidget);
          expect(await opened(tester, find.text('Open "Webhooks" in Stripe')), [startsWith('${dashboard}webhooks')]);
          await tester.tap(find.text('Done'));
          await settle(tester);
          expect(phone.app.hasStripe, isFalse);
          expect(
              phone.local.readStripeDeviceState(StripeWorld.band).leftWebhook,
              isNull);
          await tester.pumpWidget(const SizedBox());
        }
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
        expect(find.text(address), findsOneWidget);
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
        await expectUntouched(w, phone);

        // The next one stops after the server let go of the connections.
        w.liveTips.oldWebhooks.clear();
        account
          ..error = null
          ..finds = ['we_old_${StripeWorld.band}'];
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await deleteAccount(tester);
        expect(find.text(address), findsOneWidget);
        expect(find.textContaining('could not be removed'), findsNothing);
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
        if (name != 'No Hook') addresses[id] = w.addOldWebhook(id);
      }
      phone = await w.device(
          also: [accountServiceProvider.overrideWithValue(account)]);
    });
    await show(tester, phone, const SecurityScreen());
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await settle(tester);

    expect(find.textContaining('/stripe/webhook/'), findsNWidgets(2));
    double top(Finder what) => tester.getTopLeft(what).dy;
    final open = find.text('Open "Webhooks" in Stripe');
    expect(open, findsNWidgets(2));
    final urls = await opened(tester, open);
    for (final (i, name, id, url) in [
      (0, 'Neon Foxes', StripeWorld.band, 'https://dashboard.stripe.com/web'),
      (1, 'Second Set', 'acc_two', 'https://dashboard.stripe.com/test/web'),
    ]) {
      final address = top(find.text(addresses[id]!));
      expect(top(find.text(name).last), lessThan(address));
      expect(address, lessThan(top(open.at(i))));
      expect(urls[i], startsWith(url));
      if (i > 0) expect(top(find.text(name).last), greaterThan(top(open.first)));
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

  @override
  Future<List<String>> deleteAccount() async {
    calls++;
    if (error case final error?) throw error;
    final known = world!.liveTips.oldWebhooks;
    final stranded = [for (final webhook in known.values) webhook.endpointId];
    known.clear();
    return [...finds, ...stranded];
  }
}
