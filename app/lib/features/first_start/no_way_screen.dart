import 'package:flutter/material.dart';

import '../../core/countries.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/lt_ui.dart';
import 'practice_tip_screen.dart';
import 'start_widgets.dart';

/// Said right after the name, before the artist does anything in vain: neither
/// Stripe nor Revolut works in [country]. Pops true for "Change the country".
class NoWayScreen extends StatelessWidget {
  const NoWayScreen({super.key, required this.country});

  final String country;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StartPage(
      top: [
        const SizedBox(height: 40),
        const StartBadge(Icons.public_rounded),
        const SizedBox(height: 18),
        StartHeading(
          s.t('start.no_way.title', {
            'country': countryInSentence(country, s.locale.languageCode),
          }),
          centered: true,
        ),
        StartLead(s.t('start.no_way.body'), centered: true),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.no_way.change'),
          icon: Icons.edit_outlined,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 10),
        SeeTheStageButton(currency: currencyOfCountry(country)),
      ],
    );
  }
}

/// Opens the practice tip only to look, with nothing after it.
class SeeTheStageButton extends StatelessWidget {
  const SeeTheStageButton({super.key, required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PracticeTipScreen(currency: currency),
        )),
        icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
        label: Text(context.s.t('start.see_stage')),
      );
}
