import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/firebase/device_registry.dart';
import '../../data/stripe/key_transfer.dart';
import '../../data/stripe/stripe_client.dart';
import '../../data/stripe/stripe_connector.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device_providers.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/code_scanner.dart';
import '../../widgets/lt_ui.dart';
import 'stripe_key_sheet.dart';
import 'stripe_steps_screen.dart';
import 'stripe_transfer_widgets.dart';
import 'stripe_widgets.dart';

/// Brings the open band's Stripe key here from another of the artist's
/// devices. True once this device has a key, that one or a pasted one.
Future<bool> openGetStripeKey(BuildContext context, WidgetRef ref) async {
  if (ref.read(artistKindProvider) != ArtistKind.signedIn ||
      ref.read(venueModeActiveProvider)) {
    await showStripeKeySheet(context, ref);
    return false;
  }
  return await Navigator.of(context).push(
        RootBoundRoute<bool>(builder: (_) => const StripeGetKeyScreen()),
      ) ??
      false;
}

enum _Phase {
  /// Asking for a code, or answering one.
  busy,

  /// 4b.
  showing,

  /// 4c.
  scanning,

  /// Scanned: the other device asks the artist.
  waiting,
  checking,

  /// 4e.
  done,

  /// 4h.
  unfit,

  /// The key is here, but could not be checked.
  unchecked,

  /// 5e.
  noCamera,

  /// The code led nowhere; [_StripeGetKeyScreenState._error] says why.
  failed,
}

/// The device that needs the key. It always writes the request, whether it
/// shows the code or scans it, and removes it again whatever comes of it.
class StripeGetKeyScreen extends ConsumerStatefulWidget {
  const StripeGetKeyScreen({super.key});

  @override
  ConsumerState<StripeGetKeyScreen> createState() => _StripeGetKeyScreenState();
}

class _StripeGetKeyScreenState extends ConsumerState<StripeGetKeyScreen> {
  // The account and the band this was opened for. The page goes when either
  // changes.
  late final KeyTransfers? _transfers;
  late final StripeKeyController _keys;
  late final String _bandId;

  _Phase _phase = _Phase.busy;
  String? _error;

  /// The request that is open. The page takes it with it.
  KeyTransferCode? _asked;
  DateTime _expiresAt = DateTime.now();
  StreamSubscription<String>? _answer;
  Timer? _expiry;

  /// A key that arrived and is not checked yet. In memory only.
  String? _arrived;
  String? _checkError;

  @override
  void initState() {
    super.initState();
    _transfers = ref.read(keyTransfersProvider);
    _keys = ref.read(stripeKeyProvider.notifier);
    _bandId = ref.read(appStateProvider).accountId;
    final from =
        devicesToAskForKey(ref.read(devicesProvider), ref.read(appStateProvider));
    // No device with the key can scan, so this one does.
    if (ref.read(scannerAvailableProvider) &&
        !(from?.firstOrNull?.canScan ?? true)) {
      _phase = _Phase.scanning;
    } else {
      unawaited(_show());
    }
  }

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  void _forget() {
    unawaited(_answer?.cancel());
    _answer = null;
    _expiry?.cancel();
    final asked = _asked;
    _asked = null;
    if (asked != null) unawaited(_transfers?.forget(asked));
  }

  void _enter(_Phase phase, {String? error}) => setState(() {
        _phase = phase;
        _error = error;
      });

  void _expired() {
    _forget();
    if (mounted) {
      _enter(_Phase.failed, error: context.s.t('stripe.code.expired'));
    }
  }

  void _showNewCode() => unawaited(_show());

  Future<void> _show() => _ask(KeyTransferCode.fresh(), then: _Phase.showing);

  void _scan() {
    _forget();
    _enter(_Phase.scanning);
  }

  void _onCode(String raw) {
    final code = KeyTransferCode.parse(raw);
    if (code == null) {
      _enter(_Phase.failed, error: context.s.t('stripe.code.wrong_get'));
    } else {
      unawaited(_ask(code, then: _Phase.waiting));
    }
  }

  Future<void> _ask(KeyTransferCode code, {required _Phase then}) async {
    _forget();
    if (_phase != _Phase.busy) _enter(_Phase.busy);
    final transfers = _transfers;
    final expiresAt = DateTime.now().add(kKeyTransferLifetime);
    try {
      if (transfers == null) {
        throw const KeyTransferException(KeyTransferFailure.offline);
      }
      await transfers.request(code, bandId: _bandId);
    } on KeyTransferException catch (e) {
      if (mounted) {
        _enter(_Phase.failed, error: keyTransferError(context.s, e));
      }
      return;
    }
    if (!mounted) {
      unawaited(transfers.forget(code));
      return;
    }
    _asked = code;
    _expiresAt = expiresAt;
    _expiry = Timer(expiresAt.difference(DateTime.now()), _expired);
    _answer = transfers.sealed(code).listen(
          (sealed) => unawaited(_open(code, sealed)),
          // The rules stop serving the request once its time is over.
          onError: (Object _) => _expired(),
        );
    _enter(then);
  }

