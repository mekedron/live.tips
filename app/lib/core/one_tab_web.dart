import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'one_tab.dart';

OneTab openOneTab(String name) => _BrowserTab('livetips-$name');

/// A lock of the browser. It goes with the page, also when that crashes, and
/// holds in a tab whose timers the browser has slowed down.
class _BrowserTab implements OneTab {
  _BrowserTab(this._name);

  final String _name;

  /// Ends the request that holds the lock or waits for it.
  Completer<void>? _held;

  @override
  Future<bool> tryTake() => _request(ifAvailable: true);

  @override
  void take() => unawaited(_request(ifAvailable: false));

  Future<bool> _request({required bool ifAvailable}) async {
    if (_held != null) return true;
    final held = _held = Completer<void>();
    final answer = Completer<bool>();
    JSPromise<JSAny?> granted(web.Lock? lock) {
      if (!answer.isCompleted) answer.complete(lock != null);
      return (lock == null ? Future<void>.value() : held.future).toJS;
    }

    try {
      unawaited(web.window.navigator.locks
          .request(_name, web.LockOptions(ifAvailable: ifAvailable),
              granted.toJS)
          .toDart
          .then((_) {}, onError: (Object _) {
        if (!answer.isCompleted) answer.complete(false);
      }));
    } catch (_) {
      // A browser without locks.
      if (!answer.isCompleted) answer.complete(false);
    }
    final got = await answer.future;
    if (!got && identical(_held, held)) _held = null;
    return got;
  }

  @override
  void release() {
    _held?.complete();
    _held = null;
  }
}
