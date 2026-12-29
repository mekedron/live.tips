import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/firebase/auth_service.dart';
import '../domain/pending_redirect.dart';
import '../features/first_start/start_widgets.dart';
import '../l10n/app_localizations.dart';
import '../state/auth_providers.dart';
import '../state/new_flow.dart';
import 'legal_notice.dart';

/// The shared sign-in entry point: the account switcher's "Sign in to another
/// account" row and the Settings sign-in row. It offers the same three doors
/// as the first-run account step — Apple, Google, and a guest account. The
/// guest one belongs here too: a local-profile artist who skipped the account
/// question at first run had no way to answer it later, and "the cloud, but
/// without an identity" was reachable exactly once in the app's life.
///
/// Resolves to the signed-in user, or null when dismissed; a failed attempt
/// keeps the sheet up with the error inline. Callers gate on
/// [platformSupportsCloudAccounts] and the controller's `available`.
///
/// On the web an Apple/Google choice never resolves to a user here: the page
/// leaves for the provider and the sheet dies with it. The sign-in completes on
/// the way back (RedirectSignInGate), which lands the user on [origin].
Future<AuthUser?> showSignInSheet(
  BuildContext context, {
  RedirectOrigin origin = RedirectOrigin.settings,
}) {
  return showModalBottomSheet<AuthUser?>(
    context: context,
    // The default sheet stops at 9/16 of the screen, which would cut the
    // acceptance line off a small phone.
    isScrollControlled: true,
    builder: (_) => _SignInSheet(origin: origin),
  );
}

/// The same sheet for "Save your profile", where the artist signs in to keep the
/// profile on this phone. A guest of today ([link]) gets the sign-in added to
/// the account that is open.
Future<AuthUser?> showSaveSheet(BuildContext context, {required bool link}) =>
    showModalBottomSheet<AuthUser?>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _SignInSheet(origin: RedirectOrigin.save, saves: true, link: link),
    );

class _SignInSheet extends ConsumerWidget {
  const _SignInSheet(
      {required this.origin, this.saves = false, this.link = false});

  final RedirectOrigin origin;
  final bool saves;
  final bool link;

  Future<void> _attempt(
    BuildContext context,
    Future<AuthUser?> Function() run,
  ) async {
    final navigator = Navigator.of(context);
    final user = await run();
    // Pop only on success — a cancellation or error leaves the sheet up
    // (the error renders inline under the options).
    if (user != null && context.mounted) navigator.pop(user);
  }

  /// What went wrong, with what to do about it.
  String? _error(BuildContext context, AuthState auth) {
    if (auth.error == null || !saves) return auth.error;
    return switch (auth.errorCode) {
      kAccountLimit => auth.error,
      'credential-already-in-use' ||
      'email-already-in-use' ||
      'provider-already-linked' =>
        context.s.t('start.save.in_use'),
      'network-request-failed' => context.s.t('start.save.offline'),
      _ => context.s.t('start.save.failed'),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final lang = context.s.locale.languageCode;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Text(
                context.s.t(saves
                    ? 'start.save.title'
                    : 'widgets.account_switcher.sign_in_title'),
                style: outfitStyle(18, c.text, weight: FontWeight.w700),
              ),
            ),
            if (saves)
              for (final text in ['start.save.sheet_body', 'start.save.sheet_note'])
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                  child: Text(
                    context.s.t(text),
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 14.5,
                      height: 1.5,
                      color: c.textSecondary,
                    ),
                  ),
                ),
            _ProviderRow(
              leading: Icon(Icons.apple, size: 22, color: c.text),
              label: context.s.t('widgets.account_switcher.sign_in_apple'),
              enabled: !auth.busy,
              onTap: () => _attempt(
                  context,
                  () => controller.signInWithApple(
                      link: link, origin: origin, termsLanguage: lang)),
            ),
            _ProviderRow(
              leading: Text(
                'G',
                style: outfitStyle(17, c.text, weight: FontWeight.w800),
              ),
              label: context.s.t('widgets.account_switcher.sign_in_google'),
              enabled: !auth.busy,
              onTap: () => _attempt(
                  context,
                  () => controller.signInWithGoogle(
                      link: link, origin: origin, termsLanguage: lang)),
            ),
            // The new flow makes no guests: a profile without a sign-in stays
            // on the phone.
            if (!saves && !ref.watch(newFlowProvider))
              _ProviderRow(
                leading: Icon(Icons.person_outline_rounded, size: 22, color: c.text),
                label: context.s.t('onboarding.account_step.guest'),
                subtitle: context.s.t('onboarding.account_step.guest_subtitle'),
                enabled: !auth.busy,
                onTap: () => _attempt(context,
                    () => controller.signInAnonymously(termsLanguage: lang)),
              ),
            if (saves)
              StartTextButton(
                label: context.s.t('start.not_now'),
                onPressed: auth.busy ? null : () => Navigator.of(context).pop(),
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: LegalNotice(),
            ),
            if (auth.busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
            if (_error(context, auth) case final error? when saves)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                child: StartNote(
                  icon: Icons.warning_amber_rounded,
                  text: error,
                  attention: true,
                ),
              )
            else if (auth.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Text(
                  auth.error!,
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 12.5,
                    height: 1.45,
                    color: c.danger,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One sign-in option in the sheet: round soft badge + label.
class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.leading,
    required this.label,
    this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final Widget leading;
  final String label;
  final String? subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.45,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: leading,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: outfitStyle(15, c.text, weight: FontWeight.w600),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontFamily: kFontBody,
                            fontSize: 12.5,
                            height: 1.4,
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 22, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
