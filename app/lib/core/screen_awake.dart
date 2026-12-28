import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screen_awake_native.dart'
    if (dart.library.js_interop) 'screen_awake_web.dart';

/// What [ScreenAwake] needs from the device. A seam for tests.
abstract class ScreenLock {
  /// Called when the browser says that the internet is back.
  VoidCallback? onOnline;

  /// Called at every tap, also at one on the 3D stage.
  VoidCallback? onTap;

  /// Brings in what [hold] needs. Throws when it does not come, and can then
  /// be called again.
  Future<void> load();

  /// Keeps the screen on, or lets it go dark again. Does nothing when that is
  /// already so. Throws when the browser refuses: Safari allows it only for
  /// seconds after a tap, until it has allowed it once.
  Future<void> hold(bool on);

  void dispose() {}
}

final screenAwakeProvider = Provider<ScreenAwake>((ref) {
  final awake = ScreenAwake(openScreenLock());
  ref.onDispose(awake.dispose);
  return awake;
});

/// The web stage runs in a frame of its own. It sends this event to the app's
/// window for every tap that lands in there.
const kFrameTapEvent = 'livetips-frame-tap';

/// Keeps the screen on while somebody holds it: the stage, and the tap that
/// opens it.
///
/// In the web app this needs a small file from the server. Home loads it, so
/// that a set can start without internet, and it is asked for until it is here.
class ScreenAwake {
  ScreenAwake(this._lock) {
    _lock.onOnline = _retryNow;
    _lock.onTap = () {
      if (_loaded && !_on && _holds.isNotEmpty) unawaited(_run());
    };
  }

  final ScreenLock _lock;

  /// Seconds until the next try. The last one repeats.
  static const _retry = [5, 15, 30, 60];

  final _holds = <ScreenHold>{};

  /// Whether the screen was ever asked for, and whether it was granted.
  var _asked = false;
  var _on = false;
  Timer? _timer;
  var _tries = 0;
  var _loaded = false;
  var _running = false;
  var _again = false;
  var _disposed = false;

  /// Loads what is needed, without keeping the screen on.
  void prepare() => _retryNow();

  /// Keeps the screen on until [ScreenHold.release], and until everybody else
  /// has released it too.
  ScreenHold hold() {
    final hold = ScreenHold._(this);
    _holds.add(hold);
    _retryNow();
    return hold;
  }

  /// For a tap that opens the stage after [start], which may wait for seconds.
  /// By then a browser no longer counts the tap, so the screen is asked for now.
  Future<T> during<T>(Future<T> Function() start) async {
    final hold = this.hold();
    try {
      return await start();
    } finally {
      // The stage opens in the next frame, and holds the screen itself.
      unawaited(SchedulerBinding.instance.endOfFrame
          .then((_) => hold.release()));
    }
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
    final wanted = _holds.isNotEmpty;
    if (!wanted && !_asked || _disposed) return;
    _asked = true;
    _on = false;
    try {
      await _lock.hold(wanted);
      _on = wanted;
    } catch (e) {
      debugPrint('screen awake: $wanted refused: $e');
    }
  }
}

class ScreenHold {
  ScreenHold._(this._awake);

  final ScreenAwake _awake;

  /// The app is on the screen again: a browser lets the screen go when the
  /// artist leaves the tab.
  void renew() => _awake._retryNow();

  void release() {
    if (_awake._holds.remove(this)) _awake._retryNow();
  }
}
