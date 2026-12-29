// Tells when the browser is back online. The phone apps have no such news and
// ask again on their own.
export 'online_stub.dart' if (dart.library.js_interop) 'online_web.dart';
