import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import 'stripe_get_key_screen.dart';
import 'stripe_key_sheet.dart';
import 'stripe_transfer_widgets.dart';

/// When this device was added to the account, by code or in the new flow by a
/// sign-in, until that was answered.
final deviceJustAddedProvider =
    NotifierProvider<DeviceJustAdded, DateTime?>(DeviceJustAdded.new);

class DeviceJustAdded extends Notifier<DateTime?> {
  /// The band and the device list load on the way. After that the artist is
  /// busy with something else.
  static const _lasts = Duration(minutes: 2);

  @override
  DateTime? build() => null;

  void set() => state = DateTime.now();

  void clear() => state = null;

  bool get recent {
    final at = state;
    return at != null && DateTime.now().difference(at) < _lasts;
  }
}

/// Opens 4f by itself on a device that was just added, when it lacks a key
/// that another device has. [active] as for the notice about an unfit key.
class StripeAddedNotice extends ConsumerWidget {
  const StripeAddedNotice({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The new flow says on Home that all is well, and asks for the key only when
    // something needs it.
    if (ref.watch(deviceJustAddedProvider) == null ||
        ref.watch(newFlowProvider)) {
      return const SizedBox.shrink();
    }
    final app = ref.watch(appStateProvider);
    final offer = active &&
        (ModalRoute.of(context)?.isCurrent ?? false) &&
        !ref.watch(venueModeActiveProvider) &&
        app.stripeMoved &&
        app.apiKey == null &&
        (devicesToAskForKey(ref.watch(devicesProvider), app)?.isNotEmpty ??
            false);
    if (offer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final added = ref.read(deviceJustAddedProvider.notifier);
        final recent = added.recent;
        added.clear();
        if (recent) {
          Navigator.of(context).push(RootBoundRoute<void>(
              builder: (_) => const StripeAddedDeviceScreen()));
        }
      });
    }
    return const SizedBox.shrink();
  }
}

/// 4f.
class StripeAddedDeviceScreen extends ConsumerWidget {
  const StripeAddedDeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return TransferPage(
      title: s.t('stripe.added.title'),
      children: [
        TransferCard(
          icon: Icons.check_circle_rounded,
          iconColor: context.lt.success,
          title: s.t('stripe.added.title'),
          text: s.t('stripe.added.body'),
          children: [
            LtPrimaryButton(
              label: s.t('stripe.row.get'),
              onPressed: () async {
                final done = await openGetStripeKey(context, ref);
                if (done && context.mounted) Navigator.of(context).pop();
              },
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('home.push_nudge.dismiss')),
            ),
          ],
        ),
      ],
    );
  }
}
