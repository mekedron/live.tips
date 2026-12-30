import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/one_tab.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';

import 'helpers.dart';
import 'offline_world.dart';

/// TIP-146: "Stop" without internet. The tip page closes the song requests as
/// soon as the device is online again.

const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
  currency: 'usd',
);

RelayJar _page(String id) => RelayJar(
      jarId: id,
      tipUrl: 'https://tip.live.tips/t/$id',
      artistName: 'The Sondheims',
      currency: 'usd',
      revolutUsername: 'maya',
      createdAtMs: 1,
    );

/// Longer than the pause between two tries.
const _aWhile = Duration(seconds: 40);

void main() {
  void accountTest(
          String name, Future<void> Function(OfflineWorld w, TipPages p) body) =>
      offlineTest(name, (w) async {
        final pages = w.pages = TipPages(w.db);
        w.keys['${SecureStore.kRelaySecretBase}_$band'] = 'sec_1';
        await w.db.doc('users/$uid/bands/$band').update({
          'relayJar': _page('jar_1').toJson(),
          'bandSettings': const BandSettings(songRequests: _songs).toJson(),
        });
        await body(w, pages);
      });

  Future<void> run(Device d) =>
      d.container.read(setSettlerProvider).run();

  /// A set that takes requests, stopped without internet.
  Future<Device> stoppedOffline(OfflineWorld w, TipPages p) async {
    final a = await w.device('dev_a');
    await a.goLive();
    expect(p.open['jar_1'], isTrue);
    a.firestore.offline();
    await a.stop();
    expect(p.open['jar_1'], isTrue);
    return a;
  }

  group('account', () {
    accountTest('back online, the page closes by itself, once', (w, p) async {
      final a = await stoppedOffline(w, p);
      await w.wait(_aWhile);
      a.firestore.online();
      p.heard.clear();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isFalse);
      await w.wait(_aWhile * 2);
      expect(p.heard, hasLength(1));
    });

    accountTest('also when the app was closed in between', (w, p) async {
      var a = await stoppedOffline(w, p);
      a = await a.restart('dev_a');
      unawaited(run(a));
      await w.wait();
      expect(p.open['jar_1'], isFalse);
      expect(a.store.readPagesToClose(), isEmpty);
    });

    accountTest('of a set that a closed device led, when that is over', (w, p)
        async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      a.close();
      b.firestore.offline();
      await b.stop();
      b.firestore.online();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isTrue);
      await w.live.update({'leaderLeaseUntilMs': 1});
      await w.wait(_aWhile);
      expect((await w.liveData())['active'], isFalse);
      expect(p.open['jar_1'], isFalse);
      expect(b.store.readPagesToClose(), isEmpty);
    });

    accountTest('but not when a new set runs by then', (w, p) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      a.close();
      b.firestore.offline();
      await b.stop();
      await b.goLive();
      final id = b.stage!.session.id;
      b.firestore.online();
      await w.wait(_aWhile);
      await w.live.update({'leaderLeaseUntilMs': 1});
      await w.wait(_aWhile);
      expect((await w.liveData())['sessionId'], id);
      expect(p.open['jar_1'], isTrue);
      expect(p.resetBy['jar_1'], id);
      expect(b.store.readPagesToClose(), isEmpty);
    });

    accountTest('a page that cannot be reached holds up neither the end of the '
        'set nor its tips', (w, p) async {
      final a = await stoppedOffline(w, p);
      p.holds = true;
      a.firestore.online();
      await w.wait(_aWhile);
      expect((await w.liveData())['active'], isFalse);
      expect(a.settled, isNotEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
      expect(p.open['jar_1'], isTrue);

      p.holds = false;
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isFalse);
    });

    accountTest('the page closes although the account refuses the set',
        (w, p) async {
      final a = await stoppedOffline(w, p);
      a.onSettle = (_) async => throw FakeFunctionsException('not-found');
      a.firestore.online();
      await w.wait(_aWhile);
      expect(a.store.readStoppedSets(), isEmpty);
      expect(p.open['jar_1'], isFalse);
    });

    accountTest('and although the record of the set is gone already',
        (w, p) async {
      final a = await stoppedOffline(w, p);
      await a.store.forgetStoppedSets(uid, leaveNotes: true);
      a.firestore.online();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isFalse);
    });

    for (final code in ['permission-denied', 'internal']) {
      accountTest('a page that says "$code" is asked again', (w, p) async {
        final a = await stoppedOffline(w, p);
        p.refuses = code;
        a.firestore.online();
        await w.wait(_aWhile);
        expect(p.open['jar_1'], isTrue);
        p.refuses = null;
        await w.wait(_aWhile);
        expect(p.open['jar_1'], isFalse);
      });
    }

    accountTest('a page that does not exist any more is not asked for again',
        (w, p) async {
      final a = await stoppedOffline(w, p);
      p.open.clear();
      a.firestore.online();
      await w.wait(_aWhile);
      expect(a.store.readPagesToClose(), isEmpty);
    });

    accountTest('the page the band has now is closed', (w, p) async {
      final a = await stoppedOffline(w, p);
      // From another device, and this one has not heard of it.
      p.open
        ..remove('jar_1')
        ..['jar_2'] = true;
      await w.db
          .doc('users/$uid/bands/$band')
          .update({'relayJar': _page('jar_2').toJson()});
      a.firestore.online();
      await w.wait(_aWhile);
      expect(p.open, {'jar_2': false});
    });

    accountTest('another device plays the set on: its requests stay open',
        (w, p) async {
      final a = await stoppedOffline(w, p);
      await w.live.update({
        'leaderDeviceId': 'dev_b',
        'leaderLeaseUntilMs': DateTime.now()
            .add(const Duration(minutes: 30))
            .millisecondsSinceEpoch,
      });
      p.heard.clear();
      a.firestore.online();
      await w.wait(_aWhile * 2);
      expect(p.heard, isEmpty);
      expect(p.open['jar_1'], isTrue);
      expect(a.store.readPagesToClose(), isEmpty);
    });

    accountTest('stopped on a device that only joined: the page closes, too',
        (w, p) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      // Only the page is out of reach.
      p.refuses = 'internal';
      await b.stop();
      p.refuses = null;
      a.close();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isFalse);
      expect(p.heard.last['closeOf'], isNotNull);
    });

    accountTest('stopped on a device without the key of the page: the account '
        'closes it', (w, p) async {
      final a = await w.device('dev_a');
      await a.goLive();
      w.keys.remove('${SecureStore.kRelaySecretBase}_$band');
      final b = await w.device('dev_b');
      expect(b.container.read(appStateProvider).relaySecret, isNull);
      await b.join();
      a.close();
      p.heard.clear();
      await b.stop();
      expect(p.open['jar_1'], isFalse);
      expect(p.heard.single.containsKey('secret'), isFalse);
      expect(b.store.readPagesToClose(), isEmpty);
    });

    accountTest('the page is not given up while the account still calls the '
        'set running on the other device', (w, p) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final b = await w.device('dev_b');
      await b.join();
      p.refuses = 'internal';
      b.firestore.beforeTransaction = () async {
        // The stop is on its way to the account.
        b.firestore.beforeTransaction = null;
        unawaited(run(b));
        await Future<void>.delayed(const Duration(seconds: 2));
      };
      await b.stop();
      p.refuses = null;
      a.close();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isFalse);
    });

    for (final here in [true, false]) {
      accountTest('a new set ${here ? 'here' : 'on another device'} meanwhile '
          'keeps its requests', (w, p) async {
        final a = await stoppedOffline(w, p);
        if (here) a.firestore.online();
        // The other device finds the old set long dead.
        await w.live.update({'leaderLeaseUntilMs': 1});
        final next = here ? a : await w.device('dev_b');
        await next.goLive();
        a.firestore.online();
        await w.wait(_aWhile * 2);
        expect(p.open['jar_1'], isTrue);
        expect(p.resetBy['jar_1'], next.stage!.session.id);
        expect(a.store.readPagesToClose(), isEmpty);
      });
    }

    accountTest('a new set that starts while the late close is on its way '
        'keeps its requests', (w, p) async {
      final a = await stoppedOffline(w, p);
      p.holds = true;
      a.firestore.online();
      await w.wait(const Duration(seconds: 31));
      expect(p.held, hasLength(1));
      p.holds = false;
      final b = await w.device('dev_b');
      await b.goLive();
      p.held.single.complete();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isTrue);
    });

    group('a set that switches requests on only later', () {
      Future<Device> laterOn(OfflineWorld w, String id) async {
        await w.db.doc('users/$uid/bands/$band').update({
          'bandSettings': const BandSettings().toJson(),
        });
        final device = await w.device(id);
        await device.goLive();
        device.controller.setRequestsOpen(true);
        await w.wait();
        return device;
      }

      accountTest('closes at Stop, although the set before it came from a '
          'device whose clock was ahead', (w, p) async {
        final ahead = DateTime.now().add(const Duration(hours: 2));
        p.resetBy['jar_1'] =
            'ses_${ahead.millisecondsSinceEpoch.toRadixString(36)}';
        final a = await laterOn(w, 'dev_a');
        expect(p.open['jar_1'], isTrue);
        await a.stop();
        expect(p.open['jar_1'], isFalse);
      });

      accountTest('stays open when the late close of an older one arrives',
          (w, p) async {
        final a = await stoppedOffline(w, p);
        p.holds = true;
        a.firestore.online();
        await w.wait(const Duration(seconds: 31));
        expect(p.held, hasLength(1));
        p.holds = false;
        await laterOn(w, 'dev_b');
        expect(p.open['jar_1'], isTrue);
        p.held.single.complete();
        await w.wait(_aWhile);
        expect(p.open['jar_1'], isTrue);
      });

      accountTest('keeps the songs fans have paid for when it pauses',
          (w, p) async {
        p.songs['jar_1'] = {'last_night': 1};
        final a = await laterOn(w, 'dev_a');
        expect(p.songs['jar_1'], isEmpty);
        // The server counts them, and this device has not heard of them yet.
        final paid = {
          'sng_1': {'t': 700, 'c': 1, 's': 'q'},
        };
        p.songs['jar_1'] = paid;
        for (final open in [false, true]) {
          a.controller.setRequestsOpen(open);
          await w.wait();
          expect(p.open['jar_1'], open);
          expect(p.songs['jar_1'], paid);
        }
      });
    });

    accountTest('12 hours later the page has closed by itself', (w, p) async {
      final a = await w.device('dev_a');
      await a.store.savePageToClose((
        owner: uid,
        bandId: band,
        sessionId: 'ses_1',
        endedAt: DateTime.now().subtract(const Duration(hours: 13)),
      ));
      unawaited(run(a));
      await w.wait();
      expect(p.heard, isEmpty);
      expect(a.store.readPagesToClose(), isEmpty);
    });
  });

  group('sign-out', () {
    Future<void> signOut(OfflineWorld w, Device d) async {
      var done = false;
      unawaited(d.container.read(signOutProvider)().then((_) => done = true));
      await w.wait(const Duration(seconds: 8));
      expect(done, isTrue);
      expect(d.container.read(authControllerProvider).user, isNull);
    }

    accountTest('with a connection closes the page first', (w, p) async {
      final a = await stoppedOffline(w, p);
      a.firestore.online();
      await signOut(w, a);
      expect(p.open['jar_1'], isFalse);
      expect(a.store.readPagesToClose(), isEmpty);
    });

    accountTest('without one leaves no secret, and the next sign-in closes it',
        (w, p) async {
      final a = await stoppedOffline(w, p);
      await signOut(w, a);
      final left = a.prefs.values.entries
          .singleWhere((e) => e.key.startsWith('page_to_close'));
      expect((jsonDecode(left.value as String) as Map).keys,
          ['owner', 'bandId', 'sessionId', 'endedAt']);
      expect(jsonEncode(a.prefs.values), isNot(contains('sec_1')));
      a.firestore.online();
      await w.wait(_aWhile);
      expect(p.open['jar_1'], isTrue, reason: 'nobody may speak for it now');

      // The keys of the page have not come from the account yet.
      w.keys.remove('${SecureStore.kRelaySecretBase}_$band');
      final again = await a.restart('dev_a');
      p.heard.clear();
      unawaited(run(again));
      await w.wait();
      expect(p.open['jar_1'], isFalse);
      expect(p.heard.single.containsKey('secret'), isFalse,
          reason: 'the account owns the page');
      expect(again.store.readPagesToClose(), isEmpty);
    });

    accountTest('of a guest leaves nothing behind', (w, p) async {
      w.guest = true;
      final a = await stoppedOffline(w, p);
      await signOut(w, a);
      expect(a.store.readPagesToClose(), isEmpty);
      expect(p.open['jar_1'], isTrue, reason: 'until the 12 hours are over');
    });
  });

  group('no account', () {
    _localTest('back online, the page closes by itself, once', (l) async {
      await l.open();
      await l.goLive();
      expect(l.pages.open['jar_1'], isTrue);
      l.online = false;
      await l.stop();
      await l.wait(_aWhile);
      expect(l.pages.open['jar_1'], isTrue);
      l.online = true;
      l.pages.heard.clear();
      await l.wait(_aWhile);
      expect(l.pages.open['jar_1'], isFalse);
      await l.wait(_aWhile * 2);
      expect(l.pages.heard, hasLength(1));
    });

    _localTest('also when the app was closed in between', (l) async {
      await l.open();
      await l.goLive();
      l.online = false;
      await l.stop();
      l.close();
      await l.open();
      l.online = true;
      unawaited(l.settler.run());
      await l.wait();
      expect(l.pages.open['jar_1'], isFalse);
    });

    _localTest('the page the band has now is closed', (l) async {
      await l.open();
      await l.goLive();
      l.online = false;
      await l.stop();
      l.pages.open
        ..remove('jar_1')
        ..['jar_2'] = true;
      await l.store.saveRelayJar(band, _page('jar_2'));
      l.online = true;
      await l.wait(_aWhile);
      expect(l.pages.open, {'jar_2': false});
    });

    _localTest('a new set drops the close that still waits', (l) async {
      await l.open();
      await l.goLive();
      l.online = false;
      await l.stop();
      expect(l.store.readPagesToClose(), hasLength(1));
      l.online = true;
      await l.goLive();
      expect(l.store.readPagesToClose(), isEmpty);
      await l.wait(_aWhile * 2);
      expect(l.pages.open['jar_1'], isTrue);
    });

    _localTest('also one that starts without internet', (l) async {
      await l.open();
      await l.goLive();
      l.online = false;
      await l.stop();
      await l.goLive();
      l.online = true;
      await l.wait(_aWhile * 2);
      expect(l.pages.open['jar_1'], isTrue);
      await l.stop();
      expect(l.pages.open['jar_1'], isFalse);
    });

    _localTest('a late close already on its way does not win over a new set',
        (l) async {
      await l.open();
      await l.goLive();
      l.online = false;
      await l.stop();
      l.online = true;
      l.pages.holds = true;
      await l.wait(const Duration(seconds: 31));
      expect(l.pages.held, hasLength(1));
      l.pages.holds = false;
      await l.goLive();
      expect(l.pages.open['jar_1'], isTrue);
      l.pages.held.single.complete();
      await l.wait(_aWhile);
      expect(l.pages.heard.any((m) => m['open'] == false), isTrue);
      expect(l.pages.open['jar_1'], isTrue);
    });

    _localTest('an opening message that is still on its way does not keep the '
        'page open', (l) async {
      await l.open();
      l.pages.holds = true;
      await l.goLive();
      l.pages.holds = false;
      l.online = false;
      await l.stop();
      l.online = true;
      await l.wait(_aWhile);
      expect(l.pages.open['jar_1'], isFalse);
      // It arrives after the close, and the internet is gone once more.
      l.online = false;
      l.pages.held.single.complete();
      await l.wait(_aWhile);
      expect(l.pages.open['jar_1'], isTrue);
      l.online = true;
      await l.wait(_aWhile);
      expect(l.pages.open['jar_1'], isFalse);
    });

    group('discarding a set that was left without a Stop', () {
      final tip = Tip(
        id: 'relay_1',
        amountMinor: 700,
        currency: 'usd',
        createdAt: DateTime.now(),
        livemode: true,
        verified: false,
        viaService: true,
        method: TipMethod.revolut,
      );

      Future<Discarded?> discard(_Local l) async {
        await l.open();
        await l.goLive();
        l.close();
        final set = l.store.readActiveSession(band)!..addTip(tip);
        await l.store.saveActiveSession(band, set, null);
        await l.open();
        Discarded? answer;
        unawaited(l.stage.discardStored(onAnswer: (how) => answer = how));
        await l.wait();
        expect(l.app.read(storedSessionProvider), isNull);
        expect(l.store.readSessionHistory(band), isEmpty);
        return answer;
      }

      List<String> singles(_Local l) =>
          [for (final tip in l.app.read(relayHistoryProvider)) tip.id];

      _localTest('closes the page and keeps the tips', (l) async {
        expect(await discard(l), Discarded.ended);
        expect(singles(l), ['relay_1']);
        expect(l.pages.open['jar_1'], isFalse);
        expect(l.store.readPagesToClose(), isEmpty);
      });

      _localTest('closes the page later without internet', (l) async {
        l.online = false;
        expect(await discard(l), Discarded.ended);
        expect(singles(l), ['relay_1']);
        expect(l.store.readPagesToClose(), hasLength(1));
        l.online = true;
        await l.wait(_aWhile);
        expect(l.pages.open['jar_1'], isFalse);
      });

      _localTest('leaves the page to the tab that plays the set', (l) async {
        l.otherTab = true;
        expect(await discard(l), Discarded.playsOn);
        expect(singles(l), isEmpty);
        expect(l.pages.open['jar_1'], isTrue);
        expect(l.store.readPagesToClose(), isEmpty);
      });
    });

    _localTest('a full storage does not hold up the close', (l) async {
      await l.open();
      await l.goLive();
      l.prefs.full = true;
      // The set itself cannot be saved either, which its caller hears of.
      unawaited(l.stage.stop().then((_) {}, onError: (_) {}));
      await l.wait();
      expect(l.pages.open['jar_1'], isFalse);
    });
  });

  accountTest('a band that moved into an account since: its page closes there',
      (w, p) async {
    final a = await w.device('dev_a');
    p.open['jar_1'] = true;
    await a.store.savePageToClose((
      owner: kLocalAccountId,
      bandId: band,
      sessionId: 'ses_1',
      endedAt: DateTime.now(),
    ));
    unawaited(run(a));
    await w.wait();
    expect(p.open['jar_1'], isFalse);
    expect(a.store.readPagesToClose(), isEmpty);
  });
}

