import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/account_service.dart';
import '../../data/firebase/auth_service.dart';
import '../../data/firebase/device_registry.dart';
import '../../data/firebase/link_codes.dart';
import '../../domain/app_account.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/device_providers.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../account/delete_account.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_leaving.dart';
import 'add_device_screen.dart';
import 'scan_device_screen.dart';
import 'sign_in_methods_screen.dart';

/// The account's devices, and the two things you can do about them: ask one
/// to sign out (cooperative), or end every other session for real.
///
/// Only ever reached from a signed-in cloud profile — the local profile has
/// no account to have devices on.
///
/// And this is where the account ENDS. Deleting used to hide behind the
/// sign-in methods screen, where nobody thinking "delete my account" would
/// ever look; it belongs with the rest of the account's sharp tools, as the
/// last and most clearly destructive of them. Moved, not rewritten: same
/// guard, same type-to-confirm dialog, same server-first order — and its
/// strings keep their historical `settings.sign_in_methods.*` keys.
/// Irreversible, so the confirmation is proportional: it names what goes AND
/// what stays (the artist's Stripe payments live in the artist's own Stripe
/// account and are not ours to touch), and it asks for the word to be typed.
class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends ConsumerState<SecurityScreen> {
  bool _busy = false;

  Future<void> _confirmRevoke(DeviceInfo device) async {
    // THE device in your hand never gets the foreign-revoke path: revoking
    // yourself wipes every profile's cached keys and dumps you to the
    // sign-in screen, from a dialog that promised to ask "that device" to
    // sign out. The row normally shows a pill instead of the button, but
    // this guard holds even if the list's isCurrent marker ever drifts
    // (a rotated device id, a failed registration) — the id comparison is
    // against what THIS device calls itself right now.
    if (device.isCurrent ||
        device.id == ref.read(deviceRegistryProvider).deviceId) {
      return _confirmSignOutSelf();
    }
    final s = context.s;
    final name = deviceName(s, device);
    final lost = lostStripeKeys(ref, device);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        scrollable: true,
        title: Text(s.t('settings.security.revoke_title', {'name': name})),
        content: DialogWithWarning(
          s.t('settings.security.revoke_body'),
          warning: revokeStripeWarning(context, ref, lost),
        ),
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
            child: Text(s.t('settings.security.revoke')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(linkCodeServiceProvider).revokeDevice(device.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.t('settings.security.revoke_sent')),
      ));
      setState(() => _busy = false);
      await offerToReplaceStripeKeys(context, ref,
          devices: [name], lost: lost);
    } on LinkCodeError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.t('settings.security.revoke_failed')),
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Leaving the account on THIS device is an ordinary sign-out, and the
  /// dialog says exactly that — never the revoke wording, which describes
  /// doing something to a device somewhere else.
  Future<void> _confirmSignOutSelf() async {
    final s = context.s;
    final confirmed = await askWithStripeKeysAtStake<bool>(
      context,
      ref,
      builder: (context, warning) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        scrollable: true,
        title: Text(s.t('settings.security.sign_out_self_title')),
        content: DialogWithWarning(
          s.t('settings.security.sign_out_self_body'),
          warning: warning,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.t('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.t('settings.account.sign_out')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // The same door Settings' Sign out uses — the account leaves this device
    // (#31), not just its session.
    await ref.read(signOutProvider)();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// The real kill switch. It takes THIS device's refresh token down with the
  /// rest (that's what makes it real), so the server hands us a custom token
  /// minted after the revoke and we sign straight back in with THAT (#34).
  ///
  /// It used to re-run the INTERACTIVE Apple/Google sign-in here — a provider
  /// round-trip demanded at the exact moment the account's credentials had
  /// just been invalidated, and a sign-out when it did not come back. The
  /// artist could lock themselves out of the account they were protecting.
  /// Nothing to cancel now, nothing to redirect, and no provider at all —
  /// which is also why a guest account may take this door.
  Future<void> _signOutOthers() async {
    final s = context.s;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('settings.security.sign_out_others_title')),
        content: Text(s.t('settings.security.sign_out_others_body')),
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
            child: Text(s.t('settings.security.sign_out_others_confirm')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    // Read before the revoke: a revoked device no longer counts as holding a
    // key.
    final withKey = [
      for (final device in ref.read(devicesProvider).value ?? const <DeviceInfo>[])
        if (!device.isCurrent)
          if (lostStripeKeys(ref, device) case final keys when keys.isNotEmpty)
            (name: deviceName(s, device), keys: keys),
    ];
    final deviceId = ref.read(deviceRegistryProvider).deviceId;
    RevokedSessions revoked;
    try {
      revoked = await ref
          .read(linkCodeServiceProvider)
          .revokeAllOtherDevices(deviceId);
    } on LinkCodeError {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.t('settings.security.sign_out_others_failed')),
      ));
      return;
    }
    await _reenter(revoked);
    if (!mounted || withKey.isEmpty) return;
    await offerToReplaceStripeKeys(
      context,
      ref,
      devices: [for (final device in withKey) device.name],
      lost: {
        for (final device in withKey)
          for (final key in device.keys) key,
      }.toList(),
    );
  }

  /// Redeems the token the kill switch handed back: the same uid, on this
  /// account's own session, with an auth_time of now — which is precisely what
  /// the freshly-stamped watermark demands. A plain API call on our own origin.
  Future<void> _reenter(RevokedSessions revoked) async {
    final s = context.s;
    final token = revoked.token;
    AuthUser? refreshed;
    if (token != null) {
      try {
        refreshed = await ref
            .read(authControllerProvider.notifier)
            .signInWithCustomToken(token, inPlace: true);
      } catch (_) {
        refreshed = null;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (refreshed == null) {
      // We could NOT re-seat the session — and we do not sign the artist out of
      // the one they are still holding. That is what this screen used to do,
      // and it is the whole bug: the session in hand is valid until its ID
      // token expires, the token stays good for an hour, and a guest has no
      // provider to come back with. So: say it, and offer another go.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.t('settings.security.reauth_failed')),
        action: token == null
            ? null
            : SnackBarAction(
                label: s.t('settings.security.reauth_retry'),
                onPressed: () {
                  setState(() => _busy = true);
                  unawaited(_reenter(revoked));
                },
              ),
      ));
      return;
    }
    if (revoked.unfinished) {
      // Not a message at the bottom: the offer to replace the key would cover
      // it.
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          constraints: const BoxConstraints(maxWidth: 440),
          content: Text(s.t('settings.security.sign_out_others_unfinished')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('common.ok')),
            ),
          ],
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(s.t('settings.security.sign_out_others_done', {
        'count': '${revoked.revokedCount}',
      })),
    ));
  }

  /// The irreversible one. Type-to-confirm, and the dialog states what SURVIVES
  /// as well as what dies — a delete that quietly left the artist's Stripe
  /// payment history unmentioned would be lying by omission about the one thing
  /// we cannot touch.
  Future<void> _confirmDeleteAccount() async {
    final s = context.s;
    // An account flip like any other: refused mid-session, by the same guard
    // switch/add/sign-out ask. Ending an artist's live set — permanently —
    // from a Settings tap is not an option.
    if (!accountActionAllowed(context, ref,
        sessionKey: 'settings.sign_in_methods.stop_session_delete')) {
      return;
    }
    final word = s.t('settings.sign_in_methods.delete_word');
    final onServer = _keysOnServer();
    // Gathered now: the keys go with the account.
    final cleanUps =
        await ref.read(stripeKeyProvider.notifier).cleanUpsForAccount();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteAccountDialog(
          word: word,
          onServer: onServer,
          keyHere: cleanUps.any((cleanUp) => cleanUp.possible),
          warning: deleteStripeWarning(context, cleanUps)),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    // Taken now: the change of the account closes this screen, and what is
    // still to do must not depend on it.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    void tell(String key) =>
        messenger.showSnackBar(SnackBar(
          content: Text(s.t(key)),
          // Long enough to read all of it.
          duration: const Duration(seconds: 10),
        ));
    final attempt = await leftovers.begin(StripeLeaving.account, cleanUps);
    // Closed already, and nobody was asked.
    if (!mounted) return leftovers.refused(attempt);
    final List<String> stranded;
    final bool wasOpen;
    try {
      (:stranded, :wasOpen) = await runAccountDelete(ref,
          onDeleted: () => leftovers.confirm(attempt));
    } on AccountCallError catch (e) {
      if (mounted) setState(() => _busy = false);
      // Only this refusal comes before the server starts. After any other
      // error it may be deleting the account, or have done it already. So may
      // an earlier try, which is then why this one is refused.
      final refused = e.kind == AccountCallErrorKind.unauthenticated;
      tell(refused && !attempt.again
          ? 'settings.sign_in_methods.delete_stale'
          : 'settings.sign_in_methods.delete_failed');
      await (refused ? leftovers.refused(attempt) : leftovers.unclear(attempt));
      return;
    }
    // Not when the artist is somewhere else by now, or in another account.
    if (mounted) navigator.popUntil((route) => route.isFirst);
    // The one residue we could not clear, named rather than buried: an
    // endpoint on the artist's own Stripe account that a revoked key kept us
    // from deleting. The server names the ones this device removes too: it has
    // no key for those.
    final ours = {for (final cleanUp in cleanUps) ...cleanUp.endpointIds};
    if (!ours.containsAll(stranded)) {
      tell('settings.sign_in_methods.delete_stripe_leftover');
    } else if (wasOpen) {
      // With another account open it would read as if that one were gone.
      tell('settings.sign_in_methods.deleted_snack');
    }
    await leftovers.cleanUp(cleanUps);
  }

  /// Whether the server still holds a Stripe key of this account.
  bool _keysOnServer() {
    final repo = ref.read(accountDataRepositoryProvider);
    return repo.listBands().any((band) {
      final connection = repo.readStripeConnection(band.id);
      return connection != null && !connection.onDevices;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final user = ref.watch(authControllerProvider).user;
    final devices = ref.watch(devicesProvider);
    ref.watch(repoRevisionProvider);
    final anonymous = user?.kind == AccountKind.anonymous;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.security.title'))),
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  s.t('settings.security.signed_out'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: kFontBody, color: c.textSecondary),
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      s.t('settings.security.intro'),
                      style: TextStyle(
                        fontFamily: kFontBody,
                        fontSize: 13,
                        height: 1.45,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // ------------------------------------------- devices ---
                    devices.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => LtRowGroup(
                        header: s.t('settings.security.devices_header'),
                        children: [
                          LtRow(
                            icon: Icons.error_outline_rounded,
                            title: s.t('settings.security.devices_error'),
                          ),
                        ],
                      ),
                      data: (list) => LtRowGroup(
                        header: s.t('settings.security.devices_header'),
                        children: [
                          if (list.isEmpty)
                            LtRow(
                              icon: Icons.devices_other_rounded,
                              title: s.t('settings.security.devices_empty'),
                            )
                          else
                            for (final device in list)
                              _DeviceRow(
                                device: device,
                                busy: _busy,
                                onRevoke: () => _confirmRevoke(device),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // -------------------------------------- add a device ---
                    Row(
                      children: [
                        Expanded(
                          child: LtPrimaryButton(
                            label: s.t('settings.security.add_device'),
                            icon: Icons.qr_code_rounded,
                            onPressed: _busy
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const AddDeviceScreen(),
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => Navigator.of(context).push(
                                      CodeEntryRoute<void>(
                                        builder: (_) => const ScanDeviceScreen(),
                                      ),
                                    ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.qr_code_scanner_rounded,
                                size: 20),
                            label: Text(s.t('settings.security.scan_qr')),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // ------------------------------- sign out everywhere ---
                    LtCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LtSectionLabel(
                              s.t('settings.security.sign_out_others_header')),
                          const SizedBox(height: 8),
                          Text(
                            s.t('settings.security.sign_out_others_subtitle'),
                            style: TextStyle(
                              fontFamily: kFontBody,
                              fontSize: 12.5,
                              height: 1.45,
                              color: c.textSecondary,
                            ),
                          ),
                          // A guest keeps the door #32 built — linking is worth
                          // offering, and is still the only way back in on a
                          // NEW device. It is no longer a prerequisite for the
                          // kill switch: the token that keeps this device
                          // signed in comes from the server, and needs no
                          // provider (#34).
                          if (anonymous)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                s.t('settings.security.sign_out_others_guest'),
                                style: TextStyle(
                                  fontFamily: kFontBody,
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          if (anonymous)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const SignInMethodsScreen(),
                                          ),
                                        ),
                                child: Text(
                                    s.t('settings.security.link_method')),
                              ),
                            ),
                          const SizedBox(height: 12),
                          LtDangerButton(
                            label: s.t('settings.security.sign_out_others'),
                            icon: Icons.gpp_bad_rounded,
                            busy: _busy,
                            onPressed: _busy ? null : _signOutOthers,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // ------------------------------------ delete account ---
                    // Last on purpose: the page's tools escalate — revoke a
                    // device, revoke them all, and finally the act with no
                    // account left afterwards.
                    LtCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LtSectionLabel(
                              s.t('settings.sign_in_methods.delete_header')),
                          const SizedBox(height: 8),
                          Text(
                            s.t(_keysOnServer()
                                ? 'settings.sign_in_methods.delete_body'
                                : 'settings.sign_in_methods.delete_body_moved'),
                            style: TextStyle(
                              fontFamily: kFontBody,
                              fontSize: 12.5,
                              height: 1.45,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LtDangerButton(
                            label:
                                s.t('settings.sign_in_methods.delete_button'),
                            icon: Icons.delete_forever_rounded,
                            busy: _busy,
                            onPressed: _busy ? null : _confirmDeleteAccount,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Type-to-confirm. The button stays dead until the word is typed exactly —
/// this is the one act with no undo anywhere behind it.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog(
      {required this.word,
      required this.onServer,
      required this.keyHere,
      this.warning});

  final String word;

  /// Whether the server holds a Stripe key, which goes too.
  final bool onServer;

  /// Whether this device holds one, and so can end Stripe's reports.
  final bool keyHere;

  /// What stays in the artist's Stripe account.
  final Widget? warning;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final armed = _controller.text.trim() == widget.word;
    return AlertDialog(
      title: Text(s.t('settings.sign_in_methods.delete_title')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.onServer
                ? s.t('settings.sign_in_methods.delete_dialog_body')
                : s.t('settings.sign_in_methods.delete_dialog_body_moved', {
                    'key': widget.keyHere
                        ? '\n• ${s.t('settings.sign_in_methods.delete_dialog_key')}'
                        : '',
                  })),
            if (widget.warning != null) ...[
              const SizedBox(height: 16),
              widget.warning!,
            ],
            const SizedBox(height: 16),
            Text(s.t('settings.sign_in_methods.delete_type_to_confirm',
                {'word': widget.word})),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              autocorrect: false,
              decoration: InputDecoration(hintText: widget.word),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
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
          onPressed: armed ? () => Navigator.of(context).pop(true) : null,
          child: Text(s.t('settings.sign_in_methods.delete_confirm')),
        ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.busy,
    required this.onRevoke,
  });

  final DeviceInfo device;
  final bool busy;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final name = device.name.isEmpty
        ? s.t('settings.security.unnamed_device')
        : device.name;
    final subtitle = device.revoked
        ? s.t('settings.security.revoked')
        : lastSeenLabel(context, device.lastSeenAtMs);
    return LtRow(
      icon: devicePlatformIcon(device.platform),
      iconColor: device.revoked ? c.textFaint : null,
      title: name,
      titleColor: device.revoked ? c.textMuted : null,
      subtitle: subtitle,
      trailing: device.isCurrent
          ? LtPill(label: s.t('settings.security.this_device'))
          : device.revoked
              ? null
              : IconButton(
                  // Names its device to the a11y tree, not just visually by
                  // adjacency: a bare "Revoke" is a safety hazard when a
                  // screen-reader user cannot tell WHOSE session the button
                  // ends. The icon's semanticLabel is what TalkBack and
                  // VoiceOver read; the tooltip matches it for sighted
                  // long-pressers.
                  tooltip:
                      s.t('settings.security.revoke_named', {'name': name}),
                  onPressed: busy ? null : onRevoke,
                  icon: Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: c.danger,
                    semanticLabel:
                        s.t('settings.security.revoke_named', {'name': name}),
                  ),
                ),
    );
  }
}

IconData devicePlatformIcon(String platform) => switch (platform) {
      'ios' => Icons.phone_iphone_rounded,
      'android' => Icons.phone_android_rounded,
      'macos' => Icons.laptop_mac_rounded,
      'web' => Icons.language_rounded,
      _ => Icons.devices_other_rounded,
    };

/// "Last seen 3h ago" — coarse on purpose: the exact minute an old phone
/// phoned home is nobody's business, including the owner's.
String lastSeenLabel(BuildContext context, int lastSeenAtMs, {DateTime? now}) {
  final s = context.s;
  if (lastSeenAtMs <= 0) return s.t('settings.security.last_seen_never');
  final at = DateTime.fromMillisecondsSinceEpoch(lastSeenAtMs);
  final delta = (now ?? DateTime.now()).difference(at);
  final when = switch (delta) {
    final d when d.inMinutes < 2 => s.t('settings.security.when_now'),
    final d when d.inHours < 1 =>
      s.t('settings.security.when_minutes', {'n': '${d.inMinutes}'}),
    final d when d.inDays < 1 =>
      s.t('settings.security.when_hours', {'n': '${d.inHours}'}),
    final d => s.t('settings.security.when_days', {'n': '${d.inDays}'}),
  };
  return s.t('settings.security.last_seen', {'when': when});
}
