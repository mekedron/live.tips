/// The performer's stage-visual preferences, persisted inside [AppSettings].
///
/// Wire values (`wire`) match the stage library's bridge protocol keys
/// (renderer/PROTOCOL.md) — decode is tolerant: unknown stored values fall
/// back to defaults so an old app build never chokes on newer settings.
library;

import '../core/money.dart';
import 'suggested_amounts.dart';

/// How the live screen is rendered.
enum StageStyle {
  /// Today's numbers-first screen: big total, goal bar, feed. Fully native,
  /// works everywhere — also the terminal fallback when WebView is missing.
  classic('classic', 'Classic'),

  /// The Canvas-2D jar. Kept in the library so already-saved stages and the
  /// bridge keep resolving it, but hidden from the picker (see [selectable]):
  /// the flat 2D jar reads worse than a 3D scene that runs a little slow, so
  /// it's no longer something a performer lands on — by choice or by fallback.
  jar2d('jar2d', '2D jar'),

  /// The full three.js jar with backdrop scenes.
  jar3d('jar3d', '3D scene');

  const StageStyle(this.wire, this.label);
  final String wire;
  final String label;

  static StageStyle fromWire(String? wire,
          {StageStyle fallback = StageStyle.jar3d}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);

  /// Styles the picker offers. [jar2d] is intentionally left out — it stays a
  /// valid library/wire value, just not something a performer can pick.
  static List<StageStyle> get selectable =>
      values.where((v) => v != jar2d).toList(growable: false);
}

/// What a vessel holds — coins for [jar]s, liquid for [beer] glasses. Future
/// drinks (whiskey, …) extend this rather than growing bool flags on the
/// vessel enum.
enum VesselKind { jar, beer }

/// Vessels the 3D renderer can stand on stage (real-world dimensions).
///
/// [capacityEuros] is the vessel's capacity in euros — the money that fills it
/// before it banks and joins the pyramid (the prototype's clean ladder:
/// 20 / 50 / 100 / … / 6000; a beer glass holds one beer's price). Every other
/// currency gets its own number from [capacityIn], so that a small tip fills
/// the same part everywhere. The performer can override it per venue via
/// [StageSettings.capacityOverrideMinor].
enum JarVessel {
  /// Not a vessel — the "match my goal" pick. It persists and shows in the
  /// picker, but must never cross the renderer bridge: resolve it with
  /// [resolveForGoal] wherever a real vessel is needed. Old builds that
  /// meet a stored `auto` fall back through [fromWire] to a real jar.
  auto('auto', 'Auto — fits your goal', 0),

  caviar('caviar', 'Caviar jar — 95 ml', 20),
  tin('tin', 'Tin can — 0.3 L', 50),
  mug('mug', 'Beer mug — 0.5 L', 100),
  // A vessel with a stand-in comes after it: both hold the same, and "Auto —
  // fits your goal" takes the first vessel that fits, so never the new one.
  hat('hat', 'Hat with a feather', 100, standIn: mug),
  jar05('jar05', 'Jar — 0.5 L', 125),
  guitarCase('guitar-case', 'Guitar case', 125, standIn: jar05),
  jar1('jar1', 'Jar — 1 L', 250),
  cauldron('cauldron', 'Cauldron', 250, standIn: jar1),
  jar2('jar2', 'Jar — 2 L', 500),
  chest('chest', 'Treasure chest', 500, standIn: jar2),
  // Hidden from the picker (see [selectable]) but kept in the library so
  // already-saved stages and the renderer bridge keep resolving it. The plain
  // 2 L [jar2] is the selectable stand-in and the default.
  stage('stage', 'Stage jar — stylized 2 L', 500),
  jar3('jar3', 'Jar — 3 L', 1000),
  jar5('jar5', 'Pickle jar — 5 L', 1500),
  bucket('bucket', 'Bucket — 10 L', 3000),
  bowl('bowl', 'Fishbowl — 20 L', 6000),

  // Declared after the jars: [forGoal] walks declaration order, and a
  // drink must never be what "Auto — fits your goal" lands on.
  pint('pint', 'Beer glass — pint', 10, kind: VesselKind.beer);

