import 'dart:async';
import 'dart:math';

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
import 'package:live_tips/domain/stripe_leftovers.dart';
import 'package:live_tips/features/settings/song_requests_screen.dart';
import 'package:live_tips/features/setup/jar_setup_screen.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';
import 'package:live_tips/state/stripe_leftovers.dart';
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

  group('two changes in a row', () {
    /// Four songs, and the fan page has their links.
    Future<_Scene> four() async {
      final s = _Scene();
      await s.start();
      await s.sell(s.requests.copyWith(songs: [
        ...s.requests.songs,
        const SongEntry(id: 'sng_c', title: 'Creep'),
        const SongEntry(id: 'sng_d', title: 'Dreams'),
      ]));
      expect(s.linksOn, hasLength(5));
      return s;
    }

    for (final fails in [false, true]) {
      test('the second price comes while the page gets the first'
          '${fails ? ', and the page does not get it' : ''}: every button '
          'works', () async {
        final s = await four();
        Future<void>? second;
        s.begin();
        s.hold = (_) async {
          if (s.lastWait != 'setJarRequests' || second != null) return;
          second = () async {
            await s.phone.saveSongs(s.requests.copyWith(defaultPriceMinor: 700));
            s.pageFails = fails;
            await s.publish(s.phone);
          }();
          await pumpEventQueue(times: 5);
        };
        await s.phone.saveSongs(s.requests.copyWith(defaultPriceMinor: 900));
        await s.publish(s.phone);
        await second;
        await pumpEventQueue(times: 500);
        expect(s.deadEnds, isEmpty);
        s.expectFansCanPay('after both');
        expect(s.page.songs.values.map((song) => song.price),
            everyElement(fails ? 900 : 700));

        s.pageFails = false;
        await s.restart();
        s.expectFansCanPay('after a restart');
        expect(s.page.songs.values.map((song) => song.price),
            everyElement(700));
        expect(s.linksOn, hasLength(5));
        expect(await s.linksInUse(), s.linksOn);
        expect(s.notes, isEmpty);
      });
    }

    test('two devices at the same moment: every button works', () async {
      for (var seed = 0; seed < 40; seed++) {
        final random = Random(seed);
        final s = await four();
        final tablet = await s.other('tablet');
        s.hold = (_) => pumpEventQueue(times: random.nextInt(25));
        s.begin();
        await Future.wait([
          for (final (device, price) in [(s.phone, 900), (tablet, 700)])
            () async {
              if (device == tablet) {
                await pumpEventQueue(times: random.nextInt(400));
              }
              await device.saveSongs(device.app.band.songRequests
                  .copyWith(defaultPriceMinor: price));
              await s.publish(device);
            }(),
        ]);
        await pumpEventQueue(times: 1500);
        s.expectFansCanPay('seed $seed');
        expect(s.linksOn, containsAll(await s.linksInUse()),
            reason: 'seed $seed');
        tablet.container.dispose();
        s.phone.container.dispose();
      }
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('a link replaced while others go off waits for the page', () async {
      final s = await four();
      s.pageFails = true;
      await s.sell(s.requests.copyWith(defaultPriceMinor: 900));
      s.pageFails = false;
      Future<void>? second;
      s.begin();
      // The app starts again, tells the page and switches the first one off.
      s.hold = (_) async {
        if (second != null || !s.switchesOff) return;
        second = () async {
          await s.phone.saveSongs(s.requests.copyWith(defaultPriceMinor: 700));
          s.pageFails = true;
          await s.publish(s.phone);
        }();
      };
      await s.restart();
      await second;
      await pumpEventQueue(times: 500);
      expect(second, isNotNull);
      expect(s.deadEnds, isEmpty);
      s.expectFansCanPay('the page has the links from before');
    });
  });

  group('Stripe does not answer the switch-off', () {
    /// How often a change of the fan page asks Stripe to switch a link off.
    Future<int> asked(_Scene s) async {
      s.w.stripe.requests.clear();
      await s.phone.stripe
          .changeTipPage(s.repo, StripeWorld.band, (_, _, _) async {});
      await pumpEventQueue(times: 200);
      return s.w.stripe.requests
          .where((request) =>
              request.method == 'POST' &&
              request.path.startsWith('payment_links/'))
          .length;
    }

    Future<_Scene> silent({Duration? pause}) async {
      final s = _Scene()..pause = pause;
      await s.start();
      s.hold = (_) async {
        if (s.switchesOff) throw http.ClientException('no answer');
      };
      await s.sell(s.requests.copyWith(defaultPriceMinor: 900));
      expect(s.linksOn, hasLength(5));
      expect(s.notes, hasLength(2));
      return s;
    }

    test('later changes do not wait for it, and the next start tries again',
        () async {
      final s = await silent();
      expect(await asked(s), 0);
      expect(await asked(s), 0);
      s.hold = null;
      expect(await asked(s), 0);
      s.expectFansCanPay('in the pause');
      await s.restart();
      expect(s.linksOn, hasLength(3));
      expect(s.notes, isEmpty);
    });

    test('after the pause a change tries again', () async {
      final s = await silent(pause: Duration.zero);
      expect(await asked(s), 1);
      s.hold = null;
      expect(await asked(s), 2);
      expect(s.linksOn, hasLength(3));
      expect(s.notes, isEmpty);
    });
  });

  group('old links are still noted', () {
    Future<Set<String>> bandLinks(_Scene s) async {
      final band = await s.w.bandData();
      return {
        (band['tipJar'] as Map)['paymentLinkId'] as String,
        ...SongRequestSettings.fromJson((band['bandSettings']
                as Map)['songRequests'] as Map<String, dynamic>)
            .stripeLinkTargets
            .keys,
      };
    }

    /// Two songs whose old links the page still shows.
    Future<(_Scene, Set<String>)> noted() async {
      final s = _Scene();
      await s.start();
      s.pageFails = true;
      await s.sell(s.requests.copyWith(defaultPriceMinor: 900));
      s.pageFails = false;
      expect(s.linksOn, hasLength(5));
      final old = s.notes.toSet().difference(await bandLinks(s));
      expect(old, hasLength(2));
      return (s, old);
    }

    test('a disconnect that another device overtakes switches the band\'s links '
        'on again, and not the old ones', () async {
      final (s, old) = await noted();
      final laptop = await s.other('laptop');
      s.w.liveTips.before = (name) async {
        if (name != 'stripeDisconnect') return;
        s.w.liveTips.before = null;
        expect(s.linksOn, isEmpty);
        await laptop.stripe.connect(_Scene.key, draft: StripeDevice.draft);
      };
      await expectLater(
          s.phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
      await pumpEventQueue(times: 200);
      expect(s.linksOn.toSet(), await bandLinks(s));
      expect(s.linksOn, hasLength(3));

      await s.restart();
      expect(s.linksOn.toSet(), await bandLinks(s));
      expect(s.linksOn.toSet().intersection(old), isEmpty);
      s.expectFansCanPay('after a restart');
      expect(s.notes, isEmpty);
    });

    for (final during in [true, false]) {
      test('a disconnect that stops before the old links, and then the band is '
          'disconnected elsewhere ${during ? 'while' : 'after'} the phone '
          'switches its links on again: no link stays on', () async {
        final (s, old) = await noted();
        final laptop = await s.other('laptop');
        final stripe = s.w.stripe;
        // After the tip link and before the rest.
        stripe.onWrite = () async {
          stripe.onWrite = null;
          await laptop.stripe.connect(_Scene.key, draft: StripeDevice.draft);
          stripe.offline = true;
        };
        await expectLater(
            s.phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
        await pumpEventQueue(times: 200);
        expect(s.linksOn, containsAll(old));

        stripe
          ..offline = false
          ..onWrite = () async {
            stripe.onWrite = null;
            during
                ? await laptop.stripe.disconnect(StripeWorld.band)
                : stripe.offline = true;
          };
        await s.phone.stripe.settleLeftovers(ask: true);
        await pumpEventQueue(times: 200);
        if (!during) {
          expect(s.linksOn, containsAll(old));
          stripe.offline = false;
          await laptop.stripe.disconnect(StripeWorld.band);
          await s.phone.stripe.settleLeftovers(ask: true);
          await pumpEventQueue(times: 200);
        }
        expect(s.linksOn, isEmpty);
        expect(s.phone.local.readStripeLeftovers(), isEmpty);
      });
    }

    /// What the app does when it hears of a change of the band.
    Future<void> hears(_Scene s) async {
      final app = s.phone.app;
      s.phone.stripe.connectionSeen(app.stripeConnection?.connectionId,
          app.tipJar?.paymentLinkId, app.band.songRequests.stripeLinkTargets.keys);
      await pumpEventQueue(times: 400);
    }

    /// Old links that Stripe did not switch off just now, and a laptop with the
    /// key that knows nothing of them.
    Future<(_Scene, Set<String>, StripeDevice)> silent() async {
      final s = _Scene();
      await s.start();
      s.hold = (_) async {
        if (s.switchesOff) throw http.ClientException('no answer');
      };
      await s.sell(s.requests.copyWith(defaultPriceMinor: 900));
      s.hold = null;
      expect(s.linksOn, hasLength(5));
      return (s, s.notes.toSet(), await s.other('laptop'));
    }

    Future<void> disconnects(StripeDevice device) async {
      await device.stripe.disconnect(StripeWorld.band);
      await pumpEventQueue(times: 200);
    }

    List<KeptLeftovers> lists(_Scene s) =>
        s.phone.container.read(stripeLeftoversProvider);

    void expectList(_Scene s, Set<String> old) {
      final left = lists(s).single.left;
      expect(left.linkList.map((link) => link.id).toSet(), old);
      expect((left.webhook, left.bandName), (null, 'Neon Foxes'));
      expect(s.linksOn.toSet(), old);
      expect(s.notes, isEmpty);
    }

    for (final restarts in [false, true]) {
      test('another device disconnects the band: they go off '
          '${restarts ? 'at the next start' : 'as soon as this one hears of it'}',
          () async {
        final (s, old, laptop) = await silent();
        await disconnects(laptop);
        expect(s.linksOn.toSet(), old);
        restarts ? await s.restart() : await hears(s);
        expect(s.linksOn, isEmpty);
        expect(s.notes, isEmpty);
        expect(lists(s), isEmpty);
        expect(await s.phone.key, _Scene.key);
      });

      test('a disconnect was undone, and then another device disconnects for '
          'real: they go off ${restarts ? 'at the next start' : 'at once'}',
          () async {
        final (s, old, laptop) = await silent();
        final stripe = s.w.stripe;
        stripe.onWrite = () async {
          stripe.onWrite = null;
          await laptop.stripe.connect(_Scene.key, draft: StripeDevice.draft);
          stripe.offline = true;
        };
        await expectLater(
            s.phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
        stripe.offline = false;
        await s.phone.stripe.settleLeftovers(ask: true);
        expect(s.linksOn, containsAll(await bandLinks(s)));
        expect(s.linksOn, containsAll(old));

        await disconnects(laptop);
        restarts ? await s.restart() : await hears(s);
        expect(s.linksOn, isEmpty);
        expect(s.notes, isEmpty);
        expect(lists(s), isEmpty);
      });
    }

    for (final (what, spoil) in <(String, Future<void> Function(_Scene))>[
      ('is refused', (s) async => s.w.stripe.keys.remove(_Scene.key)),
      ('may not change links', (s) async => s.w.stripe
          .allow(_Scene.key, denied: {'payment_links:write'})),
      ('is gone', (s) => s.phone.secure.deleteDeviceKey(StripeWorld.band)),
      ('is of another Stripe account', (s) async =>
          s.w.stripe.allow(_Scene.key, account: 'B')),
    ]) {
      test('another device disconnects the band, and the key here $what: the '
          'artist gets the list, once', () async {
        final (s, old, laptop) = await silent();
        await disconnects(laptop);
        await spoil(s);
        await hears(s);
        expectList(s, old);
        await s.restart();
        expectList(s, old);
        await s.phone.container
            .read(stripeLeftoversProvider.notifier)
            .read(lists(s));
        await s.restart();
        expect(lists(s), isEmpty);
      });
    }

    test('the key here was refused, and then another device disconnects the '
        'band with its own: the artist gets the list', () async {
      final (s, old, laptop) = await silent();
      final other = fakeKey('wxyz');
      s.w.stripe
        ..allow(other)
        ..keys.remove(_Scene.key);
      await laptop.secure.writeDeviceKey(StripeWorld.band, other);
      await laptop.container.read(appStateProvider.notifier).refreshStripe();
      await s.phone.stripe.check();
      expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
      await disconnects(laptop);
      expect(s.linksOn.toSet(), old);
      await hears(s);
      expectList(s, old);
    });

    test('another device disconnects the band while Stripe cannot be reached: '
        'the next start tries again', () async {
      final (s, old, laptop) = await silent();
      await disconnects(laptop);
      s.w.stripe.offline = true;
      await hears(s);
      expect(s.notes.toSet(), old);
      expect(lists(s), isEmpty);
      s.w.stripe.offline = false;
      await s.restart();
      expect(s.linksOn, isEmpty);
      expect(s.notes, isEmpty);
    });

    test('the band is connected again before this device looks: the usual '
        'rules', () async {
      final (s, old, laptop) = await silent();
      await disconnects(laptop);
      await laptop.stripe.connect(_Scene.key, draft: StripeDevice.draft);
      await pumpEventQueue(times: 200);
      s.pageFails = true;
      await s.restart();
      expect(s.linksOn, containsAll(old), reason: 'the page may show them');
      expect(s.notes, isNotEmpty);
      s.pageFails = false;
      await s.restart();
      expect(s.linksOn.toSet(), await bandLinks(s));
      expect(lists(s), isEmpty);
      expect(s.notes, isEmpty);
    });

    for (final reaches in [true, false]) {
      test('the artist removes the idle key: '
          '${reaches ? 'they go off before that' : 'they are in the list'}',
          () async {
        final (s, old, laptop) = await silent();
        await disconnects(laptop);
        expect(s.phone.app.stripeKeyIdle, isTrue);
        s.w.stripe.offline = !reaches;
        await s.phone.stripe.removeKey();
        await pumpEventQueue(times: 200);
        expect(await s.phone.key, isNull);
        if (!reaches) return expectList(s, old);
        expect(s.linksOn, isEmpty);
        expect(s.notes, isEmpty);
        expect(lists(s), isEmpty);
      });
    }

    /// Another device gives the band a key of another Stripe account.
    Future<void> moves(_Scene s, StripeDevice device,
        {required bool disconnected}) async {
      final other = fakeKey('wxyz');
      s.w.stripe.allow(other, account: 'B');
      if (disconnected) await disconnects(device);
      await device.stripe.connect(other,
          draft: StripeDevice.draft, changeAccount: !disconnected);
      await pumpEventQueue(times: 300);
    }

    for (final disconnected in [true, false]) {
      final how = 'another device moves the band to another Stripe account'
          '${disconnected ? ' after a disconnect' : ''}';

      /// The band and its fan page have the links they had after the move.
      Future<void> expectBandWorks(_Scene s, Set<String> links) async {
        expect(await bandLinks(s), links);
        expect(s.linksOn, containsAll(links));
        s.expectFansCanPay('in the new account');
      }

      test('$how: they go off at the next start, and a new key changes nothing',
          () async {
        final (s, old, laptop) = await silent();
        await moves(s, laptop, disconnected: disconnected);
        final links = await bandLinks(s);
        expect(s.linksOn, containsAll(old));
        await s.restart();
        expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
        expect(s.linksOn.toSet().intersection(old), isEmpty);
        expect(s.notes, isEmpty);
        expect(lists(s), isEmpty);
        await expectBandWorks(s, links);

        await s.phone.stripe.connect(fakeKey('wxyz'), draft: StripeDevice.draft);
        await s.restart();
        expect(s.linksOn.toSet().intersection(old), isEmpty);
        await expectBandWorks(s, links);
      });

      for (final reaches in [true, false]) {
        test('$how, and the artist removes the key that does not fit: '
            '${reaches ? 'they go off before that' : 'they are in the list'}',
            () async {
          final (s, old, laptop) = await silent();
          await moves(s, laptop, disconnected: disconnected);
          final links = await bandLinks(s);
          // Stripe did not answer a moment ago, so the check leaves them on.
          await s.phone.stripe.check();
          await pumpEventQueue(times: 200);
          expect(s.phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
          expect(s.notes.toSet(), containsAll(old));
          s.w.stripe.offline = !reaches;
          await s.phone.stripe.removeKey();
          await pumpEventQueue(times: 200);
          expect(await s.phone.key, isNull);
          expect(s.notes, isEmpty);
          expect(s.linksOn.toSet().intersection(old), reaches ? isEmpty : old);
          expect({
            for (final kept in lists(s))
              for (final link in kept.left.linkList) link.id,
          }, reaches ? isEmpty : old);
          await expectBandWorks(s, links);
        });
      }
    }

    for (final (how, get) in <(String, Future<void> Function(_Scene, String))>[
      (
        'gets the new key from it',
        (s, key) => s.phone.stripe
            .receive(StripeWorld.band, key, transfer: 't')
      ),
      (
        'is given the new key by hand',
        (s, key) => s.phone.stripe.connect(key, draft: StripeDevice.draft)
      ),
    ]) {
      for (final works in [true, false]) {
        test('another device moves the band to another Stripe account, and this '
            'one $how before it looks: '
            '${works ? 'they go off' : 'the artist gets the list'}', () async {
          final (s, old, laptop) = await silent();
          if (!works) s.w.stripe.keys.remove(_Scene.key);
          await moves(s, laptop, disconnected: false);
          await get(s, fakeKey('wxyz'));
          await pumpEventQueue(times: 300);
          expect(await s.phone.key, fakeKey('wxyz'));
          expect(s.notes, isEmpty);
          expect(s.linksOn.toSet().intersection(old), works ? isEmpty : old);
          expect({
            for (final kept in lists(s))
              for (final link in kept.left.linkList) link.id,
          }.intersection(old), works ? isEmpty : old);
          s.expectFansCanPay('in the new account');
        });
      }
    }

    for (final reaches in [true, false]) {
      test('another device deletes the band: '
          '${reaches ? 'they go off here' : 'they are in the list here'}',
          () async {
        final (s, old, laptop) = await silent();
        await disconnects(laptop);
        s.w.stripe.offline = !reaches;
        await s.w.bandDoc().delete();
        await pumpEventQueue(times: 100);
        await s.phone.stripe.forgetDeletedBands();
        await pumpEventQueue(times: 200);
        expect(await s.phone.key, isNull);
        expect(s.linksOn.toSet(), reaches ? isEmpty : old);
        expect({
          for (final kept in lists(s))
            for (final link in kept.left.linkList) link.id,
        }, reaches ? isEmpty : old);
      });
    }

    test('replaced after a disconnect that did not get through, and then another '
        'device disconnects: they go off with the rest', () async {
      final s = _Scene();
      await s.start();
      final laptop = await s.other('laptop');
      s.w.stripe.offline = true;
      await expectLater(
          s.phone.stripe.disconnect(StripeWorld.band), throwsA(anything));
      await pumpEventQueue(times: 200);
      s.w.stripe.offline = false;
      expect(s.phone.local.readStripeLeftovers().single.unconfirmed, isNotNull);
      s.hold = (_) async {
        if (s.switchesOff) throw http.ClientException('no answer');
      };
      // Two of these links are in no list.
      await s.sell(s.requests.copyWith(defaultPriceMinor: 900));
      await s.sell(s.requests.copyWith(defaultPriceMinor: 700));
      s.hold = null;
      expect(s.linksOn, hasLength(7));

      await disconnects(laptop);
      await s.phone.stripe.settleLeftovers(ask: true);
      await pumpEventQueue(times: 200);
      expect(s.linksOn, isEmpty);
      expect(s.notes, isEmpty);
      expect(await s.phone.key, isNull);
      expect(s.phone.local.readStripeLeftovers(), isEmpty);
    });

    test('a disconnect here leaves no list behind', () async {
      final (s, _, _) = await silent();
      await disconnects(s.phone);
      expect(s.linksOn, isEmpty);
      expect(s.notes, isEmpty);
      await s.restart();
      expect(lists(s), isEmpty);
    });

    test('a connect to another Stripe account that is given up: the old links '
        'go off, and the band keeps its own', () async {
      final (s, old) = await noted();
      final other = fakeKey('wxyz');
      s.w.stripe.allow(other, account: 'B');
      s.w.liveTips.before = (name) async {
        if (name == 'stripeHookActivate') throw hookRefusal('replaced');
      };
      await expectLater(
          s.phone.stripe.connect(other,
              draft: StripeDevice.draft, changeAccount: true),
          throwsA(anything));
      s.w.liveTips.before = null;
      await pumpEventQueue(times: 200);
      expect(s.notes, containsAll(old));
      s.expectFansCanPay('the connect was given up');

      await s.restart();
      expect(s.linksOn.toSet(), await bandLinks(s));
      s.expectFansCanPay('after a restart');
      expect(s.notes, isEmpty);
    });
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

  /// How long the app leaves Stripe alone after no answer, if not as usual.
  Duration? pause;

  /// The request on its way switches a replaced link off.
  bool get switchesOff =>
      w.stripe.requests.lastOrNull?.method == 'POST' &&
      notes.any((link) => lastWait == 'payment_links/$link');

  /// Another device of the artist with the same key and the same fan page.
  Future<StripeDevice> other(String id) async {
    final device = await w.device(id: id, also: [
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: _callPage)),
      relayLinkNoticeProvider.overrideWith(_NoNotice.new),
    ]);
    await device.secure.writeRelaySecret(StripeWorld.band, 'secret');
    await device.secure.writeDeviceKey(StripeWorld.band, key);
    await device.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    await pumpEventQueue(times: 100);
    return device;
  }

  /// The fan page of the band as [device] has it, unless it fails.
  Future<void> publish(StripeDevice device) async {
    try {
      await device.stripe.publishSongs(
          device.container.read(accountDataRepositoryProvider),
          StripeWorld.band);
    } catch (_) {
      expect(pageFails, isTrue);
    }
  }

  Future<void> _device({StripeDevice? restarts}) async {
    phone = await w.device(restarts: restarts, also: [
      relayClientProvider.overrideWithValue(
          RelayClient(auth: FakeRelayAuth(), invoke: _callPage)),
      relayLinkNoticeProvider.overrideWith(_NoNotice.new),
      if (pause case final pause?)
        oldLinksPauseProvider.overrideWithValue(pause),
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
    await publish(phone);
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
