import 'package:flutter/foundation.dart';

/// Non-web stub: adding to the Home Screen is a browser-only affordance, so the
/// native builds (which already run full-window) never suggest it.
bool get shouldSuggestInstall => false;

/// Whether live.tips runs in a window of its own, without the browser around it.
bool get runsInstalled => true;

/// Whether this is a phone or a tablet.
bool get runsOnPhone =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

/// Unused off the web; defaults to the Android wording.
bool get installGuideIsApple => false;