  const JarVessel(this.wire, this.label, this.capacityEuros,
      {this.kind = VesselKind.jar, this.standIn});
  final String wire;
  final String label;
  final int capacityEuros;
  final VesselKind kind;

  /// What fills the vessel in [currency], in its smallest unit.
  int capacityIn(String currency) => likeEuros(capacityEuros, currency);

  /// The vessel an older app shows in place of this one, null when every app
  /// knows it. It holds the same amount, so every device counts the same.
  final JarVessel? standIn;

  /// The name for the settings document that older apps read.
  String get standInWire => (standIn ?? this).wire;

  /// Whether banknotes fit in: a glass holds beer, and the three smallest
  /// vessels are narrower than a folded note.
  bool get holdsNotes =>
      kind == VesselKind.jar &&
      this != caviar &&
      this != tin &&
      this != mug;

  static JarVessel fromWire(String? wire,
          {JarVessel fallback = JarVessel.mug}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);

  /// Vessels the picker offers. [stage] is intentionally left out — it stays a
  /// valid library/wire value, just not something a performer can pick.
  static List<JarVessel> get selectable =>
      values.where((v) => v != stage).toList(growable: false);

  /// Smallest jar whose rated capacity covers the goal (the biggest one for
  /// stadium-sized dreams). Skips the [auto] sentinel — its zero capacity is
  /// not a real jar, and a ≤0 goal must still land on [caviar] — and skips
  /// drinks: an 8€ pint must not hijack small goals.
  static JarVessel forGoal(int goalMinor, String currency) => values.firstWhere(
      (v) =>
          v != auto &&
          v.kind == VesselKind.jar &&
          v.capacityIn(currency) >= goalMinor,
      orElse: () => JarVessel.bowl);

  /// The vessel to actually render: [auto] follows the goal via
  /// [forGoal], a manual pick passes through untouched.
  JarVessel resolveForGoal(int goalMinor, String currency) =>
      this == auto ? forGoal(goalMinor, currency) : this;
}

/// What pours into a [VesselKind.beer] vessel. Ignored by jar vessels — the
/// field persists across vessel switches so a performer flipping jar → glass
/// gets their beer back.
enum StageDrink {
  lager('lager', 'Lager'),
  stout('stout', 'Stout');

  const StageDrink(this.wire, this.label);
  final String wire;
  final String label;

  static StageDrink fromWire(String? wire,
          {StageDrink fallback = StageDrink.lager}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);
}

/// How the money on the 3D stage looks.
enum StageMoney {
  /// The artist's currency: euros, dollars, or coins without a currency.
  auto('auto'),
  gold('gold');

  const StageMoney(this.wire);
  final String wire;

  static StageMoney fromWire(String? wire,
          {StageMoney fallback = StageMoney.auto}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);
}

/// Backdrop sets for the 3D renderer.
enum JarScene {
  abstractGlow('abstract', 'Abstract glow'),
  pub('pub', 'Irish pub'),
  concert('concert', 'Concert stage'),
  street('street', 'Night street'),
  metro('metro', 'Metro underpass'),
  cafe('cafe', 'Cozy café'),
  fair('fair', 'Medieval fair by day', standIn: pub),
  fairEvening('fair-evening', 'Medieval fair in the evening', standIn: pub),
  tavern('tavern', 'Tavern by torchlight', standIn: pub);

  const JarScene(this.wire, this.label, {this.standIn});
  final String wire;
  final String label;

  /// The scene an older app shows in place of this one, null when every app
  /// knows it.
  final JarScene? standIn;

  /// The name for the settings document that older apps read.
  String get standInWire => (standIn ?? this).wire;

  static JarScene fromWire(String? wire,
          {JarScene fallback = JarScene.abstractGlow}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);
}

/// Stage color themes (match the live.tips public-page presets).
enum JarTheme {
  goldenHour('golden-hour', 'Golden Hour'),
  nordSky('nord-sky', 'Nord Sky'),
  forestSignal('forest-signal', 'Forest Signal'),
  rosePulse('rose-pulse', 'Rose Pulse'),
  cobaltStage('cobalt-stage', 'Cobalt Stage'),
  graphiteLime('graphite-lime', 'Graphite Lime');

  const JarTheme(this.wire, this.label);
  final String wire;
  final String label;

