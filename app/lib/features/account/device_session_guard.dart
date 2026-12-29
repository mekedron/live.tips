import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/deleted_accounts.dart';
import '../../state/device_providers.dart';
import '../../state/providers.dart';
import '../../state/session_coordinator.dart';
import '../../state/set_settler.dart';
import '../../state/sign_out_others.dart';
import '../../state/stripe_leftovers.dart';
import 'sign_out_others_result.dart';

/// Invisible root widget that keeps this device's entry in the account's
/// device list honest, and honours a revocation of it.
///
///  - a sign-in (or a cold start already signed in) registers this device;
///  - every resume bumps its `lastSeenAtMs`, so "last seen" means it;
///  - when the artist signs THIS device out from another one, or deletes the
///    account there, the app removes the account's keys and leaves it
///    ([DeletedAccounts]);
///  - when "Sign out everywhere else" ends after its page was closed, the
///    artist learns the result here.
///
/// The sign-out half is cooperative and honest about it: a flag in Firestore
/// that this client chooses to obey. "Sign out everywhere else"
/// (revokeAllOtherDevices) also ends the sessions on the server, so a hostile
/// client loses the account. Neither takes a key from a device that is offline
/// or hostile. What this DOES buy is that the common case — an old phone in a
/// drawer, a borrowed laptop — stops holding Stripe keys and relay secrets the
/// moment the owner says so.
class DeviceSessionGuard extends ConsumerStatefulWidget {
  const DeviceSessionGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeviceSessionGuard> createState() => _DeviceSessionGuardState();
}

