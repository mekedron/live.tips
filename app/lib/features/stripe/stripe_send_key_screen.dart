import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/stripe/key_transfer.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/code_scanner.dart';
import '../../widgets/lt_ui.dart';
import 'stripe_key_sheet.dart';
import 'stripe_transfer_widgets.dart';
import 'stripe_widgets.dart';

/// Hands a Stripe key of this device to another of the artist's devices. That
/// device says for which band.
Future<void> openSendStripeKey(BuildContext context, WidgetRef ref) async {
  if (ref.read(artistKindProvider) != ArtistKind.signedIn ||
      ref.read(venueModeActiveProvider)) {
    return showStripeKeySheet(context, ref);
  }
  await Navigator.of(context).push(
    RootBoundRoute<void>(builder: (_) => const StripeSendKeyScreen()),
  );
}

enum _Phase {
  /// 5b.
  scanning,

  /// The other device scans.
  showing,

  /// Reading who asks.
  busy,

  /// 5c.
  confirming,
  sending,

  /// 5i.
  waiting,

  /// 5j. Still listening: a late confirmation counts.
  unconfirmed,

  /// 5d.
  done,

  /// 5e.
  noCamera,

  /// 5f.
  venue,

  /// The key it was asked for is not here.
  noKey,

  /// [_StripeSendKeyScreenState._error] says why.
  failed,
}

/// The device that has the key. It never sends it without the artist's yes to
/// the question that names the device.
class StripeSendKeyScreen extends ConsumerStatefulWidget {
  const StripeSendKeyScreen({super.key});

  @override
  ConsumerState<StripeSendKeyScreen> createState() =>
      _StripeSendKeyScreenState();
}

class _StripeSendKeyScreenState extends ConsumerState<StripeSendKeyScreen> {
  late final KeyTransfers? _transfers;
  late final StripeKeyController _keys;

  late final bool _newFlow = ref.read(newFlowProvider);

  late _Phase _phase;

  /// Whether this device scanned last, and not showed a code: that is what
  /// trying again means then.
  bool _scanned = false;
  String? _error;
  KeyTransferCode? _code;
  DateTime _expiresAt = DateTime.now();
  KeyTransferRequest? _request;
  String _device = '';
  String _band = '';

