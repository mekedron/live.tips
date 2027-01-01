import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app has no page named like the "Add device" link. Flutter would give the
/// link back to iOS, and iOS would open Safari over the app.
void main() {
  test('on iOS Flutter leaves links to app_links', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist,
        matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')));
  });

  test('the link that starts the app reaches app_links', () {
    final scene = File('ios/Runner/SceneDelegate.swift').readAsStringSync();
    expect(scene, contains('willConnectToBroken'));
    expect(scene, contains('AppLinks.shared.handleLink'));
  });
}
