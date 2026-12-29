import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/band_settings.dart';
import '../domain/other_copy.dart';
import '../domain/song_request_settings.dart';
import '../domain/tip_jar.dart';
import 'local_store.dart';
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
  })  : _local = local,
        _secure = secure,
        _db = db,
        _accountHere = accountHere ?? (() => true),
        _onConfirmed = onConfirmed;

  final LocalStore _local;
  final SecureStore _secure;
  final FirebaseFirestore _db;

  /// Whether the account is still signed in here, in the session the move
  /// began with.
  final bool Function() _accountHere;

  /// Called once the server has everything, right before the local copies go.
  final void Function()? _onConfirmed;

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
        await _local.wipeAccount(id);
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

  /// Returns what the account got, or null when the band was deleted here since
  /// the upload began.
  Future<_Sent?> _uploadBand(String uid, String bandId) async {
    final bandDoc =
        _db.collection('users').doc(uid).collection('bands').doc(bandId);

    // First, because it may take long, and the artist goes on meanwhile. Not in
    // the account any more: deleted there on another device, maybe.
    final before = _local.readSentDetails(uid, bandId);
    final there = before == null && !_local.accountCopy(bandId).exists
        ? null
        : await _onServer(bandDoc);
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
    // An upload that was cut off may have brought the band there already. Links
    // that both have are the account's: it can have changed them since, and this
    // profile can have let go of them. One that only may be the account's stays
    // behind when the account has another in its place, or it would be lost.
    var tipJar = _local.readTipJar(bandId);
    var bandSettings = _local.readBandSettingsOrNull(bandId);
    TipJar? accountsTip;
    SongRequestSettings? accountsSongs;
    if (there != null) {
      final copy = _local.accountCopy(bandId);
      accountsTip = _read(there['tipJar'], TipJar.fromJson);
      accountsSongs =
          _read(there['bandSettings'], BandSettings.fromJson)?.songRequests;
      final tip = tipJar?.paymentLinkId;
      if (copy.uses.contains(tip) ||
          tip != null && copy.inDoubt(tip) && accountsTip != null) {
        tipJar = null;
      }
      if (bandSettings != null && accountsSongs != null) {
        bandSettings = _withAccountsLinks(bandSettings, accountsSongs, copy);
      }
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
      await _local.noteSentDetails(uid, bandId, details: details);
      _checkAccount();
    } else {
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
          details: details, secret: true);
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
      'name': band.name,
      'createdAtMs': band.createdAtMs,
      'country': ?band.country,
      'currency': ?band.currency,
      'thankYouMessage': ?band.thankYouMessage,
      'tipJar': ?tipJar?.toJson(),
      'relayJar': ?_local.readRelayJar(bandId)?.toJson(),
      'bandSettings': ?bandSettings?.toJson(),
      if (_local.readHadPaymentMethod(bandId)) 'hadPaymentMethod': true,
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
    {required void Function() before}) async {
  for (var i = 0; i < ops.length; i += _batchLimit) {
    final end = i + _batchLimit > ops.length ? ops.length : i + _batchLimit;
    before();
    final batch = db.batch();
    for (final op in ops.sublist(i, end)) {
      op(batch);
    }
    await batch.commit();
  }
}
