import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/other_tabs.dart';
import '../domain/app_account.dart';
import '../domain/app_settings.dart';
import '../domain/band_account.dart';
import '../domain/band_settings.dart';
import '../domain/device_kind.dart';
import '../domain/stage_look.dart';
import '../domain/tip.dart';
import '../domain/fx_rates.dart';
import '../domain/live_session.dart';
import '../domain/news.dart';
import '../domain/other_copy.dart';
import '../domain/pending_redirect.dart';
import '../domain/profile_save.dart';
import '../domain/relay_jar.dart';
import '../domain/stripe_device_state.dart';
import '../domain/song_request_settings.dart';
import '../domain/stripe_leftovers.dart';
import '../domain/stopped_set.dart';
import '../domain/tip_jar.dart';
import 'local_cipher.dart';

/// A tip page that band [bandId] had until it got a new link during set
/// [sessionId]. The tips that still wait on it belong to that set. Without a set
/// the band was deleted, and the page only has to go.
typedef OldTipPage = ({String bandId, String jarId, String? sessionId});

/// The tip page of band [bandId] still has to hear that set [sessionId] was
/// stopped here at [endedAt]. [owner] is the account of the set, or
/// [kLocalAccountId]. It outlives a sign-out, on a device others may use, so it
/// names neither the page nor its secret.
typedef PageToClose = ({
  String owner,
  String bandId,
  String sessionId,
  DateTime endedAt,
});

/// Non-secret local persistence. Two kinds of keys live here: device-wide
/// ones (the accounts registry, device settings) and per-band ones — every
/// band-owned blob (jars, histories, the active session, band settings) is
/// stored under `<base>_<accountId>`, so bands never see each other's data.
///
/// On a VENUE device every string value goes through [LocalCipher] — see the
/// honesty note there about what that does and does not protect. Ints, bools
/// and string lists stay plain: they are timestamps, flags and band-id
/// tombstones, not profile data.
class LocalStore {
  LocalStore(this._prefs, {OtherTabs? tabs}) : _tabs = tabs ?? otherTabs;

  final SharedPreferences _prefs;
  final OtherTabs _tabs;

  static Future<LocalStore> init() async =>
      LocalStore(await SharedPreferences.getInstance());

  /// Set on venue devices before anything reads (boot) or right after the
  /// wipe that entering venue mode performs — so no venue-written value ever
  /// exists in plaintext. Null everywhere else.
  LocalCipher? _cipher;

  // ignore: avoid_setters_without_getters — write-only by design: nothing
  // downstream may branch on whether encryption is on.
  set cipher(LocalCipher? cipher) => _cipher = cipher;

  String? _getString(String key) => _open(_prefs.getString(key));

  /// [_getString], with what another tab of this browser wrote since the start.
  String? _getShared(String key) =>
      _tabs.possible ? _open(_tabs.stored(key)) : _getString(key);

  String? _open(String? raw) {
    if (raw == null) return null;
    final cipher = _cipher;
    if (cipher == null) {
      // An encrypted leftover read without the key is "nothing stored" —
      // never garbage handed to a JSON parser.
      return raw.startsWith(LocalCipher.prefix) ? null : raw;
    }
    return cipher.decrypt(raw);
  }

  Future<bool> _setString(String key, String value) {
    final cipher = _cipher;
    if (cipher == null) {
      // A plaintext write over an envelope would destroy the one copy of a
      // value this device can't currently read — the exact overwrite a
      // blocked venue boot exists to prevent (see attachVenueCipher). Any
      // path that still gets here is a bug, and it fails loudly rather
      // than eating the data silently.
      final existing = _prefs.getString(key);
      if (existing != null && existing.startsWith(LocalCipher.prefix)) {
        throw StateError(
            'refusing to overwrite the encrypted value under "$key" '
            'without the cipher');
      }
      return _prefs.setString(key, value);
    }
    return _prefs.setString(key, cipher.encrypt(value));
  }

  /// Whether any stored value is an encryption envelope — the boot-time
  /// probe that tells a genuinely fresh venue install (safe to mint a root
  /// key) from a restore whose key didn't come along (a stop — see
  /// attachVenueCipher). `_prefs.get`, not getString: a foreign-typed value
  /// must read as "not an envelope", never crash the probe.
  bool hasEncryptedValues() => _prefs.getKeys().any((key) {
        final value = _prefs.get(key);
        return value is String && value.startsWith(LocalCipher.prefix);
      });

  // Device-wide keys.
  static const kAccounts = 'accounts_v1';
  static const kAccountsDirectory = 'accounts_directory_v1';
  static const _kSettings = 'settings_v1';
  static const _kPendingSecretWipes = 'pending_secret_wipes_v1';
  static const _kFxRates = 'fx_rates_v1';

  // Per-band key bases — suffixed with `_<accountId>`. The unsuffixed names
  // are the pre-multi-band slots; the boot migration moves them.
  static const kTipJarBase = 'tip_jar_v1';
  static const kHistoryBase = 'session_history_v1';
  static const kActiveSessionBase = 'active_session_v1';
  static const kActiveCursorBase = 'active_session_cursor_v1';
  static const kRelayJarBase = 'relay_jar_v1';
  static const kRelaySeenAtBase = 'relay_seen_at_v1';
  static const kRelayHistoryBase = 'relay_history_v1';
  static const kRelayLinkReplacedBase = 'relay_link_replaced_v1';
  static const kOldQrBase = 'old_qr_v1';
  static const kRelayLinkPendingBase = 'relay_link_pending_v1';
  static const kBandSettingsBase = 'band_settings_v1';
  static const kTipsPresentedAtBase = 'tips_presented_at_v1';
  static const kStripeDeviceStateBase = 'stripe_device_state_v1';
  static const kHadPaymentMethodBase = 'had_payment_method_v1';
  static const kInAccountsBase = 'in_accounts_v1';
  static const kSentDetailsBase = 'sent_details_v1';
  static const kAccountCopyBase = 'account_copy_v1';
  static const kOwnPageLinksBase = 'own_page_links_v1';
  static const kOwnPageSongsBase = 'own_page_songs_v1';

  /// The namespace demo play owns. Demo is not a band, and it must not write
  /// into one: its "Go live" persists a crash snapshot, a goal, a QR mode, a
  /// poster and — on Stop — a whole session, and every one of those used to
  /// land under whatever band the app happened to have open (on a fresh
  /// install, the very band the details step then names as the artist's first
  /// profile) or under no band at all (the empty suffix, on a device whose
  /// last profile was removed). See #52. Demo keeps all of it — a demo that
  /// forgets the night it just played is a worse demo — but it keeps it HERE,
  /// and [DeviceKindNotifier.clearDemo] wipes exactly this namespace when the
  /// artist leaves, so a device that only tried the demo is left as it was
  /// found. Not in `acc_*` shape ([BandAccount.newId]), so it can never
  /// collide with a real band's id.
  static const kDemoAccountId = 'demo';

  /// An empty account id is not an account id: every per-band read and write
  /// below refuses one. With no band there is nobody to own the data, and
  /// `<base>_` is a namespace belonging to nobody — nothing reads it once a
  /// real band exists, no wipe can name it, no switcher can show it. A caller
  /// with an empty id is asking about a band that does not exist, and the
  /// honest answer is "nothing stored" (#52).
  static bool _owned(String accountId) => accountId.isNotEmpty;

  /// Every per-band key base — the definition of "a band's local data" for
  /// wipes, emptiness checks, and the migration.
  static const accountKeyBases = [
    kTipJarBase,
    kHistoryBase,
    kActiveSessionBase,
    kActiveCursorBase,
    kRelayJarBase,
    kRelaySeenAtBase,
    kRelayHistoryBase,
    kRelayLinkReplacedBase,
    kOldQrBase,
    kRelayLinkPendingBase,
    kBandSettingsBase,
    kTipsPresentedAtBase,
    kStripeDeviceStateBase,
    kHadPaymentMethodBase,
    kInAccountsBase,
    kSentDetailsBase,
    kAccountCopyBase,
    kOwnPageLinksBase,
    kOwnPageSongsBase,
  ];

  static String accountKey(String base, String accountId) =>
      '${base}_$accountId';

  /// Relay tips are small, but SharedPreferences is not a database — beyond
  /// this many archived tips the oldest fall off.
  static const relayHistoryCap = 1000;

  // --- Accounts registry ---

  /// Whether the profile without an account has band [id]. While a band moves
  /// into an account, both have it.
  bool hasBand(String id) =>
      readAccountsRegistry()?.accounts.any((band) => band.id == id) ?? false;