  static JarTheme fromWire(String? wire,
          {JarTheme fallback = JarTheme.goldenHour}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);
}

/// Bounds (logical px) for the drag-resizable wide-stage QR rail. The default
/// is the historical fixed width; on a tablet+ stage the performer drags the
/// rail's inner edge to widen/narrow it and the choice persists here. Kept in
/// the domain layer so the persisted value is always clamped to a sane range,
/// independent of the widget that renders the handle. See [StageSettings.railWidth].
const double kStageRailDefaultWidth = 280;
const double kStageRailMinWidth = 240;
// The code fills the rail's width, so this is really "how big can the QR get":
// generous enough that a big external display can carry a code scannable from
// the back of the room. Smaller stages stay protected by the working-area cap
// (`maxWidth - 380`) applied where the rail is laid out.
const double kStageRailMaxWidth = 760;

/// Render-quality tier for the 3D renderer: [high] keeps the bloom post-pass,
/// [low] drops it for a lighter frame. The renderer never auto-degrades — the
/// performer's pick stands, even if a device runs it a little slow. Old stages
/// that stored the retired `auto` tier decode to [high] (see [fromWire]).
enum StageQuality {
  high('high', 'High'),
  low('low', 'Low');

  const StageQuality(this.wire, this.label);
  final String wire;
  final String label;

  static StageQuality fromWire(String? wire,
          {StageQuality fallback = StageQuality.high}) =>
      values.firstWhere((v) => v.wire == wire, orElse: () => fallback);
}

/// Immutable bag of stage preferences.
class StageSettings {
  const StageSettings({
    this.style = StageStyle.jar3d,
    this.vessel = JarVessel.mug,
    this.scene = JarScene.abstractGlow,
    this.theme = JarTheme.goldenHour,
    this.drink = StageDrink.lager,
    this.capacityOverrideMinor,
    this.capacityCurrency,
    this.money = StageMoney.auto,
    this.showNotes = false,
    this.soundEnabled = false,
    this.tipSoundEnabled = true,
    this.quality = StageQuality.high,
    this.railWidth = kStageRailDefaultWidth,
  });

  final StageStyle style;

  /// 3D only — which container stands on stage.
  final JarVessel vessel;

  /// 3D only — the backdrop set around the vessel.
  final JarScene scene;

  final JarTheme theme;

  /// 3D only — what fills a [VesselKind.beer] vessel.
  final StageDrink drink;

  /// The venue's own price for filling [vessel] (minor units) — e.g. this
  /// bar's 8€ pint against the enum's 10€ default. Null means "use
  /// [JarVessel.capacityIn]". Tied to the current vessel: the picker
  /// clears it on a vessel switch ([copyWith] `clearCapacityOverride`).
  /// Meaningless under [JarVessel.auto], where capacity follows the goal, and
  /// in a currency it was not chosen for ([_chosenFor]).
  final int? capacityOverrideMinor;

  /// The currency [capacityOverrideMinor] was chosen in, in lower case. One
  /// device has profiles in several. Null for an amount that an older app saved.
  /// Those do not know it, so it is stored in `StageLook` and is missing in
  /// [toJson].
  final String? capacityCurrency;

  /// 3D only — the look of the money. Older apps do not know it, so it is
  /// stored in `StageLook` and is missing in [toJson].
  final StageMoney money;

  /// Mix folded banknotes into the pile (both jar renderers).
  final bool showNotes;

  /// Synthesized coin clinks / milestone chimes (on by default).
  final bool soundEnabled;

  /// The "ta-da!" fanfare when a new tip arrives — loud enough that the
  /// artist hears money land mid-song and can thank the fan from the
  /// stage. Independent of [soundEnabled]; on by default.
  final bool tipSoundEnabled;

  final StageQuality quality;

  /// Wide (tablet+) stage only — the width (logical px) of the floating QR +
  /// recent-messages rail, drag-resizable on stage. Always kept within
  /// [kStageRailMinWidth]..[kStageRailMaxWidth]; the vessel, HUD, tip banner
  /// and camera all reframe to the strip this leaves free.
  ///
  /// The width belongs to the device (`LocalStore.readRailWidth`). The one in
  /// the settings document is where a device starts, and older apps use it.
  final double railWidth;

