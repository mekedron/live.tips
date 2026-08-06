import '../../../domain/tip.dart';
import '../../../state/live_session_controller.dart';

/// Immutable value snapshot of everything a stage renders. Built fresh from
/// [LiveState] on every rebuild; stages diff by FIELDS (the controller
/// mutates the same LiveSession instance, so object identity means nothing).
class StageSnapshot {
  const StageSnapshot({
    required this.totalMinor,
    required this.goalMinor,
    required this.capacityMinor,
    required this.currentJarMinor,
    required this.bankedMinor,
    required this.bankedJars,
    required this.jarPct,
    required this.count,
    required this.currency,
    required this.goalReached,
    this.approximateTotal = false,
    this.lastTip,
    this.biggest,
    this.recentTips = const [],
  });

  final int totalMinor;
  final int goalMinor;

  /// The vessel's fill denominator — what one full vessel banks.
  final int capacityMinor;
  final int currentJarMinor;
  final int bankedMinor;
  final int bankedJars;

  /// Current-vessel fill in [0, 1) of its capacity (post eager banking).
  final double jarPct;
  final int count;
  final String currency;
  final bool goalReached;

  /// The set mixed currencies, so [totalMinor] is a converted approximation.
  final bool approximateTotal;
  final Tip? lastTip;
  final Tip? biggest;

  /// Latest first, capped — for the feed / mini-feed.
  final List<Tip> recentTips;

  factory StageSnapshot.fromState(LiveState live) {
    final s = live.session;
    return StageSnapshot(
      totalMinor: s.totalMinor,
      goalMinor: s.goalMinor,
      capacityMinor: s.capacityMinor,
      currentJarMinor: s.currentJarMinor,
      bankedMinor: s.bankedMinor,
      bankedJars: s.bankedJars,
      jarPct: s.jarPct,
      count: s.count,
      currency: s.currency,
      goalReached: s.goalReached,
      approximateTotal: s.isMixedCurrency,
      lastTip: live.lastTip,
      biggest: s.biggest,
      recentTips: s.tips.reversed.take(14).toList(),
    );
  }

  /// Clamped 0..1 progress for the classic goal bar.
  double get progress =>
      goalMinor <= 0 ? 0 : (totalMinor / goalMinor).clamp(0.0, 1.0).toDouble();

  @override
  bool operator ==(Object other) =>
      other is StageSnapshot &&
      other.totalMinor == totalMinor &&
      other.goalMinor == goalMinor &&
      other.capacityMinor == capacityMinor &&
      other.bankedMinor == bankedMinor &&
      other.bankedJars == bankedJars &&
      other.count == count &&
      other.currency == currency &&
      other.lastTip?.id == lastTip?.id;

  @override
  int get hashCode => Object.hash(totalMinor, goalMinor, capacityMinor,
      bankedMinor, bankedJars, count, currency, lastTip?.id);
}
