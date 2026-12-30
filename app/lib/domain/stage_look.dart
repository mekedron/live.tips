import 'stage_settings.dart';

/// The stage choices an older app does not know: new scenes, new vessels, the
/// look of the money and the currency of the amount that fills the vessel.
///
/// An older app replaces the whole settings document on every save, so a name
/// it cannot decode would be lost the first time it saves anything. That
/// document therefore holds only names every app knows (the stand-ins, see
/// [StageSettings.toJson]), and the real names live here, in
/// `users/{uid}/settings/stageLook`, which older apps never write. Without an
/// account the same fields sit under `stageLook` in the local settings blob.
///
/// Each new name is stored with the stand-in that was written next to it. The
/// name counts only while the settings still show that stand-in. When they show
/// something else, an older app picked another look on purpose. The currency is
/// stored with its amount in the same way.
class StageLook {
  const StageLook([this.json = const {}]);

  static const _scene = 'scene';
  static const _vessel = 'vessel';
  static const _money = 'money';
  static const _capacity = 'capacityOverrideMinor';
  static const _currency = 'capacityCurrency';
  static const _standIn = 'StandIn';

  /// The stored fields as they are. Names and fields of a later version are
  /// kept, not only the ones this app can show.
  final Map<String, dynamic> json;

  /// What the artist sees: [stage], decoded from the settings document, with
  /// the names of this look on top.
  StageSettings applyTo(StageSettings stage) => stage.copyWith(
        scene: _known(_scene, stage.scene.standInWire, JarScene.values,
            (v) => v.wire),
        vessel: _known(_vessel, stage.vessel.standInWire, JarVessel.values,
            (v) => v.wire),
        money: StageMoney.fromWire(_string(_money)),
        capacityOverrideMinor: stage.capacityOverrideMinor,
        capacityCurrency:
            stage.capacityOverrideMinor == json[_capacity]
                ? _string(_currency)
                : null,
      );

  /// This look after the artist's settings moved to [to]. [from] is what the
  /// stored documents showed before, null when there are none.
  ///
  /// Returns this same object when nothing has to be written: a save that does
  /// not change the look leaves the document alone, also when it holds a name
  /// this app does not know.
  StageLook pick({required StageSettings? from, required StageSettings to}) {
    // What every app would show if only the settings document were written.
    final shown = applyTo(StageSettings.fromJson(to.toJson()));
    final next = {...json};
    var changed = false;

    void put(String key, String? name, String? standIn) {
      changed = true;
      next
        ..remove(key)
        ..remove('$key$_standIn');
      if (name != null) next[key] = name;
      if (standIn != null) next['$key$_standIn'] = standIn;
    }

    if ((from != null && from.scene != to.scene) || shown.scene != to.scene) {
      final standIn = to.scene.standIn?.wire;
      put(_scene, standIn == null ? null : to.scene.wire, standIn);
    }
    if ((from != null && from.vessel != to.vessel) ||
        shown.vessel != to.vessel) {
      final standIn = to.vessel.standIn?.wire;
      put(_vessel, standIn == null ? null : to.vessel.wire, standIn);
    }
    if (shown.money != to.money) {
      put(_money, to.money == StageMoney.auto ? null : to.money.wire, null);
    }
    // Also when an older app saved an amount of its own meanwhile: the old
    // currency must not come back with the old number.
    if ((from != null &&
            from.capacityOverrideMinor != to.capacityOverrideMinor) ||
        shown.capacityCurrency != to.capacityCurrency) {
      final currency = to.capacityCurrency;
      if (currency != null || json.containsKey(_currency)) {
        changed = true;
        next
          ..remove(_capacity)
          ..remove(_currency);
        if (currency != null) {
          next[_capacity] = to.capacityOverrideMinor;
          next[_currency] = currency;
        }
      }
    }
    return changed ? StageLook(next) : this;
  }

  /// The value named under [key], when its stand-in is still [shown] and this
  /// app knows the name.
  T? _known<T>(
      String key, String shown, List<T> values, String Function(T) wireOf) {
    if (_string('$key$_standIn') != shown) return null;
    final name = _string(key);
    for (final v in values) {
      if (wireOf(v) == name) return v;
    }
    return null;
  }

  // Tolerant, like every other decoder of the settings.
  String? _string(String key) {
    final value = json[key];
    return value is String ? value : null;
  }
}
