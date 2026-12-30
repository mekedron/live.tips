import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stage_look.dart';
import 'package:live_tips/domain/stage_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The names the app in `main` knew before the first new scene and vessel.
const _oldScenes = {'abstract', 'pub', 'concert', 'street', 'metro', 'cafe'};
const _oldVessels = {
  'auto', 'caviar', 'tin', 'mug', 'jar05', 'jar1', 'jar2', 'stage', 'jar3', //
  'jar5', 'bucket', 'bowl', 'pint',
};

const _fairAndHat = StageSettings(
  scene: JarScene.fair,
  vessel: JarVessel.hat,
  money: StageMoney.gold,
);
const _pubAndMug =
    StageSettings(scene: JarScene.pub, vessel: JarVessel.mug);

void main() {
  group('stand-ins', () {
    test('a new vessel and its stand-in hold the same', () {
      for (final v in JarVessel.values.where((v) => v.standIn != null)) {
        expect(v.standIn!.capacityEuros, v.capacityEuros, reason: v.wire);
        expect(v.standIn!.kind, v.kind, reason: v.wire);
      }
      expect(
        {
          for (final v in JarVessel.values)
            if (v.standIn != null) v.wire: (v.standIn!.wire, v.capacityEuros),
        },
        {
          'hat': ('mug', 100),
          'guitar-case': ('jar05', 125),
          'cauldron': ('jar1', 250),
          'chest': ('jar2', 500),
        },
      );
      for (final currency in ['jpy', 'eur', 'huf']) {
        int capacity(StageSettings s) => s.resolvedCapacityMinor(
            goalMinor: 7000, currency: currency);
        expect(capacity(_fairAndHat), capacity(_pubAndMug));
      }
    });

    test('every new name has a stand-in that older apps know', () {
      for (final s in JarScene.values) {
        expect(_oldScenes, contains(s.standInWire));
        expect(s.standIn == null, _oldScenes.contains(s.wire));
      }
      for (final v in JarVessel.values) {
        expect(_oldVessels, contains(v.standInWire));
        expect(v.standIn == null, _oldVessels.contains(v.wire));
      }
    });

    test('the document of older apps never holds a new name', () {
      final json = _fairAndHat.toJson();
      expect(json['scene'], 'pub');
      expect(json['vessel'], 'mug');
      expect(json.containsKey('money'), isFalse);
    });

    test('Auto never picks a vessel with a stand-in', () {
      for (var goal = 0; goal <= 7000; goal++) {
        expect(JarVessel.forGoal(goal * 100, 'eur').standIn, isNull,
            reason: 'goal $goal');
      }
    });

    test('the built stage has a file for every name that needs one', () {
      Set<String> files(String kind) => {
            for (final f in Directory('assets/stage').listSync())
              if (RegExp('/$kind-(.+)\\.js\$').firstMatch(f.path)
                  case final match?)
                match[1]!,
          };
      expect(files('vessel'), {'guitar-case', 'cauldron', 'chest'});
      expect(
          files('scene'),
          containsAll([
            for (final s in JarScene.values)
              if (s != JarScene.abstractGlow) s.wire,
          ]));
      expect([for (final v in JarVessel.values) v.wire],
          containsAll(files('vessel')));
    });
  });

  group('reading', () {
    const look = StageLook({
      'scene': 'fair',
      'sceneStandIn': 'pub',
      'vessel': 'hat',
      'vesselStandIn': 'mug',
      'money': 'gold',
    });

    test('no second document: the settings as they are', () {
      expect(const StageLook().applyTo(_pubAndMug), _pubAndMug);
    });

    test('the settings still show the stand-ins: the new names count', () {
      expect(look.applyTo(_pubAndMug), _fairAndHat);
    });

    test('an older app chose another scene: its scene counts, the hat stays',
        () {
      final s = look.applyTo(_pubAndMug.copyWith(scene: JarScene.street));
      expect(s.scene, JarScene.street);
      expect(s.vessel, JarVessel.hat);
    });

    test('an older app chose another vessel: its vessel counts, the fair stays',
        () {
      final s = look.applyTo(_pubAndMug.copyWith(vessel: JarVessel.jar1));
      expect(s.vessel, JarVessel.jar1);
      expect(s.scene, JarScene.fair);
    });

    test('a name this app does not know: its stand-in shows', () {
      final s = const StageLook({
        'scene': 'castle',
        'sceneStandIn': 'pub',
        'vessel': 'bathtub',
        'vesselStandIn': 'mug',
        'money': 'doubloons',
      }).applyTo(_pubAndMug);
      expect(s, _pubAndMug);
    });

    test('fields of the wrong type are ignored', () {
      expect(
        const StageLook({'scene': 7, 'sceneStandIn': 'pub', 'money': []})
            .applyTo(_pubAndMug),
        _pubAndMug,
      );
    });
  });

  group('writing', () {
    const empty = StageLook();

    test('a new look is stored with its stand-ins', () {
      expect(empty.pick(from: _pubAndMug, to: _fairAndHat).json, {
        'scene': 'fair',
        'sceneStandIn': 'pub',
        'vessel': 'hat',
        'vesselStandIn': 'mug',
        'money': 'gold',
      });
    });

    test('a save that does not change the look leaves the document alone', () {
      final look = empty.pick(from: _pubAndMug, to: _fairAndHat);
      expect(
        look.pick(
            from: _fairAndHat, to: _fairAndHat.copyWith(railWidth: 400)),
        same(look),
      );
      expect(empty.pick(from: _pubAndMug, to: _pubAndMug), same(empty));
    });

    test('unknown names and fields survive until the artist picks again', () {
      const later = StageLook({
        'scene': 'castle',
        'sceneStandIn': 'pub',
        'vessel': 'bathtub',
        'vesselStandIn': 'mug',
        'money': 'doubloons',
        'weather': 'rain',
      });
      expect(
        later.pick(from: _pubAndMug, to: _pubAndMug.copyWith(showNotes: true)),
        same(later),
      );
      final picked = later.pick(
          from: _pubAndMug, to: _pubAndMug.copyWith(vessel: JarVessel.jar1));
      expect(picked.json, {
        'scene': 'castle',
        'sceneStandIn': 'pub',
        'money': 'doubloons',
        'weather': 'rain',
      });
    });

    test('a name that no longer matches is ignored, not removed', () {
      const look = StageLook({'scene': 'fair', 'sceneStandIn': 'pub'});
      final street = _pubAndMug.copyWith(scene: JarScene.street);
      expect(look.pick(from: street, to: street), same(look));
    });

    test('picking the stand-in itself drops the new name', () {
      const look = StageLook({'scene': 'fair', 'sceneStandIn': 'pub'});
      final next = look.pick(
          from: _pubAndMug.copyWith(scene: JarScene.fair), to: _pubAndMug);
      expect(next.json, isEmpty);
      expect(next.applyTo(_pubAndMug).scene, JarScene.pub);
    });

    test('without stored settings the look is still complete', () {
      final look = empty.pick(from: null, to: _fairAndHat);
      expect(look.applyTo(_pubAndMug), _fairAndHat);
    });
  });

  group('the currency of the amount that fills the vessel', () {
    const chosen = StageSettings(
        capacityOverrideMinor: 11000, capacityCurrency: 'eur');

    StageSettings read(StageSettings document, StageLook look) =>
        look.applyTo(StageSettings.fromJson(document.toJson()));

    test('is stored beside the settings, with the amount', () {
      expect(chosen.toJson()['capacityOverrideMinor'], 11000);
      expect(chosen.toJson().containsKey('capacityCurrency'), isFalse);
      final look =
          const StageLook().pick(from: const StageSettings(), to: chosen);
      expect(look.json,
          {'capacityOverrideMinor': 11000, 'capacityCurrency': 'eur'});
      expect(read(chosen, look), chosen);
      expect(
          look.pick(from: chosen, to: chosen.copyWith(showNotes: true)),
          same(look));
    });

    test('is not that of an amount an older app saved later', () {
      final look = const StageLook().pick(from: null, to: chosen);
      // It knows the settings only, and leaves the currency where it is.
      const theirs = StageSettings(capacityOverrideMinor: 5000000);
      final shown = read(theirs, look);
      expect(shown.capacityOverrideMinor, 5000000);
      expect(shown.capacityCurrency, isNull);
      expect(shown.resolvedCapacityMinor(goalMinor: 1, currency: 'huf'),
          5000000);
      // The next choice of this app has its own again.
      final next = shown.copyWith(
          capacityOverrideMinor: 6000000, capacityCurrency: 'huf');
      expect(read(next, look.pick(from: shown, to: next)), next);
    });

    test('goes with the amount', () {
      final look = const StageLook().pick(from: null, to: chosen);
      final hat =
          chosen.copyWith(vessel: JarVessel.tin, clearCapacityOverride: true);
      expect(hat.capacityCurrency, isNull);
      expect(look.pick(from: chosen, to: hat).json, isEmpty);
    });
  });

  group('withChanges', () {
    test('takes over only what changed', () {
      const onOtherDevice = StageSettings(
          vessel: JarVessel.jar3, capacityOverrideMinor: 90000);
      const before = StageSettings();
      final merged = onOtherDevice.withChanges(
          before, before.copyWith(railWidth: 400, scene: JarScene.fair));
      expect(merged,
          onOtherDevice.copyWith(railWidth: 400, scene: JarScene.fair));
    });

    test('a vessel brings its capacity, also when that is none', () {
      const stored = StageSettings(
          vessel: JarVessel.jar3, capacityOverrideMinor: 90000);
      const before = StageSettings(vessel: JarVessel.jar1);
      final merged =
          stored.withChanges(before, before.copyWith(vessel: JarVessel.hat));
      expect(merged.vessel, JarVessel.hat);
      expect(merged.capacityOverrideMinor, isNull);
    });

    test('covers every field', () {
      const a = AppSettings(localeCode: 'de');
      const b = AppSettings(
        pollIntervalSec: 9,
        themeMode: AppThemeMode.dark,
        stage: StageSettings(
          style: StageStyle.classic,
          vessel: JarVessel.hat,
          capacityOverrideMinor: 800,
          capacityCurrency: 'huf',
          scene: JarScene.fairEvening,
          theme: JarTheme.rosePulse,
          drink: StageDrink.stout,
          money: StageMoney.gold,
          showNotes: true,
          soundEnabled: true,
          tipSoundEnabled: false,
          quality: StageQuality.low,
          railWidth: 372,
        ),
      );
      final merged = a.withChanges(a, b);
      expect(merged.stage, b.stage);
      expect(merged.toJson(), b.toJson());
    });
  });

  group('notesApply', () {
    bool applies(StageSettings s, String currency, {int goal = 100}) =>
        s.notesApply(currency: currency, goalMinor: goal * 100);
    const jar = StageSettings(vessel: JarVessel.jar1);

    test('only euros and dollars', () {
      expect(applies(jar, 'eur'), isTrue);
      expect(applies(jar, 'USD'), isTrue);
      expect(applies(jar, 'sek'), isFalse);
      expect(applies(jar, 'cad'), isFalse);
    });

    test('never with gold coins', () {
      expect(applies(jar.copyWith(money: StageMoney.gold), 'eur'), isFalse);
    });

    test('only in a vessel that can hold a note', () {
      final without = {
        for (final v in JarVessel.values)
          if (v != JarVessel.auto &&
              !applies(StageSettings(vessel: v), 'usd'))
            v,
      };
      expect(without,
          {JarVessel.caviar, JarVessel.tin, JarVessel.mug, JarVessel.pint});
    });

    test('an auto vessel counts as the one it becomes', () {
      const auto = StageSettings(vessel: JarVessel.auto);
      expect(applies(auto, 'eur', goal: 100), isFalse, reason: 'beer mug');
      expect(applies(auto, 'eur', goal: 200), isTrue, reason: '1 litre jar');
    });
  });

  test('without an account the look sits in the local settings', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final local = LocalStore(prefs);
    await local.saveSettings(const AppSettings(stage: _fairAndHat));
    expect(LocalStore(prefs).readSettings().stage, _fairAndHat);

    // A later version stored a scene this app does not know. Saving something
    // else must keep it.
    await local.saveSettings(const AppSettings(stage: _pubAndMug));
    await prefs.setString(
      'settings_v1',
      '{"stage":{"scene":"pub"},'
          '"stageLook":{"scene":"castle","sceneStandIn":"pub"}}',
    );
    await local.saveSettings(
        local.readSettings().copyWith(themeMode: AppThemeMode.dark));
    expect(prefs.getString('settings_v1'), contains('castle'));
    expect(local.readSettings().themeMode, AppThemeMode.dark);
  });
}
