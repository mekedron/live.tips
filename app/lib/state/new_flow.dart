import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/web_manifest.dart';
import '../domain/app_account.dart';
import '../domain/device_kind.dart';
import 'auth_providers.dart';
import 'providers.dart';
import 'venue_providers.dart';

/// Who gets the new flow: the first start in two questions, and what belongs
/// to it.
enum NewFlow {
  /// Nobody, whatever a device or an account has stored.
  off,

  /// Whoever opened `live.tips/app/?flow=new`.
  link,

  /// Everybody.
  everyone,
}

/// The one line a release changes, and the one line that takes it back.
const kNewFlow = NewFlow.link;

/// [kNewFlow], replaceable in a test.
final newFlowReleaseProvider = Provider<NewFlow>((ref) => kNewFlow);

/// Whether the address that opened the app is the link of [NewFlow.link].
bool isNewFlowLink(Uri url) => url.queryParameters['flow'] == 'new';

/// Whether opening [url] on a device of [kind] stores the choice. The shared
/// tablet of a bar ignores the link: it is not one artist's to choose for.
bool storesNewFlow(Uri url, DeviceKind? kind) =>
    kNewFlow == NewFlow.link &&
    kind != DeviceKind.venue &&
    isNewFlowLink(url);

/// Whether the link was opened on this device. Only the link stores the choice
/// (see `main`), never the default.
class NewFlowDeviceNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(localStoreProvider).readNewFlow();
}

final newFlowDeviceProvider =
    NotifierProvider<NewFlowDeviceNotifier, bool>(NewFlowDeviceNotifier.new);

DocumentReference<Map<String, dynamic>> _flowDoc(
        FirebaseFirestore db, String uid) =>
    db.doc('users/$uid/settings/flow');

/// Whether the signed-in account carries the choice, or null while that is not
/// known. The choice follows the account, so each of its phones has the same
/// screens after the sign-in. Read only while [NewFlow.link] needs it.
final newFlowAccountProvider = StreamProvider<bool?>((ref) async* {
  if (ref.watch(newFlowReleaseProvider) != NewFlow.link) return;
  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final db = ref.watch(firestoreProvider);
  yield null;
  if (active == kLocalAccountId || uid != active || db == null) return;
  try {
    await for (final snap in _flowDoc(db, active).snapshots()) {
      yield snap.data()?['flow'] == 'new';
    }
  } catch (e) {
    debugPrint('new flow choice watch failed: $e');
  }
});

/// Whether this device shows the new flow now. [NewFlow.off] wins over every
/// stored choice.
final newFlowProvider = Provider<bool>((ref) {
  switch (ref.watch(newFlowReleaseProvider)) {
    case NewFlow.off:
      return false;
    case NewFlow.everyone:
      return true;
    case NewFlow.link:
      // Neither an artist who signs in there nor a link opened before it became
      // a shared tablet switches it on.
      if (ref.watch(deviceKindProvider) == DeviceKind.venue) return false;
      return ref.watch(newFlowDeviceProvider) ||
          (ref.watch(newFlowAccountProvider).value ?? false);
  }
});

/// What the page tells the phone to open from the Home Screen. A seam: the
/// real one changes the web page.
final webManifestProvider =
    Provider<void Function({required bool newFlow})>((ref) => useWebManifest);

/// The accounts whose choice was written since the app started. A write that is
/// refused shows up as "not stored" again, and must not start the next one.
final _writtenProvider = Provider<Set<String>>((ref) => {});

/// Carries the choice to where the next start looks for it: the signed-in
/// account, and the version on the Home Screen, which opens without the link.
/// Watched by LiveTipsApp.
final newFlowUpkeepProvider = Provider<void>((ref) {
  if (ref.watch(newFlowReleaseProvider) != NewFlow.link) return;
  // The shared tablet of a bar is not the artist's to choose for.
  if (ref.watch(deviceKindProvider) == DeviceKind.venue) return;

  ref.watch(webManifestProvider)(newFlow: ref.watch(newFlowProvider));

  if (!ref.watch(newFlowDeviceProvider)) return;
  if (ref.watch(newFlowAccountProvider).value != false) return;
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final db = ref.watch(firestoreProvider);
  if (uid == null || db == null) return;
  if (!ref.read(_writtenProvider).add(uid)) return;
  unawaited(_flowDoc(db, uid)
      .set({'flow': 'new'}, SetOptions(merge: true))
      .catchError((Object e) => debugPrint('new flow choice not saved: $e')));
});
