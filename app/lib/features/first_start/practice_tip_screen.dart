import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../domain/live_session.dart';
import '../../domain/rollover_math.dart';
import '../../domain/stage_settings.dart';
import '../../domain/tip.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../live/stage/jar_stage_view.dart';
import '../live/stage/stage_chrome.dart';
import '../live/stage/stage_hud.dart';
import '../live/stage/stage_resolver.dart';
import '../live/stage/stage_types.dart';
import 'start_widgets.dart';

/// The artist's own stage with one pretend tip, before any question about
/// payments: an empty jar, and a tip that falls by itself.
///
/// The stage is the one of the live screen. Around it there is only what the
/// artist needs here, not the tools of the preview in Settings. Nothing is
/// saved and nothing is sent.
class PracticeTipScreen extends ConsumerStatefulWidget {
  const PracticeTipScreen({super.key, required this.currency, this.onContinue});

  final String currency;

  /// "Get real tips". Without it the artist only looks.
  final void Function(BuildContext context)? onContinue;

  @override
  ConsumerState<PracticeTipScreen> createState() => _PracticeTipScreenState();
}

/// Below this height a panel under the jar would leave no room for the jar.
const _lowHeight = 560.0;

/// How much of a low or wide screen the panel takes.
const _sidePanel = 320.0;

class _PracticeTipScreenState extends ConsumerState<PracticeTipScreen> {
  late final LiveSession _session = _emptySession();
  Tip? _lastTip;
  int _tips = 0;
  List<JarTipAttribution> _newTips = const [];
  Timer? _firstTip;
  Timer? _hurry;

  @override
  void initState() {
    super.initState();
    // The jar may never come, or never say that it is drawn: no internet, or
    // an old phone. The numbers above it still show the tip.
    _hurry = Timer(const Duration(seconds: 25), _tip);
  }

  @override
  void dispose() {
    _firstTip?.cancel();
    _hurry?.cancel();
    super.dispose();
  }

  LiveSession _emptySession() {
    final goal = practiceGoal(widget.currency);
    return LiveSession(
      id: 'practice',
      startedAt: DateTime.now(),
      currency: widget.currency,
      goalMinor: goal,
      capacityMinor: ref
          .read(appStateProvider)
          .settings
          .stage
          .resolvedCapacityMinor(
            goalMinor: goal,
            minorPerMajor: minorUnitsPerMajor(widget.currency),
          ),
    );
  }

  /// The stage is up: the artist gets a moment to see the empty jar.
  void _stageReady() {
    if (_tips > 0) return;
    _firstTip ??= Timer(const Duration(milliseconds: 1200), _tip);
  }

