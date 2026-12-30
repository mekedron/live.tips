import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/band_account.dart';
import '../domain/band_settings.dart';
import '../domain/other_copy.dart';
import '../domain/profile_save.dart';
import '../domain/song_request_settings.dart';
import '../domain/tip_jar.dart';
import 'firebase/transact.dart';
import 'local_store.dart';
import 'repository/firestore_repository.dart' show deleteBandDocs;
import 'secure_store.dart';

/// A move that could not finish — with the reason KEPT, and with the one fact
/// the artist actually needs: whether waiting can still make it come true.
///
/// The upload used to catch its exception and throw it away, so a failure that
/// could never succeed ("your writes are denied") and one that certainly would
/// ("you are offline") were told to the artist in the same reassuring sentence
/// — "it will resume on the next launch" — and neither we nor they could ever
/// see what threw. Every failure now carries [cause] (logged), and [transient]
/// decides both the sentence and whether the pending flag survives to try again.
class CloudUploadException implements Exception {
  CloudUploadException(this.cause, this.stackTrace,
      {required this.transient, this.accountLeft = false});

  final Object cause;
  final StackTrace stackTrace;

  /// True when a later attempt could plausibly win — the network dropped, the
  /// backend was unreachable. False for everything else: a rejected write, a
  /// value Firestore refuses, a bug of ours. Those repeat forever, and a
  /// promise to resume them is a lie told once per launch.
  final bool transient;

  /// The account left this device before the move was confirmed. The profiles
  /// are still here, and the reason the database gave says nothing.
  final bool accountLeft;

  @override
  String toString() =>
      'CloudUploadException(${transient ? 'transient' : 'permanent'}): $cause';
}

/// What an account got of a band: [LocalStore.uploadMark], and the secrets when
/// the keychain was open.
typedef _Sent = ({String mark, ({String? stripe, String? relay})? secrets});

/// The account left this device during its move.
class _AccountLeft implements Exception {
  const _AccountLeft();
}

/// Only the reasons a later attempt could actually clear count as transient.
/// Everything unrecognised is PERMANENT on purpose: an unknown failure that
/// re-arms itself every launch is precisely the bug this file is fixing, and
/// the artist is better served by "this could not be moved" than by a resume
/// that never comes.
bool _isTransient(Object e) {
  if (e is TimeoutException) return true;
  if (e is FirebaseException) {
    return const {
      'unavailable',
      'deadline-exceeded',
      'cancelled',
      'aborted',
      'internal',
      'resource-exhausted',
      'network-request-failed',
    }.contains(e.code);
  }
  return false;
}

/// One-shot, crash-safe upload of the LOCAL profile's bands into a
/// signed-in account — the cloud counterpart of the boot migration in
/// migrations.dart, built on the same two rules: a pending flag persisted
/// BEFORE any data moves, and a commit point after which cleanup is safe.
///
/// The run, in order:
///
/// 1. Persist `cloud_upload_pending_v1` ({uid, bandIds}) before the first
///    Firestore write, so a crash mid-upload is visible at the next boot
///    and resumes instead of stranding half the bands in the cloud.
/// 2. Per band, idempotently: set the band doc (name, jars, settings) and
///    merge the keychain secrets into `secrets/v1`, both only when they changed
///    here since the account confirmed them last, then batch-set the history
///    docs. Every doc id is the stable local id, so a resumed run
///    overwrites its own partial work rather than duplicating it — and it
///    skips bands whose local data is already gone (step 4 ran before the
///    crash): those are uploaded whole, and re-reading their wiped blobs
///    would push default settings over the cloud copy.
/// 3. Commit point: [FirebaseFirestore.waitForPendingWrites] — reached only
///    online, so the local wipe below can never outrun the upload. It proves
///    nothing once the account has left: a stopped database starts again empty
///    and has nothing to wait for. So the account has to be here still.
/// 4. Per band, take it off this device when it is still exactly what the
///    account got and no set is open in it. Anything else stays, whole, for a
///    later upload: nothing the artist did meanwhile may be lost. Then clear the
///    flag. Keychain entries stay put: they are now the cloud profile's
///    keychain cache under the same band ids.
///
/// A locked keychain skips step 2's secrets for the affected band and
/// nothing else. The secret is not lost — it stays in the keychain, which
/// doubles as the cloud profile's cache under the same band id — so this
/// device keeps working and the cloud copy appears whenever the key is
/// next written.
class CloudMigrator {
  CloudMigrator({
    required LocalStore local,
    required SecureStore secure,
    required FirebaseFirestore db,
    bool Function()? accountHere,
    void Function()? onConfirmed,
    Future<bool?> Function(String bandId, String link)? linkOn,
  })  : _local = local,
        _secure = secure,
        _db = db,
        _accountHere = accountHere ?? (() => true),
        _onConfirmed = onConfirmed,
        _linkOn = linkOn ?? ((_, _) async => null);

