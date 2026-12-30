import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_settings.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../fan_view/fan_view_screen.dart';
import '../first_start/choose_way_screen.dart';
import '../first_start/start_flow.dart';
import '../first_start/start_widgets.dart';
import '../settings/relay_method_screen.dart';
import '../settings/song_requests_screen.dart';
import '../settings/stripe_key_screen.dart';
import '../settings/suggested_amounts_screen.dart';
import '../stripe/card_tips.dart';
import 'own_tip_page.dart';
import 'tip_page_widgets.dart';

void openTipPage(BuildContext context) => Navigator.of(context)
    .push(RootBoundRoute<void>(builder: (_) => const TipPageScreen()));

/// "Your tip page": everything that decides what fans find behind the QR code,
/// in one place.
class TipPageScreen extends StatelessWidget {
  const TipPageScreen({super.key});

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('home.tip_page_title'),
        child: const _TipPage(),
      );
}

class _TipPage extends ConsumerWidget {
  const _TipPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final has = [
      for (final way in waysOf(app))
        if (hasWay(app, way)) way,
    ];
    final hasOtherWays = app.relayJar?.hasMethods ?? false;
    final fanView = has.isNotEmpty && ref.watch(fanViewShownProvider);
    void open(Widget page) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    final group = [
      // For cards alone the artist can do without it.
      if (app.takesCards && !hasOtherWays && showsOwnTipPage(ref))
        const OwnTipPageRow(),
      // Stripe's own page has neither.
      if (hasOtherWays || app.effectiveQrMode == QrMode.connected) ...[
        LtRow(
          icon: Icons.sell_rounded,
          title: s.t('settings.amounts.title'),
          value: formatSuggestedAmounts(shownAmounts(app)),
          chevron: true,
          onTap: () => open(const SuggestedAmountsScreen()),
        ),
        LtRow(
          icon: Icons.queue_music_rounded,
          title: s.t('settings.requests.row_title'),
          value: s.t(app.takesSongRequests ? 'tip_page.on' : 'tip_page.off'),
          chevron: true,
          onTap: () => open(const SongRequestsScreen()),
        ),
      ],
    ];
    return StartPage(
      title: s.t('home.tip_page_title'),
      pinned: fanView,
      top: [
        if (has.isEmpty) ...[
          const SetUpTipsCard(),
          const SizedBox(height: 10),
        ] else ...[
          LtRowGroup(
            header: s.t('settings.main.payment_methods_header'),
            children: [
              if (app.hasStripe) _stripe(context, app, open),
              for (final way in has)
                if (way != TipMethod.stripe)
                  LtRow(
                    connected: true,
                    icon: way.icon,
                    title: way.label,
                    value: wayValue(context, app, way),
                    chevron: true,
                    onTap: () => open(RelayMethodScreen(method: way)),
                  ),
              // Only the ways that work in the artist's country.
              if (waysOf(app).length > has.length)
                LtRow(
                  icon: Icons.add_rounded,
                  title: s.t('start.add.title'),
                  chevron: true,
                  onTap: () => open(const AddWayScreen()),
                ),
            ],
          ),
          if (app.choosesQrMode(newFlow: ref.watch(newFlowProvider))) ...[
            const SizedBox(height: 14),
            _QrCodeCard(mode: app.effectiveQrMode),
          ],
          if (group.isNotEmpty) ...[
            const SizedBox(height: 14),
            LtRowGroup(children: group),
          ],
          if (app.activeQrUrl != null && showsNewTipLink(ref, app)) ...[
            const SizedBox(height: 10),
            const NewTipLinkButton(),
          ],
        ],
        if (app.hasCardOnlyPage && app.effectiveQrMode == QrMode.stripe)
          const DeleteTipPageButton(),
      ],
      bottom: [
        if (fanView)
          LtPrimaryButton(
            label: s.t('tip_page.as_a_fan'),
            icon: Icons.visibility_outlined,
            onPressed: () => openFanView(context),
          ),
      ],
    );
  }

  Widget _stripe(
      BuildContext context, AppState app, void Function(Widget) open) {
    final tips = CardTips.of(app);
    final works = tips == CardTips.arrive;
    return LtRow(
      connected: works,
      icon: TipMethod.stripe.icon,
      title: 'Stripe',
      subtitle: works ? null : context.s.t(tips.title),
      trailing: app.isTestMode
          ? const StatusPill(status: LtKeyStatus.test, compact: true)
          : null,
      chevron: true,
      onTap: () => open(const StripeKeyScreen()),
    );
  }
}

/// What the QR code opens, for a profile that has both.
class _QrCodeCard extends StatelessWidget {
  const _QrCodeCard({required this.mode});

  final QrMode mode;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return LtCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LtSectionLabel(s.t('tip_page.qr_code')),
          const SizedBox(height: 10),
          const QrModeToggle(),
          if (mode == QrMode.stripe) ...[
            const SizedBox(height: 10),
            Text(
              s.t('tip_page.cards_only_note'),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13,
                height: 1.4,
                color: context.lt.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Edit" and "See it as a fan" under the QR code on Home. Next to each other
/// where both fit, else one under the other.
class TipPageButtons extends ConsumerWidget {
  const TipPageButtons({super.key});

  static const _gap = 10.0;
  static const _side = 14.0;
  static const _icon = 18.0;
  static const _iconGap = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final demo = ref.watch(appStateProvider.select((app) => app.demo));
    final style = outfitStyle(14, c.text);
    final buttons = [
      // There is nothing to change in the practice mode.
      if (!demo)
        (s.t('tip_page.edit'), Icons.edit_rounded, () => openTipPage(context)),
      if (ref.watch(fanViewShownProvider))
        (
          s.t('tip_page.as_a_fan'),
          Icons.visibility_outlined,
          () => openFanView(context),
        ),
    ];

    double wide(String label) {
      final text = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = text.width.ceilToDouble();
      text.dispose();
      // Two points for the border.
      return width + 2 * _side + _icon + _iconGap + 2;
    }

    Widget button((String, IconData, VoidCallback) b) => OutlinedButton(
          onPressed: b.$3,
          style: OutlinedButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(horizontal: _side, vertical: 12),
            textStyle: style,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(b.$2, size: _icon, color: c.textSecondary),
              const SizedBox(width: _iconGap),
              Flexible(child: Text(b.$1, textAlign: TextAlign.center)),
            ],
          ),
        );

    return LayoutBuilder(
      builder: (context, box) {
        final widths = [for (final b in buttons) wide(b.$1)];
        final spare = box.maxWidth -
            _gap * (buttons.length - 1) -
            widths.fold(0.0, (sum, w) => sum + w);
        if (spare < 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, b) in buttons.indexed) ...[
                if (i > 0) const SizedBox(height: _gap),
                button(b),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (final (i, b) in buttons.indexed) ...[
              if (i > 0) const SizedBox(width: _gap),
              SizedBox(
                width: widths[i] + spare / buttons.length,
                child: button(b),
              ),
            ],
          ],
        );
      },
    );
  }
}
