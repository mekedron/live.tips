import 'package:flutter_test/flutter_test.dart';

import 'offline_world.dart';

/// The server refuses the listeners of a running set for a moment. Firestore ends
/// them for good.
void main() {
  Future<void> tip(OfflineWorld w, String id) => w
      .setDoc(w.setId)
      .collection('tips')
      .doc(id)
      .set(fanTip(id).toJson());

  for (final leads in [true, false]) {
    offlineTest(
        'on the device that ${leads ? 'leads the set' : 'only joined'}, tips '
        'and the set itself are heard again', (w) async {
      final a = await w.device('dev_a');
      final b = await w.device('dev_b');
      final d = leads ? a : b;
      d.firestore.missesTips = true;
      await a.goLive();
      w.setId = a.stage!.session.id;
      await b.join();
      await tip(w, 'relay_1');
      await w.wait(const Duration(seconds: 1));
      expect(d.stage!.session.tips, hasLength(1));
      final shown = d.stage!.confettiTick;

      d.firestore.refuseListeners();
      await tip(w, 'relay_2');
      await w.wait(const Duration(seconds: 10));
      expect(d.stage!.session.tips, hasLength(1));

      d.firestore.online();
      await tip(w, 'relay_3');
      await w.wait(const Duration(seconds: 5));
      await tip(w, 'relay_4');
      await w.wait(const Duration(seconds: 1));
      expect(d.stage!.session.tips.map((t) => t.id),
          unorderedEquals(['relay_1', 'relay_2', 'relay_3', 'relay_4']));
      expect(d.stage!.session.totalMinor, 2800);
      expect(d.stage!.confettiTick - shown, 3, reason: 'each is new once');

      final other = leads ? b : a;
      other.controller.editGoal(77700);
      await w.wait(const Duration(seconds: 1));
      expect(d.stage!.session.goalMinor, 77700);
      await other.stop();
      expect(d.stage, isNull, reason: 'it hears of the end');
    });
  }

  offlineTest('a tip that was confirmed on another device meanwhile is '
      'confirmed here, too', (w) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    await a.goLive();
    w.setId = a.stage!.session.id;
    final b = await w.device('dev_b');
    await b.join();
    await tip(w, 'relay_1');
    await w.wait(const Duration(seconds: 1));
    a.firestore.refuseListeners();
    b.controller.markVerified('relay_1');
    await w.wait(const Duration(seconds: 1));
    a.firestore.online();
    await w.wait(const Duration(seconds: 5));
    expect(a.stage!.session.tips.single.verified, isTrue);
    expect(a.stage!.session.totalMinor, 700);
  });

  offlineTest('while the account is really signed out, nobody listens again',
      (w) async {
    final a = await w.device('dev_a');
    a.firestore.missesTips = true;
    await a.goLive();
    a.firestore.refuseListeners();
    await w.wait(const Duration(minutes: 3));
    expect(a.firestore.refusedListens, 0);
  });
}
