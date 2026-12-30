import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_account.dart';
import '../../domain/pending_redirect.dart';
import '../../domain/sign_in_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/sign_in_error.dart';
import '../../widgets/profile_switcher.dart';
import '../../widgets/lt_ui.dart';
import '../account/sign_in_method_text.dart';
import '../account/sign_out_others_screen.dart';

/// Sign-in methods — the door the app was missing (#32), and the way out (#33).
///
/// The linking machinery has always worked; its only entry point was the
/// dialog you get when you are SIGNING OUT, where it was offered as an
/// alternative to leaving. So the one control that makes a guest account safe
/// was reachable only by starting to abandon it, while Security kept telling
/// the artist to "link Apple or Google first". This is where they can.
///
/// Linking is an UPGRADE IN PLACE: same uid, same profiles, same history,
/// nothing migrated (see AuthService.signInWithGoogle's `link` flag, and
/// AuthController._startRedirect for the web's custom-token round trip). The
/// copy says so out loud, because "link" reads like "start over" to anyone an
/// app has burnt before.
///
/// Each linked method names the account behind it, so that the artist sees when
/// one is not theirs.
///
/// Unlinking is allowed only while ANOTHER permanent method remains: taking
/// the last one off would turn the account back into a guest — no sign-in, no
/// kill switch, no recovery. The refusal, and the explanation, are ours (AuthController.canUnlink).
///
/// The account's END — "Delete account" — lived at the bottom of this screen
/// for a while, and nobody thinking "delete my account" looks under sign-in
/// methods. It moved to the Security screen, with the account's other sharp
/// tools; nothing about the act itself changed.
class SignInMethodsScreen extends ConsumerStatefulWidget {
  const SignInMethodsScreen({super.key});

  @override
  ConsumerState<SignInMethodsScreen> createState() =>
      _SignInMethodsScreenState();
}

