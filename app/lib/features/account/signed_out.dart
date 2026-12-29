import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/app_account.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/ended_account.dart';
import '../../state/live_session_controller.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../../widgets/sign_in_sheet.dart';
import '../first_start/start_widgets.dart';
import '../save/save_cards.dart';

/// "You are signed out", or what a guest reads, for a line under a name.
String signedOutTitle(BuildContext context, AppAccount account) =>
    context.s.t(account.kind == AccountKind.anonymous
        ? 'start.signed_out.guest_title'
        : 'start.signed_out.title');

/// What an artist reads about [account], whose sign-in has ended, and the one
/// way on. Without an [action] there is nothing to tap.
class _SignedOut {
  const _SignedOut({
    required this.title,
    required this.body,
    this.action,
    this.busy = false,
    this.error,
  });

  factory _SignedOut.of(BuildContext context, WidgetRef ref, AppAccount account,
      {bool closed = false}) {
    final s = context.s;
    final auth = ref.watch(authControllerProvider);
    final email = account.email?.trim() ?? '';
    if (auth.busy) {
      return _SignedOut(
          title: s.t('start.signed_out.busy'), body: email, busy: true);
    }
    final guest = account.kind == AccountKind.anonymous;
    final title = signedOutTitle(context, account);
    if (ref.watch(liveSessionProvider.select((live) => live != null))) {
      return _SignedOut(
        title: title,
        body: s.t(guest
            ? 'start.signed_out.live_guest'
            : 'start.signed_out.live'),
      );
    }
    if (guest) {
      return _SignedOut(
        title: title,
        body: s.t(closed
            ? 'start.signed_out.closed_guest'
            : 'start.signed_out.guest_body'),
        action: s.t('start.signed_out.guest_action'),
      );
    }
    final what =
        s.t(closed ? 'start.signed_out.closed' : 'start.signed_out.body');
    final how = email.isEmpty
        ? s.t('start.signed_out.same')
        : s.t('start.signed_out.same_as', {'account': email});
    return _SignedOut(
      title: title,
      body: '$what $how',
      action: s.t(account.kind == AccountKind.apple
          ? 'widgets.account_switcher.sign_in_apple'
          : 'widgets.account_switcher.sign_in_google'),
      error: signInErrorText(context, auth),
    );
  }

  final String title;
  final String body;
  final String? action;

  /// The sign-in is under way.
  final bool busy;

  /// Why the last sign-in did not work.
  final String? error;
}

/// The one way on from an ended sign-in: a new one, or for a guest the end of
/// the account here. True when it went through. On the web the page leaves for
/// the sign-in instead, and comes back to Home.
///
/// No acceptance line stands beside this button, so none is recorded.
Future<bool> _goOn(BuildContext context, WidgetRef ref, AppAccount account) {
  final auth = ref.read(authControllerProvider.notifier);
  return switch (account.kind) {
    AccountKind.apple => auth.signInWithApple().then((user) => user != null),
    AccountKind.google => auth.signInWithGoogle().then((user) => user != null),
    _ => confirmForgetAccount(context, ref, account),
  };
}

/// The step on Home, in "Your profiles" and in "Cloud account" for [account],
/// whose sign-in has ended.
class SignedOutCard extends ConsumerWidget {
  const SignedOutCard(this.account,
      {super.key, this.closed = false, this.onDone});

  final AppAccount account;

  /// No profile is open: the app was started again since.
  final bool closed;

  /// After the way on went through.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = _SignedOut.of(context, ref, account, closed: closed);
    final card = StepCard(
      icon: now.busy ? null : Icons.person_off_rounded,
      title: now.title,
      body: now.body,
      action: now.action,
      onAction: () async {
        if (await _goOn(context, ref, account)) onDone?.call();
      },
    );
    final error = now.error;
    if (error == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        const SizedBox(height: 8),
        StartNote(
            icon: Icons.warning_amber_rounded, text: error, attention: true),
      ],
    );
  }
}

/// What stands in for a page that needs a signed-in account.
class SignedOutBody extends ConsumerWidget {
  const SignedOutBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(endedAccountProvider);
    if (account == null) {
      // The artist is signing out, and this page is about to close.
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Spinner(),
            const SizedBox(height: 6),
            StartLead(context.s.t('start.signed_out.leaving'), centered: true),
          ],
        ),
      );
    }
    final now = _SignedOut.of(context, ref, account);
    // On a phone held sideways there is only room for the words and the button.
    final low = MediaQuery.sizeOf(context).height < 480;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, low ? 16 : 40, 20, 24),
          children: [
            if (now.busy)
              const Center(child: _Spinner())
            else if (!low)
              const StartBadge(Icons.person_off_rounded),
            if (now.busy || !low) const SizedBox(height: 20),
            StartHeading(now.title, centered: true),
            if (now.body.isNotEmpty) StartLead(now.body, centered: true),
            if (now.action case final action?) ...[
              const SizedBox(height: 24),
              LtPrimaryButton(
                label: action,
                onPressed: () => unawaited(_goOn(context, ref, account)),
              ),
            ],
            if (now.error case final error?) ...[
              const SizedBox(height: 16),
              StartNote(
                  icon: Icons.warning_amber_rounded,
                  text: error,
                  attention: true),
            ],
          ],
        ),
      ),
    );
  }
}

/// A page that changes something at Stripe or on the tip page. While the sign-in
/// has ended nothing of that can be kept, so the page says so instead, and
/// [child] goes with what it had begun. After a new sign-in it starts afresh:
/// the account's data then comes from the new sign-in.
class SignedInOnly extends ConsumerWidget {
  const SignedInOnly({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(endedAccountProvider) == null) return child;
    final title = this.title;
    return Scaffold(
      appBar: AppBar(title: title == null ? null : Text(title)),
      body: const SignedOutBody(),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
}

/// Asks before [account], whose sign-in has ended, leaves this device, and
/// removes it. True when it is gone. An artist can come back with the sign-in; a
/// guest cannot.
Future<bool> confirmForgetAccount(
    BuildContext context, WidgetRef ref, AppAccount account) async {
  // Only the open account has a set or profiles on the screen.
  final open = ref.read(accountsDirectoryProvider).activeAccountId == account.id;
  bool allowed() => accountActionAllowed(context, ref,
      sessionKey: 'settings.account.stop_session_sign_out', afterStop: true);
  if (open && !allowed()) return false;
  final forget = ref.read(forgetAccountProvider);
  final guest = account.kind == AccountKind.anonymous;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final s = context.s;
      return AlertDialog(
        scrollable: true,
        title: Text(s.t(guest
            ? 'settings.account.forget_title'
            : 'start.signed_out.remove_title')),
        content: Text(s.t(guest
            ? 'settings.account.forget_body'
            : 'start.signed_out.remove_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.t('common.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.t('common.remove')),
          ),
        ],
      );
    },
  );
  if (confirmed != true) return false;
  // Its Stripe key goes too: nobody can sign in here to remove it later.
  await forget(account.id);
  return true;
}
