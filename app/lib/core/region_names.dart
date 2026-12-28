// The names of countries and currencies in the app's language. The browser
// knows them in every language. Off the web there is no such list, and the
// caller falls back to English.
export 'region_names_stub.dart'
    if (dart.library.js_interop) 'region_names_web.dart';
