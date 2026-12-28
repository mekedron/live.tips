// Which manifest the page names. The one of the new flow opens the app from the
// Home Screen with the link that switches the new flow on. Only the web build
// has a manifest.
export 'web_manifest_stub.dart'
    if (dart.library.js_interop) 'web_manifest_web.dart';
