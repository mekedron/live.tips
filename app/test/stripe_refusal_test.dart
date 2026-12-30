import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_problem.dart';
import 'package:live_tips/data/tip_channel.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/history/history_screen.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/live/live_screen.dart';
import 'package:live_tips/features/live/stage/classic_stage.dart';
import 'package:live_tips/features/live/stage/stage_resolver.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/features/stripe/stripe_steps_screen.dart';
import 'package:live_tips/features/stripe/stripe_tips_line.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/notifications_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_move.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'live_screen_leave_test.dart' show mockWakelock;
import 'stripe_world.dart';

/// Whose key it is, which decides where it is and how card tips arrive.
enum _Artist { moved, movedUnverified, onServer, guest, noAccount }

/// What is wrong. The first three are Stripe's answer to the key.
enum _Trouble { expired, deleted, forbidden, offline, outage }

const _phone = Size(390, 1600);
const _tablet = Size(820, 1600);

String _t(String key) => kEnStrings[key]!;

/// Stripe stops working for an artist who was connected, and the app starts.
class _Case {
  _Case(this.artist, {this.moveEnds});

  final _Artist artist;

  /// The last day of the move card, whatever the app is released with. Null: off.
  final DateTime? moveEnds;
  final key = fakeKey('dead');
  final fresh = fakeKey('newk');
  final w = StripeWorld();
  late StripeDevice device;

  bool get complete => artist == _Artist.moved;
  String get band =>
      artist == _Artist.noAccount ? kTestAccountId : StripeWorld.band;
  AppState get app => device.app;

  /// How often Stripe was asked for the tips since the app started.
  int get lists => w.stripe.homeLists;

  Future<void> start({bool stored = true, _Trouble? trouble}) async {
    w.stripe.allow(key);
    if (artist == _Artist.noAccount) {
      final store = await seededStore(bandName: 'Neon Foxes');
      final link = w.stripe.addLink();
      await store.saveTipJar(band, w.jar(link));
      if (stored) {
        await store.appendSessionToHistory(band, _oldSet);
      }
      if (trouble != null) make(trouble);
      final secure = FakeSecureStore();
      await secure.writeApiKey(band, key);
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(key),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        stageCapabilityProvider.overrideWithValue(false),
        stripeMoveEndsProvider.overrideWithValue(moveEnds),
      ]);
      addTearDown(container.dispose);
      container.listen(appStateProvider, (_, _) {});
      device = StripeDevice(container, store, secure);
      return;
    }
    if (artist == _Artist.onServer) {
      w.liveTips.serverKey = key;
      await w.addBand(
          link: w.stripe.addLink(), connection: StripeWorld.onServer('dead'));
      device = await w.device();
    } else {
      w.liveTips.hears = artist != _Artist.movedUnverified;
      await w.addBand();
      device = await w.device(guest: artist == _Artist.guest);
      await device.stripe.connect(key, draft: StripeDevice.draft);
      if (artist == _Artist.moved) await device.stripe.testConnection();
    }
    if (stored) {
      await device.container
          .read(accountDataRepositoryProvider)
          .appendRelayHistory(band, [_oldTip]);
    }
    await pumpEventQueue();
    if (trouble != null) make(trouble);
    w.stripe.homeLists = 0;
    w.stripe.requests.clear();
    device = await w.device(
      guest: artist == _Artist.guest,
      restarts: device,
      also: [
        stageCapabilityProvider.overrideWithValue(false),
        stripeMoveEndsProvider.overrideWithValue(moveEnds),
      ],
    );
    expect(app.stripeReports, complete);
  }

  void make(_Trouble trouble) {
    switch (trouble) {
      case _Trouble.expired:
        w.stripe.expired.add(key);
      case _Trouble.deleted:
        w.stripe.keys.remove(key);
      case _Trouble.forbidden:
        w.stripe.allow(key, denied: {'checkout/sessions'});
      case _Trouble.offline:
        w.stripe.offline = true;
      case _Trouble.outage:
        w.stripe.outage = true;
    }
  }

  Future<void> open(WidgetTester tester, Widget screen,
      {Size size = _phone}) async {
    tester.view.physicalSize = size;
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
        home: StripeKeyGuard(child: Scaffold(body: screen)),
      ),
    ));
    await settle(tester);
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  /// Stripe lets the old key wait, and refuses it once [release] is called.
  /// Returns how many of its requests are waiting. With [only] the others get
  /// their answer: a new key waits for a check of the webhook to end.
  int Function() holdOldKey({String? only}) {
    var waiting = 0;
    w.stripe.slow = (path, key) {
      if (key != this.key || only != null && path != only) return null;
      waiting++;
      return _held.future;
    };
    return () => waiting;
  }

  final _held = Completer<void>();

  Future<void> release(WidgetTester tester) async {
    w.stripe.expired.add(key);
    _held.complete();
    await settle(tester);
  }

  /// The band gets another key: pasted, or [sent] by another device. Both wait
  /// for a save of the details, so during one only [stored] brings the key.
  Future<void> newKey(WidgetTester tester,
      {bool sent = false, bool stored = false}) async {
    w.stripe.allow(fresh);
    await tester.runAsync(() async {
      if (stored && artist != _Artist.noAccount) {
        if (artist == _Artist.onServer) {
          // Another device has moved the band.
          await w.bandDoc().update({
            'stripeConnection': {
              ...StripeWorld.onServer('frsh'),
              'custody': 'device',
              'connectionId': 'conn_other',
              'endpointId': 'we_other',
              'connectedAtMs': 1,
            },
          });
          await pumpEventQueue();
        }
        await device.secure.writeDeviceKey(band, fresh);
        await device.container
            .read(appStateProvider.notifier)
            .refreshStripe(keyWorks: true);
        return;
      }
      if (artist == _Artist.noAccount) {
        await device.container.read(appStateProvider.notifier).connect(
            device.container.read(accountDataRepositoryProvider), band, fresh);
      } else if (sent) {
        await device.stripe.receive(band, fresh, transfer: 'transfer');
      } else {
        await device.stripe.connect(fresh, draft: StripeDevice.draft);
      }
      await pumpEventQueue();
    });
    expect(app.apiKey, fresh);
  }

  /// Every time the key is called dead from now on, also when the next answer
  /// takes that back.
  List<StripeKeyTrouble> marks() {
    final marks = <StripeKeyTrouble>[];
    device.container.listen(appStateProvider, (_, app) {
      if (app.stripeKeyTrouble == StripeKeyTrouble.dead) {
        marks.add(StripeKeyTrouble.dead);
      }
    });
    return marks;
  }

  /// Everything that is under way, in real time and in the test's.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
}

