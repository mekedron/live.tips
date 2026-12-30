import 'dart:async';

/// Firestore listeners of one account that outlive a refusal.
///
/// Firestore ends a listener for good when the server refuses it, also when that
/// lasts only for a moment: "Sign out everywhere else" ends the session of the
/// device that taps it, too, until that has its new one. So each listener that
/// ended begins again with the next [again], and only then: a device that is
/// really signed out does not keep trying.
class LastingListeners {
  /// How each listener that ended begins again.
  final _ended = <void Function()>{};
  int _sessions = 0;

  /// The stream of [listen], over all sessions until nobody listens. It has the
  /// errors, too.
  Stream<T> keep<T>(Stream<T> Function() listen) {
    late final StreamController<T> out;
    StreamSubscription<T>? sub;
    void begin() {
      final session = _sessions;
      sub = listen().listen(out.add, onError: (Object error, StackTrace stack) {
        unawaited(sub?.cancel());
        out.addError(error, stack);
        if (!out.hasListener) return;
        // The refusal of the old session can be heard after the new one began.
        session == _sessions ? _ended.add(begin) : begin();
      });
    }

    out = StreamController(
      sync: true,
      onListen: begin,
      onCancel: () {
        _ended.remove(begin);
        return sub?.cancel();
      },
    );
    return out.stream;
  }

  /// The account may let this device in again.
  void again() {
    _sessions++;
    final ended = [..._ended];
    _ended.clear();
    for (final begin in ended) {
      begin();
    }
  }
}
