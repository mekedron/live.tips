import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_support.dart';
import '../../core/theme.dart';
import '../../data/firebase/device_registry.dart';
import '../../domain/device_kind.dart';
import '../../domain/pending_redirect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/deleted_accounts.dart';
import '../../state/device_providers.dart';
import '../../state/profile_move.dart';
import '../../state/providers.dart';
import '../../state/session_coordinator.dart';
import '../../state/set_settler.dart';
import '../../state/sign_out_others.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/profile_switcher.dart';
import '../../widgets/sign_in_sheet.dart';
import 'sign_out_others_result.dart';

/// Invisible root widget that keeps this device's entry in the account's
/// device list honest, and honours a revocation of it.
///
///  - a sign-in (or a cold start already signed in) registers this device;
///  - every resume bumps its `lastSeenAtMs`, so "last seen" means it;
///  - when the artist signs THIS device out from another one, or deletes the
///    account there, the app removes the account's keys and leaves it, unless
///    the artist has signed in here again since ([DeletedAccounts]);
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

  /// The registration that is under way: for whom, and through which registry.
  (String, DeviceRegistry)? _registering;

  /// How soon a refused registration is tried again. Later than that the
  /// heartbeat tries.
  static const _registerAgainAfter = [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];
  int _refusals = 0;
  Timer? _registerAgain;

  /// The message of [_tellSignedOut], while it is on screen or waits for it.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _notice;

  /// The texts of the banner that waits for the stage to be gone.
  List<String>? _bannerAfterStage;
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
    StageTheme.onScreen.addListener(_onStage);
    // Already signed in at launch — the doc still needs its lastSeen bump.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(authControllerProvider).user?.uid;
      if (uid != null) unawaited(_register(uid));
      _undoLeaves();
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
    _registerAgain?.cancel();
    _running?.close();
    StageTheme.onScreen.removeListener(_onStage);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _onHeartbeat();
    // Without internet the check at the start failed.
    _undoLeaves();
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

  /// A sign-out that failed, or was cut short when the app was closed, can leave
  /// an account signed in here, open or not, that does not list this device.
  void _undoLeaves() {
    for (final uid in ref.read(accountSessionsProvider).liveUids) {
      unawaited(ref.read(accountRegistryProvider)(uid).undoLeave(uid));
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

  /// Memoizes the uid on SUCCESS only, and tries a refused registration again
  /// soon: without its entry the device is missing from the artist's list, and
  /// "Sign out everywhere else" cannot mark it.
  Future<void> _register(String uid) async {
    if (_registeredUid == uid) return;
    // It would start the account's database again while its files are deleted.
    if (ref.exists(stripeKeyProvider) &&
        ref.read(stripeKeyProvider.notifier).isLeaving(uid)) {
      return;
    }
    final attempt = (uid, ref.read(deviceRegistryProvider));
    if (_registering == attempt) return;
    _registerAgain?.cancel();
    _registering = attempt;
    final entry = await attempt.$2.register(uid);
    // Another account or another connection since: that one has its own.
    if (!mounted || _registering != attempt) return;
    _registering = null;
    switch (entry) {
      case DeviceEntry.written:
        _registeredUid = uid;
        if (_refusals > 0 || _refused) _watchAgain();
        _refusals = 0;
      case DeviceEntry.refused:
        if (_refusals < _registerAgainAfter.length) {
          _registerAgain = Timer(_registerAgainAfter[_refusals++],
              () => unawaited(_register(uid)));
        }
      case DeviceEntry.accountGone || DeviceEntry.noDatabase:
        break;
    }
  }

  /// Forgets everything about the registration of the account or connection
  /// from before.
  void _resetRegistration() {
    _registeredUid = null;
    _registering = null;
    _refusals = 0;
    _registerAgain?.cancel();
  }

  /// The server refused this device a moment ago and takes its entry now. What
  /// was refused with it says nothing more by itself.
  void _watchAgain() {
    ref.invalidate(ownDeviceRevokedProvider);
    ref.invalidate(ownEntryMissingProvider);
    ref.invalidate(devicesProvider);
  }

  void _tellSignOutOthers() {
    final others = ref.read(signOutOthersProvider.notifier);
    final result = others.take();
    if (result == null) return;
    unawaited(showSignOutOthersResult(context, others, result));
  }

  /// What the artist has to know after an account left: that another device
  /// signed this one out ([revoked]), and that a move was cut off by it.
  void _tellSignedOut({bool revoked = false}) {
    final kept =
        ref.read(profileMoveProvider.notifier).takeKept(revoked: revoked);
    if (revoked) {
      return _showBanner(['settings.security.revoked_notice', ?kept]);
    }
    if (kept == null) return;
    final notice = ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      content: Text(context.s.t(kept)),
      // Long enough to read all of it.
      duration: const Duration(seconds: 10),
    ));
    _notice = notice;
    notice?.closed.whenComplete(() {
      if (identical(_notice, notice)) _notice = null;
    });
  }

  /// After a sign-in that led nowhere this is the only word about why, and it
  /// can come before the artist looks. So it stays until they close it or go
  /// on: they sign in, set up a profile (firstBandSetupScreen), or open the
  /// demo or a stage. The audience never sees it.
  void _showBanner(List<String> texts) {
    if (StageTheme.onScreen.value > 0) {
      _bannerAfterStage = texts;
      return;
    }
    ScaffoldMessenger.maybeOf(context)
      ?..removeCurrentMaterialBanner()
      ..showMaterialBanner(MaterialBanner(
        padding: const EdgeInsetsDirectional.only(start: 16, top: 8, bottom: 8),
        // Its own stop for a screen reader, not the name of what holds "Close".
        content: Semantics(
          container: true,
          child: Builder(
              builder: (context) =>
                  Text(texts.map(context.s.t).join('\n\n'))),
        ),
        actions: [
          Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ),
          // On a venue device the artist signs in from their own phone.
          if (ref.read(deviceKindProvider) != DeviceKind.venue &&
              platformSupportsCloudAccounts &&
              ref.read(authControllerProvider.notifier).available)
            Builder(
              builder: (context) => TextButton(
                onPressed: () => unawaited(_signInAgain()),
                child: Text(
                    context.s.t('widgets.account_switcher.sign_in_title')),
              ),
            ),
        ],
      ));
  }

  /// The way back in, from whatever page the banner stands on. That page is not
  /// about the account that opens, so the artist lands on the first one.
  Future<void> _signInAgain() async {
    // It opens another account, as a switch does.
    if (!switchActionAllowed(context, ref)) return;
    final navigator = Navigator.of(context);
    final user = await showSignInSheet(context, origin: RedirectOrigin.app);
    if (user != null && navigator.mounted) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  void _dropBanner() {
    _bannerAfterStage = null;
    ScaffoldMessenger.maybeOf(context)?.removeCurrentMaterialBanner();
  }

  void _onStage() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (StageTheme.onScreen.value > 0) {
          ScaffoldMessenger.maybeOf(context)?.removeCurrentMaterialBanner();
        } else if (_bannerAfterStage case final texts?) {
          _bannerAfterStage = null;
          _showBanner(texts);
        }
      });

  @override
  Widget build(BuildContext context) {
    ref.listen(signOutOthersProvider, (_, _) => _tellSignOutOthers());
    ref.listen(authControllerProvider.select((s) => s.user?.uid),
        (previous, uid) {
      _tellSignOutOthers();
      _resetRegistration();
      if (uid == null) {
        // The web SDK ends the session of a deleted user by itself.
        if (previous != null) _lookForDeleted(suspect: previous);
        return;
      }
      // Signed in again, it would say the opposite of what is true.
      if (_notice != null) ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
      _dropBanner();
      // Not before everybody has heard of the new user: until then the registry
      // may still be the one from before.
      scheduleMicrotask(() {
        if (!mounted || ref.read(authControllerProvider).user?.uid != uid) {
          return;
        }
        unawaited(_register(uid));
      });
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
      _resetRegistration();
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
    ref.listen(signedOutHereProvider, (_, _) => _tellSignedOut(revoked: true));
    ref.listen(profileMoveProvider, (_, _) => _tellSignedOut());
    ref.listen(deviceKindProvider, (_, kind) {
      if (kind == DeviceKind.demo) _dropBanner();
    });
    return widget.child;
  }
}
