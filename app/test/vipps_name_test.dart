import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// MobilePay is called Vipps since 12 January 2027. The old name stands only
/// where an artist chooses the method or pastes the link, so that they
/// recognise it, and there in every language.
void main() {
  const saysTheOldName = {
    'onboarding.method.intro_mobilepay',
    'onboarding.method_select.mobilepay_subtitle',
    'settings.main.mobilepay_before',
    'settings.relay_method.intro_mobilepay',
  };
  // The new first start exists in English only.
  const onlyInEnglish = {
    'start.field.mobilepay_help',
    'start.way.mobilepay_body',
  };

  final files = Directory('assets/i18n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'));

  for (final file in files) {
    final language = file.uri.pathSegments.last.split('.').first;
    test('$language: the old name stands only where it helps', () {
      final texts =
          (jsonDecode(file.readAsStringSync()) as Map).cast<String, String>();
      expect(
        {
          for (final MapEntry(:key, :value) in texts.entries)
            if (value.contains('MobilePay')) key,
        },
        {...saysTheOldName, if (language == 'en') ...onlyInEnglish},
      );
      expect(texts['enum.tip_method.mobilepay'], 'Vipps');
      expect(texts['onboarding.method_select.mobilepay_subtitle'],
          contains(texts['settings.main.mobilepay_before']));
    });

    test('$language: only a Box from Finland, and the whole link', () {
      final texts =
          (jsonDecode(file.readAsStringSync()) as Map).cast<String, String>();
      // Finland, Finnland, Suomi, Φινλανδία, … in whatever case it stands.
      final finland = RegExp('f[ií]n+l|finnorsz|finsk|suom|φινλανδ|финлянд|фінлянд',
          caseSensitive: false);
      expect(texts['start.field.mobilepay_error_country'], matches(finland));
      for (final key in [
        'onboarding.method.mobilepay_help',
        'settings.relay_method.help_mobilepay',
      ]) {
        expect(texts[key], matches(finland), reason: key);
        // A bare code does not show its country, so the help never offers one.
        expect(
            texts[key],
            isNot(matches(RegExp('cod|kod|kód|kóð|κωδ|код',
                caseSensitive: false))),
            reason: key);
      }
    });
  }

  test('Finnish calls the Box "Lipas", as the app of Vipps does', () {
    final texts = (jsonDecode(File('assets/i18n/fi.json').readAsStringSync())
            as Map)
        .cast<String, String>();
    expect(texts.values.where((t) => t.contains('Box')), isEmpty);
    expect(texts['settings.main.box'], 'Lipas {id}');
  });
}
