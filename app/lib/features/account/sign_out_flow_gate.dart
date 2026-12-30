import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_account.dart';
import '../../domain/pending_redirect.dart';
import '../../domain/sign_in_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/ended_account.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/route_depth.dart';
import '../../state/sign_out_others.dart';
import '../../state/venue_providers.dart';
import '../../widgets/account_mark.dart';
import '../../widgets/sign_in_sheet.dart';
import 'sign_in_method_text.dart';
import 'sign_out_others_screen.dart';

/// False while a cloud account has not said yet which profiles it has. Every
/// page above the first one closes when they arrive ([RootBoundRoute]).
final profileArrivedProvider = Provider<bool>((ref) =>
    ref.watch(rootWorldProvider).profileId.isNotEmpty ||
    ref.watch(activeProfileRenderProvider) != ProfileRender.band);

/// Brings the artist back to a "Sign out everywhere else" that did not end: to
/// the page when nobody is signed out yet, and to the sign-in when this device
/// went with the others. Never above another page or a running set, nor before one
/// that waits to be resumed.
class SignOutFlowGate extends ConsumerStatefulWidget {
  const SignOutFlowGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SignOutFlowGate> createState() => _SignOutFlowGateState();
}

class _SignOutFlowGateState extends ConsumerState<SignOutFlowGate> {
  bool _showing = false;

  /// What is due right now, or null.
  Future<void> Function()? _due() {
    if (_showing ||
        ref.read(routeDepthProvider) != 0 ||
        ref.read(liveSessionProvider) != null ||
        ref.read(appStateProvider).demo ||
        ref.read(venueModeActiveProvider) ||
        ref.read(signOutFlowPausedProvider)) {
      return null;
    }
    final local = ref.read(localStoreProvider);
    final press = local.readSignOutPress();
    if (press != null && ref.read(endedAccountProvider)?.id == press.uid) {
      return () async {
        // The sign-out went through, so it needs no finishing.
        await local.clearSignOutNote(press.uid);
        if (!mounted) return;
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _SignInAgainSheet(kept: press.kept),
        );
        if (mounted) ref.read(signOutFlowPausedProvider.notifier).pause();
      };
    }
    final uid = ref.read(authControllerProvider).user?.uid;
    if (uid != null &&
        uid == ref.read(accountsDirectoryProvider).activeAccountId &&
        // "Resume session" comes first.
        ref.read(storedSessionProvider) == null &&
        local.readSignOutNote(uid) != null) {
      return () => signOutEverywhereElse(context, ref);
    }
    return null;
  }

  Future<void> _show() async {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final due = _due();
    if (due == null || !ref.read(profileArrivedProvider)) return;
    _showing = true;
    try {
      await due();
    } finally {
      _showing = false;
    }
    // Another profile that opened has closed the page: it comes back.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(routeDepthProvider)
      ..watch(liveSessionProvider.select((s) => s != null))
      ..watch(appStateProvider.select((a) => a.demo))
      ..watch(venueModeActiveProvider)
      ..watch(signOutFlowPausedProvider)
      ..watch(endedAccountProvider)
      ..watch(authControllerProvider.select((s) => s.user?.uid))
      ..watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
    // Asked only when there is something to show: both keep the profiles awake.
    final uid = ref.read(authControllerProvider).user?.uid;
    if (uid != null &&
        ref.read(localStoreProvider).readSignOutNote(uid) != null) {
      ref.watch(storedSessionProvider.select((s) => s != null));
    }
    if (_due() != null && ref.watch(profileArrivedProvider)) {
      // Next frame, not this one: the depth reaches zero in the middle of the
      // pop that got us here, and a page pushed then goes with that pop.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    }
    return widget.child;
  }
}

/// This device was signed out with the others. It names the account that opens
/// the live.tips account now, and only that one.
class _SignInAgainSheet extends ConsumerWidget {
  const _SignInAgainSheet({required this.kept});

  final SignInMethod kept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final auth = ref.watch(authControllerProvider);
    final apple = kept.kind == AccountKind.apple;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('sign_out_others.again_title'),
                    style: outfitStyle(18, c.text, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    methodSentence(context, 'sign_out_others.again_body', kept),
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 14,
                      height: 1.45,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SignInRow(
              leading: AccountMark(kept.kind),
              label: s.t(apple
                  ? 'widgets.account_switcher.sign_in_apple'
                  : 'widgets.account_switcher.sign_in_google'),
              enabled: !auth.busy,
              onTap: () async {
                final navigator = Navigator.of(context);
                final controller = ref.read(authControllerProvider.notifier);
                final user = await (apple
                    ? controller.signInWithApple(origin: RedirectOrigin.app)
                    : controller.signInWithGoogle(origin: RedirectOrigin.app));
                if (user != null && context.mounted) navigator.pop();
              },
            ),
            if (auth.error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Text(
                  auth.error!.text(s),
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
