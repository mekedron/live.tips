import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/deep_links.dart';
import '../../core/theme.dart';
import '../../data/firebase/link_codes.dart';
import '../../data/stripe/key_transfer.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_providers.dart';
import '../../state/deleted_accounts.dart';
import '../../state/device_providers.dart';
import '../../state/new_flow.dart';
import '../../state/root_world.dart';
import '../../state/sign_in_error.dart';
import '../../widgets/legal_notice.dart';
import '../../widgets/lt_ui.dart';
import '../first_start/start_widgets.dart';
import '../stripe/stripe_added_notice.dart';

/// Whether this build can show a camera. mobile_scanner also runs on macOS
/// and the web, but a laptop webcam pointed at a phone is a worse experience
/// than typing 22 characters — those platforms get the paste field instead.
bool get _cameraAvailable =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

enum _Phase { scanning, redeeming, waiting, signingIn, done, failed }

/// Device B: scan (or paste) the code the signed-in device shows, then wait
/// for its owner to confirm. On confirmation the server hands over a custom
/// token, this device signs in with it, registers itself, and drops back into
/// the app — already on the account.
class ScanDeviceScreen extends ConsumerStatefulWidget {
  const ScanDeviceScreen({super.key, this.initialCode});

  /// Set when a universal link (`…/link#c=…`) brought us here: the code is
  /// already known and the camera never opens.
  final String? initialCode;

  @override
  ConsumerState<ScanDeviceScreen> createState() => _ScanDeviceScreenState();
}

class _ScanDeviceScreenState extends ConsumerState<ScanDeviceScreen> {
  final _manual = TextEditingController();
  MobileScannerController? _scanner;
  _Phase _phase = _Phase.scanning;
  LinkCodeErrorKind? _error;

  /// This device has as many accounts as it can hold: an account has to go
  /// before a code can help.
  bool _full = false;

  /// Set once a code is in flight, so a camera that keeps firing frames (or a
  /// double-tapped Continue) cannot start a second handshake.
  bool _busy = false;

  bool _manualMode = false;

  late final bool _newFlow = ref.read(newFlowProvider);

  /// Only the first phone can help, with a new code.
  bool get _codeIsGone => switch (_error) {
        _ when _full => true,
        LinkCodeErrorKind.notFound ||
        LinkCodeErrorKind.failedPrecondition =>
          true,
        _ => false,
      };

  /// What the routes beneath this one are about, see [CodeEntryRoute].
  late final RootWorld _pushedOver;

  @override
  void initState() {
    super.initState();
    _pushedOver = ref.read(rootWorldProvider);
    final initial = widget.initialCode;
    if (initial != null) {
      unawaited(_redeem(initial));
      return;
    }
    if (_cameraAvailable) {
      _scanner = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
    } else {
      _manualMode = true;
    }
  }

