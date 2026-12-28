import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screen_awake_native.dart'
    if (dart.library.js_interop) 'screen_awake_web.dart';

/// What [ScreenAwake] needs from the device. A seam for tests.
abstract class ScreenLock {
  /// Called when the browser says that the internet is back.
  VoidCallback? onOnline;

  /// Brings in what [hold] needs. Throws when it does not come, and can then
  /// be called again.
  Future<void> load();

  /// Keeps the screen on, or lets it go dark again. Does nothing when that is
  /// already so.
  Future<void> hold(bool on);

  void dispose() {}
}

final screenAwakeProvider = Provider<ScreenAwake>((ref) {
  final awake = ScreenAwake(openScreenLock());
  ref.onDispose(awake.dispose);
  return awake;
});

/// Keeps the screen on while the stage is open.
///
/// In the web app this needs a small file from the server. Home loads it, so
/// that a set can start without internet, and it is asked for until it is here.
class ScreenAwake {
  ScreenAwake(this._lock) {
    _lock.onOnline = _retryNow;
  }

  final ScreenLock _lock;

  /// Seconds until the next try. The last one repeats.
  static const _retry = [5, 15, 30, 60];

  /// Null until a stage was open.
  bool? _wanted;
  Timer? _timer;
  var _tries = 0;
  var _loaded = false;
  var _running = false;
  var _again = false;
  var _disposed = false;

  /// Loads what is needed, without keeping the screen on.
  void prepare() => _retryNow();

  /// The stage is open, or it is on the screen again: a browser lets the
  /// screen go when the artist leaves the tab.
  void on() {
    _wanted = true;
    _retryNow();
  }

  void off() {
    _wanted = false;
    _retryNow();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _lock.dispose();
  }

  void _retryNow() {
    _tries = 0;
    unawaited(_run());
  }

  /// One step at a time, because the package mixes up calls that overlap.
  Future<void> _run() async {
    _again = true;
    if (_running) return;
    _running = true;
    while (_again && !_disposed) {
      _again = false;
      _timer?.cancel();
      await _step();
    }
    _running = false;
  }

  Future<void> _step() async {
    if (!_loaded) {
      try {
        await _lock.load();
        _loaded = true;
      } catch (e) {
        debugPrint('screen awake: not loaded: $e');
        if (_disposed) return;
        final seconds = _retry[_tries.clamp(0, _retry.length - 1)];
        _tries++;
        _timer = Timer(Duration(seconds: seconds), _run);
        return;
      }
    }
    final wanted = _wanted;
    if (wanted == null || _disposed) return;
    try {
      await _lock.hold(wanted);
    } catch (e) {
      debugPrint('screen awake: $wanted refused: $e');
    }
  }
}
