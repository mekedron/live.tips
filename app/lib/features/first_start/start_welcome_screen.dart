import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_support.dart';
import '../../core/theme.dart';
import '../../domain/device_kind.dart';
import '../../domain/pending_redirect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/sign_in_sheet.dart';
import '../onboarding/account_name_screen.dart';
import '../onboarding/onboarding_flow.dart';
import '../onboarding/profile_pick_screen.dart';
import '../stripe/stripe_clean_up_list.dart';
import '../venue/venue_intro_screen.dart';
import 'start_widgets.dart';

/// The first screen on a new device: what live.tips does, and one button.
///
/// It creates no profile. The name does that, on the next screen.
class StartWelcomeScreen extends ConsumerWidget {
  const StartWelcomeScreen({super.key});

  Future<void> _getStarted(BuildContext context, WidgetRef ref) async {
    await ref.read(deviceKindProvider.notifier).choose(DeviceKind.performer);
    if (!context.mounted) return;
    unawaited(Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => firstBandSetupScreen())));
  }

  /// The next stop is the same as after a sign-in on the web, which comes back
  /// through RedirectSignInGate: the account's profiles.
  Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final kind = ref.read(deviceKindProvider.notifier);
    final user =
        await showSignInSheet(context, origin: RedirectOrigin.onboarding);
    if (user == null) return;
    await kind.choose(DeviceKind.performer);
    if (!navigator.mounted) return;
    unawaited(navigator.push(MaterialPageRoute(
      builder: (_) => (user.displayName ?? '').trim().isEmpty
          ? const AccountNameScreen()
          : const ProfilePickScreen(),
    )));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final accounts = platformSupportsCloudAccounts &&
        ref.read(authControllerProvider.notifier).available;
    return StartPage(
      leading: false,
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 12),
          child: Center(child: LanguagePill()),
        ),
      ],
      notice: const StripeCleanUpCard(padding: EdgeInsets.only(bottom: 16)),
      logo: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 14),
        child: Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(Icons.volunteer_activism, size: 38, color: c.onAccent),
          ),
        ),
      ),
      top: [
        Text(
          'live.tips',
          textAlign: TextAlign.center,
          style: outfitStyle(34, c.text, weight: FontWeight.w800),
        ),
        StartLead(s.t('welcome.tagline'), centered: true),
        const SizedBox(height: 24),
        LtCard(
          child: Column(
            children: [
              StartRow(
                icon: Icons.qr_code_2_rounded,
                title: s.t('start.welcome.scan_title'),
                body: s.t('start.welcome.scan_body'),
              ),
              const SizedBox(height: 16),
              StartRow(
                icon: Icons.celebration_rounded,
                title: s.t('start.welcome.stage_title'),
                body: s.t('start.welcome.stage_body'),
              ),
              const SizedBox(height: 16),
              StartRow(
                icon: Icons.account_balance_rounded,
                title: s.t('start.welcome.money_title'),
                body: s.t('start.welcome.money_body'),
              ),
            ],
          ),
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('welcome.get_started'),
          icon: Icons.arrow_forward_rounded,
          onPressed: () => unawaited(_getStarted(context, ref)),
        ),
        if (accounts) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => unawaited(_signIn(context, ref)),
            icon: Icon(Icons.login_rounded, size: 20, color: c.textSecondary),
            label: Text(s.t('start.welcome.sign_in')),
          ),
          const SizedBox(height: 4),
          StartTextButton(
            label: s.t('start.welcome.venue'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const VenueIntroScreen()),
            ),
          ),
        ],
      ],
    );
  }
}
