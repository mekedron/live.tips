import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/stripe_onboarding.dart';
import '../../core/theme.dart';
import '../../data/firebase/device_registry.dart';
import '../../domain/stripe_connection.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import 'stripe_key_sheet.dart';
import 'stripe_widgets.dart';

/// What was connected, for [StripeConnectedView].
class StripeConnected {
  const StripeConnected({
    required this.newKey,
    required this.hadTipLink,
    required this.changedAccount,
    this.oldTail,
    this.oldKeyLive,
  });

  /// Only the last four characters.
  final String newKey;
  final bool hadTipLink;
  final bool changedAccount;

  /// The key that is no longer needed. Null when none is known.
  final String? oldTail;

  /// Its mode; the band's when null.
  final bool? oldKeyLive;
}

/// The end of connecting: waits until Stripe has reached the server, then says
/// that it works, or that it did not get through yet. The key is saved
/// throughout.
class StripeConnectedView extends ConsumerStatefulWidget {
  const StripeConnectedView({
    super.key,
    required this.connected,
    required this.onDone,
  });

  final StripeConnected connected;
  final VoidCallback onDone;

  @override
  ConsumerState<StripeConnectedView> createState() =>
      _StripeConnectedViewState();
}

class _StripeConnectedViewState extends ConsumerState<StripeConnectedView> {
  bool _waiting = true;

  @override
  void initState() {
    super.initState();
    if (ref.read(artistKindProvider) == ArtistKind.guest) {
      _waiting = false;
    } else {
      unawaited(_test());
    }
  }

  Future<void> _test() async {
    if (!_waiting) setState(() => _waiting = true);
    await ref.read(stripeKeyProvider.notifier).testConnection();
    if (mounted) setState(() => _waiting = false);
  }

  String _doneText(AppLocalizations s, {required bool guest}) {
    final what = widget.connected.changedAccount
        ? 'body_changed'
        : widget.connected.hadTipLink
            ? 'body'
            : 'body_new';
    return s.t('stripe.done.$what${guest ? '_guest' : ''}');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final guest = ref.watch(artistKindProvider) == ArtistKind.guest;
    // A report that comes after the wait still counts.
    final reached = guest ||
        ref.watch(appStateProvider
            .select((app) => app.stripeConnection?.verified ?? false));
    final waiting = _waiting && !reached;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LtCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Center(
                  child: waiting
                      ? SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: c.accent,
                              backgroundColor: c.accentSoft),
                        )
                      : Icon(
                          reached
                              ? Icons.check_circle_rounded
                              : Icons.timer_outlined,
                          size: 44,
                          color: reached ? c.success : c.warning,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.t(waiting
                    ? 'stripe.wait.title'
                    : reached
                        ? 'stripe.done.title'
                        : 'stripe.late.title'),
                textAlign: TextAlign.center,
                style: outfitStyle(18, c.text, weight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                waiting
                    ? s.t('stripe.wait.body')
                    : reached
                        ? _doneText(s, guest: guest)
                        : s.t(ref.watch(newFlowProvider)
                            ? 'stripe.late.body_page'
                            : 'stripe.late.body'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              if (!waiting && !reached) ...[
                const SizedBox(height: 14),
                LtPrimaryButton(
                    label: s.t('stripe.late.retry'), onPressed: _test),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: widget.onDone,
                  child: Text(s.t('stripe.late.leave')),
                ),
              ],
            ],
          ),
        ),
        if (!waiting) ...[
          StripeOldKey(connected: widget.connected),
          if (reached) ...[
            const SizedBox(height: 14),
            LtPrimaryButton(
              label: s.t('settings.add_device.done'),
              onPressed: widget.onDone,
            ),
          ],
        ],
      ],
    );
  }
}

/// Asks to delete the key that the new one has replaced. Empty when there is
/// none, or when another band still needs it.
class StripeOldKey extends ConsumerWidget {
  const StripeOldKey({super.key, required this.connected});

  final StripeConnected connected;

  /// Another band of the account that still uses the old key would lose it.
  bool _stillUsed(WidgetRef ref, String tail) {
    final app = ref.watch(appStateProvider);
    ref.watch(repoRevisionProvider);
    final repo = ref.watch(accountDataRepositoryProvider);
    return app.accounts.any((band) {
      if (band.id == app.accountId) return false;
      final connection = repo.readStripeConnection(band.id);
      return connection != null && stripeKeyTail(connection.keyHint) == tail;
    });
  }

  /// The artist's other devices that still have the old key.
  List<String> _othersWith(BuildContext context, WidgetRef ref, String tail) {
    final band = ref.watch(appStateProvider.select((app) => app.accountId));
    return [
      for (final device
          in otherDevicesWithKey(ref.watch(devicesProvider), band) ??
              const <DeviceInfo>[])
        if (device.stripeKeyHints[band] == tail) deviceName(context.s, device),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final old = connected.oldTail;
    if (old == null || _stillUsed(ref, old)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: _OldKeyCard(
        oldTail: old,
        newTail: connected.newKey,
        sharedWith:
            connected.changedAccount ? const [] : _othersWith(context, ref, old),
        livemode: connected.oldKeyLive ??
            !ref.watch(appStateProvider.select((app) => app.isTestMode)),
      ),
    );
  }
}

/// Which of the two keys to delete in Stripe.
class _OldKeyCard extends StatelessWidget {
  const _OldKeyCard({
    required this.oldTail,
    required this.newTail,
    required this.livemode,
    this.sharedWith = const [],
  });

  /// The names of other devices that use the old key.
  final List<String> sharedWith;
  final String oldTail;
  final bool livemode;
  final String newTail;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t('stripe.old.title'),
            style: outfitStyle(16, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            sharedWith.isEmpty
                ? s.t('stripe.old.body')
                : s.t('stripe.old.body_shared',
                    {'devices': joinNames(s, sharedWith)}),
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          LtRow(
            icon: Icons.key_rounded,
            title: stripeHint(oldTail),
            subtitle: s.t('stripe.old.old'),
            trailing: Icon(Icons.cancel_rounded, size: 20, color: c.danger),
          ),
          Divider(height: 1, color: c.divider),
          LtRow(
            icon: Icons.key_rounded,
            title: stripeHint(newTail),
            subtitle: s.t('stripe.old.new'),
            trailing:
                Icon(Icons.check_circle_rounded, size: 20, color: c.success),
          ),
          const SizedBox(height: 10),
          StripeDashboardButton(
              label: s.t('stripe.old.open'),
              url: apiKeysDashboardUrl(livemode: livemode)),
        ],
      ),
    );
  }
}
