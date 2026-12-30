import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/device_registry.dart';
import '../../data/stripe/stripe_clean_up.dart';
import '../../data/stripe/stripe_client.dart';
import '../../domain/band_account.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/device_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/profile_move.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/route_depth.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/stripe_leftovers.dart';
import '../../state/venue_providers.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/page_task.dart';
import '../account/signed_out_dialog.dart';
import 'stripe_clean_up_list.dart';
import 'stripe_get_key_screen.dart';
import 'stripe_key_sheet.dart';
import 'stripe_send_key_screen.dart';
import 'stripe_steps_screen.dart';
import 'stripe_widgets.dart';

/// The warnings before a Stripe key is lost, and what an artist has to clean
/// up in Stripe themselves.

/// The bands of the open account whose key is on this device and on no other,
/// as far as that is known.
class StripeKeysAtStake {
  const StripeKeysAtStake(this.bands,
      {required this.known, required this.verified});

  final List<BandAccount> bands;

  /// False when the device list could not be read: then these are all bands
  /// with a key here.
  final bool known;

  /// Stripe reports the tips of all of them to the server.
  final bool verified;
}

Future<StripeKeysAtStake?> stripeKeysAtStake(WidgetRef ref) async {
  final uid = ref.read(authControllerProvider).user?.uid;
  if (uid == null || ref.read(artistKindProvider) != ArtistKind.signedIn) {
    return null;
  }
  final repo = ref.read(accountDataRepositoryProvider);
  final secure = ref.read(secureStoreProvider);
  final here = <BandAccount>[];
  final noted = ref.read(localStoreProvider).readStripeKeyBands(uid);
  final keys = ref.read(stripeKeyProvider.notifier);
  for (final band in repo.listBands()) {
    // A key Stripe refused is no loss, and no use to another device.
    if (!noted.contains(band.id) || keys.refused(band.id)) continue;
    try {
      final key = await secure.readDeviceKey(band.id);
      if (key == null || !keys.fits(band.id, key)) continue;
    } catch (_) {
      // Locked keychain: there is a key, only not readable now.
    }
    here.add(band);
  }
  if (here.isEmpty) return null;

  List<DeviceInfo>? devices;
  // Asked for and not taken from [devicesProvider]: that one rests while a page
  // covers the first screen, and a key may have been sent since.
  try {
    devices = await ref
        .read(deviceRegistryProvider)
        .listDevices(uid)
        .timeout(const Duration(seconds: 4));
  } catch (_) {}
  // This device is always in its own list. Without it the list is not one.
  if (devices != null && !devices.any((device) => device.isCurrent)) {
    devices = null;
  }
  final alone = devices == null
      ? here
      : [
          for (final band in here)
            if (!devices.any((device) =>
                !device.isCurrent && device.hasStripeKey(band.id)))
              band,
        ];
  if (alone.isEmpty) return null;
  return StripeKeysAtStake(
    alone,
    known: devices != null,
    verified: alone.every(
        (band) => repo.readStripeConnection(band.id)?.verified ?? false),
  );
}

/// Asks before something that takes the keys off this device, with the box of
/// 6a in it when there is one to lose. Comes back after a key was sent
/// elsewhere, with the bands that are left. [wipe] for the dialog that changes
/// what the device is.
Future<T?> askWithStripeKeysAtStake<T>(
  BuildContext context,
  WidgetRef ref, {
  bool wipe = false,
  required Widget Function(BuildContext context, Widget? warning) builder,
}) async {
  final world = ref.read(rootWorldProvider);
  while (true) {
    final stake = await stripeKeysAtStake(ref);
    if (!context.mounted) return null;
    var send = false;
    final answer = await showDialog<T>(
      context: context,
      builder: (context) => builder(
        context,
        stake == null
            ? null
            : StripeKeysAtStakeBox(
                stake,
                wipe: wipe,
                onSend: () {
                  send = true;
                  Navigator.of(context).pop();
                },
              ),
      ),
    );
    if (!send) return answer;
    if (!context.mounted) return null;
    await openSendStripeKey(context, ref);
    // Another account by now: the question was not about that one.
    if (!context.mounted || ref.read(rootWorldProvider) != world) return null;
  }
}

