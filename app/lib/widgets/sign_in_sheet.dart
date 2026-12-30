import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/firebase/auth_service.dart';
import '../domain/pending_redirect.dart';
import '../features/first_start/start_widgets.dart';
import '../l10n/app_localizations.dart';
import '../state/sign_in_error.dart';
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
            // Closes only on success. After a cancellation or an error the sheet
            // stays, with the error under the options.
            SignInRows(
              origin: origin,
              link: link,
              onSignedIn: (user) => Navigator.of(context).pop(user),
            ),
            // The new flow makes no guests: a profile without a sign-in stays
            // on the phone.
            if (!saves && !ref.watch(newFlowProvider))
              SignInRow(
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
            if (signInErrorText(context, auth) case final error?
                when saves || ref.watch(newFlowProvider))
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
                  auth.error!.text(context.s),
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

/// What went wrong with a sign-in of the new flow, and what to do about it.
String? signInErrorText(BuildContext context, AuthState auth) =>
    switch (auth.error) {
      null => null,
      SignInError(kind: SignInErrorKind.inUse) =>
        context.s.t('start.save.in_use'),
      final error => error.text(context.s),
    };

/// Apple and Google, one under the other.
class SignInRows extends ConsumerWidget {
  const SignInRows({
    super.key,
    required this.origin,
    required this.link,
    required this.onSignedIn,
  });

  final RedirectOrigin origin;

  /// The sign-in is added to the account that is open.
  final bool link;

  /// Never called on the web, where the page leaves for the sign-in.
  final ValueChanged<AuthUser> onSignedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final busy = ref.watch(authControllerProvider.select((auth) => auth.busy));
    final controller = ref.read(authControllerProvider.notifier);
    final lang = context.s.locale.languageCode;
    Future<void> attempt(
        Future<AuthUser?> Function(String? linkTo) signIn) async {
      final open = ref.read(authControllerProvider).user?.uid;
      // Signed out meanwhile: there is nothing to add the sign-in to.
      if (link && open == null) return;
      final signedIn = await signIn(link ? open : null);
      if (signedIn != null && context.mounted) onSignedIn(signedIn);
    }

    return Column(
      children: [
        SignInRow(
          leading: Icon(Icons.apple, size: 22, color: c.text),
          label: context.s.t('widgets.account_switcher.sign_in_apple'),
          enabled: !busy,
          onTap: () => attempt((linkTo) => controller.signInWithApple(
              linkTo: linkTo, origin: origin, termsLanguage: lang)),
        ),
        SignInRow(
          leading: Text(
            'G',
            style: outfitStyle(17, c.text, weight: FontWeight.w800),
          ),
          label: context.s.t('widgets.account_switcher.sign_in_google'),
          enabled: !busy,
          onTap: () => attempt((linkTo) => controller.signInWithGoogle(
              linkTo: linkTo, origin: origin, termsLanguage: lang)),
        ),
      ],
    );
  }
}

/// One sign-in option: round soft badge + label.
class SignInRow extends StatelessWidget {
  const SignInRow({
    super.key,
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
