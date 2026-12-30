import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/set_settler.dart';

import 'offline_world.dart';

/// What History shows of a set that was stopped here, while the account has not
/// heard of the stop yet.
void main() {
  LiveSession? setOf(Device d, String id) => d.container
      .read(accountDataRepositoryProvider)
      .readSessionHistory(band)
      .where((set) => set.id == id)
      .firstOrNull;
  List<String> singles(Device d) =>
      [for (final tip in d.container.read(relayHistoryProvider)) tip.id];
  List<String> ids(LiveSession? set) => [for (final tip in set!.tips) tip.id];

  Tip later(String id, {bool byCard = false}) {
    final at = DateTime.now().add(const Duration(seconds: 20));
    return byCard ? card(id, at: at) : fanTip(id, at: at);
  }

  /// As the server does while it knows of no stop.
  Future<void> serverStores(OfflineWorld w, String set, Tip tip) async {
    await w.setDoc(set).collection('tips').doc(tip.id).set(tip.toJson());
    await w.wait();
  }

  offlineTest(
      'has the end and the tips of the stop at once, also after a restart, and '
      'a tip sent after it is there on its own', (w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final id = a.stage!.session.id;
    var b = await w.device('dev_b');
    await b.join();
    setOf(b, id);
    singles(b);
    await serverStores(w, id, fanTip('relay_in'));

    a.firestore.offline();
    b.firestore.offline();
    final end = (await b.stop())!.endedAt!;
    await serverStores(w, id, later('relay_out'));
    await serverStores(w, id, later('cs_out', byCard: true));

    for (final restart in [false, true]) {
      if (restart) {
        b = await b.restart('dev_b', offline: true);
        setOf(b, id);
        singles(b);
        await w.wait();
      }
      expect((await w.setData(id))!['endedAt'], isNull);
      expect(setOf(b, id)!.endedAt?.millisecondsSinceEpoch,
          end.millisecondsSinceEpoch);
      expect(ids(setOf(b, id)), ['relay_in']);
      expect(singles(b), containsAll(['relay_out', 'cs_out']));
    }

    // The leader is gone for good.
    await w.live.update({'leaderLeaseUntilMs': 1});
    // The end is in the account, and the server has not sorted the tips yet.
    b.onSettle = (_) async => throw TimeoutException('slow');
    b.firestore.online();
    unawaited(b.container.read(setSettlerProvider).run());
    await w.wait(const Duration(seconds: 32));
    expect((await w.setData(id))!['endedAt'], end.millisecondsSinceEpoch);
    expect(ids(setOf(b, id)), ['relay_in']);
    expect(singles(b), containsAll(['relay_out', 'cs_out']));

    // It gives them back.
    b.onSettle = (_) async {
      for (final tip in ['relay_out', 'cs_out']) {
        final inSet = w.setDoc(id).collection('tips').doc(tip);
        final data = (await inSet.get()).data()!;
        await w.db
            .doc('users/$uid/bands/$band/relayTips/$tip')
            .set({...data, 'unassignedAtMs': data['createdAt']});
        await inSet.delete();
      }
      return {'more': false};
    };
    await w.wait(const Duration(seconds: 32));
    expect(b.store.readStoppedSets(), isEmpty);
    expect(ids(setOf(b, id)), ['relay_in']);
    expect(singles(b).where((tip) => tip == 'relay_out'), hasLength(1));
    expect(singles(b).where((tip) => tip == 'cs_out'), hasLength(1));
  }, follow: true);

  offlineTest('goes on when the set plays on elsewhere', (w) async {
    final a = await w.device('dev_a');
    await a.goLive();
    final id = a.stage!.session.id;
    final b = await w.device('dev_b');
    await b.join();
    setOf(b, id);
    b.firestore.offline();
    await b.stop();
    expect(setOf(b, id)!.endedAt, isNotNull);

    b.firestore.online();
    await w.wait(const Duration(seconds: 32));
    expect(b.store.readStoppedSets(), isEmpty);
    expect(a.stage, isNotNull);
    expect(setOf(b, id)!.endedAt, isNull);
  }, follow: true);
}
