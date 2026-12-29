import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/account_service.dart';
import '../../data/firebase/device_registry.dart';
import '../../data/firebase/link_codes.dart';
import '../../data/stripe/stripe_client.dart';
import '../../domain/app_account.dart';
import '../../domain/stripe_leftovers.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/sign_out_others.dart';
import '../../state/session_coordinator.dart' show ActiveSessionInfo;
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/profile_switcher.dart';
import '../account/delete_account.dart';
import '../account/sign_out_others_result.dart';
import '../account/signed_out.dart';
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
    final uid = ref.read(authControllerProvider).user?.uid;
    final name = deviceName(s, device);
    final lost = lostStripeKeys(ref, device);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        scrollable: true,
        title: Text(s.t('settings.security.revoke_title', {'name': name})),
        content: DialogWithWarning(
          s.t('settings.security.revoke_body', {
            'add': addDeviceLabel(s, newFlow: ref.read(newFlowProvider)),
          }),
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
      await ref.read(accountLinkCodesProvider)(uid).revokeDevice(device.id);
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
    final others = ref.read(signOutOthersProvider.notifier);
    final uid = others.open;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('settings.security.sign_out_others_title')),
        content: Text(s.t('settings.security.sign_out_others_body', {
          'add': addDeviceLabel(s, newFlow: ref.read(newFlowProvider)),
        })),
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
    // The rest does not depend on this page: the artist may leave it.
    final result = await others.start(uid);
    if (mounted) setState(() => _busy = false);
    if (result == null) return;
    if (!mounted) return others.keep(result);
    await showSignOutOthersResult(context, others, result, onPage: true);
    if (!mounted ||
        result.revoked == null ||
        withKey.isEmpty ||
        !others.isOpen(result)) {
      return;
    }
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

  /// The irreversible one. Type-to-confirm, and the dialog states what SURVIVES
  /// as well as what dies — a delete that quietly left the artist's Stripe
  /// payment history unmentioned would be lying by omission about the one thing
  /// we cannot touch.
  Future<void> _confirmDeleteAccount() async {
    final s = context.s;
    // An account flip like any other: refused mid-session, by the same guard
    // switch/add/sign-out ask. Ending an artist's live set — permanently —
    // from a Settings tap is not an option.
    bool allowed() => accountActionAllowed(context, ref,
        sessionKey: 'settings.sign_in_methods.stop_session_delete');
    if (!allowed()) return;
    // Taken now: they answer also when this page is closed.
    final container = ProviderScope.containerOf(context, listen: false);
    final app = ref.read(appStateProvider.notifier);
    String? openUid() => container.read(authControllerProvider).user?.uid;
    final uid = openUid();
    // Asked again after every wait: the page stays for a moment when another
    // account opens, and a set may start on another device.
    bool sameAccount() => openUid() == uid;
    final word = s.t('settings.sign_in_methods.delete_word');
    // Gathered now: the keys go with the account.
    final keys = ref.read(stripeKeyProvider.notifier);
    var cleanUps = await keys.cleanUpsForAccount();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteAccountDialog(
          word: word,
          keyHere: cleanUps.any((cleanUp) => cleanUp.possible),
          warning: deleteStripeWarning(context, cleanUps)),
    );
    if (confirmed != true || !mounted || !sameAccount()) return;
    if (!allowed()) return;

    // Taken now: the artist can leave this screen, the change of the account
    // closes it, and what is still to do must not depend on it.
    final deletion = accountDeletion(ref);
    if (deletion == null) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final leftovers = ref.read(stripeLeftoversProvider.notifier);
    final setOnServer = ref.read(setOnServerProvider);
    void tell(String key) =>
        messenger.showSnackBar(SnackBar(
          content: Text(s.t(key)),
          // Long enough to read all of it.
          duration: const Duration(seconds: 10),
        ));
    /// With [again] an earlier try may have deleted the account.
    String notSent({required bool again}) => again
        ? 'settings.sign_in_methods.delete_failed'
        : 'settings.sign_in_methods.delete_not_sent';
    void failed(String key) {
      if (mounted) setState(() => _busy = false);
      tell(key);
    }

    // An earlier try can end during the wait, and begin only then.
    final tried = leftovers.triedToDelete(deletion.uid);
    try {
      // After the deletion nobody could say any more which webhook is whose.
      cleanUps = await Future.wait(cleanUps.map(keys.askForWebhook));
    } on Exception catch (e) {
      // The deletion was not asked for. An earlier one may have come through.
      final again = tried || leftovers.triedToDelete(deletion.uid);
      failed(!again && e is StripeApiException && e.code == 'unauthenticated'
          ? 'settings.sign_in_methods.delete_stale'
          : notSent(again: again));
      if (leftovers.maybeDeleted(deletion.uid)) {
        await keys.settleLeftovers(ask: true);
      }
      return;
    }
    final attempt = await leftovers.begin(StripeLeaving.account, cleanUps,
        of: deletion.uid);
    // Who left the page while the webhook was looked up has confirmed the
    // deletion all the same, of this account. Whoever is still here can stop
    // it with another account, and anybody with a set, from any page.
    bool onPage() => mounted && sameAccount();
    final here = onPage();
    bool mayGo() {
      if (onPage()) return allowed();
      if (sameAccount()) {
        final block = app.accountActionBlock;
        if (block == null) return true;
        tell(block == AccountActionBlock.switching
            ? notSent(again: attempt.again)
            : 'settings.sign_in_methods.stop_session_delete');
        return false;
      }
      if (here) tell(notSent(again: attempt.again));
      return !here;
    }

    var go = mayGo();
    // Allowed, so no set runs as far as this phone has heard. Only the server
    // knows.
    if (go) {
      final refusal = await _setOnServerRefuses(setOnServer, deletion.uid,
          noAnswer: notSent(again: attempt.again), again: attempt.again);
      if (refusal != null) tell(refusal);
      // Asked last of all: a set can have started here during the wait.
      go = refusal == null && mayGo();
    }
    // Nobody was asked to delete anything yet.
    if (!go) {
      if (mounted) setState(() => _busy = false);
      return leftovers.refused(attempt);
    }
    final List<String> stranded;
    final bool wasOpen;
    try {
      (:stranded, :wasOpen) =
          await deletion.run(onDeleted: () => leftovers.confirm(attempt));
    } on AccountCallError catch (e) {
      // Only this refusal comes before the server starts. After any other
      // error it may be deleting the account, or have done it already. So may
      // an earlier try, which is then why this one is refused.
      final refused = e.kind == AccountCallErrorKind.unauthenticated;
      failed(refused && !attempt.again
          ? 'settings.sign_in_methods.delete_stale'
          : 'settings.sign_in_methods.delete_failed');
      await (refused ? leftovers.refused(attempt) : leftovers.unclear(attempt));
      return;
    }
    // Not when the artist is somewhere else by now, or in another account.
    if (mounted) navigator.popUntil((route) => route.isFirst);
    // The one residue we could not clear, named rather than buried: an
    // endpoint on the artist's own Stripe account. The server has no key, so
    // it names the ones this device removes too. Of the others it knows only
    // the id, and the list opens exactly that one.
    final ours = {for (final cleanUp in cleanUps) ...cleanUp.endpointIds};
    final others = stranded.toSet().difference(ours).join(', ');
    if (others.isNotEmpty) {
      await leftovers.settled(KeptLeftovers(
          others, StripeLeftovers(bandName: '', webhook: others),
          uid: null));
    }
    if (wasOpen) {
      // With another account open it would read as if that one were gone.
      tell('settings.sign_in_methods.deleted_snack');
    }
    await leftovers.cleanUp(cleanUps);
  }

  /// Why the server's word about the set of account [uid] forbids the deletion,
  /// or null. [noAnswer] when it says nothing. With [again] an earlier try may
  /// have deleted the account.
  Future<String?> _setOnServerRefuses(
      Future<ActiveSessionInfo?> Function(String uid) setOnServer, String uid,
      {required String noAnswer, required bool again}) async {
    try {
      final set = await setOnServer(uid);
      return liveBandId(set) == null
          ? null
          : 'settings.sign_in_methods.stop_session_delete';
    } catch (e) {
      debugPrint('running set not read: ${e.runtimeType}');
      // The sign-in is too old for the server, as it is for the deletion.
      final stale = e is FirebaseException && e.code == 'permission-denied';
      return stale && !again
          ? 'settings.sign_in_methods.delete_stale'
          : noAnswer;
    }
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
      body: user == null || ref.watch(signingOutProvider).contains(user.uid)
          ? const SignedOutBody()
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
                    // The new flow reads codes with the phone's own camera.
                    if (ref.watch(newFlowProvider))
                      LtPrimaryButton(
                        label: s.t('start.add_phone.title'),
                        icon: Icons.qr_code_rounded,
                        onPressed: _busy
                            ? null
                            : () => unawaited(openAddPhone(context, ref)),
                      )
                    else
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
                            s.t('settings.sign_in_methods.delete_body_moved'),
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
      required this.keyHere,
      this.warning});

  final String word;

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
            Text(s.t('settings.sign_in_methods.delete_dialog_body_moved', {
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
