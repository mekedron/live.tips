import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../l10n/app_localizations.dart';
import '../first_start/start_widgets.dart';
import '../stripe/stripe_widgets.dart';

enum NoKeyChoice { noAccount, later }

/// "No key? No problem": what an artist can do who came back from Stripe
/// without one. [onOpenStripe] runs in the tap.
Future<NoKeyChoice?> showNoKeySheet(
  BuildContext context, {
  required bool hasWay,
  required VoidCallback onOpenStripe,
}) =>
    showModalBottomSheet<NoKeyChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) {
        final s = context.s;
        void close([NoKeyChoice? choice]) => Navigator.of(context).pop(choice);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    s.t('start.cards.sheet_title'),
                    style: outfitStyle(20, context.lt.text,
                        weight: FontWeight.w800),
                  ),
                ),
                _Choice(
                  icon: Icons.open_in_new_rounded,
                  title: s.t('start.cards.again'),
                  body: s.t('start.cards.sheet_again'),
                  onTap: () {
                    onOpenStripe();
                    close();
                  },
                ),
                _Choice(
                  icon: Icons.person_rounded,
                  title: s.t('start.cards.no_account'),
                  body: s.t('start.cards.sheet_account'),
                  onTap: () => close(NoKeyChoice.noAccount),
                ),
                _Choice(
                  icon: Icons.schedule_rounded,
                  title: s.t('start.cards.later'),
                  body: s.t(hasWay
                      ? 'start.cards.sheet_later_settings'
                      : 'start.cards.sheet_later'),
                  onTap: () => close(NoKeyChoice.later),
                ),
              ],
            ),
          ),
        );
      },
    );

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: StartRow(
            icon: icon,
            title: title,
            body: body,
            trailing:
                Icon(Icons.chevron_right_rounded, color: context.lt.textMuted),
          ),
        ),
      );
}

/// "What is missing?": the rows on Stripe's page that were changed.
void showMissingRights(BuildContext context, KeyCheckResult checks) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: StripeCheckList(checks),
        ),
      ),
    );
