import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../data/stripe/stripe_clean_up.dart';
import '../domain/stripe_leftovers.dart';
import 'auth_providers.dart';
import 'providers.dart';

/// What stays at Stripe after a band changed its Stripe account or was
/// deleted, until the artist has read it. It is on the device's disk, so a
/// restart does not lose it, and only the account it belongs to sees it.
class StripeLeftoversNotifier extends Notifier<List<KeptLeftovers>> {
  /// Kept already, but not to be shown yet: the clean-up still runs, or
  /// another dialog shows them.
  final _held = <String>{};

  /// Of an account that was deleted before this start of the app. Nobody can
  /// sign in to it any more, so they are shown this once.
  List<KeptLeftovers>? _lastRun;

  LocalStore get _local => ref.read(localStoreProvider);

  /// Filled by [show], which the app calls at its start and whenever another
  /// account opens.
  @override
  List<KeptLeftovers> build() => const [];

  Future<void> show() async {
    if (!ref.mounted) return;
    if (_lastRun == null) {
      final lastRun = _lastRun = [
        for (final kept in _local.readStripeLeftovers())
          if (kept.uid == null) kept,
      ];
      await _local.dropStripeLeftovers({for (final kept in lastRun) kept.id});
      if (!ref.mounted) return;
    }
    final uid = ref.read(authControllerProvider).user?.uid;
    state = [
      ..._lastRun!,
      for (final kept in _local.readStripeLeftovers())
        if (!_held.contains(kept.id) && (kept.uid == null || kept.uid == uid))
          kept,
    ];
  }

  /// The artist has closed the sheet with [seen].
  Future<void> read(Iterable<KeptLeftovers> seen) async {
    final ids = {for (final kept in seen) kept.id};
    _lastRun?.removeWhere((kept) => ids.contains(kept.id));
    _held.removeAll(ids);
    await _local.dropStripeLeftovers(ids);
    await show();
  }

  /// Keeps [kept] for a dialog that is about to show them itself. [read] or
  /// [release] follows.
  Future<void> hold(KeptLeftovers kept) async {
    _held.add(kept.id);
    await _local.keepStripeLeftovers(kept);
  }

  Future<void> release(KeptLeftovers kept) async {
    _held.remove(kept.id);
    await show();
  }

  /// Right after the bands of [cleanUps] are deleted: until [cleanUp] knows
  /// better, everything stays. [accountDeleted] when their account is gone too.
  Future<void> expect(List<StripeCleanUp> cleanUps,
      {bool accountDeleted = false}) async {
    final uid = ref.read(authControllerProvider).user?.uid;
    if (accountDeleted && uid != null) {
      await _local.disownStripeLeftovers(uid);
    }
    for (final cleanUp in cleanUps) {
      if (cleanUp.all.isEmpty) continue;
      await hold(KeptLeftovers(cleanUp.id, cleanUp.all,
          uid: accountDeleted ? null : uid));
    }
  }

  /// Runs [cleanUps] after [expect] and shows what really stays.
  Future<void> cleanUp(List<StripeCleanUp> cleanUps) async {
    for (final cleanUp in cleanUps) {
      final left = await cleanUp.runAfterwards();
      final kept = _local
          .readStripeLeftovers()
          .where((kept) => kept.id == cleanUp.id)
          .firstOrNull;
      if (kept != null) {
        left.isEmpty
            ? await _local.dropStripeLeftovers({kept.id})
            : await _local.keepStripeLeftovers(
                KeptLeftovers(kept.id, left, uid: kept.uid));
      }
      _held.remove(cleanUp.id);
    }
    await show();
  }
}

final stripeLeftoversProvider =
    NotifierProvider<StripeLeftoversNotifier, List<KeptLeftovers>>(
        StripeLeftoversNotifier.new);
