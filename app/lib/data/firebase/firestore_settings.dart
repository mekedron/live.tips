import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../core/browser_engine.dart';

/// What a Firestore instance has to be told before its first use, or null when
/// the library's own settings are right.
///
/// [safariEngine]: Safari holds back the last piece of an answer that stays
/// open until more data follows, so a change can wait there for up to 30
/// seconds. Long polling ends the answer after every change. The library's own
/// detection does not notice this.
///
/// [noStoredCopy]: nothing an artist owns may stay on a shared device.
@visibleForTesting
Settings? firestoreSettings({
  required bool safariEngine,
  required bool noStoredCopy,
}) {
  if (!safariEngine && !noStoredCopy) return null;
  // One object for both: assigning settings again replaces the earlier ones.
  // Null leaves the library's own choice in place.
  return Settings(
    persistenceEnabled: noStoredCopy ? false : null,
    webExperimentalForceLongPolling: safariEngine ? true : null,
  );
}

/// Prepares [db]. Has to run before anything else touches it, the emulator
/// switch included.
void configureFirestore(FirebaseFirestore db, {bool noStoredCopy = false}) {
  final settings = firestoreSettings(
      safariEngine: isSafariEngine, noStoredCopy: noStoredCopy);
  if (settings == null) return;
  try {
    db.settings = settings;
  } catch (e) {
    // Already touched (hot restart): the settings are fixed for this run. The
    // wipe of a shared device still scrubs everything that matters.
    debugPrint('firestore settings failed: $e');
  }
}
