import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme.dart';

/// The iPhone and Android apps: a web view that stays on the page it was given.
Widget fanFrame({
  required Key key,
  required String html,
  required void Function(String message) onMessage,
}) =>
    _FanWebView(key: key, html: html, onMessage: onMessage);

/// Where a page without an address of its own is.
const _here = 'about:blank';

class _FanWebView extends StatefulWidget {
  const _FanWebView({super.key, required this.html, required this.onMessage});

  final String html;
  final void Function(String message) onMessage;

  @override
  State<_FanWebView> createState() => _FanWebViewState();
}

class _FanWebViewState extends State<_FanWebView> {
  final _controller = WebViewController();

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.addJavaScriptChannel(
      'LiveTips',
      onMessageReceived: (m) {
        if (mounted) widget.onMessage(m.message);
      },
    );
    await _controller.setNavigationDelegate(NavigationDelegate(
      onNavigationRequest: (request) => request.url == _here
          ? NavigationDecision.navigate
          : NavigationDecision.prevent,
    ));
    await _controller.loadHtmlString(widget.html);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A web view is white until its page has painted. macOS cannot set this.
    if (defaultTargetPlatform != TargetPlatform.macOS) {
      unawaited(_controller.setBackgroundColor(context.lt.bg));
    }
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
