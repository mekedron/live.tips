import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/relay/relay_client.dart';
import '../../data/repository/account_data_repository.dart'
    show AccountDataRepository, answeredSoon;
import '../../domain/relay_jar.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/provider_terms_warning.dart';
import '../onboarding/relay_setup_screen.dart'
    show parseRelayMethodValue, relayMethodHint;

/// Edits a single connected-mode payment method — Revolut, MobilePay or Monzo
/// — on its own full-page screen (back arrow), mirroring the Stripe key editor.
/// The band's name and currency are set in Account Details, so they don't
/// appear here. The red trash button clears the field and saves, which is how
/// an artist removes a method; clearing the last one disconnects the tip page.
class RelayMethodScreen extends ConsumerStatefulWidget {
  const RelayMethodScreen({super.key, required this.method})
    : assert(method != TipMethod.stripe);

  final TipMethod method;

  @override
  ConsumerState<RelayMethodScreen> createState() => _RelayMethodScreenState();
}

/// The atom this method currently holds on [jar], or null when it's unset.
String? _jarValue(RelayJar? jar, TipMethod method) => switch (method) {
  TipMethod.revolut => (jar?.hasRevolut ?? false) ? jar!.revolutUsername : null,
  TipMethod.mobilepay =>
    (jar?.hasMobilePay ?? false) ? jar!.mobilepayBoxId : null,
  TipMethod.monzo => (jar?.hasMonzo ?? false) ? jar!.monzoUsername : null,
  TipMethod.stripe => null,
};

/// The methods of [page] once [method] has [value]: the others are untouched.
Map<TipMethod, String?> _valuesAfter(
  RelayJar? page,
  TipMethod method,
  String? value,
) => {
  for (final m in TipMethod.relayMethods)
    m: m == method ? value : _jarValue(page, m),
};

bool _noneSet(Map<TipMethod, String?> values) =>
    values.values.every((v) => v == null || v.isEmpty);

/// The server does not let this app take the tip page offline.
class TipPageOutOfReach implements Exception {
  const TipPageOutOfReach();
}

/// Puts [value] on a band's tip page as [method], or takes the method off when
/// it is null. A band without a tip page gets one with the first method, and
/// with [retires] loses it with the last. Returns the text that says what
/// happened, `settings.relay_method.*`.
///
/// The band keeps a page that could not be deleted, because it can still be
/// online. Throws [TipPageOutOfReach] when the server refuses the deletion;
/// with [leavesPage] the band then loses the page all the same.
///
/// [app] and [repo] are the ones the artist was looking at: another band can be
/// open when the artist or the server has answered.
Future<String> changeRelayMethod(
  WidgetRef ref,
  AppState app,
  AccountDataRepository repo, {
  required TipMethod method,
  required String? value,
  required String language,
  bool retires = false,
  bool leavesPage = false,
}) async {
  final notifier = ref.read(appStateProvider.notifier);
  final jar = app.relayJar;
  final client = ref.read(relayClientProvider);
  final message = app.activeAccount?.thankYouMessage ??
      ref.context.s.t('settings.account_details.default_thanks');
  if (jar == null && ref.read(accountsDirectoryProvider).active.isLocal) {
    unawaited(ref.read(recordLocalTermsAcceptanceProvider)(language));
  }
  return ref
      .read(stripeKeyProvider.notifier)
      .changeTipPage(repo, app.accountId, (page, secret, link) async {
    final values = _valuesAfter(page, method, value);
    if (page == null) {
      // Removed on another device meanwhile.
      if (value == null) return 'disconnected_snack';
      // First tip-page method for this band: register a fresh jar. Name,
      // currency and message ride along from what's already configured.
      final result = await client.createJar(
        artistName: StripeKeyController.nameOf(repo, app.accountId),
        currency: link?.currency ?? app.currency,
        message: link?.thankYouMessage ?? message,
        stripeLink: link,
        revolutUsername: values[TipMethod.revolut],
        mobilepayBoxId: values[TipMethod.mobilepay],
        monzoUsername: values[TipMethod.monzo],
        suggestedAmounts:
            repo.readBandSettings(app.accountId).suggestedAmounts,
      );
      if (!await notifier.setRelayJar(
          repo, app.accountId, result.jar, result.secret)) {
        // A page without a band.
        await client.deleteJar(
            jarId: result.jar.jarId, secret: result.secret);
        throw const BandGone();
      }
      return 'created_snack';
    }
    // Only what the artist was asked about: another method can have come.
    if (retires && _noneSet(values)) {
      var online = false;
      try {
        await client.deleteJar(jarId: page.jarId, secret: secret);
      } on RelayApiException catch (e) {
        if (e.code == 'permission-denied') {
          if (!leavesPage) throw const TipPageOutOfReach();
          online = true;
        } else if (!e.isNotFound) {
          rethrow;
        }
      }
      await notifier.clearRelayJar(repo, app.accountId);
      return online ? 'left_online_snack' : 'disconnected_snack';
    }
    // Build the jar explicitly so a cleared method becomes null (copyWith
    // can't null a field), then push the full profile to the relay.
    final updated = RelayJar(
      jarId: page.jarId,
      tipUrl: page.tipUrl,
      artistName: page.artistName,
      currency: page.currency,
      message: page.message,
      revolutUsername: values[TipMethod.revolut],
      mobilepayBoxId: values[TipMethod.mobilepay],
      monzoUsername: values[TipMethod.monzo],
      createdAtMs: page.createdAtMs,
    );
    await client.updateJar(
      jar: updated,
      secret: secret!,
      artistName: page.artistName,
      message: page.message,
      stripeLink: link,
    );
    await answeredSoon(
        notifier.updateRelayJarLocal(repo, app.accountId, updated));
    return value == null ? 'method_removed_snack' : 'method_saved_snack';
  }, followsLink: true);
}

