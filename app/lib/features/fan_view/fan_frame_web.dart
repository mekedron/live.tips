// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// The web app: a sandboxed `<iframe>`. The page in it opens no window, does not
/// move the app away and reaches nothing of the app. The sandbox does not stop
/// it from connecting or from moving the frame itself to another address: that
/// it does neither rests on the page (firebase/functions/fan-view/entry.js).
Widget fanFrame({
  required Key key,
  required String html,
  required void Function(String message) onMessage,
}) =>
    _FanIframe(key: key, html: html, onMessage: onMessage);

class _FanIframe extends StatefulWidget {
  const _FanIframe({super.key, required this.html, required this.onMessage});

  final String html;
  final void Function(String message) onMessage;

  @override
  State<_FanIframe> createState() => _FanIframeState();
}

class _FanIframeState extends State<_FanIframe> {
  web.HTMLIFrameElement? _frame;
  late final JSFunction _listener;

  @override
  void initState() {
    super.initState();
    _listener = _heard.toJS;
    web.window.addEventListener('message', _listener);
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    super.dispose();
  }

  void _heard(web.MessageEvent event) {
    final frame = _frame?.contentWindow;
    if (frame == null || event.source != frame) return;
    final data = event.data;
    if (!data.isA<JSObject>()) return;
    final message = (data as JSObject).getProperty('liveTipsFanView'.toJS);
    if (message.isA<JSString>()) {
      widget.onMessage((message as JSString).toDart);
    }
  }

  void _fill(Object element) {
    final frame = element as web.HTMLIFrameElement;
    // Set before the page: a sandbox counts from the next load on. Without
    // `allow-forms` the page would not hear the button of its form.
    frame.sandbox
      ..add('allow-scripts')
      ..add('allow-forms');
    frame.style.border = 'none';
    frame.srcdoc = widget.html.toJS;
    _frame = frame;
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'iframe', onElementCreated: _fill);
}
