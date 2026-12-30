import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_settings.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../first_start/start_widgets.dart';
import '../live/stage/stage_resolver.dart';
import 'fan_frame.dart';
import 'fan_view_page.dart';

/// Whether fans land on Stripe's own page. The code of the practice mode leads
/// to none, so there it is always the page of live.tips.
bool _stripesPage(AppState app) =>
    !app.demo && app.effectiveQrMode == QrMode.stripe;

/// Whether there is something to look at: a link for fans, and a way to show
/// its page on this device.
final fanViewShownProvider = Provider<bool>((ref) {
  final app = ref.watch(appStateProvider);
  return app.activeQrUrl != null &&
      (_stripesPage(app) || ref.watch(stageCapabilityProvider));
});

void openFanView(BuildContext context) =>
    Navigator.of(context).push(RootBoundRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const FanViewScreen(),
    ));

/// "What fans see": the real tip page up to the moment a fan would pay. It
/// needs no internet, and nothing on it is sent.
class FanViewScreen extends ConsumerStatefulWidget {
  const FanViewScreen({super.key});

  @override
  ConsumerState<FanViewScreen> createState() => _FanViewScreenState();
}

class _FanViewScreenState extends ConsumerState<FanViewScreen> {
  late final bool _stripe;

  /// Null until the page is read from the app.
  String? _html;

  /// How often the page was opened. Each time in a new frame.
  var _look = 0;
  var _songs = false;

  /// What a fan would pay with now, after the last step.
  TipMethod? _paysWith;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _stripe = _stripesPage(app);
    if (_stripe) return;
    final data = fanViewData(app);
    rootBundle.loadString(kFanViewAsset, cache: false).then((asset) {
      if (mounted) setState(() => _html = fanViewHtml(asset, data));
    });
  }

  void _heard(String message) {
    final Object? said;
    try {
      said = jsonDecode(message);
    } on FormatException {
      return;
    }
    if (said is! Map) return;
    switch (said['step']) {
      case 'songs':
        setState(() => _songs = true);
      case 'tip':
        setState(() => _songs = false);
      case 'end':
        final method = said['method'];
        setState(() => _paysWith = TipMethod.fromWire(
            method is String ? method : null) ??
            TipMethod.stripe);
    }
  }

  void _lookAgain() => setState(() {
        _look++;
        _songs = false;
        _paysWith = null;
      });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final paysWith = _paysWith;
    final html = _html;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('fan_view.title'))),
      body: _stripe
          ? _Message(
              icon: Icons.credit_card_rounded,
              title: s.t('fan_view.stripe_title'),
              body: s.t('fan_view.stripe_body'),
              buttons: [
                OutlinedButton.icon(
                  onPressed: () {
                    final url = ref.read(appStateProvider).activeQrUrl;
                    if (url != null) openTipLink(url);
                  },
                  icon: Icon(Icons.open_in_new_rounded,
                      size: 18, color: context.lt.textSecondary),
                  label: Text(s.t('fan_view.stripe_open')),
                ),
              ],
            )
          : paysWith != null
              ? _Message(
                  icon: Icons.visibility_outlined,
                  title: s.t('fan_view.end_title'),
                  body: paysWith == TipMethod.stripe
                      ? s.t('fan_view.end_stripe')
                      : s.t('fan_view.end_app', {'method': paysWith.label}),
                  buttons: [
                    LtPrimaryButton(
                      label: s.t('fan_view.done'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    OutlinedButton(
                      onPressed: _lookAgain,
                      child: Text(s.t('fan_view.again')),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _DarkLine(
                        s.t(_songs ? 'fan_view.songs_note' : 'fan_view.note')),
                    Expanded(
                      child: html == null
                          ? const SizedBox.shrink()
                          : ref.watch(fanFrameProvider)(
                              key: ValueKey(_look),
                              html: html,
                              onMessage: _heard,
                            ),
                    ),
                  ],
                ),
    );
  }
}

/// The app's own line above the page of the fan.
class _DarkLine extends StatelessWidget {
  const _DarkLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          color: LtColors.light.text,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Row(
              children: [
                const Icon(Icons.visibility_outlined,
                    size: 18, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// A page of the app in place of the fan's: a picture, what happened and what
/// to tap.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttons,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StartBadge(icon),
                  const SizedBox(height: 20),
                  StartHeading(title, centered: true),
                  StartLead(body, centered: true),
                  const SizedBox(height: 24),
                  for (final (i, button) in buttons.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    button,
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