class _RelayMethodScreenState extends ConsumerState<RelayMethodScreen> {
  final _controller = TextEditingController();
  bool _busy = false;
  bool _removing = false;
  String? _error;

  /// The band the field was filled from.
  late final String _bandId;

  /// i18n keys are suffixed with the method's wire name, so one lookup serves
  /// every method — adding one means adding strings, not another branch.
  String get _wire => widget.method.wire;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appStateProvider);
    _bandId = app.accountId;
    _controller.text = _jarValue(app.relayJar, widget.method) ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      setState(() {
        _controller.text = text;
        _error = null;
      });
    }
  }

  /// The field shows what the band has, after a removal that did not happen.
  void _showStored() {
    final app = ref.read(appStateProvider);
    if (app.accountId != _bandId) return;
    _controller.text = _jarValue(app.relayJar, widget.method) ?? '';
  }

  Future<bool> _confirmed({
    required String title,
    required String body,
    required String confirm,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.s.t('settings.relay_method.cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirm),
            ),
          ],
        ),
      ) ??
      false;

  /// Saves the field. An empty one takes the method off, and so does
  /// [removing], whatever the field says.
  Future<void> _save({bool removing = false}) async {
    final s = context.s;
    final methodLabel = widget.method.l10nLabel(context);
    // Taken now: another band can be open when the server has answered.
    final app = ref.read(appStateProvider);
    final repo = ref.read(accountDataRepositoryProvider);
    final jar = app.relayJar;
    if (app.accountId != _bandId) {
      // Deleted on another device while the page was open: what is in the field
      // is not the next band's.
      Navigator.of(context).pop();
      return;
    }

    String? value;
    final raw = removing ? '' : _controller.text.trim();
    if (raw.isNotEmpty) {
      value = parseRelayMethodValue(widget.method, raw);
      if (value == null) {
        setState(
          () => _error = context.s.t(
            'settings.relay_method.error_${_wire}_invalid',
          ),
        );
        return;
      }
    }

    final retires =
        jar != null && _noneSet(_valuesAfter(jar, widget.method, value));

    // Nothing to add for a band with no tip page and an empty field.
    if (jar == null && value == null) {
      Navigator.of(context).pop();
      return;
    }

    // Clearing the last method retires the whole tip page — confirm first.
    if (retires) {
      final ok = await _confirmed(
        title: s.t('settings.relay_method.disconnect_title'),
        body: s.t('settings.relay_method.disconnect_body'),
        confirm: s.t('settings.relay_method.disconnect_confirm'),
      );
      if (!mounted) return;
      if (!ok) {
        _showStored();
        return;
      }
    }

    setState(() {
      _busy = true;
      _removing = removing;
      _error = null;
    });
    try {
      Future<String> change({bool leavesPage = false}) => changeRelayMethod(
        ref,
        app,
        repo,
        method: widget.method,
        value: value,
        language: s.locale.languageCode,
        retires: retires,
        leavesPage: leavesPage,
      );
      String done;
      try {
        done = await change();
      } on TipPageOutOfReach {
        if (!mounted) return;
        final leave = await _confirmed(
          title: s.t('settings.relay_method.left_online_title'),
          body: s.t('settings.relay_method.left_online_body', {
            'method': methodLabel,
          }),
          confirm: s.t('settings.relay_method.left_online_confirm'),
        );
        if (!mounted) return;
        if (!leave) {
          _showStored();
          return;
        }
        done = await change(leavesPage: true);
      }
      _finish(s.t('settings.relay_method.$done', {'method': methodLabel}));
    } on BandGone {
      // Deleted meanwhile, and its page with it.
    } on RelayApiException catch (e) {
      // What the server says is for the log.
      debugPrint('tip page not changed: $e');
      if (mounted) setState(() => _error = s.t('settings.error_server'));
      if (mounted && value == null) _showStored();
    } on RelayNetworkException {
      if (mounted) setState(() => _error = s.t('stripe.error.no_connection'));
      if (mounted && value == null) _showStored();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _removing = false;
        });
      }
    }
  }

  void _finish(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop();
  }

  Widget _pasteButton(LtColors c) => IconButton(
    tooltip: context.s.t('settings.relay_method.paste_tooltip'),
    icon: Icon(Icons.content_paste_rounded, size: 20, color: c.accent),
    onPressed: _pasteFromClipboard,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final jar = ref.watch(appStateProvider).relayJar;
    final currentlySet = _jarValue(jar, widget.method) != null;
    // A pasted share link is shown monospace so a long URL stays readable;
    // Revolut takes a bare handle behind an `@` instead.
    final linkHint = relayMethodHint(widget.method);
    return Scaffold(
      appBar: AppBar(title: Text(widget.method.l10nLabel(context))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                context.s.t('settings.relay_method.intro_$_wire'),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 14,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              LtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FieldLabel(
                      context.s.t('settings.relay_method.label_$_wire'),
                    ),
                    TextField(
                      controller: _controller,
                      autocorrect: false,
                      enableSuggestions: false,
                      style: linkHint == null
                          ? null
                          : const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13.5,
                            ),
                      decoration: InputDecoration(
                        prefixText: linkHint == null ? '@' : null,
                        hintText:
                            linkHint ??
                            context.s.t('settings.relay_method.hint_revolut'),
                        errorText: _error,
                        errorMaxLines: 3,
                        suffixIcon: _pasteButton(c),
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.s.t('settings.relay_method.help_$_wire'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 12,
                        height: 1.4,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ProviderTermsWarning(method: widget.method),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // With no account, the first method creates the tip page and so
              // accepts the terms. A signed-in artist accepted them at sign-in.
              if (jar == null &&
                  ref.watch(accountsDirectoryProvider).active.isLocal) ...[
                const LegalNotice(),
                const SizedBox(height: 14),
              ],
              LtPrimaryButton(
                label: context.s.t('settings.relay_method.save_button'),
                busy: _busy && !_removing,
                onPressed: _busy ? null : _save,
              ),
              if (currentlySet) ...[
                const SizedBox(height: 12),
                LtDangerButton(
                  label: context.s.t('settings.relay_method.remove_button', {
                    'method': widget.method.l10nLabel(context),
                  }),
                  onPressed: _busy ? null : () => _save(removing: true),
                  busy: _removing,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: outfitStyle(13, context.lt.text)),
    );
  }
}
