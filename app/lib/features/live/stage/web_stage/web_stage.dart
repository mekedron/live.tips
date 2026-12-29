import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../domain/rollover_math.dart';
import '../../../../domain/stage_settings.dart';
import '../../../../state/venue_providers.dart' show clockProvider;
import '../stage_hud.dart';
import '../stage_overlay.dart';
import '../stage_resolver.dart';
import '../stage_types.dart';
import 'stage_bridge_codec.dart';
import 'stage_transport.dart';

/// Hosts one renderer of the JS stage library and keeps it honest:
/// handshake (hello → init → ready), tip/сonfig diffing, lifecycle pause,
/// and a watchdog that reloads once and then falls back gracefully. Sleep and
/// other interruptions of the app never count against the stage.
class WebStage extends ConsumerStatefulWidget {
  const WebStage({
    super.key,
    required this.renderer, // '3d' | '2d'
    required this.snapshot,
    required this.tips,
    required this.tipSerial,
    required this.config,
    this.demoPulseTick = 0,
    this.onReady,
  });

  final String renderer;
  final StageSnapshot snapshot;
  final List<JarTipAttribution> tips;
  final int tipSerial;
  final StageSettings config;
  final int demoPulseTick;
  final VoidCallback? onReady;

  @override
  ConsumerState<WebStage> createState() => _WebStageState();
}

class _WebStageState extends ConsumerState<WebStage> {
  late final StageTransport _transport;
  late final AppLifecycleListener _lifecycle;

  /// Whether the page is there and has the look to build.
  var _greeted = false;
  var _ready = false;

  /// Whether the first picture is there and the cover may go.
  var _drawn = false;

  /// Reports of a running stage that never said `drawn`. A browser may still
  /// hold a stage from before that message existed. One report can slip in
  /// ahead of the first picture, a second one cannot.
  var _reportsUndrawn = 0;
  var _reloadedOnce = false;
  var _paused = false;

  /// Why the stage has to be started again once the app is back.
  String? _failedWhilePaused;
  var _seenTipSerial = 0;
  var _seenPulseTick = 0;
  var _trophyPulse = 0;
  double _syncedJarPct = 0;
  int _syncedJars = 0;
  int _syncedGoal = 0;
  int _syncedCapacity = 0;

  /// The goal celebration fires exactly once per crossing. Seeded from the
  /// snapshot so a resumed/joined set already past its goal never
  /// re-celebrates on attach.
  var _goalCelebrated = false;

  /// The concrete vessel last sent over the bridge — the diff baseline for
  /// [_effectiveVessel], which can change without the config changing (an
  /// `auto` vessel re-resolving after a goal edit).
  late JarVessel _sentVessel;
  double _sentRailInset = 0;

  /// Ticks once a second while the app runs. The watchdog counts these ticks
  /// instead of comparing times, so time that the device sleeps is not counted.
  Timer? _watchdog;
  late DateTime _lastTick;

  /// Seconds left for the stage to become ready.
  late int _startLeft;

  /// Seconds since the page last said a word.
  var _silentFor = 0;

  /// Seconds since the stage became ready.
  var _steadyFor = 0;

  /// After so many seconds a stage has proven itself: a later failure is a new
  /// one and gets its own reload.
  static const _steadyTime = 5 * 60;

  /// A hole this long between two ticks means that the device slept and nobody
  /// told the app. Building a scene can hold up the ticks too, but far shorter.
  static const _sleepGap = Duration(minutes: 1);

  /// How often the page may still say that the stage is loading, every 2 s.
  /// About a minute: longer than a very slow connection needs, and an end for
  /// one that is stuck.
  static const _loadingPatience = 30;
  var _loadingLeft = _loadingPatience;