  final LocalStore _local;
  final SecureStore _secure;
  final FirebaseFirestore _db;

  /// Whether the account is still signed in here, in the session the move
  /// began with.
  final bool Function() _accountHere;

  /// Called once the server has everything, right before the local copies go.
  final void Function()? _onConfirmed;

  /// Whether a link of a band is on at Stripe. Null when nobody can say.
  final Future<bool?> Function(String bandId, String link) _linkOn;

  /// Those of [links] that Stripe says are off. An earlier move may have brought
  /// them into the account, where they were switched off since: they must not
  /// come back there.
  Future<Set<String>> _offOf(String bandId, Iterable<String> links) async {
    final off = <String>{};
    try {
      for (final link in links) {
        if (await _linkOn(bandId, link) == false) off.add(link);
      }
    } catch (e) {
      // Stripe is out of reach, and no working link may be lost for that.
      debugPrint('stripe link: ${e.runtimeType}');
    }
    return off;
  }

  /// [settings] without the song links in [off].
  static BandSettings? _without(BandSettings? settings, Set<String> off) =>
      settings == null || off.isEmpty
          ? settings
          : settings.copyWith(
              songRequests: settings.songRequests.copyWith(songs: [
              for (final song in settings.songRequests.songs)
                off.contains(song.stripe?.paymentLinkId)
                    ? song.copyWith(stripe: null)
                    : song,
            ]));

  /// The links that band [bandId] uses on this device.
  Set<String> _linksHere(String bandId) => {
        ?_local.readTipJar(bandId)?.paymentLinkId,
        ..._local.readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
      };

  void _checkAccount() {
    if (!_accountHere()) throw const _AccountLeft();
  }

  /// True when a crashed upload needs resuming (pending flag set).
  bool get hasPendingUpload => _local.readCloudUploadPending() != null;

  /// Uploads this device's local bands into [uid]'s Firestore subtree, or
  /// resumes a crashed upload. Safe to call when there is nothing to do.
  ///
  /// [selectedBandIds] scopes a FRESH run to a subset — the artist ticked some
  /// profiles and left the rest local. Null means every local band, which is
  /// what the permanent Settings door and the crash-resume path both pass. A
  /// band left out is not touched: it is not uploaded, not wiped, and stays in
  /// the local registry exactly as it was. A
  /// RESUME ignores this argument outright — the crashed run already wrote its
  /// chosen set into the pending flag, and that flag, not a new selection, is
  /// what a resume is allowed to move.
  ///
  /// Returns the id of the band that should be ACTIVE in the cloud profile —
  /// the band that was active locally when several moved, else the first
  /// moved one; null when nothing moved. The id is also persisted as the
  /// cloud profile's active band here (at the commit point), so even a
  /// crash-resumed upload lands the artist on the band they migrated: "I
  /// moved MY band here" must never open on some unrelated pre-existing
  /// profile — that reads as data loss.
  ///
  /// Throws [CloudUploadException] when it cannot: the reason is logged and
  /// carried out to the caller (which owes the artist a true sentence), and a
  /// PERMANENT failure clears the pending flag on its way out — see [_upload].
  Future<String?> uploadLocalBands(
    String uid, {
    Set<String>? selectedBandIds,
    void Function(String bandName, int done, int total)? onProgress,
  }) async {
    try {
      return await _upload(uid,
          selectedBandIds: selectedBandIds, onProgress: onProgress);
    } catch (e, st) {
      final transient = _isTransient(e);
      final left = !_accountHere();
      debugPrint(
          'cloud upload failed (${transient ? 'transient' : 'permanent'}): $e');
      // After the account has left, the flag may be the one of a new move.
      if (!transient && !left) {
        // Nothing a next boot can do about this one. Leaving the flag set
        // would re-arm the identical attempt on every launch — the same
        // failure, the same reassuring lie, forever. The local data is
        // untouched (the wipe lives past the commit point), so the profiles
        // are still there, and the Settings row can still try again once
        // whatever denied the write is fixed.
        // The account may have a part of them, and that stays known.
        await _local.endCloudUpload(uid);
      }
      throw CloudUploadException(e, st,
          transient: transient, accountLeft: left);
    }
  }

