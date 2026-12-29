import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/stripe/stripe_clean_up.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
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
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(artistKindProvider) == ArtistKind.noAccount
          ? const _LocalStripeKeyScreen()
          : const StripeSettingsView();
}

class _LocalStripeKeyScreen extends ConsumerStatefulWidget {
  const _LocalStripeKeyScreen();

  @override
  ConsumerState<_LocalStripeKeyScreen> createState() =>
      _LocalStripeKeyScreenState();
}

class _LocalStripeKeyScreenState extends ConsumerState<_LocalStripeKeyScreen> {
  final _keyController = TextEditingController();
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

    // Taken now: the artist can leave this page and open another band before
    // Stripe has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    final notifier = ref.read(appStateProvider.notifier);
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

      // The band's links stay in use when the new key is of the same Stripe
      // account, except the tip link. Otherwise all of them go.
      final jarNow = repo.readTipJar(bandId);
      final oldLink =
          jarNow == null || jarNow.isDemo ? null : jarNow.paymentLinkId;
      final draft = tipPageDraft(context.s, app);
      final leaves =
          oldLink != null && !await StripeRequests(probe).linkVisible(oldLink);

      // Build the link with the new key BEFORE mutating any state — a failure
      // here leaves the band exactly as it was. Details come from what's
      // already configured (Account details), never re-asked here.
      final jar = await StripeRequests(probe).createTipJar(
        currency: draft.currency,
        displayName: draft.displayName,
        thankYouMessage: draft.thankYouMessage,
      );
      final songLinks = [
        ...repo.readBandSettings(bandId).songRequests.stripeLinkTargets.keys,
      ];
      final StripeCleanUp? old;
      try {
        if (!notifier.hasBand(repo, bandId)) throw const BandGone();
        // Only the old key can switch the links of its account off. What may
        // stay on is saved before the new one takes its place.
        old = leaves ? await keys.cleanUpFor(bandId, data: repo) : null;
        if (old != null && !old.all.isEmpty) {
          attempt = await leftovers.begin(StripeLeaving.disconnect, [old],
              changesAccount: true);
        } else if (oldLink != null && !leaves) {
          await keys.replacesTipLink(bandId, oldLink);
        }
        await notifier.connect(repo, bandId, key);
        if (!await notifier.setTipJar(repo, bandId, jar)) {
          throw const BandGone();
        }
      } catch (e) {
        // Unless the band has it, and only its name could not be saved.
        if (repo.readTipJar(bandId)?.paymentLinkId != jar.paymentLinkId) {
          await StripeRequests(probe).retireOrphan(jar);
          // The deletion of the band has a list of its own.
          if (attempt != null && e is! BandGone) {
            await leftovers.refused(attempt, ask: false);
          }
        }
        rethrow;
      }

      // Re-point the connected-mode tip page's card button at the new link,
      // before the old one goes.
      final shown = await keys.followTipLink(repo, bandId,
          gone: leaves ? songLinks : const []);

      // While the page may show the old links they stay on. The list follows
      // once it has the new ones ([StripeLeftoversNotifier.show]).
      if (attempt != null && shown) {
        await leftovers.narrow(attempt, await old!.runAfterwards());
        await leftovers.confirm(attempt);
      } else {
        old?.requests?.close();
      }
      if (leaves && attempt == null && shown && app.apiKey != null) {
        // An account has the band, too, and may use the same links: best
        // effort for the tip link, and no list.
        final oldClient = StripeClient(app.apiKey!,
            httpClient: ref.read(stripeHttpClientProvider)());
        try {
          await StripeRequests(oldClient).deactivatePaymentLink(oldLink);
        } catch (_) {
        } finally {
          oldClient.close();
        }
      }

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
      if (mounted) setState(() => _error = stripeConnectError(context.s, e));
    } finally {
      probe.close();
      if (mounted) setState(() => _busy = false);
      // After the page has closed: this opens the list.
      if (attempt != null) await leftovers.unclear(attempt, ask: false);
    }
  }

  /// Forgets the Stripe key + tip jar for this band, whatever Stripe says. The
  /// links go off first, and leave the connected-mode fan page (best effort).
  /// Those that could not be switched off are listed for the artist
  /// ([StripeLeftoversNotifier]). The Stripe account itself is untouched.
  Future<void> _disconnect() async {
    final app = ref.read(appStateProvider);

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.s.t('settings.stripe_key.disconnect_title')),
        content: Text(context.s.t('settings.stripe_key.disconnect_body')),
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
      // The links go off while there is still a key to do it with.
      final requests = ref.read(stripeRequestsProvider);
      final cleanUp = await keys.cleanUpFor(app.accountId);
      if (!cleanUp.all.isEmpty) {
        attempt = await leftovers.begin(StripeLeaving.disconnect, [cleanUp]);
        await leftovers.narrow(attempt, await cleanUp.runAfterwards());
      } else {
        // An account has the band, too, and may use the same links: best
        // effort, and no list.
        cleanUp.requests?.close();
        await _switchOff(requests, app);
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

  static Future<void> _switchOff(StripeRequests? requests, AppState app) async {
    final jar = app.tipJar;
    if (jar != null && !jar.isDemo) {
      try {
        await requests?.deactivatePaymentLink(jar.paymentLinkId);
      } catch (_) {}
    }
    for (final link in app.band.songRequests.stripeLinkTargets.keys) {
      try {
        await requests?.deactivateSongLink(link);
      } catch (e) {
        // One wait without a network is enough.
        if (stripeProblemOf(e) == StripeProblem.offline) break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appStateProvider);
    final connected = app.hasStripe;
    final s = context.s;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.stripe_key.title'))),
      body: StripePage(
        children: [
          Text(
            s.t(connected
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
            StripeReplaceWarning(s.t('settings.stripe_key.replace_warning')),
            const SizedBox(height: 14),
          ],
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
            onSubmitted: _save,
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
            onPressed: _busy ? null : _save,
          ),
          if (connected) ...[
            const SizedBox(height: 12),
            LtDangerButton(
              label: s.t('settings.stripe_key.disconnect_button'),
              onPressed: _busy ? null : _disconnect,
              busy: _removing,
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
