import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import '../../domain/device_kind.dart';
import 'transact.dart';

/// One device signed into a cloud account, as `users/{uid}/devices/{id}`.
///
/// The app owns the descriptive fields (name, platform, model, timestamps);
/// `revoked` is function-owned — rules reject any client write that touches
/// it, so a revoked device cannot launder itself back to trusted. [isCurrent]
/// is not stored: it's this device's id compared with the doc's, decided at
/// read time.
class DeviceInfo {
  const DeviceInfo({
    required this.id,
    required this.name,
    required this.platform,
    this.model,
    this.createdAtMs = 0,
    this.lastSeenAtMs = 0,
    this.revoked = false,
    this.signedOut = false,
    this.pushEnabled,
    this.fcmToken,
    this.fcmTokenAtMs,
    this.isCurrent = false,
    this.kind,
    this.canScan = false,
    this.stripeKeyTransfer,
    this.stripeKeyBands = const {},
    this.stripeKeyHints = const {},
  });

  final String id;
  final String name;

  /// 'ios' | 'android' | 'macos' | 'web' | 'unknown'.
  final String platform;
  final String? model;
  final int createdAtMs;
  final int lastSeenAtMs;
  final bool revoked;

  /// The device's own word that the account was signed out there
  /// ([DeviceRegistry.leave]). It takes the device out of the list and proves
  /// nothing: only [revoked] keeps a device out.
  final bool signedOut;

  /// Whether the artist wants pushes HERE for this account — intent, owned
  /// by the settings toggle alone, and it outlives a sign-out. Null on docs
  /// from before the field existed: readers infer those from [fcmToken]
  /// presence, and the first self-heal stamps the explicit value (see
  /// PushRegistration).
  final bool? pushEnabled;

  /// This device's push registration — capability, not intent: the send
  /// trigger and the revocation paths delete a dead one server-side, and
  /// the self-heal re-mints it for as long as [pushEnabled] holds.
  final String? fcmToken;

  /// When [fcmToken] last landed — the settings page's "registered since".
  final int? fcmTokenAtMs;
  final bool isCurrent;

  /// What the device is ([DeviceKind.name]). Null on entries from before the
  /// field existed.
  final String? kind;

  /// The bands whose Stripe key is on that device, and for each of them the
  /// last four characters of the key THERE, which need not be the key the
  /// band is connected with.
  final Set<String> stripeKeyBands;
  final Map<String, String> stripeKeyHints;

  bool get isVenue => kind == 'venue';

  /// Whether live.tips can scan a code there, by that device's own word.
  final bool canScan;

  /// The last key transfer that ended with the key saved there.
  final String? stripeKeyTransfer;

  /// A revoked device never counts, whatever its entry still says.
  bool hasStripeKey(String bandId) =>
      !revoked && stripeKeyBands.contains(bandId);

  factory DeviceInfo.fromJson(
    String id,
    Map<String, dynamic> json, {
    bool isCurrent = false,
  }) =>
      DeviceInfo(
        id: id,
        name: (json['name'] as String?) ?? '',
        platform: (json['platform'] as String?) ?? 'unknown',
        model: json['model'] as String?,
        createdAtMs: (json['createdAtMs'] as num?)?.toInt() ?? 0,
        lastSeenAtMs: (json['lastSeenAtMs'] as num?)?.toInt() ?? 0,
        revoked: json['revoked'] == true,
        signedOut: json['signedOut'] == true,
        pushEnabled: json['pushEnabled'] as bool?,
        fcmToken: json['fcmToken'] as String?,
        fcmTokenAtMs: (json['fcmTokenAtMs'] as num?)?.toInt(),
        isCurrent: isCurrent,
        kind: json['kind'] as String?,
        canScan: json['canScan'] == true,
        stripeKeyTransfer: json['stripeKeyTransfer'] as String?,
        stripeKeyBands: {
          for (final id in json['stripeKeyBands'] as List? ?? const [])
            if (id is String) id,
        },
        stripeKeyHints: {
          for (final e in (json['stripeKeyHints'] as Map? ?? const {}).entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
        },
      );

  /// The doc as the app writes it. `revoked` is included only on CREATE (the
  /// rules demand `revoked == false` there and forbid changing it after) —
  /// see [DeviceRegistry.registerThisDevice].
  Map<String, dynamic> toJson() => {
        'name': name,
        'platform': platform,
        if (model != null) 'model': model,
        'createdAtMs': createdAtMs,
        'lastSeenAtMs': lastSeenAtMs,
        'revoked': revoked,
      };

  DeviceInfo copyWith({bool? isCurrent}) => DeviceInfo(
        id: id,
        name: name,
        platform: platform,
        model: model,
        createdAtMs: createdAtMs,
        lastSeenAtMs: lastSeenAtMs,
        revoked: revoked,
        signedOut: signedOut,
        pushEnabled: pushEnabled,
        fcmToken: fcmToken,
        fcmTokenAtMs: fcmTokenAtMs,
        isCurrent: isCurrent ?? this.isCurrent,
        kind: kind,
        canScan: canScan,
        stripeKeyTransfer: stripeKeyTransfer,
        stripeKeyBands: stripeKeyBands,
        stripeKeyHints: stripeKeyHints,
      );
}

/// What this device calls itself in somebody's device list.
class DeviceDescription {
  const DeviceDescription({
    required this.name,
    required this.platform,
    this.model,
  });

