import 'other_tabs_native.dart'
    if (dart.library.js_interop) 'other_tabs_web.dart';

/// The other tabs of this browser that have the app open. They share the
/// storage, and with it the accounts and the id of the device, but each keeps
/// what it read at its start. Outside a browser there are none.
abstract class OtherTabs {
  /// Whether there can be any.
  bool get possible;

  /// Another tab may have changed the storage: it just did, or this one is in
  /// front again and may have slept through it.
  Stream<void> get news;

  /// What the storage has under [key] right now. [SharedPreferences] knows only
  /// what was there at the start and what this tab wrote itself. Null when
  /// there is nothing.
  String? stored(String key);

  /// This tab begins to sign an account out, or to wipe the device. Until the
  /// returned function is called, or this tab is closed, [unlessLeaving] does
  /// nothing in the others. Waits for what they are in the middle of, but
  /// not for long.
  Future<void Function()> startLeaving();

  /// Runs [work] and keeps [startLeaving] waiting meanwhile. Null without
  /// running it when a tab is leaving.
  Future<T?> unlessLeaving<T>(Future<T> Function() work);

  /// Waits until no tab is leaving, 10 seconds at most. Whether that is so.
  Future<bool> leavingOver();
}

/// One for the whole app.
final OtherTabs otherTabs = openOtherTabs();
