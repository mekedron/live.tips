import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';
import 'stripe_leftovers.dart';
import 'venue_providers.dart';

/// Leaves accounts that were deleted on another device, and removes their
/// Stripe keys from this one.
///
/// It looks after every account this device knows or holds a key of: the open
/// one, others that are signed in, and those whose session has ended. A removed
/// key cannot be brought back and may be the artist's only one, so the one
/// thing that counts is the server's clear "this account does not exist"
/// ([accountExistsProvider]). Missing data, a refused read or an ended session
/// are at most a reason to ask now.
class DeletedAccounts {
  DeletedAccounts(this._ref);

  final Ref _ref;

  /// How long an account that is there is not asked about again.
  static const _restFor = Duration(hours: 1);

  final _seenAt = <String, DateTime>{};
  final _except = <String>{};
  Future<void> _last = Future.value();

  /// Asks about the accounts whose turn it is, and about [suspect] in any case.
  Future<void> look({String? suspect}) =>
      _last = _last.then((_) => _look(suspect)).catchError((Object _) {});

  /// Runs [work], which deletes account [uid] itself and leaves it itself.
  Future<T> exceptWhile<T>(String uid, Future<T> Function() work) async {
    _except.add(uid);
    try {
      return await work();
    } finally {
      _except.remove(uid);
    }
  }

  Set<String> get _known => {
        for (final account in _ref.read(accountsDirectoryProvider).accounts)
          if (!account.isLocal) account.id,
        ..._ref.read(localStoreProvider).readStripeKeyAccounts(),
      };

  Future<void> _look(String? suspect) async {
    for (final uid in _known) {
      if (!_ref.mounted) return;
      final now = _ref.read(clockProvider)();
      final seen = _seenAt[uid];
      if (uid != suspect && seen != null && now.difference(seen) < _restFor) {
        continue;
      }
      final exists = await _ref.read(accountExistsProvider)(uid);
      if (!_ref.mounted) return;
      if (exists == true) _seenAt[uid] = now;
      if (exists == false && !_except.contains(uid)) await _leave(uid);
    }
  }

  Future<void> _leave(String uid) async {
    final keys = _ref.read(stripeKeyProvider.notifier);
    if (_ref.read(authControllerProvider).user?.uid == uid &&
        _ref
            .read(stripeLeftoversProvider.notifier)
            .unconfirmed(uid)
            .isNotEmpty) {
      // It was deleted from here, and the answer never came. What is left at
      // Stripe is cleaned up with the key, so that comes first.
      await keys.settleLeftovers(ask: true);
      if (!_ref.mounted || !_known.contains(uid)) return;
    }
    _ref.read(liveSessionProvider.notifier).accountDeleted(uid);
    await keys.leaveAccount(uid);
    if (!_ref.mounted) return;
    if (_ref.read(venueSessionProvider)?.uid == uid) {
      await _ref.read(venueSessionProvider.notifier).endSession();
    }
    await _ref.read(stripeLeftoversProvider.notifier).show();
  }
}

final deletedAccountsProvider =
    Provider<DeletedAccounts>((ref) => DeletedAccounts(ref));
