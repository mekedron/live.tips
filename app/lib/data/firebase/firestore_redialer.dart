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
  /// redial doubles, or a redial would cut off the one before it.
  static const firstPause = Duration(seconds: 5);
  static const longestPause = Duration(minutes: 1);

  /// Called after each redial.
  VoidCallback? onRedialed;

  Timer? _timer;
  Duration _pause = firstPause;

  /// Grows with every [lost] and [back], so that a probe under way does nothing
  /// once the connection is back.
  int _outage = 0;
  bool _lost = false;
  bool _disposed = false;

  void lost() {
    if (_lost || _disposed) return;
    _lost = true;
    _pause = firstPause;
    _plan(every, ++_outage);
  }

  void back() {
    _lost = false;
    _outage++;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    back();
    _disposed = true;
  }

  void _plan(Duration wait, int outage) =>
      _timer = Timer(wait, () => _look(outage));

  Future<void> _look(int outage) async {
    try {
      await _probe().timeout(_patience);
    } catch (_) {
      if (outage != _outage) return;
      _pause = firstPause;
      return _plan(every, outage);
    }
    if (outage != _outage) return;
    try {
      await _redial();
    } catch (e) {
      debugPrint('firestore redial failed: ${e.runtimeType}');
    }
    if (outage != _outage) return;
    onRedialed?.call();
    if (outage != _outage) return;
    _plan(_pause, outage);
    _pause *= 2;
    if (_pause > longestPause) _pause = longestPause;
  }

  /// Any answer will do. This address refuses everybody without a sign-in, so
  /// it reads no document, and a browser may see the refusal.
  static Future<void> _askServer(FirebaseFirestore db) =>
      http.get(firestoreUri('v1/projects/${db.app.options.projectId}/databases'));

  static const _channel = MethodChannel('tips.live/network');

  static Future<void> _connectAgain(FirebaseFirestore db) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // Off and on again keeps the lower connection there, and its wait.
      return _channel.invokeMethod('reconnect');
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
