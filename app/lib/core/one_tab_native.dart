import 'one_tab.dart';

OneTab openOneTab(String name) => _OneApp();

class _OneApp implements OneTab {
  @override
  Future<bool> tryTake() async => true;

  @override
  void take() {}

  @override
  void release() {}
}
