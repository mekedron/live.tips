import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';

import 'offline_world.dart';

/// TIP-150: a leader that was away and has lost the lead still speaks to the fan
/// page. Whatever overtakes what, the page ends like the apps.
void main() {
  void pressTest(
          String name, Future<void> Function(OfflineWorld w, TipPages p) body) =>
      offlineTest(name, (w) async {
        final pages = w.pages = TipPages();
        w.keys['${SecureStore.kRelaySecretBase}_$band'] = 'sec_1';
        await w.db.doc('users/$uid/bands/$band').update({
          'relayJar': const RelayJar(
            jarId: 'jar_1',
            tipUrl: 'https://tip.live.tips/t/jar_1',
            artistName: 'The Sondheims',
            currency: 'usd',
            revolutUsername: 'maya',
            createdAtMs: 1,
          ).toJson(),
          'bandSettings': const BandSettings(
            songRequests: SongRequestSettings(
              enabled: true,
              defaultPriceMinor: 700,
              methods: ['revolut'],
              songs: [SongEntry(id: 'sng_1', title: 'Wonderwall')],
              currency: 'usd',
            ),
          ).toJson(),
        });
        await body(w, pages);
      });

  /// The first of the devices has led, was away, and is back. The second leads.
  Future<List<Device>> devices(OfflineWorld w, int count) async {
    final a = await w.device('dev_a');
    await a.goLive();
    a.firestore.offline();
    final others = <Device>[];
    for (final id in ['dev_b', 'dev_c'].take(count - 1)) {
      final d = await w.device(id);
      await d.join();
      others.add(d);
      if (id != 'dev_b') continue;
      await w.live.update({
        'leaderLeaseUntilMs': DateTime.now()
            .subtract(const Duration(minutes: 3))
            .millisecondsSinceEpoch,
      });
      await w.wait(const Duration(seconds: 5));
      expect((await w.liveData())['leaderDeviceId'], 'dev_b');
    }
    a.firestore.online();
    await a.firestore.hear(fromCache: false);
    await w.wait(const Duration(seconds: 10));
    return [a, ...others];
  }

  pressTest(
      'an older press of the former leader arrives last, before the news of '
      'the newer one', (w, p) async {
    final [a, b] = await devices(w, 2);
    a.firestore.deaf = true;
    p.holds = true;
    a.controller.setRequestsOpen(false);
    await w.wait();
    p.holds = false;
    final [ofA, ...ofB] = p.held;
    for (final message in ofB) {
      message.complete();
    }
    await w.wait();
    b.controller.setRequestsOpen(true);
    await w.wait();
    expect(p.open['jar_1'], isTrue);
    ofA.complete();
    await w.wait();
    expect(p.open['jar_1'], isFalse, reason: 'nobody can know better yet');

    a.firestore.deaf = false;
    await a.firestore.hear(fromCache: false);
    await w.wait(const Duration(seconds: 5));
    expect(a.stage!.session.requestsOpen, isTrue);
    expect(p.open['jar_1'], isTrue);
  });

  // TIP-135: a press of the other device, passed on, overtakes the next one.
  pressTest('what the former leader passes on arrives late', (w, p) async {
    final [a, b] = await devices(w, 2);
    b.controller.setRequestsOpen(false);
    await w.wait();
    p.heard.clear();
    // Only messages of the former leader are held.
    p.holds = true;
    b.controller.setRequestsOpen(true);
    await w.wait();
    p.holds = false;
    expect(p.held, hasLength(2));
    b.controller.setRequestsOpen(false);
    await w.wait();
    for (final message in p.held) {
      message.complete();
    }
    await w.wait(const Duration(seconds: 30));
    expect(a.stage!.session.requestsOpen, isFalse);
    expect(p.open['jar_1'], isFalse);
    final said = p.heard.length;
    await w.wait(const Duration(minutes: 2));
    expect(p.heard, hasLength(said));
  });

  for (final count in [2, 3]) {
    pressTest('$count devices, presses and delays by chance: the page ends like '
        'the apps, and the messages stop', (w, p) async {
      final all = await devices(w, count);
      for (var seed = 0; seed < 40; seed++) {
        final chance = Random(seed);
        Duration upTo(int seconds) =>
            Duration(milliseconds: chance.nextInt(seconds * 1000));
        for (final d in all) {
          d.firestore.newsTake = () => upTo(20);
        }
        p.messagesTake = () => upTo(12);
        // The former leader first, or no message of its own can be late.
        for (var i = 0; i < 3 + chance.nextInt(2); i++) {
          final d = i == 0 ? all.first : all[chance.nextInt(all.length)];
          d.controller.setRequestsOpen(!d.stage!.session.requestsOpen);
          await w.wait(Duration(seconds: chance.nextInt(3)));
        }
        // Slow messages are repeated. A minute without any is the end.
        var said = -1;
        for (var i = 0; i < 10 && said != p.heard.length; i++) {
          said = p.heard.length;
          await w.wait(const Duration(minutes: 1));
        }
        expect(p.heard, hasLength(said), reason: 'seed $seed');
        final open = ((await w.liveData())['requests'] as Map)['open'];
        for (final d in all) {
          expect(d.stage!.session.requestsOpen, open, reason: 'seed $seed');
        }
        expect(p.open['jar_1'], open, reason: 'seed $seed');
      }
    });
  }
}
