import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../account/signed_out.dart';
import '../account/signed_out_dialog.dart';
import '../first_start/start_widgets.dart';
import '../stripe/card_tips.dart';
import '../stripe/new_key_button.dart';
import '../stripe/stripe_settings_view.dart';
import '../stripe/stripe_widgets.dart';

/// Connects or replaces the Stripe restricted key for the active band, from
/// Settings. It's deliberately minimal: the name, currency and thank-you
/// message already live in Account details, so this screen only takes the
/// key. Saving verifies it and builds the tip jar (Product + Price + Payment
/// Link) in that account — reusing the band's details — so a first connect, a
/// rotated key, or a moved account all end with a working link. No QR here:
/// the artist lands back on Settings with a green "connected" dot. Full-page
/// with a back arrow, mirroring the Revolut / MobilePay editors.
///
/// A band of an account has a server and other devices to think of:
/// [StripeSettingsView].
class StripeKeyScreen extends ConsumerWidget {
  const StripeKeyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SignedInOnly(
        title: context.s.t('settings.stripe_key.title'),
        child: ref.watch(artistKindProvider) == ArtistKind.noAccount
            ? const _LocalStripeKeyScreen()
            : const StripeSettingsView(),
      );
}

class _LocalStripeKeyScreen extends ConsumerStatefulWidget {
  const _LocalStripeKeyScreen();

  @override
  ConsumerState<_LocalStripeKeyScreen> createState() =>
      _LocalStripeKeyScreenState();
}

class _LocalStripeKeyScreenState extends ConsumerState<_LocalStripeKeyScreen> {
  final _keyController = TextEditingController();
  final _task = PageTask();
  bool _busy = false;
  bool _removing = false;
  String? _error;
  KeyCheckResult? _checks;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _keyController.text.trim();
    final formatError =
        stripeKeyFormatError(context.s, key, allowTestSecret: true);
    setState(() {
      _error = formatError;
      _checks = null;
    });
    if (formatError != null) return;
    // An account whose sign-in has ended is served by this page, too, and could
    // not keep the new link.
    if (!await ensureSignedIn(context, ref) || !mounted) return;

    // Taken now: the artist can leave this page and open another band before
    // Stripe has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    final keys = ref.read(stripeKeyProvider.notifier);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final bandId = app.accountId;
    final replacing = app.hasStripe;
    StripeLeavingAttempt? attempt;

