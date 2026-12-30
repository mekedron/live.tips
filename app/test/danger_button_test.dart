import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';

/// How far [a] stands out from [b], from 1 to 21. Text needs 4.5.
double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

void main() {
  for (final (name, theme) in [
    ('light', buildLightTheme()),
    ('dark', buildDarkTheme()),
  ]) {
    testWidgets('the word on a red button is easy to read: $name',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              style: dangerButtonStyle(context),
              onPressed: () {},
              child: const Text('Delete'),
            ),
          ),
        ),
      ));
      final word = tester
          .widget<RichText>(find.descendant(
              of: find.text('Delete'), matching: find.byType(RichText)))
          .text
          .style!
          .color!;
      final button = tester
          .widget<Material>(find.descendant(
              of: find.byType(FilledButton), matching: find.byType(Material)))
          .color!;
      expect(button, theme.colorScheme.error);
      expect(contrast(word, button), greaterThanOrEqualTo(4.5));
    });

    test('red words are easy to read: $name', () {
      final c = theme.extension<LtColors>()!;
      for (final background in [c.bg, c.card]) {
        expect(contrast(c.danger, background), greaterThanOrEqualTo(4.5));
      }
      expect(
          contrast(theme.colorScheme.onError, theme.colorScheme.error),
          greaterThanOrEqualTo(4.5));
    });
  }

  test('every red button takes its colours from the theme', () {
    final own = RegExp(
        r'backgroundColor:\s*[\w.()]*\b(colorScheme\.error|danger)\b(?!\.)');
    final found = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.endsWith('core/theme.dart') &&
            own.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(found, isEmpty);
  });
}
