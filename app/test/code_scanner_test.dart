import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/widgets/code_scanner.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  const file = 'web/$kBarcodeReaderUrl';

  test('the reader comes from our own site, and is the file we checked', () {
    final url = Uri.parse(kBarcodeReaderUrl);
    // Next to the app, wherever that is served.
    expect(url.hasScheme || url.hasAuthority || url.hasAbsolutePath, isFalse);
    // `umd/index.min.js` of @zxing/library 0.21.3 on npm.
    const known =
        'd7cc8f69dd70bdcf3ac00c9ae572bf2acb9f4132ba379c72df842e4db918652d';
    final hash = const DartSha256().hashSync(File(file).readAsBytesSync());
    expect([
      for (final b in hash.bytes) b.toRadixString(16).padLeft(2, '0')
    ].join(), known);
    final folder = File(file).parent.path;
    expect(File('$folder/README.md').readAsStringSync(), contains(known));
    expect(File('$folder/LICENSE').readAsStringSync(),
        contains('Apache License'));
  });

  test('it is the version mobile_scanner was made for', () {
    final config = jsonDecode(
        File('.dart_tool/package_config.json').readAsStringSync()) as Map;
    final root = (config['packages'] as List)
        .firstWhere((p) => p['name'] == 'mobile_scanner')['rootUri'] as String;
    final source = File.fromUri(
        Uri.parse('$root/lib/src/web/zxing/zxing_barcode_reader.dart'));
    expect(source.readAsStringSync(),
        contains("'https://unpkg.com/@zxing/library@0.21.3'"));
  });

  test('phones and tablets scan, computers do not', () {
    for (final (platform, scans) in [
      (TargetPlatform.iOS, true),
      (TargetPlatform.android, true),
      (TargetPlatform.macOS, false),
      (TargetPlatform.windows, false),
      (TargetPlatform.linux, false),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      final container = ProviderContainer();
      expect(container.read(scannerAvailableProvider), scans);
      container.dispose();
    }
    debugDefaultTargetPlatformOverride = null;
  });

  group('the camera', () {
    late _Camera camera;
    setUp(() => MobileScannerPlatform.instance = camera = _Camera());

    Future<void> show(WidgetTester tester, {Key? key, VoidCallback? off}) =>
        tester.pumpWidget(MaterialApp(
          theme: buildLightTheme(),
          home: CodeScanner(
              key: key, onCode: (_) {}, onUnavailable: off ?? () {}),
        ));

    /// Until the camera is off: the next scanner waits for that.
    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }

    testWidgets('starts with our reader', (tester) async {
      await show(tester);
      await tester.pump();
      expect(camera.log, ['reader $kBarcodeReaderUrl', 'start']);
      camera.answer.complete();
      await close(tester);
    });

    testWidgets('allowed only after the artist left goes off again',
        (tester) async {
      await show(tester);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(camera.log, isNot(contains('dispose')));
      camera.answer.complete();
      await tester.pumpAndSettle();
      expect(camera.log.last, 'dispose');
    });

    testWidgets('of a second scanner waits for the first', (tester) async {
      await show(tester, key: const ValueKey(1));
      await tester.pump();
      await show(tester, key: const ValueKey(2));
      await tester.pump();
      expect(camera.log.where((e) => e == 'start'), hasLength(1));
      camera.answer.complete();
      await tester.pumpAndSettle();
      expect(camera.log.where((e) => e != 'reader $kBarcodeReaderUrl'),
          ['start', 'dispose', 'start']);
      await close(tester);
    });

    testWidgets('that is not allowed says so', (tester) async {
      var off = 0;
      await show(tester, off: () => off++);
      await tester.pump();
      camera.answer.completeError(const MobileScannerException(
          errorCode: MobileScannerErrorCode.permissionDenied));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(off, 1);
      await close(tester);
    });

    testWidgets('that fails in a way the package does not know says so too',
        (tester) async {
      var off = 0;
      await show(tester, off: () => off++);
      await tester.pump();
      camera.answer.completeError(StateError('unknown'));
      // No frame, only what is due without one.
      await tester.idle();
      expect(off, 0);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump();
      expect(off, 1);
      await close(tester);
    });
  });
}

class _Camera extends MobileScannerPlatform {
  final log = <String>[];

  /// The artist's answer to the browser's question. Late: made in `setUp` it
  /// would be outside the test's clock.
  late final answer = Completer<void>();

  @override
  void setBarcodeLibraryScriptUrl(String scriptUrl) =>
      log.add('reader $scriptUrl');
  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions _) async {
    log.add('start');
    await answer.future;
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.unavailable,
      size: Size(100, 100),
    );
  }

  @override
  Widget buildCameraView() => const SizedBox.expand();
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async => log.add('dispose');
}
