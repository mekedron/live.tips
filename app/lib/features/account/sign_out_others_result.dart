import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/sign_out_others.dart';

/// Tells the artist how "Sign out everywhere else" ended. Kept for later when
/// another account is open: "again" would mean that one's devices.
///
/// [onPage] is for the page with the button, which has more to ask afterwards
/// and waits. Elsewhere a dialog would close together with the pages that go
/// when the artist switches the account.
Future<void> showSignOutOthersResult(
    BuildContext context, SignOutOthers others, SignOutOthersResult result,
    {bool onPage = false}) async {
  if (!others.isOpen(result)) return others.keep(result);
  final s = context.s;
  final revoked = result.revoked;
  void snack(String text, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(text), action: action));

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
              label: s.t('settings.security.reauth_retry'),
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
    // Not a message at the bottom: the offer to replace the key would cover
    // it.
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.t('common.ok')),
          ),
        ],
      ),
    );
  }
  snack(s.t('settings.security.sign_out_others_done',
      {'count': '${revoked.revokedCount}'}));
}
