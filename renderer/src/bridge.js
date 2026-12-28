/**
 * Host bridge — the ONLY doorway between the stage library and its host.
 *
 * JS → host: `window.LiveTips.postMessage(json)` — a webview_flutter
 * JavaScriptChannel in the app; the dev harness installs the same global.
 * On Flutter Web the stage runs in a same-origin `<iframe>` instead (no
 * JavaScriptChannel exists in a plain browser), so it falls back to
 * `window.parent.postMessage({liveTipsStage: json}, origin)`.
 * Host → JS: `window.__stage.dispatch(jsonOrObject)` — the webview_flutter
 * host calls it via runJavaScript(); the Flutter Web host calls it directly
 * as `iframe.contentWindow.__stage.dispatch(...)` (same-origin property
 * access); the harness calls it directly too.
 *
 * Every outgoing message carries `v` (protocol version). Malformed input
 * never throws into the host — it answers with a non-fatal `error` message.
 *
 * v2: fill fractions are 0..1 of the vessel's CAPACITY (v1 spoke 0..2 of the
 * goal). A host that expects the other version sees the mismatch in `hello`
 * and falls back to another stage style — better than banking at half-fill.
 */
export const PROTOCOL = 2;

export function createBridge() {
  let ready = false;

  const emit = (m) => {
    const s = JSON.stringify({ v: PROTOCOL, ...m });
    if (window.LiveTips && window.LiveTips.postMessage) {
      window.LiveTips.postMessage(s);
    } else if (window.parent !== window) {
      window.parent.postMessage({ liveTipsStage: s }, window.location.origin);
    } else {
      console.log('[stage→host]', s); // headless dev — visible in devtools
    }
  };

  const api = {
    emit,
    onMessage: null,
    debug: null,
    markReady() {
      if (ready) return;
      ready = true;
      emit({ type: 'ready' });
    },
    get isReady() { return ready; },
  };

  window.__stage = {
    // what the stage shows right now; not part of the protocol. The test pages use it, and
    // the demo on the home page: it waits until `scene` and `vessel` are the chosen ones.
    debug: () => (api.debug ? api.debug() : null),
    dispatch(raw) {
      let msg = null;
      try {
        msg = typeof raw === 'string' ? JSON.parse(raw) : raw;
      } catch (e) {
        emit({ type: 'error', message: 'unparseable message: ' + e, fatal: false });
        return;
      }
      if (!msg || typeof msg.type !== 'string') {
        emit({ type: 'error', message: 'message without type', fatal: false });
        return;
      }
      try {
        if (api.onMessage) api.onMessage(msg);
      } catch (e) {
        // a handler bug must surface to the host, not vanish in the console
        emit({ type: 'error', message: `handling '${msg.type}': ${e && e.stack || e}`, fatal: false });
      }
    },
  };

  // Uncaught errors before `ready` are fatal (the host falls back to another
  // stage style); after `ready` they are reported but the show goes on.
  addEventListener('error', (e) => {
    // a scene or vessel file that arrived broken: the stage goes on without it (scenes/files.js)
    if (/\/(scene|vessel)-[\w-]+\.js/.test(e.filename || '')) return;
    emit({ type: 'error', message: String(e.message || e), fatal: !ready });
  });
  addEventListener('unhandledrejection', (e) => {
    const r = e.reason;
    emit({ type: 'error', message: 'rejection: ' + String(r && r.message || r), fatal: false });
  });

  return api;
}