  Future<void> _open(KeyTransferCode code, String sealed) async {
    // Before anything else: from here on nobody needs the request.
    _forget();
    _enter(_Phase.checking);
    final key =
        await KeyTransferCipher(code, uid: _transfers!.uid).open(sealed);
    if (key == null) {
      if (mounted) {
        _enter(_Phase.failed, error: context.s.t('stripe.code.unknown'));
      }
      return;
    }
    _arrived = key;
    await _check();
  }

  /// This device's own check, and only then the key is saved.
  Future<void> _check() async {
    final key = _arrived;
    if (key == null) return;
    if (mounted) _enter(_Phase.checking);
    _Phase next;
    String? error;
    try {
      await _keys.receive(_bandId, key);
      _arrived = null;
      next = _Phase.done;
    } on StripeConnectException catch (e) {
      final again = e.failure == StripeConnectFailure.offline ||
          e.failure == StripeConnectFailure.server;
      if (!again) _arrived = null;
      next = again ? _Phase.unchecked : _Phase.unfit;
      error = e.failure.name;
    } on StripeApiException {
      next = _Phase.unchecked;
      error = StripeConnectFailure.offline.name;
    } catch (_) {
      // A locked keychain, or our server.
      next = _Phase.unchecked;
      error = StripeConnectFailure.server.name;
    }
    if (!mounted) return;
    _checkError = error;
    _enter(next);
  }

  Future<void> _paste() async {
    final done = await openStripeSteps(context, paste: true);
    if (done && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final done = _phase == _Phase.done;
    return PopScope(
      // Whoever opened the page wants to know, also after the back arrow.
      canPop: !done,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) Navigator.of(context).pop(true);
      },
      child: TransferPage(
        title: s.t('stripe.get.title'),
        children: _body(context),
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final band = stripeBandName(s, app.displayName);
    final from = devicesToAskForKey(ref.watch(devicesProvider), app);
    final device =
        from == null || from.isEmpty ? null : deviceName(s, from.first);
    String intro(String key) => device == null
        ? s.t('${key}_any')
        : s.t(key, {'device': device});
    final newCode = LtPrimaryButton(
      label: s.t('settings.add_device.regenerate'),
      icon: Icons.refresh_rounded,
      onPressed: _showNewCode,
    );

    return switch (_phase) {
      _Phase.busy => const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      _Phase.showing => [
          TransferIntro(intro('stripe.get.intro')),
          TransferCodeCard(
            key: ValueKey(_asked?.id),
            code: _asked!,
            expiresAt: _expiresAt,
          ),
          const SizedBox(height: 14),
          if (ref.watch(scannerAvailableProvider))
            TextButton(
              onPressed: _scan,
              child: Text(s.t('stripe.get.use_camera'),
                  textAlign: TextAlign.center),
            ),
          TextButton(
            onPressed: _paste,
            child:
                Text(s.t('stripe.get.no_camera'), textAlign: TextAlign.center),
          ),
        ],
      _Phase.scanning => [
          TransferIntro(intro('stripe.get.scan_intro')),
          CodeScanner(
            onCode: _onCode,
            onUnavailable: () => _enter(_Phase.noCamera),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: _showNewCode,
            child: Text(s.t('stripe.send.show'), textAlign: TextAlign.center),
          ),
        ],
      _Phase.waiting => [
          TransferCard(
            title: s.t('stripe.get.waiting_title'),
            text: s.t('stripe.get.waiting_body', {'device': _ownName(s)}),
          ),
        ],
      _Phase.checking => [TransferCard(text: s.t('stripe.paste.checking'))],
      _Phase.done => [
          TransferCard(
            icon: Icons.check_circle_rounded,
            iconColor: c.success,
            title: s.t('stripe.get.done_title'),
            text: s.t('stripe.get.done_body', {'band': band}),
            children: [
              LtPrimaryButton(
                label: s.t('settings.add_device.done'),
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ],
      _Phase.unfit => [
          TransferCard(
            icon: Icons.error_outline_rounded,
            text: s.t('stripe.get.unfit', {'band': band}),
            children: [
              newCode,
              OutlinedButton(
                onPressed: _paste,
                child: Text(s.t('stripe.sheet.paste')),
              ),
            ],
          ),
        ],
      _Phase.unchecked => [
          TransferCard(
            icon: Icons.error_outline_rounded,
            text: s.t('stripe.error.$_checkError'),
            children: [
              LtPrimaryButton(
                label: s.t('stripe.late.retry'),
                onPressed: _check,
              ),
            ],
          ),
        ],
      _Phase.noCamera => [
          TransferCard(
            icon: Icons.no_photography_rounded,
            text: s.t('stripe.code.camera'),
            children: [
              LtPrimaryButton(
                label: s.t('stripe.code.show'),
                icon: Icons.qr_code_rounded,
                onPressed: _showNewCode,
              ),
            ],
          ),
        ],
      _Phase.failed => [
          TransferFailedCard(text: _error ?? '', button: newCode),
        ],
    };
  }

  /// What the other device calls this one.
  String _ownName(AppLocalizations s) {
    final own = (ref.watch(devicesProvider).value ?? const <DeviceInfo>[])
        .where((device) => device.isCurrent)
        .firstOrNull;
    return own == null
        ? s.t('settings.security.unnamed_device')
        : deviceName(s, own);
  }
}
