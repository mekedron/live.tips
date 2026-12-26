import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_service.dart';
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
          final urls = <String>[];
          const channel = MethodChannel('plugins.flutter.io/url_launcher');
          tester.binding.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'launch') {
              urls.add((call.arguments as Map)['url'] as String);
            }
            return true;
          });
          addTearDown(() => tester.binding.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null));
          expect(find.text('we_old'), webhook ? findsOneWidget : findsNothing);
          expect(find.text('Tips — Neon Foxes, songs: 1'), findsOneWidget);
          await tester.tap(find.text('Open payment links in Stripe'));
          if (webhook) {
            await tester.tap(find.text('Open "Webhooks" in Stripe'));
          }
          await tester.pump();
          expect(urls, [
            '${dashboard}payment-links',
            if (webhook) startsWith('${dashboard}webhooks'),
          ]);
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
          if (webhook) w.liveTips.stranded = ['we_old'];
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
          if (webhook) w.liveTips.stranded = ['we_old'];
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
          final (w, phone) = await unmoved(tester, songs: songs, also: [
            accountServiceProvider
                .overrideWithValue(_Account([if (webhook) 'we_old'])),
          ]);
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

  group('deleting the band', () {
    final songless = StripeWorld.onServer('wxyz', live: true);

    Future<(StripeWorld, StripeDevice)> about(WidgetTester tester) async {
      final w = StripeWorld();
      late StripeDevice phone;
      await tester.runAsync(() async {
        await w.addBand(link: 'plink_1', livemode: true, connection: songless);
        phone = await w.device();
      });
      w.liveTips.stranded = ['we_old'];
      await show(tester, phone, const AccountDetailsScreen());
      return (w, phone);
    }

    Future<void> delete(WidgetTester tester) async {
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

    testWidgets('without a network: nothing happens, and it says so',
        (tester) async {
      final (w, phone) = await about(tester);
      w.liveTips.unreachable = 'stripeDisconnect';
      await delete(tester);
      expect(phone.app.stripeUnmoved, isTrue);
      expect((await w.bandData())['stripeConnection'], isNotNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Clean up in Stripe'), findsNothing);
    });

    testWidgets('when it stops after the server forgot the webhook, that is '
        'still named, and the links are not', (tester) async {
      final (w, phone) = await about(tester);
      (phone.container.read(accountDataRepositoryProvider)
              as dynamic)
          .serverGetOverride = (_) => throw Exception('offline');
      await delete(tester);
      expect((await w.bandDoc().get()).exists, isTrue);
      expect(find.text('we_old'), findsOneWidget);
      expect(find.text('Open payment links in Stripe'), findsNothing);
      expect(phone.app.hasStripe, isTrue, reason: 'the tip link still works');
    });
  });
}

class _Account extends AccountService {
  _Account(this.stranded);

  final List<String> stranded;

  @override
  Future<List<String>> deleteAccount() async => stranded;
}
