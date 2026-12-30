import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_settings.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../account/signed_out.dart';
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
  if (app.activeQrUrl == null) return false;
  final canShow = ref.watch(stageCapabilityProvider);
  // Read while there is internet, for a look without it.
  if (canShow) ref.listen(fanPageProvider, (_, _) {});
  return canShow || _stripesPage(app);
});

void openFanView(BuildContext context) =>
    Navigator.of(context).push(RootBoundRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const FanViewScreen(),
    ));

/// "What fans see": the real tip page up to the moment a fan would pay. Nothing
/// on it is sent. A signed-out app does not know all of the page, so it asks
/// for the sign-in instead.
class FanViewScreen extends ConsumerWidget {
  const FanViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      // The practice mode belongs to no account.
      ref.watch(appStateProvider.select((app) => app.demo))
          ? const _FanView()
          : SignedInOnly(
              title: context.s.t('fan_view.title'),
              child: const _FanView(),
            );
}

class _FanView extends ConsumerStatefulWidget {
  const _FanView();

  @override
  ConsumerState<_FanView> createState() => _FanViewState();
}

/// How long a second tap on the fan's last button can take to arrive.
const _doubleTap = Duration(milliseconds: 800);

class _FanViewState extends ConsumerState<_FanView> {
  late final bool _stripe;

  /// What the page says, as it was when it was opened.
  late final Map<String, dynamic> _data;

  /// Null until the page is there.
  String? _html;

  /// How often the page was opened. Each time in a new frame.
  var _look = 0;
  var _songs = false;

  /// What a fan would pay with now, after the last step.
  TipMethod? _paysWith;

  /// Runs while the last step does not take a tap yet. Its buttons stand where
  /// the button of the fan was, and a double tap would press one of them.
  Timer? _early;

  @override
  void dispose() {
    _early?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _stripe = _stripesPage(app);
    if (_stripe) return;
    _data = fanViewData(app);
    // Without internet the time before.
    if (ref.read(fanPageProvider).hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  void _load() => ref.invalidate(fanPageProvider);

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
        _early?.cancel();
        _early = Timer(_doubleTap, () => setState(() => _early = null));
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
    final page = _stripe ? null : ref.watch(fanPageProvider);
    if (page?.value case final asset?) _html ??= fanViewHtml(asset, _data);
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
                  ready: _early == null,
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
              : html == null && page!.hasError
                  ? _Message(
                      icon: Icons.wifi_off_rounded,
                      title: s.t('fan_view.offline'),
                      buttons: [
                        LtPrimaryButton(
                          label: s.t('fan_view.retry'),
                          onPressed: _load,
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _Line(s.t(_songs
                            ? 'fan_view.songs_note'
                            : 'fan_view.note')),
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

/// The app's own line above the page of the fan: dark over a light page, light
/// over a dark one. The page follows the phone, not the theme of the app.
class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final (back, front) =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? (LtColors.dark.text, LtColors.dark.bg)
            : (LtColors.light.text, Colors.white);
    return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          color: back,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, size: 18, color: front),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 13.5,
                      color: front,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}

/// A page of the app in place of the fan's: a picture, what happened and what
/// to tap.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    required this.buttons,
    this.ready = true,
  });

  final IconData icon;
  final String title;
  final String? body;
  final List<Widget> buttons;

  /// Whether the buttons take a tap.
  final bool ready;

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
                  if (body case final body?) StartLead(body, centered: true),
                  const SizedBox(height: 24),
                  for (final (i, button) in buttons.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    IgnorePointer(ignoring: !ready, child: button),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
