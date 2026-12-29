import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/auth_service.dart';
import '../../domain/device_kind.dart';
import '../../domain/pending_redirect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/sign_in_sheet.dart';
import '../onboarding/profile_pick_screen.dart';
import 'start_widgets.dart';

/// "I already use live.tips": the profile of the first phone, on this one.
class OpenProfileScreen extends ConsumerStatefulWidget {
  const OpenProfileScreen({super.key, this.failed = false});

  /// Back from Apple or Google in a browser, and the sign-in did not work. The
  /// page says why.
  final bool failed;

  @override
  ConsumerState<OpenProfileScreen> createState() => _OpenProfileScreenState();
}

class _OpenProfileScreenState extends ConsumerState<OpenProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.failed) return;
    // One from an earlier try says nothing about this one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(authControllerProvider.notifier).forgetError();
    });
  }

  /// The next stop is the same as after a sign-in on the web, which comes back
  /// through RedirectSignInGate: the account's profiles.
  Future<void> _signedIn(AuthUser user) async {
    final navigator = Navigator.of(context);
    await ref.read(deviceKindProvider.notifier).choose(DeviceKind.performer);
    if (!navigator.mounted) return;
    unawaited(navigator.push(MaterialPageRoute(
      builder: (_) => const ProfilePickScreen(),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StartPage(
      top: [
        StartHeading(s.t('start.phone.title')),
        StartLead(s.t('start.phone.body')),
        const SizedBox(height: 18),
        SignInHere(
          origin: RedirectOrigin.onboarding,
          link: false,
          onSignedIn: (user) => unawaited(_signedIn(user)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            s.t('start.phone.or'),
            textAlign: TextAlign.center,
            style: outfitStyle(13, context.lt.textMuted),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const UseCodeScreen()),
          ),
          icon: Icon(Icons.qr_code_rounded,
              size: 20, color: context.lt.textSecondary),
          label: Text(s.t('start.phone.use_code'), textAlign: TextAlign.center),
        ),
      ],
      bottom: [
        StartNote(
          icon: Icons.help_outline_rounded,
          text: s.t('start.phone.never'),
        ),
        const SizedBox(height: 14),
        const LegalNotice(),
      ],
    );
  }
}

/// What to do with both phones. The camera of the phone reads the code, not
/// live.tips.
class UseCodeScreen extends StatelessWidget {
  const UseCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StartPage(
      title: s.t('start.code.title'),
      top: [
        StartHeading(s.t('start.code.heading')),
        const SizedBox(height: 16),
        StartSteps([for (var n = 1; n <= 4; n++) s.t('start.code.step_$n')]),
      ],
      bottom: [
        StartNote(
          icon: Icons.help_outline_rounded,
          text: s.t('start.code.home_screen'),
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.t('start.code.back')),
        ),
      ],
    );
  }
}

/// Apple and Google on a page of their own, with what went wrong.
class SignInHere extends ConsumerWidget {
  const SignInHere({
    super.key,
    required this.origin,
    required this.link,
    required this.onSignedIn,
  });

  final RedirectOrigin origin;
  final bool link;
  final ValueChanged<AuthUser> onSignedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (signInErrorText(context, auth) case final error?) ...[
          StartNote(
            icon: Icons.warning_amber_rounded,
            text: error,
            attention: true,
          ),
          const SizedBox(height: 12),
        ],
        LtCard(
          padding: const EdgeInsets.all(6),
          child:
              SignInRows(origin: origin, link: link, onSignedIn: onSignedIn),
        ),
        if (auth.busy)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          ),
      ],
    );
  }
}
