import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/browser_engine_vendor.dart';
import 'package:live_tips/data/firebase/firestore_settings.dart';

void main() {
  test('Safari and every browser on its engine are recognised', () {
    // Safari on an iPhone, an iPad and a Mac, and Chrome or Firefox on an
    // iPhone: all report this vendor, whatever their user agent says.
    expect(isSafariVendor('Apple Computer, Inc.'), isTrue);
    expect(isSafariVendor('Google Inc.'), isFalse, reason: 'Chrome, Edge');
    expect(isSafariVendor(''), isFalse, reason: 'Firefox');
  });

  test('outside Safari a device of the artist keeps the library settings', () {
    expect(firestoreSettings(safariEngine: false, noStoredCopy: false), isNull);
  });

  test('Safari gets long polling and keeps its storage', () {
    final s = firestoreSettings(safariEngine: true, noStoredCopy: false)!;
    expect(s.webExperimentalForceLongPolling, isTrue);
    expect(s.persistenceEnabled, isNull);
  });

  test('a shared device stores no copy, and only that', () {
    final s = firestoreSettings(safariEngine: false, noStoredCopy: true)!;
    expect(s.persistenceEnabled, isFalse);
    expect(s.webExperimentalForceLongPolling, isNull);
  });

  test('a shared device in Safari gets both', () {
    final s = firestoreSettings(safariEngine: true, noStoredCopy: true)!;
    expect(s.persistenceEnabled, isFalse);
    expect(s.webExperimentalForceLongPolling, isTrue);
  });
}
