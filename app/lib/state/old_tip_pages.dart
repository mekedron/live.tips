import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/relay/firestore_tip_channel.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../data/secure_store.dart';
import 'auth_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';
import 'tip_page_closer.dart';

/// The tip pages that a band without an account got a new link for during a
/// set. Tips can still wait on such a page, and they are nowhere else. So it is
/// read once more, its tips go into the set, and only then it is deleted. While
/// that fails, it stays, also after the set and after a restart. A page that the
/// account's copy of the band uses is never deleted, but it takes no requests for
/// this set any more, and the songs of the profile come off it.
///
/// An account needs none of this: the server writes its tips into the set.
///
/// The pages of a deleted band are here, too, when the server could not be asked
/// to delete them. They show the artist's payment name until they are gone.
class OldTipPages {
  OldTipPages(this._ref) {
    _ref.onDispose(() => _retry?.cancel());
  }

  final Ref _ref;
  Timer? _retry;
  Duration _pause = firstPause;
  bool _running = false;
  bool _again = false;

  static const firstPause = Duration(seconds: 10);
  static const longestPause = Duration(minutes: 5);

  LocalStore get _local => _ref.read(localStoreProvider);
  SecureStore get _secure => _ref.read(secureStoreProvider);

  /// To be called before the band has another page: the secret would be lost.
  Future<void> keep(OldTipPage page, String secret) async {
    // In the slot of a band, under the name of the page.
    await _secure.writeRelaySecret(page.jarId, secret);
    await _local.saveOldTipPages([
      for (final other in _local.readOldTipPages())
        if (other.jarId != page.jarId) other,
      page,
    ]);
  }

  Future<void> forget(String jarId) async {
    await _local.saveOldTipPages([
      for (final page in _local.readOldTipPages())
        if (page.jarId != jarId) page,
    ]);
    try {
      await _secure.deleteRelaySecret(jarId);
    } catch (_) {
      // Locked keychain. It opens nothing any more.
    }
  }

  /// Whether [page] stays online: the copy of its band in an account uses it, or
  /// may use it.
  bool _staysOnline(OldTipPage page) =>
      _local.hasBand(page.bandId) &&
      _ref.read(accountCopyProvider)(page.bandId).spares(page.jarId);

  /// Band [bandId] is being deleted, and its sets with it. Its old pages go,
  /// and the page [jarId] that it has now. Returned are those that could not be
  /// deleted yet: they are for [deleteLater], once the band is gone.
  Future<List<({String jarId, String secret})>> dropBand(String bandId,
      {String? jarId, String? secret}) async {
    final left = <({String jarId, String secret})>[];
    // The profile without an account lets go of a page that an account deletes.
    final spared = _ref.read(accountDataRepositoryProvider)
            is! FirestoreRepository &&
        jarId != null &&
        _staysOnline((bandId: bandId, jarId: jarId, sessionId: null));
    if (jarId != null &&
        secret != null &&
        !spared &&
        !await _delete(jarId, secret)) {
      left.add((jarId: jarId, secret: secret));
    }
    for (final page in _local.readOldTipPages()) {
      if (page.bandId != bandId) continue;
      String? old;
      try {
        old = await _secure.readRelaySecret(page.jarId);
      } catch (_) {
        // Locked keychain.
      }
      if (old != null && _staysOnline(page)) {
        try {
          // Without a set nothing is open there for it.
          if (page.sessionId != null) await _closeRequests(page, old);
          await _takeSongsOff(page, old);
        } catch (_) {
          // Best effort.
        }
      } else if (old != null && !await _delete(page.jarId, old)) {
        left.add((jarId: page.jarId, secret: old));
        continue;
      }
      await forget(page.jarId);
    }
    return left;
  }

  /// Band [bandId] is deleted, and [pages] go as soon as the server can be
  /// asked, also after a restart.
  Future<void> deleteLater(
      String bandId, List<({String jarId, String secret})> pages) async {
    if (pages.isEmpty) return;
    for (final (:jarId, :secret) in pages) {
      try {
        await keep((bandId: bandId, jarId: jarId, sessionId: null), secret);
      } catch (e) {
        // Locked keychain. The band goes all the same.
        debugPrint('page of a deleted band: ${e.runtimeType}');
      }
    }
    unawaited(empty());
  }

  /// False when the server could not be asked. A page that is gone or refuses
  /// the secret is no matter of ours any more.
  Future<bool> _delete(String jarId, String secret) async {
    try {
      await _ref
          .read(relayClientProvider)
          .deleteJar(jarId: jarId, secret: secret);
      return true;
    } on RelayApiException catch (e) {
      return e.isNotFound || e.code == 'permission-denied';
    } catch (_) {
      return false;
    }
  }