  Future<String?> _upload(
    String uid, {
    Set<String>? selectedBandIds,
    void Function(String bandName, int done, int total)? onProgress,
  }) async {
    var pending = _local.readCloudUploadPending();
    if (pending != null && pending.uid != uid) {
      // A stale flag from a different sign-in: that upload cannot be
      // resumed under this uid. End it and start fresh — whatever the old
      // run had already committed lives safely under the old uid.
      await _local.endCloudUpload(pending.uid);
      pending = null;
    }

    final registry = _local.readAccountsRegistry();
    // The app ended while these left the device: the rest of them goes. An open
    // set is the account's own.
    for (final id in pending?.bandIds ?? const <String>[]) {
      if (registry != null &&
          !registry.contains(id) &&
          !_local.hasActiveSession(id)) {
        await _local.wipeAccount(id, moved: true);
      }
    }
    if (registry == null || registry.accounts.isEmpty) {
      // Nothing local to move — a fresh profile, or a resumed run that had
      // already wiped. Either way, done.
      await _local.clearCloudUploadPending();
      return null;
    }

    // A resumed run only re-uploads the bands the crashed run had claimed:
    // anything newer in the registry is not pre-sign-in data to move. A FRESH
    // run moves the bands the artist selected ([selectedBandIds]) — or every
    // band when the caller named none. The resume path wins over a selection:
    // once a flag exists, its list is the truth, and a new pick cannot widen
    // or narrow a move already half-committed.
    final claimed = pending?.bandIds.toSet();
    final bands = [
      for (final band in registry.accounts)
        if (claimed != null
            ? claimed.contains(band.id)
            : (selectedBandIds == null || selectedBandIds.contains(band.id)))
          band,
    ];
    if (bands.isEmpty) {
      await _local.clearCloudUploadPending();
      return null;
    }

    _checkAccount();
    if (pending != null) await _local.noteOldCopies();
    await _local.saveCloudUploadPending(uid, [for (final b in bands) b.id]);

    final total = bands.length;
    var done = 0;
    final sent = <String, _Sent>{};
    for (final band in bands) {
      onProgress?.call(band.name, done, total);
      final whole = await _uploadBand(uid, band.id);
      if (whole != null) sent[band.id] = whole;
      done++;
      onProgress?.call(band.name, done, total);
    }

    // Commit point — nothing below runs until the server has everything.
    await _awaitPendingWrites();
    _checkAccount();
    _onConfirmed?.call();

    // Read again: the app stays usable while a resumed upload runs. A band goes
    // only when the account has exactly what is here. The others stay, and the
    // next question is about them, too.
    final gone = <String>[];
    final stay = <String>{};
    for (final band in bands) {
      final was = sent[band.id];
      if (was == null || !_local.hasBand(band.id)) continue;
      final secrets = await _secretsOf(band.id);
      if (_local.hasActiveSession(band.id) ||
          _local.uploadMark(band.id) != was.mark ||
          secrets != null && was.secrets != null && secrets != was.secrets) {
        stay.add(band.id);
        continue;
      }
      // Nothing may wait between the look above and this.
      final going = _local.removeBand(band.id);
      gone.add(band.id);
      await going;
    }
    // No placeholder takes the place of the last band: an empty local profile
    // is routable, and a band is born from a name (#38, #40, #44, #50).
    if (stay.isNotEmpty) await _local.forgetCloudUploadOffered(uid, stay);
    // The just-migrated bands' new home should open ON one of them.
    final landOn =
        gone.contains(registry.activeId) ? registry.activeId : gone.firstOrNull;
    if (landOn != null) await _local.saveActiveCloudBand(uid, landOn);
    await _local.clearCloudUploadPending();
    return landOn;
  }