  /// A request to the code shown here, then the other device's confirmation.
  StreamSubscription<void>? _sub;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _transfers = ref.read(keyTransfersProvider);
    _keys = ref.read(stripeKeyProvider.notifier);
    ref.read(scannerAvailableProvider) ? _scan() : _show();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    unawaited(_sub?.cancel());
    _sub = null;
    _timer?.cancel();
    _timer = null;
  }

  void _scan() {
    _stop();
    _scanned = true;
    _phase = _Phase.scanning;
  }

  void _restart() => setState(_scanned ? _scan : _show);

  void _enter(_Phase phase, {String? error}) => setState(() {
        _phase = phase;
        _error = error;
      });

  void _fail(String text) => _enter(_Phase.failed, error: text);

  void _show() {
    _stop();
    _scanned = false;
    final code = KeyTransferCode.fresh();
    _code = code;
    _expiresAt = DateTime.now().add(kKeyTransferLifetime);
    _phase = _Phase.showing;
    _timer = Timer(kKeyTransferLifetime, _expired);
    _sub = _transfers?.requested(code).listen(
          (_) => unawaited(_look(code)),
          onError: (Object _) => _expired(),
        );
  }

  void _expired() {
    _stop();
    if (mounted) _fail(context.s.t(_newFlow ? 'start.key.expired' : 'stripe.code.expired'));
  }

  void _onCode(String raw) {
    final code = KeyTransferCode.parse(raw);
    if (code == null) return _fail(context.s.t(_newFlow ? 'start.key.wrong_send' : 'stripe.code.wrong'));
    unawaited(_look(code));
  }

  /// Who asks. Refused devices never get to the question.
  Future<void> _look(KeyTransferCode code) async {
    _stop();
    _enter(_Phase.busy);
    try {
      final transfers = _transfers;
      if (transfers == null) {
        throw const KeyTransferException(KeyTransferFailure.offline);
      }
      final request = await transfers.look(code);
      if (!mounted) return;
      final band = ref
          .read(accountDataRepositoryProvider)
          .listBands()
          .where((band) => band.id == request.bandId)
          .firstOrNull;
      if (band == null) {
        throw const KeyTransferException(KeyTransferFailure.unknown);
      }
      _code = code;
      _request = request;
      _band = stripeBandName(context.s, band.name);
      _device = deviceName(context.s, request.device);
      if (await _keys.workingKey(request.bandId) == null) {
        return _noKey();
      }
      if (mounted) _enter(_Phase.confirming);
    } on KeyTransferException catch (e) {
      _refused(e);
    }
  }

  void _noKey() {
    if (mounted) _enter(_Phase.noKey);
  }

  void _refused(KeyTransferException e) {
    if (!mounted) return;
    final device = e.device;
    if (e.failure == KeyTransferFailure.venue && device != null) {
      _device = deviceName(context.s, device);
      return _enter(_Phase.venue);
    }
    _fail(keyTransferError(context.s, e, newFlow: _newFlow));
  }

  Future<void> _send() async {
    final transfers = _transfers!;
    final request = _request!;
    _enter(_Phase.sending);
    final key = await _keys.workingKey(request.bandId);
    if (key == null) return _noKey();
    // Left while the keychain was read: the artist did not wait for it.
    if (!mounted) return;
    try {
      await transfers.send(_code!, key, to: request);
    } on KeyTransferException catch (e) {
      return _refused(e);
    }
    if (!mounted) return;
    _enter(_Phase.waiting);
    _timer = Timer(kKeyTransferLifetime, () => _enter(_Phase.unconfirmed));
    _sub = transfers
        .confirmed(_code!, request.device,
            bandId: request.bandId, stripeKey: key)
        .listen((_) {
      _stop();
      _enter(_Phase.done);
    }, onError: (Object _) {
      // Nothing is known then, which is what 5j says after its time.
    });
  }

  @override
  Widget build(BuildContext context) => TransferPage(
        title: context.s.t('stripe.send.title'),
        children: _body(context),
      );

  List<Widget> _body(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final names = {'device': _device, 'band': _band};
    void close() => Navigator.of(context).pop();
    final done = LtPrimaryButton(
        label: s.t('settings.add_device.done'), onPressed: close);

    return switch (_phase) {
      _Phase.scanning => [
          TransferIntro(s.t(_newFlow ? 'start.key.send_intro' : 'stripe.send.intro')),
          CodeScanner(
            onCode: _onCode,
            onUnavailable: () => _enter(_Phase.noCamera),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => setState(_show),
            child: Text(s.t('stripe.send.show'), textAlign: TextAlign.center),
          ),
        ],
      _Phase.showing => [
          TransferIntro(s.t(_newFlow ? 'start.key.send_show' : 'stripe.send.show_intro')),
          TransferCodeCard(
            key: ValueKey(_code!.id),
            code: _code!,
            expiresAt: _expiresAt,
            left: _newFlow
                ? 'start.add_phone.left'
                : 'settings.add_device.expires_in',
          ),
          const SizedBox(height: 18),
          if (!_newFlow) TransferIntro(s.t('stripe.send.show_hint')),
          if (ref.watch(scannerAvailableProvider))
            TextButton(
              onPressed: () => setState(_scan),
              child: Text(
                  s.t(_newFlow
                      ? 'start.key.use_camera'
                      : 'stripe.get.use_camera'),
                  textAlign: TextAlign.center),
            ),
        ],
      _Phase.busy => const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      _Phase.confirming => [
          TransferCard(
            icon: Icons.shield_outlined,
            iconColor: c.accent,
            title: s.t(
                _newFlow ? 'start.key.send_title' : 'stripe.send.confirm_title', names),
            text: s.t(
                _newFlow ? 'start.key.send_body' : 'stripe.send.confirm_body', names),
            children: [
              TransferWarning(s.t(_newFlow ? 'start.key.send_warning' : 'stripe.send.confirm_warn')),
              LtPrimaryButton(
                label: s.t('stripe.send.confirm'),
                icon: Icons.check_rounded,
                onPressed: _send,
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.t('stripe.send.deny')),
              ),
            ],
          ),
        ],
      _Phase.sending => [TransferCard(text: s.t('stripe.send.sending'))],
      _Phase.waiting => [TransferCard(text: s.t('stripe.send.waiting', names))],
      _Phase.unconfirmed => [
          TransferCard(
            icon: Icons.warning_amber_rounded,
            iconColor: c.warning,
            text: s.t('stripe.send.failed', names),
            children: [
              TransferAgainButton(scanned: true, onPressed: _restart),
              OutlinedButton(
                onPressed: close,
                child: Text(s.t('settings.add_device.done')),
              ),
            ],
          ),
        ],
      _Phase.done => [
          TransferCard(
            icon: Icons.check_circle_rounded,
            iconColor: c.success,
            title: s.t('stripe.send.done_title'),
            text: s.t('stripe.send.done_body', names),
            children: [done],
          ),
        ],
      _Phase.noCamera => [
          TransferNoCameraCard(
            onShow: () => setState(_show),
            onScan: () => setState(_scan),
          ),
        ],
      _Phase.venue => [
          TransferCard(
            icon: Icons.block_rounded,
            text: s.t('stripe.code.venue', names),
            children: [done],
          ),
        ],
      _Phase.noKey => [
          TransferFailedCard(
              text: s.t('stripe.code.no_key', names), button: done),
        ],
      _Phase.failed => [
          TransferFailedCard(
            text: _error ?? '',
            button:
                TransferAgainButton(scanned: _scanned, onPressed: _restart),
          ),
        ],
    };
  }
}
