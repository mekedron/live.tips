import 'one_tab_native.dart'
    if (dart.library.js_interop) 'one_tab_web.dart';

/// What only one tab of a browser does at a time. The tabs share their storage
/// and with it the id of the device, so nothing else tells them apart. Outside a
/// browser there is only one app.
abstract class OneTab {
  /// Whether no other tab does it, and this one does from now on until
  /// [release]. Also false when the browser cannot say.
  Future<bool> tryTake();

  /// This tab does it, whatever the others do. Once they are through, they find
  /// it taken.
  void take();

  /// Closing or reloading the tab does the same.
  void release();
}

/// [name] says what it is.
OneTab oneTab(String name) => openOneTab(name);
