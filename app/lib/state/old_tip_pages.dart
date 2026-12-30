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

  /// Band [bandId] is being deleted, and its sets with it.
  Future<void> dropBand(String bandId) async {
    for (final page in _local.readOldTipPages()) {
      if (page.bandId != bandId) continue;
      try {
        final secret = await _secure.readRelaySecret(page.jarId);
        if (secret != null && _staysOnline(page)) {
          await _closeRequests(page, secret);
          await _takeSongsOff(page, secret);
        } else if (secret != null) {
          await _ref
              .read(relayClientProvider)
              .deleteJar(jarId: page.jarId, secret: secret);
        }
      } catch (_) {
        // Best effort, like the band's own page.
      }
      await forget(page.jarId);
    }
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
            .addLateTips(repo, page.bandId, page.sessionId, tips);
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