  /// The Stripe key and the secret of the tip page, or null when the keychain
  /// is locked. The key may get the name it has in an account meanwhile.
  Future<({String? stripe, String? relay})?> _secretsOf(String bandId) async {
    try {
      return (
        stripe: await _secure.readApiKey(bandId) ??
            await _secure.readDeviceKey(bandId),
        relay: await _secure.readRelaySecret(bandId),
      );
    } catch (_) {
      return null;
    }
  }

  /// "Save your profile": moves the profiles [record] names while the artist
  /// goes on with them. What changes on the phone meanwhile is sent again, and
  /// the copies on the phone go only when the account has everything.
  ///
  /// [ready] completes when nobody works with the profiles on this phone, and
  /// answers false when the move was called off. [signedIn] says whether the
  /// account can still be opened: without it the phone keeps its copies. [open]
  /// is told which profile the account opens on. It runs after the last look at
  /// the phone's copies and before they go, and switches to the account at once.
  ///
  /// Throws what went wrong. Everything can be repeated then.
  ///
  /// Returns the profiles that moved, or null when the move was called off. One
  /// that was deleted in the account meanwhile stays on the phone.
  Future<List<BandAccount>?> saveProfiles(
    ProfileSaveRecord record, {
    required Future<bool> Function() ready,
    required bool Function() signedIn,
    required Future<void> Function(String bandId) open,
    void Function()? onProgress,
  }) async {
    final uid = record.uid;
    ProfileSaveRecord current() => _local.readProfileSave() ?? record;
    final gone = <String>{};
    List<BandAccount> chosen() {
      // "Add it" can name another one meanwhile.
      final only = current().only;
      return [
        for (final band in _local.bandsWorthKeeping())
          if ((only?.contains(band.id) ?? true) && !gone.contains(band.id))
            band,
      ];
    }

    bool calledOff() => _local.readProfileSave()?.uid != uid || !signedIn();

    if (record.step != SaveStep.clear) {
      final sent = <String, String>{};
      while (true) {
        final bands = chosen();
        // Written down before anything leaves the phone.
        await _local.saveProfileSave(current().copyWith(
            sent: {...current().sent, for (final b in bands) b.id}.toList()));
        for (final band in bands) {
          final content = _local.bandContent(band.id);
          if (sent[band.id] == content) continue;
          if (!await _sendBand(uid, band)) gone.add(band.id);
          sent[band.id] = content;
          onProgress?.call();
        }
        await _awaitPendingWrites();
        if (!await ready() || calledOff()) return null;
        final now = chosen();
        // The artist may have gone on in the profile, or made another one.
        if (now.any((b) => sent[b.id] != _local.bandContent(b.id))) continue;
        await _dropDeleted(uid, current().sent);
        if (calledOff()) return null;
        // Deleting took a while. Only what is unchanged now may go.
        if (chosen().any((b) => sent[b.id] != _local.bandContent(b.id))) {
          continue;
        }
        break;
      }
    }

    final registry = _local.readAccountsRegistry() ??
        const AccountsRegistry(accounts: [], activeId: '');
    // After a restart the phone may have a profile that was never sent.
    final sent = current().sent;
    final moved = [for (final b in chosen()) if (sent.contains(b.id)) b];
    final ids = {for (final b in moved) b.id};
    // From here on the phone's copies are no word about the profiles any more.
    // The step goes first: without the notes, a restart that still sends would
    // take everything for the first contact.
    await _local.saveProfileSave(current().copyWith(
        step: SaveStep.clear,
        sent: [for (final id in sent) if (!gone.contains(id)) id]));
    // Nor is an older note about one that the account does not have any more.
    for (final id in gone) {
      await _local.forgetCopyIn(uid, id);
    }
    for (final id in {...ids, ...gone}) {
      await _local.clearSentProfile(id);
    }
    if (moved.isNotEmpty) {
      await open(ids.contains(registry.activeId)
          ? registry.activeId
          : moved.first.id);
    }
    for (final id in ids) {
      await _local.wipeAccount(id, moved: true);
    }
    final worth = {for (final b in _local.bandsWorthKeeping()) b.id};
    final left = [
      for (final band in registry.accounts)
        if (!ids.contains(band.id) &&
            // An empty one without a name does not outlive a move of all.
            (record.only != null || worth.contains(band.id)))
          band,
    ];
    await _local.saveAccountsRegistry(AccountsRegistry(
      accounts: left,
      activeId: left.any((b) => b.id == registry.activeId)
          ? registry.activeId
          : (left.isEmpty ? '' : left.first.id),
    ));
    await _local.clearProfileSave();
    return moved;
  }

