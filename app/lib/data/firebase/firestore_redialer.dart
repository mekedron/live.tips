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
/// It does nothing while the connection is up.
class FirestoreRedialer {
  FirestoreRedialer({
    required FirebaseFirestore db,
    Future<void> Function()? probe,
    Future<void> Function()? redial,
  })  : _probe = probe ?? (() => _askServer(db)),
        _redial = redial ?? (() => _connectAgain(db));

  /// Completes when the server answered, and throws when it did not.
  final Future<void> Function() _probe;
  final Future<void> Function() _redial;

  static const every = Duration(seconds: 3);
  static const _patience = Duration(seconds: 3);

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
    _calming?.cancel();
    _plan(_redialed ? _pause : every, ++_outage);
  }

  void back() {
    if (_lost) _calming = Timer(calm, _forget);
    _lost = false;
    _outage++;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    back();
    _calming?.cancel();
    _disposed = true;
  }

  void _forget() {
    _redialed = false;
    _pause = firstPause;
  }

  void _plan(Duration wait, int outage) =>
      _timer = Timer(wait, () => _look(outage));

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
  static Future<void> _askServer(FirebaseFirestore db) => askServer(
      firestoreUri('v1/projects/${db.app.options.projectId}/databases'));

  @visibleForTesting
  static Future<void> askServer(Uri uri, {http.Client? client}) async {
    final own = client ?? http.Client();
    try {
      await own.get(uri).timeout(_patience);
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
