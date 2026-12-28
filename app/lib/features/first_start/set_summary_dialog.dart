import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../domain/live_session.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../widgets/lt_ui.dart';
import 'start_widgets.dart';

/// What the fans say they paid by a way whose money live.tips cannot see, one
/// entry for each way and currency.
List<({TipMethod way, int amountMinor, String currency})> moneyToCheck(
    LiveSession session) {
  final sums = <(TipMethod, String), int>{};
  for (final tip in session.tips) {
    if (tip.method == TipMethod.stripe) continue;
    final key = (tip.method, tip.currency);
    sums[key] = (sums[key] ?? 0) + tip.amountMinor;
  }
  return [
    for (final way in TipMethod.relayMethods)
      for (final MapEntry(key: (method, currency), value: sum) in sums.entries)
        if (method == way) (way: way, amountMinor: sum, currency: currency),
  ];
}

/// After the set: how much, how many, and what the artist has to check. The
/// stage is behind it, so this is the first moment without the fans looking.
class SetSummaryDialog extends StatelessWidget {
  const SetSummaryDialog({super.key, required this.session, this.rows});

  final LiveSession session;

  /// The numbers under the total: goal, average, biggest tip.
  final Widget? rows;

  String _time(BuildContext context) {
    final time = session.elapsed();
    final minutes = time.inMinutes.remainder(60);
    return time.inHours > 0
        ? context.s.t('start.set.hours', {'h': time.inHours, 'n': minutes})
        : context.s.t('start.set.minutes', {'n': minutes < 1 ? 1 : minutes});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    // A phone held sideways: the rest scrolls under "Done".
    final low = MediaQuery.sizeOf(context).height < 480;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.t('start.set.title'),
                      textAlign: TextAlign.center,
                      style: outfitStyle(20, c.text, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatAmount(session.totalMinor, session.currency,
                            approximate: session.isMixedCurrency),
                        style: moneyStyle(42, c.accent),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t(
                        switch (session.count) {
                          0 => 'start.set.no_tips',
                          1 => 'start.set.tips_one',
                          _ => 'start.set.tips',
                        },
                        {'count': session.count, 'time': _time(context)},
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 14.5,
                        color: c.textSecondary,
                      ),
                    ),
                    for (final money in moneyToCheck(session)) ...[
                      const SizedBox(height: 12),
                      StartNote(
                        icon: money.way.icon,
                        attention: true,
                        text: s.t('start.set.check', {
                          'amount': formatAmount(money.amountMinor, money.currency),
                          'app': money.way.l10nLabel(context),
                        }),
                      ),
                    ],
                    if (rows != null) ...[const SizedBox(height: 14), rows!],
                  ],
                ),
              ),
            ),
            if (low) Divider(height: 1, thickness: 1, color: c.border),
            // Stays in sight on a phone held sideways.
            Padding(
              padding: EdgeInsets.fromLTRB(22, low ? 12 : 0, 22, 22),
              child: LtPrimaryButton(
                label: s.t('live.done'),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
