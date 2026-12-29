import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:live_tips/data/firebase/firestore_redialer.dart';

/// Records what is asked of Firestore's own switch, and in which order it ends.
class _SwitchFirestore extends Fake implements FirebaseFirestore {
  _SwitchFirestore([List<String>? log]) : log = log ?? [];
  final List<String> log;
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

/// A connection on which nothing ever comes back.
class _DeadClient extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Completer<http.StreamedResponse>().future;

  @override
  void close() => closed = true;
}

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

  testWidgets('a question without an answer is cancelled after 3 s',
      (tester) async {
    final client = _DeadClient();
    Object? error;
    unawaited(FirestoreRedialer.askServer(Uri.parse('https://example.com'),
            client: client)
        .catchError((Object e) {
      error = e;
    }));
    await tester.pump(const Duration(milliseconds: 2900));
    expect(client.closed, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(client.closed, isTrue);
    expect(error, isA<TimeoutException>());
  });

  testWidgets(
      'a connection that is lost again and again is redialed ever more rarely',
      (tester) async {
    final net = _Net()..up = true;
    // Each redial brings it back for a second, and then it is lost again.
    Future<void> blink(int seconds) async {
      for (var s = 0; s < seconds; s++) {
        final before = net.redials;
        net.redialer.lost();
        await tester.pump(_second);
        if (net.redials > before) {
          net.redialer.back();
          await tester.pump(_second);
        }
      }
    }

    await blink(300);
    expect(net.redials, lessThanOrEqualTo(8));

    // Once it has held for a while, the next outage starts from the beginning.
    net.redialer.back();
    await tester.pump(FirestoreRedialer.calm);
    final then = net.redials;
    net.redialer.lost();
    await tester.pump(FirestoreRedialer.every);
    expect(net.redials, then + 1);

    // So does one in which the server is really away.
    net.redialer.back();
    net.up = false;
    net.redialer.lost();
    await tester.pump(FirestoreRedialer.firstPause * 2);
    net.up = true;
    await tester.pump(FirestoreRedialer.every);
    expect(net.redials, then + 2);
    net.redialer.dispose();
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

  group('while the connection is up, with onSilent', () {
    /// A server that answers after [answersIn], or never.
    late Duration? answersIn;
    late List<int> asked;
    late List<int> silences;
    late Duration Function() clock;

    FirestoreRedialer watching(WidgetTester tester, {bool refused = false}) {
      final start = tester.binding.clock.now();
      var asleep = Duration.zero;
      clock = () => asleep;
      asked = [];
      silences = [];
      int at() => tester.binding.clock.now().difference(start).inSeconds;
      return FirestoreRedialer(
        db: _SwitchFirestore(),
        now: () => tester.binding.clock.now().add(clock()),
        probe: () async {
          asked.add(at());
          if (answersIn == null && refused) throw StateError('refused');
          final late = answersIn == null ||
              answersIn! > FirestoreRedialer.patience;
          await Future<void>.delayed(
              late ? FirestoreRedialer.patience : answersIn!);
          if (late) throw TimeoutException('silent');
        },
        redial: () async {},
      )
        ..onSilent = (() => silences.add(at()))
        ..back();
    }

    testWidgets('a healthy hour takes less than 300 questions',
        (tester) async {
      answersIn = const Duration(milliseconds: 100);
      final redialer = watching(tester);
      for (var i = 0; i < 3600; i++) {
        await tester.pump(_second);
      }
      expect(asked.length, inInclusiveRange(200, 300));
      expect(silences, isEmpty);
      redialer.dispose();
      final then = asked.length;
      await tester.pump(const Duration(minutes: 5));
      expect(asked, hasLength(then), reason: 'the set is over');
    });

    testWidgets('a connection gone silent is reported within 30 s, once',
        (tester) async {
      answersIn = null;
      final redialer = watching(tester);
      for (var i = 0; i < 120; i++) {
        await tester.pump(_second);
      }
      expect(asked, [12, 20]);
      expect(silences, [28]);
      redialer.dispose();
    });

    testWidgets('a refused one, too, but not after a drop of a moment',
        (tester) async {
      answersIn = null;
      final redialer = watching(tester, refused: true);
      await tester.pump(FirestoreRedialer.between);
      expect(asked, [12]);
      await tester.pump(const Duration(seconds: 5));
      expect(asked, [12]);
      expect(silences, isEmpty);
      answersIn = Duration.zero;
      await tester.pump(const Duration(seconds: 3));
      expect(asked, [12, 20]);

      // One missed, one answered, one missed: never two in a row.
      answersIn = null;
      await tester.pump(FirestoreRedialer.between);
      expect(silences, isEmpty);
      await tester.pump(FirestoreRedialer.patience);
      expect(silences, [40]);
      redialer.dispose();
    });

    testWidgets('a connection that needs 6 s for an answer is not lost',
        (tester) async {
      answersIn = const Duration(seconds: 6);
      final redialer = watching(tester);
      for (var i = 0; i < 600; i++) {
        await tester.pump(_second);
      }
      expect(asked.length, greaterThan(30));
      expect(silences, isEmpty);
      redialer.dispose();
    });

    testWidgets('an app that slept counts nothing it missed', (tester) async {
      answersIn = null;
      final redialer = watching(tester);
      await tester.pump(FirestoreRedialer.between);
      await tester.pump(FirestoreRedialer.patience);
      expect(asked, [12, 20], reason: 'one miss, and the second under way');
      // Its timers stood still, and the clock on the wall did not.
      clock = () => const Duration(minutes: 10);
      await tester.pump(FirestoreRedialer.patience);
      expect(silences, isEmpty);
      answersIn = Duration.zero;
      await tester.pump(const Duration(minutes: 5));
      expect(silences, isEmpty);
      redialer.dispose();
    });
  });

  testWidgets('with onSilent, a slow server also counts as back',
      (tester) async {
    final redialer = FirestoreRedialer(db: _SwitchFirestore());
    expect(redialer.allowed, const Duration(seconds: 3));
    redialer.onSilent = () {};
    expect(redialer.allowed, FirestoreRedialer.patience);
    expect(redialer.allowed, greaterThan(const Duration(seconds: 6)));
    final client = _DeadClient();
    unawaited(FirestoreRedialer.askServer(Uri.parse('https://example.com'),
            client: client, patience: FirestoreRedialer.patience)
        .catchError((Object _) {}));
    await tester.pump(const Duration(seconds: 7));
    expect(client.closed, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(client.closed, isTrue);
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
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('never leaves Firestore switched off', (tester) async {
      final db = _SwitchFirestore()..offFails = true;
      await redial(tester, db);
      expect(db.log, ['off', 'on']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    void answerNatively(WidgetTester tester, List<String> log) {
      const channel = MethodChannel('tips.live/network');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        log.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }

    testWidgets('is the work of the app itself on an iPhone', (tester) async {
      final log = <String>[];
      answerNatively(tester, log);
      await redial(tester, _SwitchFirestore(log));
      expect(log, ['reconnect']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('ends both waits on Android', (tester) async {
      final log = <String>[];
      answerNatively(tester, log);
      await redial(tester, _SwitchFirestore(log));
      expect(log, ['reconnect', 'off', 'is off', 'on']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
