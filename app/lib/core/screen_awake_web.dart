import 'dart:js_interop';

// The package exports this class only to web builds, and the analyzer does not
// see it there.
// ignore: implementation_imports
import 'package:wakelock_plus/src/wakelock_plus_web_plugin.dart';
import 'package:web/web.dart' as web;

import 'screen_awake.dart';

ScreenLock openScreenLock() => _BrowserScreenLock();

class _BrowserScreenLock extends ScreenLock {
  _BrowserScreenLock() {
    _onOnline = ((web.Event _) => onOnline?.call()).toJS;
    web.window.addEventListener('online', _onOnline);
    _onTap = ((web.Event _) => onTap?.call()).toJS;
    for (final type in _taps) {
      web.window.addEventListener(type, _onTap, true.toJS);
    }
  }

  static const _taps = ['pointerup', 'touchend', 'keydown', kFrameTapEvent];

  late final JSFunction _onOnline;
  late final JSFunction _onTap;

  /// Not `WakelockPlus`: its one instance remembers a failed load for good.
  var _plugin = WakelockPlusWebPlugin();

  @override
  Future<void> load() async {
    try {
      // Reading it loads the file of the package.
      await _plugin.enabled;
    } catch (_) {
      _plugin = WakelockPlusWebPlugin();
      rethrow;
    }
  }

  @override
  Future<void> hold(bool on) async {
    if (await _plugin.enabled != on) await _plugin.toggle(enable: on);
  }

  @override
  void dispose() {
    web.window.removeEventListener('online', _onOnline);
    for (final type in _taps) {
      web.window.removeEventListener(type, _onTap, true.toJS);
    }
  }
}
