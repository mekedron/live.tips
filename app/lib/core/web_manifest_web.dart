import 'package:web/web.dart' as web;

/// Points the page's `<link rel="manifest">` at `manifest-new.json` or back at
/// `manifest.json` (both in `web/`).
void useWebManifest({required bool newFlow}) {
  final link = web.document.querySelector('link[rel="manifest"]');
  final href = newFlow ? 'manifest-new.json' : 'manifest.json';
  if (link != null && link.getAttribute('href') != href) {
    link.setAttribute('href', href);
  }
}
