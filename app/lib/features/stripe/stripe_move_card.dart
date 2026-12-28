import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_move.dart';
import '../../state/venue_providers.dart';
import 'stripe_key_sheet.dart';
import 'stripe_leaving.dart';
import 'stripe_steps_screen.dart';
import 'stripe_widgets.dart';

/// Asks an artist whose key is still on the server to connect Stripe again, 1a and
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
      action: s.t('onboarding.connect.title'),
      onAction: () => openStripeSteps(context),
    );
  }
}

/// The one card about the Stripe key on Home. A disconnect that is not finished
/// comes first. A key that does not work comes before the move: until there is
/// a new one, nothing else matters.
///
/// Home asks Stripe once when it opens and once whenever the app comes back to
/// the front. The start of a band whose tips arrive without the key has its own
/// check of the key already ([StripeKeyGuard]), so Home does not ask then.
class StripeHomeCard extends ConsumerStatefulWidget {
  const StripeHomeCard({super.key});

  @override
  ConsumerState<StripeHomeCard> createState() => _StripeHomeCardState();
}

class _StripeHomeCardState extends ConsumerState<StripeHomeCard>
    with WidgetsBindingObserver {
  bool _cameBack = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed ||
        ref.read(liveSessionProvider) != null) {
      return;
    }
    setState(() => _cameBack = true);
    ref.invalidate(recentTipsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (ref.watch(venueModeActiveProvider) ||
        ref.watch(appStateProvider.select((app) => app.demo)) ||
        ref.watch(liveSessionProvider.select((live) => live != null))) {
      return const SizedBox.shrink();
    }
    final (dead, reports, artist) = ref.watch(appStateProvider.select((app) => (
          app.stripeKeyTrouble == StripeKeyTrouble.dead,
          app.stripeReports,
          app.artist,
        )));
    StripeProblem? problem;
    if (!reports || _cameBack) {
      final latest = ref.watch(recentTipsProvider);
      // Another band or another key: the old answer says nothing about it.
      if (!latest.isReloading) problem = latest.value?.problem;
    }
    final Widget card;
    if (ref.watch(appStateProvider.select((app) => app.tipLinkOff))) {
      card = const StripeDisconnectCard();
    } else if (dead) {
      card = StripeNotice(
        icon: Icons.warning_amber_rounded,
        title: s.t('stripe.card_late.title'),
        body: s.t(
            reports ? 'stripe.card_dead.body' : 'stripe.card_dead.body_missing'),
        action: s.t('onboarding.connect.title'),
        onAction: () => openNewStripeKey(context, artist),
      );
    } else if (problem == StripeProblem.noPermission && !reports) {
      card = StripeNotice(
        icon: Icons.key_rounded,
        warning: false,
        title: s.t('stripe.card_permission.title'),
        body: s.t('stripe.card_no_read.body'),
        action: s.t('onboarding.connect.title'),
        onAction: () => openNewStripeKey(context, artist),
      );
    } else if (StripeMoveCard.shows(ref)) {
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
        action: s.t('onboarding.connect.title'),
        onAction: () => openStripeSteps(context),
      );
    } else {
      return const SizedBox.shrink();
    }
    return Padding(padding: const EdgeInsets.only(top: 14), child: card);
  }
}