final _oldTip = Tip(
  id: 'cs_old',
  amountMinor: 700,
  currency: 'eur',
  createdAt: DateTime(2026, 12, 1),
  name: 'Maya',
  method: TipMethod.stripe,
);

final _oldSet = LiveSession(
  id: 'set_old',
  startedAt: DateTime(2026, 12, 1),
  currency: 'eur',
  goalMinor: 1000,
  tips: [_oldTip],
)..endedAt = DateTime(2026, 12, 1, 1);

/// No exception, no code and no part of a key.
void _nothingRaw(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
    expect(
        text.text.toPlainText(),
        isNot(matches(RegExp(
            r'Exception|HTTP|_expired|_error|[rs]k_(test|live)|acct_|dead'))));
  }
}

void main() {
  test('Stripe is asked once for a refused key, not again for 38 seconds',
      () async {
    final c = _Case(_Artist.noAccount);
    final store = await seededStore();
    await store.saveTipJar(kTestAccountId, c.w.jar('plink_1'));
    fakeAsync((async) {
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(c.key),
        stripeHttpClientProvider.overrideWithValue(c.w.stripe.client),
      ]);
      container.listen(recentTipsProvider, (_, _) {});
      async.flushMicrotasks();
      expect(container.read(recentTipsProvider).value?.problem,
          StripeProblem.dead);
      async.elapse(const Duration(minutes: 2));
      expect(c.w.stripe.requests, hasLength(1));
      container.dispose();
    });
  });

  test('without any answer, the artist waits 8 seconds', () async {
    final c = _Case(_Artist.noAccount)..w.stripe.silent = true;
    final store = await seededStore();
    await store.saveTipJar(kTestAccountId, c.w.jar('plink_1'));
    fakeAsync((async) {
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(c.key),
        stripeHttpClientProvider.overrideWithValue(c.w.stripe.client),
      ]);
      container.listen(recentTipsProvider, (_, _) {});
      async.elapse(kStripePatience);
      expect(container.read(recentTipsProvider).value?.problem,
          StripeProblem.offline);
      container.dispose();
    });
  });

  test('what Stripe says becomes one of four problems', () {
    StripeProblem of(int status, [String? code]) => stripeProblemOf(
        StripeApiException(statusCode: status, message: 'x', code: code));
    expect(of(401, 'api_key_expired'), StripeProblem.dead);
    expect(of(401, 'invalid_api_key'), StripeProblem.dead);
    expect(of(403), StripeProblem.noPermission);
    expect(of(403, 'more_permissions_required'), StripeProblem.noPermission);
    expect(of(429), StripeProblem.busy);
    expect(of(500), StripeProblem.busy);
    expect(stripeProblemOf(const StripeNetworkException('x')),
        StripeProblem.offline);
    expect(stripeProblemOf(StateError('x')), StripeProblem.busy);
  });

  group('Home', () {
    for (final artist in _Artist.values) {
      for (final trouble in _Trouble.values) {
        for (final (device, size) in [('phone', _phone), ('tablet', _tablet)]) {
          for (final stored in [true, false]) {
            testWidgets(
                '${artist.name}, ${trouble.name}, $device, '
                '${stored ? 'stored tips' : 'no stored tips'}', (tester) async {
              final c = _Case(artist);
              await tester
                  .runAsync(() => c.start(stored: stored, trouble: trouble));
              await c.open(tester, const HomeScreen(), size: size);
              _nothingRaw(tester);
              expect(find.byType(CircularProgressIndicator), findsNothing);

              final dead =
                  trouble == _Trouble.expired || trouble == _Trouble.deleted;
              final forbidden = trouble == _Trouble.forbidden;
              Matcher when(bool shown) => shown ? findsOneWidget : findsNothing;

              // The card, the same on every screen size.
              expect(find.text(_t('stripe.card_dead.body')),
                  when(dead && c.complete));
              expect(find.text(_t('stripe.card_dead.body_missing')),
                  when(dead && !c.complete));
              expect(find.text(_t('stripe.card_no_read.body')),
                  when(forbidden && !c.complete));
              expect(find.text(_t('onboarding.connect.title')),
                  when(dead || forbidden && !c.complete));

              // The list, which a phone does not have.
              final list = size == _tablet;
              expect(find.text('Maya'), when(list && stored));
              String? line;
              if (trouble == _Trouble.offline) {
                line = stored ? 'home.tips.offline' : 'home.tips.offline_empty';
              } else if (!c.complete) {
                line = trouble == _Trouble.outage
                    ? stored
                        ? 'home.tips.busy'
                        : 'home.tips.busy_empty'
                    : stored
                        ? null
                        : 'home.tips.after_connect';
              }
              for (final key in kEnStrings.keys
                  .where((key) => key.startsWith('home.tips.'))) {
                expect(find.text(_t(key)), when(list && key == line),
                    reason: key);
              }
              expect(find.text(_t('home.no_tips_yet')),
                  when(list && !stored && line == null));
              expect(
                  find.text(_t('stripe.late.retry')),
                  when(list &&
                      (trouble == _Trouble.offline ||
                          trouble == _Trouble.outage && !c.complete)));

              // One request for the card and the list, and none on the phone
              // of a band that was checked at the start.
              expect(c.lists, lessThanOrEqualTo(1));
              if (c.complete && !list) expect(c.lists, 0);
            });
          }
        }
      }
    }

    for (final artist in _Artist.values) {
      testWidgets('${artist.name}: a key that works shows no card',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        await c.open(tester, const HomeScreen());
        expect(find.text(_t('onboarding.connect.title')), findsNothing);
        expect(c.app.stripeKeyTrouble, isNull);
      });

      testWidgets('${artist.name}: the key dies while the app is in the back, '
          'and works again later', (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        await c.open(tester, const HomeScreen());
        c.make(_Trouble.expired);
        final before = c.lists;
        await c.comeBack(tester);
        expect(c.lists, before + 1);
        expect(find.text(_t('stripe.card_late.title')), findsOneWidget);
        await tester.pump(const Duration(minutes: 5));
        await c.settle(tester);
        expect(c.lists, before + 1, reason: 'no timer');

        c.w.stripe.expired.clear();
        await c.comeBack(tester);
        expect(find.text(_t('stripe.card_late.title')), findsNothing);
      });

      testWidgets('${artist.name}: a refusal at the start is not asked for '
          'again', (tester) async {
        final c = _Case(artist);
        await tester.runAsync(() => c.start(trouble: _Trouble.expired));
        await c.open(tester, const HomeScreen());
        await tester.pump(const Duration(minutes: 5));
        await c.settle(tester);
        expect(find.text(_t('stripe.card_late.title')), findsOneWidget);
        // Two where the check of the webhook and the list start together.
        expect(
            c.w.stripe.requests.length,
            switch (artist) {
              _Artist.movedUnverified || _Artist.guest => lessThanOrEqualTo(2),
              _ => 1,
            },
            reason: '${c.w.stripe.requests}');
      });

      for (final (move, ends) in [('off', null), ('on', DateTime(2099))]) {
        testWidgets('${artist.name}, the move card $move: the button leads to '
            'a new key, and with it the card is gone', (tester) async {
          final c = _Case(artist, moveEnds: ends);
          await tester.runAsync(() => c.start(trouble: _Trouble.expired));
          final link = c.app.tipJar!.paymentLinkId;
          // Wider than a phone, for the wide test font on the page with the field.
          // Kept current while another page covers Home. Riverpod complains in
          // debug builds when a chain of providers is computed on the way back.
          c.device.container
            ..listen(stripeRequestsProvider, (_, _) {})
            ..listen(pushNudgeVisibleProvider, (_, _) {});
          await c.open(tester, const HomeScreen(), size: const Size(599, 1600));
          await tester.tap(find.text(_t('onboarding.connect.title')));
          await c.settle(tester);
          if (artist == _Artist.noAccount) {
            expect(find.byType(StripeKeyScreen), findsOneWidget);
            expect(find.text(_t('settings.stripe_key.replace_warning')),
                findsOneWidget);
          } else {
            expect(find.byType(StripeStepsScreen), findsOneWidget);
            await tester.tap(find.text(_t('stripe.create.have')));
            await c.settle(tester);
          }

          c.w.stripe.allow(c.fresh);
          c.w.liveTips.hears = true;
          await tester.enterText(find.byType(TextField), c.fresh);
          await tester.pump();
          await tester.tap(find.byType(LtPrimaryButton).last);
          await c.settle(tester);
          await tester.runAsync(() => pumpEventQueue(times: 300));
          await c.settle(tester);
          expect(tester.takeException(), isNull);
          expect(c.app.apiKey, c.fresh);
          expect(c.app.stripeKeyTrouble, isNull);
          // Without an account a new key makes a new tip link.
          expect(c.app.tipJar!.paymentLinkId == link,
              artist != _Artist.noAccount);
          if (artist != _Artist.noAccount) {
            expect(c.w.everythingOnTheServer, isNot(contains(c.fresh)));
            // The fake Firestore does not always tell of a change made between
            // two frames. One more write does.
            await tester.runAsync(() async {
              await c.w.db
                  .doc('users/${StripeWorld.uid}/bands/${StripeWorld.band}')
                  .update({'seen': true});
              await pumpEventQueue();
            });
            await c.settle(tester);
            tester.state<NavigatorState>(find.byType(Navigator).first)
                .popUntil((route) => route.isFirst);
          }
          await c.settle(tester);
          expect(find.byType(HomeScreen), findsOneWidget);
          expect(find.text(_t('stripe.card_late.title')), findsNothing);
          expect(find.text(_t('stripe.card.title')), findsNothing);
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }

    testWidgets('a dead key comes before the move card', (tester) async {
      final c = _Case(_Artist.onServer);
      await tester.runAsync(() => c.start(trouble: _Trouble.expired));
      final moving = ProviderScope(
        overrides: [
          stripeMoveEndsProvider.overrideWithValue(DateTime(2099)),
        ],
        child: const HomeScreen(),
      );
      await c.open(tester, moving);
      expect(find.text(_t('stripe.card_dead.body_missing')), findsOneWidget);
      // Both cards have the same title and button.
      expect(find.text(_t('stripe.card.title')), findsOneWidget);
      expect(find.textContaining('We kept the key'), findsNothing);
    });

    testWidgets('"Try again" asks once more', (tester) async {
      final c = _Case(_Artist.guest);
      await tester.runAsync(() => c.start(trouble: _Trouble.offline));
      await c.open(tester, const HomeScreen(), size: _tablet);
      c.w.stripe.offline = false;
      await tester.tap(find.text(_t('stripe.late.retry')));
      await c.settle(tester);
      expect(c.lists, 1);
      expect(find.text(_t('home.tips.offline')), findsNothing);
    });
  });

  group('History', () {
    for (final artist in _Artist.values) {
      for (final trouble in _Trouble.values) {
        for (final (device, size) in [
          ('phone', _phone),
          ('wide', const Size(1300, 1600)),
        ]) {
          testWidgets('${artist.name}, ${trouble.name}, $device',
              (tester) async {
            final c = _Case(artist);
            await tester.runAsync(() => c.start(trouble: trouble));
            await c.open(tester, const HistoryScreen(), size: size);
            await tester.tap(find.text(_t('history.tab_tips')).last);
            await c.settle(tester);
            _nothingRaw(tester);
            expect(find.text('Maya'), findsOneWidget);
            final line = switch (trouble) {
              _Trouble.offline => 'home.tips.offline',
              _ when c.complete => null,
              _Trouble.outage => 'home.tips.busy',
              _ => 'home.tips.after_connect',
            };
            for (final key in kEnStrings.keys
                .where((key) => key.startsWith('home.tips.'))) {
              expect(find.text(_t(key)),
                  key == line ? findsOneWidget : findsNothing);
            }
            expect(
                find.text(_t('onboarding.connect.title')),
                line == 'home.tips.after_connect'
                    ? findsOneWidget
                    : findsNothing);
            expect(find.byType(CircularProgressIndicator), findsNothing);
          });
        }
      }
    }
  });

  group('a change that Stripe refuses:', () {
    Future<void> save(WidgetTester tester, _Case c) async {
      await c.open(tester, const AccountDetailsScreen());
      await tester.enterText(find.byType(TextField).first, 'Neon Wolves');
      await tester.pump();
      await tester.ensureVisible(find.byType(LtPrimaryButton).first);
      await tester.tap(find.byType(LtPrimaryButton).first);
      await c.settle(tester);
    }

    for (final artist in _Artist.values) {
      final own = artist == _Artist.onServer || artist == _Artist.noAccount;

      testWidgets('${artist.name}: the details with an expired key',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        c.make(_Trouble.expired);
        await save(tester, c);
        _nothingRaw2(tester);
        expect(find.text(_t('stripe.dead.title')), findsOneWidget);
        expect(find.text(_t('stripe.card_dead.body_missing')),
            own ? findsOneWidget : findsNothing);
        expect(find.text(_t('stripe.unfit.remove')),
            own ? findsNothing : findsOneWidget);
        if (!own) return;
        await tester.tap(find.text(_t('onboarding.connect.title')));
        await c.settle(tester);
        expect(
            find.byType(artist == _Artist.noAccount
                ? StripeKeyScreen
                : StripeStepsScreen),
            findsOneWidget);
      });

      testWidgets('${artist.name}: the details without the permission',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        c.w.stripe.allow(c.key, denied: {'products:write'});
        await save(tester, c);
        _nothingRaw(tester);
        expect(find.text(_t('stripe.no_permission.body')), findsOneWidget);
        expect(find.text(_t('onboarding.connect.title')), findsOneWidget);
        expect(c.app.stripeKeyTrouble, isNull, reason: 'the key still works');
      });

      for (final (trouble, text) in [
        (_Trouble.offline, 'stripe.error.no_connection'),
        (_Trouble.outage, 'stripe.error.busy'),
      ]) {
        testWidgets('${artist.name}: the details, ${trouble.name}',
            (tester) async {
          final c = _Case(artist);
          await tester.runAsync(c.start);
          c.make(trouble);
          await save(tester, c);
          _nothingRaw(tester);
          expect(find.text(_t(text)), findsOneWidget);
          expect(find.text(_t('onboarding.connect.title')), findsNothing);
        });
      }
    }

    for (final (what, text) in [
      (_Trouble.offline, 'stripe.error.no_connection'),
      (_Trouble.outage, 'stripe.error.busy'),
    ]) {
      testWidgets('a new tip link, ${what.name}', (tester) async {
        final c = _Case(_Artist.noAccount);
        await tester.runAsync(c.start);
        c.make(what);
        await c.open(tester, const JarSetupScreen(recreate: true),
            size: const Size(599, 1600));
        await tester.tap(find.byType(LtPrimaryButton).first);
        await c.settle(tester);
        _nothingRaw(tester);
        expect(find.text(_t(text)), findsOneWidget);
        expect(find.byIcon(Icons.open_in_new_rounded), findsNothing);
      });
    }

    testWidgets('a new tip link: the sheet still leads on when the page below '
        'it is gone', (tester) async {
      final c = _Case(_Artist.noAccount);
      await tester.runAsync(() => c.start(trouble: _Trouble.expired));
      await c.device.local.clearTipJar(c.band);
      c.device.container.invalidate(appStateProvider);
      // Like RootGate: the page goes when the band needs no tip link any more.
      await c.open(
          tester,
          Consumer(
              builder: (_, ref, _) =>
                  ref.watch(appStateProvider.select((app) => app.stripeNeedsJar))
                      ? const JarSetupScreen()
                      : const SizedBox()));
      await tester.enterText(find.byType(TextField).first, 'Neon Foxes');
      await tester.pump();
      await tester.tap(find.byType(LtPrimaryButton).first);
      await c.settle(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      await tester.tap(find.text(_t('onboarding.connect.title')));
      await c.settle(tester);
      expect(find.byType(StripeKeyScreen), findsOneWidget);
    });

    for (final (what, sheet) in [
      (_Trouble.expired, 'stripe.dead.title'),
      (_Trouble.forbidden, 'stripe.no_permission.body'),
    ]) {
      testWidgets('song links, ${what.name}', (tester) async {
        final c = _Case(_Artist.guest);
        await tester.runAsync(() async {
          await c.start();
          await c.device.container.read(appStateProvider.notifier).saveSongRequests(
              c.device.container.read(accountDataRepositoryProvider),
              c.app.storageId,
              const SongRequestSettings(
                      enabled: true,
                      methods: [],
                      songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
        });
        what == _Trouble.expired
            ? c.make(what)
            : c.w.stripe.allow(c.key, denied: {'products:write'});
        await c.open(tester, const SongRequestsScreen());
        // The check at the start has not told yet.
        c.device.container.read(appStateProvider.notifier).stripeKeyAccepted();
        await tester.tap(find.byType(Checkbox).first);
        await c.settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.text(_t(sheet)), findsOneWidget);
      });
    }
  });

  testWidgets('on a phone the line keeps its width, the button goes below',
      (tester) async {
    for (final (width, below) in [(280.0, true), (500.0, false)]) {
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: StripeTipsLine(
                  problem: StripeProblem.dead, empty: true, onNewKey: () {}),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final text = tester.getRect(find.text(_t('home.tips.after_connect')));
      final button = tester.getRect(find.byType(TextButton));
      expect(button.top >= text.bottom, below);
    }
  });

  group('a set', () {
    for (final artist in _Artist.values) {
      for (final trouble in _Trouble.values) {
        testWidgets('${artist.name}, ${trouble.name}: starts, and says what '
            'the artist has to know', (tester) async {
          mockWakelock();
          final c = _Case(artist);
          await tester.runAsync(() => c.start(trouble: trouble));
          if (trouble == _Trouble.forbidden) {
            // What a set reads.
            c.w.stripe.allow(c.key, denied: {'events'});
          }
          final live = c.device.container.read(liveSessionProvider.notifier);
          addTearDown(() => tester.runAsync(() => live.stop()));
          await tester.runAsync(() => live.start(goalMinor: 10000));
          await c.open(tester, const LiveScreen(), size: _phone);
          _nothingRaw(tester);
          final state = c.device.container.read(liveSessionProvider)!;
          final refused =
              trouble != _Trouble.offline && trouble != _Trouble.outage;
          expect(find.text(_t('live.stripe_dead_banner')),
              refused && !c.complete ? findsOneWidget : findsNothing);
          if (refused && !c.complete) {
            expect(tester.getTopLeft(find.byType(ClassicStage)).dy,
                greaterThan(tester
                    .getBottomLeft(find.text(_t('live.stripe_dead_banner')))
                    .dy),
                reason: 'the banner must not cover the amount');
          }
          expect(
              find.byTooltip(_t('live.connection_trouble')),
              refused ? findsNothing : findsOneWidget);
          expect(state.health,
              refused && c.complete ? PollHealth.ok : PollHealth.error);
          await tester.pumpWidget(const SizedBox());
          await tester.runAsync(() => live.stop());
        });
      }
    }
  });

  testWidgets('a refusal of the key that is not confirmed yet says nothing '
      'about the one in use', (tester) async {
    final c = _Case(_Artist.moved);
    await tester.runAsync(() async {
      await c.start();
      await c.device.secure.writePendingKey(c.band, fakeKey('nope'));
      await c.device.container.read(stripeKeyProvider.notifier).check();
    });
    expect(c.app.stripeKeyTrouble, isNull);
  });

  group('a late refusal of the old key', () {
    const otherBand = 'band_2';
    final otherKey = fakeKey('othr');

    /// Another band of the account with a key that works, not open.
    Future<void> addOtherBand(WidgetTester tester, _Case c) =>
        tester.runAsync(() async {
          c.w.stripe.allow(otherKey);
          await c.w.addBand(
              id: otherBand, name: 'Quiet Owls', link: c.w.stripe.addLink());
          await c.device.secure.writeDeviceKey(otherBand, otherKey);
          await pumpEventQueue();
        });

    Future<void> openOtherBand(WidgetTester tester, _Case c) async {
      await tester.runAsync(() async {
        await c.device.container
            .read(appStateProvider.notifier)
            .switchAccount(otherBand);
        await pumpEventQueue();
      });
      expect(c.app.accountId, otherBand);
      expect(c.app.keyInUse, isNotNull);
    }

    void nothingIsWrong(_Case c) {
      expect(c.app.keyInUse, isNotNull);
      expect(c.app.stripeKeyTrouble, isNull);
      expect(find.text(_t('stripe.dead.title')), findsNothing);
      expect(find.text(_t('stripe.card_late.title')), findsNothing);
      expect(find.text(_t('stripe.card_dead.body_missing')), findsNothing);
      expect(find.text(_t('home.tips.after_connect')), findsNothing);
    }

    for (final artist in _Artist.values) {
      final account = artist != _Artist.noAccount;

      testWidgets('${artist.name}: the song links, after a new key',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(() async {
          await c.start();
          await c.device.container.read(appStateProvider.notifier).saveSongRequests(
              c.device.container.read(accountDataRepositoryProvider),
              c.app.storageId,
              const SongRequestSettings(
                      enabled: true,
                      methods: [],
                      songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]));
        });
        await c.open(tester, const SongRequestsScreen());
        final waiting = c.holdOldKey();
        await tester.tap(find.byType(Checkbox).first);
        await c.settle(tester);
        expect(waiting(), greaterThan(0));
        await c.newKey(tester, stored: true);
        await c.release(tester);
        expect(tester.takeException(), isNull);
        nothingIsWrong(c);
        expect(c.app.canChangeStripe, isTrue);
        expect(find.text(_t('settings.requests.stripe_sync_failed')),
            findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
      });

      testWidgets('${artist.name}: the details, after a new key',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        await c.open(tester, const AccountDetailsScreen());
        final waiting = c.holdOldKey();
        await tester.enterText(find.byType(TextField).first, 'Neon Wolves');
        await tester.pump();
        await tester.ensureVisible(find.byType(LtPrimaryButton).first);
        await tester.tap(find.byType(LtPrimaryButton).first);
        await c.settle(tester);
        expect(waiting(), greaterThan(0));
        await c.newKey(tester, stored: true);
        await c.release(tester);
        _nothingRaw(tester);
        nothingIsWrong(c);
        expect(find.text(_t('stripe.error.busy')), findsOneWidget);
      });

      for (final (what, change) in [
        ('a new key', (WidgetTester t, _Case c) => c.newKey(t)),
        if (artist == _Artist.moved || artist == _Artist.movedUnverified)
          (
            'a key from another device',
            (WidgetTester t, _Case c) => c.newKey(t, sent: true)
          ),
        if (account) ('a change of band', openOtherBand),
      ]) {
        testWidgets('${artist.name}: History, after $what', (tester) async {
          final c = _Case(artist);
          await tester.runAsync(c.start);
          if (account) await addOtherBand(tester, c);
          final waiting = c.holdOldKey(only: 'checkout/sessions');
          await c.open(tester, const HistoryScreen());
          await tester.tap(find.text(_t('history.tab_tips')).last);
          await c.settle(tester);
          expect(waiting(), greaterThan(0));
          await change(tester, c);
          final marks = c.marks();
          await c.release(tester);
          _nothingRaw(tester);
          nothingIsWrong(c);
          expect(marks, isEmpty);
          expect(find.text('Maya'), findsNothing,
              reason: 'Stripe has answered: the stored tips are not needed');
        });

        testWidgets('${artist.name}: Home, after $what', (tester) async {
          final c = _Case(artist);
          await tester.runAsync(c.start);
          if (account) await addOtherBand(tester, c);
          final waiting = c.holdOldKey(only: 'checkout/sessions');
          await c.open(tester, const HomeScreen());
          expect(waiting(), greaterThan(0));
          await change(tester, c);
          final marks = c.marks();
          await c.release(tester);
          nothingIsWrong(c);
          expect(marks, isEmpty);
        });
      }

      testWidgets('${artist.name}: whoever tells of it', (tester) async {
        final c = _Case(artist);
        await tester.runAsync(c.start);
        final old = c.device.container.read(stripeRequestsProvider)!;
        final key = c.app.keyInUse;
        await c.newKey(tester);
        c.device.stripe.answered(old, StripeProblem.dead);
        expect(c.app.stripeKeyTrouble, isNull);
        c.device.container.read(appStateProvider.notifier).stripeKeyRefused(key);
        expect(c.app.stripeKeyTrouble, isNull);
      });
    }

    for (final (what, otherOne) in [
      ('a new key', false),
      ('a change of band', true),
    ]) {
      testWidgets('disconnecting, after $what', (tester) async {
        final c = _Case(_Artist.guest);
        await tester.runAsync(c.start);
        await addOtherBand(tester, c);
        bool? done;
        Object? error;
        await c.open(
            tester,
            Consumer(
                builder: (context, ref, _) => TextButton(
                    onPressed: () async {
                      try {
                        done = await disconnectStripeWithQuestions(context, ref,
                            onBusy: (_) {});
                      } catch (e) {
                        error = e;
                      }
                    },
                    child: const Text('go'))));
        final waiting = c.holdOldKey();
        await tester.tap(find.text('go'));
        await c.settle(tester);
        await tester.tap(find.byType(FilledButton).last);
        await c.settle(tester);
        expect(waiting(), greaterThan(0));
        if (otherOne) {
          await openOtherBand(tester, c);
        } else {
          c.w.stripe.allow(c.fresh);
          await tester.runAsync(() async {
            await c.device.secure.writeDeviceKey(c.band, c.fresh);
            await c.device.container
                .read(appStateProvider.notifier)
                .refreshStripe(keyWorks: true);
          });
          expect(c.app.apiKey, c.fresh);
        }
        await c.release(tester);
        expect(tester.takeException(), isNull);
        expect(done, otherOne ? isFalse : isNull);
        expect(error, otherOne ? isNull : isA<StripeApiException>());
        expect(find.byType(AlertDialog), findsNothing);
        nothingIsWrong(c);
      });
    }

    testWidgets('disconnecting in Settings says that Stripe stays connected',
        (tester) async {
      final c = _Case(_Artist.guest);
      await tester.runAsync(c.start);
      await c.open(tester, const StripeKeyScreen(),
          size: const Size(599, 2400));
      final waiting = c.holdOldKey();
      final button = find.text(_t('settings.stripe_key.disconnect_button'));
      await tester.ensureVisible(button.last);
      await tester.tap(button.last);
      await c.settle(tester);
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
      await c.settle(tester);
      expect(waiting(), greaterThan(0));
      c.w.stripe.allow(c.fresh);
      await tester.runAsync(() async {
        await c.device.secure.writeDeviceKey(c.band, c.fresh);
        await c.device.container
            .read(appStateProvider.notifier)
            .refreshStripe(keyWorks: true);
      });
      await c.release(tester);
      expect(tester.takeException(), isNull);
      nothingIsWrong(c);
      expect(find.text(_t('stripe.disconnect_failed')), findsOneWidget);
      expect(c.app.hasStripe, isTrue);
    });

    for (final artist in [_Artist.moved, _Artist.movedUnverified]) {
      testWidgets('${artist.name}: a key from another device clears the card, '
          'and it stays away', (tester) async {
        final c = _Case(artist);
        await tester.runAsync(() => c.start(trouble: _Trouble.expired));
        await c.open(tester, const HomeScreen());
        expect(find.text(_t('stripe.card_late.title')), findsOneWidget);
        // The old key is being asked about once more when the new one comes.
        final waiting = c.holdOldKey();
        await c.comeBack(tester);
        expect(waiting(), greaterThan(0));
        await c.newKey(tester, sent: true);
        final marks = c.marks();
        await c.settle(tester);
        expect(find.text(_t('stripe.card_late.title')), findsNothing);
        await c.release(tester);
        nothingIsWrong(c);
        expect(marks, isEmpty);
      });
    }

    testWidgets('a new tip link, after a new key', (tester) async {
      final c = _Case(_Artist.noAccount);
      await tester.runAsync(c.start);
      await c.open(tester, const JarSetupScreen(recreate: true),
          size: const Size(599, 1600));
      final waiting = c.holdOldKey();
      await tester.tap(find.byType(LtPrimaryButton).first);
      await c.settle(tester);
      expect(waiting(), greaterThan(0));
      await c.newKey(tester);
      await c.release(tester);
      _nothingRaw(tester);
      nothingIsWrong(c);
      expect(find.text(_t('stripe.error.busy')), findsOneWidget);
    });
  });

  group('History, when the app comes back to the front', () {
    Future<void> openTips(WidgetTester tester, _Case c) async {
      await c.open(tester, const HistoryScreen());
      await tester.tap(find.text(_t('history.tab_tips')).last);
      await c.settle(tester);
    }

    for (final (artist, trouble, line) in [
      (_Artist.guest, _Trouble.expired, 'home.tips.after_connect'),
      (_Artist.onServer, _Trouble.outage, 'home.tips.busy'),
      (_Artist.noAccount, _Trouble.offline, 'home.tips.offline'),
      (_Artist.moved, _Trouble.offline, 'home.tips.offline'),
    ]) {
      testWidgets('${artist.name}, ${trouble.name}: a line that is over goes',
          (tester) async {
        final c = _Case(artist);
        await tester.runAsync(() => c.start(trouble: trouble));
        await openTips(tester, c);
        expect(find.text(_t(line)), findsOneWidget);
        // Still so.
        await c.comeBack(tester);
        expect(find.text(_t(line)), findsOneWidget);
        expect(find.text('Maya'), findsOneWidget);

        c.w.stripe
          ..expired.clear()
          ..outage = false
          ..offline = false;
        final waiting = c.holdOldKey(only: 'checkout/sessions');
        await c.comeBack(tester);
        // One more where the check of the webhook asks for missed tips.
        expect(waiting(), greaterThan(0));
        expect(find.text('Maya'), findsOneWidget,
            reason: 'the stored tips stay until the answer is here');
        c._held.complete();
        await c.settle(tester);
        expect(find.text(_t(line)), findsNothing);
        expect(find.text('Maya'), findsNothing);
      });
    }

    testWidgets('without such a line Stripe is not asked', (tester) async {
      final c = _Case(_Artist.guest);
      await tester.runAsync(c.start);
      await openTips(tester, c);
      final asked = c.w.stripe.requests.length;
      await c.comeBack(tester);
      expect(c.w.stripe.requests, hasLength(asked));
    });

    testWidgets('another band meanwhile: its list starts empty',
        (tester) async {
      final c = _Case(_Artist.guest);
      await tester.runAsync(() => c.start(trouble: _Trouble.offline));
      await tester.runAsync(() async {
        await c.w.addBand(id: 'band_2', link: c.w.stripe.addLink());
        await c.device.secure.writeDeviceKey('band_2', c.fresh);
        await pumpEventQueue();
      });
      await openTips(tester, c);
      c.w.stripe.offline = false;
      c.holdOldKey();
      await c.comeBack(tester);
      expect(find.text('Maya'), findsOneWidget);
      await tester.runAsync(() => c.device.container
          .read(appStateProvider.notifier)
          .switchAccount('band_2'));
      await tester.pump();
      expect(find.text('Maya'), findsNothing);
      c._held.complete();
      await c.settle(tester);
    });
  });

  testWidgets('both banners of a set stand above the amount', (tester) async {
    mockWakelock();
    final c = _Case(_Artist.noAccount);
    await tester.runAsync(() async {
      final store = await seededStore(bandName: 'Neon Foxes');
      final secure = FakeSecureStore();
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(secure),
        stageCapabilityProvider.overrideWithValue(false),
        liveSessionProvider.overrideWith(_TwoTroubles.new),
      ]);
      addTearDown(container.dispose);
      c.device = StripeDevice(container, store, secure);
    });
    await c.open(tester, const LiveScreen());
    expect(tester.takeException(), isNull);
    final amount = tester.getTopLeft(find.byType(ClassicStage)).dy;
    for (final text in ['live.relay_down_banner', 'live.stripe_dead_banner']) {
      expect(amount,
          greaterThan(tester.getBottomLeft(find.text(_t(text))).dy));
    }
    await tester.pumpWidget(const SizedBox());
  });
}

class _TwoTroubles extends LiveSessionController {
  @override
  LiveState? build() => LiveState(
        session: LiveSession(
            id: 'set_1',
            startedAt: DateTime(2026, 12, 1),
            currency: 'eur',
            goalMinor: 1000,
            tips: []),
        health: PollHealth.error,
        problem: StripeProblem.dead,
        relay: RelayHealth.down,
      );
}

/// Like [_nothingRaw], beside the last four characters the sheet shows.
void _nothingRaw2(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(find.textContaining('Exception'), findsNothing);
  expect(find.textContaining('rk_'), findsNothing);
}
