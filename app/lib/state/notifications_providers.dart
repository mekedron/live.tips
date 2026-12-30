import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/account_sessions.dart';
import '../data/firebase/callables.dart';
import '../data/firebase/device_registry.dart';
import '../data/firebase/notifications_service.dart';
import '../data/firebase/push_service.dart';
import '../data/firebase/transact.dart';
import '../domain/app_account.dart';
import '../domain/device_kind.dart';
import '../domain/notification_item.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'providers.dart';
import 'venue_providers.dart';

/// The bell and its feed (issue: push notifications for cloud accounts).
/// Everything hangs off the ACTIVE account, exactly like device_providers:
/// signed out / local profile means an empty feed, default prefs, no badge —
/// the widgets need no platform or account branches.

/// The stream of [listen] for account [uid], over its sessions here. A refusal is
/// no news for the bell: it keeps what it has.
Stream<T> _keepListening<T>(Ref ref, String uid, Stream<T> Function() listen) =>
    keepListening(ref, uid, listen).handleError(
        (Object e) => debugPrint('notifications watch failed: $e'));

final notificationsServiceProvider = Provider<NotificationsService>(
  (ref) => NotificationsService(db: ref.watch(firestoreProvider)),
);

/// How much of the feed the page currently shows. Starts at one screenful
/// and [grow]s as the artist scrolls — some accounts will have the full
/// server cap sitting there, and opening the page must not fetch it all.
/// autoDispose: only the page listens, so closing it resets the window and
/// the next visit starts small again.
class NotificationsFeedLimit extends Notifier<int> {
  @override
  int build() {
    ref.watch(authControllerProvider.select((s) => s.user?.uid));
    return NotificationsService.pageSize;
  }

  void grow() {
    if (state >= NotificationsService.serverCap) return;
    state = (state + NotificationsService.pageSize)
        .clamp(0, NotificationsService.serverCap);
  }
}

final notificationsFeedLimitProvider =
    NotifierProvider.autoDispose<NotificationsFeedLimit, int>(
        NotificationsFeedLimit.new);

/// The newest feed entries for the active account, newest first, windowed by
/// [notificationsFeedLimitProvider]. Empty in local mode / signed out.
/// autoDispose with the page: the bell has its own unread stream below, so
/// nothing should keep feed docs flowing once the page is closed.
final notificationsFeedProvider =
    StreamProvider.autoDispose<List<NotificationItem>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(const <NotificationItem>[]);
  final limit = ref.watch(notificationsFeedLimitProvider);
  final service = ref.watch(notificationsServiceProvider);
  return _keepListening(ref, uid, () => service.watchFeed(uid, limit: limit));
});

/// The account's notification settings; defaults while loading and in local
/// mode, so readers can treat it as always-present.
final notificationPrefsProvider = StreamProvider<NotificationPrefs>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(const NotificationPrefs());
  final service = ref.watch(notificationsServiceProvider);
  return _keepListening(ref, uid, () => service.watchPrefs(uid));
});

/// The unread docs themselves, straight from a watermark-filtered query —
/// NOT derived from the feed page: the bell lives on Home and must not keep
/// the whole feed streaming just to wear a number. Usually this query
/// matches nothing at all.
final _unreadStreamProvider = StreamProvider<List<NotificationItem>>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return Stream.value(const []);
  final prefs = ref.watch(notificationPrefsProvider).value;
  if (prefs == null) return Stream.value(const []);
  final service = ref.watch(notificationsServiceProvider);
  return _keepListening(
      ref, uid, () => service.watchUnread(uid, prefs.lastSeenAtMs));
});

/// What the bell wears. Zero while the streams are still warming up — a
/// badge that flashes a number and takes it back reads as a bug.
final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(_unreadStreamProvider).value?.length ?? 0,
);

