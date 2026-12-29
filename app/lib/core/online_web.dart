import 'dart:js_interop';
import 'dart:ui';

import 'package:web/web.dart' as web;

/// Calls [heard] whenever the internet is back. The answer ends it.
VoidCallback listenForOnline(VoidCallback heard) {
  final listener = ((web.Event _) => heard()).toJS;
  web.window.addEventListener('online', listener);
  return () => web.window.removeEventListener('online', listener);
}
