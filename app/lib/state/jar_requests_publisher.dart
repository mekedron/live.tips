import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/relay/relay_client.dart';
import '../domain/live_session.dart';
import '../domain/relay_jar.dart';
import '../domain/request_queue.dart';

/// Where the account says a set stands.
enum SetInAccount {
  ledHere,
  ledElsewhere,

  /// No set runs.
  over,

  /// Another set runs.
  replaced,
}

/// What is on its way to one jar's fan page. The publishers of successive sets
/// share it: the last message of one set can still be under way when the next
/// set speaks.
class JarRequestsLine {
  /// Each with whether it closes the requests and does nothing else.
  final _unanswered = <Future<void>, bool>{};
  JarRequestsPublisher? _speaker;

  /// Ends when every message sent so far has its answer. Null when all do.
  Future<void>? get _settled =>
      _unanswered.isEmpty ? null : Future.wait(_unanswered.keys.toList());

  /// Whether a message is on its way that can open the requests again.
  bool get mayStillOpen => _unanswered.containsValue(false);

  void track(Future<void> call, {bool closes = false}) {
    late final Future<void> answer;
    // First of all that wait for [call]: none of them may still find it here.
    void settled(Object? _) => _unanswered.remove(answer);
    answer = call.then(settled, onError: settled);
    _unanswered[answer] = closes;
  }
}

/// Publishes a live session's request state — the open window and the
/// ranked queue — to the relay jar, so the server-rendered fan page stays
/// truthful about what fans are voting for.
///
/// One publisher per session, owned by the controller alongside the
/// coordinator. WHO calls it is the caller's business: the controller gates
/// on [SessionCoordinator.publishesRequests] (local: always; cloud: the
/// leader), so the fan page hears exactly one voice per session.
///
/// WHAT it says depends on who computes the totals
/// ([SessionCoordinator.serverComputesRequestTotals], #71 Phase 3):
///
///  * local jars — the wholesale `queue` mirror, exactly as always: their
///    tips flow through pendingTips, which the server never aggregates;
///  * routed (cloud) jars — the server bumps each entry's totals inside the
///    tip POST's own transaction and takes only the verdicts from here. The
///    device that leads the set sends its queue with the name of the set
///    ([onOpenChanged] with resetQueue). The page of another set then forgets
///    that one's songs. And when the queue has more requests than the page, the
///    server counts the set's stored tips again: a fan can have paid through a
///    page that the band has no more. A server from before that takes the queue
///    as it is, once per set. So a former leader, which may lack tips, sends
///    `statuses` (verdicts) until this device has named the set.
///
/// **Nothing is lost while the set runs here.** What the server has not
/// confirmed is sent again, always as the state is by then:
///
///  * One message at a time. After [patience] the publisher stops waiting for
///    an answer, but the message can still arrive. So once it is settled the
///    current state is said again, and the newest word stays the last one.
///  * A lost connection and a server in trouble are repeated, a refusal is
///    not: it would be refused again. The next change tries anew.
///  * A late word that is no longer true is corrected by the one who said it.
///  * A change goes out at once. Before a repeat, and before the first word to
///    a new page of the band, [whereIsSet] asks the account whether this device still leads the set. Another one may have
///    taken it over or stopped it meanwhile, and then this one has nothing
///    more to say.
///
/// The close at the end of a set is not repeated here: [onStop] says whether it
/// got through, and `SetSettler` does the rest. A session must never feel a
/// relay hiccup, so every failure ends in a debugPrint.
class JarRequestsPublisher {
  JarRequestsPublisher({
    required RelayClient client,
    RelayClient Function()? clientNow,
    required RelayJar? jar,
    required String? secret,
    bool serverComputesTotals = false,
    this.throttle = const Duration(seconds: 5),
    this.patience = const Duration(seconds: 10),
    this.whereIsSet,
    this.onWindow,
    JarRequestsLine? line,
  })  : _client = client,
        _clientNow = clientNow ?? (() => client),
        _jar = jar,
        _secret = secret,
        _serverComputesTotals = serverComputesTotals,
        _line = line ?? JarRequestsLine();

  final RelayClient _client;

  /// The client for a word after the end of the set. [_client] speaks for the
  /// account of the set, which can be signed out by then.
  final RelayClient Function() _clientNow;

  /// See the class doc: false publishes the wholesale queue, true publishes it
  /// with the name of its set, or verdicts only.
  final bool _serverComputesTotals;

  /// Null jar/secret makes the whole publisher a silent no-op — demo
  /// sessions and Stripe-only installs have no fan page to keep truthful.
  final RelayJar? _jar;
  final String? _secret;

  /// Queue publishes are trailing-edge throttled to one per this window: a
  /// storm of request tips must not turn into a callable per tip (the relay
  /// caps ~720/uid/hour — one per 5s, exactly this). The LAST state always
  /// lands: a suppressed call schedules a timer that publishes whatever the
  /// session holds when it fires. Repeats after a failure keep the same
  /// distance and grow to three times it.
  final Duration throttle;