  void _tip() {
    if (!mounted) return;
    _firstTip?.cancel();
    _hurry?.cancel();
    const names = ['Anna', 'Mika', 'Sofia'];
    final i = _tips % names.length;
    final tip = Tip(
      id: 'practice_$_tips',
      amountMinor: practiceAmount(widget.currency),
      currency: widget.currency,
      createdAt: DateTime.now(),
      name: names[i],
      message: context.s.t('start.practice.message_${i + 1}'),
      livemode: false,
    );
    final attributed = _session.addTipAttributed(tip);
    if (attributed == null) return;
    setState(() {
      _tips++;
      _newTips = [attributed];
      _lastTip = tip;
    });
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final stage = ref.watch(appStateProvider.select((s) => s.settings.stage));
    final style = resolveEffectiveStyle(
      stage.style,
      webViewSupported: ref.watch(stageCapabilityProvider),
      health: ref.watch(stageHealthProvider),
    );
    // Nothing to wait for.
    if (style == StageStyle.classic) _stageReady();
    final snapshot = StageSnapshot.fromState(
      LiveState(session: _session, lastTip: _lastTip),
    );
    return StageTheme(
      child: Scaffold(
        backgroundColor: kStageBlack,
        body: LayoutBuilder(builder: (context, box) {
          final safe = MediaQuery.paddingOf(context);
          final wide = box.maxWidth > 780;
          final beside = wide || box.maxHeight < _lowHeight;
          final panelWidth = math.min(_sidePanel, box.maxWidth * 0.45);
          final view = JarStageView(
            snapshot: snapshot,
            tips: _newTips,
            tipSerial: _tips,
            // A wide stage moves the jar out of the way of what stands on its
            // right: the QR code of a set, the panel here.
            config: stage.copyWith(railWidth: panelWidth),
            onReady: _stageReady,
          );
          return Stack(children: [
            Positioned.fill(
              // The narrow stage does not move it, so there it ends before the
              // panel.
              right: beside && !wide ? panelWidth + 16 : 0,
              bottom: beside ? 0 : _underPanel,
              child: style == StageStyle.classic
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(16, safe.top + 72,
                          wide ? stageRailInset(panelWidth) : 16, 16),
                      child: _NumbersFit(child: view),
                    )
                  : view,
            ),
            Positioned(
              left: 16 + safe.left,
              right: 16 + safe.right,
              top: 12 + safe.top,
              child: Row(children: [
                StageGlassButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: context.s.t('settings.stage_preview.back_tooltip'),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                const _PracticePill(),
              ]),
            ),
            if (beside)
              Positioned(
                right: 16 + safe.right,
                top: safe.top + 68,
                bottom: 16 + safe.bottom,
                width: panelWidth,
                child: Align(
                  alignment: wide && box.maxHeight >= _lowHeight
                      ? Alignment.center
                      : Alignment.topCenter,
                  child: SingleChildScrollView(child: _panel(context)),
                ),
              )
            else
              Positioned(
                left: 16,
                right: 16,
                bottom: 16 + safe.bottom,
                child: _panel(context),
              ),
          ]);
        }),
      ),
    );
  }

  /// How far the stage of an upright phone ends above the edge of the screen:
  /// most of the panel's height. The stage itself keeps room for the bar of a
  /// set below the jar.
  static const _underPanel = 150.0;

  Widget _panel(BuildContext context) {
    final s = context.s;
    final next = widget.onContinue;
    return PointerInterceptor(
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        decoration: BoxDecoration(
          color: kStageGlass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.t('start.practice.title'),
              style: outfitStyle(20, Colors.white, weight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            BoldText(
              // Beside "Waiting for the first tip…" it has not been there yet.
              s.t(_tips == 0
                  ? 'start.practice.before'
                  : 'start.practice.body'),
              size: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
            const SizedBox(height: 14),
            if (next == null) ...[
              LtPrimaryButton(
                label: s.t('start.practice.again'),
                onPressed: _tip,
              ),
              const SizedBox(height: 10),
            ] else ...[
              LtPrimaryButton(
                label: s.t('start.practice.next'),
                icon: Icons.arrow_forward_rounded,
                onPressed: () => next(context),
              ),
              StartTextButton(
                label: s.t('start.practice.again'),
                onPressed: _tip,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The numbers of the plain stage need some height. A phone held sideways has
/// less, so there they get smaller.
class _NumbersFit extends StatelessWidget {
  const _NumbersFit({required this.child});

  final Widget child;

  static const _height = 440.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => box.maxHeight >= _height
            ? child
            : FittedBox(
                child: SizedBox(
                  height: _height,
                  width: box.maxWidth * _height / box.maxHeight,
                  child: child,
                ),
              ),
      );
}

/// The goal of the practice tip: twenty of them, 100 euro.
int practiceGoal(String currency) => practiceAmount(currency) * 20;

/// A usual small tip in [currency], in its smallest unit.
int practiceAmount(String currency) {
  final major = switch (currency) {
    'jpy' => 500,
    'huf' => 2000,
    'czk' || 'mxn' || 'thb' => 100,
    'sek' || 'nok' || 'dkk' || 'hkd' => 50,
    'pln' || 'ron' || 'brl' || 'myr' || 'aed' => 20,
    _ => 5,
  };
  return major * minorUnitsPerMajor(currency);
}

class _PracticePill extends StatelessWidget {
  const _PracticePill();

  @override
  Widget build(BuildContext context) => Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kStageGlassSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Text(
          context.s.t('start.practice.pill'),
          style: outfitStyle(13.5, const Color(0xFFFFB79F)),
        ),
      );
}