/// The yellow box of 6a.
class StripeKeysAtStakeBox extends StatelessWidget {
  const StripeKeysAtStakeBox(this.stake,
      {super.key, this.wipe = false, required this.onSend});

  final StripeKeysAtStake stake;
  final bool wipe;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final body = !stake.known
        ? 'stripe.warn.signout_body_unknown'
        : wipe
            ? 'stripe.warn.wipe_body'
            : stake.verified
                ? 'stripe.warn.signout_body'
                : 'stripe.warn.signout_body_unverified';
    return StripeNotice(
      icon: Icons.warning_amber_rounded,
      title: s.t(stake.known
          ? 'stripe.warn.signout_title'
          : 'stripe.warn.revoke_title'),
      body: s.t(body, {
        'bands': joinNames(s,
            [for (final band in stake.bands) stripeBandName(s, band.name)]),
      }),
      link: s.t('stripe.row.send'),
      onLink: onSend,
    );
  }
}

/// A dialog's text with a warning box below it when there is something to warn
/// about.
class DialogWithWarning extends StatelessWidget {
  const DialogWithWarning(this.text, {super.key, this.warning});

  final String text;
  final Widget? warning;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (warning != null) ...[const SizedBox(height: 16), warning!],
        ],
      );
}

// --- A device that is gone ---

/// The keys a device to revoke holds: band by band, the last four characters.
typedef LostStripeKeys = List<({BandAccount band, String tail})>;

LostStripeKeys lostStripeKeys(WidgetRef ref, DeviceInfo device) => [
      for (final band in ref.read(accountDataRepositoryProvider).listBands())
        if (device.hasStripeKey(band.id))
          (band: band, tail: device.stripeKeyHints[band.id] ?? ''),
    ];

String _hints(AppLocalizations s, LostStripeKeys lost) => joinNames(
    s, {for (final key in lost) stripeHint(key.tail)}.toList());

bool _allVerified(WidgetRef ref, LostStripeKeys lost) {
  final repo = ref.read(accountDataRepositoryProvider);
  return lost.every(
      (key) => repo.readStripeConnection(key.band.id)?.verified ?? false);
}

/// The yellow box of 6b. Null when the device has no key.
Widget? revokeStripeWarning(
    BuildContext context, WidgetRef ref, LostStripeKeys lost) {
  if (lost.isEmpty) return null;
  final s = context.s;
  return StripeNotice(
    icon: Icons.warning_amber_rounded,
    title: s.t('stripe.warn.revoke_title'),
    body: s.t(
        _allVerified(ref, lost)
            ? 'stripe.warn.revoke_body'
            : 'stripe.warn.revoke_body_unverified',
        {'hint': _hints(s, lost)}),
  );
}

/// 6c: after the revoke, offers to replace the keys that were on the devices.
/// Comes back after each replaced key with the ones that are left.
Future<void> offerToReplaceStripeKeys(
  BuildContext context,
  WidgetRef ref, {
  required List<String> devices,
  required LostStripeKeys lost,
}) async {
  var left = lost;
  while (left.isNotEmpty) {
    if (!context.mounted) return;
    final verified = _allVerified(ref, left);
    final replace = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = context.s;
        return AlertDialog(
          constraints: const BoxConstraints(maxWidth: 440),
          scrollable: true,
          title: Text(devices.length == 1
              ? s.t('stripe.warn.after_title', {'device': devices.single})
              : s.t('stripe.warn.after_title_many',
                  {'devices': joinNames(s, devices)})),
          content: Text(s.t(
              verified
                  ? 'stripe.warn.after_body'
                  : 'stripe.warn.after_body_unverified',
              {'hint': _hints(s, left)})),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(s.t('stripe.warn.after_no')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(s.t('stripe.card.button')),
            ),
          ],
        );
      },
    );
    if (replace != true || !context.mounted) return;
    final next = left.first;
    if (ref.read(appStateProvider).accountId != next.band.id) {
      await ref.read(appStateProvider.notifier).switchAccount(next.band.id);
      if (!context.mounted ||
          ref.read(appStateProvider).accountId != next.band.id) {
        return;
      }
    }
    final replaced =
        await openStripeSteps(context, oldKeyTail: next.tail);
    if (replaced) left = left.sublist(1);
  }
}

