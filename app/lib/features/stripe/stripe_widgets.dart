import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/external_link.dart';
import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';

/// The pieces every screen about a Stripe key is made of.

/// The last characters of a key, kept on one line.
String stripeHint(String tail) => '…\u2060$tail';

/// "A", "A and B", "A, B and C" in the app's language.
String joinNames(AppLocalizations s, List<String> names) => names.length < 2
    ? names.join()
    : s.t('stripe.list_and', {
        'first': names.take(names.length - 1).join(', '),
        'last': names.last,
      });

String stripeBandName(AppLocalizations s, String name) =>
    name.isEmpty ? s.t('settings.main.this_profile_fallback') : name;

/// The words and the currency for a tip link that has to be created, from what
/// the artist already entered elsewhere.
TipPageDraft tipPageDraft(AppLocalizations s, AppState app) => (
      currency: app.tipJar?.currency ?? app.currency,
      displayName: app.displayName.isEmpty
          ? s.t('settings.stripe_key.default_display_name')
          : app.displayName,
      thankYouMessage: app.tipJar?.thankYouMessage ??
          app.relayJar?.message ??
          app.activeAccount?.thankYouMessage ??
          s.t('settings.stripe_key.default_thanks'),
    );

/// Why [key] cannot be a key for the app, or null. Only a profile without an
/// account may use a full secret key, and only a test one.
String? stripeKeyFormatError(AppLocalizations s, String key,
    {bool allowTestSecret = false}) {
  if (key.isEmpty) return s.t('settings.stripe_key.error_empty');
  if (key.startsWith('pk_')) {
    return s.t('settings.stripe_key.error_publishable');
  }
  if (key.startsWith('sk_live_')) return s.t('settings.stripe_key.error_secret');
  if (!key.startsWith('rk_live_') &&
      !key.startsWith('rk_test_') &&
      !(allowTestSecret && key.startsWith('sk_test_'))) {
    return s.t('settings.stripe_key.error_format');
  }
  // Anything else came along with the copy, and could not even be sent.
  return RegExp(r'^[A-Za-z0-9]+_[a-z]+_[A-Za-z0-9_]+$').hasMatch(key)
      ? null
      : s.t('settings.stripe_key.error_format');
}

/// Where the key is kept on this device.
String stripeKeyNote(AppLocalizations s, WidgetRef ref) =>
    s.t(ref.watch(keyInBrowserStorageProvider)
        ? 'stripe.paste.note_web'
        : 'stripe.paste.note');

/// Why something that needs Stripe did not work, for a screen that has no
/// better words. Never what the error itself says.
String stripeErrorText(AppLocalizations s, Object error) =>
    s.t(switch (stripeProblemOf(error)) {
      StripeProblem.dead => 'stripe.error.invalid',
      StripeProblem.noPermission => 'stripe.no_permission.body',
      StripeProblem.offline => 'stripe.error.no_connection',
      StripeProblem.busy => 'stripe.error.busy',
    });

/// Why a pasted key was not taken. Stripe stands elsewhere in the [newFlow].
String stripeConnectError(AppLocalizations s, Object error,
        {required bool newFlow}) =>
    switch (error) {
      StripeConnectException(:final needsLive?) =>
        '${s.t(newFlow ? 'stripe.error.mode_page' : 'stripe.error.mode')}\n\n'
            '${needsLive ? '${s.t('widgets.lt_ui.status_live')}: rk_live_…' : '${s.t('widgets.lt_ui.status_test')}: rk_test_…'}',
      StripeConnectException(failure: StripeConnectFailure.account)
          when newFlow =>
        s.t('stripe.error.account_page'),
      StripeConnectException(failure: StripeConnectFailure.mode) when newFlow =>
        s.t('stripe.error.mode_page'),
      StripeConnectException(:final failure) =>
        s.t('stripe.error.${failure.name}'),
      _ => s.t(switch (stripeProblemOf(error)) {
          StripeProblem.dead => 'stripe.error.invalid',
          StripeProblem.noPermission => 'stripe.error.permissions',
          StripeProblem.offline => 'stripe.error.offline',
          StripeProblem.busy => 'stripe.error.busy',
        }),
    };

const _body = TextStyle(fontFamily: kFontBody, height: 1.5);

