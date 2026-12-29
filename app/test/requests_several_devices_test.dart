import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/state/cloud_session_coordinator.dart';

import 'offline_world.dart';

/// TIP-157: the votes on the fan page, and whether it takes requests, in a set
/// with several devices.

const _songs = SongRequestSettings(
  enabled: true,
  defaultPriceMinor: 700,
  methods: ['revolut'],
  songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
  currency: 'usd',
);
const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://tip.live.tips/t/jar_1',
  artistName: 'The Sondheims',
  currency: 'usd',
  revolutUsername: 'maya',
  createdAtMs: 1,
);
const _paid = {
  'sng_1': {'t': 700, 'c': 1, 's': 'q'},
};

void main() {
  void accountTest(
          String name, Future<void> Function(OfflineWorld w, TipPages p) body,
          {bool requests = true}) =>
      offlineTest(name, (w) async {
        final pages = w.pages = TipPages(w.db);
        pages.songs['jar_1'] = {
          'last_night': {'t': 900, 'c': 3, 's': 'q'},
        };
        w.keys['${SecureStore.kRelaySecretBase}_$band'] = 'sec_1';
        await w.db.doc('users/$uid/bands/$band').update({
          'relayJar': _jar.toJson(),
          if (requests)
            'bandSettings': const BandSettings(songRequests: _songs).toJson(),
        });
        await body(w, pages);
      });

  /// The leader has been silent for so long that another device may lead.
  Future<void> leadRunsOut(OfflineWorld w) => w.live.update({
        'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch -
            CloudSessionCoordinator.staleMs -
            60000,
      });

  accountTest(
      'requests switched on by a second device: last night\'s songs go, and '
      'the paid one stays when the first device leads again', (w, p) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    await a.goLive();
    final set = a.stage!.session.id;
    final b = await w.device('dev_b');
    await b.join();

    a.firestore.offline();
    await leadRunsOut(w);
    await w.wait(const Duration(seconds: 10));
    expect((await w.liveData())['leaderDeviceId'], 'dev_b');
    b.controller.setRequestsOpen(true);
    await w.wait();
    expect(p.open['jar_1'], isTrue);
    expect(p.songs['jar_1'], isEmpty);
    await p.request('jar_1', set, 'relay_1');
    await w.wait();

    b.close();
    await leadRunsOut(w);
    a.firestore.online();
    await w.wait(const Duration(seconds: 20));
    expect((await w.liveData())['leaderDeviceId'], 'dev_a');
    expect(p.heard.last['resetBy'], set);
    expect(p.songs['jar_1'], _paid);
    expect(p.open['jar_1'], isTrue);
  }, requests: false);

  accountTest(
      'the first message of a set fails and the lead is lost: a press from '
      'another device does not bring the old queue', (w, p) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    p.refuses = 'internal';
    await a.goLive();
    final set = a.stage!.session.id;
    // Another device leads now, and a fan pays. A has heard of neither.
    a.firestore.deaf = true;
    await w.live.update({
      'leaderDeviceId': 'dev_b',
      'leaderLeaseUntilMs': DateTime.now()
          .add(const Duration(minutes: 5))
          .millisecondsSinceEpoch,
    });
    a.firestore.offline();
    await p.request('jar_1', set, 'relay_1');
    a.firestore.online();
    p.refuses = null;
    p.heard.clear();
    // Requests are paused there, and A hears of that press first of all.
    a.firestore.deaf = false;
    await w.live.update({
      'requests': {'open': false, 'statuses': <String>[], 'updatedAtMs': 1},
    });
    for (var i = 0; i < 40; i++) {
      await w.tester.pump();
    }
    expect(a.stage!.session.tips, isEmpty);
    expect(p.heard.single['resetBy'], set);
    expect(p.heard.single['queue'], isEmpty);
    expect(p.songs['jar_1'], _paid);
    expect(p.open['jar_1'], isFalse);
  });
}
