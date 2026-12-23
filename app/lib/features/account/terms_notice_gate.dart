import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/external_link.dart';
import '../../core/legal.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/en_strings.g.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/route_depth.dart';
import '../../state/terms_notice.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';

/// Raises the "terms changed" notice over the shell, for whoever
/// [termsNoticeProvider] names, at a moment when it interrupts nothing: the
/// shell itself is on screen (no dialog, no onboarding step, no stage above
/// it) and this device runs no live session.
class TermsNoticeGate extends ConsumerStatefulWidget {
  const TermsNoticeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TermsNoticeGate> createState() => _TermsNoticeGateState();
}

class _TermsNoticeGateState extends ConsumerState<TermsNoticeGate> {
  bool _open = false;

  /// The target, if this very moment may show it.
  static TermsNoticeTarget? _due({
    required int depth,
    required bool live,
    required AsyncValue<TermsNoticeTarget?> notice,
  }) {
    // A provider that is asking again still carries its previous answer, and
    // that answer may be about the account just left.
    if (depth != 0 || live || notice.isLoading) return null;
    return notice.value;
  }

  @override
  Widget build(BuildContext context) {
    final due = _due(
      depth: ref.watch(routeDepthProvider),
      live: ref.watch(liveSessionProvider.select((s) => s != null)),
      notice: ref.watch(termsNoticeProvider),
    );
    if (due != null && !_open) {
      // Next frame, not this one: the depth reaches zero in the middle of the
      // pop that got us here, and a dialog pushed then goes with that pop.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    }
    return widget.child;
  }

  Future<void> _show() async {
    if (!mounted || _open) return;
    final target = _due(
      depth: ref.read(routeDepthProvider),
      live: ref.read(liveSessionProvider) != null,
      notice: ref.read(termsNoticeProvider),
    );
    if (target == null) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _open = true;
    final language = context.s.locale.languageCode;
    // Resolved up front: the answer can arrive after this shell is gone.
    final settled = ref.read(termsSettledProvider.notifier);
    final auth = ref.read(authControllerProvider.notifier);
    final recordLocal = ref.read(recordLocalTermsAcceptanceProvider);
    final recordShown = ref.read(recordTermsNoticeShownProvider);

    final answer = showDialog<TermsNoticeAnswer>(
      context: context,
      builder: (_) => TermsNoticeDialog(target: target),
    );
    unawaited(recordShown(target, language));
    switch (await answer) {
      case TermsNoticeAnswer.accepted:
        unawaited(target.hasAccount
            ? auth.recordTermsAcceptance(target.accountId, language)
            : recordLocal(language));
      case TermsNoticeAnswer.withdrawn:
        break; // Not answered: the question stands.
      case null:
        settled.add(target.accountId);
    }
    _open = false;
    if (mounted) setState(() {});
  }
}

enum TermsNoticeAnswer {
  accepted,

  /// The app took the notice down, not the person.
  withdrawn,
}

/// The notice itself. Resolves to [TermsNoticeAnswer.accepted] only by the
/// Accept button; "Not now", the X, back and a tap outside all resolve to
/// null, because closing the notice is not acceptance.
class TermsNoticeDialog extends ConsumerWidget {
  const TermsNoticeDialog({
    super.key,
    required this.target,
    this.onOpen = openExternal,
  });

  final TermsNoticeTarget target;

  /// Opens a document's URL. A seam for tests.
  final void Function(String url) onOpen;

  /// The "what changed" lines. English decides how many there are, so a
  /// longer list left in a translation cannot add a line about another change.
  static List<String> _changes(AppLocalizations s) => [
        for (var i = 1; kEnStrings.containsKey('terms_notice.change_$i'); i++)
          s.t('terms_notice.change_$i'),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The notice speaks to one account, and never beside a running set. When
    // either stops being true it leaves without an answer: an Accept tapped
    // later would be recorded for somebody else.
    void withdraw() {
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      Navigator.of(context).removeRoute(route, TermsNoticeAnswer.withdrawn);
    }

    ref.listen(accountsDirectoryProvider.select((d) => d.activeAccountId),
        (_, active) {
      if (active != target.accountId) withdraw();
    });
    ref.listen(liveSessionProvider.select((s) => s != null), (_, live) {
      if (live) withdraw();
    });

    final c = context.lt;
    final s = context.s;
    final media = MediaQuery.of(context);
    final date = DateFormat.yMMMMd(s.locale.languageCode)
        .format(DateTime.parse(kTermsVersion));
    final body = TextStyle(
      fontFamily: kFontBody,
      fontSize: 14,
      height: 1.45,
      color: c.text,
    );
    final note =
        LegalLinkText(s.t('terms_notice.accept_note'), onOpen: onOpen);
    // The sentence that gives Accept its meaning stays in view beside the
    // button. With large text or a very low window it would leave no room to
    // read the rest, so there it closes the scrolling part instead.
    final pinNote =
        media.textScaler.scale(10) <= 13 && media.size.height >= 560;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          // Clear of the X.
                          padding: const EdgeInsets.only(right: 32),
                          child: Semantics(
                            header: true,
                            namesRoute: true,
                            child: Text(
                              s.t('terms_notice.title'),
                              style: outfitStyle(20, c.text,
                                  weight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.t('terms_notice.version', {'date': date}),
                          style: body.copyWith(
                              fontSize: 12.5, color: c.textSecondary),
                        ),
                        const SizedBox(height: 14),
                        for (final change in _changes(s))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('•  ',
                                    style: body.copyWith(color: c.accent)),
                                Expanded(child: Text(change, style: body)),
                              ],
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(
                          s.t(target.hasAccount
                              ? 'terms_notice.when'
                              : 'terms_notice.when_no_account'),
                          style: body,
                        ),
                        if (!pinNote) ...[const SizedBox(height: 14), note],
                      ],
                    ),
                  ),
                ),
                // Text runs on under this line whenever the notice is taller
                // than the window.
                Divider(height: 1, thickness: 1, color: c.divider),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (pinNote) ...[note, const SizedBox(height: 14)],
                      LtPrimaryButton(
                        label: s.t('terms_notice.accept'),
                        onPressed: () => Navigator.of(context)
                            .pop(TermsNoticeAnswer.accepted),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(s.t('terms_notice.later')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 22),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