  /// Deletes [page] of a deleted band. False when it has to be tried again.
  Future<bool> _deleteLeft(OldTipPage page) async {
    // The app was closed before the band was gone: it still has the page.
    if (_local.hasBand(page.bandId) &&
        _local.readRelayJar(page.bandId)?.jarId == page.jarId) {
      return true;
    }
    final repo = _ref.read(accountDataRepositoryProvider);
    if (repo is FirestoreRepository && !repo.serverAnswered) return false;
    // An account may have it that this device had not heard of.
    final used =
        _ref.read(accountCopyProvider)(page.bandId).spares(page.jarId) ||
        repo.listBands().any(
            (band) => repo.readRelayJar(band.id)?.jarId == page.jarId);
    if (!used) {
      final String? secret;
      try {
        secret = await _secure.readRelaySecret(page.jarId);
      } catch (_) {
        return false; // Locked keychain.
      }
      if (secret != null && !await _delete(page.jarId, secret)) return false;
    }
    if (_ref.mounted) await forget(page.jarId);
    return true;
  }

  /// [page] takes no more requests: nobody would hear of them, and the set can
  /// stop before its tips are read. False when a message that opens them again
  /// can still arrive.
  Future<bool> _closeRequests(OldTipPage page, String secret) async {
    final jar = _local.readRelayJar(page.bandId);
    if (jar == null) return true;
    final line = _ref.read(jarRequestsLinesProvider)(page.jarId);
    final openMayFollow = line.mayStillOpen;
    final call = _ref.read(relayClientProvider).setJarRequests(
        jar: jar.copyWith(jarId: page.jarId),
        secret: secret,
        open: false,
        // The account may play a newer set there.
        closeOf: page.sessionId);
    line.track(call, closes: true);
    await call.timeout(TipPageCloser.patience);
    return !openMayFollow;
  }

  /// The songs of the profile come off [page], where the account goes on.
  Future<void> _takeSongsOff(OldTipPage page, String secret) async {
    final repo = _ref.read(accountDataRepositoryProvider);
    final jar = _local.readRelayJar(page.bandId);
    if (jar == null || repo is FirestoreRepository) return;
    await _ref
        .read(stripeKeyProvider.notifier)
        .leaveOldPage(
            repo, page.bandId, jar.copyWith(jarId: page.jarId), secret)
        .timeout(TipPageCloser.patience);
  }

  /// Empties and deletes what can be reached now. The rest is tried again
  /// later, by itself.
  Future<void> empty() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _retry?.cancel();
    var left = false;
    try {
      do {
        _again = false;
        left = false;
        for (final page in _local.readOldTipPages()) {
          final done = await _empty(page);
          if (!_ref.mounted) return;
          left = left || !done;
        }
      } while (_again);
    } finally {
      _running = false;
    }
    if (!left) {
      _pause = firstPause;
      return;
    }
    _retry = Timer(_pause, empty);
    _pause = _pause * 2 > longestPause ? longestPause : _pause * 2;
  }

  /// False when it has to be tried again.
  Future<bool> _empty(OldTipPage page) async {
    final sessionId = page.sessionId;
    if (sessionId == null) return _deleteLeft(page);
    final repo = _ref.read(accountDataRepositoryProvider);
    final db = _ref.read(firestoreProvider);
    // The new page is not there yet, or never came.
    if (db == null || repo.readRelayJar(page.bandId)?.jarId == page.jarId) {
      return true;
    }
    // Its band can be in another account or on its way into one. While the move
    // is not through, it can write the band's sets again without the tips.
    bool isHere() =>
        _isOpen(repo) &&
        _ref.read(appStateProvider.notifier).hasBand(repo, page.bandId) &&
        (repo is! FirestoreRepository || !_local.hasBand(page.bandId));
    if (!isHere()) return false;
    final client = _ref.read(relayClientProvider);
    try {
      final secret = await _secure.readRelaySecret(page.jarId);
      if (secret != null) {
        if (_staysOnline(page) && !await _closeRequests(page, secret)) {
          return false;
        }
        if (!isHere()) return false;
        final tips = await readPendingTips(
          db: db,
          auth: _ref.read(relayAuthProvider),
          client: client,
          jarId: page.jarId,
          secret: secret,
        );
        if (!isHere()) return false;
        await _ref
            .read(liveSessionProvider.notifier)
            .addLateTips(repo, page.bandId, sessionId, tips);
        if (!isHere()) return false;
        if (_staysOnline(page)) {
          await _takeSongsOff(page, secret);
        } else {
          await client.deleteJar(jarId: page.jarId, secret: secret);
        }
      }
    } catch (e) {
      debugPrint('old tip page: ${e.runtimeType}');
      if (!_ref.mounted) return true;
      if (e is! RelayApiException || !e.isNotFound) return false;
      // Gone, and its tips with it.
    }
    await forget(page.jarId);
    return true;
  }

  bool _isOpen(AccountDataRepository repo) =>
      _ref.mounted && identical(repo, _ref.read(accountDataRepositoryProvider));
}

final oldTipPagesProvider = Provider<OldTipPages>(OldTipPages.new);
