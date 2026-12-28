import 'tip.dart';

/// How one tip played out against the vessel, computed at receipt time by
/// [LiveSession.addTipAttributed]. The stage renderers consume this
/// verbatim: pour `deltaPct`, retire `rollovers` full vessels, land the fresh
/// vessel at `jarPctAfter`. Money truth never leaves Dart — the renderer only
/// receives capacity fractions. `goalDeltaPct` is the HUD's: "big tip"
/// treatments scale against the night's goal, not the vessel (a €1 tip into
/// an €8 pint is not a big tip).
class JarTipAttribution {
  const JarTipAttribution({
    required this.tip,
    required this.deltaPct,
    required this.goalDeltaPct,
    required this.jarPctAfter,
    required this.rollovers,
    required this.bankedJarsAfter,
  });

  final Tip tip;

  /// The tip in the session's currency / capacityMinor at the moment it
  /// arrived. 0 when there is no rate to convert it.
  final double deltaPct;

  /// The tip in the session's currency / goalMinor at the moment it arrived.
  /// 0 when there is no rate to convert it.
  final double goalDeltaPct;

  /// Fill of the (possibly fresh) vessel after banking, in [0, 1) of its
  /// capacity.
  final double jarPctAfter;

  /// Whole vessels this tip filled to the brim (usually 0).
  final int rollovers;

  /// Trophy count after this tip.
  final int bankedJarsAfter;
}
