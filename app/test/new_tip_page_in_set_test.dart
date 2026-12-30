import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';
import 'package:live_tips/state/live_session_controller.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/session_coordinator.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';
import 'offline_world.dart'
    show DeviceFirestore, lacksRequests, songsOfSet, storedRequests, uid;

/// TIP-78: "New tip page link" while a set runs. The new page takes requests
/// like the old one did, and shows what fans have asked for so far.

const _maya = AuthUser(
    uid: uid, kind: AccountKind.google, providers: [AccountKind.google]);
const _band = 'band_1';
const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
  currency: 'eur',
);
const _oldPage = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'Maya',
  currency: 'eur',
  revolutUsername: 'maya',
  createdAtMs: 1,
);

/// One page as the server keeps it (`setJarRequestsHandler`).
class _Page {
  bool open = false;
  bool offersSongs = false;
  Map<String, dynamic> songs = {};
  String? resetBy;
}

class _Server {
  _Server(this.db);
  final FirebaseFirestore db;

  final pages = {'jar_1': _Page()};

  /// Who spoke about the window or the queue of which page.
  final voices = <(String device, String jarId)>[];

  /// Messages about the requests of this page stay on their way.
  final held = <String, Completer<void>>{};

  Future<Map<String, dynamic>> call(
      String device, String name, Map<String, dynamic> args) async {
    if (name == 'setJarRequests' && !args.containsKey('config')) {
      await held[args['jarId']]?.future;
    }
    return answer(device, name, args);
  }

  Future<Map<String, dynamic>> answer(
      String device, String name, Map<String, dynamic> args) async {
    if (name == 'createJar') {
      final id = 'jar_${pages.length + 1}';
      pages[id] = _Page();
      return {
        'jarId': id,
        'secret': 'sec_$id',
        'tipUrl': 'https://tip.live.tips/t/$id',
      };
    }
    final page = pages[args['jarId']];
    if (page == null) throw FakeFunctionsException('not-found');
    if (name == 'deleteJar') pages.remove(args['jarId']);
    if (name != 'setJarRequests') return const {};
    if (args['config'] case final Map config) {
      page.offersSongs = config['enabled'] as bool;
      return const {};
    }
    voices.add((device, args['jarId'] as String));
    final reset = args['resetBy'] as String?;
    if (args['queue'] case final Map<String, dynamic> queue) {
      if (reset == null) {
        page.songs = {...queue};
      } else {
        final same = reset == page.resetBy;
        final stored = !same || lacksRequests(page.songs, queue)
            ? await storedRequests(db, reset)
            : const <String, dynamic>{};
        page.songs = songsOfSet(same ? page.songs : {}, stored, queue);
        page.resetBy = reset;
      }
    }
    if (args['open'] case final bool open) page.open = open;
    return const {};
  }
}

