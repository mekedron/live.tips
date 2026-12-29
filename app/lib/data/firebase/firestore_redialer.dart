import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'emulators.dart';

/// Shortens Firestore's wait after a long outage.
///
/// Firestore waits longer after each failed try, up to a minute and a half. On
/// a phone the connection below it does the same on its own, up to two minutes
/// and a half. When the internet returns, nothing ends these waits unless the
/// phone reports a change of network, which it does not when only the signal was
/// bad.
///
/// So while the connection is known to be [lost], this asks Firestore's server
/// for any answer over plain HTTP. When one comes, Firestore connects again.
///
/// Firestore also needs minutes to notice a connection that only went silent.
/// So with [onSilent] set, this asks while the connection is up, too, at a calm
/// pace: every [between], which is under 300 times an hour. Without it, it does
/// nothing while the connection is up.
class FirestoreRedialer {
  FirestoreRedialer({
    required FirebaseFirestore db,
    Future<void> Function()? probe,
    Future<void> Function()? redial,
    DateTime Function() now = DateTime.now,
  })  : _now = now,
        _redial = redial ?? (() => _connectAgain(db)) {
    _probe = probe ?? () => _askServer(db, allowed);
  }

  final DateTime Function() _now;

  /// Completes when the server answered, and throws when it did not.
  late final Future<void> Function() _probe;
  final Future<void> Function() _redial;

  static const every = Duration(seconds: 3);
  static const _patience = Duration(seconds: 3);

  /// With [onSilent]: the pause after an answer, and how long to wait for one. A
  /// slow connection may need 6 seconds and is not lost. Two questions in a row
  /// without an answer make a silence, so a connection that goes silent right
  /// after an answer is reported 28 seconds later.
  static const between = Duration(seconds: 12);
  static const patience = Duration(seconds: 8);

  /// A server that answers while Firestore stays away: the pause after each
  /// redial doubles, or a redial would cut off the one before it. It starts
  /// small again when the server stops answering, or after [calm].
  static const firstPause = Duration(seconds: 5);
  static const longestPause = Duration(minutes: 1);

  /// How long a connection has to hold before it counts as healthy. One that
  /// is lost again sooner may be lost for a reason that no redial mends.
  static const calm = Duration(minutes: 1);

  /// Called after each redial.
  VoidCallback? onRedialed;

  /// Called when the server left two questions in a row without an answer while
  /// the connection counted as up. The owner then calls [lost].
  VoidCallback? onSilent;

  /// How long a question may take, also during an outage: a slow connection
  /// would never end a warning otherwise.
  @visibleForTesting
  Duration get allowed => onSilent == null ? _patience : patience;

  Timer? _timer;
  Timer? _calming;
  Duration _pause = firstPause;
  bool _redialed = false;

  /// Grows with every [lost] and [back], so that a probe under way does nothing
  /// once the connection is back.
  int _outage = 0;
  bool _lost = false;
  bool _disposed = false;

  void lost() {
    if (_lost || _disposed) return;
    _lost = true;
    _timer?.cancel();
    _calming?.cancel();
    _plan(_redialed ? _pause : every, ++_outage);
  }

  void back() {
    if (_lost) _calming = Timer(calm, _forget);
    _lost = false;
    _outage++;
    _timer?.cancel();
    _timer = null;
    if (onSilent != null && !_disposed) _planCheck(between, _outage, 0);
  }

  void dispose() {
    _disposed = true;
    back();
    _calming?.cancel();
  }

  void _forget() {
    _redialed = false;
    _pause = firstPause;
  }

  void _plan(Duration wait, int outage) =>
      _timer = Timer(wait, () => _look(outage));

  void _planCheck(Duration wait, int outage, int missed) =>
      _timer = Timer(wait, () => _check(outage, missed));

  Future<void> _check(int outage, int missed) async {
    final asked = _now();
    var wait = between;
    try {
      await _probe();
      missed = 0;
    } catch (_) {
      final took = _now().difference(asked);
      // Much later than the timeout: the app was asleep, not the server.
      missed = took > patience * 2 ? 0 : missed + 1;
      // A refusal comes at once. The next question keeps its distance, or a
      // drop of a moment would count twice.
      if (missed > 0) wait = took < patience ? patience - took : Duration.zero;
    }
    if (outage != _outage) return;
    if (missed == 2) return onSilent?.call();
    _planCheck(wait, outage, missed);
  }

  Future<void> _look(int outage) async {
    try {
      await _probe();
    } catch (_) {
      if (outage != _outage) return;
      _forget();
      return _plan(every, outage);
    }
    if (outage != _outage) return;
    try {
      await _redial();
    } catch (e) {
      debugPrint('firestore redial failed: ${e.runtimeType}');
    }
    final wait = _pause;
    _redialed = true;
    _pause = wait * 2 > longestPause ? longestPause : wait * 2;
    if (outage != _outage) return;
    onRedialed?.call();
    if (outage != _outage) return;
    _plan(wait, outage);
  }

  /// Any answer will do. This address refuses everybody without a sign-in, so
  /// it reads no document, and a browser may see the refusal.
  static Future<void> _askServer(FirebaseFirestore db, Duration patience) =>
      ask(db, patience: patience);

  /// Completes when the server of [db] answered, and throws when it did not.
  static Future<void> ask(FirebaseFirestore db,
          {Duration patience = _patience}) =>
      askServer(
          firestoreUri('v1/projects/${db.app.options.projectId}/databases'),
          patience: patience);

  @visibleForTesting
  static Future<void> askServer(Uri uri,
      {http.Client? client, Duration patience = _patience}) async {
    final own = client ?? http.Client();
    try {
      await own.get(uri).timeout(patience);
    } finally {
      // Ends the request, too. On a dead connection they would pile up.
      own.close();
    }
  }

  static const _channel = MethodChannel('tips.live/network');

  static Future<void> _connectAgain(FirebaseFirestore db) async {
    // Off and on again keeps the lower connection of a phone, and its wait.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return _channel.invokeMethod('reconnect');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await _channel.invokeMethod<void>('reconnect');
    }
    // One after the other: Android may swap two calls made at once, and that
    // would leave Firestore switched off.
    try {
      await db.disableNetwork();
    } finally {
      await db.enableNetwork();
    }
  }
}
