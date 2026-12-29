import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../cards/cards_screen.dart';
import 'qr_ready_screen.dart';
import 'start_flow.dart';
import 'start_widgets.dart';
import 'way_field_screen.dart';

/// The second question: how fans pay. One tap goes on.
class ChooseWayScreen extends ConsumerWidget {
  const ChooseWayScreen({super.key, required this.ways});

  final List<TipMethod> ways;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    // Stripe can answer after the artist came back to this page. Without its
    // link there is no code to show yet.
    final cards = ref.watch(appStateProvider
        .select((app) => app.hasStripe && app.activeQrUrl != null));
    return StartPage(
      top: [
        StartHeading(s.t('start.way.title')),
        StartLead(s.t(cards ? 'start.way.body_cards' : 'start.way.body')),
        const SizedBox(height: 18),
        for (final way in ways)
          _WayCard(
            way: way,
            connected: cards && way == TipMethod.stripe
                ? s.t('start.way.cards_connected')
                : null,
            onTap: () => startWithWay(context, ref, way),
          ),
      ],
      bottom: [
        if (cards)
          LtPrimaryButton(
            label: s.t('start.way.see_code'),
            icon: Icons.qr_code_2_rounded,
            onPressed: () {
              chooseWay(ref, TipMethod.stripe);
              Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const QrReadyScreen()));
            },
          )
        else
          StartTextButton(
            label: s.t('start.not_now'),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
      ],
    );
  }
}

/// The same choice later, opened from Settings: what the profile has, what it
/// can add, and what happens to the QR code.
class AddWayScreen extends ConsumerWidget {
  const AddWayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final ways = waysOf(app);
    final has = [for (final w in ways) if (hasWay(app, w)) w];
    // Without a tip page the printed code leads to Stripe's own page.
    final newCode = app.hasStripe && app.relayJar == null;
    final title = s.t('start.add.title');
    return SignedInOnly(
      title: title,
      child: StartPage(
        title: title,
        top: [
          if (newCode)
            StartNote(
              icon: Icons.qr_code_2_rounded,
              text: s.t('start.add.new_code'),
            )
          else if (has.isNotEmpty)
            StartLead(s.t('start.add.same_code')),
          const SizedBox(height: 14),
          for (final way in [...has, ...ways.where((w) => !has.contains(w))])
            _WayCard(
              way: way,
              connected: !has.contains(way)
                  ? null
                  : switch (way) {
                      TipMethod.stripe => s.t('start.way.cards_connected'),
                      TipMethod.mobilepay => s.t('start.way.cards_connected'),
                      _ => '@${valueOnPage(app.relayJar, way)}',
                    },
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => way == TipMethod.stripe
                    ? const CardsScreen()
                    : WayFieldScreen(way: way, add: true),
              )),
            ),
        ],
      ),
    );
  }
}

class _WayCard extends StatelessWidget {
  const _WayCard({required this.way, required this.onTap, this.connected});

  final TipMethod way;
  final VoidCallback onTap;

  /// What the profile has already. Such a card is only to be seen.
  final String? connected;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final cards = way == TipMethod.stripe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LtCard(
        onTap: connected == null ? onTap : null,
        child: StartRow(
          icon: way.icon,
          title: cards ? s.t('start.way.cards') : way.l10nLabel(context),
          body: connected ??
              (cards
                  ? s.t('start.way.cards_body')
                  : s.t('start.way.${way.wire}_body',
                      {'app': way.l10nLabel(context)})),
          trailing: Icon(
            connected == null
                ? Icons.chevron_right_rounded
                : Icons.check_circle_rounded,
            color: c.textMuted,
          ),
        ),
      ),
    );
  }
}