/// The box of a card that wants the artist's attention: the notices on Home
/// and the warnings in Settings and in dialogs.
class StripeNotice extends StatelessWidget {
  const StripeNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.warning = true,
    this.action,
    this.onAction,
    this.link,
    this.onLink,
  });

  final IconData icon;
  final String title;
  final String body;

  /// Yellow; false is the coral of an invitation.
  final bool warning;
  final String? action;
  final VoidCallback? onAction;

  /// Lighter than [action], for a way out beside the dialog's own buttons.
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warning ? kGold.withValues(alpha: 0.12) : c.accentSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warning
              ? kGold.withValues(alpha: 0.45)
              : c.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: warning ? c.warning : c.onAccentSoft),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: outfitStyle(14, c.text, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: _body.copyWith(
                fontSize: 13, height: 1.4, color: c.textSecondary),
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              // The button picks the colour: a disabled one has another.
              child: Text(
                action!,
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          if (link != null) ...[
            const SizedBox(height: 4),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onLink,
              child: Text(link!),
            ),
          ],
        ],
      ),
    );
  }
}

/// What a new key does to the tip link, above the field that takes it.
class StripeReplaceWarning extends StatelessWidget {
  const StripeReplaceWarning(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: c.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: _body.copyWith(fontSize: 13, height: 1.4, color: c.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// How to create the key: three lines, the button to Stripe's form, and help.
class StripeCreateKeyCard extends ConsumerWidget {
  const StripeCreateKeyCard({
    super.key,
    required this.webhook,
    this.lastStep,
    this.prominent = false,
    this.onOpened,
  });

  /// Whether the key has to be able to create the webhook too.
  final bool webhook;

  /// The third line; copying and pasting it below when null.
  final String? lastStep;

  /// The form is what this page is about, so its button is the main one.
  final bool prominent;
  final VoidCallback? onOpened;

  void _open(WidgetRef ref) {
    // Saved before Stripe's page takes over. Not awaited: a browser opens a page
    // only right at the tap.
    unawaited(ref.read(stripeKeyProvider.notifier).goesForKey());
    openExternal(createKeyUrl(webhook: webhook));
    onOpened?.call();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final label = s.t('settings.stripe_key.open_form');
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.t('stripe.create.title'),
              style: outfitStyle(16, c.text, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            s.t('settings.stripe_key.create_key_subtitle'),
            style: _body.copyWith(fontSize: 13, color: c.textSecondary),
          ),
          const SizedBox(height: 14),
          _NumberedLine(1, s.t('settings.stripe_key.step1')),
          const SizedBox(height: 10),
          _NumberedLine(2, s.t('settings.stripe_key.step2')),
          const SizedBox(height: 10),
          _NumberedLine(3, lastStep ?? s.t('settings.stripe_key.step3')),
          const SizedBox(height: 16),
          prominent
              ? LtPrimaryButton(
                  label: label,
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => _open(ref),
                )
              : FilledButton.tonalIcon(
                  onPressed: () => _open(ref),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(label),
                ),
          const SizedBox(height: 6),
          StripeHelpLink(webhook: webhook),
        ],
      ),
    );
  }
}

/// "Questions about the key?", wherever the artist is about to need one.
class StripeHelpLink extends StatelessWidget {
  const StripeHelpLink({super.key, required this.webhook});

  final bool webhook;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => showStripeKeyHelp(context, webhook: webhook),
        child: Text(context.s.t('stripe.help.link')),
      );
}

/// What the key can do, where it is kept and how to stop.
void showStripeKeyHelp(BuildContext context, {required bool webhook}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: _KeyHelp(webhook: webhook),
      ),
    ),
  );
}

/// What an artist may ask about the key while creating it.
class _KeyHelp extends ConsumerWidget {
  const _KeyHelp({required this.webhook});