  /// A profile the artist deleted on the phone while it was on its way must not
  /// come back out of the account.
  Future<void> _dropDeleted(String uid, List<String> sent) async {
    final here = _local.readAccountsRegistry()?.accounts ?? const [];
    for (final id in sent) {
      if (here.any((b) => b.id == id)) continue;
      await deleteBandDocs(_db, _bandDoc(uid, id));
    }
  }

  DocumentReference<Map<String, dynamic>> _bandDoc(String uid, String id) =>
      _db.collection('users').doc(uid).collection('bands').doc(id);

  /// What of [band] goes into its document, with the links in [tipJar] and
  /// [bandSettings].
  Map<String, Object> _fieldsOf(BandAccount band,
          {required TipJar? tipJar, required BandSettings? bandSettings}) =>
      {
        'name': band.name,
        'country': ?band.country,
        'currency': ?band.currency,
        'thankYouMessage': ?band.thankYouMessage,
        'tipJar': ?tipJar?.toJson(),
        'relayJar': ?_local.readRelayJar(band.id)?.toJson(),
        'bandSettings': ?bandSettings?.toJson(),
        if (_local.readHadPaymentMethod(band.id)) 'hadPaymentMethod': true,
      };

  /// Brings the account's copy of [band] up to date, removals included, and
  /// leaves alone what another phone changed later. False when the profile was
  /// in the account and is not any more: it was deleted there.
  ///
  /// A transaction, because it has to see what the server has, and because a
  /// plain write would wait on the phone without internet and could land on top
  /// of something newer.
  Future<bool> _sendBand(String uid, BandAccount band) async {
    final bandDoc = _bandDoc(uid, band.id);
    final secretsDoc = bandDoc.collection('secrets').doc('v1');
    String? secret;
    try {
      secret = await _secure.readRelaySecret(band.id);
    } catch (_) {
      // Locked keychain: it stays there, which is the account's copy on this
      // phone, too.
    }
    final off = await _offOf(band.id,
        _linksHere(band.id).intersection(_local.accountCopy(band.id).maybe));
    // Nothing waits from here until the note is written, so no change on the
    // phone falls between the two.
    final now = DateTime.now().millisecondsSinceEpoch;
    final tipJar = _local.readTipJar(band.id);
    final fields = _fieldsOf(band,
        tipJar: off.contains(tipJar?.paymentLinkId) ? null : tipJar,
        bandSettings: _without(_local.readBandSettingsOrNull(band.id), off));
    final noted = _local.readSentProfile(band.id);
    final before = noted?.uid == uid ? noted! : SentProfile(uid: uid);
    final marks = {
      for (final key in {...before.fields.keys, ...fields.keys})
        key: SentProfile.mark(fields[key]),
    };
    // Before it leaves the phone: the answer may never come.
    await _local.saveSentProfile(band.id, before.sending(marks));

    void writeSecret(Transaction tx, Map<String, dynamic> data) => tx.set(
        secretsDoc, {...data, 'updatedAtMs': now}, SetOptions(merge: true));

    final there = await transact(_db, [bandDoc, secretsDoc], (tx, docs) {
      final data = docs.first.data();
      if (data == null) {
        if (before.arrived) return false;
        tx.set(bandDoc, {
          ...fields,
          'createdAtMs': band.createdAtMs,
          'updatedAtMs': now,
        });
        if (secret != null) writeSecret(tx, {'relaySecret': secret});
        return true;
      }
      final theirs = (data['updatedAtMs'] as num?)?.toInt() ?? 0;
      bool send(String key) {
        final server = SentProfile.mark(data[key]);
        if (server == marks[key]) return false;
        // Until the account has answered once, this is the first contact, and
        // nobody knows who changed what: what the artist has in hand goes.
        if (!before.arrived && fields[key] != null) return true;
        // New on this phone, and the account has nothing like it.
        if (server.isEmpty && !before.fields.containsKey(key)) return true;
        return (before.fields[key]?.contains(server) ?? false) ||
            (before.changedAt[key] ?? 0) > theirs;
      }

      final changes = {
        for (final key in marks.keys)
          if (send(key)) key: fields[key] ?? FieldValue.delete(),
      };
      // A whole field takes the place of the old one. A merge would keep what
      // was removed inside of it.
      if (changes.isNotEmpty) {
        tx.update(bandDoc, {...changes, 'updatedAtMs': now});
      }
      final page = fields['relayJar'] as Map?;
      final samePage =
          page != null && (data['relayJar'] as Map?)?['jarId'] == page['jarId'];
      if (changes.containsKey('relayJar') && page == null) {
        writeSecret(tx, {
          'relaySecret': FieldValue.delete(),
          'relaySecretDeletedAtMs': now,
        });
      } else if (secret != null &&
          (changes.containsKey('relayJar') && !samePage ||
              samePage && docs.last.data()?['relaySecret'] == null)) {
        writeSecret(tx, {
          'relaySecret': secret,
          'relaySecretDeletedAtMs': FieldValue.delete(),
        });
      }
      return true;
    }, patience: const Duration(seconds: 10));
    if (!there) return false;
    Future<void> note([Iterable<String> items = const []]) async {
      // Read again: the artist may have changed something meanwhile.
      final latest = _local.readSentProfile(band.id);
      if (latest?.uid != uid) return;
      await _local.saveSentProfile(band.id, latest!.confirmed(items));
    }

    await note();
    final items = {
      for (final session in _local.readSessionHistory(band.id))
        '${session.id}.${SentProfile.mark(session.toJson())}': (
          bandDoc.collection('sessions').doc(session.id),
          session.toJson()
        ),
      for (final tip in _local.readRelayHistory(band.id))
        tip.id: (bandDoc.collection('relayTips').doc(tip.id), tip.toJson()),
    }..removeWhere((id, _) => before.items.contains(id));
    await _commitChunked(_db, [
      for (final (doc, data) in items.values)
        (batch) => batch.set(doc, {...data, 'updatedAtMs': now}),
    ]);
    await note(items.keys);
    await _noteStripeKey(uid, band.id);
    return true;
  }

