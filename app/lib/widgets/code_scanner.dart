import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/theme.dart';

/// Whether this build can scan a code. A laptop's webcam pointed at a phone is
/// no way to do it, so only phones and tablets, and never in a browser. A
/// provider, because a test claims to be Android without a camera behind it.
final scannerAvailableProvider = Provider<bool>((ref) =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android));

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
  final _camera =
      MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;

  @override
  void dispose() {
    unawaited(_camera.dispose());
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