  /// How long one message may take before the next one goes out.
  final Duration patience;

  /// Asks the account, not this device's copy of it, about the set with this
  /// id. Throws when nobody can say, also after a sign-out. Null without an
  /// account: then no other device can be in the set.
  final Future<SetInAccount> Function(String sessionId)? whereIsSet;

  /// Called right before each word on open requests. From then on the close of
  /// an older set must not be sent any more.
  final void Function()? onWindow;

  final JarRequestsLine _line;

  Timer? _timer;
  DateTime? _lastAt;
  LiveSession? _latest;
  bool _disposed = false;

  /// What the server has not confirmed: anything at all, the open flag, the
  /// reset of a fresh set.
  bool _due = false;
  bool _openDue = false;
  bool _resetDue = false;

  /// The page has heard from here which set it belongs to.
  bool _named = false;

  /// What is due holds a change that was never sent. Otherwise it is a repeat.
  bool _fresh = false;

  bool _asking = false;
  bool _sending = false;
  int _failures = 0;

  /// The last word sent about the window.
  bool? _saidOpen;

  /// The queue changed (a request tip landed, a song was marked played…).
  /// Throttled; sends no `open` unless one is still unconfirmed — while the
  /// window is open the server re-arms it on every queue push, so a publishing
  /// session never lapses.
  void onQueueChanged(LiveSession session) {
    if (_disposed) return;
    _latest = session;
    _due = true;
    // It would take an open flag along that is a repeat.
    if (!_openDue && !_resetDue) _fresh = true;
    _schedule();
  }

  /// The open flag flipped (or a session just began/resumed) — immediate,
  /// and the queue state rides along so the page is whole in one poll.
  ///
  /// [resetQueue] names the set to a routed jar, whose page then drops the
  /// songs of another one. For a device that leads the set. Meaningless on a
  /// local jar, whose every publish is wholesale anyway.
  void onOpenChanged(LiveSession session, {bool resetQueue = false}) {
    if (_disposed) return;
    _latest = session;
    _due = _openDue = _fresh = true;
    _resetDue = _resetDue || resetQueue;
    unawaited(_publish());
  }

  /// The band has another page now, and it knows nothing of the running set:
  /// it gets everything at once. [whereIsSet] is asked first, as before a
  /// repeat: this device may have lost the lead, and with it some tips, without
  /// having heard of it yet.
  void onNewPage(LiveSession session) {
    if (_disposed) return;
    _latest = session;
    _due = _openDue = _resetDue = true;
    unawaited(_publish());
  }

  /// Whether there is a fan page that can be closed. This device may not have
  /// its secret yet: an account can close its own page without it.
  bool get hasPage =>
      _jar != null && (_secret != null || _serverComputesTotals);

  /// [session] ended here — `{open: false}` so the fan page stops selling
  /// requests now instead of when the 12h window lapses. It does not wait for a
  /// message that is still on its way, because the app may be closed next, and
  /// is said again after that one.
  ///
  /// The close names its set, also on a device that only joined it: another
  /// device can start a new one while it is on its way.
  ///
  /// Completes with whether the page is closed for good. Never throws.
  Future<bool> onStop(LiveSession session) async {
    if (_disposed) return false;
    _latest = session;
    _retire();
    final older = _line._settled;
    final closed = _close(_client, session);
    if (older == null) return closed;
    await older;
    return _closeAgain(stoppedHere: true);
  }

  /// Cancels any pending publish. Idempotent; [onStop] implies it. The abandon
  /// path (remote-ended, controller teardown) lands here WITHOUT onStop:
  /// closing the window is the stopping device's job. But a message from here
  /// can have crossed its close and opened the window again, so this device
  /// says it once more when the account confirms that no set runs.
  void dispose() {
    if (_disposed) return;
    _retire();
    if (_saidOpen != true || whereIsSet == null) return;
    unawaited((_line._settled ?? Future<void>.value())
        .then((_) => _closeAgain(stoppedHere: false)));
  }