  /// Null means "never migrated/created" (a fresh install); a registry with
  /// NO accounts is a different answer — the artist removed the last local
  /// profile, and that removal must survive a reboot. Reading empty as null
  /// is how the boot migration used to mint the removed profile back.
  AccountsRegistry? readAccountsRegistry() {
    final raw = _getString(kAccounts);
    if (raw == null) return null;
    try {
      return AccountsRegistry.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAccountsRegistry(AccountsRegistry registry) async {
    for (final band in registry.accounts) {
      if (readSentProfile(band.id) == null) continue;
      final now = band.toJson();
      final before = readAccountsRegistry()
          ?.accounts
          .where((b) => b.id == band.id)
          .firstOrNull
          ?.toJson();
      _noteChange(band.id, [
        for (final key in {...now.keys, ...?before?.keys})
          if (now[key] != before?[key]) key,
      ]);
    }
    await _setString(kAccounts, jsonEncode(registry.toJson()));
    _accountsRegistryChanges.value++;
  }

  final _accountsRegistryChanges = ValueNotifier<int>(0);

  /// Fires after every write of the local registry — above all when a move
  /// into an account has taken its profiles off this device.
  Listenable get accountsRegistryChanges => _accountsRegistryChanges;

  // --- Accounts directory (device profiles: local + signed-in accounts) ---

  AccountsDirectory? readAccountsDirectory() {
    final raw = _getString(kAccountsDirectory);
    if (raw == null) return null;
    try {
      return AccountsDirectory.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Keeps [id] the open account for the next start, although another tab of this
  /// browser opened another one meanwhile.
  Future<void> reopenAccount(String id) async {
    final raw = _getShared(kAccountsDirectory);
    if (raw == null) return;
    try {
      final now = AccountsDirectory.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
      if (now.contains(id)) await saveAccountsDirectory(now.withActive(id));
    } catch (_) {}
  }

  Future<void> saveAccountsDirectory(AccountsDirectory directory) =>
      _setString(kAccountsDirectory, jsonEncode(directory.toJson()));

  /// Whether this band has any local data at all — used by the switcher's
  /// garbage collection of abandoned, never-configured bands. Deliberately
  /// checks every per-band key (including the relay-tip archive, which is
  /// the only record of those tips anywhere) so "empty" can never eat data.
  bool accountHasData(String accountId) =>
      _owned(accountId) &&
      accountKeyBases
          .any((base) => _prefs.containsKey(accountKey(base, accountId)));

  /// What an account's band keeps on this phone, too, under the same id: a set
  /// that was cut off, and the notes that a printed QR code is an old one.
  static const _staysHere = [
    kActiveSessionBase,
    kActiveCursorBase,
    kRelayLinkReplacedBase,
    kOldQrBase,
  ];

  /// Removes every local blob belonging to [accountId]. [moved] says that the
  /// band lives on in an account. The note of an old QR code goes there with it
  /// when the code is out of date: afterwards nobody could tell any more.
  Future<void> wipeAccount(String accountId, {bool moved = false}) async {
    if (!_owned(accountId)) return;
    final staysHere = {
      if (moved) ..._staysHere,
    };
    if (moved && readOldQr(accountId, inAccount: false) == null) {
      staysHere.remove(kOldQrBase);
    }
    // Every write starts at once. The note of [SentProfile] goes first, see
    // there.
    await Future.wait([
      if (readSentProfile(accountId) != null) clearSentProfile(accountId),
      for (final base in accountKeyBases)
        if (!staysHere.contains(base))
          _prefs.remove(accountKey(base, accountId)),
    ]);
  }

  /// Account ids whose keychain secrets still need deleting — recorded when
  /// a band was removed while the keychain was locked, retried at boot.
  /// Explicit tombstones, never inferred from registry absence: the keychain
  /// outlives prefs across reinstalls, and inferring would destroy secrets a
  /// fresh install merely doesn't know about yet.
  List<String> readPendingSecretWipes() =>
      _prefs.getStringList(_kPendingSecretWipes) ?? const [];

  Future<void> addPendingSecretWipe(String accountId) async {
    final wipes = readPendingSecretWipes();
    if (wipes.contains(accountId)) return;
    await _prefs.setStringList(_kPendingSecretWipes, [...wipes, accountId]);
  }

  Future<void> removePendingSecretWipe(String accountId) async {
    final wipes =
        readPendingSecretWipes().where((id) => id != accountId).toList();
    if (wipes.isEmpty) {
      await _prefs.remove(_kPendingSecretWipes);
    } else {
      await _prefs.setStringList(_kPendingSecretWipes, wipes);
    }
  }

  // --- Terms acceptance (no account) ---

  static const _kTermsAcceptance = 'terms_acceptance_v1';

  /// The last acceptance of the terms given on this device WITHOUT an account,
  /// by creating a tip page. An account's acceptance lives on its own
  /// users/{uid} doc instead. Null when nobody accepted anything here.
  Map<String, dynamic>? readTermsAcceptance() => _readMap(_kTermsAcceptance);

  Future<void> saveTermsAcceptance({
    required String version,
    required String language,
    required int acceptedAtMs,
  }) =>
      _setString(
        _kTermsAcceptance,
        jsonEncode({
          'version': version,
          'language': language,
          'acceptedAtMs': acceptedAtMs,
        }),
      );

  static const _kTermsNotice = 'terms_notice_v1';

  /// When this device first showed the "terms changed" notice WITHOUT an
  /// account, and for which version. An account's record lives on its own
  /// users/{uid} doc instead.
  Map<String, dynamic>? readTermsNotice() => _readMap(_kTermsNotice);

  Future<void> saveTermsNotice({
    required String version,
    required String language,
    required int firstShownAtMs,
  }) =>
      _setString(
        _kTermsNotice,
        jsonEncode({
          'version': version,
          'language': language,
          'firstShownAtMs': firstShownAtMs,
        }),
      );

  static const _kPendingTermsAcceptances = 'terms_acceptances_pending_v1';

  /// An acceptance the account [uid] gave on this device that the server has
  /// not confirmed. It exists so a failed write costs a retry and not a second
  /// question.
  Map<String, dynamic>? readPendingTermsAcceptance(String uid) =>
      switch (_readMap(_kPendingTermsAcceptances)?[uid]) {
        final Map<String, dynamic> pending => pending,
        _ => null,
      };

  Future<void> savePendingTermsAcceptance(
    String uid, {
    required String version,
    required String language,
    required int acceptedAtMs,
  }) =>
      _setString(
        _kPendingTermsAcceptances,
        jsonEncode({
          ...?_readMap(_kPendingTermsAcceptances),
          uid: {
            'version': version,
            'language': language,
            'acceptedAtMs': acceptedAtMs,
          },
        }),
      );

  Future<void> clearPendingTermsAcceptance(String uid) async {
    final all = _readMap(_kPendingTermsAcceptances);
    if (all == null || !all.containsKey(uid)) return;
    all.remove(uid);
    if (all.isEmpty) {
      await _prefs.remove(_kPendingTermsAcceptances);
    } else {
      await _setString(_kPendingTermsAcceptances, jsonEncode(all));
    }
  }

  static const _kNewsMarks = 'news_marks_v1';

  /// How far the artist got with each "What's new" entry, by entry id.
  Map<String, NewsMark> readNewsMarks() {
    final known = NewsMark.values.asNameMap();
    final marks = <String, NewsMark>{};
    for (final e in (_readMap(_kNewsMarks) ?? const {}).entries) {
      final mark = known[e.value];
      if (mark != null) marks[e.key] = mark;
    }
    return marks;
  }

  Future<void> saveNewsMarks(Map<String, NewsMark> marks) => _setString(
        _kNewsMarks,
        jsonEncode({for (final e in marks.entries) e.key: e.value.name}),
      );

  /// A stored JSON object, or null when it is absent or unreadable.
  Map<String, dynamic>? _readMap(String key) {
    final raw = _getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // --- Device identity ---

  static const _kDeviceId = 'device_id_v1';

  /// Stable per-device id, minted on first ask and never rotated — how the
  /// multi-device session coordination tells "my lease" from "someone
  /// else's". setString updates the in-memory cache synchronously, so the
  /// read-back is immediate; only the disk write is deferred.
  String deviceId() {
    final existing = _getString(_kDeviceId);
    if (existing != null) return _seen(existing);
    final random = Random.secure();
    final id = 'dev_${List.generate(
      20,
      (_) => random.nextInt(16).toRadixString(16),
    ).join()}';
    _setString(_kDeviceId, id);
    return _seen(id);
  }

  /// The id this copy of the app has seen in the storage. A browser may refuse
  /// to store one at all.
  String? _seenDeviceId;

  String _seen(String id) {
    if (_getShared(_kDeviceId) == id) _seenDeviceId = id;
    return id;
  }

  /// Whether a wipe in another tab of this browser has taken away [id], which
  /// was the id of this device.
  bool lostDeviceId(String id) =>
      _seenDeviceId == id && _getShared(_kDeviceId) != id;

  // --- Cloud profile: device-local prefs ---
  //
  // A signed-in account's band LIST lives in Firestore, but which band this
  // device is looking at does not: two devices on the same account can be on
  // different bands, and syncing the choice would make them fight.

  static const kActiveCloudBandBase = 'active_band_v1';

  String? readActiveCloudBand(String uid) =>
      _getString('${kActiveCloudBandBase}_$uid');

  Future<void> saveActiveCloudBand(String uid, String bandId) =>
      _setString('${kActiveCloudBandBase}_$uid', bandId);

  /// Ending a venue session forgets even WHICH band the artist was on —
  /// nothing of theirs stays behind on a public device.
  Future<void> clearActiveCloudBand(String uid) async {
    await _prefs.remove('${kActiveCloudBandBase}_$uid');
  }

  // --- Sets that were stopped here and are not finished in the account ---
  //
  // One key per set: two tabs share this storage but not what they have read
  // of it, and one list would let the second tab drop a set of the first.

  static const _kStoppedSetBase = 'stopped_set_v1_';

  static String _stoppedSetKey(String uid, String sessionId) =>
      '$_kStoppedSetBase$uid/$sessionId';

  /// Every stopped set on this device, the oldest start first.
  List<StoppedSet> readStoppedSets() => [
        for (final key in _prefs.getKeys())
          if (key.startsWith(_kStoppedSetBase))
            if (_readMap(key) case final json?) ?StoppedSet.fromJson(json),
      ]..sort((a, b) => a.session.startedAt.compareTo(b.session.startedAt));

  bool hasStoppedSet(String uid, String sessionId) =>
      _prefs.containsKey(_stoppedSetKey(uid, sessionId));

  Future<void> saveStoppedSet(StoppedSet set) => _setString(
      _stoppedSetKey(set.uid, set.session.id), jsonEncode(set.toJson()));

  Future<void> removeStoppedSet(String uid, String sessionId) =>
      _prefs.remove(_stoppedSetKey(uid, sessionId));

  /// With [leaveNotes] the end of each set stays, as a [StoppedSetNote].
  /// Without it older notes go, too, and so does each [PageToClose].
  Future<void> forgetStoppedSets(String uid, {bool leaveNotes = false}) async {
    if (leaveNotes) {
      for (final set in readStoppedSets()) {
        if (set.uid != uid) continue;
        try {
          await _setString(_stoppedSetNoteKey(uid, set.session.id),
              jsonEncode(set.note.toJson()));
        } catch (e) {
          // A full storage. What holds fans' names goes in any case.
          debugPrint('stopped set: no note: ${e.runtimeType}');
        }
      }
    }
    for (final key in _prefs.getKeys().toList()) {
      if (key.startsWith('$_kStoppedSetBase$uid/') ||
          !leaveNotes &&
              (key.startsWith('$_kStoppedSetNoteBase$uid/') ||
                  key.startsWith('$_kPageToCloseBase$uid/'))) {
        await _prefs.remove(key);
      }
    }
  }

  static const _kStoppedSetNoteBase = 'set_to_end_v1_';

  static String _stoppedSetNoteKey(String uid, String sessionId) =>
      '$_kStoppedSetNoteBase$uid/$sessionId';

  List<StoppedSetNote> readStoppedSetNotes() => [
        for (final key in _prefs.getKeys())
          if (key.startsWith(_kStoppedSetNoteBase))
            if (_readMap(key) case final json?) ?StoppedSetNote.fromJson(json),
      ];

  bool hasStoppedSetNote(String uid, String sessionId) =>
      _prefs.containsKey(_stoppedSetNoteKey(uid, sessionId));

  Future<void> removeStoppedSetNote(String uid, String sessionId) =>
      _prefs.remove(_stoppedSetNoteKey(uid, sessionId));

  // One per band: a later set of the band has the same page.
  static const _kPageToCloseBase = 'page_to_close_v1_';

  static String _pageToCloseKey(String owner, String bandId) =>
      '$_kPageToCloseBase$owner/$bandId';

  List<PageToClose> readPagesToClose() => [
        for (final key in _prefs.getKeys())
          if (key.startsWith(_kPageToCloseBase)) ?_pageToClose(key),
      ];

  PageToClose? _pageToClose(String key) => switch (_readMap(key)) {
        {
          'owner': final String owner,
          'bandId': final String bandId,
          'sessionId': final String sessionId,
          'endedAt': final int endedAt,
        } =>
          (
            owner: owner,
            bandId: bandId,
            sessionId: sessionId,
            endedAt: DateTime.fromMillisecondsSinceEpoch(endedAt),
          ),
        _ => null,
      };

  /// Whether [page] still waits, and no later set has taken its place.
  bool hasPageToClose(PageToClose page) =>
      _pageToClose(_pageToCloseKey(page.owner, page.bandId))?.sessionId ==
      page.sessionId;

  Future<void> savePageToClose(PageToClose page) => _setString(
      _pageToCloseKey(page.owner, page.bandId),
      jsonEncode({
        'owner': page.owner,
        'bandId': page.bandId,
        'sessionId': page.sessionId,
        'endedAt': page.endedAt.millisecondsSinceEpoch,
      }));

  Future<void> removePageToClose(String owner, String bandId) =>
      _prefs.remove(_pageToCloseKey(owner, bandId));

  // --- Pending local→cloud upload ---
  //
  // Set BEFORE the first byte of a local-bands upload leaves the device, so
  // a crash mid-upload is visible at the next boot and the upload resumes
  // instead of stranding half the bands in the cloud. Cleared only after
  // the upload committed AND the local copies were wiped.

  static const _kCloudUploadPending = 'cloud_upload_pending_v1';

  ({String uid, List<String> bandIds})? readCloudUploadPending() {
    final raw = _getString(_kCloudUploadPending);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (
        uid: json['uid'] as String,
        bandIds: [
          for (final id in json['bandIds'] as List? ?? const [])
            if (id is String) id,
        ],
      );
    } catch (_) {
      return null;
    }
  }

  /// The unfinished upload into account [uid] does not resume, and the next one
  /// moves what the artist picks then. That the account may have a band stays
  /// known when it was sent ([noteSending]). Of an upload of an older version
  /// nobody knows, so that counts for all.
  Future<void> endCloudUpload(String uid) async {
    final upload = readCloudUploadPending();
    if (upload?.uid != uid) return;
    final here = readAccountsRegistry();
    for (final id in upload!.bandIds) {
      if ((here?.contains(id) ?? false) &&
          (!_uploadNotesCopies || _accountCopies(id).containsKey(uid))) {
        await noteInAccount(uid, id);
      }
    }
    await clearCloudUploadPending();
  }

  /// Account [uid] is not on this device any more: its unfinished upload ends,
  /// and a later sign-in asks about those profiles again.
  Future<void> dropCloudUpload(String uid) async {
    final upload = readCloudUploadPending();
    if (upload?.uid != uid) return;
    await endCloudUpload(uid);
    await forgetCloudUploadOffered(uid, upload!.bandIds.toSet());
  }

  Future<void> saveCloudUploadPending(String uid, List<String> bandIds) =>
      _setString(_kCloudUploadPending,
          jsonEncode({'uid': uid, 'bandIds': bandIds, 'notesCopies': true}));

  /// Whether the unfinished upload notes each band before it sends it
  /// ([noteSending]). One of an older version did not, and nobody knows how far
  /// it got.
  bool get _uploadNotesCopies =>
      _readMap(_kCloudUploadPending)?['notesCopies'] == true;

  Future<void> clearCloudUploadPending() async {
    await _prefs.remove(_kCloudUploadPending);
  }

  // --- "Save your profile" ---
  //
  // Not the pending upload above, on purpose: a version of the app without
  // "Save your profile" would finish that one behind the artist's back and
  // leave the phone without a profile. It does not know this record, and simply
  // opens the profile on the phone.

  static const _kProfileSave = 'profile_save_v1';

  ProfileSaveRecord? readProfileSave() {
    final json = _readMap(_kProfileSave);
    if (json == null) return null;
    try {
      return ProfileSaveRecord.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfileSave(ProfileSaveRecord record) =>
      _setString(_kProfileSave, jsonEncode(record.toJson()));

  Future<void> clearProfileSave() async {
    await _prefs.remove(_kProfileSave);
  }

  static const _kSentProfileBase = 'sent_profile_v1';

  /// Null when nothing of the band was sent.
  SentProfile? readSentProfile(String bandId) {
    final json = _readMap(accountKey(_kSentProfileBase, bandId));
    if (json == null) return null;
    try {
      return SentProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSentProfile(String bandId, SentProfile sent) =>
      _setString(accountKey(_kSentProfileBase, bandId), jsonEncode(sent.toJson()));

  Future<void> clearSentProfile(String bandId) async {
    await _prefs.remove(accountKey(_kSentProfileBase, bandId));
  }

  /// [fields] of a band that is on its way into an account change on this phone.
  /// Nothing waits here: whoever saves can read the new value at once.
  void _noteChange(String bandId, List<String> fields) {
    final sent = fields.isEmpty ? null : readSentProfile(bandId);
    if (sent == null) return;
    unawaited(saveSentProfile(
        bandId, sent.changed(fields, DateTime.now().millisecondsSinceEpoch)));
  }

  /// The local profiles that are worth keeping: they have a name or data.
  List<BandAccount> bandsWorthKeeping() => [
        for (final band
            in readAccountsRegistry()?.accounts ?? const <BandAccount>[])
          if (band.name.trim().isNotEmpty || accountHasData(band.id)) band,
      ];

  /// Notes that change without the artist: when the tip page was read, what the
  /// accounts have, and what is on their page.
  static const _noContent = [
    kRelaySeenAtBase,
    kInAccountsBase,
    kSentDetailsBase,
    kAccountCopyBase,
    kOwnPageSongsBase,
  ];

  /// What band [accountId] holds on this phone, to tell whether it changed.
  String bandContent(String accountId) => jsonEncode([
        readAccountsRegistry()
            ?.accounts
            .where((b) => b.id == accountId)
            .firstOrNull
            ?.toJson(),
        for (final base in accountKeyBases)
          if (!_noContent.contains(base) && !_staysHere.contains(base))
            _prefs.get(accountKey(base, accountId))?.toString(),
      ]);

  // --- Cards on Home that take a "Not now" ---
  //
  // It counts per card and profile. The card stays away until the next set on
  // this phone has ended.

  static const _kLaterBase = 'later_card_v1_';
  static const _kSetsEnded = 'sets_ended_v1';

  int readSetsEnded() => _prefs.getInt(_kSetsEnded) ?? 0;

  Future<void> noteSetEnded() =>
      _prefs.setInt(_kSetsEnded, readSetsEnded() + 1);

  /// How often the artist said "Not now" to [card], and after how many sets the
  /// last time.
  ({int times, int sets}) readLater(String card) {
    final json = _readMap('$_kLaterBase$card');
    return (
      times: (json?['times'] as num?)?.toInt() ?? 0,
      sets: (json?['sets'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> noteLater(String card) => _setString(
      '$_kLaterBase$card',
      jsonEncode({
        'times': readLater(card).times + 1,
        'sets': readSetsEnded(),
      }));

  // --- The Home Screen step ---

  static const _kHomeScreenStep = 'home_screen_step_v1';

  /// Null before a profile was saved, true while the step still has to be
  /// shown, false once it was.
  bool? readHomeScreenStepDue() => _prefs.getBool(_kHomeScreenStep);

  Future<void> saveHomeScreenStepDue(bool due) =>
      _prefs.setBool(_kHomeScreenStep, due);

  // --- The way to Stripe and back ---
  //
  // Written when the artist opens Stripe to create a key, and read when the app
  // starts again meanwhile. It never holds a key.

  static const _kStripeTrip = 'stripe_trip_v1';

  ({String bandId, int atMs})? readStripeTrip() =>
      switch (_readMap(_kStripeTrip)) {
        {'bandId': final String bandId, 'atMs': final int atMs} =>
          (bandId: bandId, atMs: atMs),
        _ => null,
      };

  Future<void> saveStripeTrip(String bandId, int atMs) => _setString(
      _kStripeTrip, jsonEncode({'bandId': bandId, 'atMs': atMs}));

  Future<void> clearStripeTrip() async {
    await _prefs.remove(_kStripeTrip);
  }

  /// The key for band [bandId] is saved, so the artist is not at Stripe for it
  /// any more.
  Future<void> endStripeTripOf(String bandId) async {
    if (readStripeTrip()?.bandId == bandId) await clearStripeTrip();
  }

  // --- Pending web redirect sign-in ---
  //
  // Written BEFORE the browser is handed to Apple/Google and consumed exactly
  // once on the way back (see PendingRedirect). The reload destroys every bit
  // of in-memory state, so this is the only thread connecting the two halves
  // of a web sign-in.

  static const _kPendingRedirect = 'pending_redirect_v1';

  PendingRedirect? readPendingRedirect() {
    final raw = _getShared(_kPendingRedirect);
    if (raw == null) return null;
    try {
      return PendingRedirect.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePendingRedirect(PendingRedirect pending) =>
      _setString(_kPendingRedirect, jsonEncode(pending.toJson()));

  Future<void> clearPendingRedirect() async {
    await _prefs.remove(_kPendingRedirect);
  }

  /// The local profiles [uid] was already offered the local→cloud upload
  /// FOR — declining is an answer, and re-asking about the same profiles on
  /// every sign-in is nagging. Per profile, not per account: a profile
  /// created after the answer is a NEW question, and an account-wide flag
  /// read as "asked, ever" is how such a profile stayed stranded on the
  /// device with no way over. (The old boolean under `_v1` couldn't say
  /// WHICH profiles it covered, so it is deliberately ignored: an account
  /// that answered under it gets asked once more, and this time the answer
  /// is recorded per profile.)
  List<String> readCloudUploadOfferedBands(String uid) =>
      _prefs.getStringList('cloud_upload_offered_v2_$uid') ?? const [];

  Future<void> markCloudUploadOffered(String uid, List<String> bandIds) =>
      _prefs.setStringList('cloud_upload_offered_v2_$uid',
          {...readCloudUploadOfferedBands(uid), ...bandIds}.toList());

  /// The move of [bandIds] was cut off: the next sign-in asks about them again.
  Future<void> forgetCloudUploadOffered(String uid, Set<String> bandIds) =>
      _prefs.setStringList('cloud_upload_offered_v2_$uid', [
        for (final id in readCloudUploadOfferedBands(uid))
          if (!bandIds.contains(id)) id,
      ]);

  /// Whether a payment method was disconnected from this band. It stays until
  /// the band is deleted, so a band that was in use never reads as unfinished.
  bool readHadPaymentMethod(String accountId) =>
      _owned(accountId) &&
      _prefs.containsKey(accountKey(kHadPaymentMethodBase, accountId));

  /// Written before the jar under [jarBase] goes: a crash between the two must
  /// not leave the band without either.
  Future<void> _noteHadPaymentMethod(String accountId, String jarBase) async {
    if (!_prefs.containsKey(accountKey(jarBase, accountId))) return;
    await _prefs.setBool(accountKey(kHadPaymentMethodBase, accountId), true);
  }

  // --- Tip jar ---

  TipJar? readTipJar(String accountId) {
    if (!_owned(accountId)) return null;
    final raw = _getString(accountKey(kTipJarBase, accountId));
    if (raw == null) return null;
    try {
      return TipJar.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTipJar(String accountId, TipJar jar) async {
    if (!_owned(accountId)) return;
    _noteChange(accountId, ['tipJar']);
    await _setString(
        accountKey(kTipJarBase, accountId), jsonEncode(jar.toJson()));
  }

  Future<void> clearTipJar(String accountId) async {
    if (!_owned(accountId)) return;
    _noteChange(accountId, ['tipJar']);
    await Future.wait([
      _noteHadPaymentMethod(accountId, kTipJarBase),
      _prefs.remove(accountKey(kTipJarBase, accountId)),
    ]);
  }

  // --- Relay jar (connected mode) ---

  RelayJar? readRelayJar(String accountId) {
    if (!_owned(accountId)) return null;
    final raw = _getString(accountKey(kRelayJarBase, accountId));
    if (raw == null) return null;
    try {
      return RelayJar.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRelayJar(String accountId, RelayJar jar) async {
    if (!_owned(accountId)) return;
    _noteChange(accountId, ['relayJar']);
    await _setString(
        accountKey(kRelayJarBase, accountId), jsonEncode(jar.toJson()));
  }

  Future<void> clearRelayJar(String accountId) async {
    if (!_owned(accountId)) return;
    _noteChange(accountId, ['relayJar']);
    await Future.wait([
      _noteHadPaymentMethod(accountId, kRelayJarBase),
      _prefs.remove(accountKey(kRelayJarBase, accountId)),
      _prefs.remove(accountKey(kRelaySeenAtBase, accountId)),
    ]);
  }

  /// When (ms since epoch) the relay was last told the artist had seen
  /// everything — the keep-alive/seen marker for this band's jar.
  int? readRelaySeenAt(String accountId) => _owned(accountId)
      ? _prefs.getInt(accountKey(kRelaySeenAtBase, accountId))
      : null;

  Future<void> writeRelaySeenAt(String accountId, int ms) async {
    if (!_owned(accountId)) return;
    await _prefs.setInt(accountKey(kRelaySeenAtBase, accountId), ms);
  }

  Future<void> clearRelaySeenAt(String accountId) async {
    if (!_owned(accountId)) return;
    await _prefs.remove(accountKey(kRelaySeenAtBase, accountId));
  }

  /// The device-local presented-tips watermark (#71): the `createdAt` (ms)
  /// of the newest tip THIS device has actually shown on stage for the band,
  /// plus the ids of the tips sitting AT that exact millisecond.
  ///
  /// Cloud sessions ingest from a durable subcollection that redelivers the
  /// whole session on every attach, so "new to this device" cannot be read
  /// off arrival — it is durable-collection-vs-this. The contract, inherited
  /// from the repo's cache-first discipline: the watermark advances ONLY
  /// when tips are actually presented here (never on listener attach, and
  /// never to "now" because a snapshot — least of all a from-cache one —
  /// seemed to carry nothing new). Seeded to "now" when a cloud session
  /// first runs on a band with no watermark, so a reinstalled device renders
  /// the backlog without a stale confetti storm.
  ///
  /// The boundary ids exist because timestamps alone cannot referee their
  /// own millisecond: Stripe stamps tips at SECOND resolution, so two tips
  /// of a busy second routinely share a `createdAt` across two ingest
  /// batches — a bare `<=` cut would mute the second one's celebration
  /// mid-set (money silently appearing), and a bare `<` would re-celebrate
  /// the newest presented tip on every rejoin. With the ids, a same-ms tip
  /// is muted iff THIS device already presented that exact tip.
  ({int ms, List<String> ids})? readTipsPresented(String accountId) {
    if (!_owned(accountId)) return null;
    final raw = _getString(accountKey(kTipsPresentedAtBase, accountId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final ms = json['ms'];
      if (ms is! num) return null;
      return (
        ms: ms.toInt(),
        ids: [
          if (json['ids'] is List)
            for (final id in json['ids'] as List)
              if (id is String) id,
        ],
      );
    } catch (_) {
      return null; // a malformed mark re-seeds — one quiet backlog, no crash
    }
  }

  Future<void> writeTipsPresented(
      String accountId, int ms, List<String> ids) async {
    if (!_owned(accountId)) return;
    await _setString(accountKey(kTipsPresentedAtBase, accountId),
        jsonEncode({'ms': ms, 'ids': ids}));
  }

  // --- Stripe, as far as this device goes ---

  /// What this device still has to do, or must not do, with the Stripe key it
  /// holds for a band. Never the key itself.
  StripeDeviceState readStripeDeviceState(String bandId) {
    final raw = _owned(bandId)
        ? _getString(accountKey(kStripeDeviceStateBase, bandId))
        : null;
    if (raw == null) return const StripeDeviceState();
    try {
      return StripeDeviceState.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const StripeDeviceState();
    }
  }

  Future<void> saveStripeDeviceState(
      String bandId, StripeDeviceState state) async {
    if (!_owned(bandId)) return;
    await _setString(accountKey(kStripeDeviceStateBase, bandId),
        jsonEncode(state.toJson()));
  }

  static const _kStripeKeyBandsBase = 'stripe_key_bands_v1_';
  static String _stripeKeyBands(String uid) => '$_kStripeKeyBandsBase$uid';

  /// The accounts this device may hold a Stripe key of, signed in or not.
  Set<String> readStripeKeyAccounts() => {
        for (final key in _prefs.getKeys())
          if (key.startsWith(_kStripeKeyBandsBase))
            key.substring(_kStripeKeyBandsBase.length),
      };

  /// The bands of account [uid] this device ever saved a Stripe key for, or a
  /// note about a webhook ([StripeKeyController.askForWebhook]). A
  /// sign-out or a revoke wipes these too: before the first cloud data has
  /// arrived, the account's own band list is empty.
  List<String> readStripeKeyBands(String uid) =>
      _prefs.getStringList(_stripeKeyBands(uid)) ?? const [];

  /// The bands that are not only account [uid]'s: the profile without an
  /// account or another account here has them, too. An upload keeps a band's
  /// id, so one that was cut off leaves the band, and its one key, with both.
  Set<String> bandsBesides(String uid) => {
        for (final band
            in readAccountsRegistry()?.accounts ?? const <BandAccount>[])
          band.id,
        for (final other in readStripeKeyAccounts())
          if (other != uid) ...readStripeKeyBands(other),
      };

  /// Whether an account may have band [bandId] of the profile without one, too:
  /// an upload that was cut off leaves it with both. The account may have only a
  /// part of it, or nothing yet ([accountsThatTookAll]).
  bool accountHasToo(String bandId) =>
      (readCloudUploadPending()?.bandIds.contains(bandId) ?? false) ||
      _savedInto(bandId).isNotEmpty ||
      _inAccounts(bandId).isNotEmpty ||
      readStripeKeyAccounts()
          .any((uid) => readStripeKeyBands(uid).contains(bandId));

  /// The accounts that took all of band [bandId] of the profile without one:
  /// an upload took the whole band, and no tip has come to the history here
  /// since. The band can be gone from there by now, so nobody may promise a
  /// copy because of this note alone.
  List<String> accountsThatTookAll(String bandId) {
    if (hasActiveSession(bandId)) return const [];
    final now = historyMark(bandId);
    return [
      for (final MapEntry(key: uid, value: took)
          in _inAccounts(bandId).entries)
        if (took == now) uid,
    ];
  }

  /// Changes with every change of the band's history on this device.
  String historyMark(String bandId) => sha256
      .convert(utf8.encode(jsonEncode([
        _getString(accountKey(kHistoryBase, bandId)),
        _getString(accountKey(kRelayHistoryBase, bandId)),
      ])))
      .toString();

  /// Changes with every change of the details of band [bandId]: its entry in the
  /// list, its settings and its payment methods. Sets and tips are no details,
  /// and neither is the goal of the last set: that one goes up alone.
  String detailsMark(String bandId) => _mark([
        for (final band
            in readAccountsRegistry()?.accounts ?? const <BandAccount>[])
          if (band.id == bandId) band.toJson(),
        for (final base in const [kTipJarBase, kRelayJarBase])
          _getString(accountKey(base, bandId)),
        _settingsWithoutGoal(bandId),
        readHadPaymentMethod(bandId),
      ]);

  /// As they are stored, or marks from before would not fit any more. The first
  /// goal of a band saves settings that say nothing else.
  String? _settingsWithoutGoal(String bandId) {
    final key = accountKey(kBandSettingsBase, bandId);
    final settings = _readMap(key);
    final rest = settings?['lastGoalMinor'] == null
        ? _getString(key)
        : jsonEncode(
            {...settings!, 'lastGoalMinor': null}..remove('lastGoalIn'));
    return rest == _noSettings ? null : rest;
  }

  static final _noSettings = jsonEncode(const BandSettings().toJson());

  /// Changes with every change of what an upload sends of band [bandId].
  String uploadMark(String bandId) => _mark([
        detailsMark(bandId),
        readBandSettings(bandId).lastGoalMinor,
        historyMark(bandId),
      ]);

  static String _mark(Object? of) =>
      sha256.convert(utf8.encode(jsonEncode(of))).toString();

  Map<String, dynamic> _sentDetails(String bandId) =>
      _readMap(accountKey(kSentDetailsBase, bandId)) ?? const {};

  /// The details of band [bandId] that account [uid] has confirmed last, as
  /// [detailsMark], the goal it got, and whether it has confirmed the secret of
  /// the tip page, too. Null when it has none from here.
  ({String details, bool secret, int? goal})? readSentDetails(
          String uid, String bandId) =>
      switch (_sentDetails(bandId)[uid]) {
        {
          'details': final String details,
          'secret': final bool secret,
        } && final Map<String, dynamic> sent =>
          (
            details: details,
            secret: secret,
            goal: (sent['goal'] as num?)?.toInt(),
          ),
        _ => null,
      };

  Future<void> noteSentDetails(String uid, String bandId,
          {required String details, int? goal, bool secret = false}) =>
      _setString(
          accountKey(kSentDetailsBase, bandId),
          jsonEncode({
            ..._sentDetails(bandId),
            uid: {'details': details, 'secret': secret, 'goal': ?goal},
          }));

  bool hasActiveSession(String bandId) =>
      _prefs.containsKey(accountKey(kActiveSessionBase, bandId));

  /// Takes band [bandId] off the profile without an account, because an account
  /// has all of it now. The list and the data go in one step for the rest of the app: a
  /// change that came in between would be lost.
  Future<void> removeBand(String bandId) async {
    final registry = readAccountsRegistry();
    // The list first: when the app ends in between, what is left of the band
    // must not look like one that the artist changed.
    await Future.wait([
      if (registry != null) saveAccountsRegistry(registry.withoutBand(bandId)),
      wipeAccount(bandId, moved: true),
    ]);
  }

  /// The accounts that have band [bandId], too, each with the [historyMark] of
  /// what it got. That is empty when nobody knows whether it got all. It
  /// outlives their sign-out.
  Map<String, String> _inAccounts(String bandId) {
    final raw = _getString(accountKey(kInAccountsBase, bandId));
    if (raw == null) return const {};
    try {
      return (jsonDecode(raw) as Map).cast<String, String>();
    } catch (_) {
      return const {};
    }
  }

  /// Account [uid] has band [bandId], too. Only an upload that took all of it
  /// passes the [history] it took.
  Future<void> noteInAccount(String uid, String bandId,
      {String? history}) async {
    final known = _inAccounts(bandId);
    if (!_owned(bandId) || history == null && known.containsKey(uid)) return;
    await _setString(accountKey(kInAccountsBase, bandId),
        jsonEncode({...known, uid: history ?? ''}));
  }

  /// Account [uid] has no band [bandId], or not any more.
  Future<void> forgetInAccount(String uid, String bandId) async {
    await _saveAccountCopies(bandId, {..._accountCopies(bandId)}..remove(uid));
    final left = {..._inAccounts(bandId)}..remove(uid);
    final key = accountKey(kInAccountsBase, bandId);
    left.isEmpty
        ? await _prefs.remove(key)
        : await _setString(key, jsonEncode(left));
    final sent = {..._sentDetails(bandId)};
    if (sent.remove(uid) == null) return;
    await _setString(accountKey(kSentDetailsBase, bandId), jsonEncode(sent));
  }

  /// What the accounts use for band [bandId] of the profile without one, by
  /// account. No key is in it. It outlives their sign-out.
  Map<String, _AccountCopy> _accountCopies(String bandId) {
    final json = _readMap(accountKey(kAccountCopyBase, bandId));
    try {
      return {
        for (final MapEntry(:key, :value) in (json ?? const {}).entries)
          key: _AccountCopy.fromJson(value as Map<String, dynamic>),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<void> _saveAccountCopies(
      String bandId, Map<String, _AccountCopy> copies) async {
    final key = accountKey(kAccountCopyBase, bandId);
    if (copies.isEmpty) {
      if (_prefs.containsKey(key)) await _prefs.remove(key);
      return;
    }
    final next = jsonEncode(copies);
    if (_getString(key) != next) await _setString(key, next);
  }

  /// The accounts that have band [bandId], too, or may have it, as far as
  /// something else than their copies tells.
  Set<String> _accountsWith(String bandId) {
    final upload = readCloudUploadPending();
    return {
      ..._inAccounts(bandId).keys,
      for (final uid in readStripeKeyAccounts())
        if (readStripeKeyBands(uid).contains(bandId)) uid,
      if (upload != null &&
          upload.bandIds.contains(bandId) &&
          !_uploadNotesCopies)
        upload.uid,
    };
  }

  /// The accounts "Save your profile" has sent band [bandId] to. What of it has
  /// arrived, these notes do not say.
  Set<String> _savedInto(String bandId) => {
        ?readSentProfile(bandId)?.uid,
        if (readProfileSave() case final save?
            when save.sent.contains(bandId))
          save.uid,
      };

  /// The accounts that have band [bandId], too, or may have it.
  Set<String> accountsWithCopy(String bandId) => {
        ..._accountCopies(bandId).keys,
        ..._accountsWith(bandId),
        ..._savedInto(bandId),
      };

  /// What the copy of band [bandId] in an account uses, for the profile without
  /// one. The accounts [besides] do not count. Everything in the app but the
  /// upload asks [accountCopyProvider], which knows them.
  OtherCopy accountCopy(String bandId, {Set<String> besides = const {}}) {
    final copies = {..._accountCopies(bandId)}
      ..removeWhere((uid, _) => besides.contains(uid));
    final accounts = accountsWithCopy(bandId)..removeAll(besides);
    final saved = _savedInto(bandId);
    final unknown = accounts
        .any((uid) => !copies.containsKey(uid) || saved.contains(uid));
    return OtherCopy(
      uses: {for (final copy in copies.values) ...copy.uses},
      maybe: {for (final copy in copies.values) ...copy.maybe},
      exists: accounts.isNotEmpty,
      unknown: unknown,
      tipJar: copies.values.map((copy) => copy.tipJar).nonNulls.firstOrNull,
      songLinks: {for (final copy in copies.values) ...copy.songLinks},
      offer: _joinedOffers([for (final copy in copies.values) copy.offer],
          whole: !unknown),
    );
  }

  /// What the accounts sell together. An older version noted nothing.
  static SongOffer _joinedOffers(List<SongOffer?> offers,
      {required bool whole}) {
    final known = offers.nonNulls;
    final currency = known.map((offer) => offer.currency).nonNulls.firstOrNull;
    final joined = [
      for (final offer in known)
        if (offer.currency == null || offer.currency == currency) offer,
    ];
    return SongOffer(
      prices: {for (final offer in joined) ...offer.prices},
      methods: {for (final offer in joined) ...offer.methods},
      currency: currency,
      links: {for (final offer in joined) ...offer.links},
      whole: whole &&
          offers.every((offer) => offer?.whole ?? false) &&
          joined.length == offers.length,
    );
  }

  /// The page of band [bandId] shows what its account sells now: [offer], and the
  /// songs with one of [songLinks].
  Future<void> noteAccountSells(String bandId, SongOffer offer,
          Map<String, StripeSongLink> songLinks) =>
      _saveAccountCopies(bandId, {
        for (final MapEntry(key: uid, value: copy)
            in _accountCopies(bandId).entries)
          uid: _AccountCopy(
              uses: copy.uses,
              maybe: copy.maybe,
              tipJar: copy.tipJar,
              songLinks: songLinks,
              offer: offer),
      });

  /// What band [bandId] of the profile without an account uses.
  Set<String> _usedHere(String bandId) => {
        ?readTipJar(bandId)?.paymentLinkId,
        ...readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
        ?readRelayJar(bandId)?.jarId,
      };

  /// The profile without an account as the other copy of band [bandId].
  OtherCopy copyWithoutAccount(String bandId) =>
      readAccountsRegistry()?.contains(bandId) ?? false
          ? OtherCopy(exists: true, uses: _usedHere(bandId))
          : const OtherCopy();

  /// The card links that band [bandId] of the profile without an account has put
  /// on a live.tips page an account uses, too: the address of each, and its id.
  Map<String, String> readOwnPageLinks(String bandId) {
    try {
      return (_readMap(accountKey(kOwnPageLinksBase, bandId)) ?? const {})
          .cast<String, String>();
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveOwnPageLinks(
      String bandId, Map<String, String> links) async {
    if (!_owned(bandId) || mapEquals(links, readOwnPageLinks(bandId))) return;
    await _setString(accountKey(kOwnPageLinksBase, bandId), jsonEncode(links));
  }

  /// What band [bandId] of the profile without an account has put on such a page.
  /// Null when nobody noted it, or when it is about another page than [jarId]: an
  /// older version did not note it.
  OwnSongs? readOwnPageSongs(String bandId, {String? jarId}) {
    try {
      final json = _readMap(accountKey(kOwnPageSongsBase, bandId));
      return jarId != null && json?['jarId'] != jarId
          ? null
          : OwnSongs.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveOwnPageSongs(
      String bandId, String jarId, OwnSongs songs) async {
    final key = accountKey(kOwnPageSongsBase, bandId);
    final next = jsonEncode({'jarId': jarId, ...songs.toJson()});
    if (!_owned(bandId) || _getString(key) == next) return;
    await _setString(key, next);
  }

  /// An older version did not note what band [bandId] put on the page. Before the
  /// artist changes anything here that is what the band sells.
  Future<void> _noteOldPageSongs(String bandId) async {
    final page = readRelayJar(bandId);
    if (page == null ||
        accountsWithCopy(bandId).isEmpty ||
        readOwnPageSongs(bandId, jarId: page.jarId) != null) {
      return;
    }
    final songs = readBandSettings(bandId).songRequests;
    final sold = songs.enabled && songs.pricedIn(page.currency);
    await saveOwnPageSongs(
        bandId,
        page.jarId,
        OwnSongs(
          prices: {
            if (sold)
              for (final song in songs.songs)
                song.id: {song.priceMinor ?? songs.defaultPriceMinor},
          },
          links: {
            if (sold)
              for (final song in songs.songs) ?song.stripe?.url,
          },
          methods: {if (sold) ...songs.methods},
        ));
  }

  /// An older version sent bands to an account and did not note what
  /// ([noteSending]). Everything such a band uses here now, or has replaced since,
  /// may be the account's. What it gets from now on is not. To be run at the
  /// start, and before an unfinished upload goes on.
  Future<void> noteOldCopies() async {
    for (final band
        in readAccountsRegistry()?.accounts ?? const <BandAccount>[]) {
      final known = _accountCopies(band.id);
      final notes = readStripeDeviceState(band.id);
      for (final uid in _accountsWith(band.id)) {
        if (known.containsKey(uid)) continue;
        await noteSending(uid, band.id,
            also: {...notes.replacedLinks, ...notes.leavingLinks},
            earlier: true);
      }
      await _noteOldPageSongs(band.id);
    }
  }

  /// Right before band [bandId] is sent to account [uid]: from here on it may be
  /// there. [also] are other links that may be. When it was sent [earlier], the
  /// account may sell other songs by now, and no guess is noted.
  Future<void> noteSending(String uid, String bandId,
      {Set<String> also = const {}, bool earlier = false}) {
    final copies = _accountCopies(bandId);
    final before = copies[uid] ?? const _AccountCopy();
    return _saveAccountCopies(bandId, {
      ...copies,
      uid: _AccountCopy(
          uses: before.uses,
          maybe: {...before.maybe, ..._usedHere(bandId), ...also},
          tipJar: before.tipJar ?? readTipJar(bandId),
          songLinks: {
            ...soldLinks(readBandSettings(bandId).songRequests),
            ...before.songLinks,
          },
          offer: before.offer ??
              (earlier
                  ? null
                  : SongOffer.of(readBandSettings(bandId).songRequests))),
    });
  }

  /// Account [uid] has taken what was sent. It uses the tip link [tipJar] and
  /// the links of [songs] now, which can be others than the profile's.
  Future<void> noteArrived(String uid, String bandId,
      {required TipJar? tipJar, required SongRequestSettings? songs}) async {
    final copies = _accountCopies(bandId);
    final sent = copies[uid];
    if (sent == null) return;
    await _saveAccountCopies(bandId, {
      ...copies,
      uid: _AccountCopy(
          uses: {
            ...sent.uses,
            ...sent.maybe,
            ?tipJar?.paymentLinkId,
            ...?songs?.stripeLinkTargets.keys,
          },
          tipJar: tipJar,
          songLinks: soldLinks(songs),
          offer: SongOffer.of(songs)),
    });
  }

  /// Stripe says that [link], which an account sells band [bandId] with, is off:
  /// it does not come back onto the page from here.
  Future<void> noteLinkOff(String bandId, String link) =>
      _saveAccountCopies(bandId, {
        for (final MapEntry(key: uid, value: copy)
            in _accountCopies(bandId).entries)
          uid: _AccountCopy(
              uses: copy.uses,
              maybe: copy.maybe,
              tipJar: copy.tipJar?.paymentLinkId == link ? null : copy.tipJar,
              songLinks: {...copy.songLinks}
                ..removeWhere((_, sold) => sold.paymentLinkId == link),
              offer: copy.offer),
      });

  /// The links that the songs of [requests] are sold with, by song.
  static Map<String, StripeSongLink> soldLinks(
          SongRequestSettings? requests) =>
      {
        if (requests != null &&
            requests.enabled &&
            requests.methods.contains('stripe'))
          for (final song in requests.songs)
            if (song.stripe case final link?)
              if (link.currency ?? requests.currency case final currency?
                  when requests.pricedIn(currency) &&
                      requests.linkChargesPriceOf(song, currency))
                song.id: link.inCurrency(currency),
      };

  /// Account [uid] has refused it.
  Future<void> noteRefused(String uid, String bandId) async {
    final copies = _accountCopies(bandId);
    final sent = copies[uid];
    if (sent == null) return;
    if (sent.uses.isEmpty && !_inAccounts(bandId).containsKey(uid)) {
      return _saveAccountCopies(bandId, copies..remove(uid));
    }
    await _saveAccountCopies(bandId, {
      ...copies,
      uid: _AccountCopy(
          uses: sent.uses,
          tipJar: sent.tipJar,
          songLinks: sent.songLinks,
          offer: sent.offer),
    });
  }

  /// What band [bandId] uses in account [uid]: the links [links], among them
  /// that of [tipJar] and those of [songs], and the tip page [page]. Only what the server has
  /// [confirmed] is known, anything else may be so, too.
  ///
  /// What the account used until now and does not any more is switched off or
  /// about to be, whichever device did it. So the profile without an account
  /// stops showing it.
  Future<void> noteAccountCopy(
    String uid,
    String bandId, {
    required TipJar? tipJar,
    required Iterable<String> links,
    required String? page,
    required bool confirmed,
    SongRequestSettings? songs,
  }) async {
    if (confirmed) await dropLeftLinks({...links}, inUse: true);
    if (!(readAccountsRegistry()?.contains(bandId) ?? false)) return;
    final copies = _accountCopies(bandId);
    final before = copies[uid];
    final now = {...links, ?page};
    if (!confirmed) {
      return _saveAccountCopies(bandId, {
        ...copies,
        uid: _AccountCopy(
          uses: before?.uses ?? const {},
          maybe: {...?before?.maybe, ...now.difference(before?.uses ?? {})},
          tipJar: before?.tipJar ?? tipJar,
          songLinks: {...soldLinks(songs), ...?before?.songLinks},
          offer: before?.offer ?? SongOffer.of(songs),
        ),
      });
    }
    // The page here was sent, nobody heard whether it arrived, and the account
    // has one this device never had: another device has replaced it. The secret
    // in the keychain is that of the new one ([SecureStore]).
    final mine = readRelayJar(bandId)?.jarId;
    final replaced = page != null &&
        !{...?before?.uses, ...?before?.maybe}.contains(page) &&
        (before?.maybe.contains(mine) ?? false);
    // First: when the app ends in between, the next look does it again.
    await _stopUsing(
        bandId, {...?before?.uses, if (replaced) ?mine}.difference(now));
    await _saveAccountCopies(bandId, {
      ..._accountCopies(bandId),
      uid: _AccountCopy(
          uses: now,
          tipJar: tipJar,
          songLinks: soldLinks(songs),
          offer: SongOffer.of(songs)),
    });
  }

  /// The server says that account [uid] has only the bands in [ids]. One that is
  /// being uploaded may still be on its way, unless it was there already.
  Future<void> noteAccountBands(String uid, Set<String> ids) async {
    for (final band
        in readAccountsRegistry()?.accounts ?? const <BandAccount>[]) {
      final copy = _accountCopies(band.id)[uid];
      if (ids.contains(band.id) ||
          isOnItsWay(uid, band.id) ||
          copy == null && !_inAccounts(band.id).containsKey(uid)) {
        continue;
      }
      await _letGoElsewhere(uid, band.id);
    }
  }

  /// Another device deleted band [bandId] in account [uid], and nobody here
  /// knows whether it could switch the links off. The band here shows them no
  /// more, but they stay noted as its own: they go off, or into the list.
  Future<void> _letGoElsewhere(String uid, String bandId) async {
    final uses = _accountCopies(bandId)[uid]?.uses ?? const <String>{};
    final links = {
      ?readTipJar(bandId)?.paymentLinkId,
      ...readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
    }.intersection(uses);
    if (links.isNotEmpty) {
      final notes = readStripeDeviceState(bandId);
      await saveStripeDeviceState(
          bandId,
          notes.copyWith(
              replacedLinks: {...notes.replacedLinks, ...links}.toList()));
    }
    await letGoInAccount(uid, bandId);
  }

  /// Whether an upload may still bring band [bandId] into account [uid]. When
  /// the account had it already, it was deleted there since.
  bool isOnItsWay(String uid, String bandId) {
    final upload = readCloudUploadPending();
    return upload != null &&
        upload.uid == uid &&
        upload.bandIds.contains(bandId) &&
        (_accountCopies(bandId)[uid]?.uses.isEmpty ?? true);
  }

  /// The server says that account [uid] has no band [bandId]. What the band uses
  /// here belongs to nobody else then. It stays for the moment: whoever deletes
  /// the band has to switch it off ([letGoInAccount] would drop it).
  Future<void> forgetCopyIn(String uid, String bandId) async {
    await forgetInAccount(uid, bandId);
    await forgetStripeKeyBand(uid, bandId);
  }

  /// Band [bandId] is deleted in account [uid], and with it the links it used
  /// and its page. When the QR code of the band here led there, the artist has
  /// to print another one.
  Future<void> letGoInAccount(String uid, String bandId) async {
    final gone = _accountCopies(bandId)[uid]?.uses ?? const <String>{};
    if (_qrTarget(bandId) case (:final id, :final url) when gone.contains(id)) {
      // First: without the link nobody could tell any more.
      await _setString(accountKey(kOldQrBase, bandId),
          jsonEncode({'uid': uid, 'id': id, 'url': url}));
    }
    await _stopUsing(bandId, gone);
    await forgetInAccount(uid, bandId);
  }

  /// Where the QR code of band [bandId] of the profile without an account
  /// leads: the page or the tip link, as [AppState.activeQrUrl] picks them.
  ({String id, String url})? _qrTarget(String bandId) {
    final jar = readTipJar(bandId);
    final page = readRelayJar(bandId);
    final byCard = readBandSettings(bandId).qrMode == QrMode.stripe;
    return switch ((jar, page)) {
      (final jar?, _) when byCard || page == null =>
        (id: jar.paymentLinkId, url: jar.url),
      (_, final page?) when page.offersWays(cards: jar != null) =>
        (id: page.jarId, url: page.tipUrl),
      _ => null,
    };
  }

  /// Account [uid] is deleted, maybe by another device: that goes for every
  /// band here.
  Future<void> letGoOfAccount(String uid) async {
    for (final band
        in readAccountsRegistry()?.accounts ?? const <BandAccount>[]) {
      await _letGoElsewhere(uid, band.id);
    }
  }

  /// Band [bandId] of the profile without an account shows none of [gone] any
  /// more. Its prices stay in the currency they are in.
  Future<void> _stopUsing(String bandId, Set<String> gone) async {
    if (_usedHere(bandId).intersection(gone).isEmpty) return;
    final details = detailsMark(bandId);
    // Every write starts at once: what the artist saves in between would pass
    // for something the account has.
    final writes = <Future<void>>[];
    final jar = readTipJar(bandId);
    final page = readRelayJar(bandId);
    final currency = page?.currency ?? jar?.currency;
    final registry = readAccountsRegistry();
    final band =
        registry?.accounts.where((band) => band.id == bandId).firstOrNull;
    if (currency != null && band != null && band.currency != currency) {
      writes.add(saveAccountsRegistry(
          registry!.withRenamed(bandId, band.name, currency: currency)));
    }
    final settings = readBandSettings(bandId);
    final songs = settings.songRequests;
    if (songs.songs.isNotEmpty) {
      writes.add(saveBandSettings(
          bandId,
          settings.copyWith(
              songRequests: songs.copyWith(
                  currency: songs.currency ?? currency,
                  songs: [
                for (final song in songs.songs)
                  gone.contains(song.stripe?.paymentLinkId)
                      ? song.copyWith(stripe: null)
                      : song,
              ]))));
    }
    if (gone.contains(jar?.paymentLinkId)) writes.add(clearTipJar(bandId));
    if (gone.contains(page?.jarId)) writes.add(clearRelayJar(bandId));
    // The artist has changed nothing here: what an account has confirmed is
    // still what is here.
    final sent = _sentDetails(bandId);
    for (final uid in [...sent.keys]) {
      final was = readSentDetails(uid, bandId);
      if (was?.details != details) continue;
      writes.add(noteSentDetails(uid, bandId,
          details: detailsMark(bandId), goal: was!.goal, secret: was.secret));
    }
    await Future.wait(writes);
  }

  Future<void> noteStripeKeyBand(String uid, String bandId) async {
    final known = readStripeKeyBands(uid);
    if (known.contains(bandId)) return;
    await _prefs.setStringList(_stripeKeyBands(uid), [...known, bandId]);
  }

  Future<void> forgetStripeKeyBand(String uid, String bandId) async {
    final left = [
      for (final id in readStripeKeyBands(uid))
        if (id != bandId) id,
    ];
    left.isEmpty
        ? await clearStripeKeyBands(uid)
        : await _prefs.setStringList(_stripeKeyBands(uid), left);
  }

  Future<void> clearStripeKeyBands(String uid) =>
      _prefs.remove(_stripeKeyBands(uid));

  static const _kStripeLeftovers = 'stripe_leftovers_v1';

  /// What artists still have to clean up at Stripe themselves. Not part of an
  /// account's data: it outlives the sign-out and the account, and goes only
  /// when it was read or the device is wiped.
  List<KeptLeftovers> readStripeLeftovers() {
    final raw = _prefs.getString(_kStripeLeftovers);
    if (raw == null) return const [];
    try {
      return [
        for (final kept in jsonDecode(raw) as List)
          KeptLeftovers.fromJson(kept as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// The tip links a disconnect switched off before it stopped.
  Set<String> readOffTipLinks() => {
        for (final kept in readStripeLeftovers())
          if (kept.tipLinkOff) kept.id,
      };

  Future<void> _saveStripeLeftovers(List<KeptLeftovers> all) => all.isEmpty
      ? _prefs.remove(_kStripeLeftovers)
      : _prefs.setString(_kStripeLeftovers,
          jsonEncode([for (final kept in all) kept.toJson()]));

  /// Adds [kept], or replaces what was kept under its key.
  Future<void> keepStripeLeftovers(KeptLeftovers kept) => _saveStripeLeftovers([
        for (final other in readStripeLeftovers())
          if (other.key != kept.key) other,
        kept,
      ]);

  Future<void> dropStripeLeftovers(Set<LeftoversKey> keys) =>
      replaceStripeLeftovers(keys, const []);

  /// [next] takes the place of [keys], in one step.
  Future<void> replaceStripeLeftovers(
          Set<LeftoversKey> keys, List<KeptLeftovers> next) =>
      _saveStripeLeftovers([
        for (final kept in readStripeLeftovers())
          if (!keys.contains(kept.key)) kept,
        ...next,
      ]);

  /// [links] have nothing to do in any list any more: they are off, or with
  /// [inUse] the account turned out to use them, and then only a list that was in
  /// doubt about that loses them.
  Future<void> dropLeftLinks(Set<String> links, {bool inUse = false}) async {
    bool goes(StripeLeftLink link) =>
        links.contains(link.id) && (!inUse || link.inAccount);
    final all = readStripeLeftovers();
    if (!all.any((kept) => kept.left.linkList.any(goes))) return;
    final next = [
      for (final kept in all)
        kept.left.linkList.any(goes)
            ? KeptLeftovers(
                kept.id,
                kept.left.withLinks([
                  for (final link in kept.left.linkList)
                    if (!goes(link)) link,
                ]),
                uid: kept.uid,
                unconfirmed: kept.unconfirmed,
                later: kept.later)
            : kept,
    ];
    await _saveStripeLeftovers([
      for (final kept in next)
        if (!kept.left.isEmpty || kept.unconfirmed != null) kept,
    ]);
  }

  /// Account [uid] is deleted: what it has left is for whoever deleted it, and
  /// it has none of the bands here any more.
  Future<void> disownStripeLeftovers(String uid) async {
    await letGoOfAccount(uid);
    if (readCloudUploadPending()?.uid == uid) await clearCloudUploadPending();
    await _saveStripeLeftovers([
      for (final kept in readStripeLeftovers())
        if (kept.uid != uid)
          kept
        else if (!kept.left.isEmpty)
          kept.withoutAccount(),
    ]);
  }

  /// Where the printed QR code of band [bandId] led before the band let go of it
  /// with an account's copy ([letGoInAccount]), kept until the artist dismisses
  /// the notice. Null while another account uses that link or page, or may use
  /// it: the code still works then. An account with a copy of its own
  /// ([inAccount]) has nothing to do with it, until the band moves there.
  String? readOldQr(String bandId, {required bool inAccount}) {
    if (!_owned(bandId) ||
        inAccount && (readAccountsRegistry()?.contains(bandId) ?? false)) {
      return null;
    }
    return switch (_readMap(accountKey(kOldQrBase, bandId))) {
      {
        'uid': final String uid,
        'id': final String id,
        'url': final String url,
      }
          when !accountCopy(bandId, besides: {uid}).spares(id) =>
        url,
      _ => null,
    };
  }

  Future<void> clearOldQr(String bandId) =>
      _prefs.remove(accountKey(kOldQrBase, bandId));

  /// The tip URL of a jar that stopped working and was auto-replaced, kept
  /// until the artist dismisses the "please reprint" notice. Null when there
  /// is nothing to warn about.
  String? readRelayLinkReplaced(String accountId) => _owned(accountId)
      ? _getString(accountKey(kRelayLinkReplacedBase, accountId))
      : null;

  Future<void> writeRelayLinkReplaced(
      String accountId, String oldTipUrl) async {
    if (!_owned(accountId)) return;
    await _setString(
        accountKey(kRelayLinkReplacedBase, accountId), oldTipUrl);
  }

  Future<void> clearRelayLinkReplaced(String accountId) async {
    if (!_owned(accountId)) return;
    await _prefs.remove(accountKey(kRelayLinkReplacedBase, accountId));
  }

  /// The keep-alive is giving the band the page [madeJarId] in place of the one
  /// at [goneTipUrl], and has not heard yet that the account took it. The notice
  /// ([writeRelayLinkReplaced]) follows once the band has it.
  ({String goneTipUrl, String madeJarId})? readRelayLinkPending(
      String accountId) {
    if (!_owned(accountId)) return null;
    final json = _readMap(accountKey(kRelayLinkPendingBase, accountId));
    return switch (json) {
      {'gone': final String gone, 'made': final String made} => (
          goneTipUrl: gone,
          madeJarId: made,
        ),
      _ => null,
    };
  }

  Future<void> writeRelayLinkPending(String accountId,
      {required String goneTipUrl, required String madeJarId}) async {
    if (!_owned(accountId)) return;
    await _setString(accountKey(kRelayLinkPendingBase, accountId),
        jsonEncode({'gone': goneTipUrl, 'made': madeJarId}));
  }

  Future<void> clearRelayLinkPending(String accountId) async {
    if (!_owned(accountId)) return;
    await _prefs.remove(accountKey(kRelayLinkPendingBase, accountId));
  }

  static const _kOldTipPages = 'old_tip_pages_v1';

  /// The pages that wait to be emptied or deleted, see [OldTipPage]. Not a band's own data:
  /// a band that moves into an account takes its sets along, and the tips have
  /// to find them there.
  List<OldTipPage> readOldTipPages() {
    try {
      return [
        for (final page in jsonDecode(_getString(_kOldTipPages) ?? '[]') as List)
          (
            bandId: page['bandId'] as String,
            jarId: page['jarId'] as String,
            sessionId: page['sessionId'] as String?,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveOldTipPages(List<OldTipPage> pages) async {
    if (pages.isEmpty) {
      await _prefs.remove(_kOldTipPages);
      return;
    }
    await _setString(
        _kOldTipPages,
        jsonEncode([
          for (final page in pages)
            {
              'bandId': page.bandId,
              'jarId': page.jarId,
              'sessionId': ?page.sessionId,
            },
        ]));
  }

  // --- Relay tip history (device-local tip-page archive) ---

  /// Fan-declared tip-page (Revolut/MobilePay) tips recorded on this
  /// device, newest first. These exist nowhere else — the relay keeps no
  /// ledger — so History serves them from here. Deliberately untouched by
  /// [purgeSimulatedData]: only real (livemode) tips are ever written (the
  /// session controller filters demo tips out at the write site), so there
  /// is nothing simulated to purge.
  List<Tip> readRelayHistory(String accountId) {
    if (!_owned(accountId)) return [];
    final raw = _getString(accountKey(kRelayHistoryBase, accountId));
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((d) => Tip.fromJson(Map<String, dynamic>.from(d as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Prepends [tips] to the archive, skipping ids already stored (the
  /// relay redelivers and resumed sessions replay — same tip, same id),
  /// capped at [relayHistoryCap] with the oldest dropped beyond it.
  Future<void> appendRelayHistory(
      String accountId, List<Tip> tips) async {
    if (!_owned(accountId) || tips.isEmpty) return;
    final existing = readRelayHistory(accountId);
    final ids = existing.map((d) => d.id).toSet();
    final fresh = [
      for (final d in tips)
        if (ids.add(d.id)) d,
    ];
    if (fresh.isEmpty) return;
    // A batch arrives oldest→newest; the archive is newest-first.
    final merged = [...fresh.reversed, ...existing];
    final capped = merged.length > relayHistoryCap
        ? merged.sublist(0, relayHistoryCap)
        : merged;
    await _setString(
      accountKey(kRelayHistoryBase, accountId),
      jsonEncode([for (final d in capped) d.toJson()]),
    );
  }

  // --- Device settings ---

  AppSettings readSettings() => _readSettingsAndLook().$1;

  (AppSettings, StageLook) _readSettingsAndLook() {
    const none = (AppSettings(), StageLook());
    final raw = _getString(_kSettings);
    if (raw == null) return none;
    try {
      return _settingsFromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return none;
    }
  }

  static (AppSettings, StageLook) _settingsFromMap(Map<String, dynamic> json) {
    final look = json['stageLook'] is Map
        ? StageLook(Map<String, dynamic>.from(json['stageLook'] as Map))
        : const StageLook();
    return (AppSettings.fromJson(json, look: look), look);
  }

  static Map<String, dynamic> _settingsToMap(
          AppSettings settings, StageLook look) =>
      {
        ...settings.toJson(),
        if (look.json.isNotEmpty) 'stageLook': look.json,
      };

  Future<void> saveSettings(AppSettings settings) {
    final (stored, storedLook) = _readSettingsAndLook();
    final look = storedLook.pick(from: stored.stage, to: settings.stage);
    return _setString(_kSettings, jsonEncode(_settingsToMap(settings, look)));
  }

  static const _kRailWidth = 'rail_width_v1';

  /// The width of the QR panel on this device, see [StageSettings.railWidth].
  /// Null until the device has one of its own.
  double? readRailWidth() => double.tryParse(_getString(_kRailWidth) ?? '');

  Future<void> saveRailWidth(double width) async {
    await _setString(_kRailWidth, '$width');
  }

  static const _kHeldSettingsBase = 'settings_held_v1';

  /// A settings change of the account [uid] that this device could not save
  /// yet, see [HeldSettings].
  HeldSettings? readHeldSettings(String uid) {
    final json = _readMap('${_kHeldSettingsBase}_$uid');
    try {
      return json == null
          ? null
          : (
              from: _settingsFromMap(json['from'] as Map<String, dynamic>).$1,
              to: _settingsFromMap(json['to'] as Map<String, dynamic>).$1,
            );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveHeldSettings(String uid, HeldSettings held) async {
    Map<String, dynamic> map(AppSettings s) => _settingsToMap(
        s, const StageLook().pick(from: null, to: s.stage));
    await _setString('${_kHeldSettingsBase}_$uid',
        jsonEncode({'from': map(held.from), 'to': map(held.to)}));
  }

  Future<void> clearHeldSettings(String uid) async {
    await _prefs.remove('${_kHeldSettingsBase}_$uid');
  }

  // --- Exchange rates (device-wide) ---
  //
  // Cached so a stage with no signal can still total a mixed-currency set from
  // the last rates it saw, and so we hit the rates service once a day, not once
  // a session.

  FxRates? readFxRates() {
    final raw = _getString(_kFxRates);
    if (raw == null) return null;
    try {
      return FxRates.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveFxRates(FxRates rates) =>
      _setString(_kFxRates, jsonEncode(rates.toJson()));

  // --- Band settings ---

  BandSettings readBandSettings(String accountId) =>
      readBandSettingsOrNull(accountId) ?? const BandSettings();

  /// Nullable variant for the one caller that must tell "never saved" apart
  /// from "saved the defaults": the cloud migrator. A crash-resumed upload can
  /// run after the local wipe, when this key is gone — and writing
  /// `const BandSettings()` then would overwrite the settings the crashed run
  /// had already committed to the cloud.
  BandSettings? readBandSettingsOrNull(String accountId) {
    if (!_owned(accountId)) return null;
    final raw = _getString(accountKey(kBandSettingsBase, accountId));
    if (raw == null) return null;
    try {
      return BandSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBandSettings(String accountId, BandSettings band) async {
    if (!_owned(accountId)) return;
    _noteChange(accountId, ['bandSettings']);
    await _setString(
        accountKey(kBandSettingsBase, accountId), jsonEncode(band.toJson()));
  }

  // --- Session history ---

  List<LiveSession> readSessionHistory(String accountId) {
    if (!_owned(accountId)) return [];
    final raw = _getString(accountKey(kHistoryBase, accountId));
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((s) => LiveSession.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// A set that is saved already is replaced: a tip can come after its end.
  Future<void> appendSessionToHistory(
      String accountId, LiveSession session) async {
    if (!_owned(accountId)) return;
    final history = readSessionHistory(accountId);
    final at = history.indexWhere((s) => s.id == session.id);
    at < 0 ? history.add(session) : history[at] = session;
    await _setString(
      accountKey(kHistoryBase, accountId),
      jsonEncode(history.map((s) => s.toJson()).toList()),
    );
  }

  // --- Active session (crash recovery) ---

  LiveSession? readActiveSession(String accountId) {
    if (!_owned(accountId)) return null;
    final raw = _getString(accountKey(kActiveSessionBase, accountId));
    if (raw == null) return null;
    try {
      return LiveSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  String? readActiveCursor(String accountId) => _owned(accountId)
      ? _getString(accountKey(kActiveCursorBase, accountId))
      : null;

  Future<void> saveActiveSession(
      String accountId, LiveSession session, String? cursor) async {
    if (!_owned(accountId)) return;
    await _setString(
      accountKey(kActiveSessionBase, accountId),
      jsonEncode(session.toJson()),
    );
    if (cursor != null) {
      await _setString(accountKey(kActiveCursorBase, accountId), cursor);
    }
  }

  Future<void> clearActiveSession(String accountId) async {
    if (!_owned(accountId)) return;
    await _prefs.remove(accountKey(kActiveSessionBase, accountId));
    await _prefs.remove(accountKey(kActiveCursorBase, accountId));
  }

  // --- Demo/test cleanup ---

  /// A session that never took real (live) money — pure demo play or a
  /// test-mode set. Empty sessions count as real: we can't prove they're
  /// fake, and would rather keep a genuine zero-tip live set than delete it.
  static bool _isSimulated(LiveSession s) =>
      s.tips.isNotEmpty && s.tips.every((d) => !d.livemode);

  /// Scrubs locally cached demo/test sessions so a real (live) Stripe account
  /// never shows tips that weren't real money. Called when a real account
  /// connects, and once at startup for an already-connected live account.
  Future<void> purgeSimulatedData(String accountId) async {
    if (!_owned(accountId)) return;
    final all = readSessionHistory(accountId);
    final real = all.where((s) => !_isSimulated(s)).toList();
    // Write only when something actually changes: materializing an empty
    // history key on a pristine band would make it look like it has data,
    // which keeps the abandoned-band garbage collection from ever firing.
    if (real.length != all.length ||
        _prefs.containsKey(accountKey(kHistoryBase, accountId))) {
      await _setString(
        accountKey(kHistoryBase, accountId),
        jsonEncode(real.map((s) => s.toJson()).toList()),
      );
    }
    final active = readActiveSession(accountId);
    if (active != null && _isSimulated(active)) {
      await clearActiveSession(accountId);
    }
  }

  // --- Device kind (performer / venue / demo) ---
  //
  // Raw prefs on purpose, never the cipher helpers: the kind decides WHETHER
  // the cipher attaches, so it must be readable before one exists — and it is
  // the one value that means nothing to an attacker anyway.

  // --- The home screen's "enable notifications?" nudge ---

  static const kPushNudgeDismissedBase = 'push_nudge_dismissed_v1';

  /// Whether THIS device already answered the nudge for account [uid] with
  /// "Not now". Per device and remembered forever: a nudge that comes back
  /// after being dismissed is nagging, not a nudge — the Settings section
  /// stays the door for changing one's mind.
  bool pushNudgeDismissed(String uid) =>
      _prefs.getBool('${kPushNudgeDismissedBase}_$uid') ?? false;

  Future<void> setPushNudgeDismissed(String uid) async {
    await _prefs.setBool('${kPushNudgeDismissedBase}_$uid', true);
  }

  static const kDeviceKind = 'device_kind_v1';

  DeviceKind? readDeviceKind() =>
      deviceKindFromName(_prefs.getString(kDeviceKind));

  Future<void> saveDeviceKind(DeviceKind kind) =>
      _prefs.setString(kDeviceKind, kind.name);

  Future<void> clearDeviceKind() async {
    await _prefs.remove(kDeviceKind);
  }

  // --- The new flow (state/new_flow.dart) ---

  /// Raw prefs, like the kind: `main` stores it before anything else runs.
  static const kNewFlow = 'new_flow_v1';

  bool readNewFlow() => _prefs.getBool(kNewFlow) ?? false;

  Future<void> saveNewFlow() async {
    await _prefs.setBool(kNewFlow, true);
  }

  // --- Venue session (the shared tablet's current artist) ---

  static const _kVenueSession = 'venue_session_v1';

  VenueSession? readVenueSession() {
    final raw = _getString(_kVenueSession);
    if (raw == null) return null;
    try {
      return VenueSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Persisted the moment the session starts, deadline included, so a
  /// restart can only ever HONOUR the 12-hour ceiling — never extend it.
  Future<void> saveVenueSession(VenueSession session) =>
      _setString(_kVenueSession, jsonEncode(session.toJson()));

  Future<void> clearVenueSession() async {
    await _prefs.remove(_kVenueSession);
  }

  // --- Account session slots (uid → FirebaseApp name) ---
  //
  // Which per-account FirebaseApp instances to revive at boot. The uid can't
  // be the app name itself: a sign-in needs an app BEFORE the uid is known,
  // so apps are named by slot and the mapping is recorded on success.

  static const _kAccountSessionSlots = 'account_session_slots_v1';

  Map<String, String> readAccountSessionSlots() {
    final raw = _getShared(_kAccountSessionSlots);
    if (raw == null) return const {};
    try {
      return Map<String, String>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveAccountSessionSlots(Map<String, String> slots) async {
    if (slots.isEmpty) {
      await _prefs.remove(_kAccountSessionSlots);
    } else {
      await _setString(_kAccountSessionSlots, jsonEncode(slots));
    }
  }

  // --- Firebase apps whose stored copy still has to be deleted ---

  static const _kUnclearedCopies = 'uncleared_copies_v1';

  /// Null on a device that never deleted one, see
  /// AccountSessions.clearLeftCopies.
  List<String>? readUnclearedCopies() =>
      _prefs.getStringList(_kUnclearedCopies);

  Future<void> saveUnclearedCopies(List<String> appNames) =>
      _prefs.setStringList(_kUnclearedCopies, appNames);

  Future<void> wipeAll() async {
    await _prefs.clear();
  }

  /// Raw prefs access for the boot migration only — everything else goes
  /// through the typed readers above.
  SharedPreferences get prefs => _prefs;
}

/// See [LocalStore.accountCopy].
class _AccountCopy {
  const _AccountCopy(
      {this.uses = const {},
      this.maybe = const {},
      this.tipJar,
      this.songLinks = const {},
      this.offer});

  final Set<String> uses;
  final Set<String> maybe;
  final TipJar? tipJar;
  final Map<String, StripeSongLink> songLinks;

  /// Null when an older version noted this.
  final SongOffer? offer;

  factory _AccountCopy.fromJson(Map<String, dynamic> json) => _AccountCopy(
        uses: {...(json['uses'] as List? ?? const []).cast<String>()},
        maybe: {...(json['maybe'] as List? ?? const []).cast<String>()},
        tipJar: switch (json['tipJar']) {
          final Map<String, dynamic> jar => TipJar.fromJson(jar),
          _ => null,
        },
        songLinks: {
          for (final MapEntry(:key, :value)
              in (json['songLinks'] as Map<String, dynamic>? ?? const {})
                  .entries)
            key: ?StripeSongLink.fromJson(value),
        },
        offer: SongOffer.fromJson(json['offer']),
      );

  Map<String, dynamic> toJson() => {
        'uses': uses.toList(),
        if (maybe.isNotEmpty) 'maybe': maybe.toList(),
        'tipJar': ?tipJar?.toJson(),
        if (songLinks.isNotEmpty)
          'songLinks': {
            for (final MapEntry(:key, :value) in songLinks.entries)
              key: value.toJson(),
          },
        'offer': ?offer?.toJson(),
      };
}
