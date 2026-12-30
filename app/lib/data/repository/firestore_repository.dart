import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../core/legal.dart';
import '../../domain/app_settings.dart';
import '../../domain/band_account.dart';
import '../../domain/band_settings.dart';
import '../../domain/live_session.dart';
import '../../domain/relay_jar.dart';
import '../../domain/stage_look.dart';
import '../../domain/stopped_set.dart';
import '../../domain/stripe_connection.dart';
import '../../domain/tip.dart';
import '../../domain/tip_jar.dart';
import '../firebase/lasting_listeners.dart';
import '../firebase/transact.dart';
import '../local_store.dart';
import '../relay/relay_client.dart' show CallableInvoker;
import '../secure_store.dart';
import '../stripe/band_tip_reader.dart';
import '../stripe/stripe_client.dart';
import '../stripe/stripe_custody.dart';
import 'account_data_repository.dart';

/// Whether [snap], a read of users/{uid}, proves that the server has an
/// acceptance of the current terms. One that is still on its way there does
/// not count.
bool provesTermsAccepted(DocumentSnapshot<Map<String, dynamic>> snap) {
  final accepted = snap.data()?['termsAcceptance'];
  return !snap.metadata.hasPendingWrites &&
      accepted is Map &&
      isCurrentTermsVersion(accepted['version']);
}

/// A signed-in account's bands, served from `users/{uid}/**` in Firestore
/// under the same contract as [LocalStoreRepository].
///
/// The contract's synchronous reads are the crux: cloud_firestore has none,
/// so every non-secret read is served from in-memory mirrors fed by snapshot
/// listeners. Offline persistence (on by default) makes the first snapshot
/// after a restart arrive from cache immediately, so the mirrors are warm by
/// the time anything meaningful reads them. Three mirror rules keep the
/// contract honest:
///
/// * Writes update the mirror BEFORE the network ack — a sync read-back
///   right after a write must see the new value, exactly like prefs. The
///   listener echo (which on a real client includes latency-compensated
///   local writes) then confirms it.
/// * [onChanged] fires on every snapshot that updated a mirror — the wiring
///   layer's cue to re-read, which is how another device's edits reach the
///   UI.
/// * A cache snapshot proves what EXISTS, never what doesn't: an offline
///   boot with a cold cache (or a disabled one — venue mode turns
///   persistence off) raises an EMPTY from-cache snapshot first, and
///   believing it once seeded a junk band over an artist's real ones.
///   Emptiness is only ever the server's word — [isWarm] and
///   [accountHasData] both wait for it.
///
/// The Stripe key is NOT a synced secret. It lives in this device's own key
/// store and never travels through here. A band that has not moved yet is the
/// exception: its key is on the server ([StripeConnection.onDevices] is
/// false), and this device has none. `secrets/v1.stripeKey` is only ever READ,
/// for an account whose key the server has not sealed yet.
///
/// Nothing the server says removes a key from this device. A missing
/// connection, a tombstone or somebody else's disconnect only change what the
/// app shows; the key goes when the artist signs out, disconnects here, or
/// presses "Remove".
///
/// The relay secret stays keychain-first: the keychain is the fast path and the only
/// store trusted while offline-and-signed-out, and the `secrets/v1` doc is
/// the sync channel behind it. A remote secrets snapshot is written through
/// to the keychain under the SAME key names the local profile uses, so the
/// keychain doubles as the cloud profile's cache and everything downstream
/// of [SecureStore] keeps working unchanged. Deletions travel too: a
/// disconnect stamps a tombstone next to the deleted field, and a snapshot
/// carrying one clears the keychain entry — a revocation must revoke on
/// every device, not just the one that tapped the button.
///
/// The active-session crash snapshot and the relay-link-replaced notice
/// delegate to [LocalStore] verbatim: both are device-local by contract —
/// two devices' in-flight sessions must never overwrite each other.
class FirestoreRepository implements AccountDataRepository {
  FirestoreRepository({
    required this.uid,
    required FirebaseFirestore db,
    required LocalStore local,
    required SecureStore Function() resolveSecure,
    CallableInvoker? invoke,
    this.onChanged,
  })  : _db = db,
        _invoke = invoke,
        _local = local,
        _resolveSecure = resolveSecure {
    // includeMetadataChanges, because the server's word can be just that: when
    // it agrees with an empty cache, only `isFromCache` changes. A default
    // listen never delivers that, and the mirror would stay cold for ever.
    _bandsSub = _listeners
        .keep(() => _bandsCol.snapshots(includeMetadataChanges: true))
        .listen(_onBandsSnapshot, onError: (_) => _bandsLost = true);
    // includeMetadataChanges, or a choice made after an offline start is stuck:
    // when the server only confirms what the cache already showed, the SDK
    // keeps that to itself, and [_lookSettled] would wait for it forever.
    _settingsSub = _listeners
        .keep(() => _settingsCol.snapshots(includeMetadataChanges: true))
        .listen(_onSettingsSnapshot, onError: _ignore);
  }

  final String uid;
  final FirebaseFirestore _db;
  final LocalStore _local;
  final SecureStore Function() _resolveSecure;

  /// The server's Stripe callables, signed as [uid]. Null in a build without
  /// Firebase Functions: disconnecting then fails politely.
  final CallableInvoker? _invoke;

  /// Fired after every remote snapshot that changed a mirror.
  final void Function()? onChanged;

  // Keychain resolved lazily, like the local profile: consumers that never
  // touch a secret must work without a keychain wired up at all.
  SecureStore? _secureCache;
  SecureStore get _secure => _secureCache ??= _resolveSecure();

  final _listeners = LastingListeners();

  /// The account has a new session here: whatever the server refused is heard
  /// again.
  void listenAgain() => _listeners.again();

  // --- Mirrors. Presence of a subscription (not of a mirror entry) marks a
  // --- lazy listener as started; a wipe can drop the mirror entry while the
  // --- listener stays alive to deliver the post-delete emptiness.
  final Map<String, _BandMirror> _bands = {};
  final Map<String, _SecretsMirror> _secrets = {};
  final Map<String, List<LiveSession>> _sessions = {};

  /// The tips of sessions whose archive doc was never finalized, read back
  /// from `sessions/{id}/tips` — bandId → sessionId → tips. See
  /// [_ensureSessionTipsListener]: without it a set that ended without a
  /// clean stop reads as 0 tips, €0, with every one of its tips sitting one
  /// level below the doc that says so.
  final Map<String, Map<String, List<Tip>>> _sessionTips = {};
  final Map<String, List<Tip>> _relayTips = {};

  /// The settings documents as this device knows them: `app`, which every app
  /// reads and replaces, and `stageLook`, which only newer apps write. The
  /// look's names are already applied to [_settings].
  AppSettings? _settings;
  StageLook _look = const StageLook();

  // One-way, per document: it was seen, or the server said it does not exist.
  bool _appSettled = false;
  bool _lookSettled = false;

  /// Whether the last settings snapshot came from the server.
  bool _settingsFromServer = false;
  Completer<void>? _confirmation;

  /// The documents of the last snapshot, to tell a new one from a mere
  /// confirmation.
  String? _settingsSeen;

  /// A change made before both documents had settled. Until then nobody knows
  /// what a write would erase, so it waits here and is saved when they have.
  late HeldSettings? _heldSettings = _heldCopy;

  /// The same change on the device, so that it survives closing the app. It
  /// stays until the server has the change.
  late HeldSettings? _heldCopy = _local.readHeldSettings(uid);

  /// Flipped by the first bands snapshot that can be BELIEVED: any server
  /// snapshot, or a cache snapshot that actually carries bands. The empty
  /// from-cache snapshot an offline boot raises first flips nothing — until
  /// the server speaks, the empty mirror means "I don't know yet", and every
  /// caller that would otherwise read it as "this account has no bands"
  /// must hold off.
  ///
  /// One-way, and it means exactly one thing: the server has spoken. It used
  /// to be flipped BACK by the device-local band removal, which left the mirror
  /// deliberately out of step with the account — the operation is gone, and so
  /// is the caveat (#37).
  bool _warm = false;

  // "Has heard from the server", per mirror: the bands flag plus one entry
  // per band whose sessions/relayTips listener delivered a server snapshot.
  // A cache snapshot proves presence, never absence, so [accountHasData]
  // refuses to confirm "empty" before the relevant flags are set.
  bool _bandsSettled = false;

