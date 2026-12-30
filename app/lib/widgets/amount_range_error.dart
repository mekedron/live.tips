import 'package:flutter/material.dart';

import '../core/money.dart';
import '../domain/suggested_amounts.dart';
import '../l10n/app_localizations.dart';

/// The smallest and the largest amount in [currency], as the texts name them.
/// [most] replaces the largest one.
Map<String, String> amountLimits(String currency, {int? most}) {
  final (:min, :max) = SuggestedAmounts.limits(currency);
  return {
    'min': formatAmount(min, currency),
    'max': formatAmount(most ?? max, currency),
  };
}

/// An amount that is usual in [currency]: 2.50 euro, 1000 forint.
String _example(AppLocalizations s, String currency) {
  final half = formatMajorPlain(smallTip(currency) ~/ 2, currency);
  return s.locale.languageCode == 'en' ? half : half.replaceAll('.', ',');
}

/// What an artist reads who typed an amount that [SuggestedAmounts.parse]
/// refuses, with the same [most].
String amountRangeError(BuildContext context, String currency, {int? most}) =>
    context.s.t(
      minorUnitsPerMajor(currency) == 1
          ? 'settings.amounts.error_whole'
          : 'settings.amounts.error_range',
      {
        ...amountLimits(currency, most: most),
        'example': _example(context.s, currency),
      },
    );
