import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/live_session_controller.dart';

/// Asks again for card tips that lack a connection, while the artist looks at
/// them and no set runs. Nothing tells the app that the connection is back, so
/// it asks less and less often.
mixin OfflineRetry<W extends ConsumerStatefulWidget>
    on ConsumerState<W>, WidgetsBindingObserver {
  /// The tips on the screen lack a connection. What hides them inside the
  /// screen itself counts here, too.
  bool get lacksConnection;

  /// An answer is on its way. [planRetry] has to be called when it is here.
  bool get asking;

  /// Asks without a sign of it.
  void retry();

  Timer? _retry;
  static const _shortestPause = Duration(seconds: 2);
  static const _longestPause = Duration(seconds: 15);
  Duration _pause = _shortestPause;

  /// The artist looks at this tab of the shell.
  bool get visible => _visible;
  bool _visible = true;

  /// No page or dialog lies over the screen.
  bool _uncovered = true;

  bool get _waits {
    final front = WidgetsBinding.instance.lifecycleState;
    return lacksConnection &&
        _visible &&
        _uncovered &&
        (front == null || front == AppLifecycleState.resumed) &&
        ref.read(liveSessionProvider) == null;
  }

  /// Plans the next try, or none. To be called when [lacksConnection] or
  /// [asking] changed.
  void planRetry() {
    _retry?.cancel();
    if (asking) return;
    if (!_waits) {
      _pause = _shortestPause;
      return;
    }
    _retry = Timer(_pause, () {
      if (!mounted || !_waits) return;
      final next = _pause * 2;
      _pause = next < _longestPause ? next : _longestPause;
      retry();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = Visibility.of(context);
    _uncovered = ModalRoute.isCurrentOf(context) ?? true;
    planRetry();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    planRetry();
  }

  @override
  void dispose() {
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
