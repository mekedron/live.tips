import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_support.dart';
import '../../core/theme.dart';
import '../../domain/band_account.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/ended_account.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/notifications_providers.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../cards/cards_screen.dart';
import '../first_start/start_flow.dart';
import '../notifications/push_nudge_card.dart';
import '../stripe/stripe_added_notice.dart';
import '../stripe/stripe_move_card.dart';
import 'save_profile.dart';
import 'saved_profiles_screen.dart';

/// The names of the cards that take a "Not now", see [LaterCards].
const _kSaveCard = 'save';
String _onlyHereCard(String bandId) => 'only_here.$bandId';
String _cardsCard(String bandId) => 'cards.$bandId';

/// A card on Home with one step to do, or with word of what the app does.
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
    this.onLater,
  });

  /// Null shows that something is going on.
  final IconData? icon;
  final String title;
  final String body;

  /// What to tap. Without it there is nothing to do, and no "Not now".
  final String? action;
  final VoidCallback? onAction;

  /// "Not now". Without it the card stays until the step is done.
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final asks = action != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: asks ? c.accent : c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon case final icon?)
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: asks ? c.accentSoft : c.chip,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon,
                      size: 21, color: asks ? c.accent : c.textSecondary),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(5),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: outfitStyle(15.5, c.text, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 13.5,
                        height: 1.4,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (asks) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (onLater != null) ...[
                  Expanded(
                    flex: 2,
                    child: TextButton(
                      onPressed: onLater,
                      style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(44)),
                      child: Text(
                        context.s.t('start.not_now'),
                        textAlign: TextAlign.center,
                        style: outfitStyle(14, c.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                    flex: 3,
                    child: SoftButton(label: action!, onPressed: onAction)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Quieter than the one coral button of the screen.
class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: c.accentSoft,
        foregroundColor: c.onAccentSoft,
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: outfitStyle(14.5, c.onAccentSoft),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard(
      {required this.title, required this.body, required this.onClose});

  final String title;
  final String body;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: c.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 22, color: c.success),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: outfitStyle(15, c.text, weight: FontWeight.w700),
                ),
                Text(
                  body,
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 13,
                    height: 1.4,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, size: 20),
            tooltip: context.s.t('start.saving.close'),
          ),
        ],
      ),
    );
  }
}

/// How the saving goes, or null when there is nothing to say.
Widget? savingCard(BuildContext context, WidgetRef ref) {
  if (!ref.watch(newFlowProvider)) return null;
  final save = ref.watch(openProfileSaveProvider);
  if (save == null) return null;
  final s = context.s;
  final keeper = ref.read(profileSaveProvider.notifier);
  // A profile that is added to an open account is not the one on the screen.
  final name = save.adds ? save.bands.firstOrNull?.name.trim() ?? '' : '';
  String title(String key) =>
      name.isEmpty ? s.t(key) : s.t('${key}_name', {'name': name});
  return switch (save.phase) {
    // The question has a page of its own, which opens when it can.
    SavePhase.looking || SavePhase.moving || SavePhase.asking => StepCard(
        title: title('start.saving.running'),
        body: s.t('start.saving.running_body'),
      ),
    SavePhase.offline => StepCard(
        icon: Icons.wifi_off_rounded,
        title: title('start.saving.offline'),
        body: s.t('start.saving.offline_body'),
      ),
    SavePhase.failed => StepCard(
        icon: Icons.warning_amber_rounded,
        title: title('start.saving.failed'),
        body: s.t('start.saving.failed_body'),
        action: s.t('start.saving.retry'),
        onAction: () => unawaited(keeper.goOn()),
        onLater: keeper.close,
      ),
    SavePhase.done => _DoneCard(
        title: title('start.saving.done'),
        body: s.t(name.isEmpty
            ? 'start.saving.done_body'
            : 'start.saving.done_name_body'),
        onClose: keeper.close,
      ),
  };
}