  @override
  void dispose() {
    _manual.dispose();
    unawaited(_scanner?.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy || _phase != _Phase.scanning) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final code = parseLinkCode(raw);
      if (code != null) {
        unawaited(_redeem(code));
        return;
      }
      // A Stripe key's code: not one for this, and it goes nowhere.
      if (KeyTransferCode.looksLike(raw)) return _refuse();
    }
  }

  void _refuse() {
    unawaited(_scanner?.stop());
    setState(() {
      _error = LinkCodeErrorKind.notFound;
      _phase = _Phase.failed;
    });
  }

  void _refuseFull() => setState(() {
        _full = true;
        _phase = _Phase.failed;
      });

  void _submitManual() {
    final code = parseLinkCode(_manual.text);
    if (code == null) return _refuse();
    unawaited(_redeem(code));
  }

  Future<void> _redeem(String code) async {
    if (_busy) return;
    _busy = true;
    unawaited(_scanner?.stop());
    setState(() {
      _phase = _Phase.redeeming;
      _error = null;
      _full = false;
    });
    final deletedAccounts = ref.read(deletedAccountsProvider);
    // The account that opens may take this screen with it.
    final justAdded = ref.read(deviceJustAddedProvider.notifier);
    try {
      final description = await ref.read(describeDeviceProvider)();
      // Was this device signed out before, the old keys go first.
      if (!await deletedAccounts.clearedForCode()) {
        throw const LinkCodeError(LinkCodeErrorKind.network, 'no answer');
      }
      if (!mounted) return;
      // Before the code is used up, and before the first phone is asked.
      if (ref.read(accountSessionsProvider).isFull) return _refuseFull();
      // The one from before belongs to the session that may have ended now.
      final service = ref.read(linkCodeServiceProvider);
      // Not before the first wait: a code link gets here from [initState].
      final termsLanguage = context.s.locale.languageCode;
      final nonce = await service.redeemLinkCode(
        code: code,
        deviceName: description.name,
        devicePlatform: description.platform,
        // Name this device, so a confirm re-admits it if the account ever
        // revoked it (#36) — this ceremony is the only way back in.
        deviceId: ref.read(deviceRegistryProvider).deviceId,
      );
      if (!mounted) return;
      setState(() => _phase = _Phase.waiting);

      // Blocks until the other device's owner taps confirm (or the code dies).
      // keepWaiting stops the poll the instant this screen is disposed: leaving
      // while waiting must not collect (and thereby burn) a token this device
      // will never use — see [LinkCodeService.awaitToken].
      final token = await service.awaitToken(
        code: code,
        nonce: nonce,
        keepWaiting: () => mounted,
      );
      if (!mounted) return;
      setState(() => _phase = _Phase.signingIn);

      final user = await ref
          .read(authControllerProvider.notifier)
          .signInWithCustomToken(token, termsLanguage: termsLanguage);
      if (user == null) {
        // Another sign-in may have taken the last place meanwhile.
        if (mounted &&
            ref.read(authControllerProvider).error?.kind ==
                SignInErrorKind.accountLimit) {
          return _refuseFull();
        }
        throw const LinkCodeError(LinkCodeErrorKind.unknown, 'sign-in failed');
      }
      justAdded.set();
      // Claim our place in the account's device list before leaving — the
      // Security screen on the other device should list us immediately.
      await ref.read(deviceRegistryProvider).registerThisDevice(user.uid);
      if (!mounted) return;
      setState(() => _phase = _Phase.done);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      // The directory/repository providers already switched to the account —
      // drop the whole linking stack and let the shell rebuild on it.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on LinkCodeError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.kind;
        _phase = _Phase.failed;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = LinkCodeErrorKind.unknown;
        _phase = _Phase.failed;
      });
    } finally {
      _busy = false;
    }
  }

  void _retry() {
    // Nothing on this page can help: the artist signs out of an account first.
    if (_full) return Navigator.of(context).pop();
    // The new flow has nothing to scan or type: the code came with a link.
    if (_newFlow && widget.initialCode != null) {
      if (!_codeIsGone) return unawaited(_redeem(widget.initialCode!));
      return Navigator.of(context).pop();
    }
    setState(() {
      _error = null;
      _phase = _Phase.scanning;
      _manual.clear();
      _manualMode = !_cameraAvailable;
    });
    unawaited(_scanner?.start());
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop || ref.read(rootWorldProvider) == _pushedOver) return;
        // Not while the navigator is still closing this one.
        scheduleMicrotask(() {
          if (navigator.mounted) unwindToRoot(navigator);
        });
      },
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final s = context.s;
    if (_newFlow && _phase != _Phase.scanning) return _newPage(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.scan_device.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: switch (_phase) {
              _Phase.scanning => _scanBody(context),
              _Phase.redeeming =>
                _progress(context, s.t('settings.scan_device.redeeming')),
              _Phase.waiting => _waitingBody(context),
              _Phase.signingIn =>
                _progress(context, s.t('settings.scan_device.signing_in')),
              _Phase.done => _doneBody(context),
              _Phase.failed => _errorBody(context),
            },
          ),
        ),
      ),
    );
  }

  Widget _scanBody(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final scanner = _scanner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _manualMode
              ? s.t('settings.scan_device.manual_intro')
              : s.t('settings.scan_device.intro'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 13.5,
            height: 1.45,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        if (!_manualMode && scanner != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: MobileScanner(
                controller: scanner,
                onDetect: _onDetect,
                errorBuilder: (context, error) => Container(
                  color: c.chip,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    s.t('settings.scan_device.camera_unavailable'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          LtCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _manual,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: s.t('settings.scan_device.manual_label'),
                    hintText: 'https://tip.live.tips/link#c=…',
                  ),
                  onSubmitted: (_) => _submitManual(),
                ),
                const SizedBox(height: 14),
                LtPrimaryButton(
                  label: s.t('settings.scan_device.manual_submit'),
                  onPressed: _submitManual,
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        const LegalNotice(),
        if (_cameraAvailable) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() => _manualMode = !_manualMode),
            child: Text(_manualMode
                ? s.t('settings.scan_device.use_camera')
                : s.t('settings.scan_device.manual_hint')),
          ),
        ],
      ],
    );
  }

  Widget _waitingBody(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return LtCard(
      child: Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 16),
          Text(
            s.t('settings.scan_device.waiting_title'),
            textAlign: TextAlign.center,
            style: outfitStyle(18, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            s.t('settings.scan_device.waiting_body'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress(BuildContext context, String message) {
    final c = context.lt;
    return LtCard(
      child: Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: kFontBody, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _doneBody(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return LtCard(
      child: Column(
        children: [
          Icon(Icons.check_circle_rounded, size: 40, color: c.success),
          const SizedBox(height: 12),
          Text(
            s.t('settings.scan_device.success'),
            textAlign: TextAlign.center,
            style: outfitStyle(18, c.text, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  String _fullText(BuildContext context) => context.s.t('start.code.limit',
      {'max': ref.read(accountSessionsProvider).maxAccounts});

  Widget _errorBody(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final message = switch (_error) {
      _ when _full => _fullText(context),
      LinkCodeErrorKind.notFound => s.t('settings.scan_device.error_not_found'),
      LinkCodeErrorKind.failedPrecondition =>
        s.t('settings.scan_device.error_expired'),
      LinkCodeErrorKind.resourceExhausted =>
        s.t('settings.scan_device.error_rate'),
      LinkCodeErrorKind.invalidArgument =>
        s.t('settings.scan_device.error_invalid'),
      LinkCodeErrorKind.network => s.t('settings.scan_device.error_network'),
      _ => s.t('settings.scan_device.error_generic'),
    };
    return LtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.error_outline_rounded, size: 34, color: c.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          LtPrimaryButton(
            label: s.t(_full ? 'common.ok' : 'settings.scan_device.retry'),
            icon: _full ? null : Icons.refresh_rounded,
            onPressed: _retry,
          ),
        ],
      ),
    );
  }

  /// The new flow, for a code that came with a link.
  Widget _newPage(BuildContext context) {
    final s = context.s;
    final (Widget mark, String title, String? body) = switch (_phase) {
      _Phase.failed => (
          const StartBadge(Icons.warning_amber_rounded,
              kind: StartBadgeKind.problem),
          '',
          _full
              ? _fullText(context)
              : s.t(switch (_error) {
                  LinkCodeErrorKind.notFound => 'start.code.wrong',
                  LinkCodeErrorKind.failedPrecondition => 'start.code.expired',
                  LinkCodeErrorKind.resourceExhausted => 'start.code.too_often',
                  LinkCodeErrorKind.network => 'start.save.offline',
                  _ => 'start.save.failed',
                }),
        ),
      _Phase.done => (
          const StartBadge(Icons.check_rounded, kind: StartBadgeKind.done),
          s.t('start.code.done'),
          null,
        ),
      _ => (
          const Center(
            child: SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 3.5),
            ),
          ),
          s.t(switch (_phase) {
            _Phase.waiting => 'start.code.waiting',
            _Phase.signingIn => 'settings.scan_device.signing_in',
            _ => 'start.code.asking',
          }),
          _phase == _Phase.waiting ? s.t('start.code.waiting_body') : null,
        ),
    };
    return StartPage(
      title: s.t('start.code.title'),
      top: [
        const SizedBox(height: 40),
        mark,
        const SizedBox(height: 20),
        if (title.isNotEmpty) StartHeading(title, centered: true),
        if (body != null) StartLead(body, centered: true),
      ],
      bottom: [
        if (_phase == _Phase.failed)
          LtPrimaryButton(
            label: s.t(_codeIsGone ? 'common.ok' : 'start.saving.retry'),
            onPressed: _retry,
          )
        else if (_phase == _Phase.waiting)
          const LegalNotice(),
      ],
    );
  }
}
