import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/migrations.dart';
import 'package:live_tips/data/repository/firestore_repository.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/domain/stripe_connection.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/tip_method.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_first_firestore.dart';
import 'helpers.dart';
import 'stripe_world.dart' show hookRefusal;
import 'uncached_tips_firestore.dart';

const _uid = 'uid_1';
const _bandId = 'acc_cloud';

TipJar _tipJar({String url = 'https://buy.stripe.com/x'}) => TipJar(
      productId: 'prod_1',
      priceId: 'price_1',
      paymentLinkId: 'plink_1',
      url: url,
      currency: 'eur',
      displayName: 'The Sondheims',
      livemode: true,
    );

RelayJar _relayJar({String? message, String? revolut = 'sondheims'}) =>
    RelayJar(
      jarId: 'jar_1',
      tipUrl: 'https://live.tips/t/jar_1',
      artistName: 'The Sondheims',
      currency: 'eur',
      message: message,
      revolutUsername: revolut,
      createdAtMs: 1751500000000,
    );

Tip _relayTip(int serial, {int ts = 1751500000000}) => Tip.relayTip(
      amountMinor: 500 + serial,
      currency: 'eur',
      method: TipMethod.mobilepay,
      name: 'Maya',
      ts: ts + serial,
      serial: serial,
    );

Tip _stripeTip(String id, {required bool livemode}) => Tip(
      id: id,
      amountMinor: 500,
      currency: 'eur',
      createdAt: DateTime.utc(2026, 7, 3),
      livemode: livemode,
    );

