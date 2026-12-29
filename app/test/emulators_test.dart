import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/emulators.dart';

class _App extends Fake implements FirebaseApp {
  _App(this._apiKey);
  final String _apiKey;

  @override
  FirebaseOptions get options => FirebaseOptions(
      apiKey: _apiKey, appId: 'a', messagingSenderId: 'm', projectId: 'p');
}

class _Auth extends Fake implements FirebaseAuth {
  _Auth(String apiKey, {this.fails = false}) : app = _App(apiKey);

  @override
  final FirebaseApp app;
  final bool fails;
  int calls = 0;

  @override
  Future<void> useAuthEmulator(String host, int port,
      {bool automaticHostMapping = true}) async {
    calls++;
    if (fails) throw StateError('FirebaseApp was deleted');
  }
}

void main() {
  Future<void> open(_Auth auth) => useAuthEmulatorOnce(auth, '127.0.0.1', 9099);

  test('Android sets the emulator once for all accounts of a key', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final first = _Auth('once'), later = _Auth('once'), other = _Auth('other');
    await open(first);
    await open(later);
    await open(other);
    expect([first.calls, later.calls, other.calls], [1, 0, 1]);
  });

  test('Android tries again after a call that failed', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final next = _Auth('retry');
    await expectLater(open(_Auth('retry', fails: true)), throwsStateError);
    await open(next);
    expect(next.calls, 1);
  });

  test('iPhone sets it for every account', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final first = _Auth('ios'), later = _Auth('ios');
    await open(first);
    await open(later);
    expect([first.calls, later.calls], [1, 1]);
  });

  test('no emulator unless the build names one', () {
    expect(kEmulatorHost, isNull);
  });
}
