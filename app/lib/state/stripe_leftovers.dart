import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stripe/stripe_clean_up.dart';

/// What stays at Stripe after a profile or the account was deleted, until the
/// artist has read it. Kept outside the screens: the deletion closes every one
/// of them.
class StripeLeftoversNotifier extends Notifier<List<StripeLeftovers>> {
  @override
  List<StripeLeftovers> build() => const [];

  /// Runs [cleanUps] after their bands are gone and keeps what stays.
  Future<void> cleanUp(List<StripeCleanUp> cleanUps) async {
    final left = [
      for (final cleanUp in cleanUps)
        if (await cleanUp.runAfterwards() case final left when !left.isEmpty)
          left,
    ];
    if (left.isNotEmpty) state = [...state, ...left];
  }

  void read() => state = const [];
}

final stripeLeftoversProvider =
    NotifierProvider<StripeLeftoversNotifier, List<StripeLeftovers>>(
        StripeLeftoversNotifier.new);
