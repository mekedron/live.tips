import 'package:wakelock_plus/wakelock_plus.dart';

import 'screen_awake.dart';

ScreenLock openScreenLock() => _NativeScreenLock();

class _NativeScreenLock extends ScreenLock {
  @override
  Future<void> load() async {}

  @override
  Future<void> hold(bool on) => WakelockPlus.toggle(enable: on);
}