class _DeviceSessionGuardState extends ConsumerState<DeviceSessionGuard>
    with WidgetsBindingObserver {
  /// How often the heartbeat freshens `lastSeenAtMs` (and retries a
  /// registration that hasn't landed). Same idea as the session leader's
  /// lease heartbeat, at device-list granularity: "last seen" rounds to
  /// minutes, so anything finer would be Firestore writes for nobody.
  static const _heartbeatEvery = Duration(minutes: 5);

  String? _registeredUid;

  /// The message that this device was signed out, while it is on screen.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _notice;
  Timer? _heartbeat;

  /// Without an entry: the server deletes an account's sign-in last, a moment
  /// after it. Refused: a device whose entry could not be marked at once is
  /// marked a moment later. Later than that the heartbeat asks.
  static const _askAgainAfter = [
    Duration(seconds: 3),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];
  Timer? _askAgain;

  /// Settings ask whether a set runs. Listeners of a covered page pause, and
  /// with the last of them the news from the account would stop: a set that
  /// ended meanwhile would still count as running.
  ProviderSubscription<AsyncValue<ActiveSessionInfo?>>? _running;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _running ??= ProviderScope.containerOf(context, listen: false)
        .listen(activeSessionProvider, (_, _) {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Already signed in at launch — the doc still needs its lastSeen bump.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authControllerProvider).user?.uid;
      if (uid != null) unawaited(_register(uid));
      _lookForDeleted();
      unawaited(ref.read(setSettlerProvider).run());
    });
    // The lifecycle observer alone is not a heartbeat: an always-visible
    // web tab never emits `resumed`, so its "last seen" froze at page load.
    _heartbeat = Timer.periodic(_heartbeatEvery, (_) => _onHeartbeat());
  }

  @override
  void dispose() {
    _heartbeat?.cancel();
    _askAgain?.cancel();
    _running?.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _onHeartbeat();
    unawaited(ref.read(setSettlerProvider).run());
  }

  /// Freshens the device doc — or finishes a registration that hasn't
  /// succeeded yet ([DeviceRegistry.touch] re-registers a missing doc).
  void _onHeartbeat() {
    _lookForDeleted();
    // A refused watch says nothing more. The refusal may be over: the device
    // that signs out the others gets a new session itself.
    if (_refused) ref.invalidate(ownDeviceRevokedProvider);
    final uid = ref.read(authControllerProvider).user?.uid;
    if (uid == null) return;
    if (_registeredUid == uid) {
      unawaited(ref.read(deviceRegistryProvider).touch(uid));
    } else {
      unawaited(_register(uid));
    }
  }

  void _lookForDeleted({String? suspect}) => unawaited(ref
      .read(deletedAccountsProvider)
      .look(suspect: suspect ?? _suspect));

  /// The server refuses to show the entry of this device.
  bool get _refused {
    final revoked = ref.read(ownDeviceRevokedProvider);
    return revoked.hasValue && revoked.value == null;
  }

  /// The open account when the server has no entry of this device in it, or
  /// refuses to show it.
  String? get _suspect =>
      _refused || ref.read(ownEntryMissingProvider).value == true
          ? ref.read(authControllerProvider).user?.uid
          : null;

  void _onSuspicion([int times = 0]) {
    _askAgain?.cancel();
    _askAgain = null;
    if (!mounted || _suspect == null) return;
    _lookForDeleted();
    if (times < _askAgainAfter.length) {
      _askAgain =
          Timer(_askAgainAfter[times], () => _onSuspicion(times + 1));
    }
  }

  /// Memoizes the uid on SUCCESS only. Registration used to stamp
  /// `_registeredUid` before the await — one permission-denied at boot (the
  /// account slot's session not restored yet, so the write went through the
  /// unauthenticated default handle) and it never retried for the whole app
  /// run: no device doc, an orphan Security row, no "This device" pill.
  Future<void> _register(String uid) async {
    if (_registeredUid == uid) return;
    final ok = await ref.read(deviceRegistryProvider).registerThisDevice(uid);
    if (!mounted || !ok) return;
    // Only if this uid is still the signed-in one — a sign-out or account
    // switch mid-await must not mark the NEW state as registered.
    if (ref.read(authControllerProvider).user?.uid == uid) {
      _registeredUid = uid;
    }
  }

  void _tellSignOutOthers() {
    final others = ref.read(signOutOthersProvider.notifier);
    final result = others.take();
    if (result == null) return;
    unawaited(showSignOutOthersResult(context, others, result));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(signOutOthersProvider, (_, _) => _tellSignOutOthers());
    ref.listen(authControllerProvider.select((s) => s.user?.uid),
        (previous, uid) {
      _tellSignOutOthers();
      if (uid == null) {
        _registeredUid = null;
        // The web SDK ends the session of a deleted user by itself.
        if (previous != null) _lookForDeleted(suspect: previous);
        return;
      }
      // Signed in again, it would say the opposite of what is true.
      _notice?.close();
      unawaited(_register(uid));
    });
    // The account that opens may have signed out here with a set to finish.
    ref.listen(accountsDirectoryProvider.select((d) => d.activeAccountId),
        (_, _) => unawaited(ref.read(setSettlerProvider).run()));
    ref.listen(ownEntryMissingProvider, (_, _) => _onSuspicion());
    // Registration is driven by "there is an authenticated handle for this
    // uid", not by "the app booted": the registry rebuilds whenever the
    // Firestore handle resolves differently (an account slot's session
    // restoring after boot is exactly that moment), and a registration that
    // failed on the old handle must retry on the new one.
    ref.listen(deviceRegistryProvider, (previous, next) {
      _registeredUid = null;
      final uid = ref.read(authControllerProvider).user?.uid;
      if (uid != null) unawaited(_register(uid));
    });
    ref.listen(ownDeviceRevokedProvider, (previous, next) {
      if (next.isLoading) return;
      final uid = ref.read(authControllerProvider).user?.uid;
      if (next.value == true && uid != null) {
        unawaited(ref.read(deletedAccountsProvider).signedOut(uid));
      } else if (_refused) {
        _onSuspicion();
      }
    });
    ref.listen(signedOutHereProvider, (_, _) => _notice =
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
          content: Text(context.s.t('settings.security.revoked_notice')),
          // Long enough to read all of it.
          duration: const Duration(seconds: 10),
        ))
          ?..closed.whenComplete(() => _notice = null));
    return widget.child;
  }
}
