import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/stripe/stripe_connector.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_move.dart';
import '../../state/venue_providers.dart';
import 'stripe_steps_screen.dart';
import 'stripe_widgets.dart';

/// Asks an artist who has not moved to create a new key. Empty for a band that
/// has moved.
class StripeMoveCard extends ConsumerWidget {
  const StripeMoveCard({super.key});

  static bool shows(WidgetRef ref) =>
      ref.watch(appStateProvider.select((app) => app.stripeUnmoved));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!shows(ref)) return const SizedBox.shrink();
    final s = context.s;
    final ends = ref.watch(stripeMoveEndsProvider);
    return StripeNotice(
      icon: Icons.warning_amber_rounded,
      title: s.t('stripe.card_late.title'),
      // A build that does not know the last day names none.
      body: ends == null || !stripeMoveOver(ends)
          ? s.t('stripe.sheet.nowhere')
          : s.t('stripe.card_late.body', {
              // On one line: the parts of a date mean nothing apart.
              'date': DateFormat.yMMMMd(s.locale.languageCode)
                  .format(ends)
                  .replaceAll(' ', '\u00A0'),
            }),
      action: s.t('stripe.card.button'),
      onAction: () => openStripeSteps(context, move: true),
    );
  }
}

/// The one card about the Stripe key on Home.
class StripeHomeCard extends ConsumerWidget {
  const StripeHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    if (ref.watch(venueModeActiveProvider) ||
        ref.watch(appStateProvider.select((app) => app.demo)) ||
        ref.watch(liveSessionProvider.select((live) => live != null))) {
      return const SizedBox.shrink();
    }
    final Widget card;
    if (StripeMoveCard.shows(ref)) {
      card = const StripeMoveCard();
    } else if (ref.watch(stripeKeyProvider) ==
            StripeCheckVerdict.needsPermission &&
        ref.watch(appStateProvider.select((app) =>
            app.artist == ArtistKind.signedIn &&
            app.canChangeStripe &&
            app.stripeConnection == null))) {
      card = StripeNotice(
        icon: Icons.key_rounded,
        warning: false,
        title: s.t('stripe.card_permission.title'),
        body: s.t('stripe.card_permission.body'),
        action: s.t('stripe.card.button'),
        onAction: () => openStripeSteps(context),
      );
    } else {
      return const SizedBox.shrink();
    }
    return Padding(padding: const EdgeInsets.only(top: 14), child: card);
  }
}