// --- Disconnecting ---

/// "Disconnect Stripe", from the question to what is left to do. True when the
/// band is disconnected. Throws the app's Stripe exceptions with nothing
/// changed. [onBusy] says when it works, and when it asks the artist instead.
/// [confirmed] when the artist has answered the first question before.
Future<bool> disconnectStripeWithQuestions(
  BuildContext context,
  WidgetRef ref, {
  required ValueChanged<bool> onBusy,
  bool confirmed = false,
}) async {
  if (ref.read(venueModeActiveProvider)) {
    await showStripeKeySheet(context, ref);
    return false;
  }
  final bandId = ref.read(appStateProvider).accountId;
  // The account would keep what is switched off here.
  onBusy(true);
  if (!await ensureSignedIn(context, ref, asks: true) || !context.mounted) {
    return false;
  }
  final app = ref.read(appStateProvider);
  if (app.accountId != bandId) return false;
  onBusy(false);
  final notifier = ref.read(appStateProvider.notifier);
  if (app.canChangeStripe) {
    if (!confirmed && !await _confirmDisconnect(context)) return false;
    if (!context.mounted) return false;
    onBusy(true);
    try {
      return await _disconnect(context, ref, app.accountId);
    } on StripeApiException catch (e) {
      // Stripe turned the key down, so it cannot clean up.
      if (e.statusCode != 401) rethrow;
      // The rest is about the band that was open, and its key.
      if (!context.mounted ||
          ref.read(appStateProvider).accountId != app.accountId) {
        return false;
      }
      // The band got another key meanwhile, with which it can work.
      if (ref.read(appStateProvider).keyInUse != app.keyInUse) rethrow;
      notifier.stripeKeyRefused(app.keyInUse);
    }
  }
  // With nothing left at Stripe, the key makes no difference.
  final nothingStays = app.tipLinkOff &&
      (await ref.read(stripeKeyProvider.notifier).cleanUpFor(app.accountId))
          .all
          .isEmpty;
  if (!context.mounted) return false;
  if (!nothingStays && !await _confirmWithoutKey(context, ref)) return false;
  if (!context.mounted) return false;
  onBusy(true);
  return _disconnect(context, ref, app.accountId);
}

/// On Home while a disconnect is not finished and the tip link is already off.
/// The app goes on by itself when it can ([StripeKeyController.settleLeftovers]);
/// this is for when it cannot.
class StripeDisconnectCard extends ConsumerStatefulWidget {
  const StripeDisconnectCard({super.key});

  @override
  ConsumerState<StripeDisconnectCard> createState() =>
      _StripeDisconnectCardState();
}

class _StripeDisconnectCardState extends ConsumerState<StripeDisconnectCard> {
  final _task = PageTask();
  bool _busy = false;

  Future<void> _finish() async {
    // The card goes when it is done.
    final messenger = ScaffoldMessenger.of(context);
    final s = context.s;
    void say(String key) => messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(s.t(key))));
    try {
      final done = await disconnectStripeWithQuestions(context, ref,
          confirmed: true, onBusy: (busy) => setState(() => _busy = busy));
      if (done) say('settings.stripe_key.disconnected_snack');
    } catch (e) {
      // This card stands as long as the link is off.
      final off = e is StripeTipLinkOff ||
          mounted && ref.read(appStateProvider).tipLinkOff;
      say(off ? 'stripe.disconnect_link_off' : 'stripe.disconnect_failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return StripeNotice(
      icon: Icons.link_off_rounded,
      title: s.t('stripe.card_link_off.title'),
      body: s.t('stripe.card_link_off.body'),
      action: s.t('stripe.card_link_off.button'),
      onAction: _busy ? null : () => _task.run(context, _finish),
      link: s.t('onboarding.connect.title'),
      onLink: _busy ? null : () => openStripeSteps(context),
    );
  }
}

