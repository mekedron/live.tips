import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/state/providers.dart';

import 'offline_world.dart';

/// "Stop" on a connection on which one transaction takes longer than the app
/// waits at first.
void main() {
  for (final joined in [false, true]) {
    offlineTest(
        'a set stopped on ${joined ? 'a joined device' : 'the leader'} is '
        'finished in the account although the connection stays slow', (w) async {
      final a = await w.device('dev_a');
      await a.goLive();
      final id = a.stage!.session.id;
      var d = a;
      if (joined) {
        d = await w.device('dev_b');
        await d.join();
        a.close();
        await w.live.update({'leaderLeaseUntilMs': 1});
      }
      d.firestore.beforeTransaction =
          () => Future<void>.delayed(const Duration(seconds: 12));
      final summary = await d.stop();
      await w.wait(const Duration(seconds: 75));
      expect((await w.liveData())['active'], isFalse);
      expect((await w.setData(id))!['endedAt'],
          summary!.endedAt!.millisecondsSinceEpoch);
      expect(d.store.readStoppedSets(), isEmpty);
      final other = await w.device('dev_c');
      final repo = other.container.read(accountDataRepositoryProvider);
      repo.readSessionHistory(band);
      await w.wait();
      expect(
          repo.readSessionHistory(band).single.endedAt!.millisecondsSinceEpoch,
          summary.endedAt!.millisecondsSinceEpoch);
    }, follow: true);
  }
}
