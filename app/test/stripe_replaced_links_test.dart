import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/widgets/lt_ui.dart';

import 'helpers.dart';
import 'stripe_world.dart';

/// Another link takes the place of one that fans pay through. Whatever breaks
/// off or takes its time, nobody may meet a link that is off, or pay another
/// price than the one shown beside it, and no old link stays on for good.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> turns(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 40));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// A band in EUR with two songs for 5.00, by card and on its fan page.
  Future<_Scene> scene(WidgetTester tester) async {
    final s = _Scene();
    await tester.runAsync(s.start);
    return s;
  }

  Future<void> open(WidgetTester tester, _Scene s, Widget page) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 0.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: s.phone.container,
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

  /// Each change up to the tap that starts it.
  final changes = <String,
      Future<Future<void> Function()> Function(WidgetTester, _Scene)>{
    'a song price': (tester, s) async {
      await open(tester, s, const SongRequestsScreen());
      await tester.tap(find.byType(LtRow).at(1)); // the default price
      await turns(tester);
      await tester.enterText(find.byType(TextField).last, '9');
      return () => tester.tap(find.byType(LtPrimaryButton).last);
    },
    '"Done"': (tester, s) async {
      await open(tester, s, const JarSetupScreen(recreate: true));
      await tester.tap(find.byType(LtPrimaryButton));
      await turns(tester);
      return () => tester.tap(find.byType(LtPrimaryButton).last);
    },
    'a currency change': (tester, s) async => () async {
          s.phone.stripe
              .saveDetails(
                  name: 'Neon Foxes',
                  currency: 'nok',
                  thankYouMessage: 'Thanks')
              .then<void>((_) {}, onError: (Object e) {
            s.failure = e;
          });
        },
  };

  for (final MapEntry(key: what, value: prepare) in changes.entries) {
    testWidgets('$what: fans can pay at every moment, and then the old link is '
        'off', (tester) async {
      final s = await scene(tester);
      final before = s.linksOn;
      final act = await prepare(tester, s);
      s.begin();
      await act();
      await turns(tester);
      expect(s.waits, greaterThan(3));
      expect(s.deadEnds, isEmpty);
      expect(s.failure, isNull);
      s.expectFansCanPay('afterwards');
      expect(await tester.runAsync(s.linksInUse), s.linksOn);
      expect(s.linksOn, isNot(before));
      if (what != 'a currency change') expect(s.linksOn, hasLength(3));
      expect(s.notes, isEmpty);
    });

    for (final (how, breaks) in <(String, _Breaks)>[
      ('one call fails', _Breaks.once),
      ('one answer is lost', _Breaks.answer),
      ('the network goes', _Breaks.forGood),
    ]) {
      testWidgets('$what: $how at each step, and after a restart no unused link '
          'is on', (tester) async {
        var n = 1;
        for (;; n++) {
          final s = await scene(tester);
          final act = await prepare(tester, s);
          final shown = s.linksOn;
          s
            ..breaks = breaks
            ..breaksAt = n
            ..begin();
          await act();
          await turns(tester);
          if (s.waits < n) break;
          final at = 'broken at step $n (${s.brokeAt})';
          expect(s.deadEnds, isEmpty, reason: at);
          s.expectFansCanPay(at);
          final used = await tester.runAsync(s.linksInUse);
          expect(s.linksOn, containsAll(used!), reason: at);

          s.breaks = null;
          await tester.pumpWidget(const SizedBox());
          await tester.runAsync(s.restart);
          s.expectFansCanPay('$at, after a restart');
          final inUse = await tester.runAsync(s.linksInUse);
          expect(s.linksOn, containsAll(inUse!), reason: at);
          // Two that no note can know: Stripe's answer with the new link was
          // lost, and the link that "Done" had shown.
          final unknown = breaks == _Breaks.answer && s.brokeAt == 'payment_links' ||
              what == '"Done"';
          // Songs that went off with the currency keep their record until their
          // link is off, too.
          final known = [...inUse, ...s.requests.stripeLinkTargets.keys];
          expect(
              s.linksOn
                  .where((link) => !known.contains(link))
                  .where((link) =>
                      !unknown || shown.contains(link) && link != shown.last),
              isEmpty,
              reason: at);
          s.phone.container.dispose();
        }
        expect(n, greaterThan(4));
      });
    }

    testWidgets('$what: a sign-out is over at each step', (tester) async {
      var n = 1;
      for (;; n++) {
        final s = await scene(tester);
        final act = await prepare(tester, s);
        final here = Completer<void>(), go = Completer<void>();
        s.begin();
        s.hold = (wait) async {
          if (wait != n) return;
          here.complete();
          await go.future;
        };
        await act();
        await turns(tester);
        if (!here.isCompleted) break;
        final at = 'at step $n (${s.lastWait})';
        await tester.runAsync(() => s.phone.stripe
            .leaveAccount(StripeWorld.uid, deleted: false));
        s.signedOut = true;
        await turns(tester);
        go.complete();
        await turns(tester);
        expect(s.deadEnds, isEmpty, reason: at);
        s.expectFansCanPay(at);
        final used = await tester.runAsync(s.linksInUse);
        expect(s.linksOn, containsAll(used!), reason: at);
        expect(tester.takeException(), isNull);
        s.phone.container.dispose();
      }
      expect(n, greaterThan(4));
    });
  }

  testWidgets('a deleted song: its link goes off after the fan page has let it '
      'go, also after a restart', (tester) async {
    final s = await scene(tester);
    final gone = s.requests.songs.first.stripe!.paymentLinkId;
    s.pageFails = true;
    await tester.runAsync(() async {
      await s.sell(s.requests.copyWith(songs: [s.requests.songs.last]));
    });
    s.expectFansCanPay('the page still has it');
    expect(s.linksOn, contains(gone));
    s.pageFails = false;
    await tester.runAsync(s.restart);
    expect(s.linksOn, isNot(contains(gone)));
    expect(s.linksOn, hasLength(2));
    expect(s.notes, isEmpty);
  });

  testWidgets('a new song link fails for now: the page has no card button '
      'beside the new price, and the old link stays on', (tester) async {
    final s = await scene(tester);
    final old = s.linksOn;
    s.w.stripe.refusesChanges = 500;
    await tester.runAsync(() => s.sell(s.requests.copyWith(defaultPriceMinor: 900)));
    expect(s.page.songs.values, everyElement((price: 900, link: null)));
    expect(s.linksOn, old);
    // The next save has them.
    s.w.stripe.refusesChanges = null;
    await tester.runAsync(() => s.sell(s.requests));
    s.expectFansCanPay('with new links');
    expect([for (final song in s.page.songs.values) song.link],
        everyElement(isNotNull));
    expect(s.linksOn, hasLength(3));
    expect(s.linksOn.toSet().intersection(old.toSet()), hasLength(1));
  });

  testWidgets('no new song link can come: the old one goes off',
      (tester) async {
    for (final cap in [true, false]) {
      final s = await scene(tester);
      final tipLink = s.phone.app.tipJar!.paymentLinkId;
      cap
          ? s.w.liveTips.before = (name) async {
              if (name == 'stripeLinksSync') throw hookRefusal('song-link-cap');
            }
          : s.w.stripe.lowestPrice = 1000;
      await tester
          .runAsync(() => s.sell(s.requests.copyWith(defaultPriceMinor: 900)));
      s.expectFansCanPay('cap: $cap');
      expect(s.linksOn, [tipLink], reason: 'cap: $cap');
      expect(s.requests.songs.map((song) => song.stripe), [null, null]);
      s.phone.container.dispose();
    }
  });

  testWidgets('an old tip link of a change that broke off goes off, whatever '
      'the page has by then', (tester) async {
    final s = await scene(tester);
    final old = s.phone.app.tipJar!.paymentLinkId;
    s.pageFailsAt = 'updateJarProfile';
    await tester.runAsync(() async {
      await expectLater(s.save('nok'), throwsA(anything));
      await pumpEventQueue(times: 200);
    });
    s.expectFansCanPay('the page has the old one');
    expect(s.linksOn, contains(old));
    s.pageFailsAt = null;
    await tester.runAsync(s.restart);
    s.expectFansCanPay('after a restart');
    expect(s.linksOn, isNot(contains(old)));
    expect(s.linksOn, contains(s.phone.app.tipJar!.paymentLinkId));
    expect(s.notes, isEmpty);
  });

  testWidgets('without an account: the old tip link goes off after a restart, '
      'too', (tester) async {
    final w = StripeWorld()..stripe.allow(_Scene.key);
    final page = _FanPage();
    var offline = false;
    final secure = FakeSecureStore();
    late LocalStore local;
    final old = w.stripe.addLink();
    Future<ProviderContainer> start() async {
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(secure),
        initialApiKeyProvider.overrideWithValue(_Scene.key),
        initialRelaySecretProvider.overrideWithValue('secret'),
        stripeHttpClientProvider.overrideWithValue(w.stripe.client),
        relayClientProvider.overrideWithValue(RelayClient(
            auth: FakeRelayAuth(),
            invoke: (name, args) async {
              if (offline) throw http.ClientException('offline');
              page.take(name, args);
              return const {};
            })),
      ]);
      container.listen(appStateProvider, (_, _) {});
      await pumpEventQueue();
      return container;
    }

    await tester.runAsync(() async {
      local = await seededStore(accountId: 'acc_a', bandName: 'A');
      await local.saveTipJar('acc_a', w.jar(old));
      await local.saveRelayJar(
          'acc_a',
          const RelayJar(
              jarId: 'jar_1',
              tipUrl: 'https://tip.live.tips/t/1',
              artistName: 'A',
              currency: 'eur',
              revolutUsername: 'a',
              createdAtMs: 1));
      await secure.writeRelaySecret('acc_a', 'secret');
      await secure.writeApiKey('acc_a', _Scene.key);
      final container = await start();
      final keys = container.read(stripeKeyProvider.notifier);
      final repo = container.read(accountDataRepositoryProvider);
      final requests = container.read(stripeRequestsFactoryProvider)()!;
      final jar = await requests.createTipJar(
          currency: 'eur', displayName: 'A', thankYouMessage: 'T');
      offline = true;
      final done = await keys.giveTipLink(requests, repo, 'acc_a', jar,
          replaces: local.readTipJar('acc_a'));
      expect(await done.given, isTrue);
      await pumpEventQueue();
      done.requests!.close();
      bool on(String link) => w.stripe.links[link]!['active'] as bool;
      expect([on(old), on(jar.paymentLinkId)], [true, true]);
      container.dispose();

      offline = false;
      final again = await start();
      await again.read(stripeKeyProvider.notifier).check();
      await pumpEventQueue();
      expect(page.tipLink, jar.paymentLinkId);
      expect([on(old), on(jar.paymentLinkId)], [false, true]);
      again.dispose();
    });
  });

  testWidgets('a disconnect takes the old links along', (tester) async {
    final s = await scene(tester);
    s.w.stripe.lost = null;
    s.pageFails = true;
    await tester.runAsync(
        () => s.sell(s.requests.copyWith(defaultPriceMinor: 900)));
    expect(s.linksOn, hasLength(5), reason: 'the page has the old ones');
    s.pageFails = false;
    await tester.runAsync(() async {
      await s.phone.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue(times: 200);
    });
    expect(s.linksOn, isEmpty);
  });
}

