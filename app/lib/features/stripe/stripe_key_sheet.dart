import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/device_registry.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../domain/stripe_connection.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import '../settings/security_screen.dart' show devicePlatformIcon;
import '../settings/stripe_key_screen.dart';
import 'stripe_get_key_screen.dart';
import 'stripe_steps_screen.dart';
import 'stripe_two_ways.dart';
import 'stripe_widgets.dart';

String deviceName(AppLocalizations s, DeviceInfo device) =>
    device.name.isEmpty ? s.t('settings.security.unnamed_device') : device.name;

/// The artist's other devices that hold the key of [bandId], or null while the
/// list is not known.
List<DeviceInfo>? otherDevicesWithKey(
        AsyncValue<List<DeviceInfo>> devices, String bandId) =>
    devices.hasValue && !devices.hasError
        ? [
            for (final device in devices.requireValue)
              if (!device.isCurrent && device.hasStripeKey(bandId)) device,
          ]
        : null;

/// The devices this one can get the open band's key from. One with the same
/// broken key as here is no help. Those that can scan a code come first. None
/// has the key of a band that has not moved.
/// Null while the list is not known.
List<DeviceInfo>? devicesToAskForKey(
    AsyncValue<List<DeviceInfo>> devices, AppState app) {
  if (app.artist != ArtistKind.signedIn || app.stripeUnmoved) return const [];
  final key = app.apiKey;
  final broken = app.stripeKeyTrouble == null || key == null
      ? null
      : stripeKeyTail(key);
  final others = otherDevicesWithKey(devices, app.accountId);
  if (others == null) return null;
  final useful = [
    for (final device in others)
      if (broken == null || device.stripeKeyHints[app.accountId] != broken)
        device,
  ];
  return [
    ...useful.where((device) => device.canScan),
    ...useful.where((device) => !device.canScan),
  ];
}

/// Whether this device can change something at Stripe for the open band now.
/// [venue] is whether it is a bar's shared tablet.
bool canUseStripeKey(AppState app, {required bool venue}) =>
    app.canChangeStripe && !(venue && app.stripeMoved);

/// Whether something that needs Stripe may go on. When this device cannot
/// change anything there, the sheet that says why opens instead. A band
/// without card tips needs no key.
Future<bool> ensureStripeKey(BuildContext context, WidgetRef ref) async {
  final app = ref.read(appStateProvider);
  if (app.demo || !app.hasStripe) return true;
  if (canUseStripeKey(app, venue: ref.read(venueModeActiveProvider))) {
    return true;
  }
  await showStripeKeySheet(context, ref);
  return false;
}

/// What to say about [error], which came back when [key] was used. Null when
/// Stripe turned the key down or it lacks a permission: the sheet has said it
/// (3f). The key stays.
Future<String?> tellStripeError(BuildContext context, WidgetRef ref,
    StripeKeyInUse? key, Object error) async {
  final problem = stripeProblemOf(error);
  if (!problem.needsNewKey) return stripeErrorText(context.s, error);
  // The band got another key meanwhile, with which it can work.
  if (key != ref.read(appStateProvider).keyInUse) {
    return context.s.t('stripe.error.busy');
  }
  if (problem == StripeProblem.dead) {
    ref.read(appStateProvider.notifier).stripeKeyRefused(key);
  }
  await showStripeKeySheet(context, ref,
      noPermission: problem == StripeProblem.noPermission);
  return null;
}

/// Opens the page where the artist creates and pastes a new key. Without an
/// account that is the one in Settings: the steps need a server.
Future<void> openNewStripeKey(BuildContext context, ArtistKind artist) async {
  if (artist != ArtistKind.noAccount ||
      ProviderScope.containerOf(context, listen: false).read(newFlowProvider)) {
    await openStripeSteps(context);
    return;
  }
  await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StripeKeyScreen()));
}

/// Says why this device cannot change anything at Stripe (3a to 3f). With
/// [noPermission] it is because the key may not do it.
Future<void> showStripeKeySheet(BuildContext context, WidgetRef ref,
    {bool noPermission = false}) async {
  final artist = ref.read(appStateProvider).artist;
  // A refused key can take the page below the sheet away: a band without a tip
  // link is no longer asked for one.
  final below = Navigator.of(context).context;
  final choice = await showModalBottomSheet<_SheetChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _StripeKeySheet(noPermission: noPermission),
  );
  if (!below.mounted) return;
  switch (choice) {
    case _SheetChoice.get:
      if (context.mounted) await openGetStripeKey(context, ref);
    case _SheetChoice.create:
      await openNewStripeKey(below, artist);
    case _SheetChoice.paste:
      await openStripeSteps(below, paste: true);
    case _SheetChoice.remove:
      if (context.mounted) await confirmRemoveStripeKey(context, ref);
    case null:
      break;
  }
}