  /// The Stripe key is not uploaded: it never goes into Firestore readable. It
  /// stays on this device under the same band id, where the cloud repository
  /// finds it and gives it its new name ([FirestoreRepository]). It has that
  /// name already when another account got the band before, by an upload that was
  /// cut off.
  Future<void> _noteStripeKey(String uid, String bandId) async {
    try {
      if (await _secure.readApiKey(bandId) != null ||
          await _secure.readDeviceKey(bandId) != null) {
        await _local.noteStripeKeyBand(uid, bandId);
      }
    } catch (_) {
      // Locked keychain: nothing breaks on this device.
    }
  }

  /// Returns what the account got, or null when the band was deleted here since
  /// the upload began.
  Future<_Sent?> _uploadBand(String uid, String bandId) async {
    final bandDoc = _bandDoc(uid, bandId);

    // First, because it may take long, and the artist goes on meanwhile. Not in
    // the account any more: deleted there on another device, maybe.
    final before = _local.readSentDetails(uid, bandId);
    final there = before == null && !_local.accountCopy(bandId).exists
        ? null
        : await _onServer(bandDoc);
    _checkAccount();
    final accountsTip = _read(there?['tipJar'], TipJar.fromJson);
    final accountsSongs =
        _read(there?['bandSettings'], BandSettings.fromJson)?.songRequests;
    // Only what may have been there and is not any more.
    final off = there == null
        ? const <String>{}
        : await _offOf(
            bandId,
            _linksHere(bandId).where((link) =>
                _local.accountCopy(bandId).inDoubt(link) &&
                link != accountsTip?.paymentLinkId &&
                !(accountsSongs?.stripeLinkTargets.containsKey(link) ??
                    false)));
    _checkAccount();

    final now = DateTime.now().millisecondsSinceEpoch;

    // Locked keychain: skip this band's secrets, never the migration. The
    // secret stays local-only in the keychain — which doubles as the cloud
    // profile's cache under the same band id — so nothing breaks on this
    // device, and the user can re-enter it to sync elsewhere.
    final secrets = await _secretsOf(bandId);
    // Without its page here it belongs to none, and the account's page may be
    // another one by now.
    final relaySecret =
        _local.readRelayJar(bandId) == null ? null : secrets?.relay;

    final sessions = _local.readSessionHistory(bandId);
    final tips = _local.readRelayHistory(bandId);
    final history = _local.historyMark(bandId);
    final mark = _local.uploadMark(bandId);
    final details = _local.detailsMark(bandId);
    final BandSettings(lastGoalMinor: goal, :lastGoalCurrency) =
        _local.readBandSettings(bandId);
    // An upload that was cut off may have brought the band there already. Links
    // that both have are the account's: it can have changed them since, and this
    // profile can have let go of them. One that only may be the account's stays
    // behind when the account has another in its place, or it would be lost.
    var tipJar = _local.readTipJar(bandId);
    var bandSettings = _local.readBandSettingsOrNull(bandId);
    if (there != null) {
      final copy = _local.accountCopy(bandId);
      final tip = tipJar?.paymentLinkId;
      if (copy.uses.contains(tip) ||
          off.contains(tip) ||
          tip != null && copy.inDoubt(tip) && accountsTip != null) {
        tipJar = null;
      }
      if (bandSettings != null && accountsSongs != null) {
        bandSettings = _withAccountsLinks(bandSettings, accountsSongs, copy);
      }
      bandSettings = _without(bandSettings, off);
    }
    // What is absent here is left out, and the merge leaves it in the account:
    // it was never set up, or the artist removed it here only.
    final data = _detailsOf(bandId, now, tipJar, bandSettings);
    if (data == null) return null;
    _checkAccount();

    // The details go up only when they changed here since the account confirmed
    // them last. Somebody may have changed them in the account meanwhile, and
    // that is newer than what has been lying here. The secret of the tip page
    // says nothing about that: the open account keeps its own in the keychain.
    final known =
        before != null && before.details == details && there != null;
    if (!known) {
      await _local.noteSending(uid, bandId);
      _checkAccount();
      try {
        await bandDoc.set(data, SetOptions(merge: true));
      } catch (e) {
        // When the account has left, this is no answer of the server.
        if (!_isTransient(e) && _accountHere()) {
          await _local.noteRefused(uid, bandId);
        }
        rethrow;
      }
      _checkAccount();
      await _local.noteArrived(uid, bandId,
          tipJar: tipJar ?? accountsTip,
          songs: bandSettings?.songRequests ?? accountsSongs);
      _checkAccount();
      await _local.noteSentDetails(uid, bandId, details: details, goal: goal);
      _checkAccount();
    } else {
      // A set played here since then: its goal goes, and nothing else.
      if (goal != null && goal != before.goal) {
        await bandDoc.set({
          'bandSettings': {
            'lastGoalMinor': goal,
            'lastGoalIn': ?BandSettings.goalIn(goal, lastGoalCurrency),
          },
          'updatedAtMs': now,
        }, SetOptions(merge: true));
        _checkAccount();
        await _local.noteSentDetails(uid, bandId,
            details: details, goal: goal, secret: before.secret);
        _checkAccount();
      }
      await _local.noteArrived(uid, bandId,
          tipJar: accountsTip, songs: accountsSongs);
      _checkAccount();
    }
    // A detail like the others, and right after them. When only the secret is
    // missing there, it goes to its own page alone: somebody may have set up
    // another one in the account since.
    if (relaySecret != null &&
        (!known ||
            !before.secret &&
                _pageOf(there) == _local.readRelayJar(bandId)?.jarId)) {
      // A refusal of the server ends the move like any other: without its
      // secret the profile is not whole in the account.
      await bandDoc.collection('secrets').doc('v1').set({
        'relaySecret': relaySecret,
        'updatedAtMs': now,
      }, SetOptions(merge: true));
      _checkAccount();
      await _local.noteSentDetails(uid, bandId,
          details: details, goal: goal, secret: true);
      _checkAccount();
    }

    await _commitChunked(_db, [
      for (final session in sessions)
        (batch) => batch.set(bandDoc.collection('sessions').doc(session.id),
            {...session.toJson(), 'updatedAtMs': now}),
      for (final tip in tips)
        (batch) => batch.set(bandDoc.collection('relayTips').doc(tip.id),
            {...tip.toJson(), 'updatedAtMs': now}),
    ], before: _checkAccount);
    _checkAccount();

    // The Stripe key is not uploaded: it never goes into Firestore readable.
    // It stays on this device under the same band id, where the cloud
    // repository finds it and gives it its new name ([FirestoreRepository]).
    // It has that name already when another account got the band before, by an
    // upload that was cut off.
    if (secrets?.stripe != null) await _local.noteStripeKeyBand(uid, bandId);
    // A deleted account has nothing any more, and its notes are gone already.
    _checkAccount();
    await _local.noteInAccount(uid, bandId, history: history);
    return (mark: mark, secrets: secrets);
  }

