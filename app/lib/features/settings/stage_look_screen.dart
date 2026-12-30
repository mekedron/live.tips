import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/lt_ui.dart';
import '../first_start/start_widgets.dart';
import 'stage_preview_screen.dart';
import 'stage_settings_section.dart';

void openStageLook(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const StageLookScreen()));

/// "Stage look" of the new flow: how the stage looks and sounds, and one button
/// that shows it.
class StageLookScreen extends StatelessWidget {
  const StageLookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StartPage(
      title: s.t('home.stage_look'),
      pinned: true,
      top: const [StageSettingsSection(cards: true)],
      bottom: [
        LtPrimaryButton(
          label: s.t('home.preview_stage'),
          icon: Icons.play_circle_outline_rounded,
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StagePreviewScreen())),
        ),
      ],
    );
  }
}
