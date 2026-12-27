import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/theme.dart';

/// Whether this device can scan a code, in the app or in a browser. A laptop's
/// webcam pointed at a phone is no way to do it, so only phones and tablets. A
/// provider, because a test claims to be Android without a camera behind it.
final scannerAvailableProvider = Provider<bool>((ref) =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android);

/// What reads the picture in a browser, from our own site (`web/`).
/// mobile_scanner would fetch it from unpkg.com, into a page that holds Stripe
/// keys.
@visibleForTesting
const kBarcodeReaderUrl = 'zxing-0.21.3/index.min.js';

/// The camera in a square with a frame to aim with. [onCode] gets the text of
/// the first code it sees, once.
class CodeScanner extends StatefulWidget {
  const CodeScanner({
    super.key,
    required this.onCode,
    required this.onUnavailable,
  });

  final ValueChanged<String> onCode;

  /// The camera does not open: not allowed, or not there.
  final VoidCallback onUnavailable;

  @override
  State<CodeScanner> createState() => _CodeScannerState();
}

class _CodeScannerState extends State<CodeScanner> {
  final _camera = MobileScannerController(
      autoStart: false, formats: const [BarcodeFormat.qrCode]);
  late final Future<void> _started;
  bool _done = false;

  /// The camera of the scanner before this one, until it is off. Two at once
  /// do not work.
  static Future<void>? _closing;

  @override
  void initState() {
    super.initState();
    MobileScannerPlatform.instance
        .setBarcodeLibraryScriptUrl(kBarcodeReaderUrl);
    _started = _start();
  }

  Future<void> _start() async {
    try {
      // A scanner that this one replaces is disposed after `initState` here.
      await null;
      while (_closing != null) {
        await _closing;
      }
      if (mounted) await _camera.start();
    } catch (_) {
      _unavailable();
    }
  }

  @override
  void dispose() {
    // Not before it has started: a camera the artist allows only after leaving
    // the page would stay on in a browser.
    late final Future<void> closing;
    closing = _started.then((_) => _camera.dispose()).whenComplete(() {
      if (identical(_closing, closing)) _closing = null;
    });
    _closing = closing;
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || _done || !mounted) continue;
      _done = true;
      widget.onCode(raw);
    }
  }

  void _unavailable() {
    if (_done) return;
    _done = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onUnavailable();
    });
    // Nothing else may ask for that frame.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(
                controller: _camera,
                onDetect: _onDetect,
                errorBuilder: (context, _) {
                  _unavailable();
                  return ColoredBox(color: context.lt.chip);
                },
              ),
              IgnorePointer(
                child: FractionallySizedBox(
                  widthFactor: 0.68,
                  heightFactor: 0.68,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white70, width: 3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