/// Loads the tips the bell stands for, so that History has them without a
/// connection too: those of the open band, and of every band with something
/// unread.
final tipsBehindBellProvider = Provider<void>((ref) {
  final repo = ref.watch(accountDataRepositoryProvider);
  final bands = {
    ref.watch(appStateProvider.select((s) => s.storageId)),
    for (final item in ref.watch(_unreadStreamProvider).value ??
        const <NotificationItem>[])
      item.bandId,
  };
  bands.forEach(repo.keepNewestTips);
});

// ---------------------------------------------------------------------------
// Push registration — where OS permission meets the device doc.

final pushServiceProvider = Provider<PushService>((ref) {
  // firebaseAuthProvider is the "did Firebase boot?" signal here exactly as
  // in functionsProvider: without it, FirebaseMessaging.instance would
  // throw on the platforms that never initialize an app.
  final available = ref.watch(firebaseAuthProvider) != null;
  return PushService(messaging: available ? FirebaseMessaging.instance : null);
});

/// The permission widget's whole state, one field. Recomputed when the
/// settings screen asks (ref.invalidate on resume): the user may have flipped
/// the browser/OS permission while the app was in the background.
enum PushStatus { unsupported, needsPwaInstall, canRequest, blocked, granted }

final pushStatusProvider = FutureProvider<PushStatus>((ref) async {
  final service = ref.watch(pushServiceProvider);
  return switch (await service.support()) {
    PushSupport.needsPwaInstall => PushStatus.needsPwaInstall,
    PushSupport.unsupported => PushStatus.unsupported,
    PushSupport.supported => switch (await service.permission()) {
        PushPermission.granted => PushStatus.granted,
        PushPermission.denied => PushStatus.blocked,
        PushPermission.notDetermined => PushStatus.canRequest,
      },
  };
});

/// THIS device's own row in the account's registry (null while loading, in
/// local mode, or before registration lands).
final thisDeviceInfoProvider = Provider<DeviceInfo?>((ref) {
  final devices = ref.watch(devicesProvider).value;
  if (devices == null) return null;
  for (final d in devices) {
    if (d.isCurrent) return d;
  }
  return null;
});

/// Push on THIS device for the ACTIVE account = the INTENT its own device
/// doc records (`pushEnabled`), which only the artist's own taps move. The
/// token beside it is mere CAPABILITY — the server prunes it when FCM
/// rejects it, [PushRegistration.maintain] re-mints it silently — and it
/// must never be read as the toggle: when it was, every pruned token
/// flipped the switch off with no way to tell "you turned this off" from
/// "the registration died", and no self-heal was possible because the
/// intent was gone with it. Docs from before the flag (a token and nothing
/// else) count as ON — the token was the old world's whole record of the
/// choice.
final thisDevicePushEnabledProvider = Provider<bool>((ref) {
  final info = ref.watch(thisDeviceInfoProvider);
  if (info == null) return false;
  return info.pushEnabled ?? (info.fcmToken != null);
});

/// What the entry of this device says about its push token.
enum PushTokenState {
  /// The notifications are off here, or the entry is not known yet.
  notWanted,

  /// They are on, and nothing can arrive without a token.
  missing,

  there,
}

/// [PushTokenState] of the open account. While another account's list is
/// loading, the list still holds the entries of the one before.
final pushTokenStateProvider =
    Provider<({String? uid, PushTokenState state})>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final loading = ref.watch(devicesProvider.select((list) => list.isLoading));
  final info = ref.watch(thisDeviceInfoProvider);
  return (
    uid: uid,
    state: loading || info == null || info.revoked
        ? PushTokenState.notWanted
        : info.fcmToken != null
            ? PushTokenState.there
            : info.pushEnabled == true
                ? PushTokenState.missing
                : PushTokenState.notWanted,
  );
});

/// Push is not offered to a guest (anonymous) account: the terms and the
/// privacy policy say it gets none, and the server sends it none. The nudge
/// stands down; the settings page says how to get it.
final pushAccountIsGuestProvider = Provider<bool>((ref) =>
    ref.watch(authControllerProvider.select((s) => s.user?.kind)) ==
    AccountKind.anonymous);

