import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fan_frame_app.dart'
    if (dart.library.js_interop) 'fan_frame_web.dart';

/// Shows [html] and hands over what it says. Another [html] needs another key.
typedef FanFrame = Widget Function({
  required Key key,
  required String html,
  required void Function(String message) onMessage,
});

/// The frame around the fan's page, replaceable in a test. It may neither open
/// a window nor go to another page.
final fanFrameProvider = Provider<FanFrame>((ref) => fanFrame);
