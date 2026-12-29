import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:live_tips/state/providers.dart';

void main() {
  group('StageSettings', () {
    test(
        'defaults: 3D beer mug, abstract set, golden hour, coin sound off, '
        'fanfare on', () {
      const s = StageSettings();
      expect(s.style, StageStyle.jar3d);
      expect(s.vessel, JarVessel.mug,
          reason: 'rated ~100 — matches the default goal of 100 major units');
      expect(s.scene, JarScene.abstractGlow);
      expect(s.theme, JarTheme.goldenHour);
      expect(s.showNotes, isFalse, reason: 'paper money is opt-in');
      expect(s.soundEnabled, isFalse,
          reason: 'coin clinks are opt-in; the fanfare alone is enough');
      expect(
        s.tipSoundEnabled,
        isTrue,
        reason: 'tip moments should be audible out of the box',
      );
      expect(s.quality, StageQuality.high);
      expect(s.railWidth, kStageRailDefaultWidth);
      expect(s.drink, StageDrink.lager);
      expect(s.capacityOverrideMinor, isNull,
          reason: 'no venue override until the performer sets one');
    });

    test('json round-trip preserves every field', () {
      const s = StageSettings(
        style: StageStyle.jar2d,
        vessel: JarVessel.bucket,
        scene: JarScene.metro,
        theme: JarTheme.rosePulse,
        drink: StageDrink.stout,
        capacityOverrideMinor: 800,
        showNotes: false,
        soundEnabled: true,
        tipSoundEnabled: true,
        quality: StageQuality.low,
        railWidth: 372,
      );
      expect(StageSettings.fromJson(s.toJson()), s);
    });

    test('railWidth clamps to the valid rail range on copyWith and decode', () {
      // Below the floor and above the ceiling both snap back into range.
      expect(
        const StageSettings().copyWith(railWidth: 10).railWidth,
        kStageRailMinWidth,
      );
      expect(
        const StageSettings().copyWith(railWidth: 5000).railWidth,
        kStageRailMaxWidth,
      );
      expect(
        StageSettings.fromJson({'railWidth': 99999}).railWidth,
        kStageRailMaxWidth,
      );
      // A sane persisted value survives untouched.
      expect(StageSettings.fromJson({'railWidth': 320}).railWidth, 320);
    });

    test('legacy stage blob without railWidth gets the default width', () {
      final s = StageSettings.fromJson({'style': 'jar2d'});
      expect(s.railWidth, kStageRailDefaultWidth);
    });

    test('the sound toggles are independent', () {
      const s = StageSettings(soundEnabled: true, tipSoundEnabled: false);
      final flipped = s.copyWith(tipSoundEnabled: true);
      expect(flipped.soundEnabled, isTrue, reason: 'unrelated toggle stays put');
      expect(flipped.tipSoundEnabled, isTrue);
    });

    test('wire values match the bridge protocol', () {
      expect(StageStyle.jar3d.wire, 'jar3d');
      expect(JarScene.abstractGlow.wire, 'abstract');
      expect(JarTheme.goldenHour.wire, 'golden-hour');
      expect(JarVessel.stage.wire, 'stage');
      expect(StageQuality.high.wire, 'high');
    });

    test('the retired auto quality tier decodes to high', () {
      // Old stages persisted `quality: auto`; that tier is gone (the renderer
      // no longer auto-degrades) so it decodes to the new default, High.
      expect(StageQuality.fromWire('auto'), StageQuality.high);
      expect(StageSettings.fromJson({'quality': 'auto'}).quality,
          StageQuality.high);
    });

    test('the 2D jar stays in the library but is hidden from the picker', () {
      // Still decodes from the wire (already-saved stages keep working)...
      expect(StageStyle.values, contains(StageStyle.jar2d));
      expect(StageStyle.fromWire('jar2d'), StageStyle.jar2d);
      // ...but performers can't pick it; 2D is never something we land on.
      expect(StageStyle.selectable, isNot(contains(StageStyle.jar2d)));
      expect(StageStyle.selectable, contains(StageStyle.jar3d));
    });

    test('the stage jar stays in the library but is hidden from the picker', () {
      // Still decodes from the wire (already-saved stages keep working)...
      expect(JarVessel.values, contains(JarVessel.stage));
      expect(JarVessel.fromWire('stage'), JarVessel.stage);
      // ...but performers can't pick it; the plain 2 L jar stands in.
      expect(JarVessel.selectable, isNot(contains(JarVessel.stage)));
      expect(JarVessel.selectable, contains(JarVessel.jar2));
    });

    test('the auto vessel is pickable, persists, and never renders itself', () {
      // In the picker (first, ahead of the size ladder) and on the wire...
      expect(JarVessel.selectable.first, JarVessel.auto);
      expect(JarVessel.fromWire('auto'), JarVessel.auto);
      expect(StageSettings.fromJson({'vessel': 'auto'}).vessel, JarVessel.auto);
      // ...but resolution always lands on a real jar, even for a zero goal
      // (auto's own capacity of 0 must never match).
      expect(JarVessel.forGoal(0, 'eur'), JarVessel.caviar);
      expect(JarVessel.auto.resolveForGoal(0, 'eur'), JarVessel.caviar);
    });

    test('forGoal rounds UP to the smallest vessel that covers the goal',
        () {
      expect(JarVessel.forGoal(2000, 'eur'), JarVessel.caviar);
      expect(JarVessel.forGoal(4500, 'eur'), JarVessel.tin);
      // Between two sizes the jar must still hold the goal — 75 gets the
      // 100-rated mug, not the 50-rated tin it would overflow.
      expect(JarVessel.forGoal(7500, 'eur'), JarVessel.mug);
      expect(JarVessel.forGoal(10000, 'eur'), JarVessel.mug);
      expect(JarVessel.forGoal(10100, 'eur'), JarVessel.jar05);
      // The hidden stylized stage jar never wins — plain 2 L sorts first.
      expect(JarVessel.forGoal(50000, 'eur'), JarVessel.jar2);
      // Stadium-sized dreams cap at the biggest vessel.
      expect(JarVessel.forGoal(100000000, 'eur'), JarVessel.bowl);
    });

    test('resolveForGoal leaves manual picks alone', () {
      expect(JarVessel.caviar.resolveForGoal(500000, 'eur'), JarVessel.caviar);
      expect(JarVessel.auto.resolveForGoal(200000, 'eur'), JarVessel.bucket);
    });

    test('unknown wire values decode to defaults (forward compatibility)', () {
      final s = StageSettings.fromJson({
        'style': 'hologram',
        'vessel': 'swimming-pool',
        'scene': 'mars',
        'theme': 'vantablack',
        'drink': 'mead',
        'quality': 'ultra',
      });
      expect(s, const StageSettings());
    });

    test('the pint is a pickable beer vessel with a one-beer capacity', () {
      expect(JarVessel.pint.wire, 'pint');
      expect(JarVessel.pint.kind, VesselKind.beer);
      expect(JarVessel.pint.capacityEuros, 10);
      expect(JarVessel.selectable, contains(JarVessel.pint));
      expect(StageSettings.fromJson({'vessel': 'pint'}).vessel, JarVessel.pint);
    });

    test('Auto never resolves to a drink vessel', () {
      // A 5€ goal is under the pint's 10€ rating; Auto must still pick the
      // smallest JAR, never a glass of beer.
      expect(JarVessel.forGoal(500, 'eur'), JarVessel.caviar);
      for (var goal = 0; goal <= 7000; goal += 250) {
        expect(JarVessel.forGoal(goal * 100, 'eur').kind, VesselKind.jar);
      }
    });

    test('StageDrink round-trips and unknown wire falls back to lager', () {
      expect(StageDrink.lager.wire, 'lager');
      expect(StageDrink.stout.wire, 'stout');
      expect(StageDrink.fromWire('stout'), StageDrink.stout);
      expect(StageDrink.fromWire('whiskey'), StageDrink.lager);
      expect(StageDrink.fromWire(null), StageDrink.lager);
    });

    test('capacity override: absent key is null, copyWith can clear it', () {
      expect(StageSettings.fromJson({}).capacityOverrideMinor, isNull);
      const s = StageSettings(capacityOverrideMinor: 800);
      expect(s.copyWith(scene: JarScene.pub).capacityOverrideMinor, 800,
          reason: 'unrelated edits keep the override');
      expect(s.copyWith(clearCapacityOverride: true).capacityOverrideMinor,
          isNull);
      expect(s.toJson().containsKey('capacityOverrideMinor'), isTrue);
      expect(const StageSettings().toJson().containsKey('capacityOverrideMinor'),
          isFalse);
    });

    test('resolvedCapacityMinor: auto follows the goal, override beats rating',
        () {
      const auto = StageSettings(vessel: JarVessel.auto);
      expect(auto.resolvedCapacityMinor(goalMinor: 12345, currency: 'eur'),
          12345);
      const pint = StageSettings(vessel: JarVessel.pint);
      expect(pint.resolvedCapacityMinor(goalMinor: 12345, currency: 'eur'),
          1000, reason: 'the pint\'s 10-major rating in minor units');
      const priced = StageSettings(
          vessel: JarVessel.pint, capacityOverrideMinor: 750);
      expect(priced.resolvedCapacityMinor(goalMinor: 12345, currency: 'eur'),
          750, reason: 'a 7.50€ pint survives in minor units');
    });
  });

  group('AppSettings + stage', () {
    test('round-trips the nested stage settings', () {
      const s = AppSettings(
        pollIntervalSec: 7,
        stage: StageSettings(style: StageStyle.classic),
      );
      final revived = AppSettings.fromJson(s.toJson());
      expect(revived.pollIntervalSec, 7);
      expect(revived.stage.style, StageStyle.classic);
    });

    test('legacy settings_v1 blob without a stage key gets defaults', () {
      final legacy = {
        'pollIntervalSec': 6,
        'lastGoalMinor': 20000, // band-scoped now; AppSettings ignores it
        'preferDeviceAuth': false,
      };
      final s = AppSettings.fromJson(legacy);
      expect(s.pollIntervalSec, 6);
      expect(s.stage, const StageSettings());
      // The goal moved to BandSettings — the same legacy blob still decodes
      // it in its new home (the boot migration lifts it into the first band).
      expect(BandSettings.fromJson(legacy).lastGoalMinor, 20000);
    });

    test('default goal matches the default vessel', () {
      // 100 major units — what the out-of-the-box beer mug is rated for, so
      // a fresh stage never opens with a jar/goal mismatch.
      final goal = const AppState(settings: AppSettings()).goalMinor;
      expect(goal, 10000);
      expect(
        JarVessel.forGoal(goal, 'eur'),
        const StageSettings().vessel,
      );
    });
  });

  group('AppThemeMode', () {
    test('defaults to system', () {
      const s = AppSettings();
      expect(s.themeMode, AppThemeMode.system);
    });

    test('wire values', () {
      expect(AppThemeMode.system.wire, 'system');
      expect(AppThemeMode.light.wire, 'light');
      expect(AppThemeMode.dark.wire, 'dark');
    });

    test('round-trips through AppSettings json', () {
      const s = AppSettings(themeMode: AppThemeMode.dark);
      expect(AppSettings.fromJson(s.toJson()).themeMode, AppThemeMode.dark);
    });

    test('unknown or missing wire value falls back to system', () {
      expect(AppThemeMode.fromWire('solarized'), AppThemeMode.system);
      expect(AppThemeMode.fromWire(null), AppThemeMode.system);
    });

    test('legacy settings_v1 blob without a themeMode key gets system', () {
      final legacy = {'pollIntervalSec': 6};
      expect(AppSettings.fromJson(legacy).themeMode, AppThemeMode.system);
    });
  });
}