/// "Not now" on the home nudge, remembered per device+account (LocalStore).
/// A Notifier so the card disappears the moment it is dismissed, without a
/// prefs round-trip on every home build.
class PushNudgeDismissed extends Notifier<bool> {
  @override
  bool build() {
    final uid =
        ref.watch(authControllerProvider.select((s) => s.user?.uid));
    if (uid == null) return true; // nobody to nudge
    return ref.read(localStoreProvider).pushNudgeDismissed(uid);
  }

  Future<void> dismiss() async {
    final uid = ref.read(authControllerProvider).user?.uid;
    if (uid == null) return;
    state = true;
    await ref.read(localStoreProvider).setPushNudgeDismissed(uid);
  }
}

final pushNudgeDismissedProvider =
    NotifierProvider<PushNudgeDismissed, bool>(PushNudgeDismissed.new);

/// A shared bar tablet is nobody's phone: it must never carry a push token
/// (whose tips would it announce, and to whom at the counter?), so the nudge
/// and the settings toggle both stand down on it.
final pushDeviceIsVenueProvider = Provider<bool>(
  (ref) => ref.watch(deviceKindProvider) == DeviceKind.venue,
);

/// Whether Home should offer to turn notifications on. Only when the offer's
/// button can actually deliver in one tap: a cloud account is signed in, the
/// OS permission is still unasked (canRequest — blocked/unsupported/install-
/// first cases stay in Settings where the full ladder lives), this isn't a
/// venue tablet, and the artist never said "Not now". The recorded choice does
/// not count: without the permission nothing arrives, whatever it says.
final pushNudgeVisibleProvider = Provider<bool>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (uid == null) return false;
  if (ref.watch(pushDeviceIsVenueProvider)) return false;
  if (ref.watch(pushAccountIsGuestProvider)) return false;
  if (ref.watch(pushNudgeDismissedProvider)) return false;
  return ref.watch(pushStatusProvider).value == PushStatus.canRequest;
});

/// While the STAGE SCREEN is visibly open here, this device's doc carries a
/// fresh `liveOpenAtMs` heartbeat — the send trigger reads it and skips THIS
/// device only: the stage already shows every tip landing, confetti and all,
/// so a default OS banner on top of it is noise. Every other device keeps
/// getting pushed even mid-set — the artist's phone in a pocket is exactly
/// where a tip should knock. The mark is cleared the moment the stage is
/// left or backgrounded; a crashed tab ages out server-side (150s).
class StagePresence {
  StagePresence(this.ref);

  final Ref ref;
  Timer? _beat;

  /// Two beats fit inside the server's 150s staleness window with slack.
  static const period = Duration(seconds: 60);

  DocumentReference<Map<String, dynamic>>? _ownDoc() {
    final uid = ref.read(authControllerProvider).user?.uid;
    if (uid == null) return null;
    return ref
        .read(firestoreProvider)
        ?.doc('users/$uid/devices/${ref.read(deviceIdProvider)}');
  }

  /// The stage screen became visible: mark now, then keep beating.
  void enter() {
    _beat?.cancel();
    _write();
    _beat = Timer.periodic(period, (_) => _write());
  }

  /// Left the stage or backgrounded: stop beating and clear the mark, so
  /// pushes resume immediately instead of after the staleness window.
  void leave() {
    _beat?.cancel();
    _beat = null;
    final doc = _ownDoc();
    if (doc == null) return;
    unawaited(
      doc.update({'liveOpenAtMs': FieldValue.delete()}).catchError(
          (Object e) => debugPrint('stage mark clear failed: $e')),
    );
  }

  void _write() {
    final doc = _ownDoc();
    if (doc == null) return;
    unawaited(
      doc.update({
        'liveOpenAtMs': DateTime.now().millisecondsSinceEpoch,
      }).catchError((Object e) => debugPrint('stage mark failed: $e')),
    );
  }
}

final stagePresenceProvider =
    Provider<StagePresence>((ref) => StagePresence(ref));

enum PushEnableOutcome {
  enabled,
  denied,

