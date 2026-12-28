import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/fx_rates.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/live_session.dart';

Tip d(String id, int amountMinor, {String currency = 'eur'}) => Tip(
      id: id,
      amountMinor: amountMinor,
      currency: currency,
      createdAt: DateTime.utc(2026, 7, 3),
      livemode: false,
    );

LiveSession session({int goal = 10000, int? capacity}) => LiveSession(
      id: 'ses_test',
      startedAt: DateTime.utc(2026, 7, 3),
      currency: 'eur',
      goalMinor: goal,
      capacityMinor: capacity,
    );

void main() {
  group('rollover accounting', () {
    test('capacity defaults to the goal (the Auto-vessel case)', () {
      final s = session(goal: 10000);
      expect(s.capacityMinor, 10000);
    });

    test('conservation invariant holds through arbitrary tips', () {
      final s = session(goal: 10000, capacity: 8000);
      final amounts = [500, 12000, 900, 19999, 1, 20000, 333, 65000];
      var i = 0;
      for (final a in amounts) {
        s.addTipAttributed(d('cs_$i', a));
        i++;
        expect(s.bankedMinor + s.currentJarMinor, s.totalMinor,
            reason: 'banked + current == total after tip $i');
        expect(s.jarPct, lessThan(1.0),
            reason: 'eager banking keeps the vessel under the brim');
        expect(s.bankedMinor, s.bankedJars * 8000,
            reason: 'each retired vessel banks exactly its capacity');
      }
    });

    test('exactly one capacity rolls over and leaves an empty vessel', () {
      final s = session(goal: 10000, capacity: 10000);
      final tip = s.addTipAttributed(d('cs_1', 10000))!;
      expect(tip.rollovers, 1);
      expect(tip.jarPctAfter, 0);
      expect(tip.bankedJarsAfter, 1);
      expect(s.bankedMinor, 10000);
      expect(s.currentJarMinor, 0);
    });

    test('a giant tip rolls multiple vessels and keeps the overshoot', () {
      final s = session(goal: 10000, capacity: 10000);
      s.addTipAttributed(d('cs_1', 1500)); // 15% head start
      final tip = s.addTipAttributed(d('cs_2', 45000))!;
      // 1500 + 45000 = 46500 → four vessels of 10000 + 6500 in the fresh one
      expect(tip.rollovers, 4);
      expect(s.bankedJars, 4);
      expect(s.bankedMinor, 40000);
      expect(s.currentJarMinor, 6500);
      expect(tip.jarPctAfter, closeTo(0.65, 1e-9));
    });

    test('banking follows capacity while progress follows the goal', () {
      final s = session(goal: 10000, capacity: 800); // an 8€ pint, €100 night
      final tip = s.addTipAttributed(d('cs_1', 400))!;
      expect(tip.deltaPct, closeTo(0.5, 1e-9)); // half a glass
      expect(tip.goalDeltaPct, closeTo(0.04, 1e-9)); // 4% of the night
      expect(s.progress, closeTo(0.04, 1e-9));
      s.addTipAttributed(d('cs_2', 2000));
      // 2400 total → three 800 glasses banked, 0 in the fresh one
      expect(s.bankedJars, 3);
      expect(s.currentJarMinor, 0);
      expect(s.goalReached, isFalse);
    });

    test('lowering the capacity mid-session owes rollovers immediately', () {
      final s = session(goal: 10000, capacity: 10000);
      s.addTipAttributed(d('cs_1', 15000)); // 1 rollover, 5000 in the vessel
      expect(s.bankedJars, 1);
      s.capacityMinor = 2000; // "actually, this venue pours €20 glasses"
      final rolled = s.applyRollovers();
      // 5000 left ≥ 2000 twice: bank 2000 + 2000, keep 1000 (jarPct 0.5)
      expect(rolled, 2);
      expect(s.bankedMinor, 14000);
      expect(s.currentJarMinor, 1000);
      expect(s.jarPct, closeTo(0.5, 1e-9));
    });

    test('raising the capacity never un-banks trophies', () {
      final s = session(goal: 5000, capacity: 5000);
      s.addTipAttributed(d('cs_1', 5000)); // exactly one trophy
      expect(s.bankedJars, 1);
      s.capacityMinor = 100000;
      expect(s.applyRollovers(), 0);
      expect(s.bankedJars, 1);
      expect(s.bankedMinor, 5000);
    });

    test('goal edits alone never move the banking cadence', () {
      final s = session(goal: 10000, capacity: 800);
      s.addTipAttributed(d('cs_1', 700));
      s.goalMinor = 100; // goal now far below what's in the glass
      expect(s.applyRollovers(), 0, reason: 'fill is capacity-only');
      expect(s.jarPct, closeTo(0.875, 1e-9));
      expect(s.goalReached, isTrue);
    });

    test(
        'zero/negative capacity is guarded (no infinite loop, no attribution math)',
        () {
      final s = session(goal: 10000);
      s.capacityMinor = 0;
      final tip = s.addTipAttributed(d('cs_1', 500))!;
      expect(s.applyRollovers(), 0);
      expect(tip.deltaPct, 0);
      expect(tip.goalDeltaPct, closeTo(0.05, 1e-9),
          reason: 'the goal fraction still works — only fill is disabled');
      expect(tip.jarPctAfter, 0);
      expect(s.jarPct, 0);
    });

    test('duplicate tips attribute null and change nothing', () {
      final s = session(goal: 10000);
      expect(s.addTipAttributed(d('cs_1', 500)), isNotNull);
      expect(s.addTipAttributed(d('cs_1', 500)), isNull);
      expect(s.count, 1);
      expect(s.totalMinor, 500);
    });

    test('attribution captures the fill fraction of the receiving vessel', () {
      final s = session(goal: 10000, capacity: 10000);
      final t1 = s.addTipAttributed(d('cs_1', 5000))!;
      expect(t1.deltaPct, closeTo(0.5, 1e-9));
      expect(t1.jarPctAfter, closeTo(0.5, 1e-9));
      expect(t1.rollovers, 0);
      final t2 = s.addTipAttributed(d('cs_2', 12000))!;
      expect(t2.deltaPct, closeTo(1.2, 1e-9));
      // 17000 total → one vessel banked, 7000 lands in the fresh one
      expect(t2.rollovers, 1);
      expect(t2.jarPctAfter, closeTo(0.7, 1e-9));
    });

    test('a tip in another currency is measured by its converted amount', () {
      final s = session(goal: 10000, capacity: 10000)
        ..fx = FxRates(
          base: 'eur',
          rates: const {'gbp': 0.8},
          fetchedAt: DateTime.utc(2026, 7, 3),
        );
      // £9 is €11.25: over the 10% line of a big tip, where a raw 9 is not.
      final tip = s.addTipAttributed(d('cs_1', 900, currency: 'gbp'))!;
      expect(tip.deltaPct, closeTo(0.1125, 1e-9));
      expect(tip.goalDeltaPct, closeTo(0.1125, 1e-9));
      expect(tip.jarPctAfter, closeTo(0.1125, 1e-9));
    });

    test('a tip without a rate is shown but moves nothing', () {
      final s = session(goal: 10000, capacity: 10000); // no rates at all
      s.addTipAttributed(d('cs_1', 2000));
      final tip = s.addTipAttributed(d('cs_2', 50000, currency: 'gbp'))!;
      expect(tip.tip.amountMinor, 50000);
      expect(tip.deltaPct, 0);
      expect(tip.goalDeltaPct, 0);
      expect(tip.rollovers, 0);
      expect(tip.jarPctAfter, closeTo(0.2, 1e-9));
      expect(s.uncountedTips, hasLength(1));
    });

    test('capacity survives a JSON round-trip only when it diverges', () {
      final same = session(goal: 10000);
      expect(same.toJson().containsKey('capacityMinor'), isFalse,
          reason: 'capacity == goal writes no new bytes');
      expect(LiveSession.fromJson(same.toJson()).capacityMinor, 10000);

      final diff = session(goal: 10000, capacity: 800);
      expect(diff.toJson()['capacityMinor'], 800);
      expect(LiveSession.fromJson(diff.toJson()).capacityMinor, 800);
    });

    test('banked fields survive a JSON round-trip and default for old blobs',
        () {
      final s = session(goal: 10000);
      s.addTipAttributed(d('cs_1', 25000));
      final revived = LiveSession.fromJson(s.toJson());
      expect(revived.bankedMinor, s.bankedMinor);
      expect(revived.bankedJars, s.bankedJars);
      expect(revived.currentJarMinor, s.currentJarMinor);

      // a pre-upgrade blob has no banked keys and no capacity key: capacity
      // falls back to the goal, and applyRollovers catches up on resume
      final legacy = s.toJson()
        ..remove('bankedMinor')
        ..remove('bankedJars');
      final old = LiveSession.fromJson(legacy);
      expect(old.capacityMinor, 10000);
      expect(old.bankedMinor, 0);
      expect(old.bankedJars, 0);
      expect(old.applyRollovers(), 2);
      expect(old.bankedMinor, 20000);
      expect(old.currentJarMinor, 5000);
    });
  });
}
