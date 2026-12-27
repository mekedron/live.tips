import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';

/// What to say about a list of card tips that Stripe was asked for in vain, or
/// null. The stored tips of a band whose tips arrive without the key are
/// complete, so only a lost connection matters there.
StripeProblem? stripeListProblem(AppState app, StripeProblem? problem) =>
    app.stripeReports && problem != StripeProblem.offline ? null : problem;

/// The line above the stored card tips, or in place of them when there are
/// none.
class StripeTipsLine extends StatelessWidget {
  const StripeTipsLine({
    super.key,
    required this.problem,
    required this.empty,
    this.onRetry,
    this.onNewKey,
  });

  final StripeProblem problem;

  /// There are no tips below the line.
  final bool empty;
  final VoidCallback? onRetry;

  /// Offered when only a new key helps.
  final VoidCallback? onNewKey;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final (icon, text) = switch (problem) {
      StripeProblem.dead || StripeProblem.noPermission => (
          Icons.key_off_rounded,
          s.t('home.tips.after_connect'),
        ),
      StripeProblem.offline => (
          Icons.wifi_off_rounded,
          s.t(empty ? 'home.tips.offline_empty' : 'home.tips.offline'),
        ),
      StripeProblem.busy => (
          Icons.cloud_off_rounded,
          s.t(empty ? 'home.tips.busy_empty' : 'home.tips.busy'),
        ),
    };
    final action = problem.needsNewKey ? onNewKey : onRetry;
    final line = Row(
      children: [
        Icon(icon, size: 18, color: c.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13,
              height: 1.4,
              color: c.textSecondary,
            ),
          ),
        ),
      ],
    );
    final button = action == null
        ? null
        : TextButton(
            onPressed: action,
            child: Text(s.t(problem.needsNewKey
                ? 'onboarding.connect.title'
                : 'stripe.late.retry')),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: button == null
          ? line
          : LayoutBuilder(
              builder: (context, box) => box.maxWidth < 400
                  // Beside a long button a phone has no room for the text.
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line,
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: button,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: line),
                        const SizedBox(width: 4),
                        button,
                      ],
                    ),
            ),
    );
  }
}
