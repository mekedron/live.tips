import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/lt_ui.dart';
import '../first_start/start_widgets.dart';

/// The two ways to the key from Stripe, side by side. The app cannot tell which
/// one fits: only the artist knows whether the other phone is at hand.
class StripeTwoWays extends StatelessWidget {
  const StripeTwoWays({super.key, required this.onGet, required this.onCreate});

  /// Null where no other phone can have the key.
  final VoidCallback? onGet;

  /// Null while the page is busy.
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget way(IconData icon, String text, VoidCallback onTap) => LtCard(
          onTap: onTap,
          child: StartRow(
            icon: icon,
            title: s.t(text),
            body: s.t('${text}_body'),
            trailing: Icon(Icons.chevron_right_rounded,
                color: context.lt.textMuted),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onGet case final onGet?) ...[
          way(Icons.smartphone_rounded, 'start.key.get', onGet),
          const SizedBox(height: 12),
        ],
        way(Icons.open_in_new_rounded, 'start.key.create', onCreate ?? () {}),
      ],
    );
  }
}