/// The profile of the first phone has just been opened on this one.
Widget? readyCard(BuildContext context, WidgetRef ref) {
  if (ref.watch(deviceJustAddedProvider) == null ||
      ref.watch(artistKindProvider) != ArtistKind.signedIn ||
      !ref.watch(appStateProvider.select((app) => app.connected))) {
    return null;
  }
  return _DoneCard(
    title: context.s.t('start.phone.ready'),
    body: context.s.t('start.phone.ready_body'),
    onClose: ref.read(deviceJustAddedProvider.notifier).clear,
  );
}

/// Whether "Save your profile" can be offered to the profile that is open.
bool canSaveProfile(WidgetRef ref) =>
    ref.watch(newFlowProvider) &&
    // Its account has the profile already, and only waits for the sign-in.
    ref.watch(endedAccountProvider) == null &&
    !ref.watch(venueModeActiveProvider) &&
    !ref.watch(appStateProvider.select((app) => app.demo)) &&
    platformSupportsCloudAccounts &&
    ref.read(authControllerProvider.notifier).available &&
    ref.watch(artistKindProvider) != ArtistKind.signedIn &&
    // Nothing is under way for it already.
    ref.watch(openProfileSaveProvider) == null &&
    ref.read(localStoreProvider).readProfileSave() == null;

/// [canSaveProfile] once, for a page that opens.
bool canSaveProfileNow(WidgetRef ref) =>
    ref.read(newFlowProvider) &&
    ref.read(endedAccountProvider) == null &&
    !ref.read(venueModeActiveProvider) &&
    !ref.read(appStateProvider).demo &&
    platformSupportsCloudAccounts &&
    ref.read(authControllerProvider.notifier).available &&
    ref.read(artistKindProvider) != ArtistKind.signedIn &&
    ref.read(openProfileSaveProvider) == null &&
    ref.read(localStoreProvider).readProfileSave() == null;

/// The one card of the new flow on Home about keeping profiles. Empty when it
/// has nothing to say.
Widget? profileCard(BuildContext context, WidgetRef ref) {
  if (!ref.watch(newFlowProvider) ||
      ref.watch(venueModeActiveProvider) ||
      ref.watch(liveSessionProvider.select((live) => live != null)) ||
      ref.watch(appStateProvider.select((app) => app.demo))) {
    return null;
  }
  if (savingCard(context, ref) case final card?) return card;
  if (readyCard(context, ref) case final card?) return card;
  ref.watch(laterCardsProvider);
  final later = ref.read(laterCardsProvider.notifier);
  final forgets = ref.watch(browserForgetsProvider);
  final s = context.s;
  String body(String text) =>
      forgets ? '$text ${s.t('start.save.safari')}' : text;

  if (canSaveProfile(ref)) {
    // First a way to get tipped, then the rest.
    if (!ref.watch(appStateProvider.select((app) => app.connected))) return null;
    if (!later.shows(_kSaveCard, always: forgets)) return null;
    final guest = ref.watch(artistKindProvider) == ArtistKind.guest;
    final cards =
        guest || ref.watch(appStateProvider.select((app) => app.hasStripe));
    return StepCard(
      icon: Icons.person_rounded,
      title: s.t('start.save.title'),
      body: body(s.t(cards ? 'start.save.card_cards' : 'start.save.card_ways')),
      action: s.t('start.save.action'),
      onAction: () => unawaited(saveProfile(context, ref)),
      onLater: () => unawaited(later.later(_kSaveCard)),
    );
  }

  final local = ref.read(localStoreProvider);
  final band = ref
      .watch(onlyHereProvider)
      // One that was never set up waits in Settings.
      .where((b) =>
          local.readTipJar(b.id) != null ||
          local.readRelayJar(b.id) != null ||
          local.readSessionHistory(b.id).isNotEmpty)
      .where((b) => later.shows(_onlyHereCard(b.id), always: forgets))
      .firstOrNull;
  if (band == null || local.readProfileSave() != null) return null;
  final name = band.name.trim();
  return StepCard(
    icon: Icons.smartphone_rounded,
    title: name.isEmpty
        ? s.t('start.here.title_unnamed')
        : s.t('start.here.title', {'name': name}),
    body: body(s.t('start.here.body')),
    action: s.t('start.here.add'),
    onAction: () =>
        unawaited(ref.read(profileSaveProvider.notifier).add(band.id)),
    onLater: () => unawaited(later.later(_onlyHereCard(band.id))),
  );
}

