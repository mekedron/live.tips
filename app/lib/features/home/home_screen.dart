import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/money.dart';
import '../../core/screen_awake.dart';
import '../../core/theme.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/app_settings.dart';
import '../../domain/tip.dart';
import '../../domain/live_session.dart';
import '../onboarding/relay_setup_screen.dart'
    show confirmAndRegenerateRelayJar, renewingTipPagesProvider;
import '../../data/repository/firestore_repository.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/session_coordinator.dart';
import '../../state/set_settler.dart';
import '../../widgets/profile_switcher.dart';
import '../../widgets/tip_tile.dart';
import '../../widgets/goal_editor.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../account/signed_out_dialog.dart';
import '../live/live_screen.dart';
import '../live/stage/web_stage/stage_files.dart';
import '../notifications/notifications_bell.dart';
import '../notifications/push_nudge_card.dart';
import '../poster/poster_screen.dart';
import '../settings/stage_preview_screen.dart';
import '../settings/stage_settings_section.dart';
import '../setup/jar_setup_screen.dart';
import '../shell/app_shell.dart';
import '../stripe/offline_retry.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_clean_up_list.dart';
import '../stripe/stripe_move_card.dart';
import '../stripe/stripe_tips_line.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int get _goalMinor => ref.read(appStateProvider).goalMinor;

  /// Tonight's word on song requests, handed to start(). Defaults on: the
  /// band enabled the feature in settings, so a set that takes requests is
  /// the expected night — the switch is the exception lever. Not persisted;
  /// pausing mid-set lives in the Requests tab.
  bool _takeRequests = true;

  /// Dev convenience: `flutter run --dart-define=AUTO_RESUME=1` jumps
  /// straight back into a stored session — no clicking through the UI.
  static const _autoResume = bool.fromEnvironment(
    'AUTO_RESUME',
    defaultValue: false,
  );

  @override
  void initState() {
    super.initState();
    if (_autoResume) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (ref.read(liveSessionProvider) == null &&
            ref.read(storedSessionProvider) != null) {
          await _resumeStored();
        }
      });
    }
    // Home is on the screen first, then what a set needs may load (web only).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(screenAwakeProvider).prepare();
      ref.read(stageFilesProvider)?.start();
    });
  }

  void _setGoal(int minor) {
    if (minor <= 0) return;
    // Persist so the next night starts from tonight's number.
    final app = ref.read(appStateProvider);
    ref
        .read(appStateProvider.notifier)
        .updateBand(app.band.copyWith(lastGoalMinor: minor));
  }

  Future<void> _editGoal(String currency) async {
    final newGoal = await showGoalEditorSheet(
      context,
      initialMinor: _goalMinor,
      currency: currency,
    );
    if (newGoal != null) _setGoal(newGoal);
  }

  Future<void> _startSession() async {
    // The switch only exists while the feature is enabled; with it disabled
    // the controller's default (off) is the truth.
    final requestsEnabled =
        ref.read(appStateProvider).takesSongRequests;
    try {
      await ref.read(screenAwakeProvider).during(
            () => ref.read(liveSessionProvider.notifier).start(
                  goalMinor: _goalMinor,
                  requestsOpen: requestsEnabled ? _takeRequests : null,
                ),
          );
    } on SessionAlreadyActiveException catch (e) {
      _showAlreadyLive(e);
      return;
    } catch (e) {
      _showRefused(e);
      return;
    }
    // start() refuses quietly in edge states (mid band switch, nothing
    // configured) — never open the stage over a session that isn't there.
    _openLive();
  }

  /// Resumes the stored (crash-recovery) session, absorbing the "another
  /// device holds this session" outcome into the same snackbar Go live
  /// shows, and "another device ended it" into the stage's own message — a
  /// silently dead Resume button teaches the artist nothing.
  Future<void> _resumeStored() async {
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final account = accountsDirectoryProvider.select((d) => d.activeAccountId);
    final artist = container.read(account);
    final bool resumed;
    try {
      resumed = await ref
          .read(screenAwakeProvider)
          .during(ref.read(liveSessionProvider.notifier).resumeStored);
    } on SessionAlreadyActiveException catch (e) {
      _showAlreadyLive(e);
      return;
    } on SessionSupersededException {
      if (navigator.mounted && container.read(account) == artist) {
        await sayEndedElsewhere(navigator, container);
      }
      return;
    } catch (e) {
      _showRefused(e);
      return;
    }
    if (resumed) _openLive();
  }

  /// The account did not take the set, and the stage stays closed.
  void _showRefused(Object error) {
    debugPrint('home: the set did not start: ${error.runtimeType}');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.s.t('settings.error_server'))));
  }

  /// The account is already live on another device — point at the Join
  /// banner instead of forking the night into two sessions.
  void _showAlreadyLive(SessionAlreadyActiveException e) {
    if (!mounted) return;
    final accounts = ref.read(appStateProvider).accounts;
    final bandName = accounts
            .where((a) => a.id == e.bandId)
            .map((a) => a.name.trim())
            .firstOrNull ??
        '';
    final band = bandName.isEmpty
        ? context.s.t('widgets.profile_switcher.unnamed')
        : bandName;
    final waits = ref
        .read(setSettlerProvider)
        .waitsForOthers(ref.read(accountsDirectoryProvider).activeAccountId);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(waits
          ? context.s.t('home.discard.waiting',
              {'join': context.s.t('widgets.live_banner.join')})
          : context.s.t('home.already_live', {'band': band})),
    ));
  }

  void _openLive({bool returning = false}) {
    if (!mounted) return;
    final live = ref.read(liveSessionProvider);
    if (live == null) return;
    openLiveStage(Navigator.of(context), live.session, returning: returning);
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appStateProvider);
    final live = ref.watch(liveSessionProvider);
    final isRail = AppShellScope.of(context)?.isRail ?? false;

    // Nobody could tip: a disconnect of Stripe is not finished, and there is no
    // other link. The card above says so ([StripeHomeCard]).
    final noLink = app.tipLinkOff && app.activeQrUrl == null && live == null;
    final goalCard = noLink ? null : _GoalCard(
      goalMinor: _goalMinor,
      currency: app.currency,
      live: live,
      requestsEnabled: app.takesSongRequests,
      takeRequests: _takeRequests,
      onTakeRequests: (v) => setState(() => _takeRequests = v),
      onEditGoal: () => _editGoal(app.currency),
      onBump: _setGoal,
      onStart: _startSession,
      onResume: _resumeStored,
      onReturn: () => _openLive(returning: true),
    );

    if (isRail) {
      return _DesktopHome(app: app, goalCard: goalCard, noLink: noLink);
    }
    return _MobileHome(app: app, goalCard: goalCard, noLink: noLink);
  }
}

