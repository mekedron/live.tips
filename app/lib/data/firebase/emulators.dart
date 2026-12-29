import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_domain.dart';
import 'callables.dart' show kFunctionsRegion;

/// The host the Firebase emulators run on, for trying the app without
/// production: `--dart-define=LIVETIPS_EMULATOR_HOST=127.0.0.1`. Null in every
/// release build, whatever was passed.
const String? kEmulatorHost =
    kReleaseMode || _kHost == '' ? null : _kHost;

const _kHost = String.fromEnvironment('LIVETIPS_EMULATOR_HOST');
const _kPortOffset = int.fromEnvironment('LIVETIPS_EMULATOR_PORT_OFFSET');

/// Where a web sign-in goes. With emulators it is the page of
/// `tool/emulator_web.py`; production's page knows only real accounts.
const String authBridgeUrl =
    kEmulatorHost == null || _kBridge == '' ? kAuthBridgeUrl : _kBridge;
const _kBridge = String.fromEnvironment('LIVETIPS_AUTH_BRIDGE');

/// The project `npm run emulator` serves.
const _kEmulatorProject = 'demo-livetips';

FirebaseOptions emulatorOptions(FirebaseOptions options) => kEmulatorHost == null
    ? options
    : options.copyWith(projectId: _kEmulatorProject);

/// Has to run before the instances are first used.
Future<void> useEmulators(FirebaseAuth auth, FirebaseFirestore db) async {
  const host = kEmulatorHost;
  if (host == null) return;
  await useAuthEmulatorOnce(auth, host, 9099 + _kPortOffset);
  db.useFirestoreEmulator(host, 8080 + _kPortOffset);
}

final _androidKeysOnEmulator = <String>{};

/// Android keeps the emulator's address per API key, for every app of the
/// process with that key, also for those opened later. Setting it again goes
/// through all apps opened before and throws "FirebaseApp was deleted" for one
/// that a sign-out closed. So there it is set once per key; iPhone and web keep
/// it per app and need the call each time.
@visibleForTesting
Future<void> useAuthEmulatorOnce(FirebaseAuth auth, String host, int port) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return auth.useAuthEmulator(host, port);
  }
  final key = auth.app.options.apiKey;
  if (_androidKeysOnEmulator.contains(key)) return;
  await auth.useAuthEmulator(host, port);
  // Only now: after a failed call the next account has to try again.
  _androidKeysOnEmulator.add(key);
}

/// Where Firestore's server answers [path] over plain HTTP.
Uri firestoreUri(String path) => kEmulatorHost == null
    ? Uri.https('firestore.googleapis.com', '/$path')
    : Uri.http('$kEmulatorHost:${8080 + _kPortOffset}', '/$path');

/// Where the callable [name] of [projectId] answers.
Uri callableUri(String projectId, String name) => kEmulatorHost == null
    ? Uri.https('$kFunctionsRegion-$projectId.cloudfunctions.net', '/$name')
    : Uri.http('$kEmulatorHost:${5001 + _kPortOffset}',
        '/$projectId/$kFunctionsRegion/$name');
