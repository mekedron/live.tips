import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/transact.dart';
import '../data/local_store.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/firestore_repository.dart';
import '../domain/app_account.dart';
import 'cloud_session_coordinator.dart';
import 'providers.dart';

/// Closes the song requests on the tip page of a band whose set is over, when
/// "Stop" did not get through to it. `SetSettler` says when.
///
/// The page is looked up each time, because the band can get a new one.
class TipPageCloser {
  TipPageCloser(this._ref);

  final Ref _ref;

  /// How long one message may take before it is tried again later.
  static const patience = Duration(seconds: 10);

  /// The account whose band [page] is about: a band without one can have moved
  /// into an account since. [kLocalAccountId] without an account, null while
  /// this device does not know the band.
  String? ownerOf(PageToClose page) {
    if (page.owner != kLocalAccountId) return page.owner;
    if (_ref.read(localStoreProvider).hasBand(page.bandId)) return page.owner;
    final repo = _ref.read(accountDataRepositoryProvider);
    return repo is FirestoreRepository &&
            repo.listBands().any((band) => band.id == page.bandId)
        ? repo.uid
        : null;
  }

  /// True when nothing is left to do. False, or an error: try again later.
  /// [db] is the Firestore of [owner], and null without an account. Nothing is
  /// sent once [wanted] says no.
  Future<bool> close(PageToClose page, String owner, FirebaseFirestore? db,
          {required bool Function() wanted}) =>
      db == null
          ? _withoutAccount(page, wanted)
          : _inAccount(page, owner, db, wanted);

  Future<bool> _withoutAccount(
      PageToClose page, bool Function() wanted) async {
    final secret =
        await _ref.read(secureStoreProvider).readRelaySecret(page.bandId);
    if (!wanted()) return false;
    final jar = _ref.read(localStoreProvider).readRelayJar(page.bandId);
    if (jar == null) return true;
    if (secret == null) return false;
    return _send(
        jar.jarId,
        () => _ref
            .read(relayClientProvider)
            .setJarRequests(jar: jar, secret: secret, open: false));
  }

  Future<bool> _inAccount(PageToClose page, String uid, FirebaseFirestore db,
      bool Function() wanted) async {
    // The server's word: this device's copy can be older than a set or a page
    // from another device.
    final there = await transact<({String? jarId, bool open})?>(db, [
      db.doc('users/$uid/live/current'),
      db.doc('users/$uid/bands/${page.bandId}'),
    ], (tx, docs) {
      final [live, band] = docs;
      if (!band.exists || _playsOn(live.data(), page)) return null;
      final jar = band.data()?['relayJar'];
      return (
        jarId: jar is Map ? jar['jarId'] as String? : null,
        open: _othersMayPlay(live.data(), page),
      );
    }, wanted: wanted);
    if (there == null) return true;
    if (there.open) return false;
    if (!wanted()) return false;

    // A new page of this device may be on its way to the account.
    final open = _ref.read(accountDataRepositoryProvider);
    final repo = open is FirestoreRepository && open.uid == uid ? open : null;
    final jars = {?there.jarId, ?repo?.readRelayJar(page.bandId)?.jarId};
    String? secret;
    try {
      secret = await (repo?.readRelaySecret(page.bandId) ??
          _ref.read(secureStoreProvider).readRelaySecret(page.bandId));
    } catch (_) {
      // Locked keychain. The account that owns the page needs no secret.
    }
    if (!wanted()) return false;
    final call = _ref.read(accountCallablesProvider)(uid);
    final closed = await Future.wait([
      for (final jarId in jars)
        _send(
            jarId,
            () => call('setJarRequests', {
                  'jarId': jarId,
                  'secret': ?secret,
                  'open': false,
                  'closeOf': page.sessionId,
                })),
    ]);
    return closed.every((done) => done);
  }

  /// Whether a set of the band runs, other than the one that was stopped here.
  /// Its requests are its own, and so are those of a stopped set that another
  /// device plays on.
  bool _playsOn(Map<String, dynamic>? live, PageToClose page) =>
      live != null &&
      live['active'] == true &&
      live['bandId'] == page.bandId &&
      CloudSessionCoordinator.leaseAlive(
          (live['leaderLeaseUntilMs'] as num?)?.toInt() ?? 0) &&
      !(live['sessionId'] == page.sessionId &&
          live['leaderDeviceId'] == _ref.read(deviceIdProvider));

  /// Whether the set still runs under this device's name, with another device in
  /// it. This one was signed out and could not end it. Soon the other one leads,
  /// or its time runs out.
  bool _othersMayPlay(Map<String, dynamic>? live, PageToClose page) =>
      live != null &&
      live['active'] == true &&
      live['sessionId'] == page.sessionId &&
      CloudSessionCoordinator.othersIn(live, _ref.read(deviceIdProvider))
          .isNotEmpty;

  Future<bool> _send(String jarId, Future<void> Function() close) async {
    final line = _ref.read(jarRequestsLinesProvider)(jarId);
    // One that can still open the requests again after this.
    final openMayFollow = line.mayStillOpen;
    final call = close();
    line.track(call, closes: true);
    try {
      await call.timeout(patience);
    } on RelayApiException catch (e) {
      if (!e.isNotFound) rethrow;
    } on FirebaseFunctionsException catch (e) {
      if (e.code != 'not-found') rethrow;
    }
    return !openMayFollow;
  }
}

final tipPageCloserProvider = Provider<TipPageCloser>(TipPageCloser.new);
