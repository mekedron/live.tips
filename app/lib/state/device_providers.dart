import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/deep_links.dart';
import '../data/firebase/account_service.dart';
import '../data/firebase/callables.dart';
import '../data/firebase/device_registry.dart';
import '../data/firebase/link_codes.dart';
import '../domain/app_account.dart';
import '../widgets/code_scanner.dart';
import 'auth_providers.dart';
import 'notifications_providers.dart';
import 'providers.dart';
import 'venue_providers.dart';

/// Everything the Security section and the QR add-device flow hang off.
/// Kept out of providers.dart so the device surface can grow (and be
/// overridden in tests) without touching the app's core wiring.

/// The callables' home — an ADDRESS only, never a transport: every actual
/// invocation goes over plain HTTP through [callCallable], which reads this
/// instance's app for the project and the signing session. Null wherever
/// Firebase isn't (Windows/Linux, a failed boot, tests) — [LinkCodeService]
/// then refuses every call politely instead of the app crashing on a null
/// instance.
///
/// Resolves against the ACTIVE account's app so an authenticated callable
/// (createLinkCode, confirmLinkCode) speaks as that account; the local
/// profile gets the default app — enough for the unauthenticated calls a
/// signed-out venue tablet makes (redeemLinkCode, collectLinkToken).
final functionsProvider = Provider<FirebaseFunctions?>((ref) {
  // firebaseAuthProvider is still the "did Firebase boot?" signal.
  if (ref.watch(firebaseAuthProvider) == null) return null;
  final sessions = ref.watch(accountSessionsProvider);
  ref.watch(accountSessionsChangesProvider);
  final active = ref
      .watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (active != kLocalAccountId) {
    final functions = sessions.sessionFor(active)?.functions(kFunctionsRegion);
    if (functions != null) return functions;
  }
  return sessions.defaultFunctions(kFunctionsRegion) ??
      FirebaseFunctions.instanceFor(region: kFunctionsRegion);
});

/// The database, once it answers as the signed-in account. A sign-in publishes
/// its user before the app switches over to that account's own connection, and
/// until then [firestoreProvider] is a connection nobody is signed in on: the
/// server refuses the device's entry there, and ends every watch for good.
final _accountDatabaseProvider = Provider<FirebaseFirestore?>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final auth = ref.watch(firebaseAuthProvider);
  if (uid != null && auth != null && auth.currentUser?.uid != uid) return null;
  return ref.watch(firestoreProvider);
});

final deviceRegistryProvider = Provider<DeviceRegistry>(
    (ref) => _registries(ref)(ref.watch(_accountDatabaseProvider)));

/// The registry of an account that is signed in here, open or not. Made for each
/// call: a kept one could hold the closed connection of an earlier session.
final accountRegistryProvider =
    Provider<DeviceRegistry Function(String uid)>((ref) {
  final sessions = ref.watch(accountSessionsProvider);
  final registry = _registries(ref);
  return (uid) => registry(sessions.sessionFor(uid)?.firestore);
});

/// Shared by every [DeviceRegistry], like [leavingAccountsProvider].
final returningAccountsProvider = Provider<ReturningAccounts>((ref) =>
    ReturningAccounts(ref.watch(accountSessionsProvider).sessionFor));

/// Takes this device out of the lists of all [uids], which are signed in here
/// and have to be in [leavingAccountsProvider]. Best effort, and all at once
/// under one limit: without internet the device stays in the lists, as with a
/// sign-out. Never throws.
///
/// A provider of its own because the wipe runs in [deviceKindProvider], which
/// the registries depend on.
final leaveDeviceListsProvider =
    Provider<Future<void> Function(List<String> uids)>((ref) => (uids) async {
          Future<void> leave(String uid) async {
            try {
              await ref.read(accountRegistryProvider)(uid).leave(uid);
            } catch (e) {
              debugPrint('device entry not marked: $e');
            }
          }

          await Future.wait(uids.map(leave))
              .timeout(const Duration(seconds: 3), onTimeout: () => const []);
        });

