import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/external_link.dart';
import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../domain/app_settings.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/terms_notice.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out_dialog.dart';
import 'stripe_widgets.dart';

/// Takes the key of an account's band, checks and connects it. On an error it
/// stays, with the field filled.
class StripeKeyForm extends ConsumerStatefulWidget {
  const StripeKeyForm({
    super.key,
    required this.title,
    required this.buttonLabel,
    required this.onConnected,
    this.onBusy,
    this.onCreate,
    this.mayChangeAccount = false,
    this.draft,
    this.busyElsewhere = false,
  });

  final String title;
  final String buttonLabel;
  final void Function(StripeConnectResult result, String key) onConnected;

  /// The form is about to connect, or is done with it. The page around must
  /// keep the form in place in between.
  final ValueChanged<bool>? onBusy;

  /// Leads to the step that creates a key. Without it there is no such link.
  final VoidCallback? onCreate;

  /// The key of another Stripe account is offered as a change of the account.
  /// Otherwise it is refused.
  final bool mayChangeAccount;

  /// What a new tip link says; from the band's details when null.
  final TipPageDraft? draft;
  final bool busyElsewhere;

  @override
  ConsumerState<StripeKeyForm> createState() => _StripeKeyFormState();
}

class _StripeKeyFormState extends ConsumerState<StripeKeyForm> {
  final _key = TextEditingController();
  late final StripeKeyController _keys;
  bool _busy = false;
  String? _error;
  KeyCheckResult? _checks;

  /// The server has no acceptance, whatever the app knows about it.
  bool _termsMissing = false;

  @override
  void initState() {
    super.initState();
    _keys = ref.read(stripeKeyProvider.notifier)..keyPageOpened();
  }

  @override
  void dispose() {
    _keys.keyPageClosed();
    _key.dispose();
    super.dispose();
  }

  /// [acceptsTerms]: the acceptance line was on screen beside the button that
  /// was pressed.
  Future<void> _connect({
    bool changeAccount = false,
    bool acceptsTerms = false,
  }) async {
    if (_busy || widget.busyElsewhere) return;
    final s = context.s;
    final key = _key.text.trim();
    final formatError = stripeKeyFormatError(s, key);
    setState(() {
      _error = formatError;
      _checks = null;
    });
    if (formatError != null) return;

    final bandId = ref.read(appStateProvider).accountId;
    setState(() => _busy = true);
    widget.onBusy?.call(true);
    var ask = false;
    try {
      // The account could not keep the new link.
      if (!await ensureSignedIn(context, ref, asks: true) || !mounted) return;
      if (ref.read(appStateProvider).accountId != bandId) return;
      final result = await ref.read(stripeKeyProvider.notifier).connect(
            key,
            draft: widget.draft ?? tipPageDraft(s, ref.read(appStateProvider)),
            changeAccount: changeAccount,
            termsLanguage: acceptsTerms ? s.locale.languageCode : null,
          );
      _termsMissing = false;
      if (mounted) widget.onConnected(result, key);
      return;
    } on StripeConnectException catch (e) {
      if (!mounted) return;
      ask = widget.mayChangeAccount &&
          (e.failure == StripeConnectFailure.account ||
              e.failure == StripeConnectFailure.mode);
      setState(() {
        if (e.failure == StripeConnectFailure.terms) _termsMissing = true;
        _checks = e.checks;
        _error = ask ? null : stripeConnectError(s, e,
            newFlow: ref.read(newFlowProvider));
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = stripeConnectError(s, e,
            newFlow: ref.read(newFlowProvider)));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onBusy?.call(false);
      }
    }
    if (ask && mounted && await confirmStripeChange(
            context, ref.read(appStateProvider)) && mounted) {
      await _connect(changeAccount: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final checks = _checks;
    // Whether the button also accepts the terms. Only a key that comes with a
    // webhook needs that, and only until the artist has accepted.
    final accepted = ref.watch(termsAcceptedProvider).value;
    final acceptsTerms =
        ref.watch(artistKindProvider) == ArtistKind.signedIn &&
            (accepted == false || _termsMissing);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StripeKeyFieldCard(
          title: widget.title,
          note: stripeKeyNote(s, ref),
          controller: _key,
          error: _error,
          enabled: !_busy,
          onChanged: () => setState(() {
            _error = null;
            _checks = null;
          }),
          // The keyboard can cover the line, so its key accepts nothing.
          onSubmitted: acceptsTerms ? () {} : _connect,
        ),
        const SizedBox(height: 14),
        if (acceptsTerms) ...[
          const LegalNotice(),
          const SizedBox(height: 14),
        ],
        LtPrimaryButton(
          label: widget.buttonLabel,
          busy: _busy,
          onPressed: widget.busyElsewhere
              ? null
              : () => _connect(acceptsTerms: acceptsTerms),
        ),
        const SizedBox(height: 6),
        if (_busy)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              s.t('stripe.paste.checking'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 13,
                color: context.lt.textSecondary,
              ),
            ),
          )
        else ...[
          // A key without a permission is replaced by a new one, also where
          // the form otherwise has no such link.
          if (widget.onCreate != null || checks != null)
            TextButton(
              onPressed: () {
                // Saved before Stripe's page takes over. Not awaited: a browser
                // opens a page only right at the tap.
                unawaited(_keys.goesForKey());
                if (widget.onCreate case final create?) return create();
                openExternal(createKeyUrl(
                    webhook:
                        ref.read(artistKindProvider) != ArtistKind.guest));
              },
              child: Text(s.t('stripe.paste.create')),
            ),
          // Elsewhere the card that says how to create a key has it.
          if (widget.onCreate != null)
            StripeHelpLink(
                webhook: ref.watch(artistKindProvider) != ArtistKind.guest),
        ],
        if (checks != null) ...[
          const SizedBox(height: 8),
          StripeCheckList(checks),
        ],
      ],
    );
  }
}

/// Asks before the open band goes to another Stripe account (5h).
Future<bool> confirmStripeChange(BuildContext context, AppState app) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            final s = context.s;
            return AlertDialog(
              constraints: const BoxConstraints(maxWidth: 440),
              scrollable: true,
              title: Text(s.t('stripe.change.title')),
              content: Text([
                s.t('stripe.change.body',
                    {'band': stripeBandName(s, app.displayName)}),
                // With the page for cards switched off it would be read as the
                // code on Home, and that one changes.
                if (app.hasRelay &&
                    !(app.hasCardOnlyPage &&
                        app.band.qrMode == QrMode.stripe))
                  s.t('stripe.change.page_stays'),
              ].join(' ')),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(s.t('common.cancel')),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(s.t('stripe.change.confirm')),
                ),
              ],
            );
          },
        ) ??
        false;
  }
