import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/stripe_connection.dart';
import '../../domain/tip_method.dart';
import '../../state/onboarding_draft.dart';
import '../../state/auth_providers.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import '../shell/app_shell.dart' show kRailBreakpoint;
import '../stripe/stripe_connected_view.dart';
import '../stripe/stripe_key_form.dart';
import '../stripe/stripe_widgets.dart';
import 'onboarding_flow.dart';

/// Bring-your-own-key onboarding: the artist creates a *restricted* key in
/// their own dashboard, pastes it here, and we verify every permission
/// before letting them through. Step number comes from the onboarding draft
/// (falls back to 1 of 2 when opened standalone, e.g. from Settings).
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final _keyController = TextEditingController();
  bool _busy = false;
  String? _error;
  KeyCheckResult? _checks;
  StripeConnected? _connected;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  /// The details from step 1, or the band's own.
  TipPageDraft _tipPageDraft() {
    final draft = ref.read(onboardingDraftProvider);
    final own = tipPageDraft(context.s, ref.read(appStateProvider));
    final name = draft?.name.trim() ?? '';
    final thanks = draft?.thankYouMessage.trim() ?? '';
    return (
      currency: draft?.currency ?? own.currency,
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

    // Taken now: the artist can go back and open another band before Stripe has
    // answered.
    final repo = ref.read(accountDataRepositoryProvider);
    final bandId = ref.read(appStateProvider).accountId;
    final notifier = ref.read(appStateProvider.notifier);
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
        final draft = _tipPageDraft();
        final jar = await StripeRequests(client).createTipJar(
          currency: draft.currency,
          displayName: draft.displayName,
          thankYouMessage: draft.thankYouMessage,
        );
        try {
          if (!notifier.hasBand(repo, bandId)) throw const BandGone();
          await notifier.connect(repo, bandId, key);
          if (!await notifier.setTipJar(repo, bandId, jar)) {
            throw const BandGone();
          }
        } catch (_) {
          // Unless the band has it, and only its name could not be saved.
          if (repo.readTipJar(bandId)?.paymentLinkId != jar.paymentLinkId) {
            await StripeRequests(client).retireOrphan(jar);
          }
          rethrow;
        }
        if (mounted) _next();
      } else {
        setState(() {
          _error = context.s.t('onboarding.connect.permissions_missing');
        });
      }
    } on BandGone {
      // Deleted meanwhile, and nothing was made for it.
    } catch (e) {
      if (mounted) setState(() => _error = stripeConnectError(context.s, e));
    } finally {
      client.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final kind = ref.watch(artistKindProvider);
    final hasAccount = kind != ArtistKind.noAccount;
    final webhook = kind == ArtistKind.signedIn;
    final connected = _connected;
    final wide = MediaQuery.sizeOf(context).width >= kRailBreakpoint;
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
            StripeCreateKeyCard(
              title: s.t('onboarding.connect.create_key_heading'),
              webhook: webhook,
            ),
            if (wide) ...[
              const SizedBox(height: 14),
              StripePermissionsCard(webhook: webhook),
            ],
            const SizedBox(height: 14),
            if (hasAccount)
              StripeKeyForm(
                title: s.t('onboarding.connect.paste_heading'),
                buttonLabel: s.t('onboarding.connect.verify_button'),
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
                note: s.t(ref.watch(keyInBrowserStorageProvider)
                    ? 'settings.stripe_key.storage_note_web'
                    : 'onboarding.connect.paste_help'),
                controller: _keyController,
                error: _error,
                onChanged: () => setState(() {
                  _error = null;
                  _checks = null;
                }),
                onSubmitted: _verifyAndConnect,
              ),
              // Buttons live below the card — matching the Revolut / MobilePay
              // steps — so the layout reads the same across every method.
              const SizedBox(height: 20),
              LtPrimaryButton(
                label: s.t('onboarding.connect.verify_button'),
                busy: _busy,
                onPressed: _verifyAndConnect,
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
