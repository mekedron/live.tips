import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/l10n/app_locale.dart';

/// Reads the files themselves: the app hides a missing translation behind the
/// English text. Many texts outside of these pages still wait for theirs.
void main() {
  Map<String, String> read(String code) =>
      (jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map)
          .cast<String, String>();

  Set<String> placeholders(String text) =>
      {for (final m in RegExp(r'\{\w+\}').allMatches(text)) m[0]!};

  Set<String> stripe(Map<String, String> texts) => {
        for (final key in texts.keys)
          if (key.startsWith(RegExp(
              r'stripe\.|settings\.stripe_key\.|onboarding\.connect\.')))
            key,
      };

  final en = read('en');

  for (final locale in kAppLocales) {
    test('${locale.code} has the texts about the Stripe key that English has', () {
      final texts = read(locale.code);
      expect(stripe(texts).difference(stripe(en)), isEmpty,
          reason: 'not in English');
      expect(stripe(en).difference(stripe(texts)), isEmpty, reason: 'missing');
      expect({
        for (final MapEntry(:key, :value) in en.entries)
          if (texts[key] case final text?)
            if (text.trim().isEmpty ||
                !setEquals(placeholders(text), placeholders(value)))
              key,
      }, isEmpty, reason: 'empty, or other placeholders');
    });
  }

  test('"Cards only" speaks of cards in every language', () {
    for (final locale in kAppLocales) {
      expect(read(locale.code)['enum.qr_mode.stripe'], isNot(contains('Stripe')),
          reason: locale.code);
    }
  });

  test('every language has the texts about the tip page and the fan view', () {
    final keys = [
      for (final key in en.keys)
        if (key.startsWith(RegExp(r'tip_page\.|fan_view\.')) ||
            const {
              // On the red button of "Delete tip page?".
              'common.delete',
              'setup.leave_body_page',
              'settings.amounts.note_cards_only',
              'settings.amounts.note_no_way',
              'settings.amounts.note_own_page',
              'settings.stage.quality_slow',
            }.contains(key))
          key,
    ];
    expect(keys, hasLength(34));
    for (final locale in kAppLocales) {
      expect({for (final key in keys) if (!read(locale.code).containsKey(key)) key},
          isEmpty,
          reason: locale.code);
    }
  });

  test('every language names "Your tip page" where the new flow leads there',
      () {
    for (final locale in kAppLocales) {
      final texts = read(locale.code);
      for (final MapEntry(:key, :value) in texts.entries) {
        if (RegExp(r'^(stripe|setup)\..*_page$').hasMatch(key)) {
          expect(value, contains(texts['home.tip_page_title']),
              reason: '${locale.code} $key');
        }
      }
    }
  });

  test('every language says that the totals in History count sets only', () {
    for (final locale in kAppLocales) {
      expect(read(locale.code)['history.stats_note'], isNotEmpty,
          reason: locale.code);
    }
  });

  test('every language says why the test notification is not seen', () {
    const key = 'settings.notifications.test_received';
    for (final locale in kAppLocales) {
      expect(read(locale.code)[key], contains('live.tips'),
          reason: locale.code);
    }
  });

  test('every text the code names is there', () {
    final named = RegExp(r"""\bs?\.?t\(\s*'([a-z_]+(?:\.[a-z0-9_]+)+)'""");
    final missing = <String>{
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in named.allMatches(file.readAsStringSync()))
            if (!en.containsKey(match[1])) '${file.path}: ${match[1]}',
    };
    expect(missing, isEmpty);
  });
}