  StageSettings copyWith({
    StageStyle? style,
    JarVessel? vessel,
    JarScene? scene,
    JarTheme? theme,
    StageDrink? drink,
    int? capacityOverrideMinor,
    String? capacityCurrency,
    bool clearCapacityOverride = false,
    StageMoney? money,
    bool? showNotes,
    bool? soundEnabled,
    bool? tipSoundEnabled,
    StageQuality? quality,
    double? railWidth,
  }) =>
      StageSettings(
        style: style ?? this.style,
        vessel: vessel ?? this.vessel,
        scene: scene ?? this.scene,
        theme: theme ?? this.theme,
        drink: drink ?? this.drink,
        capacityOverrideMinor: clearCapacityOverride
            ? null
            : (capacityOverrideMinor ?? this.capacityOverrideMinor),
        // The amount and its currency move together.
        capacityCurrency: clearCapacityOverride
            ? null
            : capacityOverrideMinor != null
                ? capacityCurrency?.toLowerCase()
                : this.capacityCurrency,
        money: money ?? this.money,
        showNotes: showNotes ?? this.showNotes,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        tipSoundEnabled: tipSoundEnabled ?? this.tipSoundEnabled,
        quality: quality ?? this.quality,
        railWidth: (railWidth ?? this.railWidth)
            .clamp(kStageRailMinWidth, kStageRailMaxWidth),
      );

  /// Whether the "Banknotes in the jar" switch changes anything on the 3D
  /// stage. Only euros and dollars have notes. [goalMinor] resolves an auto
  /// vessel.
  bool notesApply({required String currency, required int goalMinor}) =>
      money == StageMoney.auto &&
      const {'eur', 'usd'}.contains(currency.toLowerCase()) &&
      vessel.resolveForGoal(goalMinor, currency).holdsNotes;

  /// These settings with what every device of a set shows alike taken from
  /// [other]. Style, quality and sounds stay, because a weak tablet or a silent
  /// phone must not change in the middle of a song. So does the width of the QR
  /// panel, which belongs to the device.
  StageSettings withLookOf(StageSettings other) => copyWith(
        scene: other.scene,
        // The capacity belongs to the vessel.
        vessel: other.vessel,
        capacityOverrideMinor: other.capacityOverrideMinor,
        capacityCurrency: other.capacityCurrency,
        clearCapacityOverride: other.capacityOverrideMinor == null,
        drink: other.drink,
        theme: other.theme,
        money: other.money,
        showNotes: other.showNotes,
      );

  /// Whether [other] has the same vessel with the same amount.
  bool hasVesselOf(StageSettings other) =>
      vessel == other.vessel &&
      capacityOverrideMinor == other.capacityOverrideMinor &&
      capacityCurrency == other.capacityCurrency;

  /// These settings with only what changed between [from] and [to] taken over.
  /// The rest stays, so a device with old settings on its screen does not undo
  /// a choice made on another one.
  StageSettings withChanges(StageSettings from, StageSettings to) {
    // The capacity belongs to the vessel: they move together or not at all.
    final vesselMoved = !from.hasVesselOf(to);
    T? moved<T>(T a, T b) => a == b ? null : b;
    return copyWith(
      style: moved(from.style, to.style),
      vessel: vesselMoved ? to.vessel : null,
      capacityOverrideMinor: vesselMoved ? to.capacityOverrideMinor : null,
      capacityCurrency: vesselMoved ? to.capacityCurrency : null,
      clearCapacityOverride: vesselMoved && to.capacityOverrideMinor == null,
      scene: moved(from.scene, to.scene),
      theme: moved(from.theme, to.theme),
      drink: moved(from.drink, to.drink),
      money: moved(from.money, to.money),
      showNotes: moved(from.showNotes, to.showNotes),
      soundEnabled: moved(from.soundEnabled, to.soundEnabled),
      tipSoundEnabled: moved(from.tipSoundEnabled, to.tipSoundEnabled),
      quality: moved(from.quality, to.quality),
      railWidth: moved(from.railWidth, to.railWidth),
    );
  }

