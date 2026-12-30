import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase/account_service.dart';
import '../domain/device_kind.dart';
import '../domain/tip_jar.dart';
import 'auth_providers.dart';
import 'device_providers.dart';
import 'live_session_controller.dart';
import 'providers.dart';
import 'stripe_key_controller.dart';
import 'stripe_leftovers.dart';
import 'venue_providers.dart';

/// Leaves accounts that were deleted on another device, or that the artist
/// signed this device out of from there ("Revoke", "Sign out everywhere else"),
/// and removes their Stripe keys from this one. After such a sign-out the device
/// may stay when the artist has signed in here again since.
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
  final _except = <String>{};
  Future<void> _last = Future.value();

  /// The accounts this device is being signed out of right now.
  final _signingOut = <String, Future<void>>{};

  /// Those of them about which the server said it again meanwhile.
  final _saidAgain = <String>{};

  /// How long the server has to say whether the device may stay.
  static const _answerPatience = Duration(seconds: 10);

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

  /// The server says that the artist signed this device out of account [uid]. Its
  /// keys go at once. Then the device stays if the artist has signed in here since
  /// ([mayStayProvider]), and leaves the account otherwise.
  Future<void> signedOut(String uid) {
    if (_signingOut[uid] case final running?) {
      _saidAgain.add(uid);
      return running;
    }
    return _signingOut[uid] = _signOut(uid).whenComplete(() {
      // Not returned: it is this very future, which would wait for itself.
      _signingOut.remove(uid);
    });
  }

  Future<void> _signOut(String uid) async {
    // Once the keys are gone, nobody can name some of the bands any more.
    final bands = <String>{};
    final links = <String, TipJar?>{};
    do {
      _saidAgain.remove(uid);
      while (!await _settle(uid, bands, links)) {}
      // What the server said meanwhile may be about a session that came since.
    } while (_ref.mounted &&
        _saidAgain.remove(uid) &&
        _ref.read(accountSessionsProvider).isAlive(uid));
  }

  /// Decides about the session that account [uid] has here now, or about none,
  /// and touches no other one. False when the artist has signed in again
  /// meanwhile: then the new session has its turn. [bands] and [links] take what
  /// is known of the account's bands.
  Future<bool> _settle(
      String uid, Set<String> bands, Map<String, TipJar?> links) async {
    if (!_ref.mounted) return true;
    final sessions = _ref.read(accountSessionsProvider);
    // Another tab of this browser has signed in. It asks for its own session, and
    // this tab starts anew ([OtherTabsGuard]).
    if (sessions.begunElsewhere(uid)) return true;
    final venue =
        _ref.read(localStoreProvider).readDeviceKind() == DeviceKind.venue;
    final session = sessions.sessionFor(uid);
    bool same() => identical(sessions.sessionFor(uid), session);
    // On a venue's tablet the account goes in any case.
    bool replaced() =>
        !venue &&
        (sessions.begunElsewhere(uid) || sessions.isAlive(uid) && !same());

    final local = _ref.read(localStoreProvider);
    links.addAll(cloudTipLinks(_ref, uid));
    bands
      ..addAll(links.keys)
      ..addAll([?local.readActiveCloudBand(uid)])
      ..addAll(local.readStripeKeyBands(uid));
    final keysGone = await forgetAccountKeys(_ref, uid, bands, links);
    if (!_ref.mounted) return true;
    if (replaced()) return false;
    final signedIn = session != null ||
        _ref.read(authControllerProvider).user?.uid == uid;
    if (keysGone && signedIn) {
      final stays = await _ref
          .read(mayStayProvider)(uid)
          .timeout(_answerPatience, onTimeout: () => false)
          .catchError((Object _) => false);
      if (!_ref.mounted) return true;
      if (replaced()) return false;
      if (stays && same()) {
        await _stay(uid);
        return true;
      }
      // The artist has signed out here meanwhile, and that cleans up.
      if (stays && !sessions.isAlive(uid)) return true;
    }

    final open = _ref.read(authControllerProvider).user?.uid == uid;
    // Archiving the set needs the session, so the session has to wait for it.
    // The keys are gone, and the server may refuse the archive or never answer.
    await _ref
        .read(liveSessionProvider.notifier)
        .accountSignedOut(uid, open: open)
        .timeout(_setPatience)
        // The tips are in the account already, and the history rebuilds the set
        // from them.
        .catchError((Object e) => debugPrint('signed out: set not saved: $e'));
    if (!_ref.mounted) return true;
    if (replaced()) return false;
    // From here to the end of the session nothing is waited for. The stage does
    // not wait for a set that got no answer.
    _ref.read(liveSessionProvider.notifier).accountDeleted(uid);
    // The other tabs keep out of it, as with a sign-out by the artist.
    final alone = _ref.read(otherTabsProvider).startLeaving();
    try {
      if (!await _ref
          .read(stripeKeyProvider.notifier)
          .leaveSignedOut(uid, bands, links)) {
        return false;
      }
    } finally {
      (await alone)();
    }
    await _endVenueSession(uid);
    return true;
  }

  /// The server has let this device in again, and its mark is gone. So are its
  /// keys, which it tells the others. Its entry gets back what the mark kept from
  /// it: see [DeviceRegistry.register].
  Future<void> _stay(String uid) async {
    // If the artist signs this device out once more before the app has seen the
    // mark go, the watch says the same twice, and nobody hears it.
    _ref.invalidate(ownDeviceRevokedProvider);
    final sessions = _ref.read(accountSessionsProvider);
    final registry = sessions.isAlive(uid)
        ? _ref.read(accountRegistryProvider)(uid)
        : _ref.read(deviceRegistryProvider);
    if (_ref.read(accountsDirectoryProvider).activeAccountId == uid) {
      await _ref.read(appStateProvider.notifier).refreshStripe();
      if (!_ref.mounted) return;
      await _ref.read(stripeKeyProvider.notifier).publishKeys();
    } else {
      unawaited(registry.publishStripeKeys(uid, const {}));
    }
    unawaited(registry.register(uid));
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