class _SignInMethodsScreenState extends ConsumerState<SignInMethodsScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(_look));
  }

  /// Another device may have linked or unlinked an account since this app asked
  /// last. Without an answer the page shows what the app knows.
  Future<void> _look() async {
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    if (auth.user == null || auth.busy) return;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .refreshUser(auth.user!.uid);
    } catch (e) {
      debugPrint('sign-in methods not read: $e');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// The guest upgrade, and the second method for everyone else. On the web
  /// this leaves the page (the auth bridge) and comes back through
  /// RedirectSignInGate — which lands right back here, on Settings.
  Future<void> _link(AccountKind kind) async {
    final s = context.s;
    setState(() => _busy = true);
    final auth = ref.read(authControllerProvider.notifier);
    final uid = ref.read(authControllerProvider).user?.uid;
    final user = switch (kind) {
      _ when uid == null => null,
      AccountKind.apple =>
        await auth.signInWithApple(linkTo: uid, origin: RedirectOrigin.settings),
      AccountKind.google => await auth.signInWithGoogle(
          linkTo: uid, origin: RedirectOrigin.settings),
      _ => null,
    };
    if (!mounted) return;
    setState(() => _busy = false);
    // On the web there is no user to return: the page is on its way to the
    // provider, and this screen is about to be torn down with it. Only a
    // reported error is a failure.
    if (user == null) {
      final error = ref.read(authControllerProvider).error;
      if (error != null) _snack(error.text(s));
      return;
    }
    _snack(s.t('settings.sign_in_methods.linked_snack', {
      'method': accountProviderLabel(context, kind),
    }));
  }

  /// Nothing to ask: it does not open the account anyway.
  Future<void> _remove(AccountKind kind) =>
      _detach(kind, 'settings.sign_in_methods.removed_snack');

  Future<void> _detach(AccountKind kind, String done) async {
    final s = context.s;
    setState(() => _busy = true);
    final ok = await ref.read(authControllerProvider.notifier).unlinkProvider(kind);
    if (!mounted) return;
    setState(() => _busy = false);
    final error = ref.read(authControllerProvider).error;
    _snack(ok
        ? s.t(done, {'method': accountProviderLabel(context, kind)})
        : (error ?? const SignInError(SignInErrorKind.failed)).text(s));
  }

  Future<void> _unlink(SignInMethod linked, KeptMethods? kept) async {
    final kind = linked.kind;
    final s = context.s;
    final method = accountProviderLabel(context, kind);
    final auth = ref.read(authControllerProvider.notifier);
    // The refusal that keeps an account recoverable — stated, never silently
    // disabled: the artist asked for something reasonable, and deserves the
    // reason it cannot happen.
    if (!auth.canUnlink(kind, kept)) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.t('settings.sign_in_methods.unlink_last_title')),
          content: Text(s.t('settings.sign_in_methods.unlink_last_body',
              {'method': method})),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('common.ok')),
            ),
          ],
        ),
      );
      return;
    }
    final other = ref
        .read(authControllerProvider)
        .user
        ?.methods
        .where((m) => m.kind != kind && kept.opens(m))
        .firstOrNull
        ?.kind;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(s.t('settings.sign_in_methods.unlink_title', {'method': method})),
        // Only with a list is it final: without one, a sign-in with the same
        // email links the account again, and its devices stay signed in.
        content: Text(kept == null || other == null
            ? s.t('settings.sign_in_methods.unlink_body')
            : methodSentence(
                context, 'settings.sign_in_methods.unlink_body_kept', linked, {
                'other': accountProviderLabel(context, other),
              })),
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
            child: Text(s.t('settings.sign_in_methods.unlink')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _detach(kind, 'settings.sign_in_methods.unlinked_snack');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final user = ref.watch(authControllerProvider).user;
    final kept = ref.watch(keptMethodsProvider).value;
    final busy = _busy || ref.watch(authControllerProvider).busy;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.sign_in_methods.title'))),
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  s.t('settings.security.signed_out'),
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontFamily: kFontBody, color: c.textSecondary),
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      s.t('settings.sign_in_methods.intro'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 13,
                        height: 1.45,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // A guest account is one lost device from oblivion, and
                    // the app knows it. Say it here, where it can be fixed.
                    if (user.isGuest) ...[
                      LtCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded,
                                size: 20, color: c.danger),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.t('settings.sign_in_methods.guest_warning'),
                                style: TextStyle(
                                  fontFamily: kFontBody,
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    LtRowGroup(
                      header: s.t('settings.sign_in_methods.header'),
                      children: [
                        for (final kind
                            in const [AccountKind.apple, AccountKind.google])
                          _MethodRow(
                            kind: kind,
                            linked: user.methodOf(kind),
                            opens: user.methods
                                .any((m) => m.kind == kind && kept.opens(m)),
                            busy: busy,
                            onLink: ref
                                    .read(authControllerProvider.notifier)
                                    .canAdd(kind, kept)
                                ? () => _link(kind)
                                : null,
                            onUnlink: (method) => _unlink(method, kept),
                            onRemove: () => _remove(kind),
                          ),
                      ],
                    ),
                    if (user.methods.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      LtCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 6),
                        onTap: busy
                            ? null
                            : () => unawaited(
                                signOutEverywhereElse(context, ref)),
                        child: LtRow(
                          title: s.t('settings.sign_in_methods.stranger_title'),
                          subtitle:
                              s.t('settings.sign_in_methods.stranger_subtitle'),
                          chevron: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

/// One method: linked (with the way to take it off) or not (with the way to
/// put it on, unless it cannot be added here).
class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.kind,
    required this.linked,
    required this.opens,
    required this.busy,
    required this.onLink,
    required this.onUnlink,
    required this.onRemove,
  });

  final AccountKind kind;
  final SignInMethod? linked;

  /// Whether [linked] opens the live.tips account.
  final bool opens;
  final bool busy;
  final VoidCallback? onLink;
  final ValueChanged<SignInMethod> onUnlink;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final name = accountProviderLabel(context, kind);
    final method = linked;
    final off = method != null && !opens;
    final (label, named, onPressed) = switch (method) {
      null => (
          'settings.sign_in_methods.link',
          'settings.sign_in_methods.link_named',
          onLink,
        ),
      _ when off => (
          'common.remove',
          'settings.sign_in_methods.remove_named',
          onRemove,
        ),
      final method => (
          'settings.sign_in_methods.unlink',
          'settings.sign_in_methods.unlink_named',
          () => onUnlink(method),
        ),
    };
    return LtRow(
      icon: kind == AccountKind.apple
          ? Icons.apple
          : Icons.account_circle_outlined,
      iconColor: off
          ? c.danger
          : method != null
              ? c.success
              : null,
      title: name,
      subtitle: method == null
          ? s.t(onLink == null
              ? 'settings.sign_in_methods.apple_in_browser'
              : 'settings.sign_in_methods.not_linked')
          : [
              methodAddress(context, method),
              if (method.emailHidden) method.email!,
            ].join('\n'),
      note: off ? s.t('settings.sign_in_methods.off') : null,
      trailing: onPressed == null
          ? null
          : TextButton(
              style: off
                  ? TextButton.styleFrom(foregroundColor: c.danger)
                  : null,
              onPressed: busy ? null : onPressed,
              child: Text(
                s.t(label),
                // Named to the a11y tree: a bare "Link" tells a screen-reader
                // user nothing about WHICH identity they are about to attach.
                semanticsLabel: s.t(named, {'method': name}),
              ),
            ),
    );
  }
}
