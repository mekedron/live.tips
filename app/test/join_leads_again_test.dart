import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';

import 'offline_world.dart';

/// TIP-150: the app is reloaded during a set, and the artist taps "Join". The
/// device that led leads again at once, so its next press reaches the fan page.
void main() {
  void joinTest(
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

  Future<Object?> leader(OfflineWorld w) async =>
      (await w.liveData())['leaderDeviceId'];

  Future<void> leaseOf(OfflineWorld w, String device, Duration left) =>
      w.live.update({
        'leaderDeviceId': device,
        'leaderLeaseUntilMs':
            DateTime.now().add(left).millisecondsSinceEpoch,
      });

  List<Object?> said(TipPages p) =>
      [for (final message in p.heard) ?message['open']];

  joinTest('alone: the press after a reload and "Join" reaches the fans',
      (w, p) async {
    var a = await w.device('dev_a');
    await a.goLive();
    a = await a.restart('dev_a');
    p.heard.clear();
    await a.join();
    expect(a.stage!.session.requestsOpen, isTrue);
    expect(said(p), isNot(contains(false)));

    a.controller.setRequestsOpen(false);
    await w.wait();
    expect(p.open['jar_1'], isFalse);
    a.controller.setRequestsOpen(true);
    await w.wait();
    expect(p.open['jar_1'], isTrue);

    // It serves the set, too.
    final lease = (await w.liveData())['leaderLeaseUntilMs'] as int;
    await w.tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)));
    await w.wait(const Duration(seconds: 8));
    expect((await w.liveData())['leaderLeaseUntilMs'], greaterThan(lease));
  });

  joinTest('a press before it leads again reaches them, too', (w, p) async {
    var a = await w.device('dev_a');
    await a.goLive();
    a = await a.restart('dev_a');
    // The account is heard, and no answer to a question comes through.
    a.firestore.failNext = 1000;
    await a.join();
    expect(a.stage!.session.requestsOpen, isTrue);
    a.controller.setRequestsOpen(false);
    await w.wait(const Duration(seconds: 8));
    expect(p.open['jar_1'], isTrue);
    a.firestore.failNext = 0;
    await w.wait(const Duration(seconds: 8));
    expect(p.open['jar_1'], isFalse);
    expect(a.stage!.session.requestsOpen, isFalse);
  });

  joinTest('beside a former leader that has come back', (w, p) async {
    final a = await w.device('dev_a');
    await a.goLive();
    a.firestore.offline();
    var b = await w.device('dev_b');
    await b.join();
    await leaseOf(w, 'dev_a', -const Duration(minutes: 3));
    await w.wait(const Duration(seconds: 8));
    expect(await leader(w), 'dev_b');
    a.firestore.online();
    await a.firestore.hear(fromCache: false);
    await w.wait(const Duration(seconds: 8));

    b = await b.restart('dev_b');
    await b.join();
    b.controller.setRequestsOpen(false);
    await w.wait();
    expect(p.open['jar_1'], isFalse);
    expect(await leader(w), 'dev_b');
  });

  joinTest('its first word is what the account says by then', (w, p) async {
    var a = await w.device('dev_a');
    await a.goLive();
    a.controller.setRequestsOpen(false);
    await w.wait();
    a = await a.restart('dev_a');
    p.heard.clear();
    // Resumed on another device, and the listener here has not heard of it.
    a.firestore.beforeTransaction = () async {
      a.firestore.beforeTransaction = null;
      a.firestore.deaf = true;
      final requests = (await w.liveData())['requests'] as Map;
      await w.live.update({
        'requests': {...requests, 'open': true},
      });
    };
    await a.join();
    expect(await leader(w), 'dev_a');
    expect(said(p), [true]);
    expect(a.stage!.session.requestsOpen, isTrue);
  });

  joinTest('a second tab leaves the lead to the first one, until that is closed',
      (w, p) async {
    final first = await w.device('dev_a');
    await first.goLive();
    final second = await w.device('dev_a', prefs: first.prefs);
    p.heard.clear();
    final polls = second.stripe.primed.length;
    await second.join();
    await w.wait(const Duration(seconds: 20));
    expect(second.stripe.primed, hasLength(polls));
    expect(p.heard, isEmpty);

    // The first one passes its press on.
    second.controller.setRequestsOpen(false);
    await w.wait();
    expect(said(p), [false]);

    first.close();
    await w.wait(const Duration(seconds: 8));
    expect(second.stripe.primed, hasLength(polls + 1));
    p.heard.clear();
    second.controller.setRequestsOpen(true);
    await w.wait();
    expect(said(p), [true]);
  });

  joinTest('another device keeps the lead', (w, p) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final b = await w.device('dev_b');
    await b.join();
    // Also when this one heard last that it leads itself.
    var c = await w.device('dev_c');
    await leaseOf(w, 'dev_c', const Duration(seconds: 45));
    c.firestore.beforeTransaction = () async {
      c.firestore.beforeTransaction = null;
      await leaseOf(w, 'dev_a', const Duration(seconds: 45));
    };
    await c.join();
    await w.wait(const Duration(seconds: 20));
    expect(await leader(w), 'dev_a');
    expect(b.stripe.primed, isEmpty);
    expect(c.stripe.primed, isEmpty);
  });
}
