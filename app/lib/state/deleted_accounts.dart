import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/account_service.dart';
import 'auth_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';
import 'stripe_leftovers.dart';
import 'venue_providers.dart';

/// Leaves accounts that were deleted on another device, or that the artist
/// signed this device out of from there ("Revoke", "Sign out everywhere else"),
/// and removes their Stripe keys from this one.
///
/// It looks after every account this device knows or holds a key of: the open
/// one, others that are signed in, and those whose session has ended. A removed
/// key cannot be brought back and may be the artist's only one, so the one
/// thing that counts is the server's clear word about the account and this
/// device ([accountStandingProvider]). Missing data, a refused read or an ended
/// session are at most a reason to ask now.
class DeletedAccounts {
  DeletedAccounts(this._ref);

  final Ref _ref;

  /// How long an account that is there is not asked about again.
  static const _restFor = Duration(hours: 1);

  final _seenAt = <String, DateTime>{};
  Future<void> _last = Future.value();

  /// The accounts this device is being signed out of right now.
  final _signingOut = <String, Future<void>>{};

  /// How long the end of a set may hold up the sign-out. Its keys are gone by
  /// then.
  static const _setPatience = Duration(seconds: 20);

  /// Asks about the accounts whose turn it is, and about [suspect] in any case.
  Future<void> look({String? suspect}) =>
      _last = _last.then((_) => _look(suspect)).catchError((Object _) {});

  /// Asks about every account this device has a Stripe key of, right before a
  /// code may let it into one of them again: that takes the mark away by which
  /// it learns that it was signed out, and an old key would stay. A question or
  /// a sign-out that is under way comes first: its end must not meet the new
  /// session. False when one of the accounts got no answer.
  Future<bool> clearedForCode() async {
    final unanswered = <String>{};
    final look = _last.then((_) async {
      await Future.wait(_signingOut.values.toList());
      if (!_ref.mounted) return;
      unanswered.addAll(_ref.read(localStoreProvider).readStripeKeyAccounts());
      await _look(null, all: true, unanswered: unanswered);
    });
    _last = look.catchError((Object _) {});
    try {
      await look;
    } catch (_) {
      return false;
    }
    return unanswered.isEmpty;
  }

  /// The accounts that [exceptWhile] is at work on.
  final _except = <String>{};

  /// Runs [work], which deletes account [uid] itself and leaves it itself. No
  /// set starts in it meanwhile. When the server does not answer, that ends with
  /// the time limit of the call.
  Future<T> exceptWhile<T>(String uid, Future<T> Function() work) async {
    final closed = _ref.read(closedToSetsProvider)..add(uid);
    _except.add(uid);
    try {
      return await work();
    } finally {
      _except.remove(uid);
      closed.remove(uid);
    }
  }

  Set<String> get _known => {
        for (final account in _ref.read(accountsDirectoryProvider).accounts)
          if (!account.isLocal) account.id,
        ..._ref.read(localStoreProvider).readStripeKeyAccounts(),
      };

  /// Asks about [all] accounts, or only the ones whose turn it is. The answered
  /// ones leave [unanswered].
  Future<void> _look(String? suspect,
      {bool all = false, Set<String>? unanswered}) async {
    for (final uid in _known) {
      if (!_ref.mounted) return;
      final now = _ref.read(clockProvider)();
      final seen = _seenAt[uid];
      if (!all &&
          uid != suspect &&
          seen != null &&
          now.difference(seen) < _restFor) {
        continue;
      }
      final standing = await _ref.read(accountStandingProvider)(uid);
      if (!_ref.mounted) return;
      switch (standing) {
        case AccountStanding.stands:
          _seenAt[uid] = now;
        case AccountStanding.signedOut:
          await signedOut(uid);
        case AccountStanding.gone:
          if (!_except.contains(uid)) await _leave(uid);
        case null:
          continue;
      }
      unanswered?.remove(uid);
    }
  }

  /// The server says that the artist signed this device out of account [uid]:
  /// its keys go first, then its set and its session end.
  Future<void> signedOut(String uid) =>
      _signingOut[uid] ??= _signOut(uid).whenComplete(() {
        // Not returned: it is this very future, which would wait for itself.
        _signingOut.remove(uid);
      });

  Future<void> _signOut(String uid) async {
    final open = _ref.read(authControllerProvider).user?.uid == uid;
    // Archiving the set needs the session, so the session has to wait for it.
    // The keys do not, and the server may refuse the archive or never answer.
    final set = _ref
        .read(liveSessionProvider.notifier)
        .accountSignedOut(uid, open: open)
        .timeout(_setPatience)
        // The tips are in the account already, and the history rebuilds the set
        // from them.
        .catchError((Object e) => debugPrint('signed out: set not saved: $e'));
    await forgetAccountBands(_ref, uid, cloudBandIds(_ref, uid),
        keeps: cloudTipLinks(_ref, uid));
    await set;
    if (!_ref.mounted) return;
    // The stage does not wait for a set that got no answer.
    _ref.read(liveSessionProvider.notifier).accountDeleted(uid);
    await _ref
        .read(stripeKeyProvider.notifier)
        .leaveAccount(uid, deleted: false);
    await _endVenueSession(uid);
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
    await _endVenueSession(uid);
    if (!_ref.mounted) return;
    await _ref.read(stripeLeftoversProvider.notifier).show();
  }

  Future<void> _endVenueSession(String uid) async {
    if (!_ref.mounted || _ref.read(venueSessionProvider)?.uid != uid) return;
    await _ref.read(venueSessionProvider.notifier).endSession();
  }
}

final deletedAccountsProvider =
    Provider<DeletedAccounts>((ref) => DeletedAccounts(ref));
