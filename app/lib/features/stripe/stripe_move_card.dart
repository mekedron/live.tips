import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_move.dart';
import '../../state/venue_providers.dart';
import '../save/save_cards.dart';
import 'stripe_get_key_screen.dart';
import 'stripe_key_sheet.dart';
import 'stripe_leaving.dart';
import 'stripe_steps_screen.dart';
import 'stripe_widgets.dart';

/// Asks an artist who has not moved to connect Stripe again. Empty for a band
/// that has moved.
class StripeMoveCard extends ConsumerWidget {
  const StripeMoveCard({super.key});

  static bool shows(WidgetRef ref) =>
      ref.watch(appStateProvider.select((app) => app.stripeUnmoved));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!shows(ref)) return const SizedBox.shrink();
    if (ref.watch(newFlowProvider)) return const StripeTroubleCard();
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
      action: s.t('onboarding.connect.title'),
      onAction: () => openStripeSteps(context),
    );
  }
}

/// Card tips are missing here, whatever the reason. The one card of the new flow
/// for it.
class StripeTroubleCard extends StatelessWidget {
  const StripeTroubleCard({super.key, this.maybe = false});

  /// Stripe refuses the key, but it told live.tips about tips before. Whether it
  /// still does, nobody knows until the next one.
  final bool maybe;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StepCard(
      icon: Icons.credit_card_off_rounded,
      title: s.t(maybe ? 'start.trouble.maybe_title' : 'start.trouble.title'),
      body: s.t(maybe ? 'start.trouble.maybe_body' : 'start.trouble.body'),
      action: s.t('start.trouble.action'),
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
  const StripeHomeCard({super.key, this.otherwise});

  /// What stands here when there is nothing to say about Stripe.
  final Widget? otherwise;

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

  String get _keyStepCard =>
      'key_step.${ref.read(appStateProvider).accountId}';

  bool _keyStepNow() {
    ref.watch(laterCardsProvider);
    return ref.read(laterCardsProvider.notifier).shows(_keyStepCard);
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
    final newFlow = ref.watch(newFlowProvider);
    StripeProblem? problem;
    // On a small phone the list of tips is out of sight and does not ask.
    if (newFlow || !reports || _cameBack) {
      final latest = ref.watch(recentTipsProvider);
      // Another band or another key: the old answer says nothing about it.
      if (!latest.isReloading) problem = latest.value?.problem;
    }
    final Widget card;
    if (ref.watch(appStateProvider.select((app) => app.tipLinkOff))) {
      card = const StripeDisconnectCard();
    } else if (newFlow && (dead || (problem?.needsNewKey ?? false))) {
      card = StripeTroubleCard(maybe: reports);
    } else if (dead && !newFlow) {
      // Another phone may still have a key that works.
      final others = devicesToAskForKey(
          ref.watch(devicesProvider), ref.watch(appStateProvider));
      final get = others?.isNotEmpty ?? false;
      card = StripeNotice(
        icon: Icons.warning_amber_rounded,
        title: s.t('stripe.card_late.title'),
        body: s.t(
            reports ? 'stripe.card_dead.body' : 'stripe.card_dead.body_missing'),
        action: s.t(get ? 'stripe.sheet.get' : 'onboarding.connect.title'),
        onAction: () => get
            ? openGetStripeKey(context, ref)
            : openNewStripeKey(context, artist),
        link: get ? s.t('stripe.paste.create') : null,
        onLink: () => openNewStripeKey(context, artist),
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
            app.stripeConnection == null)) &&
        (!newFlow || _keyStepNow())) {
      card = newFlow
          ? StepCard(
              icon: Icons.credit_card_rounded,
              title: s.t('start.key_step.title'),
              body: s.t('start.key_step.body'),
              action: s.t('start.key_step.action'),
              onAction: () => openStripeSteps(context),
              onLater: () => unawaited(ref
                  .read(laterCardsProvider.notifier)
                  .later(_keyStepCard)),
            )
          : StripeNotice(
              icon: Icons.key_rounded,
              warning: false,
              title: s.t('stripe.card_permission.title'),
              body: s.t('stripe.card_permission.body'),
              action: s.t('onboarding.connect.title'),
              onAction: () => openStripeSteps(context),
            );
    } else if (widget.otherwise case final otherwise?) {
      card = otherwise;
    } else {
      return const SizedBox.shrink();
    }
    return Padding(padding: const EdgeInsets.only(top: 14), child: card);
  }
}
