import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/firestore_redialer.dart';

/// Records what is asked of Firestore's own switch, and in which order it ends.
class _SwitchFirestore extends Fake implements FirebaseFirestore {
  final log = <String>[];
  bool offFails = false;

  @override
  Future<void> disableNetwork() async {
    log.add('off');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (offFails) throw StateError('off');
    log.add('is off');
  }

  @override
  Future<void> enableNetwork() async => log.add('on');
}

const _second = Duration(seconds: 1);

class _Net {
  bool up = false;
  int probes = 0;
  int redials = 0;
  Completer<void>? answer;

  late final redialer = FirestoreRedialer(
    db: _SwitchFirestore(),
    probe: () async {
      probes++;
      await answer?.future;
      if (!up) throw TimeoutException('offline');
    },
    redial: () async => redials++,
  );
}

void main() {
  testWidgets('a healthy connection is left alone', (tester) async {
    final net = _Net()..up = true;
    net.redialer;
    await tester.pump(const Duration(minutes: 10));
    expect((net.probes, net.redials), (0, 0));
    net.redialer.dispose();
  });

  testWidgets('Firestore connects again within seconds of the return',
      (tester) async {
    final net = _Net();
    net.redialer.lost();
    for (var i = 0; i < 300; i++) {
      await tester.pump(_second);
    }
    expect(net.redials, 0, reason: 'nothing shows that the internet is back');

    net.up = true;
    await tester.pump(FirestoreRedialer.every);
    expect(net.redials, 1);
    net.redialer.back();
    await tester.pump(const Duration(minutes: 10));
    expect(net.redials, 1);
    net.redialer.dispose();
  });

  testWidgets('a short drop that Firestore mends itself costs nothing',
      (tester) async {
    final net = _Net()..up = true;
    net.redialer.lost();
    await tester.pump(_second);
    net.redialer.back();
    await tester.pump(const Duration(minutes: 1));
    expect((net.probes, net.redials), (0, 0));
    net.redialer.dispose();
  });

  testWidgets('an answer that comes after the connection is back does nothing',
      (tester) async {
    final net = _Net()
      ..up = true
      ..answer = Completer();
    net.redialer.lost();
    await tester.pump(FirestoreRedialer.every);
    expect(net.probes, 1);
    net.redialer.back();
    net.answer!.complete();
    await tester.pump(const Duration(minutes: 1));
    expect(net.redials, 0);
    net.redialer.dispose();
  });

  testWidgets('a question without an answer is asked again', (tester) async {
    final net = _Net()..answer = Completer();
    net.redialer.lost();
    await tester.pump(FirestoreRedialer.every);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(FirestoreRedialer.every);
    expect(net.probes, 2);
    net.redialer.dispose();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
      'a server that answers while Firestore stays away is not hammered',
      (tester) async {
    final net = _Net()..up = true;
    net.redialer.lost();
    final at = <int>[];
    for (var s = 1; s <= 240; s++) {
      await tester.pump(_second);
      if (net.redials > at.length) at.add(s);
    }
    expect(at, [3, 8, 18, 38, 78, 138, 198]);

    // The next outage starts from the beginning.
    net.up = false;
    await tester.pump(const Duration(minutes: 1));
    net.up = true;
    await tester.pump(FirestoreRedialer.every);
    await tester.pump(FirestoreRedialer.firstPause);
    expect(net.redials, at.length + 2);
    net.redialer.dispose();
  });

  testWidgets('nothing runs on after the set', (tester) async {
    final net = _Net()..up = true;
    net.redialer.lost();
    net.redialer.dispose();
    net.redialer.lost();
    await tester.pump(const Duration(minutes: 1));
    expect(net.probes, 0);
  });

  group('the redial itself', () {
    Future<void> redial(WidgetTester tester, FirebaseFirestore db) async {
      final redialer = FirestoreRedialer(db: db, probe: () async {})..lost();
      await tester.pump(FirestoreRedialer.every);
      await tester.pump(_second);
      redialer.dispose();
    }

    testWidgets('switches Firestore off, then on', (tester) async {
      final db = _SwitchFirestore();
      await redial(tester, db);
      expect(db.log, ['off', 'is off', 'on']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('never leaves Firestore switched off', (tester) async {
      final db = _SwitchFirestore()..offFails = true;
      await redial(tester, db);
      expect(db.log, ['off', 'on']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('goes through the app itself on an iPhone', (tester) async {
      final calls = <String>[];
      const channel = MethodChannel('tips.live/network');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final db = _SwitchFirestore();
      await redial(tester, db);
      expect(calls, ['reconnect']);
      expect(db.log, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}
