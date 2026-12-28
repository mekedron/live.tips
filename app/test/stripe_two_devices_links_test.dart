import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stripe_device_state.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'stripe_world.dart';

/// A connection knows only the links that were reported to it. When one device
/// connects a key while another one gives the band a link, the link can be
/// reported to the connection that is just being replaced.
void main() {
  const band = StripeWorld.band;
  final key = fakeKey('abcd');
  final newKey = fakeKey('wxyz');

  late StripeWorld w;
  late StripeDevice phone;
  late StripeDevice tablet;

  /// The apps of [devices] run: each has its [StripeKeyGuard].
  Future<void> open(WidgetTester tester, List<StripeDevice> devices) =>
      tester.pumpWidget(Column(children: [
        for (final device in devices)
          UncontrolledProviderScope(
            key: ObjectKey(device),
            container: device.container,
            child: const StripeKeyGuard(child: SizedBox()),
          ),
      ]));

  // The guard's own work runs in the test's zone.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(pumpEventQueue);
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Does [work] while the apps run. It can wait for a guard's work, so it must
  /// not be waited for outside the test's zone.
  Future<void> during(
      WidgetTester tester, Future<void> Function() work) async {
    var done = false;
    Object? error;
    await tester.runAsync(() async {
      unawaited(work().then((_) => done = true, onError: (Object e) {
        error = e;
        return false;
      }));
    });
    for (var i = 0; i < 8 && !done && error == null; i++) {
      await settle(tester);
    }
    await settle(tester);
    expect(error, isNull);
    expect(done, isTrue, reason: 'it came to an end');
  }

  /// A phone and a tablet with the key, and both apps open.
  Future<void> twoDevices(WidgetTester tester) async {
    await tester.runAsync(() async {
      w = StripeWorld()
        ..stripe.allow(key)
        ..stripe.allow(newKey);
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      tablet = await w.device(id: 'tablet');
      await tablet.secure.writeDeviceKey(band, key);
      await tablet.container.read(appStateProvider.notifier).refreshStripe();
    });
    await open(tester, [phone, tablet]);
    await settle(tester);
  }

  Future<void> give(TipJar jar) async {
    final data = tablet.container.read(accountDataRepositoryProvider);
    final done = await tablet.stripe.giveTipLink(
        tablet.container.read(stripeRequestsFactoryProvider)()!,
        data,
        band,
        jar,
        replaces: tablet.app.tipJar);
    await done.given;
    done.requests?.close();
  }

  /// The tablet makes a link for a song and saves it once [until] completes.
  Future<void> addSong({Future<void>? until}) async {
    final data = tablet.container.read(accountDataRepositoryProvider);
    const next = SongRequestSettings(
        enabled: true,
        methods: ['stripe'],
        songs: [SongEntry(id: 'sng_a', title: 'Blackbird')]);
    await tablet.stripe.syncSongLinks(
        tablet.container.read(stripeRequestsFactoryProvider)(), data, band,
        previousSongs: const [], next: next, save: (songs) async {
      await until;
      await tablet.container
          .read(appStateProvider.notifier)
          .saveSongRequests(data, band, next.copyWith(songs: songs));
    });
  }

  /// The phone saves [next].
  Future<void> save(SongRequestSettings next) async {
    final data = phone.container.read(accountDataRepositoryProvider);
    await phone.stripe.syncSongLinks(
        phone.container.read(stripeRequestsFactoryProvider)(), data, band,
        previousSongs: phone.app.band.songRequests.songs,
        next: next,
        save: (songs) => phone.container
            .read(appStateProvider.notifier)
            .saveSongRequests(data, band, next.copyWith(songs: songs)));
  }

  Set<String> linked() =>
      phone.app.band.songRequests.stripeLinkTargets.keys.toSet();

  Future<bool> pays(WidgetTester tester, String link) async =>
      (await tester.runAsync(
          () => w.liveTips.pay(w.bandDoc().path, link)))!;

  String songLink() =>
      phone.app.band.songRequests.stripeLinkTargets.keys.single;

  /// Runs [work] once, right before or right after the server's part of [name].
  void once(String name, Future<void> Function() work, {bool after = false}) {
    Future<void> hook(String called) async {
      if (called != name) return;
      after ? w.liveTips.after = null : w.liveTips.before = null;
      await work();
    }

    after ? w.liveTips.after = hook : w.liveTips.before = hook;
  }

  group('a new key on the phone, a new link on the tablet:', () {
    testWidgets('the tip link is saved before the new connection',
        (tester) async {
      await twoDevices(tester);
      final jar = w.jar(w.stripe.addLink());
      await during(tester, () async {
        once('stripeHookActivate', () => give(jar));
        await phone.stripe.connect(newKey, draft: StripeDevice.draft);
      });
      expect(phone.app.tipJar!.paymentLinkId, jar.paymentLinkId);
      expect(phone.app.stripeConnection!.keyHint, endsWith('wxyz'));
      expect(await pays(tester, jar.paymentLinkId), isTrue);
    });

    testWidgets('the tip link is saved after the new connection',
        (tester) async {
      await twoDevices(tester);
      final jar = w.jar(w.stripe.addLink());
      await during(tester, () async {
        once(
            'stripeLinksSync',
            () => phone.stripe.connect(newKey, draft: StripeDevice.draft),
            after: true);
        await give(jar);
      });
      expect(phone.app.tipJar!.paymentLinkId, jar.paymentLinkId);
      expect(phone.app.stripeConnection!.keyHint, endsWith('wxyz'));
      expect(await pays(tester, jar.paymentLinkId), isTrue);
    });

    testWidgets('a song link is saved before the new connection',
        (tester) async {
      await twoDevices(tester);
      final jar = w.jar(w.stripe.addLink());
      await during(tester, () async {
        once('stripeHookActivate', () async {
          await give(jar);
          await addSong();
        });
        await phone.stripe.connect(newKey, draft: StripeDevice.draft);
      });
      expect(await pays(tester, songLink()), isTrue);
      expect(await pays(tester, jar.paymentLinkId), isTrue);
    });

    testWidgets('a song link is saved long after the new connection',
        (tester) async {
      await twoDevices(tester);
      final saved = Completer<void>();
      late Future<void> adding;
      await during(tester, () async {
        once('stripeHookActivate', () async {
          await give(w.jar(w.stripe.addLink()));
          adding = addSong(until: saved.future);
          await pumpEventQueue(times: 200);
        });
        await phone.stripe.connect(newKey, draft: StripeDevice.draft);
      });
      expect(phone.app.band.songRequests.songs, isEmpty);
      await during(tester, () async {
        saved.complete();
        await adding;
      });
      expect(await pays(tester, songLink()), isTrue);
    });
  });

  group('the repair', () {
    const day = Duration(days: 1);
    int ago(Duration time) =>
        DateTime.now().subtract(time).millisecondsSinceEpoch;

    late String lost;

    void songAtStripe(int i, {String account = 'A'}) =>
        w.stripe.links['plink_song$i'] = {'account': account, 'active': true};

    /// The band has tip link [lost], and its connection, ten days old, knows
    /// only an earlier one.
    Future<void> broken({Map<String, dynamic>? settings}) async {
      w = StripeWorld()..stripe.allow(key);
      final old = w.stripe.addLink();
      lost = w.stripe.addLink();
      w.stripe.endpoints['we_a'] = {
        'id': 'we_a',
        'account': 'A',
        'url': 'https://tip.live.tips/stripe/webhook/conn_a',
        'status': 'enabled',
        'enabled_events': [
          'checkout.session.completed',
          'checkout.session.async_payment_succeeded',
          'charge.succeeded',
        ],
      };
      w.liveTips.connections['conn_a'] = {
        'band': w.bandDoc().path,
        'endpointId': 'we_a',
        'paymentLinkId': old,
        'links': {old},
        'songs': <String>{},
      };
      await w.addBand(link: lost, settings: settings, connection: {
        'custody': 'device',
        'connectionId': 'conn_a',
        'endpointId': 'we_a',
        'livemode': false,
        'keyHint': 'rk_test_…abcd',
        'connectedAtMs': ago(day * 10),
        'verifiedAtMs': 1,
      });
    }

    void paid(String id, {required Duration before, String? link}) =>
        w.stripe.sessions.add({
          'account': 'A',
          'id': id,
          'payment_status': 'paid',
          'payment_link': link ?? lost,
          'amount_total': 500,
          'currency': 'eur',
          'created': ago(before) ~/ 1000,
          'livemode': false,
        });

    Future<StripeDevice> withKey() async {
      final device = await w.device();
      await device.secure.writeDeviceKey(band, key);
      await device.container.read(appStateProvider.notifier).refreshStripe();
      return device;
    }

    Iterable<Map<String, dynamic>> reports() =>
        w.liveTips.argsOf('stripeLinksSync');

    Future<void> check(StripeDevice device, {bool settled = true}) async {
      expect(await device.stripe.check(), settled);
      await pumpEventQueue();
    }

    Map<String, dynamic> songs(int count) => SongRequestSettings(
          enabled: true,
          methods: const ['stripe'],
          songs: [
            for (var i = 0; i < count; i++)
              SongEntry(
                id: 'sng_$i',
                title: 'Song $i',
                stripe: StripeSongLink(
                  productId: 'prod_$i',
                  priceId: 'price_$i',
                  paymentLinkId: 'plink_song$i',
                  url: 'https://buy.stripe.com/song$i',
                  priceMinor: 500,
                  title: 'Song $i',
                ),
              ),
          ],
        ).toJson();

    test('brings the tips an earlier catch-up has passed', () async {
      await broken();
      paid('cs_passed', before: day * 5);
      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      await check(phone);
      expect(w.liveTips.stored, contains('cs_passed'));
    });

    test('brings them although the app was closed right after the report',
        () async {
      await broken();
      paid('cs_passed', before: day * 5);
      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      w.liveTips.unreachable = 'stripeCatchUp';
      await check(phone);
      expect(w.liveTips.stored, isEmpty);
      w.liveTips.unreachable = null;
      phone = await w.device(restarts: phone);
      await check(phone);
      expect(w.liveTips.stored, contains('cs_passed'));
    });

    test('brings them when it comes in the middle of a catch-up', () async {
      await broken();
      paid('cs_passed', before: day * 5);
      phone = await withKey();
      final running = Completer<void>();
      w.liveTips.after = (name) async {
        if (name != 'stripeCatchUp') return;
        w.liveTips.after = null;
        await running.future;
      };
      final repo = w.liveTips;
      repo.unreachable = 'stripeLinksSync';
      await check(phone, settled: false);
      expect(repo.argsOf('stripeCatchUp'), hasLength(1));
      repo.unreachable = null;
      await check(phone);
      expect(repo.stored, isEmpty);
      running.complete();
      await pumpEventQueue();
      expect(repo.stored, contains('cs_passed'));
    });

    test('is done by a device without a key', () async {
      await broken();
      tablet = await w.device(id: 'tablet');
      await check(tablet);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
      expect(w.stripe.requests, isEmpty);
    });

    test('is done by a device whose key Stripe refuses', () async {
      await broken();
      phone = await withKey();
      w.liveTips.unreachable = 'stripeLinksSync';
      w.stripe.keys.clear();
      await check(phone, settled: false);
      expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
      w.liveTips.unreachable = null;
      await check(phone);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
    });

    test('is done by a device whose key belongs to another account', () async {
      await broken();
      w.stripe.allow(key, account: 'B');
      phone = await withKey();
      await check(phone);
      expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.unfit);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
    });

    test('of a device without a key leaves the tips to one with it', () async {
      await broken();
      paid('cs_passed', before: day * 5);
      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      tablet = await w.device(id: 'tablet');
      await check(tablet);
      await check(phone);
      expect(w.liveTips.stored, contains('cs_passed'));
    });

    test('is not repeated, also after a restart', () async {
      await broken(settings: {'songRequests': songs(2)});
      songAtStripe(0);
      songAtStripe(1);
      phone = await withKey();
      await check(phone);
      final sent = reports().length;
      await check(phone);
      phone = await w.device(restarts: phone);
      await check(phone);
      expect(reports(), hasLength(sent));
      expect(await w.liveTips.pay(w.bandDoc().path, 'plink_song1'), isTrue);
    });

    test('that failed is tried again at the next check', () async {
      await broken();
      phone = await withKey();
      w.liveTips.unreachable = 'stripeLinksSync';
      await check(phone, settled: false);
      expect(phone.container.read(stripeKeyProvider), isNotNull,
          reason: 'the webhook was looked after all the same');
      w.liveTips.unreachable = null;
      await check(phone);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
    });

    test('with no room for more song links: the tip link counts, and the '
        'refusal is not asked for again', () async {
      await broken(settings: {'songRequests': songs(1)});
      songAtStripe(0);
      w.liveTips.connections['conn_a']!['songs'] = {
        for (var i = 0; i < FakeLiveTips.maxSongLinks; i++) 'plink_old$i',
      };
      phone = await withKey();
      await check(phone);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
      final asked = reports().length;
      await check(phone);
      phone = await w.device(restarts: phone);
      await check(phone);
      expect(reports(), hasLength(asked));
    });

    test('of a song link waits for a device whose key sees it', () async {
      await broken(settings: {'songRequests': songs(1)});
      songAtStripe(0);
      paid('cs_song', before: day * 5, link: 'plink_song0');
      tablet = await w.device(id: 'tablet');
      await check(tablet);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
      expect(await w.liveTips.pay(w.bandDoc().path, 'plink_song0'), isFalse);
      final sent = reports().length;
      await check(tablet);
      expect(reports(), hasLength(sent));

      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      await check(phone);
      expect(await w.liveTips.pay(w.bandDoc().path, 'plink_song0'), isTrue);
      expect(w.liveTips.stored, contains('cs_song'));
    });

    test('of a song link that Stripe did not answer for is tried again, with '
        'the time it was missing', () async {
      await broken(settings: {'songRequests': songs(1)});
      songAtStripe(0);
      paid('cs_song', before: day * 5, link: 'plink_song0');
      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      w.stripe.offline = true;
      await check(phone, settled: false);
      expect(await w.liveTips.pay(w.bandDoc().path, lost), isTrue);
      w.stripe.offline = false;
      await phone.local.saveStripeDeviceState(
          band,
          phone.local
              .readStripeDeviceState(band)
              .copyWith(caughtUpToMs: ago(Duration.zero)));
      await check(phone);
      expect(await w.liveTips.pay(w.bandDoc().path, 'plink_song0'), isTrue);
      expect(w.liveTips.stored, contains('cs_song'));
    });

    group('of many song links', () {
      Set<String> counted() =>
          w.liveTips.connections['conn_a']!['songs'] as Set<String>;

      /// What Stripe was asked about links other than the tip link.
      Iterable<String> asked() => [
            for (final r in w.stripe.requests)
              if (r.path == 'payment_links' ||
                  r.path.startsWith('payment_links/plink_song'))
                r.path,
          ];

      /// The band has [count] songs with links, and [newer] links that are not
      /// the band's were made after them.
      Future<void> many(int count, {int newer = 0}) async {
        await broken(settings: {'songRequests': songs(count)});
        for (var i = 0; i < count; i++) {
          songAtStripe(i);
        }
        for (var i = 0; i < newer; i++) {
          w.stripe.addLink();
        }
        phone = await withKey();
      }

      /// How much Stripe is asked for while the account changes five times.
      Future<int> fiveChanges({required bool settled}) async {
        w.stripe.requests.clear();
        for (var i = 0; i < 5; i++) {
          await check(phone, settled: settled);
        }
        return asked().length;
      }

      test('one that Stripe fails for does not hold back the others',
          () async {
        await many(100);
        w.stripe.fails = (path, _) => path == 'payment_links/plink_song99';
        await phone.stripe.check();
        await pumpEventQueue();
        expect(counted(), hasLength(100));
        expect(asked(), ['payment_links']);
        expect(await fiveChanges(settled: true), 0);
      });

      test('a page that Stripe fails for does not hold back the one before',
          () async {
        await many(150);
        w.stripe.fails =
            (path, after) => path == 'payment_links' && after != null;
        await check(phone, settled: false);
        expect(counted(), {for (var i = 50; i < 150; i++) 'plink_song$i'});
        expect(await fiveChanges(settled: false), 10);
        expect(reports().where((r) => r['requestLinks'] != null),
            hasLength(1));
        w.stripe.fails = null;
        await check(phone);
        expect(counted(), hasLength(150));
        expect(await fiveChanges(settled: true), 0);
      });

      test('while Stripe fails for the whole list, it is not asked for each '
          'link', () async {
        await many(100);
        w.stripe.fails = (path, _) => path.startsWith('payment_links');
        await check(phone, settled: false);
        expect(counted(), isEmpty);
        expect(await fiveChanges(settled: false), 5);
      });

      test('those behind many other links are asked for one by one, and one '
          'that Stripe fails for does not hold back the others', () async {
        await many(30, newer: 700);
        w.stripe.fails = (path, _) => path == 'payment_links/plink_song0';
        await check(phone, settled: false);
        expect(counted(), {for (var i = 1; i < 30; i++) 'plink_song$i'});
        expect(asked().where((path) => path == 'payment_links'), hasLength(5));
        expect(asked(), hasLength(5 + 30));
        // One page and the link itself.
        expect(await fiveChanges(settled: false), 10);
        w.stripe.fails = null;
        await check(phone);
        expect(counted(), hasLength(30));
      });

      test('asked for one by one: it stops when Stripe answers for none',
          () async {
        await many(30, newer: 700);
        w.stripe.fails = (path, _) => path.startsWith('payment_links/plink_song');
        await check(phone, settled: false);
        expect(counted(), isEmpty);
        expect(asked(), hasLength(5 + 10));
      });

      test('counts those that are switched off', () async {
        await many(3);
        w.stripe.links['plink_song1']!['active'] = false;
        await check(phone);
        expect(counted(), hasLength(3));
      });

      test('leaves out those of another Stripe account', () async {
        await many(3);
        songAtStripe(1, account: 'B');
        await check(phone);
        expect(counted(), {'plink_song0', 'plink_song2'});
        expect(asked(), ['payment_links'], reason: 'the list was complete');
      });
    });

    test('does not ask Stripe with a key it refused', () async {
      await broken(settings: {'songRequests': songs(1)});
      phone = await withKey();
      w.stripe.keys.clear();
      await check(phone);
      expect(phone.app.stripeKeyTrouble, StripeKeyTrouble.dead);
      w.stripe.requests.clear();
      await check(phone);
      expect(w.stripe.requests, isEmpty);
    });

    test('goes back to the start of the band once, for tips lost before the '
        'app could repair', () async {
      await broken();
      // Before the connection the band has now.
      paid('cs_long_ago', before: day * 40);
      phone = await withKey();
      await phone.local.saveStripeDeviceState(
          band, StripeDeviceState(caughtUpToMs: ago(Duration.zero)));
      await check(phone);
      expect(w.liveTips.stored, contains('cs_long_ago'));

      w.liveTips.calls.clear();
      phone = await w.device(restarts: phone);
      await check(phone);
      expect(w.liveTips.argsOf('stripeCatchUp'), isEmpty);
    });

    test('a guest has no connection to report to', () async {
      w = StripeWorld()..stripe.allow(key);
      await w.addBand(link: w.stripe.addLink());
      phone = await w.device(guest: true);
      await check(phone);
      expect(reports(), isEmpty);
    });
  });

  group('a move to another Stripe account:', () {
    /// The phone has the band with [count] songs, each with its link.
    Future<Set<String>> withSongs(int count) async {
      w = StripeWorld()
        ..stripe.allow(key)
        ..stripe.allow(newKey, account: 'B');
      await w.addBand();
      phone = await w.device();
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await save(SongRequestSettings(enabled: true, methods: const [
        'stripe'
      ], songs: [
        for (var i = 0; i < count; i++)
          SongEntry(id: 'sng_$i', title: 'Song $i'),
      ]));
      return linked();
    }

    /// How many song links the server counts for the band's connection.
    Set<String> counted() => w.liveTips
            .connections[phone.app.stripeConnection!.connectionId]!['songs']
        as Set<String>;

    // What the band has from the new account while the tablet looks at it.
    const connection = 'the connection', tipLink = 'the tip link';
    for (final (tabletKey, count, seen) in [
      (null, 3, connection),
      (null, 3, tipLink),
      (key, 3, connection),
      (key, 3, tipLink),
      (newKey, 3, connection),
      (newKey, 3, tipLink),
      (null, 60, tipLink),
      (key, 100, connection),
      (key, 100, tipLink),
    ]) {
      final has = switch (tabletKey) {
        null => 'no key',
        final it when it == key => 'the old key',
        _ => 'the new key',
      };
      testWidgets('$count songs, and a tablet with $has that sees $seen '
          'first: the new connection gets the new links only', (tester) async {
        late Set<String> old;
        late String oldTipLink;
        await tester.runAsync(() async {
          old = await withSongs(count);
          oldTipLink = phone.app.tipJar!.paymentLinkId;
          // The app's own value: the tablet must not repair a connection that
          // the phone is still making.
          w.repairDelay = const Duration(seconds: 3);
          tablet = await w.device(id: 'tablet');
          if (tabletKey != null) {
            await tablet.secure.writeDeviceKey(band, tabletKey);
            await tablet.container
                .read(appStateProvider.notifier)
                .refreshStripe();
          }
        });
        await open(tester, [phone, tablet]);
        await settle(tester);
        // The phone waits there until the tablet has looked.
        final looked = Completer<void>();
        var active = false;
        w.liveTips.after = (name) async {
          if (name != 'stripeHookActivate') return;
          active = true;
          if (seen == connection) await looked.future;
        };
        w.stripe.slow = (path, _) =>
            active && path == 'payment_links' ? looked.future : null;
        late Future<void> connecting;
        await tester.runAsync(() async {
          connecting = phone.stripe.connect(newKey,
              draft: StripeDevice.draft, changeAccount: true);
        });
        await settle(tester);
        final now = (await tester.runAsync(w.bandData))!;
        expect((now['stripeConnection'] as Map)['keyHint'], endsWith('wxyz'));
        expect((now['tipJar'] as Map)['paymentLinkId'] == oldTipLink,
            seen == connection);
        await during(tester, () async {
          looked.complete();
          await connecting;
        });
        await settle(tester);
        expect(linked(), hasLength(count));
        expect(linked().intersection(old), isEmpty);
        expect(counted(), linked());

        final price = phone.app.band.songRequests;
        await during(
            tester,
            () => save(price.copyWith(songs: [
                  for (final song in price.songs)
                    song.copyWith(priceMinor: 700),
                ])));
        expect(linked(), hasLength(count));
        expect(counted(), hasLength(2 * count));
      });
    }

    for (final (then, fails) in [
      ('a later request fails', true),
      ('Stripe answers everything', false),
    ]) {
      test('it happens while the tablet reads the links, and $then: the new '
          'connection gets the new links only', () async {
        final old = await withSongs(100);
        // The songs are on the first page and on the second.
        for (var i = 0; i < 50; i++) {
          w.stripe.addLink();
        }
        tablet = await w.device(id: 'tablet');
        await tablet.secure.writeDeviceKey(band, key);
        await tablet.container.read(appStateProvider.notifier).refreshStripe();

        var pages = 0;
        w.stripe.slow = (path, asking) =>
            asking == key && path == 'payment_links' && ++pages == 2
                ? phone.stripe.connect(newKey,
                    draft: StripeDevice.draft, changeAccount: true)
                : null;
        w.stripe.fails =
            (path, after) => fails && path == 'payment_links' && after != null;
        await tablet.stripe.check();
        await pumpEventQueue();
        expect(pages, 2);
        expect(phone.app.stripeConnection!.keyHint, endsWith('wxyz'));
        expect(linked(), hasLength(100));
        expect(counted().intersection(old), isEmpty);
        expect(counted(), linked());
        final connectionId = phone.app.stripeConnection!.connectionId;
        final notes = tablet.local.readStripeDeviceState(band);
        expect(old.where((link) => notes.reportedLinks.contains(link)), isEmpty);
        expect(notes.knows(connectionId, linked()), isFalse);
      });
    }

    for (final (moment, call) in [
      ('before the new key is saved', 'stripeHookActivate'),
      ('before the songs have their new links', 'stripeLinksSync'),
    ]) {
      test('the app is closed $moment: the same', () async {
        final old = await withSongs(3);
        final reached = Completer<void>();
        w.liveTips.before = (name) async {
          if (name != call || reached.isCompleted) return;
          // The server does not get this one, or the app not its answer.
          if (call == 'stripeLinksSync') {
            reached.complete();
            await Completer<void>().future;
          }
        };
        w.liveTips.after = (name) async {
          if (name != call || reached.isCompleted) return;
          reached.complete();
          await Completer<void>().future;
        };
        unawaited(phone.stripe.connect(newKey,
            draft: StripeDevice.draft, changeAccount: true));
        await reached.future;
        await pumpEventQueue();
        phone = await w.device(restarts: phone);
        expect(linked(), old);
        await phone.stripe.check();
        await pumpEventQueue();
        expect(linked(), hasLength(3));
        expect(linked().intersection(old), isEmpty);
        expect(counted(), linked());
      });
    }
  });

  testWidgets('a link of this device is reported once', (tester) async {
    await twoDevices(tester);
    w.liveTips.calls.clear();
    await during(tester, () => give(w.jar(w.stripe.addLink())));
    // The tablet before it shows the link, the phone when it hears of it.
    expect(w.liveTips.argsOf('stripeLinksSync'), hasLength(2));
    await during(tester, () async {
      await phone.stripe.check();
      await tablet.stripe.check();
    });
    expect(w.liveTips.argsOf('stripeLinksSync'), hasLength(2));
  });
}
