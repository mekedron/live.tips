import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../domain/tip_method.dart';
import '../l10n/app_localizations.dart';

/// What the provider's own terms say about performing for income, shown where
/// the artist enters the handle. MobilePay Box has no business variant, so its
/// text points to Stripe; Revolut and Monzo share the personal-account one.
class ProviderTermsWarning extends StatelessWidget {
  const ProviderTermsWarning({super.key, required this.method});

  final TipMethod method;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kGold.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 18, color: c.text),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.s.t(method == TipMethod.mobilepay
                  ? 'provider_terms.mobilepay'
                  : 'provider_terms.personal_account'),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12.5,
                height: 1.45,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