/// Shown when the keep-alive had to auto-replace a dead tip-page link. Warns
/// the artist that printed QR codes now point at the old (dead) link and
/// offers the fresh QR to reprint. Renders nothing when there's no notice.
class _ReprintNoticeCard extends ConsumerWidget {
  const _ReprintNoticeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oldUrl = ref.watch(relayLinkNoticeProvider);
    if (oldUrl == null) return const SizedBox.shrink();
    final c = context.lt;
    final url = ref.watch(appStateProvider).activeQrUrl;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kGold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kGold.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 20, color: c.text),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.s.t('home.reprint.title'),
                    style: outfitStyle(14, c.text, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.s.t('home.reprint.body'),
              style: TextStyle(fontSize: 13, color: c.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (url != null)
                  TextButton(
                    onPressed: () => showFullscreenQr(context, url),
                    child: Text(context.s.t('home.reprint.show_qr')),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => ref
                      .read(appStateProvider.notifier)
                      .dismissRelayLinkNotice(),
                  child: Text(context.s.t('home.reprint.dismiss')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile · 390-style single column with the logo top bar
// ---------------------------------------------------------------------------

class _MobileHome extends StatelessWidget {
  const _MobileHome(
      {required this.app, required this.goalCard, required this.noLink});

  final AppState app;
  final Widget? goalCard;
  final bool noLink;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final url = app.activeQrUrl;
    // Phones skip Recent tips — History sits one tap away in the nav. Tablets
    // keep it to fill out the roomier canvas.
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const LtLogoMark(size: 30),
                const SizedBox(width: 10),
                Text(
                  'live.tips',
                  style: outfitStyle(17, c.text, weight: FontWeight.w700),
                ),
                const Spacer(),
                const NotificationsBell(),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  const BandNameButton(fontSize: 24, weight: FontWeight.w700),
                  const StripeHomeCard(),
                  const StripeCleanUpCard(),
                  const _ReprintNoticeCard(),
                  const PushNudgeCard(),
                  if (goalCard case final card?) ...[
                    const SizedBox(height: 14),
                    card,
                  ],
                  if (url != null) ...[
                    const SizedBox(height: 14),
                    _TipLinkRowCard(url: url),
                  ],
                  if (isTablet) ...[
                    const SizedBox(height: 14),
                    _RecentTipsCard(compact: true, noLink: noLink),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Desktop · rail mode, two-column grid
// ---------------------------------------------------------------------------

class _DesktopHome extends ConsumerWidget {
  const _DesktopHome(
      {required this.app, required this.goalCard, required this.noLink});

  final AppState app;
  final Widget? goalCard;
  final bool noLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = app.activeQrUrl;
    final sessions = watchSavedSessions(ref, app.storageId);
    final last = sessions.isEmpty ? null : sessions.last;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 36, 40, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BandNameButton(fontSize: 32, weight: FontWeight.w800),
              const StripeHomeCard(),
              const StripeCleanUpCard(),
              const _ReprintNoticeCard(),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (goalCard case final card?) ...[
                          card,
                          const SizedBox(height: 24),
                        ],
                        _RecentTipsCard(compact: false, noLink: noLink),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (url != null) ...[
                          _DesktopTipLinkCard(url: url),
                          const SizedBox(height: 24),
                        ],
                        if (last != null) _LastSessionCard(session: last),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Goal card
// ---------------------------------------------------------------------------

class _GoalCard extends ConsumerWidget {
  const _GoalCard({
    required this.goalMinor,
    required this.currency,
    required this.live,
    required this.requestsEnabled,
    required this.takeRequests,
    required this.onTakeRequests,
    required this.onEditGoal,
    required this.onBump,
    required this.onStart,
    required this.onResume,
    required this.onReturn,
  });

  final int goalMinor;
  final String currency;
  final LiveState? live;

  /// The band's song-request master switch (settings). When off, the
  /// take-requests row is not rendered at all — the card stays exactly as
  /// it was before the feature existed.
  final bool requestsEnabled;

  /// The per-session Go-live choice, held by the screen state.
  final bool takeRequests;
  final ValueChanged<bool> onTakeRequests;
  final VoidCallback onEditGoal;
  final ValueChanged<int> onBump;
  final VoidCallback onStart;

  /// Resumes the stored session and opens its stage.
  final VoidCallback onResume;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final controller = ref.read(liveSessionProvider.notifier);
    // With today's rates, so that its tips in another currency count.
    final storedSession = ref.watch(storedSessionProvider)
      ?..fx = ref.watch(fxRatesProvider);
    final hasStored = live == null && storedSession != null;
    // Home is also there for a set that outlived the ways to pay. A new one
    // would have no QR code.
    final canGoLive = ref.watch(appStateProvider.select((s) => s.connected));

    final money = InkWell(
      onTap: onEditGoal,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatAmount(goalMinor, currency),
                style: moneyStyle(40, c.text),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Icon(Icons.edit_outlined, size: 20, color: c.textMuted),
        ],
      ),
    );
    final chips = _BumpChips(
      goalMinor: goalMinor,
      currency: currency,
      onBump: onBump,
    );

    final goalBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LtSectionLabel(context.s.t('home.tonights_goal')),
        const SizedBox(height: 6),
        money,
        const SizedBox(height: 12),
        chips,
      ],
    );

    final actionBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StageLookRow(onTap: () => showStageLookSheet(context)),
        const SizedBox(height: 12),
        // Only while the band has the feature on, and only before Go live —
        // the mid-set pause lives in the Requests tab.
        if (requestsEnabled && live == null && canGoLive) ...[
          _TakeRequestsRow(value: takeRequests, onChanged: onTakeRequests),
          const SizedBox(height: 12),
        ],
        if (live != null)
          LtPrimaryButton(
            label: context.s.t('home.return_to_session', {
              'amount': formatAmount(
                live!.session.totalMinor,
                live!.session.currency,
                approximate: live!.session.isMixedCurrency,
              ),
            }),
            icon: Icons.play_arrow_rounded,
            onPressed: onReturn,
          )
        else ...[
          if (canGoLive)
            LtPrimaryButton(
              label: context.s.t('home.go_live'),
              icon: Icons.sensors_rounded,
              onPressed: () async {
                if (storedSession == null) {
                  onStart();
                  return;
                }
                final known = await _askForTips(ref, storedSession);
                if (!context.mounted || _isCovered(context)) return;
                final choice = await _confirmStartOverStored(
                    context, storedSession, known);
                if (choice == _StoredSessionChoice.resume) {
                  onResume();
                } else if (choice == _StoredSessionChoice.discardAndStart) {
                  await controller.discardStored();
                  onStart();
                }
              },
            ),
          if (hasStored) ...[
            if (canGoLive) const SizedBox(height: 10),
            Text(
              context.s.t('home.session.started', {
                'when': _startedAgo(context, storedSession),
                'summary': _watchTipsSummary(context, ref, storedSession),
              }),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onResume,
                    icon: Icon(
                      Icons.restore_rounded,
                      size: 18,
                      color: c.textSecondary,
                    ),
                    label: Text(
                      context.s.t('home.resume_session'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.s.t('home.discard_it'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final known = await _askForTips(ref, storedSession);
                    if (!context.mounted || _isCovered(context)) return;
                    final confirmed = await _confirmDiscardStored(
                        context, storedSession, known);
                    if (!confirmed || !context.mounted) return;
                    final messenger = ScaffoldMessenger.of(context);
                    final s = context.s;
                    await controller.discardStored(onAnswer: (how) {
                      final text = switch (how) {
                        Discarded.playsOn => s.t('home.discard.plays_on'),
                        Discarded.alreadyStopped =>
                          s.t('home.discard.already_stopped'),
                        Discarded.ended || Discarded.later => null,
                      };
                      if (text == null || !messenger.mounted) return;
                      messenger.showSnackBar(SnackBar(content: Text(text)));
                    });
                  },
                ),
              ],
            ),
          ],
        ],
        const SizedBox(height: 10),
        // A no-stakes dry run of the stage — pour pretend tips before going live.
        OutlinedButton.icon(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const StagePreviewScreen())),
          icon: Icon(
            Icons.play_circle_outline_rounded,
            size: 18,
            color: c.textSecondary,
          ),
          label: Text(context.s.t('home.preview_stage')),
        ),
      ],
    );

    return LtCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Desktop: goal on the left, stage look + Go live on the right,
          // hairline divider between (per the 1440 design).
          if (constraints.maxWidth > 560) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: goalBlock),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(width: 1, color: c.divider),
                  ),
                  Expanded(child: actionBlock),
                ],
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LtSectionLabel(context.s.t('home.tonights_goal')),
              const SizedBox(height: 6),
              Row(
                children: [
                  Flexible(child: money),
                  const Spacer(),
                  chips,
                ],
              ),
              const SizedBox(height: 14),
              actionBlock,
            ],
          );
        },
      ),
    );
  }
}

