import 'package:web/web.dart' as web;

/// Web: a plain top-level navigation, same tab. assign(), not replace() — the
/// page the user left stays one Back-press behind the provider's, which is
/// how a change of heart gets home.
Future<void> launchAuthBridge(Uri uri) async {
  web.window.location.assign(uri.toString());
}

/// Web: a page out of the back/forward cache is the old one, with everything it
/// was doing when it left.
Future<void> pageBroughtBack() => web.EventStreamProviders.pageShowEvent
    .forTarget(web.window)
    .firstWhere((event) => (event as web.PageTransitionEvent).persisted);

void reloadPage() => web.window.location.reload();
