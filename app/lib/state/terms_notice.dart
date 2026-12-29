import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/legal.dart';
import '../data/firebase/transact.dart';
import '../data/repository/firestore_repository.dart';
import '../domain/app_account.dart';
import '../domain/device_kind.dart';
import 'auth_providers.dart';
import 'providers.dart';
import 'venue_providers.dart';

/// Somebody who used live.tips under earlier terms and has not accepted
/// [kTermsVersion].
@immutable
class TermsNoticeTarget {
  const TermsNoticeTarget({required this.accountId, this.db});

  /// The signed-in uid, or [kLocalAccountId] for the no-account mode.
  final String accountId;

  /// The account's own Firestore. Null in the no-account mode.
  final FirebaseFirestore? db;

  bool get hasAccount => accountId != kLocalAccountId;
}

/// Who the "terms changed" notice is owed to right now, or null for nobody.
///
/// It decides WHO; the shell's TermsNoticeGate decides WHEN. Every doubt
/// resolves to null: a notice somebody does not get today comes at the next
/// start, while one shown to a person who accepted is simply wrong.
///
/// A shared device never asks: whoever holds the tablet is not the account's
/// owner on their own screen, and must not start or accept anything for them.
final termsNoticeProvider = FutureProvider<TermsNoticeTarget?>((ref) async {
  final kind = ref.watch(deviceKindProvider);
  if (kind == DeviceKind.venue || kind == DeviceKind.demo) return null;
  // Mid-switch, before a cold cloud mirror has named the band, and in demo,
  // the screen is not about a resolved account.
  final resolved = ref.watch(appStateProvider
      .select((s) => !s.demo && !s.switching && s.accountId.isNotEmpty));
  if (!resolved) return null;

  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (ref.watch(termsSettledProvider.select((s) => s.contains(active)))) {
    return null;
  }

  if (active == kLocalAccountId) {
    // Without an account the terms are accepted by creating a tip page on the
    // relay. A profile that only holds its own Stripe key never agreed to
    // anything here and has nothing to be told.
    if (!ref.watch(appStateProvider.select((s) => s.hasRelay))) return null;
    final accepted = ref.watch(localStoreProvider).readTermsAcceptance();
    return isCurrentTermsVersion(accepted?['version'])
        ? null
        : const TermsNoticeTarget(accountId: kLocalAccountId);
  }

  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final db = ref.watch(firestoreProvider);
  if (uid != active || db == null) return null;
  final local = ref.watch(localStoreProvider);
  try {
    // The server or nothing: a cached doc that lacks the acceptance only says
    // that this device has not heard of one.
    final snap = await db
        .doc('users/$active')
        .get(const GetOptions(source: Source.server));
    if (!ref.mounted || snap.metadata.isFromCache) return null;
    final accepted = snap.data()?['termsAcceptance'];
    if (accepted is Map && isCurrentTermsVersion(accepted['version'])) {
      await local.clearPendingTermsAcceptance(active);
      if (ref.mounted) ref.read(termsSettledProvider.notifier).add(active);
      return null;
    }
    final pending = local.readPendingTermsAcceptance(active);
    if (pending != null && pending['version'] == kTermsVersion) {
      // They did accept; only the write was lost. Repeat it, do not ask.
      unawaited(
          ref.read(authControllerProvider.notifier).recordTermsAcceptance(
                active,
                pending['language'] as String,
                acceptedAtMs: pending['acceptedAtMs'] as int,
              ));
      return null;
    }
    // Right after a sign-in the answer above can be missing the acceptance: the
    // app has just written the account's name, and until the server's copy is
    // here the doc holds that alone. A transaction reads the server's copy.
    final doc = db.doc('users/$active');
    final proven = await transact<bool>(
        db,
        [doc],
        (_, docs) => switch (docs.single.data()?['termsAcceptance']) {
              final Map<Object?, Object?> accepted =>
                isCurrentTermsVersion(accepted['version']),
              _ => false,
            },
        // As long as the call that records an acceptance: both can come together.
        patience: const Duration(seconds: 30),
        attempts: 5);
    return proven ? null : TermsNoticeTarget(accountId: active, db: db);
  } catch (e) {
    debugPrint('terms acceptance read failed: $e');
    return null;
  }
});

/// Whether the active account has accepted [kTermsVersion], or null while that
/// is not known. Unlike [termsNoticeProvider] this is also false after the
/// notice was closed: closing accepts nothing. True without an account, where
/// nothing depends on it.
final termsAcceptedProvider = StreamProvider<bool?>((ref) async* {
  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (active == kLocalAccountId) {
    yield true;
    return;
  }
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  final db = ref.watch(firestoreProvider);
  yield null;
  if (uid != active || db == null) return;
  try {
    await for (final snap in db
        .doc('users/$active')
        .snapshots(includeMetadataChanges: true)) {
      if (provesTermsAccepted(snap)) {
        yield true;
      } else if (!snap.metadata.isFromCache) {
        // A cached doc without the acceptance only says that this device has
        // not heard of one.
        yield false;
      }
    }
  } catch (e) {
    debugPrint('terms acceptance watch failed: $e');
  }
});

/// Notes when the notice for [kTermsVersion] was first shown to [target]. The
/// month after which the terms apply runs from that moment, so a later showing
/// (another start, another device) must never move it. Best effort: a failure
/// is logged, and the next showing records itself.
final recordTermsNoticeShownProvider =
    Provider<Future<void> Function(TermsNoticeTarget target, String language)>(
        (ref) => (target, language) async {
              try {
                final db = target.db;
                if (db == null) {
                  final local = ref.read(localStoreProvider);
                  if (isCurrentTermsVersion(
                      local.readTermsNotice()?['version'])) {
                    return;
                  }
                  await local.saveTermsNotice(
                    version: kTermsVersion,
                    language: language,
                    firstShownAtMs: DateTime.now().millisecondsSinceEpoch,
                  );
                  return;
                }
                // A transaction, because two devices can show it at once and
                // a plain write queued offline would land over the other's.
                final doc = db.doc('users/${target.accountId}');
                await transact<void>(db, [doc], (tx, docs) {
                  final snap = docs.single;
                  final shown = snap.data()?['termsNotice'];
                  if (shown is Map && isCurrentTermsVersion(shown['version'])) {
                    return;
                  }
                  final record = {
                    'termsNotice': {
                      'version': kTermsVersion,
                      'language': language,
                      'firstShownAt': FieldValue.serverTimestamp(),
                    },
                  };
                  // The doc holds the account's name and acceptance too: only
                  // this one field may change.
                  if (snap.exists) {
                    tx.update(doc, record);
                  } else {
                    tx.set(doc, record);
                  }
                }, patience: const Duration(seconds: 30), attempts: 5);
              } catch (e) {
                debugPrint('terms notice record failed: $e');
              }
            });
