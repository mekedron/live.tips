import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/screen_awake.dart';
import '../../core/theme.dart';
import '../../data/relay/relay_client.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/live_session_controller.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/session_coordinator.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../account/signed_out.dart';
import '../live/live_screen.dart';
import '../onboarding/onboarding_done_screen.dart';
import '../poster/poster_screen.dart';
import '../shell/app_shell.dart';
import 'start_flow.dart';
import 'start_widgets.dart';

/// The end of the first start: makes the tip page if the artist chose one of
/// its ways, shows the QR code and starts the set.
class QrReadyScreen extends StatelessWidget {
  const QrReadyScreen({super.key});

  @override
  Widget build(BuildContext context) => const SignedInOnly(
        child: _QrReadyPage(),
      );
}

class _QrReadyPage extends ConsumerStatefulWidget {
  const _QrReadyPage();

  @override
  ConsumerState<_QrReadyPage> createState() => _QrReadyScreenState();
}

enum _Step { making, ready, failed, offline }

class _QrReadyScreenState extends ConsumerState<_QrReadyPage> {
  _Step _step = _Step.making;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_prepare()));
  }

  Future<void> _prepare() async {
    if (!mounted) return;
    if (onboardingNeedsTipPage(ref)) {
      try {
        await createOnboardingTipPage(ref);
      } on BandGone {
        _home();
        return;
      } catch (e) {
        // What the server says is for the log. The artist can do one thing.
        debugPrint('tip page not created: $e');
        if (mounted) {
          setState(() => _step =
              e is RelayNetworkException ? _Step.offline : _Step.failed);
        }
        return;
      }
      if (!mounted) return;
    }
    if (ref.read(appStateProvider).activeQrUrl == null) {
      // Nothing was set up after all: Stripe was skipped.
      _home();
      return;
    }
    setState(() => _step = _Step.ready);
  }

  void _retry() {
    setState(() => _step = _Step.making);
    unawaited(_prepare());
  }

  void _home() {
    if (!mounted) return;
    // After a failure the entries stay, for "Set up tips" on Home.
    if (_step == _Step.making || _step == _Step.ready) {
      ref.read(onboardingDraftProvider.notifier).clear();
    }
    // The artist may have come from Settings.
    ref.read(shellTabRequestProvider.notifier).request(ShellTab.home);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _goLive() async {
    if (_starting) return;
    final live = ref.read(liveSessionProvider.notifier);
    final app = ref.read(appStateProvider);
    if (ref.read(liveSessionProvider) == null) {
      // A set that was cut off waits on Home, where it can go on.
      if (ref.read(storedSessionProvider) != null) {
        _home();
        return;
      }
      setState(() => _starting = true);
      try {
        await ref.read(screenAwakeProvider).during(
              () => live.start(
                goalMinor: app.goalMinor,
                // Closed where no page shows the songs, as from Home.
                requestsOpen: app.offersSongs,
              ),
            );
      } on SessionAlreadyActiveException {
        // It runs on another phone, and Home says so and lets the artist join.
        _home();
        return;
      } on AccountClosingException {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.s.t('settings.error_server'))));
        return;
      } finally {
        if (mounted) setState(() => _starting = false);
      }
      if (!mounted) return;
      if (ref.read(liveSessionProvider) == null) {
        _home();
        return;
      }
    }
    ref.read(onboardingDraftProvider.notifier).clear();
    // Home is under the stage, not the questions.
    unawaited(Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LiveScreen()),
      (route) => route.isFirst,
    ));
  }

  @override
  Widget build(BuildContext context) {
    // The QR code is the one of the profile that was set up. Once another one
    // is open, it is not on this screen's business any more.
    ref.listen(rootWorldProvider, (_, _) => _home());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        // The questions are answered. Back leads Home, once there is one.
        if (!popped && _step != _Step.making) _home();
      },
      child: switch (_step) {
        _Step.making => _making(context),
        _Step.ready => _ready(context),
        _Step.failed || _Step.offline => _failed(context),
      },
    );
  }

  Widget _making(BuildContext context) => StartPage(
        leading: false,
        top: [
          const SizedBox(height: 120),
          const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
          StartLead(context.s.t('start.qr.making'), centered: true),
        ],
      );

  Widget _failed(BuildContext context) {
    final s = context.s;
    return StartPage(
      leading: false,
      top: [
        const SizedBox(height: 60),
        const StartBadge(Icons.warning_amber_rounded,
            kind: StartBadgeKind.problem),
        const SizedBox(height: 18),
        StartHeading(s.t('start.qr.failed_title'), centered: true),
        StartLead(
          s.t(_step == _Step.offline
              ? 'start.qr.offline_body'
              : 'start.qr.failed_body'),
          centered: true,
        ),
      ],
      bottom: [
        LtPrimaryButton(
          label: s.t('start.qr.retry'),
          icon: Icons.refresh_rounded,
          onPressed: _retry,
        ),
        const SizedBox(height: 4),
        StartTextButton(label: s.t('start.qr.home'), onPressed: _home),
      ],
    );
  }

  Widget _ready(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final url = app.activeQrUrl;
    final words = [
      StartHeading(s.t('start.qr.title'), centered: true),
      StartLead(s.t('start.qr.body'), centered: true),
      const SizedBox(height: 18),
    ];
    final code = [
      if (url != null)
        LtCard(
          child: Column(
            children: [
              QrBlock(data: url, size: 200),
              const SizedBox(height: 12),
              Text(
                app.displayName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: outfitStyle(16, c.text, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
      for (final note in _notes(context, app)) ...[
        const SizedBox(height: 12),
        note,
      ],
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openPoster(context),
              icon: const Icon(Icons.print_rounded, size: 20),
              label: Text(s.t('start.qr.print')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: url == null
                  ? null
                  : () => unawaited(
                      SharePlus.instance.share(ShareParams(text: url))),
              icon: const Icon(Icons.ios_share_rounded, size: 20),
              label: Text(s.t('start.qr.share')),
            ),
          ),
        ],
      ),
    ];
    final next = [
      LtPrimaryButton(
        label: s.t('home.go_live'),
        icon: Icons.sensors_rounded,
        busy: _starting,
        onPressed: () => unawaited(_goLive()),
      ),
      const SizedBox(height: 4),
      StartTextButton(label: s.t('start.qr.home'), onPressed: _home),
    ];
    return StartPage(
      leading: false,
      pinned: true,
      top: [
        const StartBadge(Icons.check_rounded, kind: StartBadgeKind.done),
        const SizedBox(height: 14),
        ...words,
        ...code,
      ],
      bottom: next,
      // The code first, so that a fan can scan it at once.
      sideways: (left: code, right: [...words, ...next]),
    );
  }

  /// What the artist would otherwise find out later. Nothing for a saved
  /// profile.
  List<Widget> _notes(BuildContext context, AppState app) {
    final s = context.s;
    final kind = ref.watch(artistKindProvider);
    final way = TipMethod.relayMethods
        .where((w) => valueOnPage(app.relayJar, w) != null)
        .firstOrNull;
    return [
      if (way != null && kind == ArtistKind.noAccount)
        StartNote(
          icon: Icons.schedule_rounded,
          text: s.t('start.qr.note_way', {'app': way.l10nLabel(context)}),
        ),
      if (app.hasStripe && kind != ArtistKind.signedIn)
        StartNote(
          icon: Icons.smartphone_rounded,
          text: s.t('start.qr.note_cards'),
        ),
    ];
  }
}
