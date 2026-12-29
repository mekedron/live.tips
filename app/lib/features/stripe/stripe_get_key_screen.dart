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
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/code_scanner.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../first_start/start_widgets.dart';
import 'stripe_key_sheet.dart';
import 'stripe_steps_screen.dart';
import 'stripe_transfer_widgets.dart';
import 'stripe_widgets.dart';

/// Brings the open band's Stripe key here from another of the artist's
/// devices. True once this device has a key, that one or a pasted one.
///
/// Whoever gets a key wants the band on Stripe, so the app does not finish a
/// disconnect that was cut off any more. [toDisconnect] is the exception.
Future<bool> openGetStripeKey(BuildContext context, WidgetRef ref,
    {bool toDisconnect = false}) async {
  if (ref.read(artistKindProvider) != ArtistKind.signedIn ||
      ref.read(venueModeActiveProvider)) {
    await showStripeKeySheet(context, ref);
    return false;
  }
  if (!toDisconnect) {
    unawaited(ref.read(stripeKeyProvider.notifier).goesForKey());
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

  /// Neither this device nor one with the key can scan.
  noScanner,

  /// The code led nowhere; [_StripeGetKeyScreenState._error] says why.
  failed,
}

/// The device that needs the key. It always writes the request, whether it
/// shows the code or scans it, and removes it again whatever comes of it.
class StripeGetKeyScreen extends StatelessWidget {
  const StripeGetKeyScreen({super.key});

  @override
  Widget build(BuildContext context) => const SignedInOnly(
        child: _StripeGetKeyPage(),
      );
}

class _StripeGetKeyPage extends ConsumerStatefulWidget {
  const _StripeGetKeyPage();

  @override
  ConsumerState<_StripeGetKeyPage> createState() => _StripeGetKeyScreenState();
}

class _StripeGetKeyScreenState extends ConsumerState<_StripeGetKeyPage> {
  // The account and the band this was opened for. The page goes when either
  // changes.
  late final KeyTransfers? _transfers;
  late final StripeKeyController _keys;
  late final String _bandId;

  late final bool _newFlow = ref.read(newFlowProvider);

  _Phase _phase = _Phase.busy;
  String? _error;

  /// Whether this device scanned last, and not showed a code: that is what
  /// trying again means then.
  bool _scanned = false;

  /// Its camera did not open.
  bool _cameraOff = false;

  /// The request that is open. The page takes it with it.
  KeyTransferCode? _asked;
  DateTime _expiresAt = DateTime.now();
  StreamSubscription<String>? _answer;
  Timer? _expiry;

  /// A key that arrived and is not checked yet, and the transfer it came with.
  /// In memory only.
  ({String key, String transfer})? _arrived;
  String? _checkError;

  @override
  void initState() {
    super.initState();
    _transfers = ref.read(keyTransfersProvider);
    _keys = ref.read(stripeKeyProvider.notifier);
    _bandId = ref.read(appStateProvider).accountId;
    if (!_onlyWeScan) {
      unawaited(_show());
    } else if (ref.read(scannerAvailableProvider)) {
      _phase = _Phase.scanning;
      _scanned = true;
    } else {
      _phase = _Phase.noScanner;
    }
  }

  /// Whether no device with the key can scan, so that a code shown here is of
  /// no use.
  bool get _onlyWeScan {
    final from = devicesToAskForKey(
        ref.read(devicesProvider), ref.read(appStateProvider));
    return from != null && from.isNotEmpty && !from.first.canScan;
  }

  bool get _nobodyScans =>
      _onlyWeScan && (_cameraOff || !ref.read(scannerAvailableProvider));

  /// The key may reach a phone while this page is open, or leave it.
  void _devicesChanged() {
    if (_phase == _Phase.noScanner && !_nobodyScans) {
      _showNewCode();
    } else if (_phase == _Phase.showing && _nobodyScans) {
      _forget();
      _enter(_Phase.noScanner);
    } else if (_phase == _Phase.noCamera && _nobodyScans) {
      _enter(_Phase.noScanner);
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
      _enter(_Phase.failed, error: context.s.t(_newFlow ? 'start.key.expired' : 'stripe.code.expired'));
    }
  }

  void _showNewCode() => unawaited(_show());

  Future<void> _show() {
    _scanned = false;
    return _ask(KeyTransferCode.fresh(), then: _Phase.showing);
  }

  void _scan() {
    _forget();
    _scanned = true;
    _cameraOff = false;
    _enter(_Phase.scanning);
  }

  void _noCamera() {
    _cameraOff = true;
    _enter(_nobodyScans ? _Phase.noScanner : _Phase.noCamera);
  }

  void _onCode(String raw) {
    final code = KeyTransferCode.parse(raw);
    if (code == null) {
      _enter(_Phase.failed, error: context.s.t(_newFlow ? 'start.key.wrong_get' : 'stripe.code.wrong_get'));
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
      // The request may have arrived all the same, with only the answer lost.
      if (e.failure == KeyTransferFailure.offline) {
        unawaited(transfers?.forget(code));
      }
      if (mounted) {
        _enter(_Phase.failed, error: keyTransferError(context.s, e, newFlow: _newFlow));
      }
      return;
    }
    if (!mounted) {
      unawaited(transfers.forget(code));
      return;
    }
    if (then == _Phase.showing && _nobodyScans) {
      // The list of devices came, or changed, in the meantime.
      unawaited(transfers.forget(code));
      return _enter(_Phase.noScanner);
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
        _enter(_Phase.failed, error: context.s.t(_newFlow ? 'start.key.unknown' : 'stripe.code.unknown'));
      }
      return;
    }
    _arrived = (key: key, transfer: code.id);
    await _check();
  }

  /// This device's own check, and only then the key is saved.
  Future<void> _check() async {
    final arrived = _arrived;
    if (arrived == null) return;
    if (mounted) _enter(_Phase.checking);
    _Phase next;
    String? error;
    try {
      await _keys.receive(_bandId, arrived.key,
          transfer: arrived.transfer);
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
    // The new flow has no page to paste on without the way to a key.
    final done = await openStripeSteps(context, paste: !_newFlow);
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
      child: _newFlow
          ? _newPage(context)
          : TransferPage(
              title: s.t('stripe.get.title'),
              children: _body(context),
            ),
    );
  }

  /// The pages of the new flow, for a phone with the other one next to it.
  Widget _newPage(BuildContext context) {
    final s = context.s;
    final title = s.t('start.key.title');
    if (_phase == _Phase.done) {
      return StartPage(
        top: [
          const SizedBox(height: 56),
          const StartBadge(Icons.check_rounded, kind: StartBadgeKind.done),
          const SizedBox(height: 16),
          StartHeading(s.t('start.key.done_title'), centered: true),
          StartLead(s.t('start.key.done_body'), centered: true),
        ],
        bottom: [
          LtPrimaryButton(
            label: s.t('settings.add_device.done'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    }
    if (_phase != _Phase.showing && _phase != _Phase.scanning) {
      return TransferPage(title: title, children: _body(context));
    }
    ref.listen(devicesProvider, (_, _) => _devicesChanged());
    final showing = _phase == _Phase.showing;
    final steps = StartSteps([
      s.t('start.key.step_1'),
      s.t('start.key.step_2'),
      s.t(showing ? 'start.key.step_3' : 'start.key.step_3_scan'),
    ]);
    final code = showing
        ? TransferCodeCard(
            key: ValueKey(_asked?.id),
            code: _asked!,
            expiresAt: _expiresAt,
            left: 'start.add_phone.left',
          )
        // On a tablet held sideways the way on stays in sight below it.
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: CodeScanner(onCode: _onCode, onUnavailable: _noCamera),
            ),
          );
    final links = [
      if (showing && ref.watch(scannerAvailableProvider))
        StartTextButton(label: s.t('start.key.use_camera'), onPressed: _scan),
      if (!showing && !_onlyWeScan)
        StartTextButton(
            label: s.t('stripe.send.show'), onPressed: _showNewCode),
      const SizedBox(height: 8),
      StartNote(
        icon: Icons.help_outline_rounded,
        text: s.t('start.key.no_button'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: _paste,
        child: Text(s.t('start.key.create'), textAlign: TextAlign.center),
      ),
    ];
    return StartPage(
      title: title,
      top: [steps, const SizedBox(height: 14), code],
      bottom: links,
      sideways: (left: [steps, ...links], right: [code]),
    );
  }

  List<Widget> _body(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final band = stripeBandName(s, app.displayName);
    ref.listen(devicesProvider, (_, _) => _devicesChanged());
    final from = devicesToAskForKey(ref.watch(devicesProvider), app);
    final device =
        from == null || from.isEmpty ? null : deviceName(s, from.first);
    String intro(String key) => device == null
        ? s.t('${key}_any')
        : s.t(key, {'device': device});
    final create = s.t(_newFlow ? 'start.key.create' : 'stripe.sheet.paste');
    final again = TransferAgainButton(
      scanned: _scanned,
      onPressed: _scanned ? _scan : _showNewCode,
    );
    Widget link(String key, VoidCallback onPressed) => TextButton(
          onPressed: onPressed,
          child: Text(s.t(key), textAlign: TextAlign.center),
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
            link('stripe.get.use_camera', _scan),
          link('stripe.get.no_camera', _paste),
        ],
      _Phase.scanning => [
          TransferIntro(intro('stripe.get.scan_intro')),
          CodeScanner(
            onCode: _onCode,
            onUnavailable: _noCamera,
          ),
          const SizedBox(height: 14),
          if (_onlyWeScan)
            link('stripe.get.no_camera', _paste)
          else
            link('stripe.send.show', _showNewCode),
        ],
      _Phase.waiting => [
          TransferCard(
            title: s.t(_newFlow
                ? 'start.key.waiting_title'
                : 'stripe.get.waiting_title'),
            text: s.t(
                _newFlow
                    ? 'start.key.waiting_body'
                    : 'stripe.get.waiting_body',
                {'device': _ownName(s)}),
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
            text: s.t(_newFlow ? 'start.key.unfit' : 'stripe.get.unfit',
                {'band': band}),
            children: [
              again,
              OutlinedButton(
                onPressed: _paste,
                child: Text(create),
              ),
            ],
          ),
        ],
      _Phase.unchecked => [
          TransferCard(
            icon: Icons.error_outline_rounded,
            text: s.t(_newFlow
                ? 'start.key.$_checkError'
                : 'stripe.error.$_checkError'),
            children: [
              LtPrimaryButton(
                label: s.t('stripe.late.retry'),
                onPressed: _check,
              ),
            ],
          ),
        ],
      _Phase.noCamera => [
          TransferNoCameraCard(onShow: _showNewCode, onScan: _scan),
        ],
      // Its camera did not open, and no other device can scan.
      _Phase.noScanner when ref.watch(scannerAvailableProvider) => [
          TransferCard(
            icon: Icons.no_photography_rounded,
            text: s.t('stripe.get.camera_needed', {'device': ?device}),
            children: [
              TransferAgainButton(scanned: true, onPressed: _scan),
              OutlinedButton(
                onPressed: _paste,
                child: Text(create),
              ),
            ],
          ),
        ],
      _Phase.noScanner => [
          TransferCard(
            icon: Icons.no_photography_rounded,
            text: !_newFlow
                ? s.t('stripe.get.no_scanner', {'device': ?device})
                : device == null
                    ? s.t('start.key.no_scanner_any')
                    : s.t('start.key.no_scanner', {'device': device}),
            children: [
              LtPrimaryButton(
                label: create,
                onPressed: _paste,
              ),
            ],
          ),
        ],
      _Phase.failed => [
          TransferFailedCard(
            text: _error ?? '',
            button: again,
            // The other phone may have no key at all.
            other: _newFlow
                ? OutlinedButton(onPressed: _paste, child: Text(create))
                : null,
          ),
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
