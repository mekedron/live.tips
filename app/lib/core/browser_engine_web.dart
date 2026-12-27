import 'package:web/web.dart' as web;

import 'browser_engine_vendor.dart';

bool get isSafariEngine => isSafariVendor(web.window.navigator.vendor);
