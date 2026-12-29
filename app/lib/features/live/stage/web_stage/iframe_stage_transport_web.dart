// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../../../../core/screen_awake.dart';
import 'stage_bridge_codec.dart';
import 'stage_files.dart';
import 'stage_transport.dart';
import 'stage_version.g.dart';

/// The shape bridge.js's `createBridge()` installs as `window.__stage`
/// (renderer/src/bridge.js) — a typed wrapper around an unsafely obtained
/// cross-window reference.
extension type _StageBridge(JSObject _) implements JSObject {
  external void dispatch(JSAny? raw);
}

/// Real transport for Flutter Web. Hosts the SAME JS bundle webview_flutter
/// loads on Android/iOS/macOS, inside a same-origin `<iframe>` embedded as a
/// Flutter Web platform view — no nested browser engine, just a real DOM node
/// in the page's own browsing-context tree.
///
/// Host → JS is a direct same-origin call (`contentWindow.__stage.dispatch`):
/// safe because the host never dispatches before it has already received
/// `hello`, by which point the bundle has long since assigned `window.__stage`
/// (renderer/src/main.js loads via a plain blocking `<script>`, and
/// `window.__stage` is set synchronously before `hello` is ever emitted).
/// JS → host has no such ordering guarantee, so it goes over `postMessage`
/// (bridge.js's additive fallback branch) instead of a matching direct call.
class IframeStageTransport extends StageTransport {
  IframeStageTransport(this._files) {
    _open();
    _viewType = 'live-tips-stage-iframe-${_nextInstanceId++}';
    ui_web.platformViewRegistry
        .registerViewFactory(_viewType, (int viewId) => _host);
    _onWindowMessage = _handleWindowMessage.toJS;
    web.window.addEventListener('message', _onWindowMessage);
  }

  static int _nextInstanceId = 0;

  final StageFiles? _files;

  /// Holds the frame, which is a new one after every [reload].
  final _host = web.HTMLDivElement()
    ..style.width = '100%'
    ..style.height = '100%';
  late web.HTMLIFrameElement _iframe;
  var _interactive = true;

  /// Whether this frame opened the kept page, whether an earlier one did, and
  /// whether the page of this frame has started.
  var _fromKept = false;
  var _hadKept = false;
  var _answered = false;

  late final String _viewType;
  late final JSFunction _onWindowMessage;

  /// Fed to `HtmlElementView` by WebStage.build().
  String get viewType => _viewType;

  /// Opens the kept page. The one on the server is for a start before the files
  /// are kept, and for a browser that does not open the kept one.
  void _open() {
    final kept = _fromKept && !_answered ? null : _files?.page;
    _fromKept = kept != null;
    _hadKept |= _fromKept;
    _answered = false;
    _iframe = web.HTMLIFrameElement()
      ..src = kept ?? kStageWebPage
      ..allow = 'autoplay'
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%';
    final frame = _iframe;
    frame.onLoad.listen((_) {
      final tapped =
          ((web.Event _) => web.window.dispatchEvent(web.Event(kFrameTapEvent)))
              .toJS;
      try {
        for (final type in const ['pointerup', 'touchend', 'keydown']) {
          frame.contentWindow?.addEventListener(type, tapped, true.toJS);
        }
      } catch (_) {
        // The browser's own page for a failed load.
      }
    });
    setInteractive(_interactive);
    _host
      ..textContent = ''
      ..append(_iframe);
  }

  @override
  bool get filesMissing => !_answered && !_hadKept;

  void _handleWindowMessage(web.MessageEvent event) {
    if (event.source != _iframe.contentWindow) return; // not our iframe
    final data = event.data;
    if (!data.isA<JSObject>()) return;
    final payload = (data as JSObject).getProperty('liveTipsStage'.toJS);
    if (!payload.isA<JSString>()) return;
    final raw = (payload as JSString).toDart;
    if (kDebugMode) debugPrint('stage ⇐ $raw');
    final msg = StageInMessage.decode(raw);
    if (msg is StageHello) _answered = true;
    if (msg != null) onMessage?.call(msg);
  }

  @override
  Future<void> send(StageOutMessage msg) async {
    final encoded = msg.encode();
    if (kDebugMode) debugPrint('stage ⇒ $encoded');
    try {
      final stage = _iframe.contentWindow
          ?.getProperty<_StageBridge?>('__stage'.toJS);
      stage?.dispatch(encoded.toJS);
    } catch (e) {
      debugPrint('stage send failed: $e');
    }
  }

  @override
  void setInteractive(bool interactive) {
    _interactive = interactive;
    _iframe.style.setProperty('pointer-events', interactive ? 'auto' : 'none');
  }

  @override
  Future<void> reload() async {
    // In a new frame: the browser's own page for a failed load refuses
    // `location.reload()`.
    _open();
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _onWindowMessage);
    super.dispose();
  }
}