/// What Home offers after the first set, once the profile is safe: first the
/// notifications, then cards.
Widget? _afterSetCard(BuildContext context, WidgetRef ref) {
  if (!ref.watch(newFlowProvider) ||
      ref.watch(venueModeActiveProvider) ||
      ref.watch(liveSessionProvider.select((live) => live != null))) {
    return null;
  }
  final app = ref.watch(appStateProvider);
  if (app.demo || !app.connected) return null;
  ref.watch(laterCardsProvider);
  final local = ref.read(localStoreProvider);
  if (local.readSetsEnded() < 1) return null;
  if (ref.watch(pushNudgeVisibleProvider)) return const _NotificationsStep();

  final ways = waysOf(app);
  final has = ways.where((way) => hasWay(app, way)).firstOrNull;
  final card = _cardsCard(app.accountId);
  if (has == null ||
      app.hasStripe ||
      !ways.contains(TipMethod.stripe) ||
      !ref.read(laterCardsProvider.notifier).showsOnceMore(card)) {
    return null;
  }
  final s = context.s;
  return StepCard(
    icon: Icons.credit_card_rounded,
    title: s.t('start.more_ways.title'),
    body: s.t('start.more_ways.body', {'app': has.l10nLabel(context)}),
    action: s.t('start.more_ways.action'),
    onAction: () => unawaited(openCards(context)),
    onLater: () =>
        unawaited(ref.read(laterCardsProvider.notifier).later(card)),
  );
}

class _NotificationsStep extends ConsumerStatefulWidget {
  const _NotificationsStep();

  @override
  ConsumerState<_NotificationsStep> createState() => _NotificationsStepState();
}

class _NotificationsStepState extends ConsumerState<_NotificationsStep> {
  bool _busy = false;

  Future<void> _turnOn() async {
    setState(() => _busy = true);
    try {
      await turnOnNotifications(context, ref);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StepCard(
      icon: Icons.notifications_active_rounded,
      title: s.t('start.notify.title'),
      body: s.t('start.notify.body'),
      action: s.t('start.notify.action'),
      onAction: _busy ? null : () => unawaited(_turnOn()),
      onLater: () => unawaited(
          ref.read(pushNudgeDismissedProvider.notifier).dismiss()),
    );
  }
}

/// The one step on Home. An account that needs a new sign-in comes first: until
/// then nothing else can be done. Then how the saving goes, trouble with Stripe,
/// the profile, the notifications and cards.
class HomeStepCard extends ConsumerWidget {
  const HomeStepCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(endedAccountProvider) case final ended?) {
      return Padding(
          padding: const EdgeInsets.only(top: 14), child: SignedOutCard(ended));
    }
    final card = profileCard(context, ref);
    if (card == null) {
      return StripeHomeCard(otherwise: _afterSetCard(context, ref));
    }
    final phase = ref.watch(openProfileSaveProvider.select((save) => save?.phase));
    return phase == null || phase == SavePhase.done
        ? StripeHomeCard(otherwise: card)
        : Padding(padding: const EdgeInsets.only(top: 14), child: card);
  }
}

/// The offer of notifications as it is without the new flow, where it is not
/// one of the steps above.
class PushNudgeWithoutSteps extends ConsumerWidget {
  const PushNudgeWithoutSteps({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(newFlowProvider)
          ? const SizedBox.shrink()
          : const PushNudgeCard();
}

/// The profiles that are only on this phone while an account is open.
class OnlyHereBlock extends ConsumerWidget {
  const OnlyHereBlock({super.key, required this.bands});

  final List<BandAccount> bands;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LtSectionLabel(context.s.t('start.here.header')),
          for (final band in bands) ...[
            const SizedBox(height: 14),
            PhoneProfileLine(band),
            const SizedBox(height: 10),
            SoftButton(
              label: context.s.t('start.here.add_saved'),
              // Also while one is on its way: a tap tries again at once.
              onPressed: () => unawaited(
                  ref.read(profileSaveProvider.notifier).add(band.id)),
            ),
          ],
        ],
      ),
    );
  }
}