    setState(() => _busy = true);
    final probe =
        StripeClient(key, httpClient: ref.read(stripeHttpClientProvider)());
    try {
      final result = await StripeRequests(probe).checkKeyPermissions();
      if (!mounted) return;
      setState(() => _checks = result);
      if (!result.allOk) {
        setState(
          () => _error = context.s.t('stripe.error.permissions'),
        );
        return;
      }

      attempt = await keys.connectWithoutAccount(
          StripeRequests(probe), repo, bandId, key,
          draft: tipPageDraft(context.s, app));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !replacing
                  ? context.s.t('settings.stripe_key.connected_snack')
                  : context.s.t('settings.stripe_key.replaced_snack'),
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } on BandGone {
      // Deleted meanwhile, and nothing was made for it.
    } catch (e) {
      if (mounted) {
        setState(() => _error = stripeConnectError(
            context.s, e, newFlow: ref.read(newFlowProvider)));
      }
    } finally {
      probe.close();
      if (mounted) setState(() => _busy = false);
      // After the page has closed: this opens the list.
      if (attempt != null) await leftovers.unclear(attempt, ask: false);
    }
  }

  /// Forgets the Stripe key + tip jar for this band, whatever Stripe says. The
  /// links go off first, and leave the connected-mode fan page (best effort).
  /// Those the account's copy uses stay.
  /// Those that could not be switched off are listed for the artist
  /// ([StripeLeftoversNotifier]). The Stripe account itself is untouched.
  Future<void> _disconnect() async {
    // The account would keep it.
    if (!await ensureSignedIn(context, ref) || !mounted) return;
    final app = ref.read(appStateProvider);
    setState(() => _busy = true);
    final keeper = ref.read(profileSaveProvider.notifier);
    final (:copy, :unsure, :gone) =
        await keeper.copyOfEarlierMove(app.accountId);
    if (!mounted) return;
    setState(() => _busy = false);
    final name = app.displayName.isEmpty
        ? context.s.t('settings.main.this_profile_fallback')
        : app.displayName;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.s.t('settings.stripe_key.disconnect_title')),
        // That the account keeps its link is said only when our server has just
        // confirmed the copy there.
        content: Text(switch (copy) {
          AccountCopy.none =>
            context.s.t('settings.stripe_key.disconnect_body'),
          AccountCopy.unknown => context.s.t(
              'settings.stripe_key.disconnect_body_not_checked',
              {'name': name}),
          _ => context.s.t('settings.stripe_key.disconnect_body_in_account'),
        }),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.s.t('settings.stripe_key.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.s.t('settings.stripe_key.disconnect_confirm')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Taken now: the artist can leave this page and open another band before
    // Stripe has answered.
    final repo = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final keys = ref.read(stripeKeyProvider.notifier);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    StripeLeavingAttempt? attempt;

    setState(() {
      _busy = true;
      _removing = true;
      _error = null;
    });
    try {
      await keeper.forgetCopies(app.accountId, gone);
      // The links go off while there is still a key to do it with.
      final cleanUp = await keys.cleanUpFor(app.accountId, unsure: unsure);
      if (!cleanUp.all.isEmpty) {
        attempt = await leftovers.begin(StripeLeaving.disconnect, [cleanUp]);
        await keys.leavePage(repo, app.accountId,
            gone: cleanUp.linkIds, using: cleanUp.requests);
        await leftovers.narrow(attempt, await cleanUp.runAfterwards());
      } else {
        // Nothing at Stripe, or the account's copy uses all of it.
        cleanUp.requests?.close();
      }
      await notifier.disconnectStripe(repo, app.accountId);
      // Drop the card button and the song links from the connected-mode fan
      // page.
      await keys.followTipLink(repo, app.accountId, gone: cleanUp.linkIds);
      if (attempt != null) await leftovers.confirm(attempt);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.s.t('settings.stripe_key.disconnected_snack'),
            ),
          ),
        );
        Navigator.of(context).pop();
      }
      // After the page has closed: this opens the list.
      if (attempt != null) await leftovers.unclear(attempt, ask: false);
    } catch (_) {
      if (attempt != null) await leftovers.unclear(attempt, ask: false);
      if (mounted) {
        setState(() => _error = context.s.t('stripe.disconnect_failed'));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _removing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appStateProvider);
    final connected = app.hasStripe;
    final newFlow = ref.watch(newFlowProvider);
    final s = context.s;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.stripe_key.title'))),
      body: StripePage(
        children: [
          if (connected && newFlow && CardTips.of(app) != CardTips.arrive) ...[
            Text(
              s.t(CardTips.of(app).title),
              style:
                  outfitStyle(20, context.lt.text, weight: FontWeight.w700),
            ),
            StartLead(s.t('start.key.missing')),
          ] else
            Text(
              s.t(connected && newFlow
                  ? 'settings.stripe_key.intro'
                  : connected
                  ? 'settings.stripe_key.intro_connected'
                  : 'settings.stripe_key.intro_new'),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 14,
                height: 1.5,
                color: context.lt.textSecondary,
              ),
            ),
          const SizedBox(height: 20),
          if (connected) ...[
            LtRowGroup(
              children: [
                LtRow(
                  icon: Icons.key_rounded,
                  title: app.maskedStripeKey,
                  subtitle: s.t('settings.stripe_key.key_row_subtitle'),
                  trailing: StatusPill(
                    status:
                        app.isTestMode ? LtKeyStatus.test : LtKeyStatus.live,
                    compact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (app.stripeNeedsJar) const StripeFinishSetupButton(),
            if (!newFlow) ...[
              StripeReplaceWarning(s.t('settings.stripe_key.replace_warning')),
              const SizedBox(height: 14),
            ],
          ],
          if (newFlow)
            NewKeyButton(enabled: !_busy)
          else ...[
            const StripeCreateKeyCard(webhook: false),
            const SizedBox(height: 14),
            StripeKeyFieldCard(
              title: s.t(connected
                  ? 'settings.stripe_key.paste_title_connected'
                  : 'settings.stripe_key.paste_title_new'),
              note: stripeKeyNote(s, ref),
              controller: _keyController,
              error: _error,
              onChanged: () => setState(() {
                _error = null;
                _checks = null;
              }),
              onSubmitted: () => _task.run(context, _save),
            ),
            // Button lives below the card — matching the Revolut / MobilePay
            // editors and the onboarding connect step — so the layout reads
            // the same across every method.
            const SizedBox(height: 20),
            LtPrimaryButton(
              label: s.t(connected
                  ? 'settings.stripe_key.verify_update'
                  : 'settings.stripe_key.verify_connect'),
              busy: _busy && !_removing,
              onPressed: _busy ? null : () => _task.run(context, _save),
            ),
          ],
          if (connected) ...[
            const SizedBox(height: 12),
            LtDangerButton(
              label: s.t('settings.stripe_key.disconnect_button'),
              onPressed:
                  _busy ? null : () => _task.run(context, _disconnect),
              busy: _removing,
            ),
          ],
          // The old flow shows it below the field.
          if (newFlow && _error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13,
                height: 1.45,
                color: context.lt.danger,
              ),
            ),
          ],
          if (_checks != null) ...[
            const SizedBox(height: 14),
            StripeCheckList(_checks!),
          ],
        ],
      ),
    );
  }
}