LiveSession _session(String id, List<Tip> tips, {int startedAtMs = 0}) =>
    LiveSession(
      id: id,
      startedAt:
          DateTime.fromMillisecondsSinceEpoch(1751500000000 + startedAtMs),
      endedAt:
          DateTime.fromMillisecondsSinceEpoch(1751500000000 + startedAtMs + 1),
      currency: 'eur',
      goalMinor: 10000,
      tips: tips,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late LocalStore local;
  late FakeSecureStore secure;
  FirestoreRepository? repo;
  late int changes;
  late List<(String, Map<String, dynamic>)> custodyCalls;
  late Object? custodyError;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = FakeFirebaseFirestore();
    local = LocalStore(await SharedPreferences.getInstance());
    secure = FakeSecureStore();
    changes = 0;
    custodyCalls = [];
    custodyError = null;
    repo = null;
  });

  tearDown(() => repo?.dispose());

  // What the server does with the band when it is told to disconnect.
  Future<Map<String, dynamic>> custody(
      String name, Map<String, dynamic> args) async {
    custodyCalls.add((name, args));
    if (custodyError case final error?) throw error;
    final band = db
        .collection('users')
        .doc(_uid)
        .collection('bands')
        .doc(args['bandId'] as String);
    await band.set({'stripeConnection': FieldValue.delete()},
        SetOptions(merge: true));
    await band.collection('secrets').doc('v1').set({
      'stripeKey': FieldValue.delete(),
      'stripeKeyDeletedAtMs': 9,
    }, SetOptions(merge: true));
    return {
      'ok': true,
      'strandedEndpoints': ['we_left'],
    };
  }

  FirestoreRepository makeRepo() => repo = FirestoreRepository(
        uid: _uid,
        db: db,
        local: local,
        resolveSecure: () => secure,
        invoke: custody,
        onChanged: () => changes++,
      );

  DocumentReference<Map<String, dynamic>> bandDoc([String id = _bandId]) =>
      db.collection('users').doc(_uid).collection('bands').doc(id);

  test('listBands mirrors the collection in creation order, skips malformed '
      'docs, and follows remote edits', () async {
    await bandDoc('acc_b').set({'name': 'Second', 'createdAtMs': 2});
    await bandDoc('acc_a').set({'name': 'First', 'createdAtMs': 1});
    await bandDoc('acc_c').set({'name': 'Third', 'createdAtMs': 3});
    await bandDoc('acc_bad').set({'name': 42, 'createdAtMs': 4});

    final repo = makeRepo();
    await pumpEventQueue();

    expect(repo.listBands().map((b) => b.id), ['acc_a', 'acc_b', 'acc_c'],
        reason: 'creation order, like the registry; the malformed doc is '
            'skipped rather than crashing the boot');
    expect(repo.listBands().first.name, 'First');

    // Another device renames a band — the mirror follows and says so.
    final before = changes;
    await bandDoc('acc_a')
        .set({'name': 'Renamed'}, SetOptions(merge: true));
    await pumpEventQueue();
    expect(repo.listBands().first.name, 'Renamed');
    expect(changes, greaterThan(before));
  });

  test('an empty from-cache snapshot leaves the repository cold — offline '
      'silence is not "no bands"', () async {
    final repo = makeRepo();
    // fake_cloud_firestore never raises a from-cache snapshot, so feed the
    // handler the one an offline boot starts with (a cold or — venue mode —
    // disabled cache).
    repo.applyBandsSnapshot(const {}, fromCache: true);

    expect(repo.isWarm, isFalse,
        reason: 'warming on it read as "this account has no bands", and a '
            'junk band got minted over the real ones and synced everywhere');
    expect(repo.listBands(), isEmpty);

    // Connectivity returns; the fake's snapshot stands in for the server's.
    await pumpEventQueue();
    expect(repo.isWarm, isTrue,
        reason: 'a server snapshot — even an empty one — is an answer');
  });

  test('the server confirming the cached bands is heard once, and later '
      'answers without a change are not', () async {
    const bands = {
      _bandId: {'name': 'Band', 'createdAtMs': 1},
    };
    final answers = CacheFirstFirestore(_uid);
    db = answers;
    await secure.writeApiKey(_bandId, 'rk_live_old');
    final repo = makeRepo();

    answers.report(bands, fromCache: true);
    await pumpEventQueue();
    expect(await secure.readApiKey(_bandId), 'rk_live_old',
        reason: 'the old key moves only on the word of the server');

    answers.report(bands, fromCache: false);
    await pumpEventQueue();
    expect(await secure.readApiKey(_bandId), isNull);
    expect(await repo.readApiKey(_bandId), 'rk_live_old');

    // The network goes and comes back, and a write is acknowledged.
    final before = changes;
    answers
      ..report(bands, fromCache: true)
      ..report(bands, fromCache: false)
      ..report(bands, fromCache: false);
    await pumpEventQueue();
    expect(changes, before, reason: 'nothing on screen has to rebuild');

    // A real change still arrives.
    answers.report(const {}, fromCache: false);
    await pumpEventQueue();
    expect(repo.listBands(), isEmpty);
    expect(changes, greaterThan(before));
  });

  test('a from-cache snapshot WITH bands warms the mirror — an offline '
      'restart still shows the cached bands', () async {
    final repo = makeRepo();
    repo.applyBandsSnapshot({
      _bandId: {'name': 'Cached Band', 'createdAtMs': 1},
    }, fromCache: true);

    expect(repo.isWarm, isTrue,
        reason: 'the cache vouches for what exists; only emptiness needs '
            'the server\'s word');
    expect(repo.listBands().single.name, 'Cached Band');
  });

  group('a device that has not heard of a change of the band on another one', () {
    const before = BandSettings(
      lastGoalMinor: 10000,
      songRequests: SongRequestSettings(
        enabled: true,
        defaultPriceMinor: 500,
        methods: ['revolut'],
        songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
        currency: 'usd',
      ),
    );
    late FirestoreRepository repo;

    /// The account has [settings], and this device still has [before].
    Future<void> changedTo(BandSettings settings) async {
      Map<String, dynamic> doc(BandSettings settings) => {
            'name': 'Neon Foxes',
            'createdAtMs': 1,
            'bandSettings': settings.toJson(),
          };
      repo = makeRepo();
      await bandDoc().set(doc(settings));
      await pumpEventQueue();
      repo.applyBandsSnapshot({_bandId: doc(before)}, fromCache: true);
      expect(repo.readBandSettings(_bandId).toJson(), before.toJson());
    }

    Future<BandSettings> stored() async => BandSettings.fromJson(
        ((await bandDoc().get()).data()!['bandSettings'] as Map).cast());
    BandSettings songs(BandSettings band,
            SongRequestSettings Function(SongRequestSettings) change) =>
        band.copyWith(songRequests: change(band.songRequests));

    test('ticks a method, and the new price stays', () async {
      final theirs = songs(before, (s) => s.copyWith(defaultPriceMinor: 5900));
      await changedTo(theirs);
      await repo.saveBandSettings(
          _bandId, songs(before, (s) => s.copyWith(methods: ['stripe'])));
      expect((await stored()).toJson(),
          songs(theirs, (s) => s.copyWith(methods: ['stripe'])).toJson());
    });

    test('changes the goal, and the songs stay', () async {
      final theirs = songs(
          before,
          (s) => s.copyWith(defaultPriceMinor: 5900, songs: const [
                SongEntry(id: 'sng_1', title: 'Wonderwall', priceMinor: 900),
              ]));
      await changedTo(theirs);
      await repo.saveBandSettings(
          _bandId, before.copyWith(lastGoalMinor: 20000));
      expect((await stored()).toJson(),
          theirs.copyWith(lastGoalMinor: 20000).toJson());
    });

    test('switches the requests on again, with prices in the old currency: '
        'they are not taken for the new one', () async {
      await changedTo(songs(
          before, (s) => s.copyWith(enabled: false, currency: 'nok')));
      final off = songs(before, (s) => s.copyWith(enabled: false));
      await repo.saveBandSettings(_bandId, off);
      await repo.saveBandSettings(_bandId, before);
      final now = (await stored()).songRequests;
      expect(now.pricedIn('nok'), isFalse);
    });

    test('changes the goal before anything was saved for the band, and the '
        'first songs from there stay', () async {
      repo = makeRepo();
      const named = {'name': 'Neon Foxes', 'createdAtMs': 1};
      await bandDoc().set({
        ...named,
        'bandSettings':
            const BandSettings(songRequests: SongRequestSettings(enabled: true, songs: [
          SongEntry(id: 'sng_1', title: 'Wonderwall'),
        ])).toJson(),
      });
      await pumpEventQueue();
      repo.applyBandsSnapshot({_bandId: named}, fromCache: true);
      await repo.saveBandSettings(
          _bandId, const BandSettings(lastGoalMinor: 20000));
      final now = await stored();
      expect(now.lastGoalMinor, 20000);
      expect(now.songRequests.enabled, isTrue);
      expect(now.songRequests.songs.single.title, 'Wonderwall');
    });
  });

  test('accountHasData answers null, not "empty", until every mirror has '
      'heard from the server', () async {
    await bandDoc()
        .collection('sessions')
        .doc('s1')
        .set(_session('s1', [_stripeTip('cs_1', livemode: true)]).toJson());

    final repo = makeRepo();
    expect(repo.accountHasData(_bandId), isNull,
        reason: 'history that exists only in Firestore must not read as '
            '"holds no data" — every caller of this method deletes on that '
            'answer');

    await pumpEventQueue();
    expect(repo.accountHasData(_bandId), isTrue);
  });

  test('from-cache empties never confirm "no data"; server snapshots do',
      () async {
    final repo = makeRepo();
    expect(repo.accountHasData(_bandId), isNull,
        reason: 'nothing has answered at all yet');

    // The offline boot: every mirror answers from an empty cache.
    repo.applyBandsSnapshot(const {}, fromCache: true);
    repo.applySessionsSnapshot(_bandId, const [], fromCache: true);
    repo.applyRelayTipsSnapshot(_bandId, const [], fromCache: true);
    expect(repo.accountHasData(_bandId), isNull,
        reason: 'a cache vouches for what exists, never for what does not');

    // Connectivity returns; the fake's snapshots stand in for the server's.
    await pumpEventQueue();
    expect(repo.accountHasData(_bandId), isFalse,
        reason: 'every mirror now has the server\'s word — empty is an '
            'answer');
  });

  test('"no data" waits until the server has said there is no disconnect mark',
      () async {
    final repo = makeRepo();
    repo.applyBandsSnapshot({
      _bandId: {'name': 'Band', 'createdAtMs': 1},
    }, fromCache: false);
    repo.applySessionsSnapshot(_bandId, const [], fromCache: false);
    repo.applyRelayTipsSnapshot(_bandId, const [], fromCache: false);
    repo.applySecretsSnapshot(_bandId, const {}, fromCache: true);
    expect(repo.accountHasData(_bandId), isNull,
        reason: 'another device may have disconnected the band meanwhile');

    repo.applySecretsSnapshot(_bandId, const {}, fromCache: false);
    expect(repo.accountHasData(_bandId), isFalse);

    repo.applySecretsSnapshot(_bandId, const {'stripeKeyDeletedAtMs': 5},
        fromCache: true);
    expect(repo.accountHasData(_bandId), isTrue);
  });

  test('a second tip page that was cut off after its secret keeps the band',
      () async {
    await bandDoc().set({'name': 'Band', 'createdAtMs': 1});
    final before = makeRepo();
    await before.deleteRelaySecret(_bandId);
    // The secret evicts the mark; the app closes before the page is saved.
    await before.writeRelaySecret(_bandId, 'secret_2');
    await before.dispose();

    final repo = makeRepo();
    repo.accountHasData(_bandId);
    await pumpEventQueue();
    expect(repo.readRelayJar(_bandId), isNull);
    expect(repo.accountHasData(_bandId), isTrue);
  });

  test('a from-cache history snapshot still proves what exists', () async {
    final repo = makeRepo();
    repo.applySessionsSnapshot(
        _bandId,
        [
          _session('s1', [_stripeTip('cs_1', livemode: true)]).toJson(),
        ],
        fromCache: true);

    expect(repo.accountHasData(_bandId), isTrue,
        reason: 'presence needs no server confirmation — the cached session '
            'is real');
  });

  test('jar writes read back synchronously — before any ack — and land in '
      'the band doc', () async {
    final repo = makeRepo();
    await pumpEventQueue();
    await repo.upsertBandEntry(
        const BandAccount(id: _bandId, name: 'Band', createdAtMs: 5));

    final pending = repo.saveTipJar(_bandId, _tipJar());
    expect(repo.readTipJar(_bandId)?.url, 'https://buy.stripe.com/x',
        reason: 'the mirror is updated before the network ack');
    await pending;
    await pumpEventQueue();

    expect(repo.readTipJar(_bandId)?.url, 'https://buy.stripe.com/x',
        reason: 'the listener echo must not undo the write');
    final data = (await bandDoc().get()).data()!;
    expect(data['name'], 'Band');
    expect((data['tipJar'] as Map)['url'], 'https://buy.stripe.com/x');
  });

  test('saveRelayJar replaces the field wholesale — cleared optionals do not '
      'resurrect under merge', () async {
    final repo = makeRepo();
    await repo.saveRelayJar(_bandId, _relayJar(message: 'Hi from the stage'));
    await pumpEventQueue();

    await repo.saveRelayJar(_bandId, _relayJar(message: null));
    await pumpEventQueue();

    expect(repo.readRelayJar(_bandId)?.message, isNull);
    final stored = (await bandDoc().get()).data()!['relayJar'] as Map;
    expect(stored.containsKey('message'), isFalse,
        reason: 'the omitted optional must be deleted from the doc, or the '
            'next snapshot would bring the old message back');
    expect(stored['revolutUsername'], 'sondheims');
  });

  test('clearTipJar deletes the field but keeps the band doc', () async {
    final repo = makeRepo();
    await repo.upsertBandEntry(
        const BandAccount(id: _bandId, name: 'Band', createdAtMs: 5));
    await repo.saveTipJar(_bandId, _tipJar());

    await repo.clearTipJar(_bandId);
    expect(repo.readTipJar(_bandId), isNull,
        reason: 'optimistic mirror update, like LocalStore');
    await pumpEventQueue();

    final data = (await bandDoc().get()).data()!;
    expect(data.containsKey('tipJar'), isFalse);
    expect(data['name'], 'Band', reason: 'the band entry itself survives');
  });

  test('relay history: appends write docs keyed by tip id, dedupe, newest '
      'first', () async {
    final repo = makeRepo();
    await repo.appendRelayHistory(_bandId, [_relayTip(0), _relayTip(1)]);
    // Relay redelivery / resumed-session replay: same tip, same id.
    await repo.appendRelayHistory(_bandId, [_relayTip(0), _relayTip(2)]);
    await pumpEventQueue();

    expect(repo.readRelayHistory(_bandId).map((t) => t.id), [
      'relay_1751500000002_2',
      'relay_1751500000001_1',
      'relay_1751500000000_0',
    ]);
    final docs = await bandDoc().collection('relayTips').get();
    expect(docs.docs, hasLength(3), reason: 'no duplicate docs');
  });

  test('relay history mirror is capped at ${LocalStore.relayHistoryCap}',
      () async {
    final col = bandDoc().collection('relayTips');
    for (var i = 0; i < LocalStore.relayHistoryCap + 5; i++) {
      await col.doc('t$i').set(_relayTip(i).toJson());
    }

    final repo = makeRepo();
    expect(repo.readRelayHistory(_bandId), isEmpty,
        reason: 'first read starts the lazy listener');
    await pumpEventQueue();

    final history = repo.readRelayHistory(_bandId);
    expect(history, hasLength(LocalStore.relayHistoryCap));
    expect(history.first.id,
        'relay_${1751500000000 + LocalStore.relayHistoryCap + 4}_'
        '${LocalStore.relayHistoryCap + 4}',
        reason: 'the newest survives; the oldest fall off the window');
  });

  test(
      'an OFF-SESSION server-written tip (#71) surfaces through the '
      'existing relayTips listener — no new plumbing, fields intact',
      () async {
    // No set is running, every device of the artist may be off: the server
    // routes the fan tip into the band\'s relayTips archive, in exactly the
    // appendRelayHistory doc shape (Tip.toJson, doc id = tip id).
    final tip = Tip.relayTip(
      amountMinor: 700,
      currency: 'eur',
      method: TipMethod.revolut,
      name: 'Sam',
      message: 'From the 03:00 crowd',
      ts: 1751500009999,
      serial: 0,
      relayId: 'srv_night',
      songId: 'sng_1',
      songTitle: 'Wonderwall',
    );
    await bandDoc()
        .collection('relayTips')
        .doc(tip.id)
        .set({...tip.toJson(), 'updatedAtMs': 1});

    // The next launch: the repository's lazy listener — the one History and
    // the home Recent-tips card already read through — delivers it.
    final repo = makeRepo();
    repo.readRelayHistory(_bandId); // first read starts the listener
    await pumpEventQueue();

    final surfaced = repo.readRelayHistory(_bandId).single;
    expect(surfaced.id, 'relay_srv_night');
    expect(surfaced.amountMinor, 700);
    expect(surfaced.method, TipMethod.revolut);
    expect(surfaced.verified, isFalse,
        reason: 'a fan-declared tip stays unverified until the artist says');
    expect(surfaced.name, 'Sam');
    expect(surfaced.message, 'From the 03:00 crowd');
    expect(surfaced.songId, 'sng_1');
    expect(surfaced.songTitle, 'Wonderwall');
    expect(surfaced.livemode, isTrue,
        reason: 'not swept at 04:00 — the tip is real, durable money now');
  });

  test('session history appends and purgeSimulatedData drops demo/test '
      'sessions', () async {
    final repo = makeRepo();
    await repo.appendSessionToHistory(_bandId,
        _session('demo', [_stripeTip('demo_1', livemode: false)]));
    await repo.appendSessionToHistory(
        _bandId,
        _session('live', [_stripeTip('cs_live_1', livemode: true)],
            startedAtMs: 1));
    await repo.appendSessionToHistory(
        _bandId,
        _session('test', [_stripeTip('cs_test_1', livemode: false)],
            startedAtMs: 2));
    await pumpEventQueue();
    expect(repo.readSessionHistory(_bandId).map((s) => s.id),
        ['demo', 'live', 'test']);

    await repo.purgeSimulatedData(_bandId);
    await pumpEventQueue();

    expect(repo.readSessionHistory(_bandId).map((s) => s.id), ['live']);
    final docs = await bandDoc().collection('sessions').get();
    expect(docs.docs.map((d) => d.id), ['live']);
  });

  test('purgeSimulatedData works without a prior history read and clears a '
      'simulated local crash snapshot', () async {
    await bandDoc().collection('sessions').doc('demo').set(
        _session('demo', [_stripeTip('demo_1', livemode: false)]).toJson());
    await local.saveActiveSession(_bandId,
        _session('demo2', [_stripeTip('demo_2', livemode: false)]), 'cur_1');

    final repo = makeRepo();
    await repo.purgeSimulatedData(_bandId);

    final docs = await bandDoc().collection('sessions').get();
    expect(docs.docs, isEmpty,
        reason: 'the purge queries the collection, not the (unstarted) '
            'mirror');
    expect(local.readActiveSession(_bandId), isNull);
    expect(local.readActiveCursor(_bandId), isNull);
  });

  // A band connected through this app: the connection names no key.
  const onDevices = {
    'name': 'Band',
    'createdAtMs': 1,
    'stripeConnection': {
      'livemode': true,
      'keyHint': 'rk_live_…0001',
      'custody': 'device',
      'connectionId': 'con_1',
      'endpointId': 'we_1',
    },
  };
  // A band whose key an older version handed to the server.
  const onServer = {
    'name': 'Band',
    'createdAtMs': 1,
    'stripeConnection': {'livemode': true, 'keyHint': 'rk_live_…0001'},
  };

  test('writeApiKey keeps the key on this device: nothing in Firestore and '
      'no call to the server', () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();

    await repo.writeApiKey(_bandId, 'rk_live_0001');
    await pumpEventQueue();

    expect(await repo.readApiKey(_bandId), 'rk_live_0001');
    expect(await secure.readDeviceKey(_bandId), 'rk_live_0001');
    expect(custodyCalls, isEmpty);
    expect(db.dump(), isNot(contains('rk_live_0001')));
    expect(local.readStripeKeyBands(_uid), contains(_bandId),
        reason: 'sign-out must find every key it has to remove');
  });

  test('deleteApiKey is local: the band stays connected', () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();
    await repo.writeApiKey(_bandId, 'rk_live_0001');

    await repo.deleteApiKey(_bandId);
    await pumpEventQueue();

    expect(await repo.readApiKey(_bandId), isNull);
    expect(custodyCalls, isEmpty);
    expect(repo.readStripeConnection(_bandId), isNotNull);
  });

  test('disconnectStripe asks the server, names what stays at Stripe and '
      'leaves the key alone', () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();
    await repo.writeApiKey(_bandId, 'rk_live_0001');

    expect(await repo.disconnectStripe(_bandId), ['we_left']);

    expect(custodyCalls.single.$1, 'stripeDisconnect');
    expect(custodyCalls.single.$2, {'bandId': _bandId});
    expect(repo.readStripeConnection(_bandId), isNull);
    expect(await repo.readApiKey(_bandId), 'rk_live_0001');
  });

  test('disconnectStripe names the connection it is about, and a refusal '
      'changes nothing here', () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();
    custodyError = hookRefusal('replaced');

    await expectLater(
        repo.disconnectStripe(_bandId, connectionId: 'conn_old'),
        throwsA(isA<StripeApiException>()));
    expect(custodyCalls.single.$2,
        {'bandId': _bandId, 'connectionId': 'conn_old'});
    expect(repo.readStripeConnection(_bandId), isNotNull);
  });

  test('a failed disconnect is not a disconnect', () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();
    custodyError = Exception('offline');

    await expectLater(repo.disconnectStripe(_bandId),
        throwsA(isA<StripeNetworkException>()));
    expect(repo.readStripeConnection(_bandId), isNotNull);
  });

  test('a snapshot older than the connect cannot flash "not connected", nor '
      'one older than the disconnect "connected"', () async {
    const before = {
      _bandId: {'name': 'Band', 'createdAtMs': 1},
    };
    const connected = {_bandId: onDevices};
    await bandDoc().set(before[_bandId]!);
    final repo = makeRepo();
    await pumpEventQueue();

    repo.noteStripeConnection(_bandId,
        StripeConnection.fromJson(
            onDevices['stripeConnection']! as Map<String, dynamic>));
    repo.applyBandsSnapshot(before, fromCache: false);
    expect(repo.readStripeConnection(_bandId), isNotNull);
    repo.applyBandsSnapshot(connected, fromCache: false);

    await repo.disconnectStripe(_bandId);
    repo.applyBandsSnapshot(connected, fromCache: false);
    expect(repo.readStripeConnection(_bandId), isNull);
    await pumpEventQueue();

    // Once a snapshot has agreed, the server is believed again.
    repo.applyBandsSnapshot(before, fromCache: false);
    repo.applyBandsSnapshot(connected, fromCache: false);
    expect(repo.readStripeConnection(_bandId), isNotNull);
  });

  test('an answer without a change does not undo what a connect made here is '
      'known to have changed', () async {
    const bands = {
      _bandId: {'name': 'Band', 'createdAtMs': 1},
    };
    final answers = CacheFirstFirestore(_uid);
    db = answers;
    final repo = makeRepo();
    answers.report(bands, fromCache: true);
    await pumpEventQueue();

    repo.noteStripeConnection(_bandId,
        StripeConnection.fromJson(
            onDevices['stripeConnection']! as Map<String, dynamic>));
    answers
      ..report(bands, fromCache: false)
      ..report(bands, fromCache: false);
    await pumpEventQueue();

    expect(repo.readStripeConnection(_bandId), isNotNull);
  });

  test('a key not sealed yet keeps working from the synced doc, and is not '
      'copied onto this device', () async {
    await bandDoc().set({'name': 'Band', 'createdAtMs': 1});
    final secrets = bandDoc().collection('secrets').doc('v1');
    await secrets.set({'stripeKey': 'rk_live_0001'});

    final repo = makeRepo();
    await pumpEventQueue();
    expect(await repo.readApiKey(_bandId), 'rk_live_0001');
    expect(await secure.readDeviceKey(_bandId), isNull);
    expect(await secure.readApiKey(_bandId), isNull);
    expect(custodyCalls, isEmpty);
  });

  test('once the server has sealed the key, the copy an older version left '
      'in this keychain goes', () async {
    await secure.writeApiKey(_bandId, 'rk_live_0001');
    await bandDoc().set(onServer);

    final repo = makeRepo();
    await pumpEventQueue();
    expect(await secure.readApiKey(_bandId), isNull);
    expect(await secure.readDeviceKey(_bandId), isNull);
    expect(await repo.readApiKey(_bandId), isNull);
    expect(custodyCalls, isEmpty);
  });

  test('a key only this device holds stays here, under its new name',
      () async {
    await secure.writeApiKey(_bandId, 'rk_live_0001');
    await bandDoc().set(
        {'name': 'Band', 'createdAtMs': 1, 'tipJar': _tipJar().toJson()});

    final repo = makeRepo();
    await pumpEventQueue();
    expect(custodyCalls, isEmpty);
    expect(await secure.readApiKey(_bandId), isNull);
    expect(await secure.readDeviceKey(_bandId), 'rk_live_0001');
    expect(await repo.readApiKey(_bandId), 'rk_live_0001');
    expect(db.dump(), isNot(contains('rk_live_0001')));
  });

  group('an old key moves to its new name:', () {
    const old = 'rk_live_0001';
    const fresh = 'rk_live_0002';

    /// The move has read the old key and stands before it writes it. Ends
    /// when the returned completer does.
    Future<(FirestoreRepository, Completer<void>)> midMove() async {
      await secure.writeApiKey(_bandId, old);
      await bandDoc().set(onDevices);
      final reached = Completer<void>();
      final goOn = Completer<void>();
      secure.beforeWrite = (_) {
        if (reached.isCompleted) return Future.value();
        reached.complete();
        return goOn.future;
      };
      final repo = makeRepo();
      await reached.future;
      return (repo, goOn);
    }

    /// The profile without an account has the band, too: its upload into the
    /// account was cut off.
    Future<void> uploadCutOff() => local.saveAccountsRegistry(
        const AccountsRegistry(accounts: [
          BandAccount(id: _bandId, name: 'Band', createdAtMs: 1),
        ], activeId: _bandId));

    test('a key saved meanwhile stays', () async {
      final (repo, goOn) = await midMove();
      final saved = repo.writeApiKey(_bandId, fresh);
      await pumpEventQueue();
      goOn.complete();
      await saved;
      await pumpEventQueue();

      expect(await secure.readDeviceKey(_bandId), fresh);
      expect(await secure.readApiKey(_bandId), isNull);
    });

    test('a key removed meanwhile stays away', () async {
      final (repo, goOn) = await midMove();
      final removed = repo.deleteApiKey(_bandId);
      await pumpEventQueue();
      goOn.complete();
      await removed;
      await pumpEventQueue();

      expect(secure.values, isEmpty);
    });

    test('a band wiped meanwhile stays wiped', () async {
      final (_, goOn) = await midMove();
      // Past the repository, as a sign-out does.
      final wiped = secure.wipeAccount(_bandId);
      await pumpEventQueue();
      goOn.complete();
      await wiped;
      await pumpEventQueue();

      expect(secure.values, isEmpty);
    });

    test('a removal that is not finished stays on the list, and the next '
        'start finishes it', () async {
      await secure.writeApiKey(_bandId, old);
      await local.addPendingSecretWipe(_bandId);
      await bandDoc().set(onDevices);

      final repo = makeRepo();
      await pumpEventQueue();
      expect(await repo.readApiKey(_bandId), isNull);
      expect(await secure.readDeviceKey(_bandId), isNull);
      expect(local.readPendingSecretWipes(), [_bandId]);

      await migrateKeychainIfNeeded(
          local, secure, const AccountsRegistry(accounts: [], activeId: ''));
      expect(secure.values, isEmpty);
      expect(local.readPendingSecretWipes(), isEmpty);
    });

    test('a removal that fails during the move stays on the list', () async {
      final (repo, goOn) = await midMove();
      await local.addPendingSecretWipe(_bandId);
      goOn.complete();
      await pumpEventQueue();

      expect(local.readPendingSecretWipes(), [_bandId]);
      expect(await repo.readApiKey(_bandId), isNull);
    });

    test('the server has the key: the copy of the profile without an account '
        'stays', () async {
      await uploadCutOff();
      await secure.writeApiKey(_bandId, old);
      await bandDoc().set(onServer);

      makeRepo();
      await pumpEventQueue();
      expect(await secure.readApiKey(_bandId), old);
      expect(await secure.readDeviceKey(_bandId), isNull);
    });

    test('the devices have the key: the account gets it, and the profile '
        'without an account keeps its copy', () async {
      await uploadCutOff();
      await secure.writeApiKey(_bandId, old);
      await bandDoc().set(onDevices);

      final repo = makeRepo();
      await pumpEventQueue();
      expect(await secure.readApiKey(_bandId), old);
      expect(await repo.readApiKey(_bandId), old);
      expect(await secure.readDeviceKey(_bandId), old);
      await repo.dispose();

      // The upload came to its end: the next start takes the copy.
      await local.saveAccountsRegistry(
          const AccountsRegistry(accounts: [], activeId: ''));
      makeRepo();
      await pumpEventQueue();
      expect(await secure.readApiKey(_bandId), isNull);
      expect(await secure.readDeviceKey(_bandId), old);
    });

    for (final stop in ['before the new name is written', 'before the old '
        'name goes']) {
      test('stopped $stop, the next start finishes it', () async {
        await secure.writeApiKey(_bandId, old);
        await bandDoc().set(onDevices);
        Future<void> fail() async => throw Exception('keychain unavailable');
        if (stop.contains('new')) {
          secure.beforeWrite = (_) => fail();
        } else {
          secure.beforeDeleteApiKey = fail;
        }
        final first = makeRepo();
        await pumpEventQueue();
        expect(await secure.readApiKey(_bandId), old);
        expect(await first.readApiKey(_bandId), old);
        await first.dispose();

        secure
          ..beforeWrite = null
          ..beforeDeleteApiKey = null;
        final next = makeRepo();
        await pumpEventQueue();
        expect(await secure.readApiKey(_bandId), isNull);
        expect(await secure.readDeviceKey(_bandId), old);
        expect(await next.readApiKey(_bandId), old);
      });
    }
  });

  test('the mirror serves reads while the keychain is locked, then backfills '
      'it', () async {
    await bandDoc().set({'name': 'Band', 'createdAtMs': 1});
    secure.failing = true; // locked from the start: no write-through either

    final repo = makeRepo();
    await pumpEventQueue();
    await bandDoc()
        .collection('secrets')
        .doc('v1')
        .set({'relaySecret': 'sec_cloud'});
    await pumpEventQueue();

    expect(await repo.readRelaySecret(_bandId), 'sec_cloud',
        reason: 'the mirror is exactly for the moments the keychain is not '
            'available');

    secure.failing = false;
    expect(await repo.readRelaySecret(_bandId), 'sec_cloud');
    await pumpEventQueue();
    expect(await secure.readRelaySecret(_bandId), 'sec_cloud',
        reason: 'a mirror hit backfills the keychain for the fast path');
  });

  // A second "device": its own keychain over the same account's Firestore.
  (FirestoreRepository, FakeSecureStore) makeDeviceB() {
    final secureB = FakeSecureStore();
    final repoB = FirestoreRepository(
      uid: _uid,
      db: db,
      local: local,
      resolveSecure: () => secureB,
      invoke: custody,
    );
    addTearDown(repoB.dispose);
    return (repoB, secureB);
  }

  test('a Stripe disconnect made here counts before the server\'s mark arrives',
      () async {
    await bandDoc().set(onDevices);
    final repo = makeRepo();
    await pumpEventQueue();
    await repo.disconnectStripe(_bandId);
    repo.applySecretsSnapshot(_bandId, const {}, fromCache: false);
    expect(repo.readStripeConnection(_bandId), isNull);
    expect(repo.accountHasData(_bandId), isTrue);
  });

  test('disconnecting Stripe on one device disconnects the other, which '
      'keeps its key', () async {
    await bandDoc().set(onDevices);
    final repoA = makeRepo();
    final (repoB, secureB) = makeDeviceB();
    await pumpEventQueue();
    await repoB.writeApiKey(_bandId, 'rk_live_0001');
    expect(repoB.readStripeConnection(_bandId), isNotNull);

    await repoA.disconnectStripe(_bandId);
    await pumpEventQueue();

    expect(repoB.readStripeConnection(_bandId), isNull);
    expect(await secureB.readDeviceKey(_bandId), 'rk_live_0001',
        reason: 'the server\'s mark is never a reason to delete a key');
  });

  test('the mark of a disconnect does not delete a key this device got later',
      () async {
    await bandDoc().set(onDevices);
    await bandDoc().collection('secrets').doc('v1').set({
      'stripeKeyDeletedAtMs': 5,
      'updatedAtMs': 5,
    });
    await secure.writeDeviceKey(_bandId, 'rk_live_0002');

    final repo = makeRepo();
    await pumpEventQueue();
    await bandDoc().collection('secrets').doc('v1').set({
      'stripeKeyDeletedAtMs': 6,
      'updatedAtMs': 6,
    });
    await pumpEventQueue();

    expect(await repo.readApiKey(_bandId), 'rk_live_0002');
  });

  test('deleteRelaySecret rides the same tombstone mechanism', () async {
    await bandDoc().set({'name': 'Band', 'createdAtMs': 1});
    final repoA = makeRepo();
    final (repoB, secureB) = makeDeviceB();
    await repoA.writeRelaySecret(_bandId, 'sec_1');
    await pumpEventQueue();
    expect(await secureB.readRelaySecret(_bandId), 'sec_1');

    await repoA.deleteRelaySecret(_bandId);
    await pumpEventQueue();

    expect(await secureB.readRelaySecret(_bandId), isNull,
        reason: 'forgetting the relay jar must forget its secret on every '
            'device');
    expect(await repoB.readRelaySecret(_bandId), isNull);
  });

  test('wipeAccountData removes every doc and the local snapshot', () async {
    final repo = makeRepo();
    await repo.upsertBandEntry(
        const BandAccount(id: _bandId, name: 'Band', createdAtMs: 5));
    await repo.saveTipJar(_bandId, _tipJar());
    await repo.appendSessionToHistory(
        _bandId, _session('live', [_stripeTip('cs_1', livemode: true)]));
    await repo.appendRelayHistory(_bandId, [_relayTip(0)]);
    await repo.writeApiKey(_bandId, 'rk_live_1');
    await repo.saveActiveSession(_bandId, _session('active', const []), 'c1');
    await pumpEventQueue();
    expect(repo.accountHasData(_bandId), isTrue);

    await repo.wipeAccountData(_bandId);
    await pumpEventQueue();

    expect((await bandDoc().get()).exists, isFalse);
    expect((await bandDoc().collection('sessions').get()).docs, isEmpty);
    expect((await bandDoc().collection('relayTips').get()).docs, isEmpty);
    expect(
        (await bandDoc().collection('secrets').doc('v1').get()).exists, isFalse);
    expect(local.readActiveSession(_bandId), isNull,
        reason: 'the device-local crash snapshot goes with the band');
    expect(repo.accountHasData(_bandId), isFalse);
    expect(repo.listBands(), isEmpty);

    await repo.wipeAccountSecrets(_bandId);
    expect(await secure.readDeviceKey(_bandId), isNull);
  });

  test('wipeAccountData refuses a cache-backed listing: offline it throws '
      'and deletes NOTHING', () async {
    final repo = makeRepo();
    await repo.upsertBandEntry(
        const BandAccount(id: _bandId, name: 'Band', createdAtMs: 5));
    await repo.appendSessionToHistory(
        _bandId, _session('live', [_stripeTip('cs_1', livemode: true)]));
    await repo.appendRelayHistory(_bandId, [_relayTip(0)]);
    await pumpEventQueue();

    // Offline. The real client's server-sourced get throws `unavailable`
    // instead of quietly answering from a partial cache — the fake serves
    // the truth for every get, so the seam raises what the plugin would.
    // (A cache-backed listing here once let docs this device never synced
    // survive the batch, stranding an undeletable history under a deleted
    // band doc.)
    repo.serverGetOverride = (query) => throw FirebaseException(
        plugin: 'cloud_firestore', code: 'unavailable');

    await expectLater(repo.wipeAccountData(_bandId),
        throwsA(isA<FirebaseException>()),
        reason: 'a wipe that cannot enumerate authoritatively must fail '
            'loudly, never run over whatever happens to be cached');

    expect((await bandDoc().get()).exists, isTrue,
        reason: 'nothing may be deleted on a refusal — a deleted band doc '
            'over surviving history is exactly the orphan the server-sourced '
            'listing exists to prevent');
    expect((await bandDoc().collection('sessions').get()).docs, hasLength(1));
    expect((await bandDoc().collection('relayTips').get()).docs, hasLength(1));

    // Connectivity returns: the same wipe now completes.
    repo.serverGetOverride = null;
    await repo.wipeAccountData(_bandId);
    expect((await bandDoc().get()).exists, isFalse);
    expect((await bandDoc().collection('sessions').get()).docs, isEmpty);
  });

  test('the active-session crash snapshot lives in LocalStore, never in '
      'Firestore', () async {
    final repo = makeRepo();
    await repo.saveActiveSession(
        _bandId, _session('active', const []), 'cur_1');
    await pumpEventQueue();

    expect(repo.readActiveSession(_bandId)?.id, 'active');
    expect(repo.readActiveCursor(_bandId), 'cur_1');
    expect(local.readActiveSession(_bandId)?.id, 'active',
        reason: 'delegated to LocalStore verbatim');
    final bands = await db.collection('users').doc(_uid).collection('bands').get();
    expect(bands.docs, isEmpty, reason: 'nothing was synced');

    await repo.clearActiveSession(_bandId);
    expect(repo.readActiveSession(_bandId), isNull);
  });

  group('settings of a device that has not heard of a change on another one', () {
    DocumentReference<Map<String, dynamic>> doc(String id) =>
        db.collection('users').doc(_uid).collection('settings').doc(id);
    const before = AppSettings(
      localeCode: 'de',
      stage: StageSettings(
          scene: JarScene.concert,
          vessel: JarVessel.jar1,
          capacityOverrideMinor: 5000),
    );

    /// Another device makes [theirs] of the settings, and this one [ours]
    /// without having heard of it. Returns what a third device reads.
    Future<AppSettings> both(AppSettings Function(AppSettings) theirs,
        AppSettings Function(AppSettings) ours,
        {bool saved = true}) async {
      final there = makeRepo();
      await pumpEventQueue();
      if (saved) await there.saveSettings(before);
      final here = makeRepo();
      await pumpEventQueue();
      final heard = {
        for (final id in ['app', 'stageLook'])
          id: ?(await doc(id).get()).data(),
      };
      // From here on it hears nothing new.
      await here.dispose();
      here.applySettingsSnapshot(heard, fromCache: true);
      await there.saveSettings(theirs(there.readSettings()));
      await here.saveSettings(ours(here.readSettings()));
      final third = makeRepo();
      await pumpEventQueue();
      return third.readSettings();
    }

    AppSettings stage(
            AppSettings s, StageSettings Function(StageSettings) change) =>
        s.copyWith(stage: change(s.stage));

    test('a new colour here, a new language and scene there: all stay',
        () async {
      final now = await both(
          (s) => stage(s, (g) => g.copyWith(scene: JarScene.fair))
              .copyWith(localeCode: 'fi'),
          (s) => stage(s, (g) => g.copyWith(theme: JarTheme.rosePulse)));
      expect(now.localeCode, 'fi');
      expect(now.stage.scene, JarScene.fair);
      expect(now.stage.theme, JarTheme.rosePulse);
    });

    test('a new vessel here and a new scene there, which older apps do not '
        'know: both stay', () async {
      final now = await both(
          (s) => stage(s, (g) => g.copyWith(scene: JarScene.fair)),
          (s) => stage(
              s,
              (g) => g.copyWith(
                  vessel: JarVessel.hat, clearCapacityOverride: true)));
      expect(now.stage.scene, JarScene.fair);
      expect(now.stage.vessel, JarVessel.hat);
      expect(now.stage.capacityOverrideMinor, isNull);
    });

    test('the scene picked here last wins, also with the same name for older '
        'apps', () async {
      final now = await both(
          (s) => stage(s, (g) => g.copyWith(scene: JarScene.fair)),
          (s) => stage(s, (g) => g.copyWith(scene: JarScene.pub)));
      expect(now.stage.scene, JarScene.pub);
    });

    test('an amount belongs to the vessel it was set for', () async {
      final now = await both(
          (s) => stage(
              s,
              (g) => g.copyWith(
                  vessel: JarVessel.hat, clearCapacityOverride: true)),
          (s) => stage(s, (g) => g.copyWith(capacityOverrideMinor: 9000)));
      expect(now.stage.vessel, JarVessel.jar1);
      expect(now.stage.capacityOverrideMinor, 9000);
    });

    test('also when they are the first the account ever saved', () async {
      final now = await both(
          (s) => stage(s,
                  (g) => g.copyWith(scene: JarScene.fair, soundEnabled: false))
              .copyWith(localeCode: 'fi'),
          (s) => stage(s, (g) => g.copyWith(theme: JarTheme.rosePulse)),
          saved: false);
      expect(now.localeCode, 'fi');
      expect(now.stage.scene, JarScene.fair);
      expect(now.stage.soundEnabled, isFalse);
      expect(now.stage.theme, JarTheme.rosePulse);
    });

    test('back to the language of the device, and that is kept', () async {
      final now = await both(
          (s) => s.copyWith(themeMode: AppThemeMode.dark),
          (s) => s.copyWith(localeCode: null));
      expect(now.localeCode, isNull);
      expect(now.themeMode, AppThemeMode.dark);
    });
  });

  test('settings: local fallback before the first snapshot, mirror after, '
      'whole-doc save', () async {
    await local.saveSettings(
        const AppSettings(themeMode: AppThemeMode.dark));
    final repo = makeRepo();
    await pumpEventQueue();
    expect(repo.readSettings().themeMode, AppThemeMode.dark,
        reason: 'no cloud settings yet — the local copy keeps the theme '
            'from flashing');

    final settingsDoc =
        db.collection('users').doc(_uid).collection('settings').doc('app');
    await settingsDoc.set(const AppSettings(
            themeMode: AppThemeMode.light, localeCode: 'de')
        .toJson());
    await pumpEventQueue();
    expect(repo.readSettings().themeMode, AppThemeMode.light);
    expect(repo.readSettings().localeCode, 'de');

    // Back to the device language: the save must shed localeCode entirely.
    await repo.saveSettings(
        const AppSettings(themeMode: AppThemeMode.light));
    expect(repo.readSettings().localeCode, isNull);
    await pumpEventQueue();
    expect((await settingsDoc.get()).data()!.containsKey('localeCode'),
        isFalse);
  });

  group('stage look', () {
    CollectionReference<Map<String, dynamic>> settingsCol() =>
        db.collection('users').doc(_uid).collection('settings');
    Future<Map<String, dynamic>?> stored(String id) async =>
        (await settingsCol().doc(id).get()).data();

    // What the app before the new scenes does on every save: it replaces the
    // whole document with the names it knows.
    Future<void> olderAppSaves(StageSettings stage, {String? locale}) async {
      await settingsCol().doc('app').set(
          AppSettings(stage: stage, localeCode: locale).toJson());
      await pumpEventQueue();
    }

    const fairAndHat =
        StageSettings(scene: JarScene.fair, vessel: JarVessel.hat);
    const pubAndMug =
        StageSettings(scene: JarScene.pub, vessel: JarVessel.mug);

    test('older apps get the stand-ins and cannot erase the choice', () async {
      final repo = makeRepo();
      await pumpEventQueue();
      await repo.saveSettings(const AppSettings(stage: fairAndHat));
      await pumpEventQueue();

      final app = (await stored('app'))!;
      expect(app['stage'], containsPair('scene', 'pub'));
      expect(app['stage'], containsPair('vessel', 'mug'));
      expect(await stored('stageLook'), containsPair('scene', 'fair'));

      await olderAppSaves(pubAndMug.copyWith(railWidth: 500), locale: 'fi');
      expect(repo.readSettings().stage, fairAndHat.copyWith(railWidth: 500));
      expect(repo.readSettings().localeCode, 'fi');

      await olderAppSaves(pubAndMug.copyWith(scene: JarScene.street));
      expect(repo.readSettings().stage.scene, JarScene.street,
          reason: 'picked on purpose on the older device');
      expect(repo.readSettings().stage.vessel, JarVessel.hat);
    });

    test('a save that keeps the look leaves the second document alone',
        () async {
      await settingsCol().doc('stageLook').set({
        'scene': 'castle',
        'sceneStandIn': 'pub',
        'updatedAtMs': 1,
      });
      await olderAppSaves(pubAndMug);
      final repo = makeRepo();
      await pumpEventQueue();

      final before = repo.readSettings();
      expect(before.stage.scene, JarScene.pub);
      await repo.saveSettings(before.copyWith(localeCode: 'de'));
      expect(await stored('app'), containsPair('localeCode', 'de'));
      expect(await stored('stageLook'),
          {'scene': 'castle', 'sceneStandIn': 'pub', 'updatedAtMs': 1});
    });

    test('a small change keeps the look from another device',
        () async {
      final repo = makeRepo();
      await pumpEventQueue();
      await repo.saveSettings(const AppSettings());

      // Another device picks the fair and the hat while this one is on stage.
      await settingsCol().doc('stageLook').set({
        'scene': 'fair',
        'sceneStandIn': 'pub',
        'vessel': 'hat',
        'vesselStandIn': 'mug',
      });
      await olderAppSaves(pubAndMug);

      // The artist drags the QR panel here.
      final newest = repo.readSettings();
      await repo.saveSettings(newest.copyWith(
          stage: newest.stage.copyWith(railWidth: 500)));
      await pumpEventQueue();
      expect(repo.readSettings().stage, fairAndHat.copyWith(railWidth: 500));
      expect(await stored('stageLook'), containsPair('vessel', 'hat'));
    });

    test('nothing is written before the documents have loaded', () async {
      await settingsCol().doc('stageLook').set({
        'scene': 'fair',
        'sceneStandIn': 'pub',
      });
      await settingsCol().doc('app').set(const AppSettings(
              stage: pubAndMug, themeMode: AppThemeMode.dark)
          .toJson());
      final repo = makeRepo();

      // Right after the start: what is on screen are the local defaults.
      final before = repo.readSettings();
      await repo.saveSettings(before.copyWith(localeCode: 'de'));
      expect(repo.readSettings().localeCode, 'de');
      expect((await stored('app'))!.containsKey('localeCode'), isFalse);

      await pumpEventQueue();
      expect(repo.readSettings().stage.scene, JarScene.fair);
      expect(repo.readSettings().themeMode, AppThemeMode.dark);
      expect(await stored('app'), containsPair('localeCode', 'de'));
      expect(await stored('stageLook'), containsPair('scene', 'fair'));
    });

    test('a cache without the second document does not prove it is missing',
        () async {
      final app = const AppSettings(stage: pubAndMug).toJson();
      // Never let the listener speak: this device is offline.
      final repo = makeRepo();
      await repo.dispose();
      await settingsCol().doc('app').set(app);
      repo.applySettingsSnapshot({'app': app}, fromCache: true);

      // Everything every app knows is saved at once, the hat waits.
      final before = repo.readSettings();
      await repo.saveSettings(
        before.copyWith(
          localeCode: 'de',
          stage: before.stage
              .copyWith(vessel: JarVessel.hat, theme: JarTheme.rosePulse),
        ));
      expect(repo.readSettings().stage.vessel, JarVessel.hat);
      expect(await stored('app'), containsPair('localeCode', 'de'));
      expect(await stored('stageLook'), isNull);

      // The server has a scene from another device. Both choices stay.
      final look = {'scene': 'fair', 'sceneStandIn': 'pub'};
      await settingsCol().doc('stageLook').set(look);
      repo.applySettingsSnapshot(
          {'app': (await stored('app'))!, 'stageLook': look},
          fromCache: false);
      await pumpEventQueue();
      expect(repo.readSettings().stage,
          fairAndHat.copyWith(theme: JarTheme.rosePulse));
      expect(await stored('stageLook'), containsPair('scene', 'fair'));
      expect(await stored('stageLook'), containsPair('vessel', 'hat'));
    });

    test('an empty cache says nothing about the settings', () async {
      final repo = makeRepo();
      await repo.dispose();
      repo.applySettingsSnapshot(const {}, fromCache: true);
      await repo.saveSettings(const AppSettings(stage: fairAndHat));
      expect(await stored('app'), isNull);
      expect(await stored('stageLook'), isNull);

      // The server confirms that there are none: now both are written.
      repo.applySettingsSnapshot(const {}, fromCache: false);
      await pumpEventQueue();
      expect(await stored('stageLook'), containsPair('vessel', 'hat'));
      expect(repo.readSettings().stage, fairAndHat);
    });

    test('settings taken along into a new account keep the look', () async {
      await local.saveSettings(const AppSettings(stage: fairAndHat));
      final repo = makeRepo();
      await pumpEventQueue();
      final before = repo.readSettings();
      expect(before.stage, fairAndHat);
      await repo.saveSettings(before.copyWith(localeCode: 'de'));
      expect(await stored('stageLook'), containsPair('scene', 'fair'));
    });
  });

  test("the bell's query ends when History's has answered, not before: a "
      'shared device keeps no copy of its tips', () async {
    final answers = UncachedTipsFirestore();
    db = answers;
    List<Map<String, dynamic>> tips(int from, int to) => [
          for (var i = to; i >= from; i--)
            Tip(
              id: 'cs_$i',
              amountMinor: 500,
              currency: 'eur',
              createdAt: DateTime.fromMillisecondsSinceEpoch(i * 1000),
              livemode: false,
            ).toJson(),
        ];
    final repo = makeRepo()..keepNewestTips(_bandId);
    answers.answer(100, tips(51, 150));
    await pumpEventQueue();

    // History opens. Its query has not answered yet, a tip comes.
    expect(repo.readRelayHistory(_bandId), hasLength(100));
    await pumpEventQueue();
    expect(answers.running, {100, LocalStore.relayHistoryCap});
    answers.answer(100, tips(52, 151));
    await pumpEventQueue();
    expect(repo.readRelayHistory(_bandId).first.id, 'cs_151');

    // Both hear of the next one, History's query first.
    answers
      ..answer(LocalStore.relayHistoryCap, tips(1, 152))
      ..answer(100, tips(53, 152));
    await pumpEventQueue();
    expect(repo.readRelayHistory(_bandId), hasLength(152));
    expect(answers.running, {LocalStore.relayHistoryCap});

    // The bell asks again: the whole history is there already.
    repo.keepNewestTips(_bandId);
    expect(answers.running, {LocalStore.relayHistoryCap});
  });

  test('the active band id is a device pref keyed by uid', () async {
    final repo = makeRepo();
    expect(repo.readActiveBandId(), isNull);

    await repo.saveActiveBandId(_bandId);

    expect(repo.readActiveBandId(), _bandId);
    expect(local.readActiveCloudBand(_uid), _bandId);
    expect(local.prefs.getString('active_band_v1_$_uid'), _bandId,
        reason: 'device-local, never in Firestore');
  });

  test('removeBandEntry deletes the band doc', () async {
    final repo = makeRepo();
    await repo.upsertBandEntry(
        const BandAccount(id: _bandId, name: 'Band', createdAtMs: 5));
    await pumpEventQueue();
    expect(repo.listBands(), hasLength(1));

    await repo.removeBandEntry(_bandId);
    await pumpEventQueue();

    expect(repo.listBands(), isEmpty);
    expect((await bandDoc().get()).exists, isFalse);
  });
}