  /// What the server has at [doc], or null when it has nothing there. Waits for
  /// the connection, as a write does, where a plain read would fail.
  static Future<Map<String, dynamic>?> _onServer(
      DocumentReference<Map<String, dynamic>> doc) async {
    final answer = Completer<Map<String, dynamic>?>();
    final changes = doc.snapshots(includeMetadataChanges: true).listen(
      (snapshot) {
        if (snapshot.metadata.isFromCache || answer.isCompleted) return;
        answer.complete(snapshot.data());
      },
      onError: (Object e, StackTrace st) {
        if (!answer.isCompleted) answer.completeError(e, st);
      },
    );
    try {
      return await answer.future;
    } finally {
      unawaited(changes.cancel());
    }
  }

  /// The id of the tip page of [band] in the account.
  static Object? _pageOf(Map<String, dynamic> band) => switch (band) {
        {'relayJar': {'jarId': final Object id}} => id,
        _ => null,
      };

  /// The band as it goes up, with the links that are its own. Null when it was
  /// deleted here.
  Map<String, dynamic>? _detailsOf(
      String bandId, int now, TipJar? tipJar, BandSettings? bandSettings) {
    final band = _local
        .readAccountsRegistry()
        ?.accounts
        .where((band) => band.id == bandId)
        .firstOrNull;
    if (band == null) return null;
    return {
      ..._fieldsOf(band, tipJar: tipJar, bandSettings: bandSettings),
      'createdAtMs': band.createdAtMs,
      'updatedAtMs': now,
    };
  }