/// What another tab of the browser does.
class _Taken implements OneTab {
  @override
  Future<bool> tryTake() async => false;
  @override
  void take() {}
  @override
  void release() {}
}

/// A device without an account. Its app can be closed and opened.
class _Local {
  _Local(this.tester);
  final WidgetTester tester;
  final pages = TipPages();
  final prefs = MemoryPrefs();
  late final store = LocalStore(prefs);
  final secrets = FakeSecureStore(
      {'${SecureStore.kRelaySecretBase}_$band': 'sec_1'});
  bool online = true;
  bool otherTab = false;
  ProviderContainer? _app;

  ProviderContainer get app => _app!;
  SetSettler get settler => app.read(setSettlerProvider);
  LiveSessionController get stage => app.read(liveSessionProvider.notifier);

  Future<void> setUp() async {
    await store.saveAccountsRegistry(AccountsRegistry(
      accounts: [BandAccount(id: band, name: 'The Sondheims', createdAtMs: 0)],
      activeId: band,
    ));
    await store.saveRelayJar(band, _page('jar_1'));
    await store.saveBandSettings(
        band, const BandSettings(songRequests: _songs));
  }

  Future<void> open() async {
    _app = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(secrets),
      initialRelaySecretProvider.overrideWithValue('sec_1'),
      if (otherTab) oneTabProvider.overrideWithValue((_) => _Taken()),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      relayClientProvider.overrideWithValue(RelayClient(
          auth: FakeRelayAuth(), invoke: pages.reach(() => online))),
    ]);
    app.read(appStateProvider);
    await wait();
  }

  Future<void> moment() => tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)));

  Future<void> goLive({bool? requests}) async {
    await moment();
    unawaited(stage.start(goalMinor: 10000, requestsOpen: requests));
    await wait();
    expect(app.read(liveSessionProvider), isNotNull);
  }

  Future<void> stop() async {
    await moment();
    unawaited(stage.stop());
    await wait();
    expect(app.read(liveSessionProvider), isNull);
  }

  Future<void> wait([Duration time = Duration.zero]) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump();
    }
    for (var left = time; left > Duration.zero; left -= OfflineWorld.second) {
      await tester.pump(OfflineWorld.second);
      await tester.pump();
    }
  }

  void close() {
    _app?.dispose();
    _app = null;
  }
}

void _localTest(String name, Future<void> Function(_Local l) body) =>
    testWidgets(name, (tester) async {
      final l = _Local(tester);
      await l.setUp();
      try {
        await body(l);
      } finally {
        l.close();
        await tester.pump(const Duration(minutes: 2));
      }
    });
