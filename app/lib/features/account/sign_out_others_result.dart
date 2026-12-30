import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../state/sign_out_others.dart';
import 'sign_in_method_text.dart';

/// Tells the artist how "Sign out everywhere else" ended. Kept for later when
/// another account is open: "again" would mean that one's devices. True when the
/// artist wants to go through it again.
///
/// [onPage] is for the page with the button, which has more to ask afterwards
/// and waits. Elsewhere a dialog would close together with the pages that go
/// when the artist switches the account.
Future<bool> showSignOutOthersResult(
    BuildContext context, SignOutOthers others, SignOutOthersResult result,
    {bool onPage = false}) async {
  if (!others.isOpen(result)) {
    others.keep(result);
    return false;
  }
  final s = context.s;
  final revoked = result.revoked;
  bool snack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text), action: action));
    return false;
  }

  if (revoked == null) {
    return snack(s.t('settings.security.sign_out_others_failed'));
  }
  if (!result.signedIn && (revoked.token != null || !revoked.unfinished)) {
    // We could NOT re-seat the session — and we do not sign the artist out of
    // the one they are still holding: it is valid until its ID token expires,
    // the token stays good for an hour, and a guest has no provider to come
    // back with. So: say it, and offer another go.
    return snack(
      s.t(revoked.unfinished
          ? 'settings.security.reauth_failed_unfinished'
          : 'settings.security.reauth_failed'),
      action: revoked.token == null
          ? null
          : SnackBarAction(
              label: s.t('stripe.late.retry'),
              onPressed: () async {
                final again = await others.signIn(result);
                if (again == null) return;
                if (!context.mounted) return others.keep(again);
                await showSignOutOthersResult(context, others, again,
                    onPage: onPage);
              },
            ),
    );
  }
  if (revoked.unfinished) {
    final text = s.t('settings.security.sign_out_others_unfinished');
    // With a button it stays until the artist has read it.
    if (!onPage) {
      return snack(text,
          action: SnackBarAction(label: s.t('common.ok'), onPressed: () {}));
    }
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            constraints: const BoxConstraints(maxWidth: 440),
            scrollable: true,
            title: Text(s.t('sign_out_others.unfinished_title')),
            content: Text(s.t('sign_out_others.unfinished_body')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.t('stripe.late.leave')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(s.t('stripe.late.retry')),
              ),
            ],
          ),
        ) ??
        false;
  }
  if (onPage && result.removed.isNotEmpty) {
    final c = context.lt;
    Widget fact(String label, String value) => SignOutFact(
          icon: Icons.check_circle_rounded,
          color: c.success,
          label: s.t(label),
          value: value,
        );
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        scrollable: true,
        title: Text(s.t('sign_out_others.done_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (revoked.revokedCount > 0)
              fact('sign_out_others.done_count', '${revoked.revokedCount}'),
            for (final (:kind, :email) in result.removed)
              fact('sign_out_others.done_removed',
                  methodLine(context, kind, email)),
            for (final method in result.kept)
              fact('sign_out_others.done_kept',
                  methodLine(context, method.kind, method.email)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.t('common.ok')),
          ),
        ],
      ),
    );
    return false;
  }
  return snack(s.t('settings.security.sign_out_others_done',
      {'count': '${revoked.revokedCount}'}));
}

/// One thing that is done, or is about to be, in a dialog about the sign-out.
class SignOutFact extends StatelessWidget {
  const SignOutFact({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 13,
                      color: context.lt.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: context.lt.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
