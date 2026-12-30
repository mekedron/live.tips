import 'dart:async';

/// Native builds sign in natively (see AuthService); nothing should ever
/// reach for the bridge there.
Future<void> launchAuthBridge(Uri uri) =>
    throw UnsupportedError('The sign-in bridge is web-only.');

/// No page, nothing to bring back.
Future<void> pageBroughtBack() => Completer<void>().future;
void reloadPage() {}

/// One app, one sign-in.
bool noteSignInTab(String nonce) => false;
String? notedSignIn() => null;