  /// Permission granted, but the push service handed over no registration —
  /// a quick refusal (the iOS Simulator's webpushd) or 20s of silence
  /// (Ungoogled Chromium, GCM stripped). Not a blip to retry: this
  /// browser/OS likely can't receive push at all, and the page owes the
  /// artist that instead of "try again".
  noRegistration,

  failed,
}

/// What the settings page's "Send test notification" learned — AFTER the
/// repair loop had its chance (see [PushRegistration.testThisDevice]).
enum TestPushOutcome {
  /// FCM accepted it for this device's token — it is on its way.
  sent,

  /// Even a freshly minted registration was rejected: this browser/OS is
  /// refusing push right now. The device has been switched off deliberately
  /// — the page owes the artist the why.
  unreachable,

  failed,
}

/// The callable's raw verdict, pre-repair.
enum _TestCallResult { sent, noToken, deadToken, failed }

final pushRegistrationProvider = Provider<PushRegistration>((ref) {
  final registration = PushRegistration(ref);
  ref.onDispose(registration.dispose);
  return registration;
});

/// The push state's lifecycle against `users/{uid}/devices/{deviceId}` —
/// two fields with two owners. `pushEnabled` is INTENT and belongs to the
/// artist: enable/disable write it. Only a sign-out sets it to false and the
/// next sign-in puts it back ([DeviceRegistry.pushAfterSignIn]). `fcmToken` is
/// CAPABILITY and belongs to whoever last verified it: the server prunes it
/// dead, [maintain] re-mints it — across FCM rotations, app restarts,
/// account switches, locale changes, the device doc's own full-`set()`
/// recreate path (which drops fcmToken; see DeviceRegistry.registerThisDevice),
/// and a fan-out prune, all without the toggle moving.
///
/// One browser/app token, written under EACH account that enabled push here:
/// the token is project-scoped, the accounts share the project, and the
/// server fans out per account — so two accounts on one phone both knock.
class PushRegistration {
  PushRegistration(this.ref);

  final Ref ref;

  /// Through the account's own connection, which it has whether it is open or
  /// not.
  DocumentReference<Map<String, dynamic>>? _ownDoc(String uid) {
    final db = ref.read(accountSessionsProvider).sessionFor(uid)?.firestore ??
        (ref.read(authControllerProvider).user?.uid == uid
            ? ref.read(firestoreProvider)
            : null);
    return db?.doc('users/$uid/devices/${ref.read(deviceIdProvider)}');
  }

  /// The language this device's pushes should speak: the chosen app language
  /// when one is set, the OS language otherwise — resolved HERE because the
  /// server can't (AppSettings.localeCode is null for "follow the device").
  String _localeCode() =>
      ref.read(appStateProvider).settings.localeCode ??
      PlatformDispatcher.instance.locale.languageCode;

  /// The settings toggle's ON — intent first, then capability. Permission
  /// (inside the user's tap) and the `pushEnabled: true` write land before
  /// the token mint, so the switch answers the finger instead of hanging in
  /// mid-air for the seconds a mint can take on a phone. The mint itself is
  /// bounded (PushService.mintToken: a 20s leash, one retry unless the
  /// service just sat silent); if it comes back empty the intent is rolled
  /// back and the page told [PushEnableOutcome.noRegistration] — an ON
  /// toggle that will never buzz is a lie, and leaving intent behind would
  /// set [maintain] chasing a registration this browser refuses to grant.
  Future<PushEnableOutcome> enableThisDevice() async {
    final uid = ref.read(authControllerProvider).user?.uid;
    final doc = _ownDoc(uid ?? '');
    if (uid == null || doc == null) return PushEnableOutcome.failed;
    final current = _enabling[uid] = _sameSession(uid);
    try {
      return await _enable(uid, doc, current);
    } finally {
      if (identical(_enabling[uid], current)) _enabling.remove(uid);
    }
  }

  /// The accounts [enableThisDevice] is asking a token for, each with its
  /// [_sameSession].
  final _enabling = <String, bool Function()>{};