  /// The part of the settings document that older apps read and replace. It
  /// holds only names they know; the real ones are in `StageLook`.
  Map<String, dynamic> toJson() => {
        'style': style.wire,
        'vessel': vessel.standInWire,
        'scene': scene.standInWire,
        'theme': theme.wire,
        'drink': drink.wire,
        if (capacityOverrideMinor != null)
          'capacityOverrideMinor': capacityOverrideMinor,
        'showNotes': showNotes,
        'soundEnabled': soundEnabled,
        'tipSoundEnabled': tipSoundEnabled,
        'quality': quality.wire,
        'railWidth': railWidth,
      };

  factory StageSettings.fromJson(Map<String, dynamic> json) => StageSettings(
        style: StageStyle.fromWire(json['style'] as String?),
        vessel: JarVessel.fromWire(json['vessel'] as String?),
        scene: JarScene.fromWire(json['scene'] as String?),
        theme: JarTheme.fromWire(json['theme'] as String?),
        drink: StageDrink.fromWire(json['drink'] as String?),
        capacityOverrideMinor:
            (json['capacityOverrideMinor'] as num?)?.toInt(),
        showNotes: json['showNotes'] as bool? ?? false,
        soundEnabled: json['soundEnabled'] as bool? ?? false,
        tipSoundEnabled: json['tipSoundEnabled'] as bool? ?? true,
        quality: StageQuality.fromWire(json['quality'] as String?),
        railWidth: ((json['railWidth'] as num?)?.toDouble() ??
                kStageRailDefaultWidth)
            .clamp(kStageRailMinWidth, kStageRailMaxWidth),
      );

  /// The money (minor units) that fills the current vessel — what gets seeded
  /// into the live session as its fill denominator and banking threshold.
  /// Under [JarVessel.auto] the capacity IS the goal (one vessel = the whole
  /// night); a manual vessel uses the venue override when set, else its rated
  /// [JarVessel.capacityIn] the [currency] of the set. A running set keeps the
  /// size it has: ask only at its start and when the vessel, its amount or the
  /// goal changes.
  int resolvedCapacityMinor({
    required int goalMinor,
    required String currency,
  }) =>
      vessel == JarVessel.auto
          ? goalMinor
          : (_chosenFor(currency) ?? vessel.capacityIn(currency));

  /// [capacityOverrideMinor] when it is an amount in [currency]: €110 must not
  /// become 110 forint. It counts in every currency with the same [smallTip],
  /// too, so that €110 are $110.
  ///
  /// Nobody knows the currency of an amount that an older app saved. It counts,
  /// unless one [smallTip] fills the vessel. Where that is the same number as in
  /// euros it says nothing: a beer can cost €5.
  int? _chosenFor(String currency) {
    final amount = capacityOverrideMinor;
    if (amount == null) return null;
    final tip = smallTip(currency);
    final counts = switch (capacityCurrency) {
      null => amount > tip || tip == smallTip('eur'),
      final own => own == currency.toLowerCase() || smallTip(own) == tip,
    };
    return counts ? amount : null;
  }

  /// Whether [capacityMinor] is what an older app gave this vessel: the same
  /// number in every currency. Never where that number is still the right one,
  /// as in euros: there it says nothing about the app.
  bool isOlderSize(int capacityMinor, String currency) =>
      vessel != JarVessel.auto &&
      _chosenFor(currency) == null &&
      capacityMinor ==
          (capacityOverrideMinor ??
              vessel.capacityEuros * minorUnitsPerMajor(currency)) &&
      capacityMinor != vessel.capacityIn(currency);

  @override
  bool operator ==(Object other) =>
      other is StageSettings &&
      other.style == style &&
      other.vessel == vessel &&
      other.scene == scene &&
      other.theme == theme &&
      other.drink == drink &&
      other.capacityOverrideMinor == capacityOverrideMinor &&
      other.capacityCurrency == capacityCurrency &&
      other.money == money &&
      other.showNotes == showNotes &&
      other.soundEnabled == soundEnabled &&
      other.tipSoundEnabled == tipSoundEnabled &&
      other.quality == quality &&
      other.railWidth == railWidth;

  @override
  int get hashCode => Object.hash(style, vessel, scene, theme, drink,
      capacityOverrideMinor, capacityCurrency, money, showNotes, soundEnabled, tipSoundEnabled,
      quality, railWidth);
}
