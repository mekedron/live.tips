// The name of the time zone the phone is set to, 'Europe/Helsinki'. The browser
// knows it. Off the web nothing here does, and the caller uses the region.
export 'device_time_zone_stub.dart'
    if (dart.library.js_interop) 'device_time_zone_web.dart';
