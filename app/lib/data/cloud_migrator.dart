import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/band_account.dart';
import '../domain/profile_save.dart';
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
  CloudUploadException(this.cause, this.stackTrace, {required this.transient});

  final Object cause;
  final StackTrace stackTrace;

  /// True when a later attempt could plausibly win — the network dropped, the
  /// backend was unreachable. False for everything else: a rejected write, a
  /// value Firestore refuses, a bug of ours. Those repeat forever, and a
  /// promise to resume them is a lie told once per launch.
  final bool transient;

  /// One line, fit to show a human: the SDK's own sentence when it has one.
  String get message {
    final e = cause;
    if (e is FirebaseException) {
      final text = e.message;
      return text == null || text.isEmpty ? e.code : text;
    }
    return '$e';
  }

  @override
  String toString() =>
      'CloudUploadException(${transient ? 'transient' : 'permanent'}): $cause';
}

/// Only the reasons a later attempt could actually clear count as transient.
/// Everything unrecognised is PERMANENT on purpose: an unknown failure that
/// re-arms itself every launch is precisely the bug this file is fixing, and
/// the artist is better served by "this could not be moved" plus the reason
/// than by a resume that never comes.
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
/// 2. Per band, idempotently: set the band doc (name, jars, settings),
///    batch-set the history docs, merge the keychain secrets into
///    `secrets/v1`. Every doc id is the stable local id, so a resumed run
///    overwrites its own partial work rather than duplicating it — and it
///    skips bands whose local data is already gone (step 4 ran before the
///    crash): those are uploaded whole, and re-reading their wiped blobs
///    would push default settings over the cloud copy.
/// 3. Commit point: [FirebaseFirestore.waitForPendingWrites] — reached only
///    online, so the local wipe below can never outrun the upload.
/// 4. Wipe each local band, leave the local registry holding whatever did NOT
///    move (nothing, when everything did — an empty local profile is a legal,
///    routable state, and no placeholder band is minted to stand in for it),
///    clear the flag. Keychain entries stay put: they are now the cloud
///    profile's keychain cache under the same band ids.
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
  })  : _local = local,
        _secure = secure,
        _db = db;

  final LocalStore _local;
  final SecureStore _secure;
  final FirebaseFirestore _db;

  /// True when a crashed upload needs resuming (pending flag set).
  bool get hasPendingUpload => _local.readCloudUploadPending() != null;

  /// Uploads this device's local bands into [uid]'s Firestore subtree, or
  /// resumes a crashed upload. Safe to call when there is nothing to do.
  ///
  /// [selectedBandIds] scopes a FRESH run to a subset — the artist ticked some
  /// profiles and left the rest local. Null means every local band, which is
  /// what the permanent Settings door and the crash-resume path both pass. A
  /// band left out is not touched: it is not uploaded, not wiped, and stays in
  /// the local registry exactly as it was (see [_upload]'s `remaining`). A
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
      debugPrint(
          'cloud upload failed (${transient ? 'transient' : 'permanent'}): $e');
      if (!transient) {
        // Nothing a next boot can do about this one. Leaving the flag set
        // would re-arm the identical attempt on every launch — the same
        // failure, the same reassuring lie, forever. The local data is
        // untouched (the wipe lives past the commit point), so the profiles
        // are still there, and the Settings row can still try again once
        // whatever denied the write is fixed.
        await _local.clearCloudUploadPending();
      }
      throw CloudUploadException(e, st, transient: transient);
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
      // resumed under this uid. Clear it and start fresh — whatever the old
      // run had already committed lives safely under the old uid.
      await _local.clearCloudUploadPending();
      pending = null;
    }

    final registry = _local.readAccountsRegistry();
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

    await _local.saveCloudUploadPending(uid, [for (final b in bands) b.id]);

    final total = bands.length;
    var done = 0;
    for (final band in bands) {
      onProgress?.call(band.name, done, total);
      await _uploadBand(uid, band);
      done++;
      onProgress?.call(band.name, done, total);
    }

    // Commit point — nothing below runs until the server has everything.
    await _awaitPendingWrites();

    // The just-migrated bands' new home should open ON one of them.
    final migratedActiveId = bands.any((b) => b.id == registry.activeId)
        ? registry.activeId
        : bands.first.id;
    await _local.saveActiveCloudBand(uid, migratedActiveId);

    for (final band in bands) {
      await _local.wipeAccount(band.id);
    }
    final uploadedIds = {for (final b in bands) b.id};
    final remaining = [
      for (final band in registry.accounts)
        if (!uploadedIds.contains(band.id)) band,
    ];
    // Every local band moved: the local registry is left EMPTY. It used to be
    // left with one fresh unnamed band — a deliberate placeholder, so that
    // switching back to the local profile landed on a ready band rather than
    // on a picker, "because a move is not a removal". Its own comment carried
    // the refutation: *with an empty registry routable now*. It is. An empty
    // local profile lands on the create step, with the switcher and Settings on
    // it (#38/#40) — the local profile is switchable-to whether or not it holds
    // a band. What the placeholder actually did was hand the artist a profile
    // they never made: unnamed, dataless, and indistinguishable from the one
    // main() used to mint at boot (#50). It is gone, and nothing takes its
    // place: a band is born from a name (#44).
    await _local.saveAccountsRegistry(AccountsRegistry(
      accounts: remaining,
      activeId: remaining.any((b) => b.id == registry.activeId)
          ? registry.activeId
          : (remaining.isEmpty ? '' : remaining.first.id),
    ));
    await _local.clearCloudUploadPending();
    return migratedActiveId;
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

  /// What of [band] goes into its document.
  Map<String, Object> _fieldsOf(BandAccount band) => {
        'name': band.name,
        'country': ?band.country,
        'currency': ?band.currency,
        'thankYouMessage': ?band.thankYouMessage,
        'tipJar': ?_local.readTipJar(band.id)?.toJson(),
        'relayJar': ?_local.readRelayJar(band.id)?.toJson(),
        'bandSettings': ?_local.readBandSettingsOrNull(band.id)?.toJson(),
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
    // Nothing waits from here until the note is written, so no change on the
    // phone falls between the two.
    final now = DateTime.now().millisecondsSinceEpoch;
    final fields = _fieldsOf(band);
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

  Future<void> _uploadBand(String uid, BandAccount band) async {
    final bandDoc = _bandDoc(uid, band.id);
    final now = DateTime.now().millisecondsSinceEpoch;

    // Every local blob is null-guarded, settings included: a resumed run can
    // reach here AFTER the crashed run's local wipe, when readBandSettings
    // would answer defaults — and writing those would overwrite the real
    // settings the crashed run had already committed to the cloud. An absent
    // blob is always right to skip: absent means "already uploaded and wiped"
    // or "never configured", and the merge below leaves the cloud doc as it
    // should be either way. (Skipping the whole band instead was wrong: "no
    // local data" cannot tell a wiped band from a named-but-never-configured
    // one, whose name still has to move.)
    await bandDoc.set({
      ..._fieldsOf(band),
      'createdAtMs': band.createdAtMs,
      'updatedAtMs': now,
    }, SetOptions(merge: true));

    await _commitChunked(_db, [
      for (final session in _local.readSessionHistory(band.id))
        (batch) => batch.set(bandDoc.collection('sessions').doc(session.id),
            {...session.toJson(), 'updatedAtMs': now}),
      for (final tip in _local.readRelayHistory(band.id))
        (batch) => batch.set(bandDoc.collection('relayTips').doc(tip.id),
            {...tip.toJson(), 'updatedAtMs': now}),
    ]);

    await _noteStripeKey(uid, band.id);
    try {
      final relaySecret = await _secure.readRelaySecret(band.id);
      if (relaySecret != null) {
        await bandDoc.collection('secrets').doc('v1').set({
          'relaySecret': relaySecret,
          'updatedAtMs': now,
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // Locked keychain: skip this band's secrets, never the migration.
      // The secret stays local-only in the keychain — which doubles as the
      // cloud profile's cache under the same band id — so nothing breaks
      // on this device, and the user can re-enter it to sync elsewhere.
    }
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