DeviceRegistry Function(FirebaseFirestore? db) _registries(Ref ref) {
  final deviceId = ref.watch(deviceIdProvider);
  final kind = ref.watch(deviceKindProvider)?.name;
  final canScan = ref.watch(scannerAvailableProvider);
  // Through the provider, not the bare function: tests override it so
  // registration doesn't hang on the device-info platform channel.
  final describe = ref.watch(describeDeviceProvider);
  final leaving = ref.watch(leavingAccountsProvider);
  final returning = ref.watch(returningAccountsProvider);
  final sessions = ref.watch(accountSessionsProvider);
  final local = ref.watch(localStoreProvider);
  final tabs = ref.watch(otherTabsProvider);
  // Read now, not in the callback: a registration can end after this provider
  // was rebuilt for another connection.
  final push = ref.read(pushRegistrationProvider);
  return (db) => DeviceRegistry(
        db: db,
        deviceId: deviceId,
        kind: kind,
        canScan: canScan,
        describe: describe,
        accountExists: (uid) async =>
            switch (await ref.read(accountStandingProvider)(uid)) {
          null => null,
          final standing => standing != AccountStanding.gone,
        },
        leaving: leaving.contains,
        unlessLeftElsewhere: (uid, work) => tabs.unlessLeaving(() async =>
            sessions.endedElsewhere(uid) || local.lostDeviceId(deviceId)
                ? DeviceEntry.refused
                : await work()),
        returning: returning,
        onPushRestored: (uid) => unawaited(push.restored(uid)),
      );
}

/// How this device names itself when asking to be let into an account —
/// a provider so tests don't hang on the device-info platform channel.
final describeDeviceProvider = Provider<Future<DeviceDescription> Function()>(
    (ref) => describeThisDevice);

/// For the device that asks to be let in, which needs no sign-in. What an account
/// does with its own devices and codes goes through [accountLinkCodesProvider].
final linkCodeServiceProvider = Provider<LinkCodeService>(
  (ref) => LinkCodeService(
    functions: ref.watch(functionsProvider),
    db: ref.watch(firestoreProvider),
  ),
);

/// The same calls for account [uid], which has to sign them
/// ([accountFunctionsProvider]): they sign its devices out and let new ones in.
final accountLinkCodesProvider =
    Provider<LinkCodeService Function(String? uid)>(
        (ref) => (uid) => LinkCodeService(
              functions: ref.read(accountFunctionsProvider)(uid),
              db: ref.read(firestoreProvider),
            ));

/// Every device signed into the CURRENT cloud account, this one first.
/// Empty in local mode / signed out — there is no device list to speak of.
final devicesProvider = StreamProvider<List<DeviceInfo>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(const <DeviceInfo>[]);
  final registry = ref.watch(deviceRegistryProvider);
  return keepListening(ref, uid, () => registry.watchDevices(uid));
});

/// See [DeviceRegistry.watchOwnRevocation]: what [DeviceSessionGuard] acts on.
/// Always false when signed out.
final ownDeviceRevokedProvider = StreamProvider<bool?>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(false);
  final registry = ref.watch(deviceRegistryProvider);
  return registry.watchOwnRevocation(uid, registry.deviceId);
});

/// See [DeviceRegistry.watchOwnEntryMissing]. Always false when signed out.
final ownEntryMissingProvider = StreamProvider<bool>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(false);
  return ref.watch(deviceRegistryProvider).watchOwnEntryMissing(uid);
});

/// The URL this app was launched with, captured at the very top of main()
/// (see [DeepLinks.bootUrl]) — null everywhere it wasn't, tests included.
final bootLinkUrlProvider = Provider<String?>((ref) => null);

/// Link codes arriving from a universal link (`https://tip.live.tips/link#c=…`)
/// — the cold-start URL and every one handed to a running app. Silent on
/// platforms without cloud accounts: there is nothing to link there.
final deepLinkCodesProvider = StreamProvider<String>((ref) {
  // No Firebase, no sign-in to redeem into. Whose session it is does not
  // matter: a new stream would bring the link of the start, already used, again.
  if (ref.watch(firebaseAuthProvider.select((auth) => auth == null))) {
    return const Stream<String>.empty();
  }
  return DeepLinks(bootUrl: ref.watch(bootLinkUrlProvider)).codes();
});
