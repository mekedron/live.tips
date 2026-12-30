import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/ended_account.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out_dialog.dart';
import '../onboarding/onboarding_flow.dart';
import '../onboarding/relay_setup_screen.dart'
    show confirmAndRegenerateRelayJar, renewingTipPagesProvider;
import '../setup/jar_setup_screen.dart';
import '../stripe/stripe_key_sheet.dart';

/// Whether the "new link" button makes sense right now: in Stripe mode it
/// recreates the payment link (needs a Stripe key; demo fakes it), in
/// connected mode it regenerates the relay jar (needs one). While the sign-in
/// has ended the account could not get the new one.
bool showsNewTipLink(WidgetRef ref, AppState app) {
  if (app.demo) return true;
  if (ref.watch(endedAccountProvider) != null) return false;
  return app.effectiveQrMode == QrMode.connected ? app.hasRelay : app.hasStripe;
}

/// The Stripe-link ⇄ tip-page switch shown when both exist. Persisted in
/// the band's settings; every QR surface (home, stage, poster) follows it.
class QrModeToggle extends ConsumerWidget {
  const QrModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final band = ref.watch(appStateProvider.select((s) => s.band));
    final mode = ref.watch(appStateProvider.select((s) => s.effectiveQrMode));
    return LtSegmented<QrMode>(
      values: QrMode.values,
      selected: mode,
      labelOf: (m) => m.l10nLabel(context),
      onChanged: (m) => ref
          .read(appStateProvider.notifier)
          .updateBand(band.copyWith(qrMode: m)),
    );
  }
}

/// "Create new tip link" / "New tip page link" — on Home and in "Your
/// tip page". Understated on purpose: it's rare and destructive (it retires the
/// current QR), so it sits quietly below the everyday actions and always
/// confirms first. Mode-aware: in Stripe mode it opens the recreate editor
/// for the payment link; in connected mode it regenerates the relay jar
/// (same profile, fresh link). Demo keeps the harmless Stripe path.
class NewTipLinkButton extends ConsumerWidget {
  const NewTipLinkButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appStateProvider);
    final connected = !app.demo && app.effectiveQrMode == QrMode.connected;
    // It can wait for a save or a check that is still under way.
    final busy = connected &&
        ref.watch(renewingTipPagesProvider).contains(app.accountId);
    return QuietButton(
      // Stripe mode opens the recreate editor: prefilled name / currency /
      // thank-you message plus a warning that the old link and its QR
      // codes stop working. The old link is only retired once the new one
      // is created. Connected mode confirms, then swaps the relay jar.
      onPressed: () async {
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
      busy: busy,
      icon: Icons.autorenew_rounded,
      label: connected
          ? context.s.t('home.new_tip_page_link')
          : context.s.t('home.create_new_tip_link'),
    );
  }
}

/// For what is rare and cannot be taken back. It asks first.
class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: busy ? null : onPressed,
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
            : Icon(icon, size: 17),
        label: Text(label, style: outfitStyle(13, c.textSecondary)),
      ),
    );
  }
}

/// "Get your QR code": what a profile without a payment method sees on Home and
/// in "Your tip page".
class SetUpTipsCard extends ConsumerWidget {
  const SetUpTipsCard({super.key, this.under});

  /// A second button.
  final Widget? under;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final newFlow = ref.watch(newFlowProvider);
    final texts = newFlow ? 'start.home' : 'home.setup';
    return LtCard(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.accentSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.qr_code_2_rounded,
              size: 34,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.s.t('$texts.title'),
            textAlign: TextAlign.center,
            style: outfitStyle(20, c.text, weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            context.s.t('$texts.body'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 14,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            // In the new flow as wide as its page.
            width: newFlow ? double.infinity : null,
            child: LtPrimaryButton(
              label: context.s.t('$texts.action'),
              trailingIcon: Icons.arrow_forward_rounded,
              // The same onboarding the switcher's "Add a profile"
              // runs: details, then method select, then each method.
              // A band-only run — no account steps in its counter.
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      firstBandSetupScreen(practice: false),
                ),
              ),
            ),
          ),
          if (under case final under?) ...[
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: under),
          ],
        ],
      ),
    );
  }
}