  Future<PushEnableOutcome> _enable(
    String uid,
    DocumentReference<Map<String, dynamic>> doc,
    bool Function() current,
  ) async {
    final service = ref.read(pushServiceProvider);
    final permission = await service.requestPermission();
    if (permission == PushPermission.denied) return PushEnableOutcome.denied;
    if (permission != PushPermission.granted) return PushEnableOutcome.failed;
    if (!current()) return PushEnableOutcome.failed;
    try {
      await _patch(uid, doc, {
        'pushEnabled': true,
        DeviceRegistry.pushAfterSignIn: FieldValue.delete(),
      });
    } catch (e) {
      debugPrint('push enable failed: $e');
      return PushEnableOutcome.failed;
    }
    final token = await service.mintToken();
    if (token == null) {
      try {
        if (current()) await doc.update({'pushEnabled': false});
      } catch (e) {
        debugPrint('push enable rollback failed: $e');
      }
      return PushEnableOutcome.noRegistration;
    }
    try {
      // A disable or a sign-out racing this mint must win.
      return await _storeToken(doc, token, current)
          ? PushEnableOutcome.enabled
          : PushEnableOutcome.failed;
    } catch (e) {
      debugPrint('push enable failed: $e');
      _tryLater(uid, e);
      return PushEnableOutcome.failed;
    }
  }

  /// The toggle's OFF — for the active account only. Never deleteToken():
  /// the browser token may be serving another account signed in here. The
  /// intent is written false, not deleted — an absent flag means "before
  /// the flag existed" and would read the next stray token as consent.
  Future<void> disableThisDevice() async {
    final uid = ref.read(authControllerProvider).user?.uid;
    final doc = _ownDoc(uid ?? '');
    if (uid == null || doc == null) return;
    _forgetTries(uid);
    try {
      await doc.update({
        'pushEnabled': false,
        DeviceRegistry.pushAfterSignIn: FieldValue.delete(),
        'fcmToken': FieldValue.delete(),
        'fcmTokenAtMs': FieldValue.delete(),
      });
    } catch (e) {
      debugPrint('push disable failed: $e');
    }
  }

  /// The self-heal, cheap enough to run on every wake: while this account's
  /// intent here is ON, make sure the doc carries a live token in today's
  /// language — including a token the send trigger PRUNED as dead, which is
  /// re-minted silently while the toggle (rendering intent) never moves.
  /// `pushEnabled: false`, and a doc with neither flag nor token, are the
  /// OFF state — not a bug to fix. A doc from before the flag (token, no
  /// flag) counts as ON and gets the explicit flag stamped on this first
  /// touch.
  ///
  /// Launch, resume, a uid flip and onTokenRefresh can all ask in the same
  /// breath: one pass at a time, and a burst that arrived mid-pass (an
  /// account switch under a slow mint) earns exactly one fresh pass against
  /// the new state. getToken answering null is a quiet give-up until the
  /// next wake — re-asking a browser that just said no is how loops start.
  ///
  /// For the open account, or for [account]: one whose sign-out failed can
  /// still be signed in here while another one is open.
  ///
  /// [missing]: the entry is known to say "on" without a token. A read can still
  /// answer with an older copy, so only [_storeToken] looks.
  ///
  /// A venue tablet never gets a token, whatever its entry says.
  Future<void> maintain([String? account, bool missing = false]) async {
    final uid = account ?? ref.read(authControllerProvider).user?.uid;
    if (uid == null) return;
    _forgetTries(uid);
    await _maintain(uid, missing);
  }

  /// The entry has come to say "on" without a token ([PushTokenState.missing]).
  /// The switch in Settings writes that, too, and then sees to the token itself.
  Future<void> tokenMissing(String uid) async {
    if (_enabling[uid]?.call() ?? false) return;
    await maintain(uid, true);
  }

  /// The notifications of an account came back after a sign-out that failed
  /// ([DeviceRegistry.onPushRestored]). The entry of the open account is watched
  /// ([tokenMissing]), the others are not.
  Future<void> restored(String uid) async {
    if (ref.read(authControllerProvider).user?.uid != uid) {
      await maintain(uid, true);
    }
  }

