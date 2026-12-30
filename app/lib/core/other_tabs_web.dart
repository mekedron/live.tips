import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'other_tabs.dart';

OtherTabs openOtherTabs() => _BrowserTabs();

class _BrowserTabs implements OtherTabs {
  /// Held "exclusive" by the tab that leaves and "shared" by everything that
  /// must not meet it. The browser frees it with the page, also when that
  /// crashes.
  static const _lock = 'livetips-leaving';

  /// How long either side waits for the other one. Without internet a tab can
  /// hold the lock for as long as it is open.
  static const _wait = Duration(seconds: 1);

  @override
  bool get possible => true;

  @override
  late final Stream<void> news = _news();

  Stream<void> _news() {
    final news = StreamController<void>.broadcast();
    void tell(web.Event _) => news.add(null);
    // Only the other tabs get this one.
    web.EventStreamProviders.storageEvent.forTarget(web.window).listen(tell);
    web.EventStreamProviders.pageShowEvent.forTarget(web.window).listen(tell);
    web.EventStreamProviders.focusEvent.forTarget(web.window).listen(tell);
    const web.EventStreamProvider<web.Event>('visibilitychange')
        .forTarget(web.document)
        .where((_) => web.document.visibilityState == 'visible')
        .listen(tell);
    return news.stream;
  }

  /// As shared_preferences_web writes it.
  @override
  String? stored(String key) {
    final raw = web.window.localStorage.getItem('flutter.$key');
    if (raw == null) return null;
    try {
      return switch (jsonDecode(raw)) { final String text => text, _ => null };
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void Function()> startLeaving() async {
    final held = Completer<void>();
    final giveUp = web.AbortController();
    final granted = _request(held.future,
        web.LockOptions(mode: 'exclusive', signal: giveUp.signal));
    // It goes on waiting for the lock: until then no other tab gets in either.
    await granted.timeout(_wait, onTimeout: () => true);
    return () {
      held.complete();
      giveUp.abort();
    };
  }

  @override
  Future<T?> unlessLeaving<T>(Future<T> Function() work) async {
    final held = Completer<void>();
    if (!await _enter(held.future, _wait)) return null;
    try {
      return await work();
    } finally {
      held.complete();
    }
  }

  @override
  Future<bool> leavingOver() =>
      _enter(Future.value(), const Duration(seconds: 10));

  Future<bool> _enter(Future<void> until, Duration patience) async {
    final giveUp = web.AbortController();
    final timer = Timer(patience, () => giveUp.abort());
    try {
      return await _request(
          until, web.LockOptions(mode: 'shared', signal: giveUp.signal));
    } finally {
      timer.cancel();
    }
  }

  /// Whether the lock is ours, until [until] completes. Also true in a browser
  /// without locks: there the app does what it always did.
  Future<bool> _request(Future<void> until, web.LockOptions options) {
    final answer = Completer<bool>();
    JSPromise<JSAny?> granted(web.Lock? _) {
      if (!answer.isCompleted) answer.complete(true);
      return until.toJS;
    }

    try {
      unawaited(web.window.navigator.locks
          .request(_lock, options, granted.toJS)
          .toDart
          .then((_) {}, onError: (Object _) {
        if (!answer.isCompleted) answer.complete(false);
      }));
    } catch (_) {
      if (!answer.isCompleted) answer.complete(true);
    }
    return answer.future;
  }
}
