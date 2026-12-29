import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The tests run outside a browser, so they cannot open `fullscreen_web.dart`.
/// What Safari on the iPhone needs is checked in the source instead.
void main() {
  test('no code takes fullscreenEnabled as a bool that is always there', () {
    final direct = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('document.fullscreenEnabled'))
          file.path,
    ];
    expect(direct, isEmpty,
        reason: 'Safari on the iPhone does not have it, and a debug build '
            'stops there. Use fullscreenSupported.');
    expect(File('lib/core/fullscreen_web.dart').readAsStringSync(),
        contains('external bool? get fullscreenEnabled;'));
  });
}