/// [showStripeKeySheet] after it turned out that this device cannot use its
/// key for the band. When the key does not fit, Home need not say it again.
Future<void> tellStripeKeyIsNoUse(BuildContext context, WidgetRef ref) async {
  final app = ref.read(appStateProvider);
  if (app.stripeKeyTrouble == StripeKeyTrouble.unfit) {
    final local = ref.read(localStoreProvider);
    unawaited(local.saveStripeDeviceState(
        app.accountId,
        local
            .readStripeDeviceState(app.accountId)
            .copyWith(unfitTold: app.tipJar?.paymentLinkId)));
  }
  await showStripeKeySheet(context, ref);
}

/// 3g.
Future<void> confirmRemoveStripeKey(
    BuildContext context, WidgetRef ref) async {
  final s = context.s;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      constraints: const BoxConstraints(maxWidth: 440),
      scrollable: true,
      title: Text(s.t('stripe.remove.title')),
      content: Text(s.t('stripe.remove.body')),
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
          child: Text(s.t('stripe.unfit.remove')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await ref.read(stripeKeyProvider.notifier).removeKey();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(s.t('stripe.unfit.removed'))));
}

enum _SheetChoice { get, create, paste, remove }

class _StripeKeySheet extends ConsumerWidget {
  const _StripeKeySheet({required this.noPermission});

