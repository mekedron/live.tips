import 'dart:async';

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/data/stripe/stripe_connector.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/onboarding/connect_screen.dart';
import 'package:live_tips/features/settings/stripe_key_screen.dart';
import 'package:live_tips/features/stripe/stripe_leaving.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/l10n/en_strings.g.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Another key takes the place of the one a band has. The old links go off, or
/// the artist is told which ones still take money.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const band = StripeWorld.band;
  final oldKey = fakeKey('abcd');
  final newKey = fakeKey('wxyz');
  final cleanUp = find.text('Clean up in Stripe');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 60));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  const page = RelayJar(
      jarId: 'jar_1',
      tipUrl: 'https://tip.live.tips/t/1',
      artistName: 'Neon Foxes',
      currency: 'eur',
      revolutUsername: 'foxes',
      createdAtMs: 1);

  SongRequestSettings songs(String link) => SongRequestSettings(
          enabled: true,
          defaultPriceMinor: 500,
          currency: 'eur',
          methods: const [
            'stripe',
            'revolut'
          ],
          songs: [
            SongEntry(
              id: 'sng_1',
              title: 'Wonderwall',
              stripe: StripeSongLink(
                productId: 'prod_s',
                priceId: 'price_s',
                paymentLinkId: link,
                url: 'https://buy.stripe.com/$link',
                priceMinor: 500,
                title: 'Wonderwall',
                currency: 'eur',
              ),
            ),
          ]);

  Future<StripeDevice> start(StripeWorld w, _FanPage fans, LocalStore local,
      Map<String, String> stored) async {
    final secure = FakeSecureStore(stored);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(await secure.readApiKey(band)),
      initialRelaySecretProvider.overrideWithValue('secret'),
      stripeHttpClientProvider.overrideWithValue(w.stripe.client),
      relayClientProvider.overrideWithValue(
          RelayClient(
              auth: FakeRelayAuth(), invoke: fans.call, read: fans.read)),
    ]);
    addTearDown(container.dispose);
    container.listen(appStateProvider, (_, _) {});
    container.listen(stripeKeyProvider, (_, _) {});
    await pumpEventQueue();
    return StripeDevice(container, local, secure);
  }

  /// A band without an account, with a tip link, a song link and a fan page.
  /// [newKey] is of account [account]. [songAccount] is where the song's link
  /// was made.
  Future<_Scene> scene(WidgetTester tester,
      {String account = 'B', String songAccount = 'A'}) async {
    final w = StripeWorld()
      ..stripe.allow(oldKey)
      ..stripe.allow(newKey, account: account);
    final tip = w.stripe.addLink();
    final song = w.stripe.addLink(account: songAccount);
    final fans = _FanPage(w.stripe)
      ..links = {'tips': tip, 'sng_1': song};
    final device = (await tester.runAsync(() async {
      final local = await seededStore(accountId: band, bandName: 'Neon Foxes');
      await local.saveTipJar(band, w.jar(tip));
      await local.saveRelayJar(band, page);
      await local.saveBandSettings(band, BandSettings(songRequests: songs(song)));
      final secure = FakeSecureStore();
      await secure.writeApiKey(band, oldKey);
      await secure.writeRelaySecret(band, 'secret');
      return start(w, fans, local, secure.values);
    }))!;
    w.stripe.onRequest = (_) async => fans.look();
    return _Scene(w, fans, device, tip, song);
  }

  Future<void> show(WidgetTester tester, StripeDevice device) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: device.container,
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const StripeLeftoversHost(child: Scaffold()),
      ),
    ));
    await settle(tester);
  }

  Future<void> openKeyScreen(WidgetTester tester,
      [Widget screen = const StripeKeyScreen()]) async {
    unawaited(tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => screen)));
    await settle(tester);
  }

  Future<void> replace(WidgetTester tester, _Scene s,
      [Widget screen = const StripeKeyScreen()]) async {
    await show(tester, s.device);
    await openKeyScreen(tester, screen);
    await tester.enterText(find.byType(TextField).first, newKey);
    await tester.pump();
    await tester.tap(find.byType(LtPrimaryButton).last);
    await settle(tester);
  }

  Future<void> disconnect(WidgetTester tester, _Scene s) async {
    await show(tester, s.device);
    await openKeyScreen(tester);
    await tester.tap(find.byType(LtDangerButton));
    await settle(tester);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await settle(tester);
  }

  /// The app is closed and starts again.
  Future<void> restart(WidgetTester tester, _Scene s) async {
    await tester.pumpWidget(const SizedBox());
    s.device = (await tester.runAsync(() =>
        start(s.w, s.fans, s.device.local, s.device.secure.values)))!;
    await show(tester, s.device);
    await tester.runAsync(() => s.device.stripe.check());
    await settle(tester);
  }

  /// The band works with links of account B, and so does its fan page.
  void expectInB(_Scene s) {
    final app = s.device.app;
    final song = app.band.songRequests.songs.single.stripe;
    expect(s.accountOf(app.tipJar!.paymentLinkId), 'B');
    expect(song, isNotNull);
    expect(s.accountOf(song!.paymentLinkId), 'B');
    expect(s.fans.links,
        {'tips': app.tipJar!.paymentLinkId, 'sng_1': song.paymentLinkId});
    expect(s.linksOn, containsAll(s.fans.links.values));
    expect(s.device.secure.values.values, contains(newKey));
    expect(s.device.secure.values.values, isNot(contains(oldKey)));
  }

  void expectListed(_Scene s, {bool inDoubt = false}) {
    expect(
        inDoubt
            ? find.text(kEnStrings['stripe.warn.left_maybe_title']!)
            : cleanUp,
        findsOneWidget);
    expect(find.text('Tips — Neon Foxes'), findsOneWidget);
    expect(find.textContaining('Wonderwall'), findsOneWidget);
    expect({
      for (final kept in s.device.container.read(stripeLeftoversProvider))
        for (final link in kept.left.linkList) link.id,
    }, {s.tip, s.song});
  }

  group('without an account, a key of another Stripe account:', () {
    testWidgets('the band gets new links, and the old ones go off once no fan '
        'can meet them', (tester) async {
      final s = await scene(tester);
      await replace(tester, s);
      expect(find.byType(StripeKeyScreen), findsNothing);
      expectInB(s);
      expect(s.linksOn, hasLength(2));
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    for (final (what, fail) in <(String, void Function(_Scene))>[
      ('Stripe refuses the old key', (s) => s.w.stripe.keys.remove(oldKey)),
      (
        'Stripe does not answer the old key',
        (s) => s.w.stripe.onRequest = (_) async {
              if (s.w.stripe.requests.last.key == oldKey) {
                throw http.ClientException('offline');
              }
            }
      ),
    ]) {
      testWidgets('$what: the artist gets the list, until it is done',
          (tester) async {
        final s = await scene(tester);
        fail(s);
        await replace(tester, s);
        expectInB(s);
        expect(s.linksOn, containsAll([s.tip, s.song]));
        expectListed(s);

        await restart(tester, s);
        expectListed(s);
        expectInB(s);
        await tester.tap(find.text('Everything is done'));
        await settle(tester);
        await restart(tester, s);
        expect(cleanUp, findsNothing);
      });
    }

    testWidgets('the links that others have replaced go off, too',
        (tester) async {
      final s = await scene(tester);
      await tester.runAsync(() => s.noteReplaced([s.w.stripe.addLink()]));
      await replace(tester, s);
      expectInB(s);
      expect(s.linksOn, hasLength(2));
      expect(s.notes, isEmpty);
    });

    testWidgets('the fan page does not answer: the old links stay on, and the '
        'list comes when the page has the new ones', (tester) async {
      final s = await scene(tester);
      s.fans.offline = true;
      await replace(tester, s);
      expect(find.byType(StripeKeyScreen), findsNothing);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);

      await restart(tester, s);
      expect(cleanUp, findsNothing, reason: 'the page still shows them');
      s.fans.offline = false;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.fans.deadEnds, isEmpty);
    });

    testWidgets('the fan page does not answer for a day: the list comes all '
        'the same', (tester) async {
      final s = await scene(tester);
      s.fans.offline = true;
      await replace(tester, s);
      final kept = s.device.local.readStripeLeftovers().single;
      final json = kept.toJson();
      (json['unconfirmed'] as Map)['atMs'] = DateTime.now()
          .subtract(const Duration(days: 1, minutes: 1))
          .millisecondsSinceEpoch;
      await tester.runAsync(() =>
          s.device.local.keepStripeLeftovers(KeptLeftovers.fromJson(json)));
      await restart(tester, s);
      expectListed(s);
    });

    testWidgets('closed while the old links go off: the list is there, and the '
        'songs have new links', (tester) async {
      final s = await scene(tester);
      s.w.stripe.onRequest = (_) => s.w.stripe.requests.last.key == oldKey
          ? Completer<void>().future
          : Future.value();
      await replace(tester, s);
      expect(s.device.secure.values.values, contains(newKey));
      expect(s.device.local.readStripeLeftovers(), hasLength(1));
      expect(cleanUp, findsNothing);
      s.w.stripe.onRequest = null;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      // The call that hangs gives up on the test's clock.
      await tester.pump(const Duration(seconds: 31));
    });

    testWidgets('closed before the new key is saved: the band keeps its links, '
        'and nothing is listed', (tester) async {
      final s = await scene(tester);
      s.device.secure.beforeWrite = (_) => Completer<void>().future;
      await replace(tester, s);
      expect(s.device.local.readStripeLeftovers(), hasLength(1));
      await restart(tester, s);
      expect(s.device.app.tipJar!.paymentLinkId, s.tip);
      expect(s.device.app.band.songRequests.stripeLinkTargets.keys, [s.song]);
      expect(await s.device.secure.readApiKey(band), oldKey);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('the keychain refuses the new key: the band keeps its links, '
        'and nothing is listed', (tester) async {
      final s = await scene(tester);
      s.device.secure.beforeWrite = (_) => throw Exception('refused');
      await replace(tester, s);
      expect(find.byType(StripeKeyScreen), findsOneWidget);
      expect(s.device.app.tipJar!.paymentLinkId, s.tip);
      expect(s.linksOn, [s.tip, s.song]);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('a song that is getting its link with the old key ends up with '
        'one of the new account', (tester) async {
      final s = await scene(tester);
      final repo = s.device.container.read(accountDataRepositoryProvider);
      final app = s.device.container.read(appStateProvider.notifier);
      final gate = Completer<void>();
      await tester.runAsync(() async {
        await app.saveSongRequests(
            repo,
            band,
            songs(s.song).copyWith(songs: [
              songs(s.song).songs.single.copyWith(stripe: null),
            ]));
        s.w.stripe.onRequest = (path) =>
            path == 'prices' && s.w.stripe.requests.last.key == oldKey
                ? gate.future
                : Future.value();
        unawaited(s.device.stripe.followTipLink(repo, band));
        await pumpEventQueue(times: 200);
      });
      await replace(tester, s);
      gate.complete();
      await settle(tester);
      await settle(tester);
      expectInB(s);
      // The first song link: the test took it away before the start.
      expect(s.linksOn.difference({s.song}), s.fans.links.values.toSet());
      expect(cleanUp, findsNothing);
    });

    testWidgets('the fan page takes the tip link and not the songs: no list '
        'until it has them', (tester) async {
      final s = await scene(tester);
      s.fans.songsFail = true;
      await replace(tester, s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing);
      await restart(tester, s);
      expect(cleanUp, findsNothing);
      expect(s.fans.links['sng_1'], s.song);

      s.fans.songsFail = false;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.fans.deadEnds, isEmpty);
    });

    testWidgets('a fan page that is gone holds nothing up', (tester) async {
      final s = await scene(tester);
      s.fans.refuses = 'not-found';
      await replace(tester, s);
      expect(s.linksOn, isNot(contains(s.tip)));
      expect(s.linksOn, isNot(contains(s.song)));
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('no connection to the fan page, as an iPhone says it: the old '
        'links stay on, and the list waits', (tester) async {
      final s = await scene(tester);
      s.fans.refuses = 'unknown';
      s.w.stripe.keys.remove(oldKey);
      await replace(tester, s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing);
      await restart(tester, s);
      expect(cleanUp, findsNothing, reason: 'the page still shows them');

      s.fans.refuses = null;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.fans.deadEnds, isEmpty);
    });

    testWidgets('closed between the new key and the new link: the next start '
        'gives the band the link, and lists the old ones', (tester) async {
      final s = await scene(tester);
      // The key is saved, and then nothing more.
      final secure = s.device.secure;
      secure.beforeWrite = (base) {
        secure.values['${base}_$band'] = newKey;
        return Completer<void>().future;
      };
      await replace(tester, s);
      expect(s.device.secure.values.values, contains(newKey));
      expect(s.device.local.readTipJar(band)!.paymentLinkId, s.tip);

      // Stripe does not answer at the first start.
      s.w.stripe.onRequest = (_) => throw http.ClientException('offline');
      await restart(tester, s);
      expect(cleanUp, findsNothing);
      s.w.stripe.onRequest = null;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.linksOn, hasLength(4));
    });

    testWidgets('an account may use the old links, and the artist leaves the '
        'page: they stay on all the same', (tester) async {
      final s = await scene(tester);
      await tester.runAsync(
          () => s.device.local.noteStripeKeyBand(StripeWorld.uid, band));
      final hangs = Completer<void>();
      s.fans.hangs = hangs.future;
      await replace(tester, s);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle(tester);
      hangs.complete();
      await settle(tester);
      expect(s.linksOn, containsAll([s.tip, s.song]));
    });

    testWidgets('an account may use the old links: they stay on, and the list '
        'says why', (tester) async {
      final s = await scene(tester);
      await tester.runAsync(() async {
        await s.device.local.noteStripeKeyBand(StripeWorld.uid, band);
        // As the app does when it starts.
        await s.device.local.noteOldCopies();
      });
      await replace(tester, s);
      expectInB(s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expectListed(s, inDoubt: true);
    });
  });

  /// Its song still sells, and it has no tip link.
  Future<_Scene> withoutTip(WidgetTester tester, {String account = 'B'}) async {
    final s = await scene(tester, account: account);
    await tester.runAsync(() => s.device.local.clearTipJar(band));
    s.w.stripe.links.remove(s.tip);
    s.fans.links = {'sng_1': s.song};
    s.device = (await tester.runAsync(() =>
        start(s.w, s.fans, s.device.local, s.device.secure.values)))!;
    expect(s.device.app.tipJar, isNull);
    return s;
  }

  void expectSongListed() {
    expect(cleanUp, findsOneWidget);
    expect(find.text('Tips — Neon Foxes'), findsNothing);
    expect(find.textContaining('Wonderwall'), findsOneWidget);
  }

  group('without an account and without a tip link, a key of another Stripe '
      'account:', () {
    testWidgets('the song gets a new link, and the old one goes off',
        (tester) async {
      final s = await withoutTip(tester);
      await replace(tester, s);
      expect(find.byType(StripeKeyScreen), findsNothing);
      expectInB(s);
      expect(s.linksOn, isNot(contains(s.song)));
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('Stripe refuses the old key: the old link is in the list',
        (tester) async {
      final s = await withoutTip(tester);
      s.w.stripe.keys.remove(oldKey);
      await replace(tester, s);
      expectInB(s);
      expect(s.linksOn, contains(s.song));
      expectSongListed();
      await restart(tester, s);
      expectSongListed();
      expectInB(s);
    });

    testWidgets('the fan page does not answer: the old link stays on, and the '
        'list comes when the page has the new one', (tester) async {
      final s = await withoutTip(tester);
      s.fans.offline = true;
      await replace(tester, s);
      expect(s.linksOn, contains(s.song));
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);
      s.fans.offline = false;
      await restart(tester, s);
      expectInB(s);
      expectSongListed();
      expect(s.fans.deadEnds, isEmpty);
    });

    testWidgets('closed before the new key is saved: the song keeps its link, '
        'and nothing is listed', (tester) async {
      final s = await withoutTip(tester);
      s.device.secure.beforeWrite = (_) => Completer<void>().future;
      await replace(tester, s);
      expect(s.device.local.readStripeLeftovers(), hasLength(1));
      await restart(tester, s);
      expect(s.device.app.tipJar, isNull);
      expect(s.device.app.band.songRequests.stripeLinkTargets.keys, [s.song]);
      expect(await s.device.secure.readApiKey(band), oldKey);
      expect(s.linksOn, contains(s.song));
      expect(cleanUp, findsNothing);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('closed right after the new key is saved: the next start gives '
        'the band its new links', (tester) async {
      final s = await withoutTip(tester);
      s.device.secure.beforeWrite = (_) => Completer<void>().future;
      await replace(tester, s);
      expect(s.device.local.readStripeLeftovers(), hasLength(1));
      s.device.secure.values.updateAll(
          (_, value) => value == oldKey ? newKey : value);
      await restart(tester, s);
      expectInB(s);
      expectSongListed();
    });

    testWidgets('an account uses the old link: it stays on, and there is no '
        'list', (tester) async {
      final s = await withoutTip(tester);
      await tester.runAsync(() => s.device.local.noteAccountCopy(
          StripeWorld.uid, band,
          tipJar: null, links: [s.song], page: null, confirmed: true));
      await replace(tester, s);
      expectInB(s);
      expect(s.linksOn, contains(s.song));
      expect(cleanUp, findsNothing);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });
  });

  group('the new flow, without an account, a key of another Stripe account:', () {
    /// What the page "Cards" does once the artist has said yes to the change.
    Future<StripeConnectResult?> change(WidgetTester tester, _Scene s,
        {bool cutOff = false, String? key}) async {
      await show(tester, s.device);
      StripeConnectResult? result;
      final done = s.device.stripe
          .connectHere(key ?? newKey,
              draft: StripeDevice.draft, changeAccount: true)
          .then((r) => result = r);
      await settle(tester);
      if (!cutOff) await tester.runAsync(() => done);
      await settle(tester);
      return result;
    }

    testWidgets('the old links go off once no fan can meet them',
        (tester) async {
      final s = await scene(tester);
      final result = await change(tester, s);
      expect(result!.changedAccount, isTrue);
      expect(result.pageHasOldLink, isFalse);
      expectInB(s);
      expect(s.linksOn, hasLength(2));
      expect(s.fans.deadEnds, isEmpty);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('the fan page does not answer: the old links stay on until it '
        'has the new ones', (tester) async {
      final s = await scene(tester);
      s.fans.offline = true;
      final result = await change(tester, s);
      expect(result!.pageHasOldLink, isTrue);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing);
      await restart(tester, s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing, reason: 'the page still shows them');

      s.fans.offline = false;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.fans.deadEnds, isEmpty);
    });

    for (final (what, second) in [
      ('a second key of the new account', fakeKey('mnop')),
      ('the same new key again', newKey),
    ]) {
      testWidgets('$what, while the fan page does not answer: the list of the '
          'old links stays', (tester) async {
        final s = await scene(tester);
        s.w.stripe.allow(second, account: 'B');
        s.fans.offline = true;
        await change(tester, s);
        final again = await change(tester, s, key: second);
        expect(again!.changedAccount, isFalse);
        expect(again.pageHasOldLink, isTrue);
        expect(s.device.local.readStripeLeftovers(), hasLength(1));
        await restart(tester, s);
        expect(cleanUp, findsNothing, reason: 'the page still shows them');
        expect(s.linksOn, containsAll([s.tip, s.song]));

        s.fans.offline = false;
        await restart(tester, s);
        expect(await s.device.secure.readApiKey(band), second);
        expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
        expectListed(s);
        expect(s.fans.deadEnds, isEmpty);
      });

      testWidgets('$what, and the fan page answers again: it follows at once',
          (tester) async {
        final s = await scene(tester);
        s.w.stripe.allow(second, account: 'B');
        s.fans.offline = true;
        await change(tester, s);
        s.fans.offline = false;
        final again = await change(tester, s, key: second);
        expect(again!.pageHasOldLink, isFalse);
        expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
        expectListed(s);
        await restart(tester, s);
        expectListed(s);
      });
    }

    testWidgets('closed after the new key is saved, before the fan page has '
        'the new link: the old links stay on until it has', (tester) async {
      final s = await scene(tester);
      s.fans.hangs = Completer<void>().future;
      expect(await change(tester, s, cutOff: true), isNull);
      expect(s.device.secure.values.values, contains(newKey));
      expect(s.linksOn, containsAll([s.tip, s.song]));

      s.fans
        ..hangs = null
        ..offline = true;
      await restart(tester, s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expect(cleanUp, findsNothing);
      s.fans.offline = false;
      await restart(tester, s);
      expectInB(s);
      expectListed(s);
      expect(s.fans.deadEnds, isEmpty);
      // The call that hangs gives up on the test's clock.
      await tester.pump(const Duration(seconds: 31));
    });

    testWidgets('a fan page that is gone holds nothing up', (tester) async {
      final s = await scene(tester);
      s.fans.refuses = 'not-found';
      final result = await change(tester, s);
      expect(result!.pageHasOldLink, isFalse);
      expect(s.linksOn, isNot(contains(s.tip)));
      expect(s.linksOn, isNot(contains(s.song)));
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('of the same Stripe account: all links stay, also while the '
        'fan page does not answer', (tester) async {
      final s = await scene(tester, account: 'A');
      s.fans.offline = true;
      final result = await change(tester, s);
      expect(result!.changedAccount, isFalse);
      expect(result.pageHasOldLink, isFalse);
      expect(s.device.app.tipJar!.paymentLinkId, s.tip);
      expect(s.linksOn, {s.tip, s.song});
      expect(await s.device.secure.readApiKey(band), newKey);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    testWidgets('an account opens meanwhile: the list is not taken for one of '
        'that account', (tester) async {
      final s = await scene(tester);
      s.fans.offline = true;
      final data = s.device.container.read(accountDataRepositoryProvider);
      final cleanUp =
          (await tester.runAsync(() => s.device.stripe.cleanUpFor(band)))!;
      await tester.runAsync(() async {
        await s.w.addBand();
        final signedIn = await s.w.device(local: s.device.local);
        expect(signedIn.container.read(accountDataRepositoryProvider),
            isNot(data));
        await signedIn.container
            .read(stripeLeftoversProvider.notifier)
            .begin(StripeLeaving.disconnect, [cleanUp],
                newLink: s.w.jar(s.tip));
      });
      cleanUp.requests?.close();
      expect(s.device.local.readStripeLeftovers().single.uid, isNull);
    });
  });

  testWidgets('without an account and without a tip link, a key of the same '
      'Stripe account: the song keeps its link', (tester) async {
    final s = await withoutTip(tester, account: 'A');
    await replace(tester, s);
    final tip = s.device.app.tipJar!.paymentLinkId;
    expect(s.linksOn, {s.song, tip});
    expect(s.fans.links, {'tips': tip, 'sng_1': s.song});
    expect(cleanUp, findsNothing);
    expect(s.device.local.readStripeLeftovers(), isEmpty);
  });

  group('without an account and without a tip link, "Disconnect Stripe":', () {
    testWidgets('the song link goes off', (tester) async {
      final s = await withoutTip(tester);
      await disconnect(tester, s);
      expect(s.device.app.hasStripe, isFalse);
      expect(s.linksOn, isEmpty);
      expect(s.device.app.band.songRequests.stripeLinkTargets, isEmpty);
      expect(cleanUp, findsNothing);
    });

    testWidgets('Stripe refuses the key: the song link is in the list',
        (tester) async {
      final s = await withoutTip(tester);
      s.w.stripe.keys.remove(oldKey);
      await disconnect(tester, s);
      expect(s.device.app.hasStripe, isFalse);
      expectSongListed();
      expect(s.device.local.readStripeLeftovers().single.left.livemode, isFalse);
    });

    for (final leaving in [StripeLeaving.disconnect, StripeLeaving.profile]) {
      testWidgets('closed before anything was done (${leaving.name})',
          (tester) async {
        final s = await withoutTip(tester);
        await tester.runAsync(() async => s.device.container
            .read(stripeLeftoversProvider.notifier)
            .begin(leaving, [await s.device.stripe.cleanUpFor(band)]));
        expect(s.device.local.readStripeLeftovers(), hasLength(1));
        await restart(tester, s);
        final done = leaving == StripeLeaving.disconnect;
        expect(s.device.app.hasStripe, !done);
        expect(s.linksOn, done ? isEmpty : [s.song]);
        expect(cleanUp, findsNothing);
        expect(s.device.local.readStripeLeftovers(), isEmpty);
      });
    }
  });

  group('without an account, a key of the same Stripe account:', () {
    testWidgets('the song keeps its link, and only the old tip link goes off',
        (tester) async {
      final s = await scene(tester, account: 'A');
      await replace(tester, s);
      final tip = s.device.app.tipJar!.paymentLinkId;
      expect(tip, isNot(s.tip));
      expect(s.linksOn, {s.song, tip});
      expect(s.fans.links, {'tips': tip, 'sng_1': s.song});
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);
    });

    for (final (what, fail, mend) in <(
      String,
      void Function(_Scene),
      void Function(_Scene)
    )>[
      (
        'Stripe does not answer',
        (s) => s.w.stripe.onRequest = (path) async {
              if (path == 'payment_links/${s.tip}' &&
                  s.w.stripe.requests.last.method == 'POST') {
                throw http.ClientException('offline');
              }
            },
        (s) => s.w.stripe.onRequest = null,
      ),
      (
        'the fan page does not answer',
        (s) => s.fans.offline = true,
        (s) => s.fans.offline = false,
      ),
    ]) {
      testWidgets('$what: the old tip link goes off at the next start',
          (tester) async {
        final s = await scene(tester, account: 'A');
        fail(s);
        await replace(tester, s);
        expect(s.linksOn, contains(s.tip));
        mend(s);
        await restart(tester, s);
        expect(s.linksOn, {s.song, s.device.app.tipJar!.paymentLinkId});
        expect(cleanUp, findsNothing);
      });
    }
  });

  group('the first setup, for a band that lost its key:', () {
    Future<_Scene> restored(WidgetTester tester, String account) async {
      final s = await scene(tester, account: account);
      await tester.runAsync(() async {
        await s.device.secure.deleteApiKey(band);
        s.device =
            await start(s.w, s.fans, s.device.local, s.device.secure.values);
      });
      expect(s.device.app.apiKey, isNull);
      await replace(tester, s, const ConnectScreen());
      await settle(tester);
      return s;
    }

    testWidgets('a key of another Stripe account: the old links are listed',
        (tester) async {
      final s = await restored(tester, 'B');
      expectInB(s);
      expect(s.linksOn, containsAll([s.tip, s.song]));
      expectListed(s);
    });

    testWidgets('a key of the same one: the song keeps its link, and the old '
        'tip link goes off', (tester) async {
      final s = await restored(tester, 'A');
      final tip = s.device.app.tipJar!.paymentLinkId;
      expect(tip, isNot(s.tip));
      expect(s.linksOn, {s.song, tip});
      expect(s.fans.deadEnds, isEmpty);
      expect(cleanUp, findsNothing);
    });
  });

  testWidgets('a disconnect names a song link that the key cannot find',
      (tester) async {
    final s = await scene(tester, songAccount: 'C');
    await disconnect(tester, s);
    expect(s.device.app.hasStripe, isFalse);
    expect(s.linksOn, [s.song]);
    expect(cleanUp, findsOneWidget);
    final left = s.device.container.read(stripeLeftoversProvider).single.left;
    expect(left.linkList.map((link) => (link.id, link.song)),
        [(s.song, 'Wonderwall')]);
    await restart(tester, s);
    expect(cleanUp, findsOneWidget);
  });

  testWidgets('a cut-off disconnect is finished while the fan page hangs, and '
      'the artist connects again: the song gets a new link', (tester) async {
    final s = await scene(tester, account: 'A');
    await tester.runAsync(() async => s.device.container
        .read(stripeLeftoversProvider.notifier)
        .begin(StripeLeaving.disconnect,
            [await s.device.stripe.cleanUpFor(band)]));
    final hangs = Completer<void>();
    s.fans.hangs = hangs.future;
    await tester.pumpWidget(const SizedBox());
    s.device = (await tester.runAsync(() =>
        start(s.w, s.fans, s.device.local, s.device.secure.values)))!;
    await replace(tester, s);
    hangs.complete();
    await settle(tester);
    await settle(tester);
    final song = s.device.app.band.songRequests.songs.single.stripe;
    expect(song, isNotNull);
    expect(s.linksOn, {s.device.app.tipJar!.paymentLinkId, song!.paymentLinkId});
    expect(cleanUp, findsNothing);
  });

  group('signed in, a key of another Stripe account:', () {
    /// The band of an account, connected to account A with one song.
    Future<_Scene> account(
        {AccountSessions? sessions,
        bool withPage = true,
        bool password = true}) async {
      final w = StripeWorld()
        ..stripe.allow(oldKey)
        ..stripe.allow(newKey, account: 'B');
      await w.addBand();
      final fans = _FanPage(w.stripe);
      final phone = await w.device(sessions: sessions, also: [
        relayClientProvider.overrideWithValue(
            RelayClient(
              auth: FakeRelayAuth(), invoke: fans.call, read: fans.read)),
      ]);
      if (password) await phone.secure.writeRelaySecret(band, 'secret');
      fans
        ..owner = StripeWorld.uid
        ..caller =
            () => phone.container.read(authControllerProvider).user?.uid;
      final repo = phone.container.read(accountDataRepositoryProvider);
      await repo.saveRelayJar(band, page);
      await phone.container.read(appStateProvider.notifier).switchAccount(band);
      await phone.stripe.connect(oldKey, draft: StripeDevice.draft);
      final song = w.stripe.addLink();
      await phone.container
          .read(appStateProvider.notifier)
          .saveSongRequests(repo, band, songs(song));
      await phone.stripe.publishSongs(repo, band);
      await pumpEventQueue(times: 200);
      final tip = phone.app.tipJar!.paymentLinkId;
      expect(fans.links, {'tips': tip, 'sng_1': song});
      if (!withPage) {
        await repo.clearRelayJar(band);
        await pumpEventQueue(times: 50);
        expect(repo.readRelayJar(band), isNull);
      }
      w.stripe.onRequest = (_) async => fans.look();
      return _Scene(w, fans, phone, tip, song);
    }

    Future<void> moves(_Scene s) => s.device.stripe
        .connect(newKey, draft: StripeDevice.draft, changeAccount: true);

    test('the old links go off once no fan can meet them', () async {
      final s = await account();
      await moves(s);
      await pumpEventQueue(times: 300);
      expect(s.fans.deadEnds, isEmpty);
      expect(s.linksOn, hasLength(2));
      expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
    });

    for (final again in ['the next check', 'the same key again']) {
      test('the fan page does not answer: the old links stay on, and $again '
          'does the rest', () async {
        final s = await account();
        s.fans.offline = true;
        await expectLater(moves(s), throwsA(anything));
        await pumpEventQueue(times: 200);
        expect(s.linksOn, containsAll([s.tip, s.song]));
        expect(s.fans.deadEnds, isEmpty);

        s.fans.offline = false;
        again == 'the next check'
            ? expect(await s.device.stripe.check(), isTrue)
            : await moves(s);
        await pumpEventQueue(times: 300);
        expect(await s.device.key, newKey);
        expect(s.linksOn, hasLength(2));
        expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
        expect(s.fans.deadEnds, isEmpty);
        expect(s.device.local.readStripeLeftovers(), isEmpty);
      });
    }

    group('right after our server took the new account', () {
      /// Runs [then] once, before the fan page is told.
      void afterActivate(_Scene s, Future<void> Function() then) {
        var done = false;
        s.w.liveTips.after = (name) async {
          if (name != 'stripeHookActivate' || done) return;
          done = true;
          await then();
          await pumpEventQueue(times: 50);
        };
      }

      test('the sign-in ends: the old links stay on, and after a new sign-in '
          'the check does the rest', () async {
        final sessions = twoAccountSessions();
        await sessions.restore();
        final s = await account(sessions: sessions);
        final auth =
            sessions.sessionFor(StripeWorld.uid)!.auth as MockFirebaseAuth;
        afterActivate(s, auth.signOut);
        await expectLater(moves(s), throwsA(isA<StripeConnectException>()));
        await pumpEventQueue(times: 200);
        expect(s.device.container.read(accountDataRepositoryProvider),
            isNot(isA<FirestoreRepository>()));
        expect(s.linksOn, containsAll([s.tip, s.song]));
        expect(s.fans.links, {'tips': s.tip, 'sng_1': s.song});

        await auth.signInWithCustomToken('again');
        for (var i = 0;
            i < 100 &&
                !s.device.container.read(accountDataRepositoryProvider).isWarm;
            i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(await s.device.stripe.check(), isTrue);
        await pumpEventQueue(times: 300);
        expect(await s.device.key, newKey);
        expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
        expect(s.linksOn, s.fans.links.values.toSet());
        expect(s.fans.deadEnds, isEmpty);
      });

      test('another account opens: no fan meets a link that is off', () async {
        final sessions = twoAccountSessions();
        await sessions.restore();
        final s = await account(sessions: sessions);
        afterActivate(
            s,
            () => s.device.container
                .read(authControllerProvider.notifier)
                .openSaved('uid_b'));
        await expectLater(moves(s), throwsA(anything));
        await pumpEventQueue(times: 200);
        final open = s.device.container.read(accountDataRepositoryProvider);
        expect((open as FirestoreRepository).uid, 'uid_b');
        expect(s.fans.deadEnds, isEmpty);
        expect(s.linksOn, containsAll(s.fans.links.values));
      });
    });

    group('the password of the fan page cannot be read:', () {
      Future<_Scene> locked([AccountSessions? sessions]) async {
        final s = await account(sessions: sessions, password: false);
        expect(s.device.app.relaySecret, isNull);
        return s;
      }

      test('the page is told first, and the song gets its new link', () async {
        final s = await locked();
        await moves(s);
        await pumpEventQueue(times: 400);
        expect(await s.device.key, newKey);
        expect(s.fans.deadEnds, isEmpty);
        expect(s.fans.links.keys, ['tips', 'sng_1']);
        expect(s.fans.links.values.map(s.accountOf), ['B', 'B']);
        expect(s.linksOn, s.fans.links.values.toSet());
      });

      test('a page of somebody else holds nothing up', () async {
        final s = await locked();
        s.fans.owner = 'uid_other';
        await moves(s);
        await pumpEventQueue(times: 300);
        expect(await s.device.key, newKey);
        expect(s.linksOn, isNot(contains(s.tip)));
      });

      test('another account opens: the change stops', () async {
        final sessions = twoAccountSessions();
        await sessions.restore();
        final s = await locked(sessions);
        var done = false;
        s.w.liveTips.after = (name) async {
          if (name != 'stripeHookActivate' || done) return;
          done = true;
          await s.device.container
              .read(authControllerProvider.notifier)
              .openSaved('uid_b');
          await pumpEventQueue(times: 50);
        };
        await expectLater(moves(s), throwsA(anything));
        await pumpEventQueue(times: 200);
        expect(s.linksOn, containsAll([s.tip, s.song]));
        expect(s.fans.links, {'tips': s.tip, 'sng_1': s.song});
      });
    });

    test('a band without a fan page: the old links go off', () async {
      final s = await account(withPage: false);
      s.w.stripe.onRequest = null;
      await moves(s);
      await pumpEventQueue(times: 300);
      expect(await s.device.key, newKey);
      expect(s.linksOn, isNot(contains(s.tip)));
      expect(s.linksOn, isNot(contains(s.song)));
    });

    for (final code in ['not-found', 'permission-denied']) {
      test('a fan page that says $code holds nothing up', () async {
        final s = await account();
        s.fans.refuses = code;
        await moves(s);
        await pumpEventQueue(times: 200);
        expect(await s.device.key, newKey);
        expect(s.linksOn, isNot(contains(s.tip)));
      });
    }

    // An iPhone without a connection, and a session that can recover.
    for (final code in ['unknown', 'unauthenticated']) {
      test('a fan page call that ends with $code: the old links stay on, and '
          'the next check does the rest', () async {
        final s = await account();
        s.fans.refuses = code;
        await expectLater(moves(s), throwsA(anything));
        await pumpEventQueue(times: 200);
        expect(await s.device.key, oldKey);
        expect(s.linksOn, containsAll([s.tip, s.song]));

        s.fans.refuses = null;
        await s.device.stripe.check();
        await pumpEventQueue(times: 300);
        expect(await s.device.key, newKey);
        expect(s.linksOn, s.fans.links.values.toSet());
        expect(s.fans.deadEnds, isEmpty);
      });
    }

    group('the fan page does not answer, and then', () {
      /// The phone has moved the band to B, but still has the key of A.
      Future<(_Scene, StripeDevice)> stuck() async {
        final s = await account();
        s.fans.offline = true;
        await expectLater(moves(s), throwsA(anything));
        await pumpEventQueue(times: 200);
        final laptop = await s.w.device();
        await laptop.container
            .read(appStateProvider.notifier)
            .switchAccount(band);
        await pumpEventQueue(times: 200);
        return (s, laptop);
      }

      Future<void> looks(_Scene s) async {
        await pumpEventQueue(times: 200);
        s.fans.offline = false;
        await s.device.stripe.forgetDeletedBands();
        await s.device.stripe.check();
        await pumpEventQueue(times: 300);
      }

      Set<String> listed(_Scene s) => {
            for (final kept in s.device.local.readStripeLeftovers())
              for (final link in kept.left.linkList) link.id,
          };

      for (final withKey in [true, false]) {
        for (final refused in [true, false]) {
          test(
              'a laptop ${withKey ? 'with the new key' : 'without a key'} '
              'disconnects: the band stays disconnected, and the old links are '
              '${refused ? 'listed' : 'off'}', () async {
            final (s, laptop) = await stuck();
            if (withKey) {
              await laptop.stripe.connect(newKey, draft: StripeDevice.draft);
            }
            await laptop.stripe.disconnect(band);
            if (refused) s.w.stripe.keys.remove(oldKey);
            await looks(s);
            final server = (await s.w.bandDoc().get()).data()!;
            expect(server['stripeConnection'], isNull);
            expect(server['tipJar'], isNull);
            expect(s.linksOn, refused ? {s.tip, s.song} : isEmpty);
            expect(listed(s), refused ? {s.tip, s.song} : isEmpty);
          });
        }
      }

      for (final refused in [true, false]) {
        test(
            'a laptop deletes the profile: the old links are '
            '${refused ? 'listed' : 'off'}', () async {
          final (s, _) = await stuck();
          await s.w.bandDoc().delete();
          if (refused) s.w.stripe.keys.remove(oldKey);
          await looks(s);
          expect(s.linksOn.intersection({s.tip, s.song}),
              refused ? {s.tip, s.song} : isEmpty);
          expect(listed(s), refused ? {s.tip, s.song} : isEmpty);
          expect(await s.device.key, isNull);
        });
      }

      test('a laptop disconnects, and the artist connects on the phone before '
          'it looks: the old links are off', () async {
        final (s, laptop) = await stuck();
        await laptop.stripe.disconnect(band);
        await pumpEventQueue(times: 200);
        s.fans.offline = false;
        await moves(s);
        await pumpEventQueue(times: 300);
        expect(s.linksOn.intersection({s.tip, s.song}), isEmpty);
        expect(s.device.app.tipJar, isNotNull);
        expect(s.linksOn, contains(s.device.app.tipJar!.paymentLinkId));
      });

      test('a laptop sends the phone the new key: the old links are off',
          () async {
        final (s, _) = await stuck();
        s.fans.offline = false;
        await s.device.stripe.receive(band, newKey, transfer: 'tr_1');
        await pumpEventQueue(times: 300);
        expect(await s.device.key, newKey);
        expect(s.linksOn.intersection({s.tip, s.song}), isEmpty);
      });
    });

    test('the fan page does not answer, and then the artist disconnects: the '
        'old links are in the list', () async {
      final s = await account();
      s.fans.offline = true;
      await expectLater(moves(s), throwsA(anything));
      final kept = await s.device.stripe.disconnect(band);
      expect({
        for (final link in kept?.left.linkList ?? const <StripeLeftLink>[])
          link.id,
      }, containsAll([s.tip, s.song]));

      // They are not listed again once the artist has done it.
      await s.device.container
          .read(stripeLeftoversProvider.notifier)
          .read([kept!]);
      s.fans.offline = false;
      await s.device.stripe.check();
      await pumpEventQueue(times: 300);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
      await s.device.stripe.connect(newKey, draft: StripeDevice.draft);
      await pumpEventQueue(times: 300);
      expect(s.device.local.readStripeLeftovers(), isEmpty);
      expect(s.linksOn, contains(s.device.app.tipJar!.paymentLinkId));
    });
  });
}

class _Scene {
  _Scene(this.w, this.fans, this.device, this.tip, this.song);

  final StripeWorld w;
  final _FanPage fans;
  StripeDevice device;

  /// The links the band had at the start.
  final String tip;
  final String song;

  Set<String> get linksOn => {
        for (final MapEntry(:key, :value) in w.stripe.links.entries)
          if (value['active'] == true) key,
      };

  Object? accountOf(String link) => w.stripe.links[link]!['account'];

  List<String> get notes =>
      device.local.readStripeDeviceState(StripeWorld.band).replacedLinks;

  Future<void> noteReplaced(List<String> links) =>
      device.local.saveStripeDeviceState(
          StripeWorld.band,
          device.local
              .readStripeDeviceState(StripeWorld.band)
              .copyWith(replacedLinks: links));
}

/// What fans see now.
class _FanPage {
  _FanPage(this.stripe);

  final FakeStripe stripe;
  Map<String, String> links = {};
  bool offline = false;
  String? refuses;

  /// The account that owns the page. Without the secret the server takes a
  /// change only from it (functions `jars.ts`).
  String? owner;
  String? Function()? caller;

  /// Only the call with the songs fails.
  bool songsFail = false;
  Future<void>? hangs;

  /// Links that were off while the page showed them.
  final deadEnds = <String>{};

  void look() => deadEnds.addAll([
        for (final link in links.values)
          if (stripe.links[link]!['active'] != true) link,
      ]);

  static String _url(String link) => 'https://buy.stripe.com/$link';

  Future<Map<String, dynamic>?> read(String jarId) async {
    if (offline) throw http.ClientException('offline');
    return {
      'profile': {
        'currency': 'eur',
        'methods': {
          if (links['tips'] case final tip?) 'stripeUrl': _url(tip),
        },
      },
      'requestsConfig': {
        'enabled': true,
        'defaultPriceMinor': 500,
        'methods': ['stripe'],
        'songs': [
          for (final MapEntry(key: id, value: link) in links.entries)
            if (id != 'tips')
              {'id': id, 'title': id, 'stripeUrl': _url(link)},
        ],
      },
    };
  }

  static String? _id(Object? url) => (url as String?)?.split('/').last;

  Future<Map<String, dynamic>> call(
      String name, Map<String, dynamic> args) async {
    if (offline) throw http.ClientException('offline');
    if (refuses case final code?) throw FakeFunctionsException(code);
    if (args['secret'] == null && (owner == null || caller?.call() != owner)) {
      throw FakeFunctionsException('permission-denied');
    }
    await hangs;
    if (songsFail && args['config'] != null) {
      throw http.ClientException('offline');
    }
    if (args['profile'] case final Map profile) {
      final link = _id((profile['methods'] as Map)['stripeUrl']);
      links.remove('tips');
      links = {'tips': ?link, ...links};
    }
    if (args['config'] case final Map config) {
      links = {
        'tips': ?links['tips'],
        if (config['enabled'] == true)
          for (final song in config['songs'] as List)
            (song as Map)['id'] as String: ?_id(song['stripeUrl']),
      };
    }
    look();
    return const {};
  }
}
