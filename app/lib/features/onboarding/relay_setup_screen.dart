import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/relay/relay_client.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/legal_notice.dart';
import '../account/signed_out_dialog.dart';

/// Connected-mode helpers shared across the app. The dedicated relay setup
/// screen was retired in favour of per-method editors (onboarding steps and
/// the Settings method pages); these standalone functions live on.

final _uuidRe = RegExp(
  r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}',
);

/// Pulls the MobilePay Box id out of whatever the artist pasted: the full
/// share link (`https://qr.mobilepay.fi/box/<uuid>/pay-in`), any URL that
/// contains the uuid, or the bare uuid itself. Null when nothing uuid-shaped
/// is in there.
String? extractMobilePayBoxId(String input) =>
    _uuidRe.firstMatch(input.trim())?.group(0)?.toLowerCase();

final _monzoLinkRe = RegExp(
  r'(?:^|//)monzo\.me/([^/?#\s]+)',
  caseSensitive: false,
);
final _monzoHandleRe = RegExp(r'^[a-z0-9][a-z0-9._-]{0,29}$');

/// Pulls the Monzo.me handle out of whatever the artist pasted: their profile
/// link (`https://monzo.me/<handle>`, with or without a trailing amount path),
/// or the bare handle with or without a leading `@`. Null when what's left
/// isn't handle-shaped. Mirrors the worker's `MONZO_USERNAME` gate — the handle
/// lands in a URL *path*, so a stray `/` must never survive.
String? extractMonzoUsername(String input) {
  final trimmed = input.trim();
  final link = _monzoLinkRe.firstMatch(trimmed);
  final handle = (link?.group(1) ?? trimmed)
      .replaceFirst(RegExp(r'^@+'), '')
      .toLowerCase();
  return _monzoHandleRe.hasMatch(handle) ? handle : null;
}

/// The value the artist typed, reduced to the atom the relay stores. Null =
/// what they pasted isn't usable for this method.
String? parseRelayMethodValue(TipMethod method, String raw) => switch (method) {
  TipMethod.revolut =>
    RegExp(
          r'^[A-Za-z0-9._-]{3,32}$',
        ).hasMatch(raw.replaceFirst(RegExp(r'^@+'), ''))
        ? raw.replaceFirst(RegExp(r'^@+'), '')
        : null,
  TipMethod.mobilepay => extractMobilePayBoxId(raw),
  TipMethod.monzo => extractMonzoUsername(raw),
  TipMethod.stripe => null,
};

/// Literal placeholder for the link-shaped fields. Null when the method's hint
/// is localized prose instead (Revolut takes a name, not a link).
String? relayMethodHint(TipMethod method) => switch (method) {
  TipMethod.mobilepay => 'https://qr.mobilepay.fi/box/…',
  TipMethod.monzo => 'https://monzo.me/…',
  _ => null,
};

/// Confirms, then replaces the connected-mode jar with a fresh one carrying
/// the profile the band has by then — the shared "New tip page link" action
/// behind Home and Settings. Failures surface as SnackBars.
Future<void> confirmAndRegenerateRelayJar(
  BuildContext context,
  WidgetRef ref,
) async {
  final app = ref.read(appStateProvider);
  if (app.relayJar == null || app.relaySecret == null) return;
  // Taken now: another band can be open when the artist or the server has
  // answered.
  final repo = ref.read(accountDataRepositoryProvider);
  final notifier = ref.read(appStateProvider.notifier);

  final noAccount = ref.read(accountsDirectoryProvider).active.isLocal;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.s.t('onboarding.relay_setup.regenerate_title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.s.t('onboarding.relay_setup.regenerate_body')),
          if (noAccount) ...[
            const SizedBox(height: 12),
            const LegalNotice(textAlign: TextAlign.start),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.s.t('onboarding.relay_setup.cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.s.t('onboarding.relay_setup.replace')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  // The sign-in can have ended while the question was open.
  if (!await ensureSignedIn(context, ref) || !context.mounted) return;

  if (noAccount) {
    unawaited(ref.read(recordLocalTermsAcceptanceProvider)(
      context.s.locale.languageCode,
    ));
  }
  final messenger = ScaffoldMessenger.of(context);
  final successMessage = context.s.t(
    'onboarding.relay_setup.regenerate_success',
  );
  final failedMessage = context.s.t('settings.error_server');
  final offlineMessage = context.s.t('stripe.error.no_connection');
  final client = ref.read(relayClientProvider);
  final keys = ref.read(stripeKeyProvider.notifier);
  final renewing = ref.read(renewingTipPagesProvider.notifier);
  if (!renewing.begin(app.accountId)) return;
  void say(String message) {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // The sign-in can turn out to have ended only by this very change.
  Future<bool> signedIn() async =>
      !context.mounted || await ensureSignedIn(context, ref);

  try {
    final replaced = await keys.replaceTipPage(repo, app.accountId, client);
    if (replaced == null) {
      // Removed on another device meanwhile.
      await signedIn();
      return;
    }
    say(successMessage);
    unawaited(replaced.confirmed.then((_) {}, onError: (Object _) async {
      if (await signedIn() && notifier.hasBand(repo, app.accountId)) {
        say(failedMessage);
      }
    }));
  } on BandGone {
    // Deleted meanwhile, and its page with it.
    await signedIn();
  } on RelayNetworkException {
    if (await signedIn()) say(offlineMessage);
  } catch (_) {
    if (await signedIn()) say(failedMessage);
  } finally {
    renewing.end(app.accountId);
  }
}

/// The bands that wait for a new tip page. Not a matter of the button: it can
/// be built anew while the page is being made.
final renewingTipPagesProvider =
    NotifierProvider<RenewingTipPagesNotifier, Set<String>>(
        RenewingTipPagesNotifier.new);

class RenewingTipPagesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// False when band [id] waits for one already.
  bool begin(String id) {
    if (state.contains(id)) return false;
    state = {...state, id};
    return true;
  }

  void end(String id) {
    if (ref.mounted) state = {...state}..remove(id);
  }
}
