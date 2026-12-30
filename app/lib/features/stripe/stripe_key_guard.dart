import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/firestore_repository.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../state/device_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/terms_notice.dart';

/// Invisible: has the open band's Stripe key looked after when the app starts,
/// when another band opens, when a set starts, when the terms it waited for are
/// accepted and when another device changed the connection. What could not be
/// checked is checked again when the app comes back to the front. The keys of
/// bands that were deleted on another device go.
class StripeKeyGuard extends ConsumerStatefulWidget {
  const StripeKeyGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StripeKeyGuard> createState() => _StripeKeyGuardState();
}

class _StripeKeyGuardState extends ConsumerState<StripeKeyGuard>
    with WidgetsBindingObserver {
  /// The band that still has to be checked.
  bool _due = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_due) unawaited(_check());
    _forgetDeletedBands();
  }

  void _forgetDeletedBands() =>
      unawaited(ref.read(stripeKeyProvider.notifier).forgetDeletedBands());

  Future<void> _check() async {
    if (!mounted) return;
    _due = true;
    final band = ref.read(appStateProvider).accountId;
    final settled = await ref.read(stripeKeyProvider.notifier).check();
    if (mounted && ref.read(appStateProvider).accountId == band) {
      _due = !settled;
    }
  }

  @override
  Widget build(BuildContext context) {
    // The band, who it belongs to, and whether the account has loaded.
    ref.listen(
      appStateProvider
          .select((app) => (app.accountId, app.artist, app.demo, app.switching)),
      (previous, next) => unawaited(_check()),
    );
    ref.listen(repoRevisionProvider, (previous, next) {
      final repo = ref.read(accountDataRepositoryProvider);
      if (_due && repo is FirestoreRepository && repo.isWarm) {
        _due = false;
        unawaited(_check());
      }
      _forgetDeletedBands();
    });
    ref.listen(liveSessionProvider.select((live) => live != null),
        (previous, live) {
      if (live) {
        unawaited(_check());
      } else {
        ref.read(stripeKeyProvider.notifier).setEnded();
        _forgetDeletedBands();
      }
    });
    // Also one on another device.
    ref.listen(liveBandIdProvider, (previous, band) {
      if (previous == null || band != null) return;
      ref.read(stripeKeyProvider.notifier).setEnded();
      if (_due) unawaited(_check());
    });
    // What waited for the terms goes on once they are accepted.
    ref.listen(termsAcceptedProvider.select((accepted) => accepted.value),
        (previous, accepted) {
      if (accepted == true &&
          ref.read(stripeKeyProvider) == StripeCheckVerdict.needsTerms) {
        unawaited(_check());
      }
    });
    // They can also be accepted while a check is under way that has already
    // asked the server. Only the change counts: a second check with the same
    // answer does not start a third.
    ref.listen(stripeKeyProvider, (previous, verdict) {
      if (verdict == StripeCheckVerdict.needsTerms &&
          ref.read(termsAcceptedProvider).value == true) {
        unawaited(_check());
      }
    });
    // Another device connected the band, or gave it or a song another link.
    ref.listen(
        appStateProvider.select((app) => (
              app.accountId,
              app.stripeConnection?.connectionId,
              app.tipJar?.paymentLinkId,
              app.band.songRequests.stripeLinkTargets.keys.join(' '),
            )),
        (previous, next) {
      if (previous?.$1 != next.$1) return;
      ref.read(stripeKeyProvider.notifier).connectionSeen(next.$2, next.$3,
          next.$4.split(' ').where((link) => link.isNotEmpty));
    });
    // The device entry was created or its handle changed: say again what this
    // device holds.
    ref.listen(devicesProvider.select((list) => list.value?.isNotEmpty ?? false),
        (previous, registered) {
      if (registered) {
        unawaited(ref.read(stripeKeyProvider.notifier).publishKeys());
      }
    });
    return widget.child;
  }
}
