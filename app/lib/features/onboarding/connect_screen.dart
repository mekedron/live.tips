import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/stripe_connection.dart';
import '../../domain/tip_method.dart';
import '../../state/new_flow.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../account/signed_out.dart';
import '../account/signed_out_dialog.dart';
import '../stripe/stripe_connected_view.dart';
import '../stripe/stripe_key_form.dart';
import '../stripe/stripe_widgets.dart';
import 'onboarding_flow.dart';

/// Bring-your-own-key onboarding: the artist creates a *restricted* key in
/// their own dashboard, pastes it here, and we verify every permission
/// before letting them through. Step number comes from the onboarding draft
/// (falls back to 1 of 2 when opened standalone, e.g. from Settings).
class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('onboarding.connect.title'),
        child: const _ConnectPage(),
      );
}

class _ConnectPage extends ConsumerStatefulWidget {
  const _ConnectPage();

  @override
  ConsumerState<_ConnectPage> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<_ConnectPage> {
  final _keyController = TextEditingController();
  final _task = PageTask();
  bool _busy = false;
  String? _error;
  KeyCheckResult? _checks;
  StripeConnected? _connected;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  /// The band's own details, or those from step 1.
  TipPageDraft _tipPageDraft() {
    final draft = ref.read(onboardingDraftProvider);
    final app = ref.read(appStateProvider);
    final own = tipPageDraft(context.s, app);
    final stored = app.activeAccount;
    final name = draft?.name.trim() ?? '';
    final thanks =
        stored?.thankYouMessage ?? draft?.thankYouMessage.trim() ?? '';
    return (
      currency: stored?.currency ?? draft?.currency ?? own.currency,
      displayName: name.isEmpty ? own.displayName : name,
      thankYouMessage: thanks.isEmpty ? own.thankYouMessage : thanks,
    );
  }

  void _next() => pushOnboardingStep(context, ref, after: TipMethod.stripe);

  Future<void> _verifyAndConnect() async {
    final key = _keyController.text.trim();
    final formatError =
        stripeKeyFormatError(context.s, key, allowTestSecret: true);
    setState(() {
      _error = formatError;
      _checks = null;
    });
    if (formatError != null) return;
    // The account could not keep the new link.
    if (!await ensureSignedIn(context, ref) || !mounted) return;

    // Taken now: the artist can go back and open another band before Stripe has
    // answered.
    final repo = ref.read(accountDataRepositoryProvider);
    final bandId = ref.read(appStateProvider).accountId;
    final keys = ref.read(stripeKeyProvider.notifier);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    StripeLeavingAttempt? attempt;
    setState(() => _busy = true);
    final client =
        StripeClient(key, httpClient: ref.read(stripeHttpClientProvider)());
    try {
      final result = await StripeRequests(client).checkKeyPermissions();
      if (!mounted) return;
      setState(() => _checks = result);
      if (result.allOk) {
        // Build the tip link right here — reusing the details from step 1 —
        // and move on. No jar-setup page, no QR: onboarding just advances to
        // the next method (or the final QR screen).
        // A band that was connected before has links, a tip page and songs.
        attempt = await keys.connectWithoutAccount(
            StripeRequests(client), repo, bandId, key,
            draft: _tipPageDraft());
        if (mounted) _next();
      } else {
        setState(() {
          _error = context.s.t('stripe.error.permissions');
        });
      }
    } on BandGone {
      // Deleted meanwhile, and nothing was made for it.
    } catch (e) {
      if (mounted) {
        setState(() => _error = stripeConnectError(
            context.s, e, newFlow: ref.read(newFlowProvider)));
      }
    } finally {
      client.close();
      if (mounted) setState(() => _busy = false);
      // Over the next step: this opens the list.
      if (attempt != null) await leftovers.unclear(attempt, ask: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final kind = ref.watch(artistKindProvider);
    final hasAccount = kind != ArtistKind.noAccount;
    final webhook = kind == ArtistKind.signedIn;
    final connected = _connected;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('onboarding.connect.title')),
        // Stripe is a per-method step of the run. Opened from Settings there is
        // no run, and no number: a step of nothing is not a step.
        actions: const [
          OnboardingProgress(
            step: OnboardingStep.method,
            method: TipMethod.stripe,
            pillOnly: true,
          ),
        ],
      ),
      body: StripePage(
        children: [
          const OnboardingProgress(
            step: OnboardingStep.method,
            method: TipMethod.stripe,
          ),
          const SizedBox(height: 16),
          if (connected != null)
            StripeConnectedView(connected: connected, onDone: _next)
          else ...[
            StripeCreateKeyCard(webhook: webhook),
            const SizedBox(height: 14),
            if (hasAccount)
              StripeKeyForm(
                title: s.t('onboarding.connect.paste_heading'),
                buttonLabel: s.t('settings.stripe_key.verify_connect'),
                draft: _tipPageDraft(),
                onConnected: (result, key) => setState(() {
                  _connected = StripeConnected(
                    newKey: stripeKeyTail(key),
                    oldTail: result.oldKeyTail,
                    hadTipLink: result.hadTipLink,
                    changedAccount: result.changedAccount,
                    oldKeyLive: result.oldKeyLive,
                  );
                }),
              )
            else ...[
              StripeKeyFieldCard(
                title: s.t('onboarding.connect.paste_heading'),
                note: stripeKeyNote(s, ref),
                controller: _keyController,
                error: _error,
                onChanged: () => setState(() {
                  _error = null;
                  _checks = null;
                }),
                onSubmitted: () => _task.run(context, _verifyAndConnect),
              ),
              // Buttons live below the card — matching the Revolut / MobilePay
              // steps — so the layout reads the same across every method.
              const SizedBox(height: 20),
              LtPrimaryButton(
                label: s.t('settings.stripe_key.verify_connect'),
                busy: _busy,
                onPressed: () => _task.run(context, _verifyAndConnect),
              ),
              const SizedBox(height: 6),
            ],
            // Easy out if Stripe was a mis-tap on the method picker.
            TextButton(
              onPressed: _busy ? null : _next,
              child: Text(
                s.t('onboarding.connect.skip'),
                style: outfitStyle(14, context.lt.textSecondary),
              ),
            ),
            if (_checks != null) ...[
              const SizedBox(height: 14),
              StripeCheckList(_checks!),
            ],
          ],
        ],
      ),
    );
  }
}
