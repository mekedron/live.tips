// GENERATED — do not edit by hand.
// Regenerate after changing the stage: npm run build in renderer/
library;

/// The page of the stage in the web app. Its version follows the content of the
/// stage, so a browser never opens an older stage that it kept.
const kStageWebPage = 'assets/assets/stage/index.html?v=ec5a32a065';

/// The same page, for a start without internet. It is part of the app because
/// the server's copy is not safe to keep: Cloudflare writes scripts of its own
/// into every page of live.tips, other ones each time.
const kStagePage = r'''
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, user-scalable=no">
<title>live.tips stage</title>
<style>
  /* The page paints its own full-bleed background (kStageBlack → theme
     gradient): WebView background transparency is not available on every
     platform, so we never rely on it. The theme vars are set by the library. */
  :root { --bg0: #0d0e12; --bg1: #191b24; }
  html, body {
    margin: 0; height: 100%; overflow: hidden;
    background: #0d0e12;
    touch-action: none;
    -webkit-user-select: none; user-select: none;
    -webkit-tap-highlight-color: transparent;
  }
  body {
    background:
      radial-gradient(120% 90% at 50% 12%, var(--bg1) 0%, var(--bg0) 58%, #05060a 100%);
  }
  #stage { position: fixed; inset: 0; }
  #stage canvas { display: block; }
</style>
</head>
<body>
<div id="stage"></div>
<script>
  // The stage fills the screen edge to edge inside a same-origin <iframe>, so
  // a swipe from the left/right screen edge lands HERE, not on the host page —
  // its own edge-swipe guard (app/web/index.html) never sees these touches.
  // iOS/iPadOS Safari reads that swipe as history back/forward (touch-action
  // above doesn't cover this system gesture), which tears the stage off the
  // canvas and leaves it blank. The stage is meant to be left only by the Stop
  // button (live) or the on-screen back arrow (preview), so cancel the gesture
  // at its source: swallow single-finger touches that begin in a thin edge
  // strip before Safari can start the transition. Orbit drags start well
  // inside the scene, so they're untouched.
  (function () {
    var EDGE_PX = 24;
    document.addEventListener('touchstart', function (e) {
      if (e.touches.length !== 1) return;
      var x = e.touches[0].clientX;
      if (x <= EDGE_PX || x >= window.innerWidth - EDGE_PX) {
        e.preventDefault();
      }
    }, { capture: true, passive: false });
  })();
</script>
<script>
  // On a slow connection stage.js needs longer than the host waits for `hello`. Until it is
  // here, tell the host every 2 s that it is still on its way (PROTOCOL.md, `loading`).
  (function () {
    var timer = setInterval(function () {
      if (window.__stage) return clearInterval(timer);
      var s = JSON.stringify({ v: 2, type: 'loading' });
      if (window.LiveTips && window.LiveTips.postMessage) window.LiveTips.postMessage(s);
      else if (window.parent !== window) window.parent.postMessage({ liveTipsStage: s }, window.location.origin);
    }, 2000);
    // It failed to load, or it is broken: say no more, and the host tries again.
    window.addEventListener('error', function () { clearInterval(timer); }, true);
  })();
</script>
<script src="stage.js?v=da94f610bf"></script>
</body>
</html>
''';

/// Every other file of the stage with its version.
const kStageFileVersions = {
  'stage.js': 'da94f610bf',
  'scene-pub.js': '652315abb8',
  'scene-concert.js': 'b500ee6b72',
  'scene-street.js': '2a37ff4947',
  'scene-metro.js': '6b1ed1f3fd',
  'scene-cafe.js': '6ccb9ac0e6',
  'scene-tavern.js': '55b0cac810',
  'scene-fair-set.js': 'a7ef1301fb',
  'scene-fair.js': 'f766e6dcbb',
  'scene-fair-evening.js': '44d7c91b27',
  'vessel-chest.js': '0f00ad67f0',
  'vessel-cauldron.js': 'f7e72b6a1d',
  'vessel-guitar-case.js': '48701be7d2',
};

/// The scenes and the vessels that need files besides stage.js.
const kStageSceneFiles = {
  'pub': ['scene-pub.js'],
  'concert': ['scene-concert.js'],
  'street': ['scene-street.js'],
  'metro': ['scene-metro.js'],
  'cafe': ['scene-cafe.js'],
  'tavern': ['scene-tavern.js'],
  'fair': ['scene-fair-set.js', 'scene-fair.js'],
  'fair-evening': ['scene-fair-set.js', 'scene-fair-evening.js'],
};
const kStageVesselFiles = {
  'chest': ['vessel-chest.js'],
  'cauldron': ['vessel-cauldron.js'],
  'guitar-case': ['vessel-guitar-case.js'],
};