Future<void> _settle() async {
  for (var i = 0; i < 80; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late LocalStore store;
  late _Server server;

  Future<ProviderContainer> device(String id,
      {bool account = true, FirebaseFirestore? firestore}) async {
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      secureStoreProvider.overrideWithValue(FakeSecureStore(
          {'${SecureStore.kRelaySecretBase}_$_band': 'sec_jar_1',
           '${SecureStore.kRelaySecretBase}_$kTestAccountId': 'sec_jar_1'})),
      initialRelaySecretProvider.overrideWithValue('sec_jar_1'),
      if (account) ...[
        firestoreProvider.overrideWithValue(firestore ?? db),
        authServiceProvider.overrideWithValue(FakeAuthService(user: _maya)),
      ],
      deviceIdProvider.overrideWithValue(id),
      tipSourceFactoryProvider.overrideWithValue(
          ({required demo, required apiKey, required jar}) => NullTipSource()),
      relayChannelFactoryProvider.overrideWithValue(
          ({required demo, required jar, required secret}) => null),
      relayClientProvider.overrideWithValue(RelayClient(
          auth: FakeRelayAuth(owned: account),
          invoke: (name, args) => server.call(id, name, args))),
    ]);
    addTearDown(container.dispose);
    container.read(appStateProvider);
    await _settle();
    return container;
  }

  DocumentReference<Map<String, dynamic>> live() =>
      db.doc('users/${_maya.uid}/live/current');

  /// The server writes a fan's request into the set, and counts it on the page.
  /// Without a [page] the fan paid on the old one, which is deleted by now.
  Future<void> request(String? page, {String id = 'fan_1'}) async {
    final sessionId = (await live().get()).data()!['sessionId'];
    final tip = Tip.relayTip(
      amountMinor: 700,
      currency: 'eur',
      method: TipMethod.revolut,
      name: 'Sam',
      message: null,
      ts: DateTime.now().millisecondsSinceEpoch,
      serial: 0,
      relayId: id,
      songId: 'sng_1',
      songTitle: 'Wonderwall',
    );
    await db
        .doc('users/${_maya.uid}/bands/$_band/sessions/$sessionId'
            '/tips/${tip.id}')
        .set({...tip.toJson(), 'updatedAtMs': 1});
    if (page != null) {
      final before = server.pages[page]!.songs['sng_1'] as Map?;
      server.pages[page]!.songs = {
        'sng_1': {
          't': (before?['t'] as int? ?? 0) + 700,
          'c': (before?['c'] as int? ?? 0) + 1,
          's': 'q',
        },
      };
    }
    await _settle();
  }

  Future<void> newLink(ProviderContainer on, {String band = _band}) async {
    await on.read(stripeKeyProvider.notifier).replaceTipPage(
        on.read(accountDataRepositoryProvider),
        band,
        on.read(relayClientProvider));
    await _settle();
  }

  Future<void> join(ProviderContainer on) async {
    final info = ActiveSessionInfo.fromData((await live().get()).data())!;
    await on.read(liveSessionProvider.notifier).join(info);
    await _settle();
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    server = _Server(db);
    store = await seededStore();
    await db.doc('users/${_maya.uid}/bands/$_band').set({
      'name': 'Maya',
      'createdAtMs': 1,
      'relayJar': _oldPage.toJson(),
      'bandSettings': const BandSettings(songRequests: _songs).toJson(),
    });
    await store.saveActiveCloudBand(_maya.uid, _band);
    await store.saveAccountsDirectory(AccountsDirectory(accounts: [
      AppAccount.localProfile(),
      AppAccount(id: _maya.uid, name: 'Maya', kind: _maya.kind),
    ], activeAccountId: _maya.uid));
  });

  void expectSameRequests() {
    expect(server.pages.keys, ['jar_2']);
    final page = server.pages['jar_2']!;
    expect(page.offersSongs, isTrue);
    expect(page.open, isTrue);
    expect(page.songs, {
      'sng_1': {'t': 700, 'c': 1, 's': 'q'},
    });
  }

  test('on the device that leads the set', () async {
    final a = await device('dev_a');
    final set = a.read(liveSessionProvider.notifier);
    await set.start(goalMinor: 10000);
    await _settle();
    await request('jar_1');
    await newLink(a);
    expectSameRequests();

    await set.stop();
    await _settle();
    expect(server.pages['jar_2']!.open, isFalse);
  });

  test('a fan pays through the old page while the new one gets its list: the '
      'vote comes over, once', () async {
    final a = await device('dev_a');
    await a.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await _settle();
    await newLink(a);
    expect(server.pages['jar_2']!.songs, isEmpty);
    await request(null);
    // The queue goes out at most every five seconds.
    await Future<void>.delayed(const Duration(milliseconds: 5100));
    await _settle();
    expectSameRequests();

    await request('jar_2', id: 'fan_2');
    await Future<void>.delayed(const Duration(milliseconds: 5100));
    await _settle();
    expect(server.pages['jar_2']!.songs, {
      'sng_1': {'t': 1400, 'c': 2, 's': 'q'},
    });
  });

  test('on another device: the leader tells the new page, and its stage shows '
      'the new code', () async {
    final a = await device('dev_a');
    await a.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await _settle();
    await request('jar_1');
    final b = await device('dev_b');
    await join(b);
    await newLink(b);
    expectSameRequests();
    expect(server.voices, isNot(contains(('dev_b', 'jar_2'))));
    expect(a.read(appStateProvider).relayJar?.tipUrl, 'https://tip.live.tips/t/jar_2');
    expect(a.read(appStateProvider).relaySecret, 'sec_jar_2');

    // Stopped on the device that does not lead.
    await b.read(liveSessionProvider.notifier).stop();
    await _settle();
    expect(server.pages['jar_2']!.open, isFalse);
  });

  test('the leader is gone before it tells the new page: the next one does',
      () async {
    final a = await device('dev_a');
    await a.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await _settle();
    await request('jar_1');
    final b = await device('dev_b');
    await join(b);
    a.dispose();
    await newLink(b);
    expect(server.pages['jar_2']!.open, isFalse);

    await live().set({
      'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch -
          CloudSessionCoordinator.staleMs -
          60000,
    }, SetOptions(merge: true));
    await _settle();
    expectSameRequests();
  });

  group('after another device has taken the lead', () {
    late ProviderContainer a, b;
    late DeviceFirestore ofA;

    /// Device A led the set, and B leads it now. A fan has asked for a song.
    /// While A is [deaf], it has heard of neither.
    Future<void> takeover({bool deaf = false}) async {
      ofA = DeviceFirestore(db)..missesTips = true;
      a = await device('dev_a', firestore: ofA);
      await a.read(liveSessionProvider.notifier).start(goalMinor: 10000);
      await _settle();
      b = await device('dev_b');
      await join(b);
      ofA.deaf = deaf;
      await live().set({
        'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch -
            CloudSessionCoordinator.staleMs -
            60000,
      }, SetOptions(merge: true));
      await _settle();
      expect((await live().get()).data()!['leaderDeviceId'], 'dev_b');
      await request('jar_1');
      server.voices.clear();
    }

    Set<String> voicesOf(String page) => {
          for (final (device, jarId) in server.voices)
            if (jarId == page) device,
        };

    test('a new link on the former leader: the new one tells the page, and a '
        'pause on either device reaches it', () async {
      await takeover();
      await newLink(a);
      expectSameRequests();
      expect(voicesOf('jar_2'), {'dev_b'});
      final sessionId = (await live().get()).data()!['sessionId'];
      expect(server.pages['jar_2']!.resetBy, sessionId);

      a.read(liveSessionProvider.notifier).setRequestsOpen(false);
      await _settle();
      expect(server.pages['jar_2']!.open, isFalse);
      expect(b.read(liveSessionProvider)!.session.requestsOpen, isFalse);

      b.read(liveSessionProvider.notifier).setRequestsOpen(true);
      await _settle();
      expectSameRequests();
    });

    test('a new link on the new leader: the former one is silent until '
        'somebody presses there', () async {
      await takeover();
      await newLink(b);
      expectSameRequests();
      expect(voicesOf('jar_2'), {'dev_b'});

      a.read(liveSessionProvider.notifier).setRequestsOpen(false);
      await _settle();
      expect(voicesOf('jar_2'), contains('dev_a'));
      expect(server.pages['jar_2']!.open, isFalse);
      a.read(liveSessionProvider.notifier).setRequestsOpen(true);
      await _settle();
      expectSameRequests();
    });

    test('a former leader that has not heard of it does not give the new page '
        'its old queue', () async {
      await takeover(deaf: true);
      expect(a.read(liveSessionProvider)!.session.tips, isEmpty);
      await newLink(a);
      expectSameRequests();
      expect(voicesOf('jar_2'), {'dev_b'});
    });

    test('a pause on a former leader that has not heard of it, right after its '
        'new link, does not take the song off', () async {
      await takeover(deaf: true);
      // The set has the new page, and the account does not answer who leads.
      final asked = Completer<void>(), answer = Completer<void>();
      ofA.beforeTransaction = () async {
        if (a.read(appStateProvider).relayJar?.jarId != 'jar_2') return;
        if (!asked.isCompleted) asked.complete();
        await answer.future;
      };
      final made = newLink(a);
      await asked.future;
      a.read(liveSessionProvider.notifier).setRequestsOpen(false);
      await _settle();
      expect(voicesOf('jar_2'), contains('dev_a'));
      ofA.beforeTransaction = null;
      answer.complete();
      await made;
      await _settle();
      expect(server.pages['jar_2']!.songs, {
        'sng_1': {'t': 700, 'c': 1, 's': 'q'},
      });
    });

    test('the new leader is gone before it tells the new page: a pause on the '
        'former one leaves the queue to whoever leads next', () async {
      await takeover();
      b.dispose();
      await newLink(a);
      expect(voicesOf('jar_2'), isEmpty);
      final set = a.read(liveSessionProvider.notifier);
      set.setRequestsOpen(false);
      await _settle();
      expect(voicesOf('jar_2'), {'dev_a'});
      expect(server.pages['jar_2']!.resetBy, isNull);
    });
  });

  test('a message to the old page that is still on its way holds nothing back '
      'and changes nothing on the new page', () async {
    final a = await device('dev_a');
    final set = a.read(liveSessionProvider.notifier);
    await set.start(goalMinor: 10000);
    await _settle();
    await request('jar_1');
    final way = server.held['jar_1'] = Completer<void>();
    set.setRequestsOpen(false);
    set.setRequestsOpen(true);
    await newLink(a);
    expectSameRequests();
    final said = server.voices.length;

    way.complete();
    await _settle();
    expectSameRequests();
    expect(server.voices, hasLength(said), reason: 'the old page is gone');
  });

  test('while the requests are paused: the new page stays closed', () async {
    final a = await device('dev_a');
    final set = a.read(liveSessionProvider.notifier);
    await set.start(goalMinor: 10000);
    await _settle();
    set.setRequestsOpen(false);
    await _settle();
    await newLink(a);
    expect(server.pages['jar_2']!.open, isFalse);
    expect(server.pages['jar_2']!.offersSongs, isTrue);

    set.setRequestsOpen(true);
    await _settle();
    expect(server.pages['jar_2']!.open, isTrue);
  });

  test('while the band takes no requests at all: switched on again, the new '
      'page has the queue of the set', () async {
    final a = await device('dev_a');
    final set = a.read(liveSessionProvider.notifier);
    Future<void> takeRequests(bool on) async {
      final app = a.read(appStateProvider);
      await a.read(appStateProvider.notifier).saveSongRequests(
          a.read(accountDataRepositoryProvider),
          app.storageId,
          app.band.songRequests.copyWith(enabled: on));
      set.setRequestsOpen(on);
      await _settle();
    }

    await set.start(goalMinor: 10000);
    await _settle();
    await request('jar_1');
    await takeRequests(false);
    await newLink(a);
    expect(server.pages['jar_2']!.open, isFalse);
    await takeRequests(true);
    expect(server.pages['jar_2']!.open, isTrue);
    expect(server.pages['jar_2']!.songs, {
      'sng_1': {'t': 700, 'c': 1, 's': 'q'},
    });
  });

  test('without an account', () async {
    await store.saveAccountsDirectory(AccountsDirectory(
        accounts: [AppAccount.localProfile()],
        activeAccountId: kLocalAccountId));
    await store.saveRelayJar(kTestAccountId, _oldPage);
    await store.saveBandSettings(
        kTestAccountId, const BandSettings(songRequests: _songs));
    final a = await device('dev_a', account: false);
    await a.read(liveSessionProvider.notifier).start(goalMinor: 10000);
    await _settle();
    await newLink(a, band: kTestAccountId);
    expect(server.pages.keys, ['jar_2']);
    expect(server.pages['jar_2']!.open, isTrue);
    expect(server.pages['jar_2']!.offersSongs, isTrue);
  });
}