  final String name;
  final String platform;
  final String? model;
}

/// Reads the human name of THIS device — "Nikita's iPhone", "MacBook Pro",
/// "Chrome on macOS". Every platform channel is best-effort: a plugin that
/// isn't there (tests, an unsupported build) falls back to the platform name
/// rather than failing the sign-in that asked for it.
Future<DeviceDescription> describeThisDevice([DeviceInfoPlugin? plugin]) async {
  final info = plugin ?? DeviceInfoPlugin();
  try {
    if (kIsWeb) {
      final web = await info.webBrowserInfo;
      return DeviceDescription(
        name: webDeviceName(web.browserName.name, web.platform ?? ''),
        platform: 'web',
        model: web.userAgent,
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        final ios = await info.iosInfo;
        // iOS 16+ hands out the generic model name unless the app carries the
        // user-assigned-device-name entitlement — either way it reads fine.
        return DeviceDescription(
          name: ios.name.isNotEmpty ? ios.name : ios.model,
          platform: 'ios',
          model: ios.utsname.machine,
        );
      case TargetPlatform.macOS:
        final mac = await info.macOsInfo;
        return DeviceDescription(
          name: mac.computerName.isNotEmpty ? mac.computerName : 'Mac',
          platform: 'macos',
          model: mac.model,
        );
      case TargetPlatform.android:
        final android = await info.androidInfo;
        final brand = android.manufacturer.trim();
        final model = android.model.trim();
        final name = [
          if (brand.isNotEmpty) '${brand[0].toUpperCase()}${brand.substring(1)}',
          if (model.isNotEmpty) model,
        ].join(' ').trim();
        return DeviceDescription(
          name: name.isEmpty ? 'Android device' : name,
          platform: 'android',
          model: model.isEmpty ? null : model,
        );
      default:
        return DeviceDescription(
          name: defaultTargetPlatform.name,
          platform: defaultTargetPlatform.name.toLowerCase(),
        );
    }
  } catch (e) {
    debugPrint('device description unavailable: $e');
    return DeviceDescription(
      name: kIsWeb ? 'Browser' : defaultTargetPlatform.name,
      platform: kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase(),
    );
  }
}

/// "Chrome on Android". [platform] is the browser's own `navigator.platform`,
/// which says "Linux" on an Android phone and "MacIntel" on an iPad;
/// [defaultTargetPlatform] knows better.
@visibleForTesting
String webDeviceName(String browser, String platform) {
  final os = _webOsName(platform);
  final pretty = browser.isEmpty
      ? 'Browser'
      : '${browser[0].toUpperCase()}${browser.substring(1)}';
  return os == null ? pretty : '$pretty on $os';
}

String? _webOsName(String platform) {
  final p = platform.toLowerCase();
  if (p.contains('ipad') ||
      p.contains('mac') && defaultTargetPlatform == TargetPlatform.iOS) {
    return 'iPad';
  }
  if (p.contains('linux') &&
      defaultTargetPlatform == TargetPlatform.android) {
    return 'Android';
  }
  if (p.contains('mac')) return 'macOS';
  if (p.contains('win')) return 'Windows';
  if (p.contains('linux')) return 'Linux';
  if (p.contains('iphone')) return 'iOS';
  if (p.contains('android')) return 'Android';
  return null;
}

/// What became of an attempt to write this device's entry
/// ([DeviceRegistry.register]).
enum DeviceEntry {
  /// The entry is on the server.
  written,

  /// The server or the network refused, or the account is being signed out here.
  /// Worth another try.
  refused,

  /// The account was deleted: nothing to be written, now or later.
  accountGone,

  /// There is no database of this account yet, or none on this platform. A new
  /// registry comes with it.
  noDatabase,
}

/// The account's device list, `users/{uid}/devices`. Constructed with a null
/// [FirebaseFirestore] wherever Firebase isn't (local mode, Windows/Linux,
/// tests) — then every call is a no-op and every stream is empty, so the
/// callers need no platform branches.
class DeviceRegistry {
  DeviceRegistry({
    required FirebaseFirestore? db,
    required this.deviceId,
    this.kind,
    this.canScan = false,
    Future<DeviceDescription> Function()? describe,
    this.accountExists,
    this.leaving,
    this.onReturn,
  })  : _db = db,
        _describe = describe ?? describeThisDevice;

  final FirebaseFirestore? _db;

  /// This device's stable id (`LocalStore.deviceId()`).
  final String deviceId;

  /// What this device is ([DeviceKind.name]), so that the artist's other
  /// devices can refuse to send a key to a venue's tablet.
  final String? kind;

  /// Whether this device can scan a code, so that the artist's other devices
  /// know which of the two has to show it.
  final bool canScan;

  final Future<DeviceDescription> Function() _describe;

  /// See [fetchAccountStanding]. Asked before this device's entry is created: a
  /// missing entry can mean that the account was deleted on another device.
  final Future<bool?> Function(String uid)? accountExists;

  /// Whether the account is being signed out on this device right now.
  final bool Function(String uid)? leaving;

  bool _leaving(String uid) => leaving?.call(uid) ?? false;

  /// Called when [register] has brought a device back that was signed out
  /// ([leave]), which is when its notifications can come back, too.
  final void Function(String uid)? onReturn;

  /// The creation of this device's entry that is under way.
  Future<void>? _creating;

  CollectionReference<Map<String, dynamic>>? _devices(String uid) =>
      _db?.collection('users/$uid/devices');

  /// Writes (or freshens) THIS device's doc under [uid]. `revoked: false` is
  /// only ever sent on the create path: the rules demand it there and forbid
  /// it changing later, so an update that merged it in would be rejected —
  /// and would be a revocation-laundering hole if it weren't.
  ///
  /// Several places register at the same moment after a sign-in, so the entry
  /// is created in a transaction: a late creation must not replace an entry
  /// that has its push token or its key fields by now. It also never waits for
  /// a network to write at some later time.
  ///
  /// It brings a device that was signed out ([leave]) back into the list, so it
  /// writes nothing while the account is being signed out here.
  Future<DeviceEntry> register(String uid) async {
    final devices = _devices(uid);
    if (devices == null) return DeviceEntry.noDatabase;
    final ref = devices.doc(deviceId);
    final description = await _describe();
    final now = DateTime.now().millisecondsSinceEpoch;
    final entry = {
      'name': description.name,
      'platform': description.platform,
      if (description.model != null) 'model': description.model,
      'kind': ?kind,
      'canScan': canScan,
      'lastSeenAtMs': now,
    };
    try {
      final existing = await ref.get();
      // Firestore sends the writes of a device in their order: one from before
      // the sign-out cannot undo the mark of [leave].
      if (_leaving(uid)) return DeviceEntry.refused;
      if (existing.exists) {
        await ref.update({...entry, 'signedOut': FieldValue.delete()});
        if (existing.data()?['signedOut'] == true) onReturn?.call(uid);
        return DeviceEntry.written;
      }
      if (await accountExists?.call(uid) == false) {
        return DeviceEntry.accountGone;
      }
      var returned = false;
      final creating = transact<void>(_db!, [ref], (tx, docs) {
        returned = docs.single.data()?['signedOut'] == true;
        if (docs.single.exists) {
          tx.update(ref, {...entry, 'signedOut': FieldValue.delete()});
        } else {
          tx.set(ref, {...entry, 'createdAtMs': now, 'revoked': false});
        }
        // Asked at every attempt: the mark of [leave] causes another one.
      }, wanted: () => !_leaving(uid), attempts: 5);
      _creating = creating.then((_) {}, onError: (_) {});
      await creating;
      if (returned) onReturn?.call(uid);
      return DeviceEntry.written;
    } catch (e) {
      // Offline, or a session revoked out from under us. The guard tries
      // again; nothing in the app blocks on this.
      debugPrint('device registration failed: $e');
      return DeviceEntry.refused;
    }
  }

  /// [register], for callers that only need to know whether the entry is there.
  Future<bool> registerThisDevice(String uid) async =>
      await register(uid) == DeviceEntry.written;

  /// Says that the account was signed out here, which takes this device out of
  /// the list on the artist's other devices. The next [register] brings it back.
  /// [leaving] has to hold by now. Throws when the server takes no update.
  ///
  /// The push token goes, too, so nothing is sent here any more. The artist's
  /// choice (`pushEnabled`) stays for the next sign-in ([onReturn]), except on a
  /// venue's tablet, which keeps nothing of anybody. The keys are removed with
  /// the sign-out: the other devices must not be told that this one still has
  /// them.
  Future<void> leave(String uid) async {
    final entry = _devices(uid)?.doc(deviceId);
    if (entry == null) return;
    Future<void> mark() async {
      final venue = kind == DeviceKind.venue.name;
      final onByToken = !venue && await _onByTokenAlone(entry);
      // The read may have taken longer than the sign-out.
      if (!_leaving(uid)) return;
      await entry.update({
        'signedOut': true,
        if (venue) 'pushEnabled': false,
        if (onByToken) 'pushEnabled': true,
        'fcmToken': FieldValue.delete(),
        'fcmTokenAtMs': FieldValue.delete(),
        ...stripeKeyFields(const {}),
      });
    }

    try {
      await mark();
    } on FirebaseException {
      // There is no entry yet, but a sign-in of a moment ago is creating it.
      final creating = _creating;
      if (creating == null) rethrow;
      await creating;
      await mark();
    }
  }

  /// Whether the notifications are on in an entry from before `pushEnabled`,
  /// where the token is the only record of the choice. The cache answers at
  /// once and knows what this device wrote. What it does not have, the server
  /// is asked for.
  Future<bool> _onByTokenAlone(
      DocumentReference<Map<String, dynamic>> entry) async {
    for (final source in [Source.cache, Source.server]) {
      try {
        final data = (await entry.get(GetOptions(source: source))).data();
        if (data != null) {
          return data['pushEnabled'] == null && data['fcmToken'] != null;
        }
      } on FirebaseException catch (e) {
        debugPrint('device entry not read (${source.name}): $e');
      }
    }
    return false;
  }

  /// Brings this device back into the list of an account that is still signed in
  /// here although the entry says otherwise: the sign-out failed, the artist
  /// signed in again during it, or the app was closed in the middle of it.
  Future<void> undoLeave(String uid) async {
    try {
      final entry = await _devices(uid)?.doc(deviceId).get();
      if (entry?.data()?['signedOut'] == true) await register(uid);
    } catch (e) {
      // [DeviceSessionGuard] tries again.
      debugPrint('device entry not read: $e');
    }
  }

  /// The entry's fields for [tails], band id to the last four characters of
  /// this device's key for it.
  static Map<String, dynamic> stripeKeyFields(Map<String, String> tails) => {
        'stripeKeyBands': tails.keys.toList(),
        'stripeKeyHints': tails,
      };

  /// Says for which bands this device has a Stripe key: the whole truth each
  /// time, so that an entry that missed one change is right after the next.
  /// [transfer] is the key transfer one of them came with just now: the device
  /// that sent it waits for that id.
  Future<void> publishStripeKeys(String uid, Map<String, String> tails,
      {String? transfer}) async {
    final devices = _devices(uid);
    if (devices == null) return;
    try {
      await devices.doc(deviceId).update({
        ...stripeKeyFields(tails),
        'stripeKeyTransfer': ?transfer,
      });
    } catch (e) {
      debugPrint('stripe key entry not written: $e');
    }
  }

  /// Bumps `lastSeenAtMs` — the heartbeat behind an honest "last seen".
  /// A doc that is missing (registration never landed, or the doc was
  /// deleted server-side) is re-registered through [registerThisDevice] —
  /// the only writer that knows to stamp `revoked: false` — instead of
  /// letting `update()` fail silently forever. The rules answer
  /// `permission-denied` for a missing doc, and for much else: whether it is
  /// missing, [registerThisDevice] looks itself.
  ///
  /// Whether the server took the update. It takes none while the account is
  /// being deleted (firestore.rules).
  Future<bool> touch(String uid) async {
    final devices = _devices(uid);
    if (devices == null) return false;
    final ref = devices.doc(deviceId);
    try {
      await ref.update({
        'lastSeenAtMs': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    } catch (e) {
      debugPrint('device touch failed: $e');
      if (e is FirebaseException &&
          (e.code == 'not-found' || e.code == 'permission-denied')) {
        await registerThisDevice(uid);
      }
      return false;
    }
  }

  /// Every device on the account that is still ON the account, newest-seen
  /// first, this device flagged. One that was signed out there itself is not,
  /// and its doc stays for its next sign-in.
  ///
  /// A revoked device's doc STAYS (it is the tombstone that device reads to
  /// sign itself out, and deleting it would let an offline one re-register as
  /// trusted) — but its row goes (#35). The list is where the artist reads
  /// "who can see my tips and my keys", and a headstone for every phone they
  /// ever sold makes that answer harder to read, not more honest. The one
  /// exception is THIS device: if it is revoked and the guard has not signed
  /// it out yet, hiding the row the artist is sitting on would be the lie.
  Stream<List<DeviceInfo>> watchDevices(String uid) {
    final devices = _devices(uid);
    if (devices == null) return Stream.value(const []);
    return devices.snapshots().map(_list);
  }

  /// The same list, asked for now. Offline it is what this device remembers.
  Future<List<DeviceInfo>> listDevices(String uid) async {
    final devices = _devices(uid);
    return devices == null ? const [] : _list(await devices.get());
  }

  List<DeviceInfo> _list(QuerySnapshot<Map<String, dynamic>> snap) => snap.docs
      .map((d) =>
          DeviceInfo.fromJson(d.id, d.data(), isCurrent: d.id == deviceId))
      .where((device) =>
          !(device.revoked || device.signedOut) || device.isCurrent)
      .toList()
    ..sort((a, b) {
      // This device pins to the top; the rest by recency.
      if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
      return b.lastSeenAtMs.compareTo(a.lastSeenAtMs);
    });

  /// True once the SERVER says that THIS device's doc is revoked — the
  /// cooperative signal the app honours by signing itself out. The cache does
  /// not count: "Add device" may have let this device in again since. A doc
  /// that was never created reads as "not revoked".
  ///
  /// Null when the server refuses to show the doc. "Sign out everywhere else"
  /// ends the session, so this can be all a signed-out device gets to see, but
  /// it proves nothing: it is the moment to ask ([fetchAccountStanding]). The
  /// stream says nothing more after that.
  Stream<bool?> watchOwnRevocation(String uid, String deviceId) {
    final db = _db;
    if (db == null) return Stream.value(false);
    return db
        .doc('users/$uid/devices/$deviceId')
        // Otherwise the server's word is not reported when it agrees with the
        // cache.
        .snapshots(includeMetadataChanges: true)
        .map<bool?>((snap) =>
            !snap.metadata.isFromCache && snap.data()?['revoked'] == true)
        .transform(StreamTransformer.fromHandlers(
      handleError: (e, _, sink) {
        debugPrint('revocation watch failed: $e');
        if (e is FirebaseException && e.code == 'permission-denied') {
          sink.add(null);
        }
      },
    ));
  }

  /// Whether the SERVER has no entry for this device. The deletion of the
  /// account takes the entry with it, so this is the moment to ask whether the
  /// account still exists. It proves nothing by itself: a device that has just
  /// signed in has no entry either.
  Stream<bool> watchOwnEntryMissing(String uid) {
    final devices = _devices(uid);
    if (devices == null) return Stream.value(false);
    return devices
        .doc(deviceId)
        .snapshots()
        // The cache does not know what is absent.
        .where((snap) => snap.exists || !snap.metadata.isFromCache)
        .map((snap) => !snap.exists)
        .handleError((Object e) {
      debugPrint('device entry watch failed: $e');
    });
  }
}
