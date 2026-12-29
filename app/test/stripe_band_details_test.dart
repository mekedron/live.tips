import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart' show UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_problem.dart';
import 'package:live_tips/data/stripe/stripe_song_link_sync.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/features/home/home_screen.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_done_screen.dart';
import 'package:live_tips/features/onboarding/relay_setup_screen.dart';
import 'package:live_tips/features/settings/account_details_screen.dart';
import 'package:live_tips/features/settings/relay_method_screen.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/deleted_accounts.dart';
import 'package:live_tips/state/onboarding_draft.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// "Profile details" is saved while the artist goes on: the page is left and
/// something else is opened during every single wait of the save.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const a = StripeWorld.band;
  const b = 'acc_two';
  const uidB = 'uid_b';
  final keyA = fakeKey('aaaa');
  final keyB = fakeKey('bbbb');

  Future<void> turns(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// The limited wait for the database takes no time in [body].
  Future<T> hurried<T>(Future<T> Function() body) => runZoned(body,
      zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, wait, done) => parent.createTimer(
              zone,
              wait == const Duration(seconds: 5)
                  ? const Duration(milliseconds: 20)
                  : wait,
              done)));

  /// Two bands of one account, each with its own Stripe account and tip page.
  /// A is open.
  Future<_Scene> scene(WidgetTester tester,
      {AccountSessions? sessions, List<Override> also = const []}) async {
    final w = StripeWorld()
      ..stripe.allow(keyA, account: 'A')
      ..stripe.allow(keyB, account: 'B');
    final s = _Scene(w);
    await tester.runAsync(() async {
      await w.addBand(name: 'Band A');
      await w.addBand(id: b, name: 'Band B');
      s.phone = await w.device(sessions: sessions, also: [
        relayClientProvider.overrideWithValue(
            RelayClient(auth: FakeRelayAuth(), invoke: s.page)),
        relayLinkNoticeProvider.overrideWith(_NoNotice.new),
        ...also,
      ]);
      final app = s.phone.container.read(appStateProvider.notifier);
      for (final (id, key, name) in [(b, keyB, 'Band B'), (a, keyA, 'Band A')]) {
        await s.phone.secure.writeRelaySecret(id, 'secret_$id');
        await s.repo.saveRelayJar(
            id,
            RelayJar(
                jarId: 'jar_$id',
                tipUrl: 'https://tip.live.tips/t/$id',
                artistName: id,
                currency: 'eur',
                revolutUsername: 'rev_$id',
                createdAtMs: 1));
        await app.switchAccount(id);
        await s.phone.stripe.connect(key, draft: (
          currency: 'eur',
          displayName: name,
          thankYouMessage: 'Thanks',
        ));
        await pumpEventQueue();
      }
      s.pages.clear();
      w.liveTips.calls.clear();
      s.oldLink = s.phone.app.tipJar!.paymentLinkId;
      s.bandB = await w.bandData(b);
    });
    return s;
  }

  Future<void> openPage(
      WidgetTester tester, StripeDevice phone, Widget page) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    // The test font is twice as wide as the app's.
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: phone.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => page)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await turns(tester);
  }

  /// Fills the page in and taps "Save changes". The save then stops at its
  /// [stopAt]th wait, where [meanwhile] happens after the page was left.
  /// Returns whether there was such a wait.
  Future<bool> save(
    WidgetTester tester,
    _Scene s, {
    required bool currency,
    required int stopAt,
    required Future<void> Function() meanwhile,
    bool leave = true,
  }) async {
    await openPage(tester, s.phone, const AccountDetailsScreen());
    await tester.enterText(find.byType(TextField).first, 'New Name');
    if (currency) {
      await tester.tap(find.textContaining('EUR').first);
      await turns(tester);
      await tester.tap(find.textContaining('USD').last);
      await turns(tester);
    }
    final here = Completer<void>();
    final go = Completer<void>();
    var waits = 0;
    s.onWait = (what) async {
      if (++waits != stopAt) return;
      s.stoppedAt = what;
      here.complete();
      await go.future;
    };
    await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
    await tester.pump();
    if (currency) {
      await turns(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Replace link'));
    }
    await turns(tester);
    if (!here.isCompleted) return false;
    if (leave) {
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await turns(tester);
      expect(find.byType(AccountDetailsScreen), findsNothing);
    }
    await tester.runAsync(meanwhile);
    await tester.pump();
    go.complete();
    await turns(tester);
    await turns(tester);
    s.onWait = null;
    return true;
  }

  List<String> payable(_Scene s, String account) => [
        for (final link in s.w.stripe.links.entries)
          if (link.value['account'] == account && link.value['active'] == true)
            link.key,
      ];

  Future<void> expectBandBUntouched(_Scene s, String at) async {
    final now = await s.w.bandData(b);
    for (final field in ['name', 'tipJar', 'relayJar', 'bandSettings']) {
      expect(now[field], s.bandB[field], reason: '$field of B, $at');
    }
    expect((now['stripeConnection'] as Map)['connectionId'],
        (s.bandB['stripeConnection'] as Map)['connectionId'],
        reason: at);
    expect(await s.phone.secure.readDeviceKey(b), keyB, reason: at);
    expect(payable(s, 'B'), [(s.bandB['tipJar'] as Map)['paymentLinkId']],
        reason: at);
    expect([
      for (final call in s.pages)
        if (call.name != 'createJar') call.args['jarId'],
    ], everyElement(anyOf('jar_$a', 'jar_new')), reason: at);
    expect(s.w.liveTips.argsOf('stripeLinksSync'),
        everyElement(containsPair('bandId', a)),
        reason: at);
  }

  /// Signs a second account in, with a band of its own.
  Future<void> addOtherAccount(_Scene s) async {
    await s.w.db
        .doc('users/$uidB/bands/acc_b')
        .set({'name': 'Second Act', 'createdAtMs': 1});
    await s.phone.container.read(accountsDirectoryProvider.notifier).upsert(
        const AppAccount(id: uidB, name: 'B', kind: AccountKind.google));
  }

  Future<void> openOtherAccount(_Scene s) async {
    await s.phone.container
        .read(accountsDirectoryProvider.notifier)
        .setActive(uidB);
    await pumpEventQueue();
  }

  Future<void> expectOtherAccountUntouched(_Scene s, String at) async {
    expect(s.phone.app.accountId, 'acc_b', reason: at);
    expect(s.phone.app.displayName, 'Second Act', reason: at);
    expect(s.phone.app.tipJar, isNull, reason: at);
    expect(s.phone.app.relayJar, isNull, reason: at);
    final other = (await s.w.db.doc('users/$uidB/bands/acc_b').get()).data()!;
    expect(other.keys, isNot(contains('tipJar')), reason: at);
    expect(other.keys, isNot(contains('relayJar')), reason: at);
    expect(other['name'], 'Second Act', reason: at);
    expect(await s.phone.secure.readRelaySecret('acc_b'), isNull, reason: at);
    expect(await s.phone.secure.readDeviceKey('acc_b'), isNull, reason: at);
  }

  /// Everything A should have after its save, everywhere it lives.
  Future<void> expectBandASaved(_Scene s, String at,
      {required bool currency}) async {
    final now = await s.w.bandData();
    expect(now['name'], 'New Name', reason: at);
    final jar = now['tipJar'] as Map;
    expect(jar['displayName'], 'New Name', reason: at);
    expect(jar['currency'], currency ? 'usd' : 'eur', reason: at);
    expect(payable(s, 'A'), [jar['paymentLinkId']], reason: at);
    expect(jar['paymentLinkId'], currency ? isNot(s.oldLink) : s.oldLink,
        reason: at);
    if (currency) {
      expect(s.w.liveTips.argsOf('stripeLinksSync').single['paymentLinkId'],
          jar['paymentLinkId'],
          reason: at);
    }
    final page = now['relayJar'] as Map;
    expect(page['artistName'], 'New Name', reason: at);
    expect(page['currency'], currency ? 'usd' : 'eur', reason: at);
    final sent = s.pages.last.args['profile'] as Map;
    expect(sent['artistName'], 'New Name', reason: at);
    expect((sent['methods'] as Map)['stripeUrl'], jar['url'], reason: at);
    expect(s.pages.last.args['stripeLinkCurrency'], jar['currency'],
        reason: at);
  }

  for (final currency in [true, false]) {
    final what = currency ? 'a new currency' : 'a new name only';
    testWidgets('$what: another band opened at each wait is not touched',
        (tester) async {
      final stops = <String>[];
      for (var n = 1;; n++) {
        final s = await scene(tester);
        final reached = await save(tester, s,
            currency: currency,
            stopAt: n,
            meanwhile: () => s.phone.container
                .read(appStateProvider.notifier)
                .switchAccount(b));
        if (!reached) break;
        final at = 'at wait $n (${s.stoppedAt})';
        stops.add(s.stoppedAt!);
        await expectBandBUntouched(s, at);
        await expectBandASaved(s, at, currency: currency);
        final app = s.phone.app;
        expect(app.accountId, b, reason: at);
        expect(app.displayName, 'Band B', reason: at);
        expect(app.tipJar!.url, (s.bandB['tipJar'] as Map)['url'], reason: at);
        expect(app.relayJar!.jarId, 'jar_$b', reason: at);
        expect(app.accounts.firstWhere((x) => x.id == a).name, 'New Name',
            reason: at);
        // And A shows it when the artist comes back.
        await tester.runAsync(() => s.phone.container
            .read(appStateProvider.notifier)
            .switchAccount(a));
        expect(s.phone.app.displayName, 'New Name', reason: at);
        expect(s.phone.app.currency, currency ? 'usd' : 'eur', reason: at);
        s.phone.container.dispose();
      }
      expect(
          stops,
          currency
              ? [
                  'payment_links/old',
                  'products',
                  'prices',
                  'payment_links',
                  'stripeLinksSync',
                  'updateJarProfile',
                  'payment_links/old',
                ]
              : [
                  'payment_links/old',
                  'products/old',
                  'payment_links/old',
                  'updateJarProfile',
                ]);
    });

    testWidgets('$what: another account opened at each wait is not touched',
        (tester) async {
      var stops = 0;
      for (var n = 1;; n++) {
        final sessions = _twoAccounts();
        await tester.runAsync(sessions.restore);
        final s = await scene(tester, sessions: sessions);
        await tester.runAsync(() => addOtherAccount(s));
        final reached = await save(tester, s,
            currency: currency, stopAt: n, meanwhile: () => openOtherAccount(s));
        if (!reached) break;
        stops++;
        final at = 'at wait $n (${s.stoppedAt})';
        await expectOtherAccountUntouched(s, at);
        await expectBandBUntouched(s, at);
        await expectBandASaved(s, at, currency: currency);
        s.phone.container.dispose();
      }
      expect(stops, currency ? 7 : 4);
    });
  }

  final notSaved = find.textContaining('Not all changes to');

  for (final (what, gone) in [
    ('the band is deleted', false),
    ('the account leaves this device', true),
  ]) {
    testWidgets('$what at each wait: no link is left without a band',
        (tester) async {
      // Up to the wait before the new link is saved.
      for (var n = 1; n <= 5; n++) {
        final s = await scene(tester);
        final at = 'at wait $n';
        await save(tester, s, currency: true, stopAt: n, meanwhile: () async {
          if (gone) {
            await s.phone.container
                .read(accountsDirectoryProvider.notifier)
                .remove(StripeWorld.uid);
          } else {
            await s.w.bandDoc().delete();
          }
          await pumpEventQueue();
        });
        // Of the old link the deletion takes care, not the save.
        expect(payable(s, 'A'), [s.oldLink], reason: at);
        expect(payable(s, 'B'), hasLength(1), reason: at);
        expect(s.pages, isEmpty, reason: at);
        if (!gone) {
          expect((await s.w.bandDoc().get()).exists, isFalse, reason: at);
          expect(s.phone.app.accountId, b, reason: at);
          expect(s.phone.app.displayName, 'Band B', reason: at);
        }
        // Of a deleted band there is nothing to open and save again.
        expect(notSaved, gone ? findsOneWidget : findsNothing, reason: at);
        expect(find.byType(SnackBar), gone ? findsOneWidget : findsNothing,
            reason: at);
        s.phone.container.dispose();
      }
    });
  }

  testWidgets('a failure after the page was left is said, with the name',
      (tester) async {
    final s = await scene(tester);
    await save(tester, s, currency: true, stopAt: 2, meanwhile: () async {
      await s.phone.container.read(appStateProvider.notifier).switchAccount(b);
      s.w.stripe.offline = true;
    });
    expect(find.textContaining('Not all changes to Band A were saved'),
        findsOneWidget);
    expect(payable(s, 'A'), [s.oldLink]);
    await expectBandBUntouched(s, 'offline');
    expect(((await s.w.bandData())['tipJar'] as Map)['currency'], 'eur');
  });

  testWidgets('live.tips does not take the new link: the old one stays',
      (tester) async {
    final s = await scene(tester);
    await save(tester, s, currency: true, stopAt: 4, leave: false,
        meanwhile: () async => s.w.liveTips.unreachable = 'stripeLinksSync');
    expect(find.byType(AccountDetailsScreen), findsOneWidget);
    expect(find.text('No connection. Check the network and try again.'), findsOneWidget);
    expect(payable(s, 'A'), [s.oldLink]);
    expect(((await s.w.bandData())['tipJar'] as Map)['paymentLinkId'],
        s.oldLink);
  });

  testWidgets('a disconnect right after the save waits for it', (tester) async {
    final s = await scene(tester);
    late Future<Object?> disconnected;
    await save(tester, s, currency: true, stopAt: 3, meanwhile: () async {
      disconnected = s.phone.stripe.disconnect(a);
    });
    await tester.runAsync(() => disconnected);
    expect(payable(s, 'A'), isEmpty);
    expect((await s.w.bandData()).keys, isNot(contains('tipJar')));
  });

  testWidgets('a page that outlived its band saves nothing', (tester) async {
    for (final page in [
      const AccountDetailsScreen(),
      const RelayMethodScreen(method: TipMethod.revolut),
    ]) {
      final s = await scene(tester);
      await openPage(tester, s.phone, page);
      await tester.runAsync(() async {
        await s.w.bandDoc().delete();
        await pumpEventQueue();
      });
      expect(s.phone.app.accountId, b);
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
      await expectBandBUntouched(s, '$page');
      s.phone.container.dispose();
    }
  });

  group('other pages, another band opened at each wait:', () {
    /// Opens [page], does [act], and opens band B at the [n]th wait.
    Future<(_Scene, bool)> run(WidgetTester tester, int n, Widget page,
        Future<void> Function(_Scene s) act,
        {Future<void> Function(_Scene s)? before}) async {
      final s = await scene(tester);
      if (before != null) await tester.runAsync(() => before(s));
      s.pages.clear();
      s.w.liveTips.calls.clear();
      await openPage(tester, s.phone, page);
      final here = Completer<void>();
      final go = Completer<void>();
      var waits = 0;
      s.onWait = (what) async {
        if (++waits != n) return;
        s.stoppedAt = what;
        here.complete();
        await go.future;
      };
      await act(s);
      await turns(tester);
      if (!here.isCompleted) return (s, false);
      tester.state<NavigatorState>(find.byType(Navigator)).popUntil(
          (route) => route.isFirst);
      await turns(tester);
      await tester.runAsync(() => s.phone.container
          .read(appStateProvider.notifier)
          .switchAccount(b));
      go.complete();
      await turns(tester);
      await turns(tester);
      return (s, true);
    }

    testWidgets('a tip page method', (tester) async {
      final (s, reached) = await run(
          tester, 1, const RelayMethodScreen(method: TipMethod.revolut),
          (s) async {
        await tester.enterText(find.byType(TextField), 'newfoxes');
        await tester.tap(find.byType(LtPrimaryButton));
      });
      expect(reached, isTrue);
      await expectBandBUntouched(s, 'revolut');
      expect(((await s.w.bandData())['relayJar'] as Map)['revolutUsername'],
          'newfoxes');
      expect(s.phone.app.relayJar!.revolutUsername, 'rev_$b');
    });

    testWidgets('the first tip page method', (tester) async {
      final (s, reached) = await run(
          tester, 1, const RelayMethodScreen(method: TipMethod.revolut),
          before: (s) async {
            await s.repo.clearRelayJar(a);
            await s.repo.deleteRelaySecret(a);
            await pumpEventQueue();
          }, (s) async {
        await tester.enterText(find.byType(TextField), 'newfoxes');
        await tester.tap(find.byType(LtPrimaryButton));
      });
      expect(reached, isTrue);
      expect((await s.w.bandData(b))['relayJar'], s.bandB['relayJar']);
      expect(await s.phone.secure.readRelaySecret(b), 'secret_$b');
      expect(((await s.w.bandData())['relayJar'] as Map)['jarId'], 'jar_new');
      expect(await s.phone.secure.readRelaySecret(a), 'secret_new');
    });

    testWidgets('removing the last tip page method', (tester) async {
      final (s, reached) = await run(
          tester, 1, const RelayMethodScreen(method: TipMethod.revolut),
          (s) async {
        await tester.tap(find.byType(LtDangerButton));
        await turns(tester);
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
      });
      expect(reached, isTrue);
      await expectBandBUntouched(s, 'removed');
      expect(await s.phone.secure.readRelaySecret(b), 'secret_$b');
      expect((await s.w.bandData()).keys, isNot(contains('relayJar')));
    });

    testWidgets('a song with a price', (tester) async {
      const songs = SongRequestSettings(
          enabled: true,
          methods: [],
          songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);
      var n = 1;
      for (;; n++) {
        final (s, reached) = await run(tester, n, const SongRequestsScreen(),
            before: (s) => s.phone.container
                .read(appStateProvider.notifier)
                .saveSongRequests(s.repo, a, songs),
            (_) => tester.tap(find.byType(Checkbox).first));
        if (!reached) break;
        final at = 'at wait $n (${s.stoppedAt})';
        await expectBandBUntouched(s, at);
        expect(s.phone.app.band.songRequests.songs, isEmpty, reason: at);
        final song = SongRequestSettings.fromJson(
                ((await s.w.bandData())['bandSettings'] as Map)['songRequests']
                    as Map<String, dynamic>)
            .songs
            .single;
        expect(payable(s, 'A'), unorderedEquals(
            [s.oldLink, song.stripe!.paymentLinkId]), reason: at);
        expect(s.pages.last.name, 'setJarRequests', reason: at);
        s.phone.container.dispose();
      }
      expect(n, 8);
    });

    testWidgets('a new tip link that was never shown', (tester) async {
      var n = 1;
      for (;; n++) {
        final (s, reached) = await run(
            tester,
            n,
            const JarSetupScreen(recreate: true),
            (_) => tester.tap(find.byType(LtPrimaryButton)));
        if (!reached) break;
        final at = 'at wait $n (${s.stoppedAt})';
        await expectBandBUntouched(s, at);
        expect(payable(s, 'A'), [s.oldLink], reason: at);
        s.phone.container.dispose();
      }
      expect(n, 6);
    });

    testWidgets('a new tip link that is taken over', (tester) async {
      // The question whether the key fits, the report to the server, the tip
      // page, and switching the old link off.
      for (final (n, wait) in [
        (6, 'payment_links/old'),
        (7, 'stripeLinksSync'),
        (8, 'updateJarProfile'),
        (9, 'payment_links/old'),
      ]) {
        final (s, reached) = await run(
            tester, n, const JarSetupScreen(recreate: true), (_) async {
          await tester.tap(find.byType(LtPrimaryButton));
          await turns(tester);
          await tester.tap(find.byType(LtPrimaryButton).last);
        });
        expect(reached, isTrue);
        expect(s.stoppedAt, wait);
        await expectBandBUntouched(s, 'taken over, at wait $n');
        final link =
            ((await s.w.bandData())['tipJar'] as Map)['paymentLinkId'];
        expect(link, isNot(s.oldLink));
        expect(payable(s, 'A'), [link]);
        s.phone.container.dispose();
      }
    });
  });

  group('a new tip page, something else opened at each wait:', () {
    /// Does [act] on [page] and [meanwhile] at its [n]th wait, with the page
    /// left before that or still there.
    Future<bool> run(
      WidgetTester tester,
      _Scene s,
      int n,
      Widget page, {
      required Future<void> Function() act,
      required Future<void> Function() meanwhile,
      bool leave = true,
    }) async {
      final here = Completer<void>();
      final go = Completer<void>();
      var waits = 0;
      s.onWait = (what) async {
        if (++waits != n) return;
        s.stoppedAt = what;
        here.complete();
        await go.future;
      };
      await openPage(tester, s.phone, page);
      await act();
      await turns(tester);
      if (!here.isCompleted) return false;
      if (leave) {
        tester.state<NavigatorState>(find.byType(Navigator)).popUntil(
            (route) => route.isFirst);
        await turns(tester);
      }
      await tester.runAsync(meanwhile);
      await tester.pump();
      go.complete();
      await turns(tester);
      await turns(tester);
      s.onWait = null;
      return true;
    }

    /// A has the new page with its own names and its own tip link.
    Future<void> expectNewPageOfA(_Scene s, String at,
        {required String revolut}) async {
      final page = (await s.w.bandData())['relayJar'] as Map;
      expect(page['jarId'], 'jar_new', reason: at);
      expect(page['tipUrl'], 'https://tip.live.tips/t/new', reason: at);
      expect(page['revolutUsername'], revolut, reason: at);
      expect(await s.phone.secure.readRelaySecret(a), 'secret_new', reason: at);
      expect(await s.phone.secure.readRelaySecret(b), 'secret_$b', reason: at);
      final made = s.pages.singleWhere((call) => call.name == 'createJar');
      final methods = (made.args['profile'] as Map)['methods'] as Map;
      expect(methods['stripeUrl'],
          ((await s.w.bandData())['tipJar'] as Map)['url'],
          reason: at);
      expect('$methods', contains(revolut), reason: at);
      expect('$methods', isNot(contains('rev_$b')), reason: at);
    }

    Future<_Scene> twoAccounts(WidgetTester tester) async {
      final sessions = _twoAccounts();
      await tester.runAsync(sessions.restore);
      final s = await scene(tester, sessions: sessions);
      await tester.runAsync(() => addOtherAccount(s));
      return s;
    }

    Future<void> openB(_Scene s) =>
        s.phone.container.read(appStateProvider.notifier).switchAccount(b);

    final button = Consumer(
      builder: (context, ref, _) => TextButton(
        onPressed: () => confirmAndRegenerateRelayJar(context, ref),
        child: const Text('New tip page link'),
      ),
    );

    for (final account in [false, true]) {
      final what = account ? 'another account' : 'another band';

      testWidgets('"New tip page link", $what', (tester) async {
        final stops = <String>[];
        for (var n = 1;; n++) {
          final s = account ? await twoAccounts(tester) : await scene(tester);
          final reached = await run(tester, s, n, button, act: () async {
            await tester.tap(find.text('New tip page link'));
            await turns(tester);
            await tester.tap(find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(FilledButton)));
          }, meanwhile: () => account ? openOtherAccount(s) : openB(s));
          if (!reached) break;
          final at = 'at wait $n (${s.stoppedAt})';
          stops.add(s.stoppedAt!);
          await expectNewPageOfA(s, at, revolut: 'rev_$a');
          await expectBandBUntouched(s, at);
          expect(s.pages.last.name, 'deleteJar', reason: at);
          expect(s.pages.last.args['jarId'], 'jar_$a', reason: at);
          expect(s.pages, hasLength(2), reason: at);
          if (account) {
            await expectOtherAccountUntouched(s, at);
          } else {
            expect(s.phone.app.relayJar!.jarId, 'jar_$b', reason: at);
            expect(s.phone.app.relaySecret, 'secret_$b', reason: at);
          }
          s.phone.container.dispose();
        }
        expect(stops, ['createJar', 'deleteJar']);
      });

      for (final leave in [true, false]) {
        testWidgets(
            'the page made at the end of the setup, $what, '
            '${leave ? 'after it was left' : 'while it is open'}',
            (tester) async {
          final s = account ? await twoAccounts(tester) : await scene(tester);
          await tester.runAsync(() => _endOfSetup(s));
          final reached = await run(
              tester, s, 1, const OnboardingDoneScreen(),
              act: () async {},
              leave: leave,
              meanwhile: () => account ? openOtherAccount(s) : openB(s));
          expect(reached, isTrue);
          expect(s.stoppedAt, 'createJar');
          expect(s.pages, hasLength(1));
          await expectNewPageOfA(s, what, revolut: 'newfoxes');
          await expectBandBUntouched(s, what);
          if (account) {
            await expectOtherAccountUntouched(s, what);
          } else {
            expect(s.phone.app.relayJar!.jarId, 'jar_$b');
            expect(s.phone.app.relaySecret, 'secret_$b');
          }
          // Its link and its poster are not shown over what is open now.
          expect(find.byType(OnboardingDoneScreen), findsNothing);
          s.phone.container.dispose();
        });
      }

      testWidgets('a page that could not be made, $what: no retry makes it there',
          (tester) async {
        final s = account ? await twoAccounts(tester) : await scene(tester);
        await tester.runAsync(() => _endOfSetup(s));
        s.failing = 'createJar';
        await openPage(tester, s.phone, const OnboardingDoneScreen());
        await turns(tester);
        expect(find.text('Try again'), findsOneWidget);
        s.failing = null;
        await tester
            .runAsync(() => account ? openOtherAccount(s) : openB(s));
        await turns(tester);
        expect(find.byType(OnboardingDoneScreen), findsNothing);
        expect(s.phone.container.read(onboardingDraftProvider), isNull);
        await expectBandBUntouched(s, what);
        if (account) await expectOtherAccountUntouched(s, what);
        s.phone.container.dispose();
      });
    }

    testWidgets('the band is deleted: its new page goes, too', (tester) async {
      for (final setup in [false, true]) {
        final s = await scene(tester);
        if (setup) await tester.runAsync(() => _endOfSetup(s));
        final reached = await run(tester, s, 1,
            setup ? const OnboardingDoneScreen() : button,
            leave: !setup, act: () async {
          if (setup) return;
          await tester.tap(find.text('New tip page link'));
          await turns(tester);
          await tester.tap(find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(FilledButton)));
        }, meanwhile: () async {
          await s.w.bandDoc().delete();
          await pumpEventQueue();
        });
        expect(reached, isTrue);
        expect(s.stoppedAt, 'createJar');
        expect(s.pages.last.name, 'deleteJar');
        expect(s.pages.last.args['jarId'], 'jar_new');
        expect((await s.w.bandDoc().get()).exists, isFalse);
        expect(await s.phone.secure.readRelaySecret(a), isNot('secret_new'));
        expect(find.byType(OnboardingDoneScreen), findsNothing);
        await expectBandBUntouched(s, 'setup: $setup');
        s.phone.container.dispose();
      }
    });
  });

  group('a change of the tip page and a save of the details:', () {
    final button = Consumer(
      builder: (context, ref, _) => TextButton(
        onPressed: () => confirmAndRegenerateRelayJar(context, ref),
        child: const Text('New tip page link'),
      ),
    );

    Future<void> askForNewLink(WidgetTester tester) async {
      await tester.tap(find.text('New tip page link'));
      await turns(tester);
    }

    Future<void> confirm(WidgetTester tester) async {
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
      await turns(tester);
    }

    Future<void> newRevolut(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'newfoxes');
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
    }

    Future<void> withoutPage(_Scene s) async {
      await s.repo.clearRelayJar(a);
      await s.repo.deleteRelaySecret(a);
      s.live.remove('jar_$a');
      await pumpEventQueue();
      s.pages.clear();
    }

    final changes = <String,
        ({
      Widget page,
      Future<void> Function(_Scene s)? before,
      Future<void> Function(WidgetTester tester)? open,
      Future<void> Function(WidgetTester tester) act,
      String jarId,
      String revolut,
    })>{
      '"New tip page link"': (
        page: button,
        before: null,
        open: askForNewLink,
        act: confirm,
        jarId: 'jar_new',
        revolut: 'rev_$a',
      ),
      'another payment method': (
        page: const RelayMethodScreen(method: TipMethod.revolut),
        before: null,
        open: null,
        act: newRevolut,
        jarId: 'jar_$a',
        revolut: 'newfoxes',
      ),
      'the first payment method': (
        page: const RelayMethodScreen(method: TipMethod.revolut),
        before: withoutPage,
        open: null,
        act: newRevolut,
        jarId: 'jar_new',
        revolut: 'newfoxes',
      ),
    };

    /// The first of the two stops at its [n]th wait, and the other one starts.
    Completer<void> stopAt(_Scene s, int n, Completer<void> here) {
      final go = Completer<void>();
      var waits = 0;
      s.onWait = (what) async {
        if (++waits != n) return;
        s.stoppedAt = what;
        here.complete();
        await go.future;
      };
      return go;
    }

    /// Resolves to what went wrong. Not within [WidgetTester.runAsync]: the
    /// database would mix up the order of its writes and those after a tap.
    Future<Object?> startSaving(_Scene s) => s.phone.stripe
        .saveDetails(
            name: 'New Name', currency: 'usd', thankYouMessage: 'New thanks')
        .then<Object?>((_) => null, onError: (Object e) => e);

    /// Fans of A get to the one link that takes payments, on the one page that
    /// A has, in the band's new words and currency.
    Future<void> expectOnePage(_Scene s, String at,
        {required String jarId, required String revolut}) async {
      final now = await s.w.bandData();
      final link = now['tipJar'] as Map;
      expect(payable(s, 'A'), [link['paymentLinkId']], reason: at);
      expect(link['currency'], 'usd', reason: at);
      expect(s.live.keys, unorderedEquals([jarId, 'jar_$b']), reason: at);
      final fans = s.live[jarId]!;
      final methods = fans['methods'] as Map;
      expect(methods['stripeUrl'], link['url'], reason: at);
      expect(methods['revolutUsername'], revolut, reason: at);
      expect(fans['currency'], 'usd', reason: at);
      expect(fans['artistName'], 'New Name', reason: at);
      expect(fans['message'], 'New thanks', reason: at);
      final page = now['relayJar'] as Map;
      expect(page['jarId'], jarId, reason: at);
      expect(page['currency'], 'usd', reason: at);
      expect(page['artistName'], 'New Name', reason: at);
      expect(page['message'], 'New thanks', reason: at);
      expect(page['revolutUsername'], revolut, reason: at);
      expect(s.phone.app.relayJar!.toJson(), page, reason: at);
    }

    changes.forEach((what, change) {
      Future<_Scene> opened(WidgetTester tester) async {
        final s = await scene(tester);
        if (change.before case final before?) {
          await tester.runAsync(() => before(s));
        }
        await openPage(tester, s.phone, change.page);
        await change.open?.call(tester);
        return s;
      }

      testWidgets('$what at each wait of the save', (tester) async {
        final stops = <String>[];
        for (var n = 1;; n++) {
          final s = await opened(tester);
          final here = Completer<void>();
          final go = stopAt(s, n, here);
          final saving = startSaving(s);
          await turns(tester);
          if (!here.isCompleted) break;
          await change.act(tester);
          go.complete();
          await turns(tester);
          await turns(tester);
          final at = 'at wait $n (${s.stoppedAt})';
          stops.add(s.stoppedAt!);
          expect(await saving, isNull, reason: at);
          await expectOnePage(s, at,
              jarId: change.jarId, revolut: change.revolut);
          await expectBandBUntouched(s, at);
          s.phone.container.dispose();
        }
        expect(stops, hasLength(change.before == null ? 7 : 6));
      });

      testWidgets('the save at each wait of $what', (tester) async {
        final stops = <String>[];
        for (var n = 1;; n++) {
          final s = await opened(tester);
          final here = Completer<void>();
          final go = stopAt(s, n, here);
          await change.act(tester);
          if (!here.isCompleted) break;
          final saving = startSaving(s);
          await turns(tester);
          go.complete();
          await turns(tester);
          await turns(tester);
          final at = 'at wait $n (${s.stoppedAt})';
          stops.add(s.stoppedAt!);
          expect(await saving, isNull, reason: at);
          await expectOnePage(s, at,
              jarId: change.jarId, revolut: change.revolut);
          await expectBandBUntouched(s, at);
          s.phone.container.dispose();
        }
        expect(stops, isNotEmpty);
      });
    });

    testWidgets('a save that ends while "New tip page link" still asks',
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, button);
      await askForNewLink(tester);
      final saving = startSaving(s);
      await turns(tester);
      expect(await saving, isNull);
      await confirm(tester);
      await turns(tester);
      await expectOnePage(s, 'asked', jarId: 'jar_new', revolut: 'rev_$a');
    });

    testWidgets('the page made at the end of the setup', (tester) async {
      for (final saveFirst in [true, false]) {
        final s = await scene(tester);
        await tester.runAsync(() => _endOfSetup(s));
        s.live.remove('jar_$a');
        final here = Completer<void>();
        final go = stopAt(s, 1, here);
        late Future<Object?> saving;
        Future<void> save() {
          saving = startSaving(s);
          return turns(tester);
        }

        if (saveFirst) await save();
        await openPage(tester, s.phone, const OnboardingDoneScreen());
        expect(here.isCompleted, isTrue);
        if (!saveFirst) await save();
        go.complete();
        await turns(tester);
        await turns(tester);
        final at = 'the save first: $saveFirst';
        expect(await saving, isNull, reason: at);
        final link = (await s.w.bandData())['tipJar'] as Map;
        expect((s.live['jar_new']!['methods'] as Map)['stripeUrl'], link['url'],
            reason: at);
        expect(payable(s, 'A'), [link['paymentLinkId']], reason: at);
        s.phone.container.dispose();
      }
    });

    testWidgets('another payment method right after a new tip link was taken over',
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
      final here = Completer<void>();
      final go = Completer<void>();
      s.onWait = (what) async {
        if (what != 'updateJarProfile' || here.isCompleted) return;
        here.complete();
        await go.future;
      };
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      expect(here.isCompleted, isTrue);
      await openPage(tester, s.phone,
          const RelayMethodScreen(method: TipMethod.revolut));
      await newRevolut(tester);
      go.complete();
      await turns(tester);
      await turns(tester);
      final link = (await s.w.bandData())['tipJar'] as Map;
      expect(link['paymentLinkId'], isNot(s.oldLink));
      expect(s.live['jar_$a']!['methods'],
          {'stripeUrl': link['url'], 'revolutUsername': 'newfoxes'});
    });
  });

  testWidgets('a new tip link is on the tip page before the old one goes, '
      'whatever check is in line', (tester) async {
    final s = await scene(tester);
    // As in the app: it checks as soon as it hears of the new link.
    await openPage(tester, s.phone,
        const StripeKeyGuard(child: JarSetupScreen(recreate: true)));
    await tester.tap(find.byType(LtPrimaryButton));
    await turns(tester);
    final go = Completer<void>();
    var checking = false;
    s.onWait = (what) async {
      if (!what.startsWith('webhook_endpoints')) return;
      checking = true;
      await go.future;
    };
    await tester.tap(find.byType(LtPrimaryButton).last);
    await turns(tester);
    expect(checking, isTrue);
    final link = s.phone.app.tipJar!;
    expect(payable(s, 'A'), [s.oldLink, link.paymentLinkId]);
    expect((s.live['jar_$a']!['methods'] as Map)['stripeUrl'], link.url);
    go.complete();
    await turns(tester);
    expect(payable(s, 'A'), [link.paymentLinkId]);
    s.phone.container.dispose();
  });

  testWidgets('"New tip page link" on Home shows that it waits, and is made '
      'once', (tester) async {
    final s = await scene(tester);
    await openPage(tester, s.phone, const Scaffold(body: HomeScreen()));
    final here = Completer<void>();
    final go = Completer<void>();
    s.onWait = (_) async {
      if (here.isCompleted) return;
      here.complete();
      await go.future;
    };
    final saving = s.phone.stripe.saveDetails(
        name: 'New Name', currency: 'usd', thankYouMessage: 'Thanks');
    await turns(tester);
    expect(here.isCompleted, isTrue);
    final button = find.widgetWithText(TextButton, 'New tip page link');
    final spinner = find.descendant(
        of: button, matching: find.byType(CircularProgressIndicator));
    expect(spinner, findsNothing);
    await tester.tap(button);
    await turns(tester);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await turns(tester);
    expect(spinner, findsOneWidget);
    await tester.tap(button);
    await turns(tester);
    expect(find.byType(AlertDialog), findsNothing);
    go.complete();
    await turns(tester);
    await turns(tester);
    await saving;
    expect(spinner, findsNothing);
    expect(s.pages.where((call) => call.name == 'createJar'), hasLength(1));
    expect(s.live.keys, unorderedEquals(['jar_new', 'jar_$b']));
    await tester.pumpWidget(const SizedBox());
    s.phone.container.dispose();
  });

  testWidgets('a payment method and the end of the setup take the currency of '
      'the card link', (tester) async {
    for (final setup in [false, true]) {
      final s = await scene(tester);
      await tester.runAsync(() async {
        if (setup) await _endOfSetup(s);
        // A save replaced the link and did not reach the page.
        await s.phone.container.read(appStateProvider.notifier).setTipJar(
            s.repo, a, s.phone.app.tipJar!.copyWith(currency: 'usd'));
        await pumpEventQueue();
      });
      await openPage(
          tester,
          s.phone,
          setup
              ? const OnboardingDoneScreen()
              : const RelayMethodScreen(method: TipMethod.revolut));
      if (!setup) {
        await tester.enterText(find.byType(TextField), 'newfoxes');
        await tester.tap(find.byType(LtPrimaryButton));
        await turns(tester);
      }
      final page = s.live[setup ? 'jar_new' : 'jar_$a']!;
      expect(page['currency'], 'usd', reason: 'setup: $setup');
      expect(s.phone.app.relayJar!.currency, 'usd', reason: 'setup: $setup');
      s.phone.container.dispose();
    }
  });

  group('a key that moves between two devices', () {
    final keyNew = fakeKey('cccc');
    const transfer = 'transfer-0123456789abcdef';

    for (final currency in [true, false]) {
      final what = currency ? 'a new currency' : 'a new name only';
      testWidgets('waits for a save, at each of its waits ($what)',
          (tester) async {
        for (final switched in [false, true]) {
          for (var n = 1;; n++) {
            final s = await scene(tester);
            s.w.stripe.allow(keyNew, account: 'A');
            var arrived = false;
            late Future<void> receiving;
            final reached = await save(tester, s,
                currency: currency, stopAt: n, meanwhile: () async {
              receiving = s.phone.stripe
                  .receive(a, keyNew, transfer: transfer)
                  .then((_) => arrived = true);
              if (switched) {
                await s.phone.container
                    .read(appStateProvider.notifier)
                    .switchAccount(b);
              }
              await pumpEventQueue();
              expect(arrived, isFalse);
              expect(await s.phone.secure.readDeviceKey(a), keyA);
              // And the key can be handed on all the while.
              expect(await s.phone.stripe.workingKey(a), keyA);
            });
            if (!reached) break;
            await tester.runAsync(() async {
              await receiving;
              await pumpEventQueue();
            });
            final at = 'at wait $n (${s.stoppedAt}), switched: $switched';
            expect(await s.phone.secure.readDeviceKey(a), keyNew, reason: at);
            expect(await s.phone.stripe.workingKey(a), keyNew, reason: at);
            await expectBandASaved(s, at, currency: currency);
            await expectBandBUntouched(s, at);
            expect(s.phone.app.accountId, switched ? b : a, reason: at);
            expect(s.phone.app.apiKey, switched ? keyB : keyNew, reason: at);
            final entry = (await s.w.db
                    .doc('users/${StripeWorld.uid}/devices/phone')
                    .get())
                .data()!;
            expect(entry['stripeKeyTransfer'], transfer, reason: at);
            expect(entry['stripeKeyHints'], {a: 'cccc', b: 'bbbb'}, reason: at);
            s.phone.container.dispose();
          }
        }
      });
    }

    testWidgets('is saved nowhere when another account is open by its turn',
        (tester) async {
      final sessions = _twoAccounts();
      await tester.runAsync(sessions.restore);
      final s = await scene(tester, sessions: sessions);
      s.w.stripe.allow(keyNew, account: 'A');
      await tester.runAsync(() => addOtherAccount(s));
      late Future<void> receiving;
      await save(tester, s, currency: true, stopAt: 3, meanwhile: () async {
        receiving = expectLater(
            s.phone.stripe.receive(a, keyNew, transfer: transfer),
            throwsA(anything));
        await openOtherAccount(s);
      });
      await tester.runAsync(() => receiving);
      expect(s.phone.secure.values.values, isNot(contains(keyNew)));
      expect(await s.phone.secure.readDeviceKey(a), keyA);
      await expectOtherAccountUntouched(s, 'received');
      await expectBandASaved(s, 'received', currency: true);
    });

    for (final (what, pasted) in [
      ('from another device', false),
      ('pasted', true),
    ]) {
      testWidgets('a save that waited for a new key uses it ($what)',
          (tester) async {
        for (final currency in [true, false]) {
          final s = await scene(tester);
          s.w.stripe.allow(keyNew, account: 'A');
          await tester.runAsync(() async {
            final here = Completer<void>();
            final go = Completer<void>();
            s.onWait = (_) async {
              if (here.isCompleted) return;
              here.complete();
              await go.future;
            };
            final arriving = pasted
                ? s.phone.stripe.connect(keyNew, draft: StripeDevice.draft)
                : s.phone.stripe.receive(a, keyNew, transfer: transfer);
            await here.future;
            final saving = s.phone.stripe.saveDetails(
                name: 'New Name',
                currency: currency ? 'usd' : 'eur',
                thankYouMessage: 'Thanks');
            s.w.stripe.keys.remove(keyA); // The artist deleted the old one.
            s.w.stripe.requests.clear();
            go.complete();
            await arriving;
            await saving;
            await pumpEventQueue();
          });
          final at = '$what, currency: $currency';
          expect(await s.phone.secure.readDeviceKey(a), keyNew, reason: at);
          await expectBandASaved(s, at, currency: currency);
          await expectBandBUntouched(s, at);
          expect([for (final r in s.w.stripe.requests) r.key],
              isNot(contains(keyA)),
              reason: at);
          s.phone.container.dispose();
        }
      });
    }
  });

  group('the database', () {
    /// Bands A and B of one account whose database can fall silent or refuse.
    /// A is open.
    Future<({StripeWorld w, StripeDevice d, _Database db})> two(
        {AccountSessions? sessions, List<Override> also = const []}) async {
      final w = StripeWorld()
        ..stripe.allow(keyA, account: 'A')
        ..stripe.allow(keyB, account: 'B');
      await w.addBand(name: 'Band A');
      await w.addBand(id: b, name: 'Band B');
      final db = _Database()..firestore = w.db;
      final d = await w.device(
          sessions: sessions, registry: _Registry(db, w.db), also: [
        relayLinkNoticeProvider.overrideWith(_NoNotice.new),
        accountDataRepositoryProvider.overrideWith((ref) {
          final uid = ref.watch(
              accountsDirectoryProvider.select((d) => d.activeAccountId));
          final repo = _Repository(db,
              uid: uid,
              db: w.db,
              local: ref.watch(localStoreProvider),
              resolveSecure: () => ref.read(secureStoreProvider),
              invoke: (name, args) =>
                  ref.read(accountCallablesProvider)(uid)(name, args),
              onChanged: () => ref.read(repoRevisionProvider.notifier).bump());
          ref.onDispose(repo.dispose);
          return repo;
        }),
        ...also,
      ]);
      final app = d.container.read(appStateProvider.notifier);
      for (final (id, key) in [(b, keyB), (a, keyA)]) {
        await app.switchAccount(id);
        await d.stripe.connect(key, draft: (
          currency: 'eur',
          displayName: id == a ? 'Band A' : 'Band B',
          thankYouMessage: 'Thanks',
        ));
        await pumpEventQueue();
      }
      return (w: w, d: d, db: db);
    }

    Future<DetailsSave> save(StripeDevice d, String name,
            {String currency = 'eur'}) =>
        d.stripe
            .saveDetails(
                name: name, currency: currency, thankYouMessage: 'Thanks')
            .timeout(const Duration(seconds: 2));

    List<String> active(StripeWorld w, String account) => [
          for (final link in w.stripe.links.entries)
            if (link.value['account'] == account && link.value['active'] == true)
              link.key,
        ];

    test('never answers: nothing behind the save waits for it', () async {
      final sessions = _twoAccounts();
      await sessions.restore();
      final (:w, :d, :db) = await two(sessions: sessions);
      final app = d.container.read(appStateProvider.notifier);
      final old = d.app.tipJar!.paymentLinkId;
      db.silent = true;

      // A new name only, and a new currency.
      await save(d, 'New Name');
      expect(d.app.displayName, 'New Name');
      expect(db.sent, contains('$a=New Name'));
      await save(d, 'New Name', currency: 'usd');
      final link = d.app.tipJar!.paymentLinkId;
      expect(link, isNot(old));
      await pumpEventQueue();
      // Nobody has confirmed the new one.
      expect(active(w, 'A'), [old, link]);

      await app.switchAccount(b);
      await save(d, 'Other Name');
      expect(db.sent, contains('$b=Other Name'));
      await d.stripe.removeKey().timeout(const Duration(seconds: 2));
      expect(await d.secure.readDeviceKey(b), isNull);

      // Another account, while the first one still has something to wait for.
      await w.db
          .doc('users/$uidB/bands/acc_b')
          .set({'name': 'Second Act', 'createdAtMs': 1});
      final directory = d.container.read(accountsDirectoryProvider.notifier);
      await directory.upsert(
          const AppAccount(id: uidB, name: 'B', kind: AccountKind.google));
      await directory.setActive(uidB);
      await directory.remove(StripeWorld.uid);
      await pumpEventQueue();
      db.silent = false;
      expect(d.app.accountId, 'acc_b');
      final answer = await save(d, 'Third Name');
      await answer.confirmed;
      final other = (await w.db.doc('users/$uidB/bands/acc_b').get()).data()!;
      expect(other['name'], 'Third Name');
      expect(await d.stripe.check().timeout(const Duration(seconds: 2)), isTrue);
    });

    test('a call of the account that was left holds up no other one', () async {
      final sessions = _twoAccounts();
      await sessions.restore();
      final (:w, :d, db: _) = await two(sessions: sessions);
      final go = Completer<void>();
      w.stripe.onRequest = (_) => go.future;
      final first = d.stripe.saveDetails(
          name: 'New Name', currency: 'eur', thankYouMessage: 'Thanks');
      await pumpEventQueue();
      await w.db
          .doc('users/$uidB/bands/acc_b')
          .set({'name': 'Second Act', 'createdAtMs': 1});
      final directory = d.container.read(accountsDirectoryProvider.notifier);
      await directory.upsert(
          const AppAccount(id: uidB, name: 'B', kind: AccountKind.google));
      await directory.setActive(uidB);
      await pumpEventQueue();
      await save(d, 'Third Name');
      go.complete();
      await first;
      expect((await w.bandData())['name'], 'New Name');
    });

    test('confirms late: only then the old links go, whatever came since',
        () async {
      final (:w, :d, :db) = await two();
      db.silent = true;
      await save(d, 'One', currency: 'usd');
      final one = d.app.tipJar!.paymentLinkId;
      await save(d, 'Two', currency: 'gbp');
      final two_ = d.app.tipJar!.paymentLinkId;
      await pumpEventQueue();
      expect(active(w, 'A'), hasLength(3));
      db.answer();
      await pumpEventQueue();
      expect(active(w, 'A'), [two_]);
      expect(two_, isNot(one));
      final jar = (await w.bandData())['tipJar'] as Map;
      expect(jar['paymentLinkId'], two_);
      expect(jar['currency'], 'gbp');
      expect((await w.bandData())['name'], 'Two');
    });

    test('confirms after the band got its old link back: that one stays',
        () async {
      final (:w, :d, :db) = await two();
      final before = d.app.tipJar!;
      db.silent = true;
      await save(d, 'One', currency: 'usd');
      await d.container
          .read(accountDataRepositoryProvider)
          .saveTipJar(a, before)
          .timeout(Duration.zero, onTimeout: () {});
      db.answer();
      await pumpEventQueue();
      expect(active(w, 'A'), contains(before.paymentLinkId));
    });

    test('refuses the songs of an account that is deleted meanwhile: their '
        'links go', () async {
      final signOut = Completer<bool>();
      final (:w, :d, :db) = await two(also: [
        leaveAccountProvider.overrideWithValue((_) => signOut.future),
      ]);
      final tipLink = d.app.tipJar!.paymentLinkId;
      final data = d.container.read(accountDataRepositoryProvider);
      const next = SongRequestSettings(
          enabled: true,
          methods: ['stripe'],
          songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);
      db.silentSettings = true;
      final saving = d.saveSongs(next, data: data, bandId: a);
      unawaited(expectLater(saving, throwsStateError));
      await pumpEventQueue();
      expect(active(w, 'A'), hasLength(2));
      unawaited(d.stripe.leaveAccount(StripeWorld.uid));
      await pumpEventQueue();
      db.refuse();
      await pumpEventQueue();
      expect(active(w, 'A'), [tipLink]);
      signOut.complete(false);
    });

    for (final (what, deleted) in [
      ('this device is signed out from another one', false),
      ('the account is deleted', true),
    ]) {
      final then = deleted ? 'no new link stays on' : 'the band can use its link';

      testWidgets('confirms the link of "Done" while $what: $then',
          (tester) async {
        final signOut = Completer<bool>();
        final (:w, :d, :db) = (await tester.runAsync(() => two(also: [
              leaveAccountProvider.overrideWithValue((_) => signOut.future),
            ])))!;
        final old = d.app.tipJar!.paymentLinkId;
        await openPage(tester, d, const JarSetupScreen(recreate: true));
        await tester.tap(find.byType(LtPrimaryButton));
        await turns(tester);
        db.silent = true;
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        unawaited(d.stripe.leaveAccount(StripeWorld.uid, deleted: deleted));
        await turns(tester);
        db.answer();
        await turns(tester);
        final link = ((await w.bandData())['tipJar'] as Map)['paymentLinkId'];
        expect(link, isNot(old));
        expect(active(w, 'A'), deleted ? isNot(contains(link)) : [link]);
        signOut.complete(false);
        await turns(tester);
      });

      test('a song price is changed while $what: $then', () async {
        final signOut = Completer<bool>();
        final (:w, :d, db: _) = await two(also: [
          leaveAccountProvider.overrideWithValue((_) => signOut.future),
        ]);
        final tipLink = d.app.tipJar!.paymentLinkId;
        final data = d.container.read(accountDataRepositoryProvider);
        SongRequestSettings songs() => data.readBandSettings(a).songRequests;
        Future<void> save(SongRequestSettings next) =>
            d.saveSongs(next, data: data, bandId: a);
        await save(const SongRequestSettings(enabled: true, methods: [
          'stripe'
        ], songs: [
          SongEntry(id: 'sng_a', title: 'Blackbird', priceMinor: 500)
        ]));
        final here = Completer<void>(), go = Completer<void>();
        w.stripe.onRequest = (path) async {
          if (path != 'payment_links' || here.isCompleted) return;
          here.complete();
          await go.future;
        };
        final saving = save(songs()
            .copyWith(songs: [songs().songs.single.copyWith(priceMinor: 900)]));
        await here.future;
        unawaited(d.stripe.leaveAccount(StripeWorld.uid, deleted: deleted));
        await pumpEventQueue();
        go.complete();
        await saving;
        await pumpEventQueue();
        final song = songs().songs.single.stripe!;
        expect(song.priceMinor, deleted ? 500 : 900);
        // Of the old link the deletion takes care, not the save.
        expect(active(w, 'A'), unorderedEquals([tipLink, song.paymentLinkId]));
        signOut.complete(false);
      });
    }

    testWidgets('confirms the link of "Done" after a sign-out is over: the band '
        'can use its link, whichever it is', (tester) async {
      final (:w, :d, :db) =
          (await tester.runAsync(() => two(also: [_leavesAtOnce])))!;
      final old = d.app.tipJar!.paymentLinkId;
      await openPage(tester, d, const JarSetupScreen(recreate: true));
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
      db.silent = true;
      await tester.tap(find.byType(LtPrimaryButton).last);
      await turns(tester);
      unawaited(d.stripe.leaveAccount(StripeWorld.uid, deleted: false));
      await turns(tester);
      db.answer();
      await turns(tester);
      final link = ((await w.bandData())['tipJar'] as Map)['paymentLinkId'];
      expect(link, isNot(old));
      expect(active(w, 'A'), [old, link]);
    });

    test('confirms a song price after a sign-out is over: both links stay on',
        () async {
      final (:w, :d, :db) = await two(also: [_leavesAtOnce]);
      final data = d.container.read(accountDataRepositoryProvider);
      const songs = SongRequestSettings(enabled: true, methods: [
        'stripe'
      ], songs: [
        SongEntry(id: 'sng_a', title: 'Blackbird', priceMinor: 500)
      ]);
      await d.saveSongs(songs, data: data, bandId: a);
      await pumpEventQueue();
      final before = active(w, 'A');
      final now = data.readBandSettings(a).songRequests;
      db.silentSettings = true;
      final saving = d.saveSongs(
          now.copyWith(songs: [now.songs.single.copyWith(priceMinor: 900)]),
          data: data,
          bandId: a);
      await pumpEventQueue();
      unawaited(d.stripe.leaveAccount(StripeWorld.uid, deleted: false));
      await pumpEventQueue();
      db.answer();
      await saving;
      await pumpEventQueue();
      expect(active(w, 'A'), hasLength(3));
      expect(active(w, 'A'), containsAll(before));
    });

    test('has not confirmed a new tip link yet: a check switches nothing off',
        () async {
      final (:w, :d, :db) = await two();
      final old = d.app.tipJar!.paymentLinkId;
      db.silent = true;
      await save(d, 'One', currency: 'usd');
      await d.stripe.check();
      await pumpEventQueue();
      expect(active(w, 'A'), [old, d.app.tipJar!.paymentLinkId]);
      db.answer();
      await pumpEventQueue();
      expect(active(w, 'A'), [d.app.tipJar!.paymentLinkId]);
    });

    for (final deleted in [false, true]) {
      testWidgets(
          'refuses the link of "Done", and '
          '${deleted ? 'the account is deleted: the link goes' : 'the device is signed out: the fan page has a link that works'}',
          (tester) async {
        final here = Completer<void>(), go = Completer<void>();
        String? onPage;
        final (:w, :d, :db) = (await tester.runAsync(() async {
          final t = await two(also: [
            _leavesAtOnce,
            relayClientProvider.overrideWithValue(RelayClient(
                auth: FakeRelayAuth(),
                invoke: (name, args) async {
                  final profile = args['profile'] as Map;
                  onPage = (profile['methods'] as Map)['stripeUrl'] as String?;
                  if (!here.isCompleted) here.complete();
                  await go.future;
                  return const {};
                })),
          ]);
          final repo = t.d.container.read(accountDataRepositoryProvider);
          await repo.writeRelaySecret(a, 'secret_a');
          await repo.saveRelayJar(
              a,
              const RelayJar(
                  jarId: 'jar_a',
                  tipUrl: 'https://tip.live.tips/t/a',
                  artistName: 'Band A',
                  currency: 'eur',
                  revolutUsername: 'rev_a',
                  createdAtMs: 1));
          await pumpEventQueue();
          return t;
        }))!;
        final old = d.app.tipJar!;
        await openPage(tester, d, const JarSetupScreen(recreate: true));
        await tester.tap(find.byType(LtPrimaryButton));
        await turns(tester);
        db.silent = true;
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(here.isCompleted, isTrue);
        await tester.runAsync(
            () => w.bandDoc().update({'tipJar': old.toJson()}));
        db
          ..silent = false
          ..refuse();
        await turns(tester);
        unawaited(d.stripe.leaveAccount(StripeWorld.uid, deleted: deleted));
        await turns(tester);
        go.complete();
        await turns(tester);
        final link = onPage!.split('/').last;
        expect(link, isNot(old.paymentLinkId));
        expect(
            active(w, 'A'),
            unorderedEquals([old.paymentLinkId, if (!deleted) link]));
      });
    }

    test('takes the link and refuses the name: the band keeps the new link',
        () async {
      final (:w, :d, :db) = await two();
      db.refusesNames = true;
      final answer = await save(d, 'New Name', currency: 'usd');
      await expectLater(answer.confirmed, throwsStateError);
      await pumpEventQueue();
      final link = ((await w.bandData())['tipJar'] as Map)['paymentLinkId'];
      expect(active(w, 'A'), [link]);
      expect(d.app.tipJar!.paymentLinkId, link);
    });

    testWidgets('refuses the name after the page has closed: that is said',
        (tester) async {
      late ({StripeWorld w, StripeDevice d, _Database db}) s;
      await tester.runAsync(() async => s = await two());
      await openPage(tester, s.d, const AccountDetailsScreen());
      s.db.refusesNames = true;
      await tester.enterText(find.byType(TextField).first, 'New Name');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(find.byType(AccountDetailsScreen), findsNothing);
      expect(find.textContaining('Not all changes to Band A were saved'),
          findsOneWidget);
    });

    testWidgets('is silent: "Save changes" ends all the same', (tester) async {
      late ({StripeWorld w, StripeDevice d, _Database db}) s;
      await tester.runAsync(() async => s = await two());
      await openPage(tester, s.d, const AccountDetailsScreen());
      s.db.silent = true;
      await tester.enterText(find.byType(TextField).first, 'New Name');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(find.byType(AccountDetailsScreen), findsNothing);
      expect(find.textContaining('Not all changes'), findsNothing);
      expect(s.d.app.displayName, 'New Name');
      expect(s.db.sent, contains('$a=New Name'));
    });

    group('"New tip page link",', () {
      const created = 'New tip page link created';
      const sorry =
          'live.tips could not do this right now. Try again in a moment.';

      /// Band A with a tip page, and the dialog answered with yes.
      Future<({StripeDevice d, _Database db, _Scene fans})> renew(
          WidgetTester tester,
          void Function(_Database db, _Scene fans) before) async {
        late _Scene fans;
        late ({StripeWorld w, StripeDevice d, _Database db}) s;
        await tester.runAsync(() async {
          s = await two(also: [
            relayClientProvider.overrideWithValue(RelayClient(
                auth: FakeRelayAuth(),
                invoke: (name, args) => fans.page(name, args))),
          ]);
          fans = _Scene(s.w);
          await s.d.container.read(appStateProvider.notifier).setRelayJar(
              s.d.container.read(accountDataRepositoryProvider),
              a,
              const RelayJar(
                  jarId: 'jar_$a',
                  tipUrl: 'https://tip.live.tips/t/$a',
                  artistName: 'Band A',
                  currency: 'eur',
                  revolutUsername: 'rev_a',
                  createdAtMs: 1),
              'secret_$a');
          await pumpEventQueue();
        });
        await openPage(
            tester,
            s.d,
            Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () => confirmAndRegenerateRelayJar(context, ref),
                  child: const Text('New tip page link'),
                ),
              ),
            ));
        before(s.db, fans);
        await tester.tap(find.text('New tip page link'));
        await turns(tester);
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
        await turns(tester);
        return (d: s.d, db: s.db, fans: fans);
      }

      Future<void> expectPage(
          ({StripeDevice d, _Database db, _Scene fans}) s, String jarId) async {
        final secret = jarId == 'jar_new' ? 'secret_new' : 'secret_$a';
        final repo = s.d.container.read(accountDataRepositoryProvider);
        expect(s.d.app.relayJar!.jarId, jarId);
        expect(s.d.app.relaySecret, secret);
        expect(repo.readRelayJar(a)!.jarId, jarId);
        expect(await s.d.secure.readRelaySecret(a), secret);
      }

      for (final what in ['secret', 'page']) {
        testWidgets('the account refuses the $what at once: the old one stays',
            (tester) async {
          final s = await renew(tester, (db, _) => db.refusesPage = what);
          await turns(tester);
          expect(find.text(sorry), findsOneWidget);
          expect(find.text(created), findsNothing);
          expect(s.fans.live.keys, isNot(contains('jar_new')));
          expect(s.fans.live.keys, contains('jar_$a'));
          await expectPage(s, 'jar_$a');
        });

        testWidgets('the account refuses the $what late: the old one is back',
            (tester) async {
          final s = await renew(tester, (db, _) => db
            ..refusesPage = what
            ..silent = true);
          for (var i = 0; i < 8; i++) {
            await turns(tester);
          }
          // Nobody has confirmed the new one.
          expect(s.fans.live.keys, containsAll(['jar_$a', 'jar_new']));
          await expectPage(s, 'jar_new');
          s.db.answer();
          await turns(tester);
          expect(find.text(sorry), findsOneWidget);
          expect(s.fans.live.keys, isNot(contains('jar_new')));
          await expectPage(s, 'jar_$a');
          // With the card link of now.
          expect((s.fans.live['jar_$a']!['methods'] as Map)['stripeUrl'],
              s.d.app.tipJar!.url);
        });
      }

      testWidgets('the account confirms late: only then the old one goes',
          (tester) async {
        final s = await renew(tester, (db, _) => db.silent = true);
        for (var i = 0; i < 8; i++) {
          await turns(tester);
        }
        expect(s.fans.live.keys, containsAll(['jar_$a', 'jar_new']));
        s.db.answer();
        await turns(tester);
        expect(s.fans.live.keys, isNot(contains('jar_$a')));
        await expectPage(s, 'jar_new');
        expect(find.text(sorry), findsNothing);
      });

      testWidgets('no network: the old one stays, and the next try works',
          (tester) async {
        final s = await renew(tester, (_, fans) => fans.offline = true);
        expect(find.text('No connection. Check the network and try again.'),
            findsOneWidget);
        expect(s.fans.live.keys, contains('jar_$a'));
        await expectPage(s, 'jar_$a');
        s.fans.offline = false;
        await tester.tap(find.text('New tip page link'));
        await turns(tester);
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
        await turns(tester);
        expect(find.text(created), findsOneWidget);
        await expectPage(s, 'jar_new');
        expect(s.fans.live.keys, isNot(contains('jar_$a')));
      });
    });

    test('is silent: a new tip page and its end hold up no save',
        () => hurried(() async {
      final (:w, :d, :db) = await two();
      final repo = d.container.read(accountDataRepositoryProvider);
      final app = d.container.read(appStateProvider.notifier);
      const page = RelayJar(
          jarId: 'jar_new',
          tipUrl: 'https://tip.live.tips/t/new',
          artistName: 'Band A',
          currency: 'eur',
          createdAtMs: 1);
      db.silent = true;
      for (final change in [
        () => app.setRelayJar(repo, a, page, 'secret_new'),
        () => app.clearRelayJar(repo, a),
      ]) {
        final changing = d.stripe.changeTipPage(repo, a, (_, _, _) => change());
        final seen =
            d.stripe.changeTipPage(repo, a, (page, _, _) async => page?.jarId);
        await changing.timeout(const Duration(seconds: 2));
        expect(await seen, d.app.relayJar?.jarId);
      }
      expect(d.app.relayJar, isNull);
      expect(active(w, 'A'), hasLength(1));
    }));

    test('is silent: a disconnect and the calls after it come to an end',
        () async {
      final (:w, :d, :db) = await two();
      db.silent = true;
      await d.stripe.disconnect(a).timeout(const Duration(seconds: 20));
      expect(d.app.tipJar, isNull);
      expect(active(w, 'A'), isEmpty);
    });
  });

  group('the band went to another Stripe account during a key check:', () {
    /// A tablet with the key of account A, while the phone took the band to
    /// account B. The tablet's check of its key waits until [_Moved.go].
    Future<_Moved> moved({SongRequestSettings? songs}) async {
      final w = StripeWorld()
        ..stripe.allow(keyA, account: 'A')
        ..stripe.allow(keyB, account: 'B');
      await w.addBand(name: 'Band A');
      final tablet = await w.device(id: 'tablet');
      await tablet.stripe.connect(keyA, draft: StripeDevice.draft);
      if (songs != null) {
        await tablet.container.read(appStateProvider.notifier).saveSongRequests(
            tablet.container.read(accountDataRepositoryProvider), a, songs);
      }
      final phone = await w.device(id: 'phone');
      await phone.stripe
          .connect(keyB, draft: StripeDevice.draft, changeAccount: true);
      await pumpEventQueue();
      final link = tablet.app.tipJar!.paymentLinkId;
      expect(w.stripe.links[link]!['account'], 'B');
      final seen = Completer<void>();
      final go = Completer<void>();
      w.stripe.onRequest = (path) async {
        if (path != 'payment_links/$link' || seen.isCompleted) return;
        seen.complete();
        await go.future;
      };
      final check = tablet.stripe.check();
      await seen.future;
      w.stripe.requests.clear();
      return (w: w, tablet: tablet, link: link, go: go, check: check);
    }

    for (final currency in ['usd', 'eur']) {
      test('a save makes no link in the old one ($currency)', () async {
        final m = await moved();
        final saving = expectLater(
            m.tablet.stripe.saveDetails(
                name: 'New Name', currency: currency, thankYouMessage: 'T'),
            throwsA(isA<DetailsNotSaved>()));
        await pumpEventQueue();
        m.go.complete();
        await m.check;
        await saving;
        final now = await m.w.bandData();
        expect((now['tipJar'] as Map)['paymentLinkId'], m.link);
        expect(now['name'], isNot('New Name'));
        expect(m.w.stripe.links[m.link]!['active'], isTrue);
        expect([for (final r in m.w.stripe.writes) if (r.key == keyA) r.path],
            isEmpty);
      });
    }

    test('song links are not made in the old one', () async {
      const songs = SongRequestSettings(
          enabled: true,
          methods: ['stripe'],
          songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);
      final m = await moved();
      final requests =
          m.tablet.container.read(stripeRequestsFactoryProvider)();
      expect(requests, isNotNull);
      final syncing =
          m.tablet.saveSongs(songs, bandId: a, requests: requests);
      await pumpEventQueue();
      m.go.complete();
      expect(await syncing, isNull);
      expect([for (final r in m.w.stripe.writes) if (r.key == keyA) r.path],
          isEmpty);
    });
  });

  group('a key check that failed says nothing about the key:', () {
    const songs = SongRequestSettings(
        enabled: true,
        methods: ['stripe'],
        songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);

    /// A tablet with the key of account A. With [moved] the phone has taken the
    /// band to account B. The tablet could not check its key.
    Future<({StripeWorld w, StripeDevice tablet, String link})> unchecked(
        {required bool moved}) async {
      final w = StripeWorld()
        ..stripe.allow(keyA, account: 'A')
        ..stripe.allow(keyB, account: 'B');
      await w.addBand(name: 'Band A');
      final tablet = await w.device(id: 'tablet');
      await tablet.stripe.connect(keyA, draft: StripeDevice.draft);
      if (moved) {
        final phone = await w.device(id: 'phone');
        await phone.stripe
            .connect(keyB, draft: StripeDevice.draft, changeAccount: true);
      }
      await pumpEventQueue();
      final link = tablet.app.tipJar!.paymentLinkId;
      w.stripe.offline = true;
      expect(await tablet.stripe.check(), isFalse);
      w.stripe
        ..offline = false
        ..requests.clear();
      return (w: w, tablet: tablet, link: link);
    }

    Future<DetailsSave> save(StripeDevice d, String currency) =>
        d.stripe.saveDetails(
            name: 'New Name', currency: currency, thankYouMessage: 'T');

    Future<SongLinkSyncOutcome?> sync(StripeDevice d,
            {SongRequestSettings next = songs}) =>
        d.saveSongs(next, bandId: a).whenComplete(pumpEventQueue);

    for (final currency in ['usd', 'eur']) {
      test('a save does not take the band back to its old Stripe account '
          '($currency)', () async {
        final (:w, :tablet, :link) = await unchecked(moved: true);
        final before = await w.bandData();
        await expectLater(
            save(tablet, currency), throwsA(isA<DetailsNotSaved>()));
        await pumpEventQueue();
        expect(await w.bandData(), before);
        expect(tablet.app.tipJar!.paymentLinkId, link);
        expect(w.stripe.writes, isEmpty);
        // The next check finds out, and Stripe goes on reporting to account B.
        expect(await tablet.stripe.check(), isTrue);
        expect(tablet.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
        final connection = (await w.bandData())['stripeConnection'] as Map;
        expect(connection, before['stripeConnection']);
        expect(w.stripe.endpoints[connection['endpointId']]!['account'], 'B');
      });

      test('Stripe does not answer a save: nothing has changed ($currency)',
          () async {
        final (:w, :tablet, link: _) = await unchecked(moved: false);
        final before = await w.bandData();
        w.stripe.offline = true;
        await expectLater(
            save(tablet, currency), throwsA(isA<StripeNetworkException>()));
        await pumpEventQueue();
        expect(await w.bandData(), before);
        // The line is free, and the next try is saved.
        w.stripe.offline = false;
        await (await save(tablet, currency)).confirmed;
        final now = await w.bandData();
        expect(now['name'], 'New Name');
        expect((now['tipJar'] as Map)['currency'], currency);
      });

      test('a link of the same account that is switched off is no obstacle '
          '($currency)', () async {
        final (:w, :tablet, :link) = await unchecked(moved: false);
        w.stripe.links[link]!['active'] = false;
        await (await save(tablet, currency)).confirmed;
        expect((await w.bandData())['name'], 'New Name');
        expect((await sync(tablet))!.songs.single.stripe, isNotNull);
      });
    }

    test('only the answer to the question is lost: no write is tried',
        () async {
      final (:w, :tablet, :link) = await unchecked(moved: true);
      final before = await w.bandData();
      w.stripe.onRequest = (path) async {
        if (path == 'payment_links/$link') {
          throw http.ClientException('connection closed');
        }
      };
      for (final currency in ['usd', 'eur']) {
        await expectLater(
            save(tablet, currency), throwsA(isA<StripeNetworkException>()));
      }
      expect((await sync(tablet))!.failures, 1);
      await pumpEventQueue();
      expect(w.stripe.writes, isEmpty);
      final now = await w.bandData();
      for (final field in ['name', 'tipJar', 'stripeConnection']) {
        expect(now[field], before[field], reason: field);
      }
    });

    test('song links are not made in the old Stripe account', () async {
      final (:w, :tablet, link: _) = await unchecked(moved: true);
      expect(await sync(tablet), isNull);
      expect(w.stripe.writes, isEmpty);
    });

    test('Stripe does not answer for song links: none is made', () async {
      final (:w, :tablet, link: _) = await unchecked(moved: false);
      w.stripe.offline = true;
      final outcome = (await sync(tablet))!;
      expect(outcome.failures, 1);
      expect(outcome.keyProblem, isNull);
      expect(outcome.songs, songs.songs);
      // Nothing to change there is nothing to ask.
      expect((await sync(tablet, next: const SongRequestSettings()))!.failures,
          0);
      w.stripe.offline = false;
      final made = (await sync(tablet))!.songs;
      w.stripe.requests.clear();
      expect((await sync(tablet, next: songs.copyWith(songs: made)))!.songs,
          made);
      expect(w.stripe.requests, isEmpty);
    });

    test('Stripe turns the key down for song links: that is known', () async {
      final (:w, :tablet, link: _) = await unchecked(moved: false);
      w.stripe.keys.remove(keyA);
      expect((await sync(tablet))!.keyProblem, StripeProblem.dead);
    });

    test('a band without a link gets its first ones', () async {
      final w = StripeWorld()..stripe.allow(keyA, account: 'A');
      await w.addBand(name: 'Band A');
      final d = await w.device();
      await d.stripe.connect(keyA, draft: StripeDevice.draft);
      await d.container.read(accountDataRepositoryProvider).clearTipJar(a);
      await pumpEventQueue();
      expect(d.app.tipJar, isNull);
      w.stripe.requests.clear();
      expect((await sync(d))!.songs.single.stripe, isNotNull);
      await d.stripe.connect(keyA, draft: StripeDevice.draft);
      expect(w.stripe.links[d.app.tipJar!.paymentLinkId]!['active'], isTrue);
    });

    testWidgets('Stripe does not answer: the page says so and stays',
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const AccountDetailsScreen());
      s.w.stripe.offline = true;
      await tester.enterText(find.byType(TextField).first, 'New Name');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
      await turns(tester);
      expect(find.byType(AccountDetailsScreen), findsOneWidget);
      expect(find.text('No connection. Check the network and try again.'), findsOneWidget);
      expect(find.textContaining('Not all changes'), findsNothing);
      expect(s.phone.app.displayName, 'Band A');
      expect(s.pages, isEmpty);
    });

    testWidgets('Stripe does not answer: the songs are saved without links',
        (tester) async {
      final s = await scene(tester);
      await tester.runAsync(() => s.phone.container
          .read(appStateProvider.notifier)
          .saveSongRequests(s.repo, a,
              songs.copyWith(methods: const [])));
      s.pages.clear();
      await openPage(tester, s.phone, const SongRequestsScreen());
      s.w.stripe.offline = true;
      await tester.tap(find.byType(Checkbox).first);
      await turns(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(payable(s, 'A'), [s.oldLink]);
      final saved = s.phone.app.band.songRequests;
      expect(saved.methods, isNotEmpty);
      expect(saved.songs.single.stripe, isNull);
      expect(s.pages.last.name, 'setJarRequests');
    });
  });

  group('"New tip link":', () {
    final create = find.byType(LtPrimaryButton);
    final sheet = find.textContaining('does not fit');

    /// The artist's other device takes band A to account B.
    Future<String> move(WidgetTester tester, _Scene s,
        {required bool checkFails}) async {
      await tester.runAsync(() async {
        final other = await s.w.device(id: 'other');
        await other.container.read(appStateProvider.notifier).switchAccount(a);
        // This device's own look at it fails like any other check.
        s.w.stripe.onRequest = !checkFails
            ? null
            : (path) async {
                if (s.w.stripe.requests.last.key == keyA) {
                  throw http.ClientException('offline');
                }
              };
        await other.stripe
            .connect(keyB, draft: StripeDevice.draft, changeAccount: true);
        await pumpEventQueue();
      });
      // The page's turn in the line ends on the test's clock, not in runAsync.
      unawaited(s.phone.stripe.check());
      await turns(tester);
      s.w.stripe
        ..onRequest = null
        ..requests.clear();
      final link = s.phone.app.tipJar!.paymentLinkId;
      expect(s.w.stripe.links[link]!['account'], 'B');
      return link;
    }

    Future<Object?> linkOf(_Scene s) async =>
        ((await s.w.bandData())['tipJar'] as Map?)?['paymentLinkId'];

    testWidgets('after a failed check the band stays in its new account',
        (tester) async {
      final s = await scene(tester);
      final link = await move(tester, s, checkFails: true);
      expect(s.phone.app.stripeKeyTrouble, isNull);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      expect(sheet, findsOneWidget);
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      // Closed and tapped again: it does not fall silent.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await turns(tester);
      expect(sheet, findsNothing);
      await tester.tap(create);
      await turns(tester);
      expect(sheet, findsOneWidget);
      expect(await linkOf(s), link);
      expect(s.w.stripe.links[link]!['active'], isTrue);
      expect([for (final r in s.w.stripe.writes) if (r.key == keyA) r.path],
          isEmpty);
    });

    for (final checkFails in [true, false]) {
      testWidgets('the band moves while the new link is shown, '
          'and the check ${checkFails ? 'fails' : 'finds out'}',
          (tester) async {
        final s = await scene(tester);
        await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
        await tester.tap(create);
        await turns(tester);
        expect(payable(s, 'A'), hasLength(2));
        final link = await move(tester, s, checkFails: checkFails);
        await tester.pump();
        await tester.tap(create.last);
        await turns(tester);
        expect(sheet, findsOneWidget);
        expect(await linkOf(s), link);
        expect(s.w.stripe.links[link]!['active'], isTrue);
        // The one that nobody gets is off again.
        final shown = [...s.w.stripe.links.keys]
            .where((id) => s.w.stripe.links[id]!['account'] == 'A')
            .last;
        expect(s.w.stripe.links[shown]!['active'], isFalse);
      });
    }

    testWidgets('Stripe does not answer: that is said, and nothing changes',
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      Future<void> tapOffline() async {
        final before = await s.w.bandData();
        final links = payable(s, 'A');
        s.w.stripe.offline = true;
        await tester.tap(create.last);
        await turns(tester);
        expect(find.text('No connection. Check the network and try again.'), findsOneWidget);
        expect(sheet, findsNothing);
        expect(await s.w.bandData(), before);
        expect(payable(s, 'A'), links);
        s.w.stripe.offline = false;
      }

      await tapOffline();
      await tester.tap(create);
      await turns(tester);
      expect(find.text('No connection. Check the network and try again.'), findsNothing);
      await tapOffline();
      await tester.tap(create.last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      final link = await linkOf(s);
      expect(link, isNot(s.oldLink));
      expect(payable(s, 'A'), [link]);
    });

    testWidgets("only the question's answer is lost: no link is made",
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      s.w.stripe.requests.clear();
      s.w.stripe.onRequest = (path) async {
        if (path.startsWith('payment_links/')) {
          throw http.ClientException('offline');
        }
      };
      await tester.tap(create);
      await turns(tester);
      expect(find.text('No connection. Check the network and try again.'), findsOneWidget);
      expect(s.w.stripe.writes, isEmpty);
    });

    testWidgets('a key that cannot be read for a moment is not called wrong',
        (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      Future<void> tapUnread() async {
        final links = payable(s, 'A');
        s.phone.secure.failing = true;
        await tester.tap(create.last);
        await turns(tester);
        expect(sheet, findsNothing);
        expect(find.text('Stripe could not do this right now. Try again in a '
            'moment.'), findsOneWidget);
        expect(s.phone.app.stripeKeyTrouble, isNull);
        expect(s.phone.local.readStripeDeviceState(a).unfitFor, isNull);
        expect(payable(s, 'A'), links);
        s.phone.secure.failing = false;
      }

      await tapUnread();
      await tester.tap(create);
      await turns(tester);
      await tapUnread();
      await tester.tap(create.last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      expect(payable(s, 'A'), [await linkOf(s)]);
    });

    testWidgets('the band got another link after a refused "Done": the shown '
        'one goes off, and the page starts again', (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      s.w.stripe.expired.add(keyA);
      await tester.tap(create.last);
      await turns(tester);
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsOneWidget);
      // The artist connects account B, and account A takes its key again.
      unawaited(s.phone.stripe
          .connect(keyB, draft: StripeDevice.draft, changeAccount: true));
      await turns(tester);
      s.w.stripe.expired.clear();
      final link = s.phone.app.tipJar!.paymentLinkId;
      expect(s.w.stripe.links[link]!['account'], 'B');
      final shown = payable(s, 'A').last;

      await tester.tap(create.last);
      await turns(tester);
      expect(await linkOf(s), link);
      expect(s.w.stripe.links[link]!['active'], isTrue);
      expect(s.w.stripe.links[shown]!['active'], isFalse);
      expect(find.byType(TextField), findsWidgets);

      await tester.tap(create);
      await turns(tester);
      await tester.tap(create.last);
      await turns(tester);
      final now = await linkOf(s);
      expect(s.w.stripe.links[now],
          {'account': 'B', 'active': true, 'currency': 'eur'});
      expect(s.w.stripe.links[link]!['active'], isFalse);
    });

    /// A new key of the same Stripe account, pasted on another page.
    Future<void> newKey(WidgetTester tester, _Scene s, String tail) async {
      s.w.stripe.allow(fakeKey(tail), account: 'A');
      unawaited(
          s.phone.stripe.connect(fakeKey(tail), draft: StripeDevice.draft));
      await turns(tester);
      expect(s.phone.app.keyInUse!.key, fakeKey(tail));
    }

    Future<void> expectPaid(_Scene s) async {
      final link = await linkOf(s) as String;
      expect(link, isNot(s.oldLink));
      expect(payable(s, 'A'), [link]);
      expect(await s.w.liveTips.pay(s.w.bandDoc().path, link), isTrue,
          reason: 'the server knows the link the band has');
    }

    testWidgets('a new key after a refused "Done": the next "Done" tells the '
        'server the link, and a payment through it arrives', (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      s.w.stripe.expired.add(keyA);
      await tester.tap(create.last);
      await turns(tester);
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await turns(tester);
      await newKey(tester, s, 'cccc');
      final shown = payable(s, 'A').last;
      expect(await s.w.liveTips.pay(s.w.bandDoc().path, shown), isFalse,
          reason: 'the new connection was never told');

      await tester.tap(create.last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      expect(await linkOf(s), shown);
      await expectPaid(s);
    });

    testWidgets('the server cannot be told at "Done": the band keeps its link, '
        'and the next tap works', (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      await newKey(tester, s, 'cccc');
      final links = payable(s, 'A');
      expect(links, hasLength(2));

      s.w.liveTips.unreachable = 'stripeLinksSync';
      await tester.tap(create.last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsOneWidget);
      expect(find.text('No connection. Check the network and try again.'),
          findsOneWidget);
      expect(await linkOf(s), s.oldLink);
      expect(s.phone.app.tipJar!.paymentLinkId, s.oldLink);
      expect(payable(s, 'A'), links);

      s.w.liveTips.unreachable = null;
      await tester.tap(create.last);
      await turns(tester);
      expect(find.byType(JarSetupScreen), findsNothing);
      expect(await linkOf(s), links.last);
      await expectPaid(s);
    });

    testWidgets('a new key while "Done" tells the server: it waits, and takes '
        'the new link along', (tester) async {
      final s = await scene(tester);
      await openPage(tester, s.phone, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      final here = Completer<void>();
      final go = Completer<void>();
      // The server has the link, and its answer is on the way.
      s.w.liveTips.after = (name) async {
        if (name != 'stripeLinksSync' || here.isCompleted) return;
        here.complete();
        await go.future;
      };
      await tester.tap(create.last);
      await turns(tester);
      expect(here.isCompleted, isTrue);
      s.w.stripe.allow(fakeKey('cccc'), account: 'A');
      unawaited(
          s.phone.stripe.connect(fakeKey('cccc'), draft: StripeDevice.draft));
      await turns(tester);
      go.complete();
      await turns(tester);
      await turns(tester);
      expect(s.phone.app.keyInUse!.key, fakeKey('cccc'));
      await expectPaid(s);
    });

    test('a new key while song links are made: they all arrive', () async {
      final w = StripeWorld()
        ..stripe.allow(keyA, account: 'A')
        ..stripe.allow(fakeKey('cccc'), account: 'A');
      await w.addBand(name: 'Band A');
      final d = await w.device();
      await d.stripe.connect(keyA, draft: StripeDevice.draft);
      final data = d.container.read(accountDataRepositoryProvider);
      final requests = d.container.read(stripeRequestsFactoryProvider)()!;
      // The server knows a tip link that the band did not take.
      await d.stripe.announceTipLink(
          requests, data, a, w.jar(w.stripe.addLink()));
      const next = SongRequestSettings(enabled: true, methods: [
        'stripe'
      ], songs: [
        SongEntry(id: 'sng_a', title: 'Blackbird'),
        SongEntry(id: 'sng_b', title: 'Yesterday'),
      ]);
      Future<void>? connecting;
      w.liveTips.before = (name) async {
        if (name != 'stripeLinksSync') return;
        // The first song's link is known, the second one is on its way.
        w.liveTips.before = null;
        w.stripe.onRequest = (path) async {
          if (path != 'payment_links') return;
          w.stripe.onRequest = null;
          connecting =
              d.stripe.connect(fakeKey('cccc'), draft: StripeDevice.draft);
          await pumpEventQueue(times: 200);
        };
      };
      await d.saveSongs(next, data: data, bandId: a, requests: requests);
      await connecting;
      await pumpEventQueue();
      expect(d.app.keyInUse!.key, fakeKey('cccc'));
      for (final song in d.app.band.songRequests.songs) {
        expect(
            await w.liveTips.pay(w.bandDoc().path, song.stripe!.paymentLinkId),
            isTrue,
            reason: song.title);
      }
    });

    testWidgets('the first link of a band is made without a question',
        (tester) async {
      final s = await scene(tester);
      await tester.runAsync(() async {
        await s.repo.clearTipJar(a);
        await s.phone.container.read(appStateProvider.notifier).refreshStripe();
        await pumpEventQueue();
      });
      expect(s.phone.app.stripeNeedsJar, isTrue);
      s.w.stripe.requests.clear();
      await openPage(tester, s.phone, const JarSetupScreen());
      await tester.enterText(find.byType(TextField).first, 'Band A');
      await tester.tap(create);
      await turns(tester);
      expect([for (final r in s.w.stripe.requests) r.method],
          everyElement('POST'));
      await tester.tap(create.last);
      await turns(tester);
      final link = await linkOf(s);
      expect(link, isNotNull);
      expect(link, isNot(s.oldLink));
      expect(s.w.stripe.links[link]!['active'], isTrue);
      expect(s.phone.app.tipJar!.paymentLinkId, link);
    });

    testWidgets('without an account nobody else can have moved the band',
        (tester) async {
      final w = StripeWorld()..stripe.allow(keyA, account: 'A');
      late StripeDevice d;
      await tester.runAsync(() async {
        final local = await seededStore(accountId: 'acc_a', bandName: 'A');
        // Of the account whose key the artist has replaced.
        await local.saveTipJar(
            'acc_a', w.jar(w.stripe.addLink(account: 'B')));
        final secure = FakeSecureStore();
        await secure.writeApiKey('acc_a', keyA);
        final container = ProviderContainer(overrides: [
          localStoreProvider.overrideWithValue(local),
          secureStoreProvider.overrideWithValue(secure),
          initialApiKeyProvider.overrideWithValue(keyA),
          stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        ]);
        addTearDown(container.dispose);
        container.listen(appStateProvider, (_, _) {});
        await pumpEventQueue();
        d = StripeDevice(container, local, secure);
      });
      await openPage(tester, d, const JarSetupScreen(recreate: true));
      await tester.tap(create);
      await turns(tester);
      await tester.tap(create.last);
      await turns(tester);
      final link = d.local.readTipJar('acc_a')!.paymentLinkId;
      expect(w.stripe.links[link],
          {'account': 'A', 'active': true, 'currency': 'eur'});
    });
  });

  group('a save that Stripe refuses:', () {
    final unfit = find.textContaining('does not fit');
    final notSaved = find.textContaining('Not all changes to');

    /// Another device takes band A to account B, and the check of this one
    /// fails: it does not know that its key does not fit any more.
    Future<_Scene> moved(WidgetTester tester) async {
      final s = await scene(tester);
      await tester.runAsync(() async {
        final other = await s.w.device(id: 'other');
        await other.container.read(appStateProvider.notifier).switchAccount(a);
        s.w.stripe.onRequest = (path) async {
          if (s.w.stripe.requests.last.key == keyA) {
            throw http.ClientException('offline');
          }
        };
        await other.stripe
            .connect(keyB, draft: StripeDevice.draft, changeAccount: true);
        await pumpEventQueue();
        await s.phone.stripe.check();
        s.w.stripe.onRequest = null;
      });
      expect(s.phone.app.stripeKeyTrouble, isNull);
      return s;
    }

    Future<void> tapSave(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).first, 'New Name');
      await tester.tap(find.widgetWithText(LtPrimaryButton, 'Save changes'));
    }

    testWidgets('the key does not fit: the sheet says it, and Home need not',
        (tester) async {
      final s = await moved(tester);
      await openPage(tester, s.phone, const AccountDetailsScreen());
      await tapSave(tester);
      await turns(tester);
      expect(unfit, findsOneWidget);
      expect(notSaved, findsNothing);
      expect(find.byType(AccountDetailsScreen), findsOneWidget);
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      expect(s.phone.local.readStripeDeviceState(a).unfitTold,
          s.phone.app.tipJar!.paymentLinkId);
      expect((await s.w.bandData())['name'], isNot('New Name'));
    });

    testWidgets('the key does not fit, and the page was left: the message',
        (tester) async {
      final s = await moved(tester);
      final here = Completer<void>(), go = Completer<void>();
      await openPage(tester, s.phone, const AccountDetailsScreen());
      s.w.stripe.onRequest = (_) async {
        if (!here.isCompleted) here.complete();
        await go.future;
      };
      await tapSave(tester);
      await turns(tester);
      expect(here.isCompleted, isTrue);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await turns(tester);
      go.complete();
      await turns(tester);
      expect(notSaved, findsOneWidget);
      expect(unfit, findsNothing);
      // Home has still to say it.
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      expect(s.phone.local.readStripeDeviceState(a).unfitTold, isNull);
    });

    for (final (what, page, act) in <(String, Widget,
        Future<void> Function(WidgetTester))>[
      ('the details', const AccountDetailsScreen(), tapSave),
      (
        'the song links',
        const SongRequestsScreen(),
        (tester) => tester.tap(find.byType(Checkbox).first)
      ),
      (
        'a new tip link',
        const JarSetupScreen(recreate: true),
        (tester) => tester.tap(find.byType(LtPrimaryButton))
      ),
      (
        '"Done"',
        const JarSetupScreen(recreate: true),
        (tester) => tester.tap(find.byType(LtPrimaryButton).last)
      ),
    ]) {
      testWidgets('$what, with a key that came while it waited: that one is '
          'dead', (tester) async {
        final keyNew = fakeKey('cccc');
        final s = await scene(tester);
        s.w.stripe.allow(keyNew, account: 'A');
        await tester.runAsync(() => s.phone.container
            .read(appStateProvider.notifier)
            .saveSongRequests(
                s.repo,
                a,
                const SongRequestSettings(
                    enabled: true,
                    methods: [],
                    songs: [SongEntry(id: 'sng_a', title: 'Blackbird')])));
        await openPage(tester, s.phone, page);
        if (what == '"Done"') {
          await tester.tap(find.byType(LtPrimaryButton));
          await turns(tester);
        }
        final here = Completer<void>(), go = Completer<void>();
        s.w.stripe.onRequest = (_) async {
          if (here.isCompleted) return;
          here.complete();
          await go.future;
        };
        unawaited(s.phone.stripe.receive(a, keyNew, transfer: 'transfer'));
        await turns(tester);
        expect(here.isCompleted, isTrue);
        expect(s.phone.app.apiKey, keyA);
        await act(tester);
        await turns(tester);
        // Stripe takes the new key once more, for the transfer.
        s.phone.secure.beforeWrite = (_) async {
          s.w.stripe.expired.add(keyNew);
        };
        go.complete();
        await turns(tester);
        await turns(tester);
        expect(s.phone.app.apiKey, keyNew);
        expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
        expect(find.text('Stripe no longer accepts this key'), findsOneWidget);
      });
    }

    testWidgets('its account is being deleted: no link is left on',
        (tester) async {
      final signOut = Completer<bool>();
      final s = await scene(tester, also: [
        leaveAccountProvider.overrideWithValue((_) => signOut.future),
      ]);
      await save(tester, s, currency: true, stopAt: 5, leave: false,
          meanwhile: () async {
        unawaited(s.phone.stripe.leaveAccount(StripeWorld.uid));
      });
      expect(payable(s, 'A'), [s.oldLink]);
      expect(((await s.w.bandData())['tipJar'] as Map)['paymentLinkId'],
          s.oldLink);
      signOut.complete(false);
      await turns(tester);
    });
  });

  group('the account is deleted on another device, at each wait:', () {
    /// Does [act] on [page]. At its [n]th wait the app learns that the account
    /// is gone and starts to leave it: the pages close and the keys go, but the
    /// sign-out takes until this is over. Returns the scene, and whether there
    /// was such a wait.
    Future<(_Scene, bool)> run(WidgetTester tester, int n, Widget page,
        {SongRequestSettings? songs,
        Future<void> Function()? first,
        required Future<void> Function(_Scene s) act}) async {
      final signOut = Completer<bool>();
      final s = await scene(tester, also: [
        leaveAccountProvider.overrideWith((ref) => (uid) async {
              await forgetAccountBands(ref, uid, cloudBandIds(ref, uid));
              return signOut.future;
            }),
      ]);
      if (songs != null) {
        await tester.runAsync(() => s.phone.container
            .read(appStateProvider.notifier)
            .saveSongRequests(s.repo, a, songs));
      }
      await openPage(tester, s.phone, page);
      await first?.call();
      final here = Completer<void>(), go = Completer<void>();
      var waits = 0;
      s.onWait = (what) async {
        if (++waits != n) return;
        s.stoppedAt = what;
        here.complete();
        await go.future;
      };
      await act(s);
      await turns(tester);
      if (here.isCompleted) {
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .popUntil((route) => route.isFirst);
        unawaited(s.phone.stripe.leaveAccount(StripeWorld.uid));
        await turns(tester);
        go.complete();
        await turns(tester);
        await turns(tester);
      }
      signOut.complete(false);
      await turns(tester);
      return (s, here.isCompleted);
    }

    testWidgets('a song save leaves no link on', (tester) async {
      var n = 1;
      for (;; n++) {
        final (s, reached) = await run(tester, n, const SongRequestsScreen(),
            songs: const SongRequestSettings(enabled: true, methods: [], songs: [
              SongEntry(id: 'sng_a', title: 'Blackbird'),
              SongEntry(id: 'sng_b', title: 'Yesterday'),
            ]),
            act: (_) => tester.tap(find.byType(Checkbox).first));
        // The last wait is the fan page, which hears of the saved songs.
        if (!reached || s.stoppedAt == 'updateJarProfile') break;
        // Of the old link the deletion takes care, not the save.
        expect(payable(s, 'A'), [s.oldLink],
            reason: 'at wait $n (${s.stoppedAt})');
        s.phone.container.dispose();
      }
      expect(n, 10);
    });

    testWidgets('"Done" in "New tip link" leaves no link on', (tester) async {
      final button = find.byType(LtPrimaryButton);
      // The question whether the key fits, and the report to the server. By
      // the wait after them the band has the link.
      for (final (n, wait) in [
        (1, 'payment_links/old'),
        (2, 'stripeLinksSync'),
      ]) {
        final (s, reached) = await run(
            tester, n, const JarSetupScreen(recreate: true), first: () async {
          await tester.tap(button);
          await turns(tester);
        }, act: (_) => tester.tap(button.last));
        expect(reached, isTrue);
        expect(s.stoppedAt, wait);
        expect(payable(s, 'A'), [s.oldLink], reason: 'at wait $n ($wait)');
        expect(((await s.w.bandData())['tipJar'] as Map)['paymentLinkId'],
            s.oldLink);
        s.phone.container.dispose();
      }
    });

    testWidgets('"Done" that waits for a key check leaves no link on',
        (tester) async {
      final button = find.byType(LtPrimaryButton);
      final (s, reached) = await run(
          tester, 1, const JarSetupScreen(recreate: true), first: () async {
        await tester.tap(button);
        await turns(tester);
      }, act: (s) async {
        unawaited(s.phone.stripe.check());
        await turns(tester);
        await tester.tap(button.last);
      });
      expect(reached, isTrue);
      expect(payable(s, 'A'), [s.oldLink]);
    });

    for (final what in ['a song save', '"Done"']) {
      testWidgets('$what: the server refuses its call', (tester) async {
        final button = find.byType(LtPrimaryButton);
        final done = what == '"Done"';
        final (s, reached) = await run(
            tester,
            done ? 2 : 5,
            done
                ? const JarSetupScreen(recreate: true)
                : const SongRequestsScreen(),
            songs: const SongRequestSettings(
                enabled: true,
                methods: [],
                songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]),
            first: !done
                ? null
                : () async {
                    await tester.tap(button);
                    await turns(tester);
                  },
            act: (s) async {
              final wait = s.w.liveTips.before!;
              s.w.liveTips.before = (name) async {
                await wait(name);
                if (name == 'stripeLinksSync') throw hookRefusal('no-band');
              };
              await tester.tap(done ? button.last : find.byType(Checkbox).first);
            });
        expect(reached, isTrue);
        expect(s.stoppedAt, 'stripeLinksSync');
        expect(payable(s, 'A'), [s.oldLink]);
      });
    }
  });

  for (final deleted in [false, true]) {
    testWidgets(
        'song prices are changed, and at each wait '
        '${deleted ? 'the app has left the deleted account: no new link stays on' : 'a sign-out is over: no link of the band or its fan page is dead'}',
        (tester) async {
      SongEntry song(String id, String link) => SongEntry(
          id: id,
          title: id,
          stripe: StripeSongLink(
              productId: 'prod_$id',
              priceId: 'price_$id',
              paymentLinkId: link,
              url: 'https://buy.stripe.com/$link',
              priceMinor: 1,
              title: id));
      Future<List<Object?>> songLinksOf(_Scene s) async => [
            for (final song in ((((await s.w.bandData())['bandSettings']
                as Map)['songRequests'] as Map)['songs'] as List))
              ((song as Map)['stripe'] as Map)['paymentLinkId'],
          ];
      final stops = <String?>[];
      for (var n = 1;; n++) {
        final s = await scene(tester, also: [_leavesAtOnce]);
        final before = [
          s.oldLink,
          s.w.stripe.addLink(),
          s.w.stripe.addLink(),
        ];
        await tester.runAsync(() => s.phone.container
            .read(appStateProvider.notifier)
            .saveSongRequests(
                s.repo,
                a,
                SongRequestSettings(enabled: true, methods: const [], songs: [
                  song('sng_a', before[1]),
                  song('sng_b', before[2]),
                ])));
        await openPage(tester, s.phone, const SongRequestsScreen());
        final here = Completer<void>(), go = Completer<void>();
        var waits = 0;
        s.onWait = (what) async {
          if (++waits != n) return;
          s.stoppedAt = what;
          here.complete();
          await go.future;
        };
        await tester.tap(find.byType(Checkbox).first);
        await turns(tester);
        expect(here.isCompleted, isTrue);
        stops.add(s.stoppedAt);
        // The last wait: the fan page is told of songs that are saved.
        if (s.stoppedAt == 'updateJarProfile') {
          go.complete();
          await turns(tester);
          break;
        }
        unawaited(
            s.phone.stripe.leaveAccount(StripeWorld.uid, deleted: deleted));
        await turns(tester);
        // The session has ended: the server takes none of its calls.
        final wait = s.w.liveTips.before!;
        s.w.liveTips.before = (name) async {
          await wait(name);
          throw hookRefusal('signed-out');
        };
        go.complete();
        await turns(tester);
        await turns(tester);
        final at = 'at wait $n (${s.stoppedAt})';
        final on = payable(s, 'A');
        if (deleted) {
          expect(on, everyElement(isIn(before)), reason: at);
        } else {
          // The page was not told anything, and shows what it did before.
          expect(s.pages.map((call) => call.name),
              isNot(contains('setJarRequests')), reason: at);
          expect(on, containsAll(before), reason: at);
          final songs = await tester.runAsync(() => songLinksOf(s));
          expect(songs, everyElement(isIn(on)), reason: at);
        }
        s.phone.container.dispose();
      }
      expect(stops.where((stop) => stop == 'stripeLinksSync'), hasLength(2));
    });
  }

  group('connecting while the database does not answer:', () {
    const songs = SongRequestSettings(
        enabled: true,
        methods: ['stripe'],
        songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);

    late _Database db;

    Future<StripeDevice> phone(StripeWorld w) async {
      db = _Database();
      return w.device(registry: _Registry(db, w.db), also: [
        accountDataRepositoryProvider.overrideWith((ref) {
          final repo = _Repository(db,
              uid: StripeWorld.uid,
              db: w.db,
              local: ref.watch(localStoreProvider),
              resolveSecure: () => ref.read(secureStoreProvider),
              invoke: (name, args) =>
                  ref.read(accountCallablesProvider)(StripeWorld.uid)(
                      name, args),
              onChanged: () => ref.read(repoRevisionProvider.notifier).bump());
          ref.onDispose(repo.dispose);
          return repo;
        }),
      ]);
    }

    /// The phone connects account B. With [change] the band was in account A
    /// before, with a song that has a link there.
    Future<({StripeWorld w, StripeDevice d, Map<String, dynamic> before})>
        connected({required bool change, bool songsOnly = false}) async {
      final w = StripeWorld()
        ..stripe.allow(keyA, account: 'A')
        ..stripe.allow(keyB, account: 'B');
      await w.addBand(name: 'Band A');
      final d = await phone(w);
      if (change) {
        await d.stripe.connect(keyA, draft: StripeDevice.draft);
        final repo = d.container.read(accountDataRepositoryProvider);
        final made = await d.saveSongs(songs, data: repo, bandId: a);
        expect(made!.failures, 0);
        await pumpEventQueue();
      }
      final before = await w.bandData();
      songsOnly ? db.silentSettings = true : db.silent = true;
      await d.stripe
          .connect(keyB, draft: StripeDevice.draft, changeAccount: change);
      expect(d.app.tipJar, isNotNull);
      expect(await d.secure.readPendingKey(a), keyB);
      return (w: w, d: d, before: before);
    }

    List<String> active(StripeWorld w, String account) => [
          for (final link in w.stripe.links.entries)
            if (link.value['account'] == account && link.value['active'] == true)
              link.key,
        ];

    /// What the phone wrote never reached the database, and the app is closed.
    Future<StripeDevice> lost(
        StripeWorld w, StripeDevice d, Map<String, dynamic> before) async {
      d.container.dispose();
      final now = await w.bandData();
      await w.bandDoc().set(
          {...before, 'stripeConnection': now['stripeConnection']});
      return w.device(restarts: d);
    }

    Future<void> expectFinished(StripeDevice d) async {
      expect(await d.secure.readPendingKey(a), isNull);
      final notes = d.local.readStripeDeviceState(a);
      expect(notes.pendingJar, isNull);
      expect(notes.leavingLinks, isEmpty);
      expect(notes.reservedId, isNull);
      expect(notes.connected, isFalse);
    }

    for (final change in [true, false]) {
      final what = change ? 'another Stripe account' : 'the first tip link';
      test('$what: the app is closed first, and the next check brings the link',
          () => hurried(() async {
                final (:w, :d, :before) = await connected(change: change);
                final link = d.app.tipJar!.paymentLinkId;
                final again = await lost(w, d, before);
                expect(again.app.tipJar?.paymentLinkId, isNot(link));

                expect(await again.stripe.check(), isTrue);
                await pumpEventQueue();
                final now = await w.bandData();
                expect((now['tipJar'] as Map)['paymentLinkId'], link);
                expect(now['name'], StripeDevice.draft.displayName);
                expect(again.app.tipJar!.paymentLinkId, link);
                expect(again.app.stripeKeyTrouble, isNull);
                expect(active(w, 'A'), isEmpty);
                expect(active(w, 'B'), contains(link));
                expect(await again.key, keyB);
                if (change) {
                  final song = again.app.band.songRequests.songs.single;
                  expect(active(w, 'B'), contains(song.stripe!.paymentLinkId));
                } else {
                  expect(active(w, 'B'), [link]);
                }
                await expectFinished(again);
              }));
    }

    test('only the songs are not confirmed: the next check moves them',
        () => hurried(() async {
              final (:w, :d, :before) =
                  await connected(change: true, songsOnly: true);
              final now = await w.bandData();
              final again = await lost(
                  w, d, {...now, 'bandSettings': before['bandSettings']});
              expect(await again.stripe.check(), isTrue);
              await pumpEventQueue();
              final song = again.app.band.songRequests.songs.single;
              expect(active(w, 'B'), contains(song.stripe!.paymentLinkId));
              await expectFinished(again);
            }));

    test('it answers later: the next check makes nothing twice',
        () => hurried(() async {
              final (:w, :d, before: _) = await connected(change: true);
              await pumpEventQueue(times: 200);
              final links = active(w, 'B');
              expect(links, hasLength(2));
              final notes = d.local.readStripeDeviceState(a);
              db.answer();
              expect(await d.stripe.check(), isTrue);
              await expectFinished(d);
              expect(active(w, 'B'), links);
              expect(w.stripe.endpoints, hasLength(1));
              // Tips since the connect are still looked for.
              final since = d.local.readStripeDeviceState(a).caughtUpToMs;
              expect(since, notes.caughtUpToMs);
            }));

    test('what the artist changed since stays', () => hurried(() async {
          for (final currency in ['eur', 'usd']) {
            final (:w, :d, before: _) = await connected(change: true);
            await d.stripe.saveDetails(
                name: 'New Name', currency: currency, thankYouMessage: 'T');
            final link = d.app.tipJar!.paymentLinkId;
            db.answer();
            await pumpEventQueue();
            expect(await d.stripe.check(), isTrue);
            await pumpEventQueue();
            final now = await w.bandData();
            final jar = now['tipJar'] as Map;
            expect(now['name'], 'New Name');
            expect(jar['paymentLinkId'], link);
            expect(jar['displayName'], 'New Name');
            expect(jar['currency'], currency);
            expect(active(w, 'B'), contains(link));
            await expectFinished(d);
          }
        }));

    test('a key that came since stays', () => hurried(() async {
          final (:w, :d, before: _) = await connected(change: true);
          final keyNew = fakeKey('cccc');
          w.stripe.allow(keyNew, account: 'B');
          db.answer();
          await pumpEventQueue();
          // Received while the connect is still open.
          await d.secure.writeDeviceKey(a, keyNew);
          final kept = d.local.readStripeLeftovers();
          expect(await d.stripe.check(), isTrue);
          expect(await d.key, keyNew);
          expect(d.local.readStripeLeftovers().length, kept.length);
          await expectFinished(d);
        }));

    test('another device disconnects the band: it stays disconnected',
        () => hurried(() async {
              final (:w, :d, :before) = await connected(change: true);
              d.container.dispose();
              w.liveTips.connections.clear();
              await w.bandDoc().set({...before}
                ..remove('stripeConnection')
                ..remove('tipJar'));
              final again = await w.device(restarts: d);
              expect(await again.stripe.check(), isTrue);
              await pumpEventQueue();
              final now = await w.bandData();
              expect(now.keys, isNot(contains('stripeConnection')));
              expect(now.keys, isNot(contains('tipJar')));
              await expectFinished(again);
            }));

    test('the account is deleted while the next check finishes: nothing stays',
        () => hurried(() async {
              final (:w, :d, before: _) = await connected(change: true);
              db.answer();
              await pumpEventQueue();
              w.liveTips.before = (name) async {
                if (name != 'stripeHookReserve') return;
                w.liveTips.before = null;
                w.exists[StripeWorld.uid] = false;
                await d.container
                    .read(deletedAccountsProvider)
                    .look(suspect: StripeWorld.uid);
              };
              await d.stripe.check();
              await pumpEventQueue();
              expect(w.exists[StripeWorld.uid], isFalse);
              expect(d.secure.values, isEmpty);
              final notes = d.local.readStripeDeviceState(a);
              expect(notes.pendingJar, isNull);
              expect(notes.connected, isFalse);
              expect(notes.sawWebhook, isFalse);
            }));

    test('a disconnect and a new connect: the new link takes payments',
        () => hurried(() async {
              final (:w, :d, before: _) = await connected(change: true);
              db.answer();
              await d.stripe.disconnect(a);
              await pumpEventQueue();
              expect(d.app.tipJar, isNull);
              await d.stripe.connect(keyB, draft: StripeDevice.draft);
              await pumpEventQueue();
              expect(active(w, 'B'), contains(d.app.tipJar!.paymentLinkId));
              await expectFinished(d);
            }));
  });

  test('checks that wait in line are one check', () async {
    final w = StripeWorld()..stripe.allow(keyA, account: 'A');
    await w.addBand(name: 'Band A');
    final d = await w.device();
    await d.stripe.connect(keyA, draft: StripeDevice.draft);
    await pumpEventQueue();
    final go = Completer<void>();
    w.stripe.onWrite = () => go.future;
    final saving = d.stripe.saveDetails(
        name: 'New Name', currency: 'usd', thankYouMessage: 'T');
    await pumpEventQueue();
    w.stripe.requests.clear();
    final checks = [for (var i = 0; i < 8; i++) d.stripe.check()];
    await pumpEventQueue();
    go.complete();
    await saving;
    expect(await Future.wait(checks), everyElement(isTrue));
    final link = d.app.tipJar!.paymentLinkId;
    expect([
      for (final r in w.stripe.requests)
        if (r.method == 'GET' && r.path == 'payment_links/$link') r,
    ], hasLength(1));
    // One that has begun does not answer for a later question.
    await d.stripe.check();
    expect([
      for (final r in w.stripe.requests)
        if (r.method == 'GET' && r.path == 'payment_links/$link') r,
    ], hasLength(2));
  });

  testWidgets('without an account: another payment method right after a key was '
      'pasted', (tester) async {
    final w = StripeWorld()..stripe.allow(keyA, account: 'A');
    final secure = FakeSecureStore();
    late LocalStore local;
    late ProviderContainer container;
    final here = Completer<void>();
    final go = Completer<void>();
    late Map<String, dynamic> fans;
    await tester.runAsync(() async {
      local = await seededStore(accountId: 'acc_a', bandName: 'A');
      await local.saveRelayJar(
          'acc_a',
          const RelayJar(
              jarId: 'jar_a',
              tipUrl: 'https://tip.live.tips/t/a',
              artistName: 'A',
              currency: 'eur',
              revolutUsername: 'rev_a',
              createdAtMs: 1));
      await secure.writeRelaySecret('acc_a', 'secret_a');
      container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(null),
        initialRelaySecretProvider.overrideWithValue('secret_a'),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        relayClientProvider.overrideWithValue(RelayClient(
            auth: FakeRelayAuth(),
            invoke: (name, args) async {
              if (!here.isCompleted) {
                here.complete();
                await go.future;
              }
              fans = args['profile'] as Map<String, dynamic>;
              return const {};
            })),
      ]);
      container.listen(appStateProvider, (_, _) {});
      await pumpEventQueue();
    });
    addTearDown(container.dispose);
    final device = StripeDevice(container, local, secure);
    await openPage(tester, device, const StripeKeyScreen());
    await tester.enterText(find.byType(TextField).first, keyA);
    await tester.pump();
    await tester.tap(find.byType(LtPrimaryButton).last);
    await turns(tester);
    expect(here.isCompleted, isTrue);
    await openPage(
        tester, device, const RelayMethodScreen(method: TipMethod.revolut));
    await tester.enterText(find.byType(TextField), 'newfoxes');
    await tester.tap(find.byType(LtPrimaryButton));
    await turns(tester);
    go.complete();
    await turns(tester);
    expect(fans['methods'], {
      'stripeUrl': local.readTipJar('acc_a')!.url,
      'revolutUsername': 'newfoxes',
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('without an account: a pasted key and its link stay with the '
      'band they were pasted for', (tester) async {
    for (final page in [const StripeKeyScreen(), const ConnectScreen()]) {
      for (final deleted in [false, true]) {
        final w = StripeWorld()..stripe.allow(keyA, account: 'A');
        late LocalStore local;
        final secure = FakeSecureStore();
        late ProviderContainer container;
        await tester.runAsync(() async {
          local = await seededStore(accountId: 'acc_a', bandName: 'A');
          await local.saveAccountsRegistry(const AccountsRegistry(accounts: [
            BandAccount(id: 'acc_a', name: 'A', createdAtMs: 0),
            BandAccount(id: 'acc_b', name: 'B', createdAtMs: 1),
          ], activeId: 'acc_a'));
          container = ProviderContainer(overrides: [
            localStoreProvider.overrideWithValue(local),
            secureStoreProvider.overrideWithValue(secure),
            initialApiKeyProvider.overrideWithValue(null),
            stripeHttpClientProvider.overrideWithValue(w.stripe.client),
          ]);
          container.listen(appStateProvider, (_, _) {});
          await pumpEventQueue();
        });
        await openPage(tester, StripeDevice(container, local, secure), page);
        await tester.enterText(find.byType(TextField).first, keyA);
        final here = Completer<void>();
        final go = Completer<void>();
        w.stripe.onRequest = (path) async {
          if (path != 'prices') return;
          if (w.stripe.writes.isEmpty) return; // The check of permissions.
          if (!here.isCompleted) here.complete();
          await go.future;
        };
        await tester.pump();
        await tester.tap(find.byType(LtPrimaryButton).last);
        await turns(tester);
        expect(here.isCompleted, isTrue, reason: '$page');
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await turns(tester);
        await tester.runAsync(() async {
          final app = container.read(appStateProvider.notifier);
          await app.switchAccount('acc_b');
          if (deleted) await app.removeAccount('acc_a');
          go.complete();
          await pumpEventQueue();
        });
        await turns(tester);
        final reason = '$page, deleted: $deleted';
        expect(local.readTipJar('acc_b'), isNull, reason: reason);
        expect(await secure.readApiKey('acc_b'), isNull, reason: reason);
        expect(container.read(appStateProvider).hasStripe, isFalse,
            reason: reason);
        final links = [
          for (final link in w.stripe.links.entries)
            if (link.value['active'] == true) link.key,
        ];
        if (deleted) {
          expect(links, isEmpty, reason: reason);
          expect(local.readTipJar('acc_a'), isNull, reason: reason);
          expect(await secure.readApiKey('acc_a'), isNull, reason: reason);
        } else {
          expect([local.readTipJar('acc_a')!.paymentLinkId], links,
              reason: reason);
          expect(await secure.readApiKey('acc_a'), keyA, reason: reason);
        }
        await tester.pumpWidget(const SizedBox());
        container.dispose();
      }
    }
  });
}

/// Band A has everything but its tip page, which the last step makes.
Future<void> _endOfSetup(_Scene s) async {
  await s.repo.clearRelayJar(StripeWorld.band);
  await s.repo.deleteRelaySecret(StripeWorld.band);
  final container = s.phone.container;
  await container.read(appStateProvider.notifier).switchAccount('acc_two');
  await container.read(appStateProvider.notifier).switchAccount(StripeWorld.band);
  container.read(onboardingDraftProvider.notifier).set(const OnboardingDraft(
        name: 'Band A',
        methods: {TipMethod.revolut},
        revolutUsername: 'newfoxes',
      ));
  await pumpEventQueue();
  s.pages.clear();
  s.w.liveTips.calls.clear();
}

/// The real one trips Riverpod's check for circles, which only debug builds
/// have, as soon as a tip page is removed.
/// The app leaves an account without a wait: it is off this device at once.
final _leavesAtOnce = leaveAccountProvider.overrideWith((ref) => (uid) async {
      await ref.read(accountsDirectoryProvider.notifier).remove(uid);
      return true;
    });

class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

typedef _Moved = ({
  StripeWorld w,
  StripeDevice tablet,
  String link,
  Completer<void> go,
  Future<bool> check,
});

/// How the account's database answers. Offline it takes a write and stays
/// silent; the app reads it back all the same.
class _Database {
  bool silent = false;

  /// Silent about the band's settings only, like its songs.
  bool silentSettings = false;
  bool refusesNames = false;

  FirebaseFirestore? firestore;

  /// The write of a new tip page it turns down: its `secret` or the `page`.
  String? refusesPage;

  /// Like the real one: it shows a change until it turns it down, and then what
  /// was there before.
  Future<void> takePage(String what, String path,
      Future<void> Function() write) async {
    if (refusesPage != what) return take(write());
    final doc = firestore!.doc(path);
    final before = (await doc.get()).data()!;
    await take(write());
    await doc.set(before);
    throw StateError('refused');
  }

  /// The names it was sent, by band.
  final sent = <String>[];
  final _waiting = <Completer<void>>[];

  Future<void> take(Future<void> write, {bool settings = false}) {
    if (!silent && !(settings && silentSettings)) return write;
    final answer = Completer<void>();
    _waiting.add(answer);
    return write.then((_) => answer.future);
  }

  bool get waits => _waiting.isNotEmpty;

  /// The server takes none of what it was sent.
  void refuse() {
    silentSettings = false;
    for (final waiting in _waiting) {
      waiting.completeError(StateError('refused'));
    }
    _waiting.clear();
  }

  /// The network is back.
  void answer() {
    silent = false;
    for (final waiting in _waiting) {
      waiting.complete();
    }
    _waiting.clear();
  }
}

class _Registry extends DeviceRegistry {
  _Registry(this._base, FirebaseFirestore db)
      : super(
            db: db,
            deviceId: 'phone',
            describe: () async =>
                const DeviceDescription(name: 'phone', platform: 'ios'));

  final _Database _base;

  @override
  Future<void> publishStripeKeys(String uid, Map<String, String> tails,
          {String? transfer}) =>
      _base.take(super.publishStripeKeys(uid, tails, transfer: transfer));
}

class _Repository extends FirestoreRepository {
  _Repository(this._base,
      {required super.uid,
      required super.db,
      required super.local,
      required super.resolveSecure,
      super.invoke,
      super.onChanged});

  final _Database _base;

  /// The real one tells changes the server has not taken yet from the rest.
  @override
  Future<StripeBand?> fetchStripeBand(String bandId,
          {bool confirmed = false}) async =>
      confirmed && _base.waits
          ? throw const StripeNetworkException('not confirmed')
          : super.fetchStripeBand(bandId);

  @override
  Future<void> upsertBandEntry(BandAccount band) {
    if (_base.refusesNames) return Future.error(StateError('refused'));
    _base.sent.add('${band.id}=${band.name}');
    return _base.take(super.upsertBandEntry(band));
  }

  @override
  Future<void> saveTipJar(String accountId, TipJar jar) =>
      _base.take(super.saveTipJar(accountId, jar));

  @override
  Future<void> clearTipJar(String accountId) =>
      _base.take(super.clearTipJar(accountId));

  @override
  Future<void> saveRelayJar(String accountId, RelayJar jar) =>
      _base.takePage('page', 'users/$uid/bands/$accountId',
          () => super.saveRelayJar(accountId, jar));

  @override
  Future<void> writeRelaySecret(String accountId, String secret) =>
      _base.takePage(
          'secret',
          'users/$uid/bands/$accountId/secrets/v1',
          () => super.writeRelaySecret(accountId, secret));

  @override
  Future<void> deleteRelaySecret(String accountId) =>
      _base.take(super.deleteRelaySecret(accountId));

  @override
  Future<void> clearRelayJar(String accountId) =>
      _base.take(super.clearRelayJar(accountId));

  @override
  Future<void> saveBandSettings(String accountId, BandSettings band) =>
      _base.take(super.saveBandSettings(accountId, band), settings: true);
}

typedef _Call = ({String name, Map<String, dynamic> args});

class _Scene {
  _Scene(this.w) {
    w.stripe.onRequest = (path) => _wait(path.contains('/')
        ? '${path.split('/').first}/old'
        : path);
    w.liveTips.before = _wait;
  }

  final StripeWorld w;
  late final StripeDevice phone;
  late final String oldLink;
  late final Map<String, dynamic> bandB;

  /// What the fan pages were told.
  final pages = <_Call>[];

  /// What fans see now, by page. A page that was deleted cannot be changed.
  final live = <String, Map<String, dynamic>>{
    'jar_${StripeWorld.band}': const {},
    'jar_acc_two': const {},
  };

  /// A call to the fan pages that the server refuses.
  String? failing;

  /// No call to the fan pages arrives.
  bool offline = false;

  Future<void> Function(String what)? onWait;
  String? stoppedAt;

  AccountDataRepository get repo => phone.container.read(accountDataRepositoryProvider);

  Future<void> _wait(String what) async => onWait?.call(what);

  Future<Map<String, dynamic>> page(
      String name, Map<String, dynamic> args) async {
    pages.add((name: name, args: args));
    await _wait(name);
    if (offline) throw http.ClientException('offline');
    if (name == failing) throw FakeFunctionsException('internal');
    final profile = args['profile'] as Map<String, dynamic>?;
    if (name != 'createJar') {
      final id = args['jarId'] as String;
      if (!live.containsKey(id)) throw FakeFunctionsException('not-found');
      if (name == 'deleteJar') live.remove(id);
      if (name == 'updateJarProfile') live[id] = profile!;
      return const {};
    }
    live['jar_new'] = profile!;
    return {
      'jarId': 'jar_new',
      'tipUrl': 'https://tip.live.tips/t/new',
      'secret': 'secret_new',
    };
  }
}

AccountSessions _twoAccounts() {
  var slots = {StripeWorld.uid: 'acct_slot_0', 'uid_b': 'acct_slot_1'};
  return AccountSessions(
    readSlots: () => slots,
    saveSlots: (next) async => slots = Map.of(next),
    openApp: (name) async => SessionHandles(
        auth: MockFirebaseAuth(
            signedIn: true,
            mockUser: MockUser(
                uid: name == 'acct_slot_0' ? StripeWorld.uid : 'uid_b',
                providerData: [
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