  /// The bands listener ended with an error, and the server has not answered
  /// since.
  bool _bandsLost = false;
  final Set<String> _sessionsSettled = {};
  final Set<String> _relayTipsSettled = {};
  final Set<String> _secretsSettled = {};

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _bandsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _settingsSub;
  final Map<String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>
      _secretSubs = {};
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _sessionSubs = {};
  // Keyed '$bandId/$sessionId' — one per unfinalized session (see
  // [_ensureSessionTipsListener]); a finalized doc carries its own tips.
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _sessionTipSubs = {};
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _relayTipSubs = {};

  /// The small queries of [keepNewestTips]. One goes when the query of the
  /// band in [_relayTipSubs] has answered.
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _newestTipSubs = {};

  /// Cancels every listener. The repository must not be used afterwards.
  Future<void> dispose() async {
    final subs = [
      _bandsSub,
      _settingsSub,
      ..._secretSubs.values,
      ..._sessionSubs.values,
      ..._sessionTipSubs.values,
      ..._relayTipSubs.values,
      ..._newestTipSubs.values,
    ];
    _bandsSub = null;
    _settingsSub = null;
    _secretSubs.clear();
    _sessionSubs.clear();
    _sessionTipSubs.clear();
    _relayTipSubs.clear();
    _newestTipSubs.clear();
    for (final sub in subs) {
      await sub?.cancel();
    }
  }

  // --- Firestore refs ---

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _bandsCol =>
      _userDoc.collection('bands');
  DocumentReference<Map<String, dynamic>> _bandDoc(String id) =>
      _bandsCol.doc(id);
  DocumentReference<Map<String, dynamic>> _secretsDoc(String id) =>
      _bandDoc(id).collection('secrets').doc('v1');
  CollectionReference<Map<String, dynamic>> _sessionsCol(String id) =>
      _bandDoc(id).collection('sessions');
  CollectionReference<Map<String, dynamic>> _relayTipsCol(String id) =>
      _bandDoc(id).collection('relayTips');
  CollectionReference<Map<String, dynamic>> get _settingsCol =>
      _userDoc.collection('settings');

  static int get _nowMs => DateTime.now().millisecondsSinceEpoch;

  void _notify() => onChanged?.call();

  // A listener error (revoked rules after sign-out, network teardown) must
  // never take the app down; the mirrors stop updating until [listenAgain].
  static void _ignore(Object _) {}

  // --- Snapshot handlers ---