  final bool noPermission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final venue = ref.watch(venueModeActiveProvider);
    final guest = app.artist == ArtistKind.guest;
    final verified = app.stripeConnection?.verified ?? false;
    // No device has the key of a band that has not moved.
    final unmoved = app.stripeUnmoved;
    final others = guest || venue || unmoved
        ? const <DeviceInfo>[]
        : otherDevicesWithKey(ref.watch(devicesProvider), app.accountId);
    final trouble = app.stripeKeyTrouble;
    final ask = guest || venue
        ? const <DeviceInfo>[]
        : devicesToAskForKey(ref.watch(devicesProvider), app);
    // When nobody knows where the key is, the artist may.
    final canGet = ask == null ? trouble == null : ask.isNotEmpty;
    final paste =
        s.t(trouble == null ? 'stripe.sheet.paste' : 'stripe.unfit.paste');
    void choose(_SheetChoice choice) => Navigator.of(context).pop(choice);
    // One button, to a new key: this one lacks a permission, or it is dead and
    // the steps for a key on this device do not apply.
    final create = noPermission ||
        trouble == StripeKeyTrouble.dead &&
            app.artist == ArtistKind.noAccount;
    // The key fits again, so there is nothing left to say.
    ref.listen(appStateProvider.select((app) => app.stripeKeyTrouble),
        (previous, now) {
      if (previous == StripeKeyTrouble.unfit &&
          now == null &&
          (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    });
    final hint = stripeHint(stripeKeyTail(app.apiKey ?? ''));

    final newFlow = ref.watch(newFlowProvider) && !venue;
    final (title, body) = venue
        ? (s.t('stripe.venue.title'), s.t('stripe.venue.body'))
        : newFlow && trouble != StripeKeyTrouble.unfit
        ? (
            s.t('start.key.need'),
            s.t(noPermission
                ? 'start.key.need_rights'
                : trouble == StripeKeyTrouble.dead
                    ? 'start.key.need_dead'
                    : 'start.key.need_body'),
          )
        : noPermission
        ? (
            s.t('stripe.card_permission.title'),
            s.t('stripe.no_permission.body'),
          )
        : create
        ? (s.t('stripe.dead.title'), s.t('stripe.card_dead.body_missing'))
        : switch (trouble) {
            StripeKeyTrouble.unfit => (
                s.t('stripe.unfit.title',
                    {'band': stripeBandName(s, app.displayName)}),
                s.t('stripe.unfit.body', {'hint': hint}),
              ),
            StripeKeyTrouble.dead => (
                s.t('stripe.dead.title'),
                s.t(
                    guest
                        ? 'stripe.dead.body_guest'
                        : verified
                            ? 'stripe.dead.body'
                            : 'stripe.dead.body_unverified',
                    {'hint': hint}),
              ),
            null => (
                s.t('stripe.sheet.title'),
                guest && !unmoved
                    ? s.t('stripe.sheet.body_guest')
                    : others != null && others.isEmpty
                        ? s.t('stripe.sheet.nowhere')
                        : verified
                            ? s.t('stripe.sheet.body')
                            : s.t('stripe.sheet.body_unverified'),
              ),
          };
    final text = TextStyle(
      fontFamily: kFontBody,
      fontSize: 14,
      height: 1.5,
      color: c.textSecondary,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: outfitStyle(20, c.text, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(body, style: text),
            if (!venue &&
                !newFlow &&
                !create &&
                trouble == null &&
                !guest) ...[
              if (others == null) ...[
                const SizedBox(height: 10),
                Text(s.t('stripe.sheet.unknown'), style: text),
              ] else if (others.isNotEmpty) ...[
                const SizedBox(height: 14),
                _DeviceBox(devices: others),
              ],
            ],
            const SizedBox(height: 18),
            if (venue)
              LtPrimaryButton(
                label: s.t('stripe.venue.ok'),
                onPressed: () => Navigator.of(context).pop(),
              )
            else if (newFlow)
              StripeTwoWays(
                onGet: app.artist == ArtistKind.signedIn &&
                        !noPermission &&
                        !unmoved
                    ? () => choose(_SheetChoice.get)
                    : null,
                onCreate: () => choose(_SheetChoice.create),
              )
            else if (create || unmoved)
              LtPrimaryButton(
                label: s.t('onboarding.connect.title'),
                onPressed: () => choose(_SheetChoice.create),
              )
            else if (canGet) ...[
              LtPrimaryButton(
                label: s.t('stripe.sheet.get'),
                icon: Icons.qr_code_rounded,
                onPressed: () => choose(_SheetChoice.get),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => choose(_SheetChoice.paste),
                child: Text(paste),
              ),
            ] else
              LtPrimaryButton(
                label: paste,
                onPressed: () => choose(_SheetChoice.paste),
              ),
            if (!venue && !create && trouble != null) ...[
              const SizedBox(height: 10),
              LtDangerButton(
                label: s.t('stripe.unfit.remove'),
                icon: Icons.delete_outline_rounded,
                onPressed: () => choose(_SheetChoice.remove),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Your key is on", and the devices.
class _DeviceBox extends StatelessWidget {
  const _DeviceBox({required this.devices});

  final List<DeviceInfo> devices;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LtSectionLabel(s.t('stripe.sheet.where')),
          for (final (i, device) in devices.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            LtRow(
              icon: devicePlatformIcon(device.platform),
              title: deviceName(s, device),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens 3c by itself, once per tip link, when the check found that the key on
/// this device does not fit. [active] while Home is in front and nothing else
/// has the artist's attention.
class StripeUnfitNotice extends ConsumerStatefulWidget {
  const StripeUnfitNotice({super.key, required this.active});

  final bool active;

  @override
  ConsumerState<StripeUnfitNotice> createState() => _StripeUnfitNoticeState();
}

class _StripeUnfitNoticeState extends ConsumerState<StripeUnfitNotice> {
  bool _open = false;

  Future<void> _tell() async {
    if (_open || !mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    final app = ref.read(appStateProvider);
    final link = app.tipJar?.paymentLinkId;
    final notes =
        ref.read(localStoreProvider).readStripeDeviceState(app.accountId);
    if (app.stripeKeyTrouble != StripeKeyTrouble.unfit ||
        link == null ||
        notes.unfitTold == link) {
      return;
    }
    _open = true;
    await tellStripeKeyIsNoUse(context, ref);
    _open = false;
  }

  @override
  Widget build(BuildContext context) {
    final unfit = ref.watch(appStateProvider.select((app) =>
        !app.demo && app.stripeKeyTrouble == StripeKeyTrouble.unfit));
    // Watched through the route, so coming back to Home asks again.
    final current = ModalRoute.of(context)?.isCurrent ?? false;
    if (unfit &&
        current &&
        widget.active &&
        !ref.watch(venueModeActiveProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
    }
    return const SizedBox.shrink();
  }
}