  Future<void> _maintain(String uid, bool missing) async {
    _toMaintain[uid] = missing || (_toMaintain[uid] ?? false);
    if (_maintaining) return;
    _maintaining = true;
    try {
      while (_toMaintain.isNotEmpty) {
        final next = _toMaintain.keys.first;
        await _maintainOnce(next, missing: _toMaintain.remove(next)!);
      }
    } finally {
      _maintaining = false;
    }
  }

  bool _maintaining = false;

  /// The accounts that wait for a pass, and whether their token is known to be
  /// missing.
  final _toMaintain = <String, bool>{};

  Future<void> _maintainOnce(String uid, {required bool missing}) async {
    try {
      if (ref.read(pushDeviceIsVenueProvider)) return;
      final doc = _ownDoc(uid);
      if (doc == null) return;
      final current = _sameSession(uid);
      final data = missing ? null : (await doc.get()).data();
      final stored = data?['fcmToken'] as String?;
      final intent = data?['pushEnabled'] as bool?;
      if (!missing &&
          (data?['revoked'] == true || !(intent ?? stored != null))) {
        return;
      }
      final service = ref.read(pushServiceProvider);
      if (await service.permission() != PushPermission.granted) return;
      final token = await service.getToken();
      if (token == null) return;
      if (stored == token &&
          data?['locale'] == _localeCode() &&
          intent != null) {
        return;
      }
      try {
        await _storeToken(doc, token, current);
        _forgetTries(uid);
      } catch (e) {
        _tryLater(uid, e);
        rethrow;
      }
    } catch (e) {
      debugPrint('push token maintenance failed: $e');
    }
  }

  /// After that the next start or return to the front has to do it.
  static const _pauses = [
    Duration(seconds: 2),
    Duration(seconds: 10),
    Duration(minutes: 1),
  ];

  /// How often a token was tried again for an account, and the next time.
  final _tries = <String, ({int count, Timer next})>{};

  /// A token that was not stored because of the connection leaves the entry as
  /// it is, so nothing else would start another request.
  void _tryLater(String uid, Object error) {
    final count = _tries[uid]?.count ?? 0;
    if (!isConnectionTrouble(error) || count == _pauses.length) return;
    _tries[uid]?.next.cancel();
    _tries[uid] = (
      count: count + 1,
      next: Timer(_pauses[count], () => unawaited(_maintain(uid, true))),
    );
  }

  void _forgetTries(String uid) => _tries.remove(uid)?.next.cancel();

  void dispose() {
    for (final uid in [..._tries.keys]) {
      _forgetTries(uid);
    }
  }

  /// The settings page's "Send test notification": one REAL push through the
  /// whole pipeline (callable → FCM → this very device) — with the repair
  /// loop that keeps the toggle honest. FCM rejecting the stored token does
  /// NOT flip anything off under the artist: the stale registration is
  /// thrown away, a fresh one minted and stored ([onRepair] fires so the
  /// page can narrate it), and the send retried once. Only when the FRESH
  /// token is rejected too does this device get switched off — deliberately,
  /// with [TestPushOutcome.unreachable] carrying the why.
  Future<TestPushOutcome> testThisDevice({void Function()? onRepair}) async {
    final first = await _callTest();
    if (first == _TestCallResult.sent) return TestPushOutcome.sent;
    if (first == _TestCallResult.failed) return TestPushOutcome.failed;

    // no-token / dead-token: the registration this account holds is unusable.
    onRepair?.call();
    if (first == _TestCallResult.deadToken) {
      // getToken() would hand the cached corpse straight back — only a
      // delete makes the SDK mint a new registration.
      await ref.read(pushServiceProvider).deleteToken();
    }
    final repaired = await enableThisDevice();
    if (repaired == PushEnableOutcome.noRegistration) {
      // Even a fresh registration was refused: push is broken at the
      // browser/OS level, and the enable already rolled the intent back
      // off — the same honest verdict as a fresh token FCM rejects.
      return TestPushOutcome.unreachable;
    }
    if (repaired != PushEnableOutcome.enabled) return TestPushOutcome.failed;
    return switch (await _callTest()) {
      _TestCallResult.sent => TestPushOutcome.sent,
      _TestCallResult.failed => TestPushOutcome.failed,
      // A brand-new registration rejected as well: push is broken at the
      // browser/OS level. Read the toggle off honestly instead of looping.
      _TestCallResult.noToken || _TestCallResult.deadToken => await _giveUp(),
    };
  }