  void _onBandsSnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    final fromCache = snap.metadata.isFromCache;
    // Before the return below: that a write arrived is no other change.
    _notingCopies =
        _notingCopies.then((_) => _noteCopies(snap)).catchError(_ignore);
    // The same bands again: a write of ours was acknowledged, or the network
    // came or went. Only the server's first word is news.
    // The one after a refusal counts, too.
    final heard = _bandsSettled && !_bandsLost;
    if (!fromCache) _bandsLost = false;
    if (snap.docChanges.isEmpty && (fromCache || heard)) return;
    applyBandsSnapshot(
      {for (final doc in snap.docs) doc.id: doc.data()},
      fromCache: fromCache,
    );
  }

  /// The bands listener's body, split from the [QuerySnapshot] so tests can
  /// feed it the one snapshot fake_cloud_firestore can never raise: the
  /// EMPTY from-cache snapshot an offline boot starts with.
  @visibleForTesting
  void applyBandsSnapshot(
    Map<String, Map<String, dynamic>> docs, {
    required bool fromCache,
  }) {
    final next = <String, _BandMirror>{};
    for (final entry in docs.entries) {
      final band = _decodeBand(entry.key, entry.value);
      if (band == null) continue; // a malformed doc costs itself, not the boot
      if (_unconfirmed[entry.key] case final change?) {
        if (change.stale.any((c) => _sameConnection(band.stripeConnection, c))) {
          band.stripeConnection = change.expected;
        } else {
          // The server has spoken: our own change, or a newer one.
          _unconfirmed.remove(entry.key);
        }
      }
      next[entry.key] = band;
      // Secrets listeners are eager per band: the keychain write-through has
      // to happen before anyone asks for the key, not after.
      _ensureSecretsListener(entry.key);
      _tidyOldKey(entry.key, band.stripeConnection, fromCache: fromCache);
    }
    _bands
      ..clear()
      ..addAll(next);
    // A server snapshot is always an answer; a cache snapshot only vouches
    // for the bands it carries. The empty from-cache snapshot of an offline
    // boot is SILENCE — warming on it read as "this account has no bands",
    // and a junk band got minted over the real ones and synced everywhere.
    if (!fromCache) {
      _warm = true;
      _bandsSettled = true;
    } else if (next.isNotEmpty) {
      _warm = true;
    }
    _notify();
  }

  /// One look after the other, or an older one has the last word.
  Future<void> _notingCopies = Future.value();

  /// The profile without an account may have some of the bands of [snap], too:
  /// then this device notes what they use.
  Future<void> _noteCopies(QuerySnapshot<Map<String, dynamic>> snap) async {
    final here = _local.readAccountsRegistry();
    if (here == null || here.accounts.isEmpty) return;
    for (final doc in snap.docs) {
      final band =
          here.contains(doc.id) ? _decodeBand(doc.id, doc.data()) : null;
      if (band == null) continue;
      await _local.noteAccountCopy(
        uid,
        doc.id,
        tipJar: band.tipJar,
        links: [
          ?band.tipJar?.paymentLinkId,
          ...?band.bandSettings?.songRequests.stripeLinkTargets.keys,
        ],
        songs: band.bandSettings?.songRequests,
        page: band.relayJar?.jarId,
        confirmed:
            !snap.metadata.isFromCache && !doc.metadata.hasPendingWrites,
      );
    }
    // A cache never proves that a band is gone.
    if (!snap.metadata.isFromCache) {
      await _local.noteAccountBands(uid, {for (final doc in snap.docs) doc.id});
    }
  }

  // One listener for the whole collection: the two settings documents arrive
  // together, so a look is never read against the other one's old half.
  void _onSettingsSnapshot(QuerySnapshot<Map<String, dynamic>> snap) =>
      applySettingsSnapshot(
        {for (final doc in snap.docs) doc.id: doc.data()},
        fromCache: snap.metadata.isFromCache,
      );

  /// Split from the [QuerySnapshot] for the same reason as
  /// [applyBandsSnapshot]: the fake never raises a from-cache snapshot.
  @visibleForTesting
  void applySettingsSnapshot(
    Map<String, Map<String, dynamic>> docs, {
    required bool fromCache,
  }) {
    final app = docs['app'];
    final look = docs['stageLook'];
    // The same documents again say nothing new about the settings. The mirror
    // can even be ahead of them, by a save that has not come back yet.
    final seen = docs.toString();
    final changed = seen != _settingsSeen;
    _settingsSeen = seen;
    _settingsFromServer = !fromCache;
    // A cache proves what exists, never what is absent.
    if (look != null || !fromCache) {
      if (changed) _look = StageLook(look ?? const {});
      _lookSettled = true;
    }
    if (app != null) {
      try {
        if (changed) _settings = AppSettings.fromJson(app, look: _look);
      } catch (_) {
        // Keep the last good value over a malformed doc.
      }
      _appSettled = true;
    } else if (!fromCache) {
      if (changed) _settings = null; // none yet — reads fall back to local
      _appSettled = true;
    }
    if (_heldSettings != null && _appSettled && _lookSettled) {
      unawaited(saveSettings(readSettings()).catchError(_ignore));
    }
    if (_appSettled && _local.readRailWidth() == null) {
      // From here on the QR panel has this device's own width.
      unawaited(_local
          .saveRailWidth(readSettings().stage.railWidth)
          .catchError(_ignore));
    }
    if (changed) _notify();
    if (accountSettingsConfirmed) {
      _confirmation?.complete();
      _confirmation = null;
    }
  }

  // No band is active yet (a cold mirror has none to offer): every read is
  // asked for the empty id, and Firestore refuses an empty document path.
  // Answer such reads from the — necessarily empty — mirror instead.
  static bool _noBand(String bandId) => bandId.isEmpty;

  void _ensureSecretsListener(String bandId) {
    if (_noBand(bandId) || _secretSubs.containsKey(bandId)) return;
    // includeMetadataChanges for the reason the bands listener has it: without
    // it a doc the cache already knew never counts as confirmed.
    _secretSubs[bandId] = _listeners
        .keep(() =>
            _secretsDoc(bandId).snapshots(includeMetadataChanges: true))
        .listen((snap) {
      applySecretsSnapshot(bandId, snap.data() ?? const {},
          fromCache: snap.metadata.isFromCache);
    }, onError: _ignore);
  }

  /// Split out and test-visible for the same reason as [applyBandsSnapshot].
  @visibleForTesting
  void applySecretsSnapshot(
    String bandId,
    Map<String, dynamic> data, {
    required bool fromCache,
  }) {
    final stripeKey = data['stripeKey'];
    final relaySecret = data['relaySecret'];
    final known = _secrets.containsKey(bandId);
    final mirror = _secrets.putIfAbsent(bandId, _SecretsMirror.new);
    final nextKey = stripeKey is String ? stripeKey : null;
    final nextSecret = relaySecret is String ? relaySecret : null;
    // A tombstone (stamped by the delete path, cleared by the write path)
    // is what tells "disconnected on another device" apart from "never
    // uploaded". A present value always outranks it: write and delete
    // touch both fields in one doc write, so a snapshot carrying both is
    // a pair mid-replacement — trust the key.
    final secretTombstoned =
        nextSecret == null && data['relaySecretDeletedAtMs'] is num;
    final secretChanged = mirror.relaySecret != nextSecret;
    final hadPaymentMethod = mirror.hadPaymentMethod ||
        data['stripeKeyDeletedAtMs'] is num ||
        data['relaySecretDeletedAtMs'] is num;
    final settles = !fromCache && _secretsSettled.add(bandId);
    final news = !known ||
        settles ||
        secretChanged ||
        mirror.stripeKey != nextKey ||
        mirror.relaySecretTombstoned != secretTombstoned ||
        mirror.hadPaymentMethod != hadPaymentMethod;
    // Edge-triggered: a fresh mirror starts untombstoned, so a device that
    // slept through the disconnect still revokes on its first snapshot,
    // while later echoes of the same tombstone don't re-delete.
    final secretRevoked = secretTombstoned && !mirror.relaySecretTombstoned;
    mirror
      ..stripeKey = nextKey
      ..relaySecret = nextSecret
      ..relaySecretTombstoned = secretTombstoned
      ..hadPaymentMethod = hadPaymentMethod;
    // Write-through to the keychain (the relay secret only — a Stripe key
    // is each device's own, and its tombstone here is not about it) so what
    // another device configured is there before anyone asks. Additions and
    // tombstones only — a doc with no secret AND no tombstone says nothing
    // about a keychain that has one (a migration may have skipped secrets),
    // so bare absence must never delete; an explicit removal elsewhere must.
    if (secretChanged && nextSecret != null) {
      _keychainBestEffort(() => _secure.writeRelaySecret(bandId, nextSecret));
    }
    if (secretRevoked) {
      _keychainBestEffort(() => _secure.deleteRelaySecret(bandId));
    }
    if (news) _notify();
  }

  /// What a connect or disconnect made HERE is known to have left on the band
  /// doc, until a snapshot shows something other than the value before it. The
  /// server writes that field, so the snapshot raised by this device's very
  /// next write to the band (saving the new jar, clearing the old one) still
  /// carries the previous value, and believing it would flash "not connected"
  /// at an artist who just connected.
  final Map<String, ({List<StripeConnection?> stale, StripeConnection? expected})>
      _unconfirmed = {};

  static bool _sameConnection(StripeConnection? a, StripeConnection? b) =>
      a?.connectionId == b?.connectionId &&
      a?.custody == b?.custody &&
      a?.keyHint == b?.keyHint &&
      a?.livemode == b?.livemode;

  /// Records what a server call of this device changed, readable at once.
  void noteStripeConnection(String bandId, StripeConnection? connection) {
    final mirror = _mirrorFor(bandId);
    _unconfirmed[bandId] = (
      stale: [...?_unconfirmed[bandId]?.stale, mirror.stripeConnection]
        ..removeWhere((c) => _sameConnection(c, connection)),
      expected: connection,
    );
    mirror.stripeConnection = connection;
  }

  final Set<String> _oldKeysTidied = {};

  /// A key under the name used before keys belonged to devices. A profile
  /// uploaded from the no-account mode has one, and it moves to the new name.
  /// For a band whose key the server still holds it is a leftover copy, and it
  /// goes. Either way the copy stays while the profile without an account has
  /// the band, too, because its upload was cut off: it reads the key there.
  /// Only on the server's word, and once per band and run: a cache proves what
  /// exists, never what is absent.
  void _tidyOldKey(String bandId, StripeConnection? connection,
      {required bool fromCache}) {
    if (fromCache || !_oldKeysTidied.add(bandId)) return;
    final onServer = connection != null && !connection.onDevices;
    _keychainBestEffort(() => _secure.inTurn(
        bandId, () => onServer ? _dropOldKey(bandId) : _adoptOldKey(bandId)));
  }

  bool _alsoWithoutAccount(String bandId) =>
      _local.readAccountsRegistry()?.contains(bandId) ?? false;

  Future<void> _dropOldKey(String bandId) async {
    if (_alsoWithoutAccount(bandId)) return;
    // The note first: without the old key it would read as a removal.
    await _secure.deleteLastKeyChange(bandId);
    await _secure.deleteApiKey(bandId);
  }

  Future<void> _adoptOldKey(String bandId) async {
    // Removed already. The next start takes it out of the keychain.
    if (_local.readPendingSecretWipes().contains(bandId)) return;
    final old = await _secure.readApiKey(bandId);
    final own = await _secure.readDeviceKey(bandId);
    // Only one of the two stays, and the newer one wins. A key that was removed
    // in the profile without an account was only that profile's. While both
    // places have the band, each keeps what it has.
    final last = _alsoWithoutAccount(bandId)
        ? null
        : await _secure.readLastKeyChange(bandId);
    final oldWins = old != null &&
        (last == LastKeyChange.replacesAccount ||
            last == LastKeyChange.besideAccount);
    // Written before the old one goes: a crash between the two leaves two
    // copies, never none.
    if (old != null && (own == null || oldWins)) {
      // Not [writeApiKey]: a removal that failed meanwhile stays on the list.
      await _saveDeviceKey(bandId, old);
    }
    if (old != null || last != null) await _dropOldKey(bandId);
    // The app may have read the other key already.
    if (oldWins) _notify();
  }

  /// Whether [snap] tells nothing new about a history of [bandId].
  ///
  /// The histories listen with includeMetadataChanges, as the bands do: without
  /// it, a history this device already knew never counts as confirmed by the
  /// server, and [accountHasData] could not call an unused band empty.
  static bool _noNews(
          QuerySnapshot<Map<String, dynamic>> snap,
          Map<String, Object> heard,
          Set<String> settled,
          String bandId) =>
      snap.docChanges.isEmpty &&
      heard.containsKey(bandId) &&
      (snap.metadata.isFromCache || settled.contains(bandId));

  void _ensureSessionsListener(String bandId) {
    if (_noBand(bandId) || _sessionSubs.containsKey(bandId)) return;
    _sessionSubs[bandId] = _listeners
        .keep(() => _sessionsCol(bandId)
            .orderBy('startedAt')
            .snapshots(includeMetadataChanges: true))
        .listen((snap) {
      if (_noNews(snap, _sessions, _sessionsSettled, bandId)) return;
      applySessionsSnapshot(
        bandId,
        [for (final doc in snap.docs) doc.data()],
        fromCache: snap.metadata.isFromCache,
      );
    }, onError: (_) => _sessionsSettled.remove(bandId));
  }

  /// Split out and test-visible for the same reason as [applyBandsSnapshot].
  @visibleForTesting
  void applySessionsSnapshot(
    String bandId,
    List<Map<String, dynamic>> docs, {
    required bool fromCache,
  }) {
    final decoded = <LiveSession>[];
    for (final data in docs) {
      final session = _decodeField(data, LiveSession.fromJson);
      if (session == null) continue;
      // A FINALIZED doc carries the whole set in its `tips` field — the fast
      // path, and no subcollection read. A session with no `endedAt` is still
      // the skeleton it was written as at Go live (`tips: []`): either it is
      // running right now, or its stop never got to finalize it — a venue
      // tablet whose app was deleted under the write, a revoked device, a
      // laptop that closed mid-song. Its money is one level down, in
      // `sessions/{id}/tips`, where every tip landed as it arrived. Read it
      // back, or the night reads as 0 tips, €0 while its tips sit in Firestore
      // under the doc that says so.
      //
      // A set WITH an end is its list and nothing else: the server moves a tip
      // paid after the end out of the collection, and merged in it would come
      // back.
      if (session.endedAt == null) {
        _ensureSessionTipsListener(bandId, session.id);
        _mergeSessionTips(bandId, session);
      } else if (_stopHere(session.id) != null) {
        // The server has not sorted its tips yet, see [_sentAfterStop].
        _ensureSessionTipsListener(bandId, session.id);
      } else {
        final sub = _sessionTipSubs.remove('$bandId/${session.id}');
        if (sub != null) unawaited(sub.cancel());
        _sessionTips[bandId]?.remove(session.id);
      }
      decoded.add(session);
    }
    _sessions[bandId] = decoded;
    if (!fromCache) _sessionsSettled.add(bandId);
    _notify();
  }

  /// The tips of a set, from the server. Null when it does not answer soon.
  Future<List<Tip>?> askForTipsOf(String bandId, String sessionId) async {
    try {
      final found = await _db
          .doc('users/$uid/bands/$bandId/sessions/$sessionId')
          .collection('tips')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 2));
      return [
        for (final doc in found.docs) ?_decodeField(doc.data(), Tip.fromJson),
      ];
    } catch (e) {
      debugPrint('tips of a set not read: ${e.runtimeType}');
      return null;
    }
  }

  void _ensureSessionTipsListener(String bandId, String sessionId) {
    final key = '$bandId/$sessionId';
    if (_noBand(bandId) || sessionId.isEmpty) return;
    if (_sessionTipSubs.containsKey(key)) return;
    _sessionTipSubs[key] = _listeners
        .keep(() => _sessionsCol(bandId)
            .doc(sessionId)
            .collection('tips')
            .orderBy('createdAt')
            .snapshots())
        .listen((snap) {
      applySessionTipsSnapshot(
        bandId,
        sessionId,
        [for (final doc in snap.docs) doc.data()],
      );
    }, onError: _ignore);
  }

  /// Split out and test-visible for the same reason as [applyBandsSnapshot].
  ///
  /// ADDITIVE, deliberately: a snapshot that carries no tips is not the claim
  /// that this set took no money. An offline device's first snapshot comes
  /// from the cache — and a cache proves what exists, never what is absent —
  /// so emptiness here is silence, and silence must not subtract a night.
  @visibleForTesting
  void applySessionTipsSnapshot(
    String bandId,
    String sessionId,
    List<Map<String, dynamic>> docs,
  ) {
    final decoded = <Tip>[];
    for (final data in docs) {
      final tip = _decodeField(data, Tip.fromJson);
      if (tip != null) decoded.add(tip);
    }
    if (decoded.isEmpty) return;
    final byBand = _sessionTips.putIfAbsent(bandId, () => {});
    final existing = byBand[sessionId] ?? const <Tip>[];
    final ids = {for (final tip in existing) tip.id};
    byBand[sessionId] = [
      ...existing,
      for (final tip in decoded)
        if (ids.add(tip.id)) tip,
    ];
    // Fold straight into the session already mirrored, so the next read sees
    // the money without waiting for another sessions snapshot to re-decode it.
    for (final session in _sessions[bandId] ?? const <LiveSession>[]) {
      if (session.id == sessionId && session.endedAt == null) {
        _mergeSessionTips(bandId, session);
      }
    }
    _notify();
  }

  /// Folds the tips read back from the subcollection into a session decoded
  /// from its doc. [LiveSession.addTip] dedupes by id, so a finalize that
  /// lands later — carrying the same tips in the doc — costs nothing.
  void _mergeSessionTips(String bandId, LiveSession session) {
    final tips = _sessionTips[bandId]?[session.id];
    if (tips == null) return;
    for (final tip in tips) {
      session.addTip(tip);
    }
    session.applyRollovers();
  }

  /// When the set was stopped on this device, as long as that is not finished in
  /// the account.
  DateTime? _stopHere(String sessionId) =>
      _local.readStoppedSet(uid, sessionId)?.session.endedAt ??
      _local.readStoppedSetNote(uid, sessionId)?.endedAt;

  /// [set] as the artist left it. One that was stopped here can run on in the
  /// account for a while: nobody there has heard of the stop.
  LiveSession _asStoppedHere(String bandId, LiveSession set) {
    final end = set.endedAt == null ? _stopHere(set.id) : null;
    if (end == null) return set;
    final stopped =
        endSession(_local.readStoppedSet(uid, set.id)?.session ?? set, end);
    for (final tip in _sessionTips[bandId]?[set.id] ?? const <Tip>[]) {
      if (!tip.createdAt.isAfter(end)) stopped.addTip(tip);
    }
    return stopped..applyRollovers();
  }

  /// Tips that the account still keeps with a set and that are to be listed on
  /// their own. Those sent after its stop here the server moves to the general
  /// list, once it knows of the stop.
  List<Tip> _sentAfterStop(String bandId) => [
        // All tips of a set that was discarded here.
        for (final set in _local.readStoppedSets())
          if (set.discarded && set.uid == uid && set.bandId == bandId) ...[
            ...set.session.tips,
            ...?_sessionTips[bandId]?[set.session.id],
          ],
        if (_sessionTips[bandId] case final tips? when tips.isNotEmpty)
          for (final set in _sessions[bandId] ?? const <LiveSession>[])
            if (set.endedAt ?? _stopHere(set.id) case final end?)
              for (final tip in tips[set.id] ?? const <Tip>[])
                if (tip.createdAt.isAfter(end)) tip,
      ];

  /// Drops every per-session tips listener of a band (and its mirrored tips).
  void _dropSessionTipListeners(String bandId) {
    for (final key in _sessionTipSubs.keys.toList()) {
      if (!key.startsWith('$bandId/')) continue;
      unawaited(_sessionTipSubs.remove(key)?.cancel() ?? Future.value());
    }
    _sessionTips.remove(bandId);
  }

  void _ensureRelayTipsListener(String bandId) {
    if (_noBand(bandId) || _relayTipSubs.containsKey(bandId)) return;
    // Newest first, capped like the local archive so both profiles show the
    // same window of tips.
    _relayTipSubs[bandId] = _listeners
        .keep(() => _relayTipsCol(bandId)
            .orderBy('createdAt', descending: true)
            .limit(LocalStore.relayHistoryCap)
            .snapshots(includeMetadataChanges: true))
        .listen((snap) {
      // Not earlier: without a stored copy (a shared device), Firestore forgets
      // the tips of a query that has ended.
      unawaited(_newestTipSubs.remove(bandId)?.cancel());
      if (_noNews(snap, _relayTips, _relayTipsSettled, bandId)) return;
      applyRelayTipsSnapshot(
        bandId,
        [for (final doc in snap.docs) doc.data()],
        fromCache: snap.metadata.isFromCache,
      );
    }, onError: (_) => _relayTipsSettled.remove(bandId));
  }

  /// The bell never holds more (functions `notifications.ts`,
  /// MAX_NOTIFICATIONS).
  static const _newestTips = 100;

  /// Without a connection, the whole history finds in Firestore's own copy
  /// what this query brought there.
  @override
  void keepNewestTips(String accountId) {
    if (_noBand(accountId) ||
        _relayTipSubs.containsKey(accountId) ||
        _newestTipSubs.containsKey(accountId)) {
      return;
    }
    _newestTipSubs[accountId] = _listeners
        .keep(() => _relayTipsCol(accountId)
            .orderBy('createdAt', descending: true)
            .limit(_newestTips)
            .snapshots())
        .listen((snap) {
      // A part of the history proves nothing about the rest, wherever it came
      // from.
      applyRelayTipsSnapshot(
        accountId,
        [for (final doc in snap.docs) doc.data()],
        fromCache: true,
      );
    }, onError: _ignore);
  }

  /// Split out and test-visible for the same reason as [applyBandsSnapshot].
  @visibleForTesting
  void applyRelayTipsSnapshot(
    String bandId,
    List<Map<String, dynamic>> docs, {
    required bool fromCache,
  }) {
    final decoded = <Tip>[];
    for (final data in docs) {
      final tip = _decodeField(data, Tip.fromJson);
      if (tip != null) decoded.add(tip);
    }
    _relayTips[bandId] = decoded;
    if (!fromCache) _relayTipsSettled.add(bandId);
    _notify();
  }

  // --- Lenient decoding ---

  _BandMirror? _decodeBand(String id, Map<String, dynamic> data) {
    try {
      return _BandMirror(BandAccount(
        id: id,
        name: data['name'] as String? ?? '',
        createdAtMs: (data['createdAtMs'] as num?)?.toInt() ?? 0,
        country: data['country'] as String?,
        currency: data['currency'] as String?,
        thankYouMessage: data['thankYouMessage'] as String?,
      ))
        ..tipJar = _decodeField(data['tipJar'], TipJar.fromJson)
        ..stripeConnection =
            _decodeField(data['stripeConnection'], StripeConnection.fromJson)
        ..relayJar = _decodeField(data['relayJar'], RelayJar.fromJson)
        ..bandSettings =
            _decodeField(data['bandSettings'], BandSettings.fromJson)
        ..hadPaymentMethod = data['hadPaymentMethod'] == true;
    } catch (_) {
      return null;
    }
  }

  static T? _decodeField<T>(
      Object? raw, T Function(Map<String, dynamic>) fromJson) {
    if (raw is! Map) return null;
    try {
      return fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null; // a malformed field costs itself, not its siblings
    }
  }

  /// The mirror entry a write lands in — created on the spot for a band the
  /// listener hasn't delivered yet, so the sync read-back a caller does
  /// right after a write never misses.
  _BandMirror _mirrorFor(String accountId) => _bands.putIfAbsent(
      accountId,
      () => _BandMirror(
          BandAccount(id: accountId, name: '', createdAtMs: 0)));

  void _keychainBestEffort(Future<void> Function() op) {
    unawaited(() async {
      try {
        await op();
      } catch (_) {
        // Locked keychain / denied prompt — the mirror still serves reads.
      }
    }());
  }

  // --- The band list ---

  @override
  bool get isWarm => _warm;

  @override
  bool get serverAnswered => _bandsSettled;

  @override
  bool get stoppedListening => _bandsLost;

  @override
  List<BandAccount> listBands() {
    final bands = [for (final m in _bands.values) m.account];
    // Creation order, like the registry. A doc written by a jar-save before
    // its upsert decodes with createdAtMs 0 — break ties on id so the order
    // is at least stable.
    bands.sort((a, b) {
      final byCreated = a.createdAtMs.compareTo(b.createdAtMs);
      return byCreated != 0 ? byCreated : a.id.compareTo(b.id);
    });
    return bands;
  }

  @override
  String? readActiveBandId() => _local.readActiveCloudBand(uid);

  @override
  Future<void> saveActiveBandId(String bandId) =>
      _local.saveActiveCloudBand(uid, bandId);

  @override
  Future<void> upsertBandEntry(BandAccount band) {
    _mirrorFor(band.id).account = band;
    return _bandDoc(band.id).set({
      'name': band.name,
      'createdAtMs': band.createdAtMs,
      'country': ?band.country,
      'currency': ?band.currency,
      'thankYouMessage': ?band.thankYouMessage,
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> removeBandEntry(String bandId) {
    // The band doc IS the registry entry; the jars and settings ride on it
    // as fields, so removing the entry removes them with it (the notifier
    // wipes data before removing anyway). Subcollections are
    // [wipeAccountData]'s job.
    _bands.remove(bandId);
    return _bandDoc(bandId).delete();
  }

  // --- Stripe tip jar ---

  @override
  TipJar? readTipJar(String accountId) => _bands[accountId]?.tipJar;

  @override
  Future<void> saveTipJar(String accountId, TipJar jar) {
    _mirrorFor(accountId).tipJar = jar;
    return _bandDoc(accountId).set({
      'tipJar': jar.toJson(),
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> clearTipJar(String accountId) {
    _bands[accountId]?.tipJar = null;
    return _bandDoc(accountId).set({
      'tipJar': FieldValue.delete(),
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  // --- Relay jar (connected mode) ---

  @override
  RelayJar? readRelayJar(String accountId) => _bands[accountId]?.relayJar;

  @override
  Future<void> saveRelayJar(String accountId, RelayJar jar) {
    _mirrorFor(accountId).relayJar = jar;
    // toJson omits unset optionals, and a merge deep-merges nested maps —
    // left alone, clearing your fan-page message would "unclear" itself on
    // the next snapshot. Spell every absence out as a deletion so the field
    // is replaced wholesale.
    final json = jar.toJson();
    return _bandDoc(accountId).set({
      'relayJar': {
        ...json,
        for (final key in const [
          'message',
          'revolutUsername',
          'mobilepayBoxId',
          'monzoUsername',
        ])
          if (!json.containsKey(key)) key: FieldValue.delete(),
      },
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> clearRelayJar(String accountId) {
    _bands[accountId]?.relayJar = null;
    return _bandDoc(accountId).set({
      'relayJar': FieldValue.delete(),
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  // The replaced-link notice is a device-local nag, not synced state: the
  // device that watched the jar die is the one that owes the reprint notice.
  @override
  String? readRelayLinkReplaced(String accountId) =>
      _local.readRelayLinkReplaced(accountId);

  @override
  Future<void> writeRelayLinkReplaced(String accountId, String oldTipUrl) =>
      _local.writeRelayLinkReplaced(accountId, oldTipUrl);

  @override
  Future<void> clearRelayLinkReplaced(String accountId) =>
      _local.clearRelayLinkReplaced(accountId);

  // --- Band settings ---

  @override
  BandSettings readBandSettings(String accountId) =>
      _bands[accountId]?.bandSettings ?? const BandSettings();

  @override
  Future<void> saveBandSettings(String accountId, BandSettings band) {
    final mirror = _mirrorFor(accountId);
    final changes = band.changesFrom(readBandSettings(accountId));
    mirror.bandSettings = band;
    // A nested merge: what is left out stays as the account has it. This device
    // may not have heard of the newest change of another one.
    return _bandDoc(accountId).set({
      if (changes.isNotEmpty) 'bandSettings': changes,
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  // --- Histories ---

  @override
  List<LiveSession> readSessionHistory(String accountId) {
    _ensureSessionsListener(accountId);
    return [
      for (final set in _sessions[accountId] ?? const <LiveSession>[])
        if (set.endedAt != null || !_local.isSetDiscarded(uid, set.id))
          _asStoppedHere(accountId, set),
    ];
  }

  @override
  Future<void> appendSessionToHistory(String accountId, LiveSession session) {
    _ensureSessionsListener(accountId);
    final mirror = _sessions.putIfAbsent(accountId, () => []);
    if (!mirror.any((s) => s.id == session.id)) mirror.add(session);
    return _sessionsCol(accountId).doc(session.id).set({
      ...session.toJson(),
      'updatedAtMs': _nowMs,
    });
  }

  @override
  List<Tip> readRelayHistory(String accountId) {
    _ensureRelayTipsListener(accountId);
    final listed = _relayTips[accountId] ?? const <Tip>[];
    final late = _sentAfterStop(accountId);
    return late.isEmpty ? List.of(listed) : newestFirst([...listed, ...late]);
  }

  @override
  Future<void> appendRelayHistory(String accountId, List<Tip> tips) async {
    if (tips.isEmpty) return;
    _ensureRelayTipsListener(accountId);
    final existing = _relayTips[accountId] ?? const <Tip>[];
    final ids = existing.map((t) => t.id).toSet();
    final fresh = [
      for (final t in tips)
        if (ids.add(t.id)) t,
    ];
    if (fresh.isEmpty) return;
    // A batch arrives oldest→newest; the mirror is newest-first and capped
    // like the local archive. The docs themselves are keyed by tip id, so
    // redelivered tips overwrite themselves instead of duplicating.
    final merged = [...fresh.reversed, ...existing];
    _relayTips[accountId] = merged.length > LocalStore.relayHistoryCap
        ? merged.sublist(0, LocalStore.relayHistoryCap)
        : merged;
    final now = _nowMs;
    await _commitChunked(_db, [
      for (final t in fresh)
        (batch) => batch.set(_relayTipsCol(accountId).doc(t.id),
            {...t.toJson(), 'updatedAtMs': now}),
    ]);
  }

  // --- Active session (crash recovery; device-local by contract) ---

  @override
  LiveSession? readActiveSession(String accountId) =>
      _local.readActiveSession(accountId);

  @override
  String? readActiveCursor(String accountId) =>
      _local.readActiveCursor(accountId);

  @override
  Future<void> saveActiveSession(
          String accountId, LiveSession session, String? cursor) =>
      _local.saveActiveSession(accountId, session, cursor);

  @override
  Future<void> clearActiveSession(String accountId) =>
      _local.clearActiveSession(accountId);

  // --- Secrets ---

  @override
  StripeConnection? readStripeConnection(String accountId) =>
      _bands[accountId]?.stripeConnection;

  @override
  Future<String?> readApiKey(String accountId) async {
    final connection = readStripeConnection(accountId);
    // Still on the server: this device has nothing to use directly.
    if (connection != null && !connection.onDevices) return null;
    String? own;
    try {
      // A key whose removal is not finished is gone already.
      if (!_local.readPendingSecretWipes().contains(accountId)) {
        own = await _secure.readDeviceKey(accountId) ??
            await _secure.readApiKey(accountId);
      }
    } catch (_) {
      // Locked keychain — the mirror below still answers.
    }
    return own ?? _secrets[accountId]?.stripeKey;
  }

  @override
  Future<void> writeApiKey(String accountId, String key) =>
      _secure.changeAccountKey(accountId, () async {
        await _saveDeviceKey(accountId, key);
        // An unfinished removal was about the key that stood here before.
        await _local.removePendingSecretWipe(accountId);
      });

  Future<void> _saveDeviceKey(String bandId, String key) async {
    // The note first: a key nobody knows about could not be wiped.
    await _local.noteStripeKeyBand(uid, bandId);
    await _secure.writeDeviceKey(bandId, key);
  }

  /// Keeps [key] while it is being connected, so that an app killed in the
  /// middle still has it. [writeApiKey] is what makes it the band's key.
  Future<void> writePendingKey(String bandId, String key) async {
    await _local.noteStripeKeyBand(uid, bandId);
    await _secure.writePendingKey(bandId, key);
  }

  /// Null as soon as somebody has begun to wipe the band.
  Future<String?> readPendingKey(String bandId) =>
      _secure.inTurn(bandId, () => _secure.readPendingKey(bandId));

  Future<void> deletePendingKey(String bandId) =>
      _secure.deletePendingKey(bandId);

  /// This device forgets the key. The band's connection is not touched: that
  /// is [disconnectStripe].
  @override
  Future<void> deleteApiKey(String accountId) =>
      _secure.removeAccountKey(accountId);

  /// The band as the SERVER has it now, never the cache: a device that was
  /// offline must not repair a connection from what it remembers. Throws when
  /// the server cannot be reached. Null when there is no such band.
  ///
  /// Firestore lays changes of this device that the server has not taken yet
  /// over its answer. With [confirmed] this throws while there are any.
  Future<StripeBand?> fetchStripeBand(String bandId,
      {bool confirmed = false}) async {
    final Map<String, dynamic>? data;
    try {
      final get = serverDocOverride;
      final doc = get != null
          ? await get(_bandDoc(bandId))
          : await _bandDoc(bandId)
              .get(const GetOptions(source: Source.server));
      if (confirmed && doc.metadata.hasPendingWrites) {
        throw StateError('not confirmed');
      }
      data = doc.data();
    } catch (_) {
      throw const StripeNetworkException('Could not reach live.tips.');
    }
    final band = data == null ? null : _decodeBand(bandId, data);
    if (band == null) return null;
    return (
      connection: band.stripeConnection,
      tipJar: band.tipJar,
      settings: band.bandSettings ?? const BandSettings(),
    );
  }

  /// What the server has for the tip page of band [bandId]. The page is null
  /// when the band has none, or is gone. Throws while the server does not
  /// answer, and while a change of this device is still on its way there.
  Future<
      ({
        RelayJar? page,
        String? secret,
        TipJar? link,
        BandSettings settings,
      })> fetchTipPage(String bandId) async {
    Future<Map<String, dynamic>?> read(
        DocumentReference<Map<String, dynamic>> ref) async {
      final get = serverDocOverride;
      final doc = await (get != null
              ? get(ref)
              : ref.get(const GetOptions(source: Source.server)))
          .timeout(kTransactionPatience);
      if (doc.metadata.hasPendingWrites) throw StateError('not confirmed');
      return doc.data();
    }

    final (data, secrets) =
        await (read(_bandDoc(bandId)), read(_secretsDoc(bandId))).wait;
    final band = data == null ? null : _decodeBand(bandId, data);
    final secret = secrets?['relaySecret'];
    return (
      page: band?.relayJar,
      secret: secret is String ? secret : null,
      link: band?.tipJar,
      settings: band?.bandSettings ?? const BandSettings(),
    );
  }

  /// Band [bandId] gets [page] in place of page [gone]. False, with nothing
  /// changed, when the server has another one for it by now, or none. After an
  /// error nobody knows which page it has.
  Future<bool> replaceGonePage(String bandId,
      {required String gone,
      required RelayJar page,
      required String secret,
      bool Function()? wanted}) async {
    final replaced = await transact<bool>(_db, [_bandDoc(bandId)], (tx, docs) {
      final data = docs.single.data();
      final band = data == null ? null : _decodeBand(bandId, data);
      if (band?.relayJar?.jarId != gone) return false;
      tx
        ..update(_bandDoc(bandId),
            {'relayJar': page.toJson(), 'updatedAtMs': _nowMs})
        ..set(_secretsDoc(bandId), _relaySecretDoc(secret),
            SetOptions(merge: true));
      return true;
    }, wanted: wanted);
    if (!replaced) return false;
    _mirrorFor(bandId).relayJar = page;
    _secrets.putIfAbsent(bandId, _SecretsMirror.new)
      ..relaySecret = secret
      ..relaySecretTombstoned = false;
    try {
      await _secure.writeRelaySecret(bandId, secret);
    } catch (_) {
      // Locked keychain. The account has it.
    }
    return true;
  }

  /// [fetchStripeBand] for every band the server has, with its name. Null for
  /// one that is there but cannot be read.
  Future<Map<String, ({String name, StripeBand stripe})?>>
      fetchStripeBands() async {
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
    try {
      docs = (await _serverGet(_bandsCol)).docs;
    } catch (_) {
      throw const StripeNetworkException('Could not reach live.tips.');
    }
    return {
      for (final doc in docs)
        doc.id: switch (_decodeBand(doc.id, doc.data())) {
          final band? => (
              name: band.account.name,
              stripe: (
                connection: band.stripeConnection,
                tipJar: band.tipJar,
                settings: band.bandSettings ?? const BandSettings(),
              ),
            ),
          null => null,
        },
    };
  }

  /// Whether the server still has the record that every sign-in writes for the
  /// account. Other parts of that document do not count: the app also writes
  /// those on its own, even into an account that was just deleted.
  Future<bool> fetchAccountStands() async {
    try {
      final get = serverDocOverride;
      final doc = await (get != null
          ? get(_userDoc)
          : _userDoc.get(const GetOptions(source: Source.server)));
      return doc.data()?['authProvider'] != null;
    } catch (_) {
      throw const StripeNetworkException('Could not reach live.tips.');
    }
  }

  /// Whether the server has an acceptance of the current terms.
  Future<bool> fetchTermsAccepted() async {
    try {
      final get = serverDocOverride;
      return provesTermsAccepted(await (get != null
          ? get(_userDoc)
          : _userDoc.get(const GetOptions(source: Source.server))));
    } catch (_) {
      throw const StripeNetworkException('Could not reach live.tips.');
    }
  }

  /// The rest of a disconnect that the server has done: the band lets go of
  /// tip link [linkId]. False, with nothing changed, when another device has
  /// connected Stripe or made another link in the meantime.
  Future<bool> clearDisconnectedTipJar(String bandId, String linkId) async {
    final cleared = await transact<bool>(_db, [_bandDoc(bandId)], (tx, docs) {
      final data = docs.single.data();
      final band = data == null ? null : _decodeBand(bandId, data);
      if (band == null || band.stripeConnection != null) return false;
      final jar = band.tipJar;
      if (jar == null) return true;
      if (jar.paymentLinkId != linkId) return false;
      tx.update(_bandDoc(bandId), {
        'tipJar': FieldValue.delete(),
        'updatedAtMs': _nowMs,
      });
      return true;
    }, patience: const Duration(seconds: 30), attempts: 5);
    if (cleared) _bands[bandId]?.tipJar = null;
    return cleared;
  }

  /// Makes a test's server unreachable: fake_cloud_firestore always answers.
  @visibleForTesting
  Future<DocumentSnapshot<Map<String, dynamic>>> Function(
      DocumentReference<Map<String, dynamic>> doc)? serverDocOverride;

  /// The server forgets the band's Stripe connection, whichever kind it is.
  /// Throws, with nothing changed, when it cannot be reached. Returns the
  /// webhook endpoints it could not remove at Stripe.
  ///
  /// [connectionId] is the connection that is meant. When the band has another
  /// one by now, the server refuses, and this throws, too.
  Future<List<String>> disconnectStripe(String bandId,
      {String? connectionId}) async {
    final answer = await _custody('stripeDisconnect',
        {'bandId': bandId, 'connectionId': ?connectionId});
    noteStripeConnection(bandId, null);
    _secrets.putIfAbsent(bandId, _SecretsMirror.new)
      ..stripeKey = null
      ..hadPaymentMethod = true;
    final left = answer['strandedEndpoints'];
    return left is List ? left.whereType<String>().toList() : const [];
  }

  Future<Map<String, dynamic>> _custody(
      String name, Map<String, dynamic> args) {
    final invoke = _invoke;
    if (invoke == null) {
      throw const StripeNetworkException(
          'live.tips is not available on this device.');
    }
    return callStripeCustody(invoke, name, args);
  }

  @override
  Future<String?> readRelaySecret(String accountId) async {
    String? cached;
    try {
      cached = await _secure.readRelaySecret(accountId);
    } catch (_) {}
    if (cached != null) return cached;
    final mirrored = _secrets[accountId]?.relaySecret;
    if (mirrored != null) {
      _keychainBestEffort(() => _secure.writeRelaySecret(accountId, mirrored));
    }
    return mirrored;
  }

  @override
  Future<void> writeRelaySecret(String accountId, String secret) async {
    await _secure.writeRelaySecret(accountId, secret);
    final trimmed = secret.trim();
    _secrets.putIfAbsent(accountId, _SecretsMirror.new)
      ..relaySecret = trimmed
      ..relaySecretTombstoned = false;
    await _secretsDoc(accountId)
        .set(_relaySecretDoc(trimmed), SetOptions(merge: true));
  }

  static Map<String, dynamic> _relaySecretDoc(String secret) => {
        'relaySecret': secret,
        // Same reconnect rule as the Stripe key: the fresh secret evicts the
        // tombstone in the same write.
        'relaySecretDeletedAtMs': FieldValue.delete(),
        'updatedAtMs': _nowMs,
      };

  @override
  Future<void> deleteRelaySecret(String accountId) async {
    await _secure.deleteRelaySecret(accountId);
    _secrets.putIfAbsent(accountId, _SecretsMirror.new)
      ..relaySecret = null
      ..relaySecretTombstoned = true
      ..hadPaymentMethod = true;
    await _secretsDoc(accountId).set({
      'relaySecret': FieldValue.delete(),
      // Same mechanism as the Stripe key: forgetting the relay jar here
      // must forget its secret on every device.
      'relaySecretDeletedAtMs': _nowMs,
      'updatedAtMs': _nowMs,
    }, SetOptions(merge: true));
  }

  // --- Whole-band lifecycle ---

  @override
  bool? accountHasData(String accountId) {
    // Kick the lazy history listeners so the answer improves on the next
    // ask — the first call may run before the histories have mirrored.
    _ensureSessionsListener(accountId);
    _ensureRelayTipsListener(accountId);
    _ensureSecretsListener(accountId);
    final band = _bands[accountId];
    if (band?.tipJar != null ||
        band?.stripeConnection != null ||
        band?.relayJar != null ||
        band?.bandSettings != null ||
        (band?.hadPaymentMethod ?? false) ||
        (_secrets[accountId]?.hadPaymentMethod ?? false) ||
        _secrets[accountId]?.relaySecret != null ||
        (_sessions[accountId]?.isNotEmpty ?? false) ||
        (_relayTips[accountId]?.isNotEmpty ?? false)) {
      return true;
    }
    // Nothing in the mirrors — which is only an ANSWER once every mirror
    // has heard from the server. Before that it is silence: history synced
    // from another device but never opened here would read as "empty", and
    // both callers of this method delete on "empty".
    return _bandsSettled &&
            _sessionsSettled.contains(accountId) &&
            _relayTipsSettled.contains(accountId) &&
            _secretsSettled.contains(accountId)
        ? false
        : null;
  }

  /// Same predicate as the local store's: a session that never took real
  /// money. Empty sessions count as real — we can't prove they're fake.
  static bool _isSimulated(LiveSession s) =>
      s.tips.isNotEmpty && s.tips.every((d) => !d.livemode);

  @override
  Future<void> purgeSimulatedData(String accountId) async {
    // Query the collection directly rather than the mirror: purging runs at
    // connect time, possibly before any history listener ever started.
    final snap = await _sessionsCol(accountId).get();
    final doomed = <DocumentReference<Map<String, dynamic>>>[];
    final doomedIds = <String>{};
    for (final doc in snap.docs) {
      final session = _decodeField(doc.data(), LiveSession.fromJson);
      if (session != null && _isSimulated(session)) {
        doomed.add(doc.reference);
        doomedIds.add(doc.id);
      }
    }
    if (doomed.isNotEmpty) {
      // A session's tips live in a SUBCOLLECTION, and Firestore does not
      // delete one with its document: deleting the doc alone leaves the
      // simulated tips behind — demo money outliving the purge that exists to
      // remove it, unreachable and undeletable. Enumerate them and take them
      // with it, the same way [wipeAccountData] does.
      final tipRefs = <DocumentReference<Map<String, dynamic>>>[];
      for (final ref in [...doomed]) {
        final tips = (await ref.collection('tips').get()).docs;
        // A real tip the document does not list yet: the set stays.
        if (tips.any((tip) => tip.data()['livemode'] != false)) {
          doomed.remove(ref);
          doomedIds.remove(ref.id);
          continue;
        }
        tipRefs.addAll(tips.map((d) => d.reference));
      }
      _sessions[accountId]?.removeWhere((s) => doomedIds.contains(s.id));
      _sessionTips[accountId]?.removeWhere((id, _) => doomedIds.contains(id));
      await _commitChunked(_db, [
        for (final ref in [...tipRefs, ...doomed]) (batch) => batch.delete(ref),
      ]);
    }
    // The crash snapshot is device-local; a simulated one goes with the rest.
    final active = _local.readActiveSession(accountId);
    if (active != null && _isSimulated(active)) {
      await _local.clearActiveSession(accountId);
    }
  }

  /// Stands in for [wipeAccountData]'s server-sourced listing in tests.
  /// fake_cloud_firestore serves the truth for every get and so cannot
  /// model the one condition the wipe must refuse to run under: an offline
  /// device whose cache holds only part of a collection. Tests swap this in
  /// to raise the `unavailable` the real client throws offline.
  @visibleForTesting
  Future<QuerySnapshot<Map<String, dynamic>>> Function(
      Query<Map<String, dynamic>> query)? serverGetOverride;

  Future<QuerySnapshot<Map<String, dynamic>>> _serverGet(
          Query<Map<String, dynamic>> query) =>
      serverGetOverride != null
          ? serverGetOverride!(query)
          : query.get(const GetOptions(source: Source.server));

  @override
  Future<void> wipeAccountData(String accountId) async {
    // Queried, not mirrored: the wipe must catch docs the lazy listeners
    // never got around to (and the relay-tip query beyond the mirror's cap).
    // And queried from the SERVER: offline, a plain get answers from the
    // cache, which only knows what this device happened to sync — docs it
    // never cached would survive the batch and strand an unreachable,
    // undeletable history under the deleted band doc. A wipe that must be
    // complete enumerates authoritatively or throws before deleting
    // anything; the caller keeps the band and reports failure instead of
    // half-deleting it.
    final sessionDocs = (await _serverGet(_sessionsCol(accountId))).docs;
    // A session's tips are a SUBCOLLECTION, and Firestore does not delete one
    // with its document: without this, "delete this profile" leaves every fan
    // name, message and amount of every set alive under a band that no longer
    // exists — orphaned, reachable from no screen, deletable by nobody.
    // (Account deletion escapes it only because the callable behind it uses
    // recursiveDelete.) Server-sourced like the listing above, and for the
    // same reason: a cache that "finds no tips" would report the orphaning as
    // a clean wipe.
    final tipRefs = <DocumentReference<Map<String, dynamic>>>[];
    for (final doc in sessionDocs) {
      tipRefs.addAll((await _serverGet(doc.reference.collection('tips')))
          .docs
          .map((d) => d.reference));
    }
    final refs = <DocumentReference<Map<String, dynamic>>>[
      ...tipRefs,
      ...sessionDocs.map((d) => d.reference),
      ...(await _serverGet(_relayTipsCol(accountId)))
          .docs
          .map((d) => d.reference),
      _secretsDoc(accountId),
      _bandDoc(accountId),
    ];
    _bands.remove(accountId);
    _unconfirmed.remove(accountId);
    _secrets.remove(accountId);
    _sessions.remove(accountId);
    _dropSessionTipListeners(accountId);
    _relayTips.remove(accountId);
    await _commitChunked(
        _db, [for (final ref in refs) (batch) => batch.delete(ref)]);
    // The device-local crash snapshot and notices go too, unless they belong
    // to the profile without an account that was uploaded from here.
    if (!_local.bandsBesides(uid).contains(accountId)) {
      await _local.wipeAccount(accountId);
    }
  }

  @override
  Future<void> wipeAccountSecrets(String accountId) =>
      // Keychain only — the secrets DOC belongs to [wipeAccountData]. This
      // keeps the local contract: may throw, the caller tombstones and
      // retries at boot.
      _secure.wipeAccount(accountId);

  // --- Device settings ---

  @override
  AppSettings readSettings() {
    // Local fallback until the first snapshot, so theme and locale don't
    // flash defaults on a cold start.
    final stored = _settings ?? _local.readSettings();
    final held = _heldSettings;
    return held == null ? stored : stored.withChanges(held.from, held.to);
  }

  /// The settings the account's devices share, null while they are not fully
  /// known. [readSettings] answers with those of this device then.
  AppSettings? get accountSettings =>
      _settings != null && _appSettled && _lookSettled ? readSettings() : null;

  /// Whether [accountSettings] are the server's word, not an old copy.
  bool get accountSettingsConfirmed =>
      _settingsFromServer && accountSettings != null;

  /// Ends when [accountSettingsConfirmed] becomes true. Nothing is redrawn for
  /// that alone.
  Future<void> get whenSettingsConfirmed => accountSettingsConfirmed
      ? Future.value()
      : (_confirmation ??= Completer<void>()).future;

  @override
  Future<void> saveSettings(AppSettings settings) {
    final shown = readSettings();
    if (!_appSettled) {
      final held = _heldSettings ?? (from: shown, to: shown);
      return _hold(
          (from: held.from, to: held.to.withChanges(shown, settings)));
    }

    // Only what changed, or a save that arrives late would bring back what
    // another device has changed since. The first save tells what differs from
    // the usual settings, which every device shows without a document.
    final before = _settings ?? const AppSettings();
    final app = {
      ..._settingsChanges(before, settings),
      'updatedAtMs': _nowMs,
    };
    final merge = SetOptions(merge: true);
    if (!_lookSettled) {
      // Offline, and the cache holds no look. The settings every app knows
      // are saved now, as ever; only a new name has to wait.
      final stored =
          _settings = AppSettings.fromJson(settings.toJson(), look: _look);
      final saved = _settingsCol.doc('app').set(app, merge);
      final held = stored.stage == settings.stage
          ? _dropHeld()
          : _hold((from: stored, to: settings));
      return Future.wait([held, saved]);
    }
    final look = _look.pick(from: before.stage, to: settings.stage);
    final batch = _db.batch()..set(_settingsCol.doc('app'), app, merge);
    if (!identical(look, _look)) {
      final from = before.stage;
      final to = settings.stage;
      batch.set(
          _settingsCol.doc('stageLook'),
          {
            ..._changed(_look.json, look.json, also: {
              if (from.scene != to.scene) ...StageLook.sceneKeys,
              if (from.vessel != to.vessel) ...StageLook.vesselKeys,
            }),
            'updatedAtMs': _nowMs,
          },
          merge);
    }
    _settings = settings;
    _look = look;
    final saved = batch.commit();
    final copy = _heldCopy;
    if (copy == null) return saved;
    // The server does not have the held change yet. Should the app close now,
    // the next start must not bring it back over this newer one.
    final to = copy.to.withChanges(shown, settings);
    final held = _hold((from: copy.from, to: to));
    _heldSettings = null;
    return Future.wait([held, saved]).then((_) async {
      if (identical(_heldCopy?.to, to)) await _dropHeld();
    });
  }

  /// What turns [before] into [now] in a document that is merged.
  static Map<String, dynamic> _settingsChanges(
      AppSettings before, AppSettings now) {
    final from = before.stage;
    final to = now.stage;
    final stage = _changed(from.toJson(), to.toJson(), also: {
      // Two names can have the same stand-in for older apps.
      if (from.scene != to.scene) 'scene',
      // The amount belongs to the vessel: they go together or not at all.
      if (from.vessel != to.vessel ||
          from.capacityOverrideMinor != to.capacityOverrideMinor) ...{
        'vessel',
        'capacityOverrideMinor',
      },
    });
    return {
      ..._changed(before.toJson(), now.toJson())..remove('stage'),
      if (stage.isNotEmpty) 'stage': stage,
    };
  }

  /// The fields of [now] that differ from [before], and those named in [also].
  /// One that is not in [now] is to be deleted.
  static Map<String, dynamic> _changed(
          Map<String, dynamic> before, Map<String, dynamic> now,
          {Set<String> also = const {}}) =>
      {
        for (final key in {...before.keys, ...now.keys, ...also})
          if (before[key] != now[key] || also.contains(key))
            key: now.containsKey(key) ? now[key] : FieldValue.delete(),
      };

  Future<void> _hold(HeldSettings held) {
    _heldSettings = _heldCopy = held;
    return _local.saveHeldSettings(uid, held);
  }

  Future<void> _dropHeld() {
    _heldSettings = _heldCopy = null;
    return _local.clearHeldSettings(uid);
  }
}

/// What connecting and repairing need to know of a band.
typedef StripeBand = ({
  StripeConnection? connection,
  TipJar? tipJar,
  BandSettings settings,
});

/// One band's slice of the mirror: the switcher entry plus the blobs that
/// live as fields on its Firestore doc.
class _BandMirror {
  _BandMirror(this.account);

  BandAccount account;
  TipJar? tipJar;
  StripeConnection? stripeConnection;
  RelayJar? relayJar;
  BandSettings? bandSettings;

  /// The band lost a payment method before it was moved into the account
  /// ([LocalStore.readHadPaymentMethod]). After that `secrets/v1` says it.
  bool hadPaymentMethod = false;
}

/// The `secrets/v1` doc, mirrored so a locked keychain still has a fallback.
/// The tombstone flags remember that the last snapshot said "explicitly
/// disconnected" (not merely absent), so the keychain is cleared once per
/// disconnect instead of on every echo.
class _SecretsMirror {
  String? stripeKey;
  String? relaySecret;
  bool relaySecretTombstoned = false;

  /// A payment method was disconnected from the band, on any device: every
  /// disconnect leaves its tombstone in the doc. Never goes back to false, so a
  /// late snapshot cannot take away what this device already knows.
  bool hadPaymentMethod = false;
}

/// Firestore caps a batch at 500 writes; stay under it with headroom.
const _batchLimit = 400;

Future<void> _commitChunked(
    FirebaseFirestore db, List<void Function(WriteBatch)> ops) async {
  for (var i = 0; i < ops.length; i += _batchLimit) {
    final end = i + _batchLimit > ops.length ? ops.length : i + _batchLimit;
    final batch = db.batch();
    for (final op in ops.sublist(i, end)) {
      op(batch);
    }
    await batch.commit();
  }
}
