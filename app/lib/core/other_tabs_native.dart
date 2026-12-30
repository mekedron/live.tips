import 'other_tabs.dart';

OtherTabs openOtherTabs() => _OneApp();

class _OneApp implements OtherTabs {
  @override
  bool get possible => false;

  @override
  Stream<void> get news => const Stream.empty();

  @override
  String? stored(String key) => null;

  @override
  Future<void Function()> startLeaving() async => () {};

  @override
  Future<T?> unlessLeaving<T>(Future<T> Function() work) => work();

  @override
  Future<bool> leavingOver() async => true;
}