  void _retire() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }

  void _schedule() {
    if (_sending || _timer != null) return;
    final last = _lastAt;
    final wait =
        last == null ? Duration.zero : throttle - DateTime.now().difference(last);
    if (wait <= Duration.zero) {
      unawaited(_publish());
    } else {
      _again(wait);
    }
  }

  void _again(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, () {
      _timer = null;
      unawaited(_publish());
    });
  }

  Future<void> _publish() async {
    final session = _latest;
    if (_sending || _disposed || !_due || session == null) return;
    if (_jar == null || _secret == null) return;
    if (!_fresh && !await _mayRepeat(session)) return;
    // Another call may have sent it during the wait.
    if (_sending || _disposed || !_due) return;
    _timer?.cancel();
    _timer = null;
    _sending = true;
    final open = _openDue;
    final reset = _resetDue;
    _due = _openDue = _resetDue = _fresh = false;
    try {
      await _send(session, open: open, reset: reset);
      _failures = 0;
      _named = _named || reset;
    } catch (e) {
      _logged(e);
      // Pressed meanwhile: that is no repeat and does not wait.
      final pressed = _fresh && _openDue;
      final changed = _due;
      _due = true;
      _openDue = _openDue || open;
      _resetDue = _resetDue || reset;
      _fresh = pressed;
      if (_disposed) return;
      if (pressed) {
        _again(Duration.zero);
      } else if (!_isRefusal(e) || changed) {
        // A change that came in meanwhile is tried even after a refusal.
        _againLater(e);
      }
      return;
    } finally {
      _sending = false;
    }
    if (_openDue) {
      unawaited(_publish());
    } else if (_due) {
      _schedule();
    }
  }

  void _againLater(Object e) {
    _failures++;
    _again(_isOverLimit(e) ? throttle * 12 : throttle * min(_failures, 3));
  }

  /// Whether this device still has a say in what it repeats. A change that
  /// comes in while the account is asked does not wait for the answer.
  Future<bool> _mayRepeat(LiveSession session) async {
    final ask = whereIsSet;
    if (ask == null) return true;
    if (_asking) return false;
    _asking = true;
    try {
      final where = await ask(session.id);
      if (_disposed || _sending || !_due) return false;
      if (_fresh || where == SetInAccount.ledHere) return true;
      _due = _openDue = _resetDue = false;
      _timer?.cancel();
      _timer = null;
    } catch (e) {
      _logged(e);
      if (!_disposed && !_sending && _due && !_fresh) _againLater(e);
    } finally {
      _asking = false;
    }
    return false;
  }

  Future<void> _send(LiveSession session,
      {required bool open, required bool reset}) {
    _lastAt = DateTime.now();
    if (open) {
      _saidOpen = session.requestsOpen;
      onWindow?.call();
    }
    final queue = RequestQueue.fromSession(session);
    // queue and statuses are mutually exclusive on the wire (a wholesale set
    // and a field-targeted write under it cannot share one update).
    final wholesale = !_serverComputesTotals || reset || _named;
    final older = _line._settled;
    final call = _client.setJarRequests(
      jar: _jar!,
      secret: _secret!,
      open: open ? session.requestsOpen : null,
      queue: wholesale ? queue.toWirePayload() : null,
      resetBy: _serverComputesTotals && wholesale ? session.id : null,
      statuses: wholesale ? null : queue.toStatusesWirePayload(),
    );
    _line
      .._speaker = this
      ..track(call);
    if (open) {
      final said = session.requestsOpen;
      unawaited(call.then((_) => _correct(said), onError: (_) {}));
    }
    if (older != null) unawaited(older.then((_) => _sayAgain()));
    return call.timeout(patience);
  }

  /// A message from before the last one is settled only now, and may have
  /// reached the page after it.
  void _sayAgain() {
    if (_disposed || _line._speaker != this) return;
    _due = _openDue = true;
    if (_timer == null) unawaited(_publish());
  }

  /// The server has only now taken in that requests are open, or not, and it is
  /// the other way round by then. A press on another device is passed on by the
  /// leader, who does not know of a late word from here: so whoever said it
  /// corrects it, leader or not.
  void _correct(bool said) {
    if (_disposed ||
        _line._speaker != this ||
        _latest?.requestsOpen == said) {
      return;
    }
    _due = _openDue = _fresh = true;
    unawaited(_publish());
  }

  /// Whether the page took it. One that is gone takes no requests either.
  Future<bool> _close(RelayClient client, LiveSession? session) async {
    final jar = _jar;
    final secret = _secret;
    if (jar == null || secret == null) return false;
    // Without an account the page knows no names of sets.
    final call = client.setJarRequests(
        jar: jar,
        secret: secret,
        open: false,
        closeOf: _serverComputesTotals ? session?.id : null);
    _line
      .._speaker = this
      ..track(call, closes: true);
    try {
      await call;
      return true;
    } catch (e) {
      _logged(e);
      return e is RelayApiException && e.isNotFound;
    }
  }

  Future<bool> _closeAgain({required bool stoppedHere}) async {
    final where = whereIsSet;
    final session = _latest;
    if (where != null && session != null) {
      try {
        final now = await where(session.id);
        if (now == SetInAccount.replaced) return false;
        if (!stoppedHere && now != SetInAccount.over) return false;
      } catch (_) {
        if (!stoppedHere) return false;
      }
    }
    // The next set has the word.
    if (_line._speaker != this) return false;
    return _close(_clientNow(), session);
  }

  /// The server's own no. Everything else — no connection, no answer, a
  /// server in trouble or over its limit — can go through the next time.
  static bool _isRefusal(Object e) =>
      e is RelayApiException &&
      const {
        'invalid-argument',
        'failed-precondition',
        'out-of-range',
        'unauthenticated',
        'permission-denied',
        'not-found',
        'already-exists',
        'unimplemented',
      }.contains(e.code);

  static bool _isOverLimit(Object e) =>
      e is RelayApiException && e.code == 'resource-exhausted';

  static void _logged(Object e) =>
      debugPrint('jar requests publish failed (fan page may lag): $e');
}
