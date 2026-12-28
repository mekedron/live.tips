/// Is the app running on Safari's engine? Always false outside the browser.
library;

export 'browser_engine_stub.dart'
    if (dart.library.js_interop) 'browser_engine_web.dart';