enum _Breaks { once, answer, forGood }

class _Scene {
  final w = StripeWorld();
  late StripeDevice phone;
  final page = _FanPage();
  static final key = fakeKey('abcd');

  _Breaks? breaks;
  int breaksAt = 0;
  int waits = 0;
  String? lastWait, brokeAt;
  bool pageFails = false;
  String? pageFailsAt;
  bool signedOut = false;

  /// Why the currency change broke off.
  Object? failure;

  Future<void> Function(int wait)? hold;

  AccountDataRepository get repo =>
      phone.container.read(accountDataRepositoryProvider);
  SongRequestSettings get requests => phone.app.band.songRequests;
  List<String> get notes =>
      phone.local.readStripeDeviceState(StripeWorld.band).replacedLinks;

  List<String> get linksOn => [
        for (final MapEntry(:key, :value) in w.stripe.links.entries)
          if (value['active'] == true) key,
      ];

  Future<void> _device({StripeDevice? restarts}) async {
    phone = await w.device(restarts: restarts, also: [
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: _callPage)),
      relayLinkNoticeProvider.overrideWith(_NoNotice.new),
      // Off this device at once.
      leaveAccountProvider.overrideWith((ref) => (uid) async {
            await ref.read(accountsDirectoryProvider.notifier).remove(uid);
            return true;
          }),
    ]);
  }

  Future<void> start() async {
    w.stripe.allow(key);
    await w.addBand();
    await _device();
    await phone.secure.writeRelaySecret(StripeWorld.band, 'secret');
    await repo.saveRelayJar(
        StripeWorld.band,
        const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://tip.live.tips/t/1',
            artistName: 'Neon Foxes',
            currency: 'eur',
            revolutUsername: 'foxes',
            createdAtMs: 1));
    await phone.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await sell(const SongRequestSettings(
        enabled: true,
        defaultPriceMinor: 500,
        currency: 'eur',
        methods: ['stripe', 'revolut'],
        songs: [
          SongEntry(id: 'sng_a', title: 'Blackbird'),
          SongEntry(id: 'sng_b', title: 'Yesterday'),
        ]));
    expect(linksOn, hasLength(3));
    expect(page.songs, hasLength(2));
    expectFansCanPay('at the start');
    w.stripe.onRequest = (path) => _wait(path);
    w.liveTips
      ..before = _wait
      ..after = _answer;
  }

  /// The change under test comes now.
  void begin() {
    waits = 0;
    deadEnds.clear();
  }

  /// The app is closed and opened again.
  Future<void> restart() async {
    await _device(restarts: phone);
    await phone.stripe.check();
    await pumpEventQueue(times: 400);
  }

  Future<void> save(String currency) async {
    await phone.stripe.saveDetails(
        name: 'Neon Foxes', currency: currency, thankYouMessage: 'Thanks');
    await pumpEventQueue(times: 200);
  }

  /// What the page "Song requests" does with [next].
  Future<void> sell(SongRequestSettings next) async {
    await phone.saveSongs(next);
    try {
      await phone.stripe.publishSongs(repo, StripeWorld.band);
    } catch (_) {
      expect(pageFails, isTrue);
    }
    await pumpEventQueue(times: 200);
  }

  Future<void> _wait(String what) async {
    final wait = ++waits;
    lastWait = what;
    deadEnds.addAll([for (final wrong in _deadEnds()) 'before $what: $wrong']);
    await hold?.call(wait);
    if (signedOut && what == 'stripeLinksSync') throw hookRefusal('signed-out');
    if (breaks == null || wait < breaksAt) return;
    if (wait == breaksAt) brokeAt = what;
    if (breaks == _Breaks.forGood ||
        breaks == _Breaks.once && wait == breaksAt) {
      throw http.ClientException('offline');
    }
  }

  /// The answer to the call that was under way as the last one.
  Future<void> _answer(String what) async {
    if (breaks == _Breaks.answer && waits == breaksAt) {
      throw http.ClientException('connection closed');
    }
  }

  Future<Map<String, dynamic>> _callPage(
      String name, Map<String, dynamic> args) async {
    if (pageFails || pageFailsAt == name) throw http.ClientException('offline');
    await _wait(name);
    page.take(name, args);
    await _answer(name);
    return const {};
  }

  /// What fans can get to: what the band sells by the account's database, and
  /// what its page shows.
  Future<List<String>> linksInUse() async {
    final band = await w.bandData();
    final songs = SongRequestSettings.fromJson(
        (band['bandSettings'] as Map)['songRequests'] as Map<String, dynamic>);
    final used = {
      (band['tipJar'] as Map)['paymentLinkId'] as String,
      // Songs that are off have none that anybody sees.
      if (songs.enabled) ...songs.stripeLinkTargets.keys,
      ?page.tipLink,
      for (final song in page.songs.values) ?song.link,
    };
    return [
      for (final link in w.stripe.links.keys)
        if (used.contains(link)) link,
    ];
  }

  void expectFansCanPay(String at) => expect(_deadEnds(), isEmpty, reason: at);

  /// The card buttons of the page that do not work, or charge another price.
  List<String> _deadEnds() => [
        if (!linksOn.contains(page.tipLink)) 'tips: ${page.tipLink} is off',
        for (final MapEntry(key: id, value: (:price, :link))
            in page.songs.entries)
          if (link != null) ...[
            if (!linksOn.contains(link)) '$id: $link is off',
            if (w.stripe.links[link]!['amount'] != price)
              '$id: $link does not charge $price',
            if (w.stripe.links[link]!['currency'] != page.currency)
              '$id: $link is not in ${page.currency}',
          ],
      ];

  /// What was wrong while a request was on its way.
  final deadEnds = <String>[];
}

/// What fans see now.
class _FanPage {
  String? tipLink;
  String? currency;
  Map<String, ({int price, String? link})> songs = {};

  static String? _id(Object? url) => (url as String?)?.split('/').last;

  void take(String name, Map<String, dynamic> args) {
    if (args['profile'] case final Map profile) {
      currency = profile['currency'] as String;
      tipLink = _id((profile['methods'] as Map)['stripeUrl']);
    }
    if (args['config'] case final Map config) {
      songs = {
        if (config['enabled'] == true)
          for (final song in config['songs'] as List)
            (song as Map)['id'] as String: (
              price: song['priceMinor'] as int? ??
                  config['defaultPriceMinor'] as int,
              link: _id(song['stripeUrl']),
            ),
      };
    }
  }
}

class _NoNotice extends RelayLinkNoticeNotifier {
  @override
  String? build() => null;

  @override
  void refresh() {}
}
