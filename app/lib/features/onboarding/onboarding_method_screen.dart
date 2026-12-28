import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/auth_providers.dart';
import '../../state/onboarding_draft.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/provider_terms_warning.dart';
import '../first_start/way_value.dart' show isForeignBox;
import 'onboarding_flow.dart';
import 'relay_setup_screen.dart'
    show parseRelayMethodValue, relayMethodHint;

/// One onboarding step for a relay method — Revolut, MobilePay or Monzo. The
/// value is stashed in the draft (no jar is created yet; the final screen
/// registers one tip page from every method at once). "Save" validates and
/// advances; "Skip" advances without setting the method, so a mis-tap on the
/// method picker is painless.
class OnboardingMethodScreen extends ConsumerStatefulWidget {
  const OnboardingMethodScreen({super.key, required this.method})
    : assert(method != TipMethod.stripe);

  final TipMethod method;

  @override
  ConsumerState<OnboardingMethodScreen> createState() =>
      _OnboardingMethodScreenState();
}

/// This method's value in the draft, and the draft with it set — the only two
/// places the per-method field name is spelled out.
String? _draftValue(OnboardingDraft? draft, TipMethod method) =>
    switch (method) {
      TipMethod.revolut => draft?.revolutUsername,
      TipMethod.mobilepay => draft?.mobilepayBoxId,
      TipMethod.monzo => draft?.monzoUsername,
      TipMethod.stripe => null,
    };

OnboardingDraft _withValue(
  OnboardingDraft draft,
  TipMethod method,
  String value,
) => switch (method) {
  TipMethod.revolut => draft.copyWith(revolutUsername: value),
  TipMethod.mobilepay => draft.copyWith(mobilepayBoxId: value),
  TipMethod.monzo => draft.copyWith(monzoUsername: value),
  TipMethod.stripe => draft,
};

class _OnboardingMethodScreenState
    extends ConsumerState<OnboardingMethodScreen> {
  final _controller = TextEditingController();
  String? _error;

  /// i18n keys are suffixed with the method's wire name — see [RelayMethodScreen].
  String get _wire => widget.method.wire;

  @override
  void initState() {
    super.initState();
    _controller.text =
        _draftValue(ref.read(onboardingDraftProvider), widget.method) ?? '';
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

  void _skip() {
    // Leave this method unset in the draft, then move on.
    ref
        .read(onboardingDraftProvider.notifier)
        .update((d) => _withValue(d, widget.method, ''));
    pushOnboardingStep(context, ref, after: widget.method);
  }

  void _save() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      _skip();
      return;
    }

    if (isForeignBox(widget.method, raw)) {
      setState(
          () => _error = context.s.t('start.field.mobilepay_error_country'));
      return;
    }

    // No currency gate: a Box collects EUR and Monzo GBP whatever the band's
    // currency is, and the tip is recorded in the currency it was paid in.
    final value = parseRelayMethodValue(widget.method, raw);
    if (value == null) {
      setState(() => _error = context.s.t('onboarding.method.${_wire}_invalid'));
      return;
    }
    ref
        .read(onboardingDraftProvider.notifier)
        .update((d) => _withValue(d, widget.method, value));
    if (ref.read(accountsDirectoryProvider).active.isLocal) {
      unawaited(ref.read(recordLocalTermsAcceptanceProvider)(
        context.s.locale.languageCode,
      ));
    }
    pushOnboardingStep(context, ref, after: widget.method);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final linkHint = relayMethodHint(widget.method);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.method.l10nLabel(context)),
        actions: [
          OnboardingProgress(
            step: OnboardingStep.method,
            method: widget.method,
            pillOnly: true,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              OnboardingProgress(
                step: OnboardingStep.method,
                method: widget.method,
              ),
              const SizedBox(height: 16),
              Text(
                context.s.t('onboarding.method.intro_$_wire'),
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
                    _FieldLabel(context.s.t('onboarding.method.${_wire}_label')),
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
                            context.s.t('onboarding.method.revolut_hint'),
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
                      context.s.t('onboarding.method.${_wire}_help'),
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
              // With no account, saving a handle is what creates the tip page
              // and so accepts the terms. A signed-in artist accepted them at
              // sign-in.
              if (ref.watch(accountsDirectoryProvider).active.isLocal) ...[
                const LegalNotice(),
                const SizedBox(height: 14),
              ],
              LtPrimaryButton(
                label: context.s.t('onboarding.method.save'),
                onPressed: _save,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _skip,
                child: Text(
                  context.s.t('onboarding.method.skip'),
                  style: outfitStyle(14, c.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pasteButton(LtColors c) => IconButton(
    tooltip: context.s.t('onboarding.method.paste_tooltip'),
    icon: Icon(Icons.content_paste_rounded, size: 20, color: c.accent),
    onPressed: _pasteFromClipboard,
  );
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