  Future<TestPushOutcome> _giveUp() async {
    await disableThisDevice();
    return TestPushOutcome.unreachable;
  }

  /// One sendTestPush call, through [callCallable] like every callable in
  /// the app (the functions SDK's call() minted a second FCM installation
  /// per invocation on web and murdered the very token under test — the
  /// invoker's doc has the full story; this button is where it was caught).
  Future<_TestCallResult> _callTest() async {
    final functions = ref.read(functionsProvider);
    if (functions == null) return _TestCallResult.failed;
    try {
      final map = await callCallable(functions, 'sendTestPush', {
        'deviceId': ref.read(deviceIdProvider),
      });
      if (map['sent'] == true) return _TestCallResult.sent;
      return switch (map['reason']) {
        'no-token' => _TestCallResult.noToken,
        'dead-token' => _TestCallResult.deadToken,
        _ => _TestCallResult.failed,
      };
    } catch (e) {
      debugPrint('test push failed: $e');
      return _TestCallResult.failed;
    }
  }

  /// Writes [token] into this device's entry if the notifications are on there
  /// now. A token can take seconds to come: meanwhile they may have been
  /// switched off, the account may have been signed out in another tab of this
  /// browser, or this device from another one. So it looks and writes in one
  /// step, and only while [current] agrees ([_sameSession]). Returns whether the
  /// token is there.
  Future<bool> _storeToken(
    DocumentReference<Map<String, dynamic>> doc,
    String token,
    bool Function() current,
  ) =>
      transact(doc.firestore, [doc], (tx, docs) {
        final data = docs.single.data();
        final intent = data?['pushEnabled'] as bool?;
        if (data == null ||
            data['revoked'] == true ||
            !(intent ?? data['fcmToken'] != null)) {
          return false;
        }
        if (intent != null &&
            data['fcmToken'] == token &&
            data['locale'] == _localeCode()) {
          return true;
        }
        tx.update(doc, {
          'fcmToken': token,
          'fcmTokenAtMs': DateTime.now().millisecondsSinceEpoch,
          'locale': _localeCode(),
          if (intent == null) 'pushEnabled': true,
        });
        return true;
      }, wanted: current, attempts: 5);

  Future<void> _patch(
    String uid,
    DocumentReference<Map<String, dynamic>> doc,
    Map<String, dynamic> patch,
  ) async {
    try {
      await doc.update(patch);
    } on FirebaseException {
      // No doc to update — registration hasn't landed yet (fresh sign-in,
      // boot race). Register through the ONE writer that knows the create
      // shape, then try once more; DeviceSessionGuard's touch() fallback,
      // same reasoning. A registration that refuses rethrows: the callers
      // owe the artist "failed", not a toggle that claims what never landed.
      if (!await ref.read(deviceRegistryProvider).registerThisDevice(uid)) {
        rethrow;
      }
      await doc.update(patch);
    }
  }

  /// Tells from now on whether the account is still signed in here with the
  /// session it has now, and is not being signed out. A sign-out closes the
  /// account's connection, and an iPhone app can end when a closed one is used.
  bool Function() _sameSession(String uid) {
    AccountSession? session() =>
        ref.read(accountSessionsProvider).sessionFor(uid);
    final now = session();
    return () =>
        !ref.read(leavingAccountsProvider).contains(uid) &&
        identical(session(), now) &&
        _ownDoc(uid) != null;
  }
}

