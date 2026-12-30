import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/app_account.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/ended_account.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/profile_switcher.dart';
import 'signed_out.dart';

/// Whether something that the open account has to keep may go on. When its
/// sign-in has ended, the artist reads that instead, with the way back in, and
/// starts again after it: another account can be open by then.
///
/// This device can hear of the end an hour late. With [asks] the account is
/// asked, for what cannot be taken back. Without an answer the work goes on.
///
/// A page in [SignedInOnly] says it itself as soon as this app knows of the end,
/// and no dialog comes on top of it. Any other page can show something else by
/// then, without the button that asked. The dialog belongs to the page, and comes
/// all the same.
Future<bool> ensureSignedIn(BuildContext context, WidgetRef ref,
    {bool asks = false}) async {
  if (ref.read(appStateProvider).demo) return true;
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final page = ModalRoute.of(context);
  final saysSo = context.findAncestorWidgetOfExactType<SignedInOnly>() != null;
  final s = context.s;
  var ended = ref.read(endedAccountProvider);
  if (ended == null && asks && !ref.read(venueModeActiveProvider)) {
    final open = ref.read(accountsDirectoryProvider).active;
    if (!open.isLocal &&
        await ref.read(accountSessionsProvider).isOver(open.id)) {
      ended = open;
    }
  }
  if (ended == null) return true;
  if (!navigator.mounted || !(page?.isActive ?? true)) return false;
  if (saysSo && container.read(endedAccountProvider) != null) return false;
  final account = ended;
  final guest = account.kind == AccountKind.anonymous;
  final live = container.read(liveSessionProvider) != null;
  final email = account.email?.trim() ?? '';
  final String body;
  if (live) {
    body = s.t(guest ? 'start.signed_out.live_guest' : 'start.signed_out.live');
  } else if (guest) {
    body = s.t('start.signed_out.guest_body');
  } else {
    body = '${s.t('start.signed_out.body')} '
        '${email.isEmpty ? s.t('start.signed_out.same') : s.t('start.signed_out.same_as', {'account': email})}';
  }
  final goesOn = await showDialog<bool>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      title: Text(s.t(guest
          ? 'start.signed_out.guest_title'
          : 'start.signed_out.title')),
      content: SingleChildScrollView(child: Text(body)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.t('common.cancel')),
        ),
        // A sign-in during a set would open the account anew under it.
        if (!live)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              s.t(guest
                  ? 'start.signed_out.guest_action'
                  : account.kind == AccountKind.apple
                      ? 'widgets.account_switcher.sign_in_apple'
                      : 'widgets.account_switcher.sign_in_google'),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    ),
  );
  if (goesOn != true || !navigator.mounted) return false;
  if (guest) {
    // The guest's row there takes it off this device.
    await showAccountSheet(navigator.context, ref);
    return false;
  }
  // No acceptance line stands beside the button, so none is recorded.
  final auth = container.read(authControllerProvider.notifier);
  final messenger = ScaffoldMessenger.of(navigator.context);
  final user = await (account.kind == AccountKind.apple
      ? auth.signInWithApple()
      : auth.signInWithGoogle());
  final error = container.read(authControllerProvider).error;
  if (user == null && error != null && messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(error.text(s))));
  }
  return false;
}