  static T? _read<T>(Object? json, T Function(Map<String, dynamic>) decode) {
    try {
      return json is Map ? decode(json.cast<String, dynamic>()) : null;
    } catch (_) {
      return null;
    }
  }

  /// [here] with the song links of [there], the settings the band has in the
  /// account already. A song keeps a link of this profile's own, and one in
  /// doubt when the account has none for it ([copy]).
  static BandSettings _withAccountsLinks(
      BandSettings here, SongRequestSettings there, OtherCopy copy) {
    final links = {
      for (final song in there.songs)
        if (song.stripe case final link?)
          song.id: song.copyWith(
              priceMinor: song.priceMinor ?? there.defaultPriceMinor,
              stripe: link.currency == null && there.currency != null
                  ? link.inCurrency(there.currency!)
                  : link),
    };
    bool isAccounts(SongEntry song) => switch (song.stripe?.paymentLinkId) {
          null => true,
          final link => copy.uses.contains(link) ||
              copy.inDoubt(link) && links.containsKey(song.id),
        };
    final songs = [
      for (final song in here.songRequests.songs)
        isAccounts(song)
            ? song.copyWith(stripe: links[song.id]?.stripe)
            : song,
    ];
    final ids = {for (final song in songs) song.id};
    // Prices are numbers in the currency of the settings.
    final others = here.songRequests.currency == there.currency ||
            here.songRequests.currency == null
        ? links.values.where((song) => !ids.contains(song.id))
        : const <SongEntry>[];
    return here.copyWith(
        songRequests: here.songRequests.copyWith(songs: [
      ...songs,
      ...others.take(SongRequestSettings.maxSongs - songs.length),
    ]));
  }

  Future<void> _awaitPendingWrites() async {
    try {
      await _db.waitForPendingWrites();
    } on UnimplementedError {
      // A platform stub without it has no offline queue to drain.
    } on NoSuchMethodError {
      // fake_cloud_firestore: writes commit synchronously, nothing pends.
    }
  }
}

/// Firestore caps a batch at 500 writes; stay under it with headroom.
const _batchLimit = 400;

Future<void> _commitChunked(
    FirebaseFirestore db, List<void Function(WriteBatch)> ops,
    {void Function()? before}) async {
  for (var i = 0; i < ops.length; i += _batchLimit) {
    final end = i + _batchLimit > ops.length ? ops.length : i + _batchLimit;
    before?.call();
    final batch = db.batch();
    for (final op in ops.sublist(i, end)) {
      op(batch);
    }
    await batch.commit();
  }
}
