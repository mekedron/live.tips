import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../state/profile_save.dart';
import '../first_start/start_widgets.dart';

void openHomeScreenStep(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(
          fullscreenDialog: true, builder: (_) => const HomeScreenStep()),
    );

/// How to put live.tips on the Home Screen, for a profile that is saved: the
/// version there may start empty, and the sign-in brings the profile.
List<String> homeScreenSteps(BuildContext context, {required bool apple}) {
  final s = context.s;
  return [
    s.t(apple ? 'start.screen.apple_1' : 'start.screen.android_1'),
    s.t(apple ? 'start.screen.apple_2' : 'start.screen.android_2'),
    s.t('start.screen.step_3'),
  ];
}

class HomeScreenStep extends ConsumerWidget {
  const HomeScreenStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    void close() => Navigator.of(context).pop();
    final steps = StartSteps(homeScreenSteps(context,
        apple: ref.watch(homeScreenIsAppleProvider)));
    final later = StartTextButton(label: s.t('start.not_now'), onPressed: close);
    return StartPage(
      leading: false,
      actions: [
        IconButton(
          onPressed: close,
          icon: const Icon(Icons.close_rounded),
          tooltip: s.t('start.saving.close'),
        ),
        const SizedBox(width: 8),
      ],
      top: [
        const StartBadge(Icons.fullscreen_rounded),
        const SizedBox(height: 16),
        StartHeading(s.t('start.screen.title'), centered: true),
        StartLead(s.t('start.screen.body'), centered: true),
        const SizedBox(height: 20),
        steps,
      ],
      bottom: [later],
      sideways: (
        left: [
          StartHeading(s.t('start.screen.title')),
          StartLead(s.t('start.screen.body')),
        ],
        right: [steps, const SizedBox(height: 8), later],
      ),
    );
  }
}
