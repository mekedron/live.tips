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
