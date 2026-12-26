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

/// Asks an artist whose key is still on the server to create a new one, 1a and
/// after the end date 1b. Empty while the switch for the move is off, and for
/// a band that has moved.
class StripeMoveCard extends ConsumerWidget {
  const StripeMoveCard({super.key});

  static bool shows(WidgetRef ref) =>
      ref.watch(stripeMoveEndsProvider) != null &&
      ref.watch(appStateProvider.select((app) => app.stripeOnServer));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ends = ref.watch(stripeMoveEndsProvider);
    if (ends == null || !shows(ref)) return const SizedBox.shrink();
    final s = context.s;
    final card = stripeMoveOver(ends) ? 'card_late' : 'card';
    return StripeNotice(
      icon: card == 'card' ? Icons.key_rounded : Icons.warning_amber_rounded,
      warning: card != 'card',
      title: s.t('stripe.$card.title'),
      body: s.t('stripe.$card.body',
          {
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