Future<bool> _disconnect(
    BuildContext context, WidgetRef ref, String bandId) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final data = ref.read(accountDataRepositoryProvider);
  final keys = ref.read(stripeKeyProvider.notifier);
  final leftovers = ref.read(stripeLeftoversProvider.notifier);
  // It can have ended while a question was open. An artist who has answered can
  // leave the page: the work goes on, unless another account is open by now.
  if (!await ensureSignedIn(context, ref, asks: true) ||
      container.read(accountDataRepositoryProvider) != data) {
    return false;
  }
  final kept = await keys.disconnect(bandId);
  if (kept == null) return true;
  final answered =
      context.mounted && await askStripeCleanUp(context, ref, [kept]);
  if (!answered) await leftovers.release(kept);
  return true;
}

/// Today's question.
Future<bool> _confirmDisconnect(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.s.t('settings.stripe_key.disconnect_title')),
        content: Text(context.s.t('settings.stripe_key.disconnect_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.s.t('settings.stripe_key.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.s.t('settings.stripe_key.disconnect_confirm')),
          ),
        ],
      ),
    ) ??
    false;

enum _WithoutKey { get, create, anyway }

/// 6d, or 6f when no other device has the key. True for "Disconnect anyway".
/// Whether a band that has not moved has a webhook shows only afterwards, so
/// its row is missing here.
Future<bool> _confirmWithoutKey(BuildContext context, WidgetRef ref) async {
  final app = ref.read(appStateProvider);
  final choice = await showDialog<_WithoutKey>(
    context: context,
    builder: (context) {
      final s = context.s;
      return AlertDialog(
        constraints: const BoxConstraints(maxWidth: 440),
        scrollable: true,
        title: Text(s.t('stripe.warn.disc_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.t('stripe.warn.disc_body')),
            StripeStaysRows(
              webhook: app.stripeConnection?.endpointId != null,
              links: !app.tipLinkOff ||
                  app.band.songRequests.stripeLinkTargets.isNotEmpty,
            ),
            const SizedBox(height: 18),
            Consumer(builder: (context, ref, _) {
              final get = devicesToAskForKey(ref.watch(devicesProvider), app)
                      ?.isNotEmpty ??
                  false;
              return LtPrimaryButton(
                label: s.t(get ? 'stripe.warn.disc_get' : 'stripe.card.button'),
                onPressed: () => Navigator.of(context)
                    .pop(get ? _WithoutKey.get : _WithoutKey.create),
              );
            }),
            const SizedBox(height: 10),
            LtDangerButton(
              label: s.t('stripe.warn.disc_go'),
              onPressed: () => Navigator.of(context).pop(_WithoutKey.anyway),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('common.cancel')),
            ),
          ],
        ),
      );
    },
  );
  if (choice == _WithoutKey.anyway) return true;
  if (choice != null && context.mounted) {
    await (choice == _WithoutKey.get
        ? openGetStripeKey(context, ref, toDisconnect: true)
        : openStripeSteps(context));
  }
  return false;
}

/// What stays at Stripe, in the words of a dialog that asks before.
class StripeStaysRows extends StatelessWidget {
  const StripeStaysRows({super.key, required this.webhook, this.links = true});