  final bool webhook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final text = _body.copyWith(fontSize: 13, color: c.textSecondary);
    Widget title(String id) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Text(s.t(id),
              style: outfitStyle(14, c.text, weight: FontWeight.w700)),
        );
    Widget line(String id) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 16, child: Text('•', style: text)),
            Expanded(child: Text(s.t(id), style: text)),
          ],
        );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      children: [
        Text(s.t('stripe.help.title'),
            style: outfitStyle(18, c.text, weight: FontWeight.w700)),
        title('stripe.help.stuck_title'),
        line('stripe.help.stuck_account'),
        line('stripe.help.stuck_code'),
        line('stripe.help.stuck_form'),
        line('stripe.help.stuck_lost'),
        title('stripe.help.can_title'),
        line('stripe.help.can_read'),
        line('stripe.help.can_links'),
        if (webhook) line('stripe.help.can_reports'),
        title('stripe.help.cannot_title'),
        Text(s.t('stripe.help.cannot'), style: text),
        title('stripe.help.kept_title'),
        Text(stripeKeyNote(s, ref), style: text),
        title('stripe.help.stop_title'),
        Text(s.t(ref.watch(newFlowProvider)
                ? 'stripe.help.stop_page'
                : 'stripe.help.stop'), style: text),
      ],
    );
  }
}

class _NumberedLine extends StatelessWidget {
  const _NumberedLine(this.number, this.text);

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LtStepNumber(number, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 14,
              color: context.lt.text,
            ),
          ),
        ),
      ],
    );
  }
}

/// The permissions the pasted key lacks, by the names on Stripe's form. Empty
/// when it has them all.
class StripeCheckList extends StatelessWidget {
  const StripeCheckList(this.result, {super.key});

  final KeyCheckResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final missing = [
      for (final check in result.checks)
        if (!check.ok) check.label,
    ];
    if (missing.isEmpty) return const SizedBox.shrink();
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.s.t('stripe.check.missing'),
            style: _body.copyWith(fontSize: 12, color: c.textMuted),
          ),
          for (final label in missing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.close_rounded, size: 18, color: c.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 14,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The card the key is pasted into, with where it goes and what is wrong with
/// it.
class StripeKeyFieldCard extends StatelessWidget {
  const StripeKeyFieldCard({
    super.key,
    required this.title,
    required this.note,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    this.error,
    this.enabled = true,
  });

  final String title;
  final String note;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;
  final String? error;
  final bool enabled;

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    controller.text = text;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final key = controller.text.trim();
    final isTest = key.startsWith('rk_test_') || key.startsWith('sk_test_');
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: outfitStyle(16, c.text, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            enabled: enabled,
            // Not on the screen for whoever stands beside, and never a
            // password for the browser to save.
            obscureText: true,
            autofillHints: null,
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
            decoration: InputDecoration(
              hintText: 'rk_live_…',
              // The words stand below the note; this only colours the field.
              error: error == null ? null : const SizedBox.shrink(),
              suffixIcon: IconButton(
                tooltip: s.t('settings.stripe_key.paste_tooltip'),
                icon: Icon(
                  Icons.content_paste_rounded,
                  size: 20,
                  color: c.accent,
                ),
                onPressed: enabled ? _paste : null,
              ),
            ),
            onChanged: (_) => onChanged(),
            onSubmitted: (_) => onSubmitted(),
          ),
          const SizedBox(height: 8),
          Text(note, style: _body.copyWith(fontSize: 12, color: c.textMuted)),
          if (isTest) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: LtPill(
                label: s.t('settings.stripe_key.test_key_pill'),
                icon: Icons.science_rounded,
                soft: false,
              ),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(
              error!,
              style:
                  _body.copyWith(fontSize: 13, height: 1.45, color: c.danger),
            ),
          ],
        ],
      ),
    );
  }
}

/// A button that opens a page of the artist's Stripe dashboard.
class StripeDashboardButton extends StatelessWidget {
  const StripeDashboardButton(
      {super.key, required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => openExternal(url),
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          label: Text(label),
        ),
      );
}

/// A page of 560 pixels at most, as wide as the other payment editors.
class StripePage extends StatelessWidget {
  const StripePage(
      {super.key, required this.children, this.bottom = const []});

  final List<Widget> children;

  /// At the end of the page, and never above the end of the screen.
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: bottom.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: children,
                )
              : LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          minHeight: math.max(0, box.maxHeight - 32)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final part in [children, bottom])
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: part,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      );
}

/// For a band with a key and no tip link, after the artist left the setup: it
/// opens again in place of the app's first page.
class StripeFinishSetupButton extends ConsumerWidget {
  const StripeFinishSetupButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: LtPrimaryButton(
          label: context.s.t('setup.create_button'),
          onPressed: () {
            unawaited(ref
                .read(appStateProvider.notifier)
                .leaveStripeSetup(left: false));
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      );
}
