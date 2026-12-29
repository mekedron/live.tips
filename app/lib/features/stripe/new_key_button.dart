import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../cards/cards_screen.dart';
import '../save/save_cards.dart';

/// "Create a new key" under Settings, Stripe, in the new flow. The way to Stripe
/// and back has a page of its own.
class NewKeyButton extends StatelessWidget {
  const NewKeyButton({super.key, this.enabled = true});

  final bool enabled;

  @override
  Widget build(BuildContext context) => SoftButton(
        label: context.s.t('start.key_step.action'),
        onPressed: enabled ? () => unawaited(openCards(context)) : null,
      );
}