  @override
  void initState() {
    super.initState();
    _seenTipSerial = widget.tipSerial;
    _seenPulseTick = widget.demoPulseTick;
    _syncedJarPct = widget.snapshot.jarPct;
    _syncedJars = widget.snapshot.bankedJars;
    _syncedGoal = widget.snapshot.goalMinor;
    _syncedCapacity = widget.snapshot.capacityMinor;
    _goalCelebrated = widget.snapshot.goalReached;
    _sentVessel = _effectiveVessel;
    _transport = ref.read(stageTransportFactoryProvider)();
    _transport.onMessage = _onMessage;
    stageOverlayDepth.addListener(_syncStageInteractive);
    _syncStageInteractive();
    _allowStart();
    _lastTick = ref.read(clockProvider)();
    _watchdog = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        // `inactive` fires the instant focus merely shifts away from the top
        // Flutter view — on Flutter Web that includes focus moving into our
        // OWN iframe (e.g. dragging to rotate the 3D scene), which is normal,
        // continuous use, not backgrounding. Flutter Web synthesizes it from a
        // plain `window.blur`, with no matching `focus` while the user keeps
        // interacting with the stage — so treating it as "pause" freezes the
        // stage on the first drag and never un-freezes it. Only states that
        // mean genuinely-not-visible should pause.
        final pause =
            s == AppLifecycleState.hidden ||
            s == AppLifecycleState.paused ||
            s == AppLifecycleState.detached;
        if (pause == _paused) return;
        _paused = pause;
        _transport.send(StageSetPaused(pause));
        if (!pause) _afterInterruption();
      },
    );
  }

  /// How long the stage may be silent before it is started again: [_loadTime]
  /// for its page, [_buildTime] for the scene. The first scene after an install
  /// takes many seconds, because the phone prepares its graphics once. The page
  /// cannot say a word meanwhile, and a reload would only add to the wait.
  static const _loadTime = 8;
  static const _buildTime = 25;

  /// The same for a stage that has drawn. It reports every 5 s.
  static const _silenceTime = 16;

  void _allowStart([int seconds = _loadTime]) => _startLeft = seconds;

  void _tick() {
    final now = ref.read(clockProvider)();
    final slept = now.difference(_lastTick) >= _sleepGap;
    _lastTick = now;
    if (_paused) return;
    if (slept) _afterInterruption();
    if (!_ready) {
      if (--_startLeft <= 0) _fail('renderer never became ready');
      return;
    }
    if (++_steadyFor == _steadyTime) _reloadedOnce = false;
    if (++_silentFor > (_drawn ? _silenceTime : _buildTime)) {
      _fail('renderer went silent');
    }
  }

  /// The device slept or the artist was in another app. The system may have
  /// stopped the page meanwhile, which says nothing about the stage: it gets
  /// its reload back, and a start that was cut off gets its full time again.
  void _afterInterruption() {
    _reloadedOnce = false;
    _silentFor = 0;
    if (!_ready) _allowStart(_greeted ? _buildTime : _loadTime);
    final failed = _failedWhilePaused;
    _failedWhilePaused = null;
    if (failed != null) _fail(failed);
  }

  void _uncover() {
    if (!mounted || _drawn) return;
    setState(() => _drawn = true);
    widget.onReady?.call();
  }

  void _onMessage(StageInMessage msg) {
    _silentFor = 0;
    switch (msg) {
      case StageLoading():
        // A reload now would throw away what has arrived.
        if (!_ready && _loadingLeft-- > 0) {
          _allowStart(_greeted ? _buildTime : _loadTime);
        }
      case StageHello(:final protocol):
        if (protocol != kStageProtocolVersion) {
          _giveUp('protocol $protocol ≠ $kStageProtocolVersion');
          return;
        }
        _greeted = true;
        if (!_ready) _allowStart(_buildTime);
        _sendInit();
      case StageReady():
        _loadingLeft = _loadingPatience;
        if (mounted) setState(() => _ready = true);
        if (_paused) _transport.send(StageSetPaused(true));
      case StageDrawn():
        _uncover();
      case StageEvent(:final kind):
        switch (kind) {
          case StageEventKind.rolloverDone:
            HapticFeedback.heavyImpact();
            if (mounted) setState(() => _trophyPulse++);
          case StageEventKind.vesselFull:
            HapticFeedback.mediumImpact();
          case StageEventKind.milestone:
            break; // per-tip haptics already fire at screen level
        }
      case StagePerf():
        // The numbers are informational only — the 3D stage never steps
        // itself down to 2D on a low frame rate (2D looks worse than a 3D
        // scene that runs a little slow). WebView failure still falls back
        // to classic via [_giveUp].
        if (_ready && !_drawn && ++_reportsUndrawn == 2) _uncover();
      case StageError(:final message, :final fatal):
        debugPrint('stage error: $message');
        if (fatal) _fail(message);
    }
  }

  /// Strip to keep clear on the right so the jar frames LEFT of the QR rail —
  /// only the wide (tablet+) layout floats that rail, and its width is the
  /// performer's drag-resized [StageSettings.railWidth]. See [stageRailInset].
  double get _railInset => MediaQuery.sizeOf(context).width > 780
      ? stageRailInset(widget.config.railWidth)
      : 0;

  /// The vessel the renderer should stand on stage right now: an `auto` pick
  /// resolves against the session goal, a manual pick passes through.
  JarVessel get _effectiveVessel => widget.config.vessel
      .resolveForGoal(widget.snapshot.goalMinor, widget.snapshot.currency);

  void _sendInit() {
    final railInset = _railInset;
    final vessel = _effectiveVessel;
    _transport.send(
      StageInit(
        renderer: widget.renderer,
        config: stageConfigJson(
          widget.config.copyWith(vessel: vessel),
          currency: widget.snapshot.currency,
          reducedMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
          insetTop: kStageHudTopInset,
          insetBottom: kStageHudBottomInset,
          insetRight: railInset,
        ),
        jarPct: widget.snapshot.jarPct,
        bankedJars: widget.snapshot.bankedJars,
      ),
    );
    _sentRailInset = railInset;
    _sentVessel = vessel;
    _syncedJarPct = widget.snapshot.jarPct;
    _syncedJars = widget.snapshot.bankedJars;
    _syncedGoal = widget.snapshot.goalMinor;
    _syncedCapacity = widget.snapshot.capacityMinor;
  }

  /// One silent reload, then admit defeat and let the resolver fall back.
  /// The reload comes back after an interruption and after [_steadyTime].
  void _fail(String reason) {
    if (_paused) {
      // Nobody sees the stage, and the system may refuse it the graphics now.
      _failedWhilePaused = reason;
      return;
    }
    if (!_reloadedOnce) {
      _reloadedOnce = true;
      _greeted = false;
      _ready = false;
      _reportsUndrawn = 0;
      _silentFor = 0;
      _steadyFor = 0;
      if (mounted) setState(() => _drawn = false);
      debugPrint('stage watchdog: $reason — reloading once');
      _transport.reload();
      _allowStart();
    } else {
      _giveUp(reason);
    }
  }

  void _giveUp(String reason) {
    debugPrint('stage failed permanently: $reason');
    _watchdog?.cancel();
    final health = ref.read(stageHealthProvider.notifier);
    if (_transport.filesMissing) {
      // It comes back by itself, so there is nothing to tell.
      health.reportFilesMissing();
      return;
    }
    health.reportWebViewFailure();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.s.t('stage.web_unavailable'))),
      );
    }
  }

  @override
  void didUpdateWidget(WebStage old) {
    super.didUpdateWidget(old);

    // settings edited live — or an auto vessel re-resolved by a goal edit,
    // which moves the effective vessel with no config change at all — diff
    // against what the renderer last saw, into one partial setConfig
    final o = old.config, n = widget.config;
    final vessel = _effectiveVessel;
    final patch = <String, dynamic>{
      if (vessel != _sentVessel) 'vessel': vessel.wire,
      if (n.scene != o.scene) 'scene': n.scene.wire,
      if (n.theme != o.theme) 'theme': n.theme.wire,
      if (n.drink != o.drink) 'drink': n.drink.wire,
      if (n.showNotes != o.showNotes) 'notes': n.showNotes,
      if (n.money != o.money) 'money': n.money.wire,
      if (widget.snapshot.currency != old.snapshot.currency)
        'currency': widget.snapshot.currency,
      if (n.soundEnabled != o.soundEnabled) 'sound': n.soundEnabled,
      if (n.tipSoundEnabled != o.tipSoundEnabled)
        'tipSound': n.tipSoundEnabled,
      if (n.quality != o.quality) 'quality': n.quality.wire,
    };
    if (patch.isNotEmpty) _transport.send(StageSetConfig(patch));
    _sentVessel = vessel;

    // new tips → pour them exactly as attributed
    if (widget.tipSerial != _seenTipSerial) {
      _seenTipSerial = widget.tipSerial;
      // Another count of full vessels can come in the same frame, as after a
      // lost connection. It goes first, and the tips are poured on top of it.
      final before = widget.tips
          .fold(widget.snapshot.bankedJars, (jars, tip) => jars - tip.rollovers);
      if (widget.tips.isNotEmpty && before >= 0 && before != _syncedJars) {
        _transport.send(
            StageSyncState(jarPct: _syncedJarPct, bankedJars: before));
      }
      for (final tip in widget.tips) {
        _transport.send(StageTipMsg(tip));
      }
      if (widget.tips.isNotEmpty) {
        _syncedJarPct = widget.tips.last.jarPctAfter;
        _syncedJars = widget.snapshot.bankedJars;
        _syncedGoal = widget.snapshot.goalMinor;
        _syncedCapacity = widget.snapshot.capacityMinor;
      }
    }
    if (widget.snapshot.goalMinor != _syncedGoal ||
        widget.snapshot.capacityMinor != _syncedCapacity ||
        widget.snapshot.bankedJars != _syncedJars ||
        (widget.snapshot.jarPct - _syncedJarPct).abs() > 0.001) {
      // the fill is not where the tips left it → a goal/capacity edit (possibly
      // with owed rollovers) or some other correction: resync absolutely,
      // animated
      _syncedJarPct = widget.snapshot.jarPct;
      _syncedJars = widget.snapshot.bankedJars;
      _syncedGoal = widget.snapshot.goalMinor;
      _syncedCapacity = widget.snapshot.capacityMinor;
      _transport.send(
        StageSyncState(
          jarPct: widget.snapshot.jarPct,
          bankedJars: widget.snapshot.bankedJars,
        ),
      );
    }

    // the night's goal crossed → command the celebration, exactly once
    if (widget.snapshot.goalReached && !_goalCelebrated) {
      _goalCelebrated = true;
      _transport.send(StageCelebrate());
      HapticFeedback.mediumImpact();
    } else if (!widget.snapshot.goalReached && _goalCelebrated) {
      _goalCelebrated = false; // goal raised back above the total → re-arm
    }

    // preview screen poked the "tip" button
    if (widget.demoPulseTick != _seenPulseTick) {
      _seenPulseTick = widget.demoPulseTick;
      _transport.send(StageDemoPulse());
    }
  }

  /// Web: while a modal covers the stage, make the iframe inert so the modal
  /// stays clickable over it (see stage_overlay.dart). No-op on native.
  void _syncStageInteractive() =>
      _transport.setInteractive(stageOverlayDepth.value == 0);

  @override
  void dispose() {
    _watchdog?.cancel();
    stageOverlayDepth.removeListener(_syncStageInteractive);
    _lifecycle.dispose();
    _transport.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _transport;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 780;
        // Re-frame the jar when the QR rail appears/disappears OR is dragged wider
        // /narrower after the renderer is already live (rotating a tablet across
        // the wide threshold, or resizing the rail) — _sendInit only covers the
        // first frame's inset.
        final railInset = wide ? stageRailInset(widget.config.railWidth) : 0.0;
        if (_ready && railInset != _sentRailInset) {
          _sentRailInset = railInset;
          _transport.send(
            StageSetConfig({
              'insets': {
                'top': kStageHudTopInset,
                'bottom': kStageHudBottomInset,
                'right': railInset,
              },
            }),
          );
        }
        // Centred top overlays (HUD total/bar, tip banner) slide left with the
        // jar on wide stages so they stay over it, clear of the QR rail. Half the
        // reserved strip == the jar's own leftward shift, for any width.
        final overlayShift = -railInset / 2;
        final safeBottom = MediaQuery.paddingOf(context).bottom;
        // On phones the glass action bar floats over the bottom band — the
        // mini feed must clear it.
        final feedBottom = 12.0 + (wide ? 0 : 84) + safeBottom;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (t is WebViewStageTransport)
              WebViewWidget(controller: t.controller)
            else if (t is IframeStageTransport)
              HtmlElementView(viewType: t.viewType)
            else
              const ColoredBox(color: kStageBlack),
            // native poster until the renderer's first frame — no white flash
            if (!_drawn)
              const ColoredBox(
                color: kStageBlack,
                child: Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
              ),
            // the native HUD floats above; IgnorePointer keeps orbit gestures
            // flowing into the WebView. On wide stages it slides left with the
            // jar (overlayShift) so the total/bar stay centred over it.
            IgnorePointer(
              child: Transform.translate(
                offset: Offset(overlayShift, 0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: StageHud(
                    snapshot: widget.snapshot,
                    trophyPulse: _trophyPulse,
                  ),
                ),
              ),
            ),
            // the tip banner rides the same shift so it pops up centred
            // over the jar, not under the rail
            IgnorePointer(
              child: Transform.translate(
                offset: Offset(overlayShift, 0),
                child: TipBannerLayer(
                  tips: widget.tips,
                  tipSerial: widget.tipSerial,
                ),
              ),
            ),
            // The bottom-left mini feed duplicates the QR rail's recent list, so
            // it only shows when the rail is hidden (phone / narrow).
            if (!wide)
              IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 16, bottom: feedBottom),
                    child: StageMiniFeed(snapshot: widget.snapshot),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
