import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/reconnect_now.dart';

class _Db extends Fake implements FirebaseFirestore {}

Duration _s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

/// A server that takes [delay] for each answer, and a Firestore that needs
/// three of them. When [waits], Firestore asks nothing before it is connected
/// again.
class _Net {
  _Net(this.time, {required this.delay, required this.waits}) {
    if (!waits) _ask();
  }

  final FakeAsync time;
  Duration? delay; // null: nothing comes back
  bool waits;
  int redials = 0;
  Duration? answeredAt;
  Timer? _answer;

  void _ask() => _answer = Timer(delay! * 3, () => answeredAt = time.elapsed);

  late final reconnect = ReconnectNow(
    db: _Db(),
    now: time.getClock(DateTime(2026)).now,
    probe: () => delay == null
        ? Future.delayed(
            ReconnectNow.patience, () => throw TimeoutException('offline'))
        : Future.delayed(delay!),
    redial: () async {
      redials++;
      _answer?.cancel(); // what was on its way is lost
      _ask();
    },
  );

  void tap() => reconnect.tap(answered: () => answeredAt != null);
}

void main() {
  test('after a long outage a tap brings the answer within seconds', () {
    fakeAsync((time) {
      final net = _Net(time, delay: _s(0.2), waits: true)..tap();
      time.elapse(_s(5));
      expect(net.redials, 1);
      expect(net.answeredAt, lessThan(_s(3)));
      time.elapse(_s(60));
      expect(net.redials, 1);
    });
  });

  test('a tap during the outage does not hold up the one after it', () {
    fakeAsync((time) {
      final net = _Net(time, delay: null, waits: true)..tap();
      time.elapse(_s(8));
      net
        ..delay = _s(0.2)
        ..tap();
      time.elapse(_s(3));
      expect(net.answeredAt, isNotNull);
      time.elapse(_s(60));
      expect(net.redials, 1);
    });
  });

  test('nor does a question that hung until the internet came back', () {
    fakeAsync((time) {
      final net = _Net(time, delay: _s(15), waits: true)..tap();
      time.elapse(_s(15.1));
      net
        ..delay = _s(0.2)
        ..tap();
      time.elapse(_s(3));
      expect(net.answeredAt, isNotNull);
      expect(net.redials, 1);
      time.elapse(_s(60));
      expect(net.redials, 1);
    });
  });

  for (final delay in [4, 7]) {
    test('with every answer $delay s late, taps do not delay it', () {
      fakeAsync((time) {
        final net = _Net(time, delay: _s(delay), waits: false);
        for (var i = 0; i < 12; i++) {
          net.tap();
          time.elapse(_s(5));
        }
        expect(net.redials, 0);
        expect(net.answeredAt, _s(delay * 3));
      });
    });

    test('and when Firestore waits, one of them connects', () {
      fakeAsync((time) {
        final net = _Net(time, delay: _s(delay), waits: true);
        for (var i = 0; i < 20; i++) {
          net.tap();
          time.elapse(_s(5));
        }
        expect(net.redials, 1, reason: 'a second would cut off the first');
        expect(net.answeredAt, _s(delay * 5) + _s(delay * 3));
      });
    });
  }

  test('a page that closed connects nothing', () {
    fakeAsync((time) {
      final net = _Net(time, delay: _s(0.2), waits: true)..tap();
      time.elapse(_s(1));
      net.reconnect.dispose();
      time.elapse(_s(60));
      expect(net.redials, 0);
      expect(time.pendingTimers, isEmpty);
    });
  });
}
