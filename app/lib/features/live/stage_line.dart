import '../../data/stripe/stripe_problem.dart';
import '../../data/tip_channel.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';

/// The one line of the new flow above the stage when tips may be missing there,
/// or null. The artist plays, so there is nothing to tap. What needs doing after
/// the set comes before a lost connection, which comes back by itself.
String? stageLine(AppState app, LiveState live) {
  final stuck = live.health == PollHealth.error;
  if (live.relay == RelayHealth.unauthorized) {
    return 'start.stage.code_stopped';
  }
  if (live.relay == RelayHealth.deviceLimit) return 'start.stage.many_devices';
  if (stuck && (live.problem?.needsNewKey ?? false)) {
    return 'start.stage.cards';
  }
  // Stripe alone can be out of order while the internet is there.
  final feedDown = stuck && live.problem != StripeProblem.busy;
  final offline = switch (live.relay) {
    // With an account, or with cards alone, there is one feed.
    null => feedDown,
    // While one of the two still brings tips, the internet is there.
    RelayHealth.down => !app.hasStripe || feedDown,
    _ => false,
  };
  return offline ? 'start.stage.offline' : null;
}