class _BumpChips extends StatelessWidget {
  const _BumpChips({
    required this.goalMinor,
    required this.currency,
    required this.onBump,
  });

  final int goalMinor;
  final String currency;
  final ValueChanged<int> onBump;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    Widget chip(String label, int Function() next) => Material(
      color: c.chip,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onBump(next()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(label, style: outfitStyle(12, c.textSecondary)),
        ),
      ),
    );
    final perMajor = minorUnitsPerMajor(currency);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip('+50', () => goalMinor + 50 * perMajor),
        const SizedBox(width: 6),
        chip('+100', () => goalMinor + 100 * perMajor),
        const SizedBox(width: 6),
        chip('×2', () => goalMinor * 2),
      ],
    );
  }
}

class _StageLookRow extends ConsumerWidget {
  const _StageLookRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final stage = ref.watch(appStateProvider.select((s) => s.settings.stage));
    return Material(
      color: c.bg,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(Icons.theater_comedy_rounded, size: 20, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.s.t('home.stage_look'),
                      style: outfitStyle(13.5, c.text),
                    ),
                    Text(
                      stageLookSummary(context, stage),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12.5,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Go-live companion to [_StageLookRow]: whether tonight's set takes
/// song requests. Rendered only when the band enabled the feature.
class _TakeRequestsRow extends StatelessWidget {
  const _TakeRequestsRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Material(
      color: c.bg,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            children: [
              Icon(Icons.queue_music_rounded, size: 20, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.s.t('home.take_requests'),
                  style: outfitStyle(13.5, c.text),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stored (interrupted) session — resume / discard / overwrite dialogs
// ---------------------------------------------------------------------------

enum _StoredSessionChoice { resume, discardAndStart }

/// "38 min ago", "2h ago", or the weekday once it's over a day old.
String _startedAgo(BuildContext context, LiveSession session) {
  final elapsed = DateTime.now().difference(session.startedAt);
  if (elapsed.inMinutes < 1) return context.s.t('home.time.just_now');
  if (elapsed.inMinutes < 60) {
    return context.s.t('home.time.min_ago', {'n': elapsed.inMinutes});
  }
  if (elapsed.inHours < 24) {
    return context.s.t('home.time.hours_ago', {'n': elapsed.inHours});
  }
  return DateFormat('EEEE, MMMM d').format(session.startedAt);
}

/// A trailing clause, not a sentence: " with 4 tips ($128.00)" / " with no
/// tips yet".
String _tipsSummary(BuildContext context, LiveSession session) =>
    session.count == 0
    ? context.s.t('home.session.no_tips')
    : context.s.t('home.session.with_tips', {
        'n': session.count,
        'amount': formatAmount(
          session.totalMinor,
          session.currency,
          approximate: session.isMixedCurrency,
        ),
      });

/// [_tipsSummary] of [stored] with the tips that the account names by now.
/// Before it named any, there may be some.
String _watchTipsSummary(
    BuildContext context, WidgetRef ref, LiveSession stored) {
  if (ref.watch(accountDataRepositoryProvider) is! FirestoreRepository) {
    return _tipsSummary(context, stored);
  }
  final bandId = ref.watch(appStateProvider.select((s) => s.storageId));
  final known = watchSavedSessions(ref, bandId).firstWhere(
    (set) => set.id == stored.id && set.count > stored.count,
    orElse: () => stored,
  );
  return known.count == 0 ? '' : _tipsSummary(context, known);
}

/// [stored] with the tips that came in while the app was closed. Null when the
/// account does not name them soon.
Future<LiveSession?> _askForTips(WidgetRef ref, LiveSession stored) async {
  final repo = ref.read(accountDataRepositoryProvider);
  if (repo is! FirestoreRepository) return stored;
  final tips = await repo.askForTipsOf(
      ref.read(appStateProvider).storageId, stored.id);
  if (tips == null) return null;
  final known = LiveSession.fromJson(stored.toJson())..fx = stored.fx;
  tips.forEach(known.addTip);
  return known;
}

/// Something was opened over the screen meanwhile, by a second tap for example.
bool _isCovered(BuildContext context) =>
    !(ModalRoute.of(context)?.isCurrent ?? true);

/// The question [key] about discarding a set, and what becomes of its tips.
/// Without [known] it names no number.
String _discardQuestion(
    BuildContext context, String key, LiveSession stored, LiveSession? known) {
  final question = context.s.t(key, {
    'when': _startedAgo(context, stored),
    'summary': known == null ? '' : _tipsSummary(context, known),
  });
  return known != null && known.count == 0
      ? question
      : '$question ${context.s.t('home.discard.tips_stay')}';
}

/// Confirms before wiping a stored session for good — names what's about to
/// be lost so a stray tap can't silently erase a tracked set.
Future<bool> _confirmDiscardStored(
  BuildContext context,
  LiveSession stored,
  LiveSession? known,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.s.t('home.discard.title')),
      content: Text(
        _discardQuestion(context, 'home.discard.body', stored, known),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.s.t('home.cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.s.t('home.discard.confirm')),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// "Go live" while a set is still stored would otherwise silently overwrite
/// it — this lets the artist resume it, discard it and start fresh, or back
/// out instead.
Future<_StoredSessionChoice?> _confirmStartOverStored(
  BuildContext context,
  LiveSession stored,
  LiveSession? known,
) {
  return showDialog<_StoredSessionChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.s.t('home.unfinished.title')),
      content: Text(
        _discardQuestion(context, 'home.unfinished.body', stored, known),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.s.t('home.cancel')),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_StoredSessionChoice.resume),
          child: Text(context.s.t('home.unfinished.resume')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () =>
              Navigator.of(context).pop(_StoredSessionChoice.discardAndStart),
          child: Text(context.s.t('home.unfinished.discard_start')),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Tip link cards
// ---------------------------------------------------------------------------

class _TipLinkRowCard extends ConsumerWidget {
  const _TipLinkRowCard({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final connected = app.effectiveQrMode == QrMode.connected;
    return LtCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (app.hasBothQrModes) ...[
            const _QrModeToggle(),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => showFullscreenQr(context, url),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: c.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrBlock(data: url, size: 84, padding: 0, radius: 6),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connected
                          ? context.s.t('home.tip_page_title')
                          : context.s.t('home.tip_link_title'),
                      style: outfitStyle(15, c.text),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 3, bottom: 8),
                      child: Text(
                        // The Stripe URL is worth reading; the tip page URL
                        // matters less than what fans find behind it.
                        connected
                            ? context.s.t('home.fans_pick_methods')
                            : url.replaceFirst(RegExp('^https?://'), ''),
                        maxLines: connected ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: connected
                            ? TextStyle(
                                fontFamily: kFontBody,
                                fontSize: 12,
                                height: 1.35,
                                color: c.textSecondary,
                              )
                            : TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: c.textMuted,
                              ),
                      ),
                    ),
                    Row(
                      children: [
                        LtIconCircleButton(
                          icon: Icons.open_in_new_rounded,
                          tooltip: context.s.t('home.open_in_new_tab'),
                          onTap: () => openTipLink(url),
                        ),
                        const SizedBox(width: 8),
                        LtIconCircleButton(
                          icon: Icons.content_copy_rounded,
                          tooltip: context.s.t('home.copy_link'),
                          onTap: () => copyTipLink(context, url),
                        ),
                        const SizedBox(width: 8),
                        LtIconCircleButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: context.s.t('home.share'),
                          onTap: () =>
                              SharePlus.instance.share(ShareParams(text: url)),
                        ),
                        const SizedBox(width: 8),
                        LtIconCircleButton(
                          icon: Icons.print_rounded,
                          tooltip: context.s.t('home.poster'),
                          onTap: () => openPoster(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showRecreate(app)) ...[
            const SizedBox(height: 12),
            const _NewTipLinkButton(),
          ],
        ],
      ),
    );
  }
}

/// Whether the "new link" button makes sense right now: in Stripe mode it
/// recreates the payment link (needs a Stripe key; demo fakes it), in
/// connected mode it regenerates the relay jar (needs one).
bool _showRecreate(AppState app) {
  if (app.demo) return true;
  return app.effectiveQrMode == QrMode.connected ? app.hasRelay : app.hasStripe;
}

/// The Stripe-link ⇄ tip-page switch shown when both exist. Persisted in
/// the band's settings; every QR surface (home, stage, poster) follows it.
class _QrModeToggle extends ConsumerWidget {
  const _QrModeToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final band = ref.watch(appStateProvider.select((s) => s.band));
    final mode = ref.watch(appStateProvider.select((s) => s.effectiveQrMode));
    return LtSegmented<QrMode>(
      values: QrMode.values,
      selected: mode,
      labelOf: (m) => m.label,
      onChanged: (m) => ref
          .read(appStateProvider.notifier)
          .updateBand(band.copyWith(qrMode: m)),
    );
  }
}

class _DesktopTipLinkCard extends ConsumerWidget {
  const _DesktopTipLinkCard({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final connected = app.effectiveQrMode == QrMode.connected;
    return LtCard(
      radius: 24,
      padding: const EdgeInsets.all(26),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              connected
                  ? context.s.t('home.tip_page_title')
                  : context.s.t('home.tip_link_title'),
              style: outfitStyle(17, c.text, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          if (app.hasBothQrModes) ...[
            const _QrModeToggle(),
            const SizedBox(height: 16),
          ],
          QrBlock(data: url, size: 210),
          const SizedBox(height: 18),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => copyTipLink(context, url),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: c.bg,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      url.replaceFirst(RegExp('^https?://'), ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.content_copy_rounded, size: 17, color: c.accent),
                ],
              ),
            ),
          ),
          if (connected) ...[
            const SizedBox(height: 10),
            Text(
              context.s.t('home.fans_pick_methods'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12.5,
                height: 1.4,
                color: c.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SoftMini(
                  icon: Icons.open_in_new_rounded,
                  label: context.s.t('home.open'),
                  onTap: () => openTipLink(url),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SoftMini(
                  icon: Icons.ios_share_rounded,
                  label: context.s.t('home.share'),
                  onTap: () => SharePlus.instance.share(ShareParams(text: url)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SoftMini(
                  icon: Icons.print_rounded,
                  label: context.s.t('home.poster'),
                  onTap: () => openPoster(context),
                ),
              ),
            ],
          ),
          if (_showRecreate(app)) ...[
            const SizedBox(height: 12),
            const _NewTipLinkButton(),
          ],
        ],
      ),
    );
  }
}

class _SoftMini extends StatelessWidget {
  const _SoftMini({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Material(
      color: c.accentSoft,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: c.onAccentSoft),
              const SizedBox(width: 6),
              Text(label, style: outfitStyle(13, c.onAccentSoft)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Create new tip link" / "New tip page link" — shared by both tip-link
/// cards. Understated on purpose: it's rare and destructive (it retires the
/// current QR), so it sits quietly below the everyday actions and always
/// confirms first. Mode-aware: in Stripe mode it opens the recreate editor
/// for the payment link; in connected mode it regenerates the relay jar
/// (same profile, fresh link). Demo keeps the harmless Stripe path.
class _NewTipLinkButton extends ConsumerWidget {
  const _NewTipLinkButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final connected = !app.demo && app.effectiveQrMode == QrMode.connected;
    // It can wait for a save or a check that is still under way.
    final busy = connected &&
        ref.watch(renewingTipPagesProvider).contains(app.accountId);
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        // Stripe mode opens the recreate editor: prefilled name / currency /
        // thank-you message plus a warning that the old link and its QR
        // codes stop working. The old link is only retired once the new one
        // is created. Connected mode confirms, then swaps the relay jar.
        onPressed: busy ? null : () async {
          // The account could not keep the new link.
          if (!await ensureSignedIn(context, ref) || !context.mounted) return;
          if (connected) return confirmAndRegenerateRelayJar(context, ref);
          if (!await ensureStripeKey(context, ref) || !context.mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const JarSetupScreen(recreate: true),
            ),
          );
        },
        style: TextButton.styleFrom(
          foregroundColor: c.textSecondary,
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        icon: busy
            ? SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: c.textSecondary,
                ),
              )
            : const Icon(Icons.autorenew_rounded, size: 17),
        label: Text(
          connected
              ? context.s.t('home.new_tip_page_link')
              : context.s.t('home.create_new_tip_link'),
          style: outfitStyle(13, c.textSecondary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recent tips + last session
// ---------------------------------------------------------------------------

/// One preview list from two feeds: the Stripe API's latest tips and
/// the device-local tip-page (Revolut/MobilePay) archive — which Stripe
/// never sees, so without this merge relay tips were invisible here.
/// The server's archive holds card tips too, so one tip can be in both: it is
/// shown once. Both inputs arrive newest-first; the result is newest-first,
/// capped.
@visibleForTesting
List<Tip> mergeRecentTips(
  List<Tip> stripe,
  List<Tip> relay, {
  int limit = 5,
}) {
  final merged = {
    for (final tip in [...relay, ...stripe])
      tip.id: tip,
  }.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return merged.take(limit).toList();
}

class _RecentTipsCard extends ConsumerStatefulWidget {
  const _RecentTipsCard({required this.compact, required this.noLink});

  final bool compact;

  /// Nobody could tip, so without tips the card has nothing true to say.
  final bool noLink;

  @override
  ConsumerState<_RecentTipsCard> createState() => _RecentTipsCardState();
}

class _RecentTipsCardState extends ConsumerState<_RecentTipsCard>
    with WidgetsBindingObserver, OfflineRetry {
  /// There is nothing to say, so no card.
  bool _empty = false;

  /// The artist tapped "Try again" and waits for the answer.
  bool _tapped = false;

  @override
  bool get lacksConnection =>
      !_empty &&
      ref.read(recentTipsProvider).value?.problem == StripeProblem.offline;

  @override
  bool get asking => ref.read(recentTipsProvider).isLoading;

  @override
  void retry() => ref.invalidate(recentTipsProvider);

  void _tryAgain() {
    setState(() => _tapped = true);
    // What is already on its way is not asked for twice.
    if (!asking) retry();
  }

  /// The stored tips stand in for what Stripe did not give.
  List<Tip> _shown(LatestCardTips? latest) {
    final app = ref.watch(appStateProvider);
    ref.watch(repoRevisionProvider);
    return mergeRecentTips(
      [
        if (app.hasStripe && (latest?.tips == null || latest?.problem != null))
          ...storedCardTips(
              ref.watch(accountDataRepositoryProvider), app.accountId),
        ...?latest?.tips,
      ],
      // Refreshed by the session controller the moment a tip-page tip lands,
      // so this card updates mid-session — just like it shows Stripe tips.
      ref.watch(relayHistoryProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final compact = widget.compact;
    final app = ref.watch(appStateProvider);
    ref.listen(recentTipsProvider, (_, next) {
      if (!next.isLoading) _tapped = false;
      planRetry();
    });
    final recent = ref.watch(recentTipsProvider);
    final empty = widget.noLink && _shown(recent.value).isEmpty;
    if (empty != _empty) {
      _empty = empty;
      planRetry();
    }
    if (empty) return const SizedBox.shrink();

    return LtCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      radius: compact ? 20 : 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.s.t('home.recent_tips'),
                  style: outfitStyle(
                    compact ? 15 : 17,
                    c.text,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    AppShellScope.of(context)?.select(ShellTab.history),
                child: Text(context.s.t('home.view_all')),
              ),
            ],
          ),
          if (app.demo)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                context.s.t('home.demo_mode'),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
            )
          else
            recent.when(
              // After "Try again" the list says that it is trying.
              skipLoadingOnRefresh: !_tapped,
              data: (latest) => _list(context, latest),
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
              error: (_, _) => _list(
                  context, (tips: null, problem: StripeProblem.busy)),
            ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, LatestCardTips latest) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final shown = _shown(latest);
    final problem = stripeListProblem(app, latest.problem);
    // Above stored tips the card on top of Home already speaks of the key.
    final line = problem == null || problem.needsNewKey && shown.isNotEmpty
        ? null
        : StripeTipsLine(
            problem: problem,
            empty: shown.isEmpty,
            onRetry: _tryAgain,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?line,
        if (shown.isEmpty && line == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              context.s.t('home.no_tips_yet'),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13.5,
                color: c.textSecondary,
              ),
            ),
          ),
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) Divider(height: 1, color: c.divider),
          TipTile(
            tip: shown[i],
            showTime: !widget.compact,
          ),
        ],
      ],
    );
  }
}

class _LastSessionCard extends StatelessWidget {
  const _LastSessionCard({required this.session});

  final LiveSession session;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final pct = session.goalMinor <= 0
        ? 0
        : (session.totalMinor / session.goalMinor * 100).round();
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              color: c.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
        ],
      ),
    );

    return LtCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.s.t('home.last_session'),
            style: outfitStyle(17, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatAmount(
                      session.totalMinor,
                      session.currency,
                      approximate: session.isMixedCurrency,
                    ),
                    style: moneyStyle(34, c.text),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (session.goalReached)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.successContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.s.t('home.goal_reached'),
                    style: outfitStyle(
                      12,
                      c.onSuccessContainer,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          row(context.s.t('home.stat.tips'), '${session.count}'),
          row(
            context.s.t('home.stat.duration'),
            formatDuration(session.elapsed(session.endedAt)),
          ),
          if (session.goalMinor > 0)
            row(context.s.t('home.stat.goal'), '$pct%'),
          if (session.count > 0)
            row(
              context.s.t('home.stat.average_tip'),
              formatAmount(
                session.averageMinor,
                session.currency,
                approximate: session.isMixedCurrency,
              ),
            ),
          if (session.biggest case final biggest?)
            row(
              context.s.t('home.stat.biggest_tip'),
              '${formatAmount(biggest.amountMinor, biggest.currency)}'
              ' · ${biggest.displayName}',
            ),
        ],
      ),
    );
  }
}