  final bool webhook;
  final bool links;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final text in [
          if (webhook) s.t('stripe.warn.disc_hook'),
          if (links) s.t('stripe.warn.disc_links'),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Icon(Icons.link_off_rounded, size: 18, color: c.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 13,
                      height: 1.35,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The part of a delete dialog about bands this device cannot clean up at
/// Stripe. Null when there are none.
Widget? deleteStripeWarning(BuildContext context, List<StripeCleanUp> cleanUps) {
  final stuck = [
    for (final cleanUp in cleanUps)
      if (!cleanUp.possible && !cleanUp.all.isEmpty) cleanUp.all,
  ];
  if (stuck.isEmpty) return null;
  final s = context.s;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(s.t('stripe.warn.delete_body', {
        'bands': joinNames(
            s, [for (final band in stuck) stripeBandName(s, band.bandName)]),
      })),
      StripeStaysRows(webhook: stuck.any((band) => band.webhook != null)),
    ],
  );
}

/// Opens the list "Clean up in Stripe" by itself after a deletion or a change
/// of the Stripe account, above whichever screen the app lands on. Another
/// account in the app closes everything above the first screen, the list
/// included, so it comes back until the artist has closed it. From then on only
/// [StripeCleanUpCard] opens it.
///
/// Never during a set of this device: the list waits until the set is over and
/// the artist is back on the first screen.
class StripeLeftoversHost extends ConsumerStatefulWidget {
  const StripeLeftoversHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StripeLeftoversHost> createState() =>
      _StripeLeftoversHostState();
}

class _StripeLeftoversHostState extends ConsumerState<StripeLeftoversHost>
    with WidgetsBindingObserver {
  bool _open = false;

  /// A set held the list back.
  bool _waited = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _look();
  }

  void _look() {
    if (!mounted) return;
    unawaited(ref.read(stripeLeftoversProvider.notifier).show());
    _settle(ask: true);
  }

  void _settle({bool ask = false}) => unawaited(
      ref.read(stripeKeyProvider.notifier).settleLeftovers(ask: ask));

  void _tellAccountGone() {
    final kept = ref.read(profileMoveProvider.notifier).takeKept();
    ScaffoldMessenger.of(context)
      // It takes back that nobody knows whether the account was deleted.
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text([
          context.s.t('settings.sign_in_methods.deleted_snack'),
          if (kept != null) context.s.t(kept),
        ].join('\n\n')),
        // As long as after a normal deletion.
        duration: Duration(seconds: kept == null ? 10 : 15),
      ));
  }

  Future<void> _show() async {
    if (_open) return;
    _open = true;
    while (mounted) {
      final left = stillToCleanUp(ref.read(stripeLeftoversProvider),
          stripeInUse(ref.read(accountDataRepositoryProvider)));
      if (left.every((kept) => kept.later)) break;
      // Also a set that the app was closed in and that can go on.
      if (ref.read(liveSessionProvider) != null ||
          ref.read(storedSessionProvider) != null) {
        _waited = true;
        break;
      }
      // The summary of the set comes first.
      if (_waited && ref.read(routeDepthProvider) != 0) break;
      _waited = false;
      await askStripeCleanUp(context, ref, left, deleted: true);
    }
    _open = false;
  }

  void _showAfterSet() {
    if (!_waited) return;
    // Not now: the end of a set closes its stage and opens its summary.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => unawaited(_show()))
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(stripeLeftoversProvider, (_, _) => unawaited(_show()));
    ref.listen(liveSessionProvider.select((live) => live != null),
        (_, _) => _showAfterSet());
    ref.listen(storedSessionProvider, (_, _) => _showAfterSet());
    ref.listen(routeDepthProvider, (_, _) => _showAfterSet());
    ref.listen(authControllerProvider.select((auth) => auth.user?.uid),
        (_, _) => _look());
    ref.listen(accountClosingProvider,
        (_, _) => unwindToRoot(Navigator.of(context)));
    ref.listen(accountGoneProvider, (_, _) => _tellAccountGone());
    // What the server did after a lost answer arrives like any other change.
    ref.listen(repoRevisionProvider, (_, _) {
      _settle();
      // A list waits for what the bands use, see [stillToCleanUp].
      if (ref.read(stripeLeftoversProvider).isNotEmpty) unawaited(_show());
    });
    return widget.child;
  }
}
