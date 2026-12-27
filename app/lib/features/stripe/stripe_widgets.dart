import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/external_link.dart';
import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/qr_card.dart';
import '../onboarding/key_guide_screen.dart';
import '../shell/app_shell.dart' show kRailBreakpoint;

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

/// Why something that needs Stripe did not work, for a screen that has no
/// better words. Never what the error itself says.
String stripeErrorText(AppLocalizations s, Object error) =>
    s.t(switch (stripeProblemOf(error)) {
      StripeProblem.dead => 'stripe.error.invalid',
      StripeProblem.noPermission => 'stripe.no_permission.body',
      StripeProblem.offline => 'stripe.error.no_connection',
      StripeProblem.busy => 'stripe.error.busy',
    });

/// Why a pasted key was not taken.
String stripeConnectError(AppLocalizations s, Object error) => switch (error) {
      StripeConnectException(:final needsLive?) =>
        '${s.t('stripe.error.mode')}\n\n'
            '${needsLive ? '${s.t('widgets.lt_ui.status_live')}: rk_live_…' : '${s.t('widgets.lt_ui.status_test')}: rk_test_…'}',
      StripeConnectException(:final failure) =>
        s.t('stripe.error.${failure.name}'),
      _ => s.t(switch (stripeProblemOf(error)) {
          StripeProblem.dead => 'stripe.error.invalid',
          StripeProblem.noPermission =>
            'settings.stripe_key.error_permissions',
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
class StripeCreateKeyCard extends StatelessWidget {
  const StripeCreateKeyCard({
    super.key,
    required this.title,
    required this.webhook,
    this.lastStep,
    this.prominent = false,
    this.onOpened,
  });

  final String title;

  /// Whether the key has to be able to create the webhook too.
  final bool webhook;

  /// The third line; copying and pasting it below when null.
  final String? lastStep;

  /// The form is what this page is about, so its button is the main one.
  final bool prominent;
  final VoidCallback? onOpened;

  void _open() {
    openExternal(createKeyUrl(webhook: webhook));
    onOpened?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    // On a phone the permissions live behind a "?" so what comes next is not
    // buried below the fold.
    final wide = MediaQuery.sizeOf(context).width >= kRailBreakpoint;
    final label = s.t('settings.stripe_key.open_form');
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: outfitStyle(16, c.text, weight: FontWeight.w700)),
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
          Row(
            children: [
              Expanded(
                child: prominent
                    ? LtPrimaryButton(
                        label: label,
                        icon: Icons.open_in_new_rounded,
                        onPressed: _open,
                      )
                    : FilledButton.tonalIcon(
                        onPressed: _open,
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(label),
                      ),
              ),
              if (!wide || prominent) ...[
                const SizedBox(width: 8),
                LtIconCircleButton(
                  icon: Icons.help_outline_rounded,
                  tooltip: s.t('settings.stripe_key.key_permissions_title'),
                  size: 48,
                  onTap: () => _showPermissions(context, webhook: webhook),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const KeyGuideScreen()),
                ),
                child: Text(s.t('settings.stripe_key.guide_button')),
              ),
              TextButton(
                onPressed: () =>
                    showFullscreenQr(context, createKeyUrl(webhook: webhook)),
                child: Text(s.t('settings.stripe_key.qr_button')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showPermissions(BuildContext context, {required bool webhook}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
          children: [
            Text(
              context.s.t('settings.stripe_key.key_permissions_title'),
              style:
                  outfitStyle(18, context.lt.text, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            _PermissionsList(webhook: webhook),
          ],
        ),
      ),
    ),
  );
}

/// The permissions in full, where there is room for them.
class StripePermissionsCard extends StatelessWidget {
  const StripePermissionsCard({super.key, required this.webhook});

  final bool webhook;

  @override
  Widget build(BuildContext context) => LtCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.s.t('settings.stripe_key.key_permissions_title'),
              style:
                  outfitStyle(16, context.lt.text, weight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            _PermissionsList(webhook: webhook),
          ],
        ),
      );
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

/// The permission table plus the "everything else is None" caveat.
class _PermissionsList extends StatelessWidget {
  const _PermissionsList({required this.webhook});

  final bool webhook;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, permission)
            in requiredPermissions(webhook: webhook).indexed) ...[
          if (i > 0) Divider(height: 1, color: c.divider),
          _PermissionRow(permission: permission),
        ],
        const SizedBox(height: 8),
        Text(
          context.s.t('settings.stripe_key.permissions_caveat'),
          style: _body.copyWith(fontSize: 12, color: c.textMuted),
        ),
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.permission});

  final RequiredPermission permission;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final write = permission.access == 'Write';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permission.resource,
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                Text(
                  context.s.t('enum.perm_why.${permission.slug}'),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 12,
                    height: 1.35,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: write ? c.accentSoft : c.chip,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              permission.access,
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: write ? c.onAccentSoft : c.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the check of a key found, permission by permission.
class StripeCheckList extends StatelessWidget {
  const StripeCheckList(this.result, {super.key});

  final KeyCheckResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return LtCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (final (i, check) in result.checks.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(
                    check.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 20,
                    color: check.ok ? c.success : c.danger,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      check.label,
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
  const StripePage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: children,
          ),
        ),
      );
}
