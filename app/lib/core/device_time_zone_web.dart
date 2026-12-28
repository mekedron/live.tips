import 'dart:js_interop';

@JS('Intl.DateTimeFormat')
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external _DateTimeFormat();
  external _Resolved resolvedOptions();
}

extension type _Resolved._(JSObject _) implements JSObject {
  external String? get timeZone;
}

String? deviceTimeZone() {
  try {
    return _DateTimeFormat().resolvedOptions().timeZone;
  } catch (_) {
    // An old browser without it.
    return null;
  }
}
