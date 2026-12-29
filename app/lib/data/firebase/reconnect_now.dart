import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'firestore_redialer.dart';

/// Connects Firestore at once when somebody taps "Try again".
///
/// After an outage Firestore waits up to a minute and a half before its next
/// try, and nothing tells the app whether it waits or is being answered right
/// now. Connecting again helps in the first case. In the second it throws the
/// answer away, and on a slow connection every tap would do so.
///
/// So this asks the server something else first. The time that takes says how
/// long an answer needs on this connection, and Firestore gets a few times as
/// much before it is connected again. [FirestoreRedialer] does this without a
/// tap while a set runs, for a connection that is known to be lost.
class ReconnectNow {
  ReconnectNow({
    required FirebaseFirestore db,
    Future<void> Function()? probe,
    Future<void> Function()? redial,
    DateTime Function() now = DateTime.now,
  })  : _probe = probe ?? (() => FirestoreRedialer.ask(db, patience: patience)),
        _redial = redial ?? (() => FirestoreRedialer.connectAgain(db)),
        _now = now;

  final Future<void> Function() _probe;
  final Future<void> Function() _redial;
  final DateTime Function() _now;

  /// How long the server may take to answer.
  @visibleForTesting
  static const patience = Duration(seconds: 20);

  /// Firestore needs several answers in a row before it has the first document.
  @visibleForTesting
  static const answers = 4;
  @visibleForTesting
  static const least = Duration(milliseconds: 1500);

  /// A question from before the internet came back takes long and says little.
  @visibleForTesting
  static const most = Duration(seconds: 30);

  /// Runs until Firestore had its time, and until the new connection had its.
  Timer? _timer;
  DateTime? _due;
  bool _connecting = false;
  bool _disposed = false;

  /// [answered] says whether what the artist waits for has come.
  ///
  /// Every tap asks the server for itself: the question of the tap before may
  /// hang in a connection that is dead. The quickest answer counts.
  Future<void> tap({required bool Function() answered}) async {
    final asked = _now();
    try {
      await _probe();
    } catch (_) {
      return; // Still no internet. The next tap asks again.
    }
    if (_connecting || _disposed || answered()) return;
    final now = _now();
    var wait = now.difference(asked) * answers;
    if (wait < least) wait = least;
    if (wait > most) wait = most;
    final due = now.add(wait);
    if (_due?.isBefore(due) ?? false) return;
    _due = due;
    _timer?.cancel();
    _timer = Timer(wait, () {
      _due = null;
      if (!answered()) unawaited(_connect(wait));
    });
  }

  Future<void> _connect(Duration rest) async {
    _connecting = true;
    try {
      await _redial();
    } catch (e) {
      debugPrint('connecting again failed: ${e.runtimeType}');
    }
    if (_disposed) return;
    // The new connection gets as much time as the old one.
    _timer = Timer(rest, () => _connecting = false);
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }
}
