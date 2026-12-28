/**
 * live.tips stage library — entry point.
 *
 * Boot handshake (see PROTOCOL.md):
 *   page load → JS sends `hello{protocol}` → host sends `init{renderer,…}` →
 *   renderer builds its scene → JS sends `ready` → messages flow; the first picture is
 *   there → JS sends `drawn`.
 *
 * Both renderers implement the same controller contract:
 *   { applyTip(msg), syncState(state, instant), setConfig(partial),
 *     setPaused(bool), celebrate(), jarPct() → 0..1, perf() → {fps, quality} }
 */
import { createBridge, PROTOCOL } from './bridge.js';
import { createStage as createStage3d } from './stage3d/app.js';
import { createStage as createStage2d } from './stage2d/app.js';
import { scenes, vessels, keepFiles } from './stage3d/scenes/files.js';

const bridge = createBridge();

// So long the start waits for the files of its scene and its vessel, in ms, both together.
// After that the built-in scene and the stand-in of the vessel show. The host gives up on
// a stage that is silent for 8 s, so it hears every 2 s that a file is still on its way.
const FILES_WAIT = 3000, STILL_LOADING = 2000;

let controller = null;
let started = false;        // `init` came; its files may still be on their way
let queued = [];           // messages that arrived between init and ready
let hostPaused = false;    // host-driven (app background / route covered)
// Deliberately NOT seeded from document.hidden: embedded WKWebViews report
// hidden while the platform view attaches and never dispatch the change —
// trusting it froze the renderer forever. We only react to real transitions;
// the host's setPaused stays authoritative.
let docHidden = false;

function applyPaused() {
  if (controller) controller.setPaused(hostPaused || docHidden);
}

// Preview screens ask the stage to invent a small tip so the artist can see
// their look react without a running session.
const pulseRnd = () => 0.01 + Math.random() * 0.035;
function demoPulse() {
  if (!controller) return;
  const cur = controller.jarPct();
  const delta = pulseRnd();
  let after = cur + delta;
  let rollovers = 0;
  if (after >= 1) { rollovers = 1; after -= 1; }
  controller.applyTip({ deltaPct: delta, jarPctAfter: after, rollovers });
}

function handle(msg) {
  switch (msg.type) {
    case 'init': {
      if (started) return; // re-init needs a page reload (host reloads on crash)
      started = true;
      const config = msg.config || {};
      const state = msg.state || {};
      const reduced = !!config.reducedMotion
        || (matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches);
      const ctx = {
        host: document.getElementById('stage'),
        config,
        state,
        reduced,
        emit: bridge.emit,
        // The renderer drew its first picture. A frame later the page shows it.
        drawn: () => requestAnimationFrame(() => bridge.emit({ type: 'drawn' })),
        ready: () => {
          bridge.markReady();
          // The controller may signal ready synchronously, from INSIDE the
          // `controller = create…(ctx)` call — replaying the backlog right
          // here would dispatch into a still-null `controller`. A microtask
          // runs after the assignment yet before any new bridge message.
          queueMicrotask(() => {
            const backlog = queued;
            queued = [];
            for (const m of backlog) handle(m);
          });
        },
      };
      const start = (createStage) => { controller = createStage(ctx); applyPaused(); };
      if (msg.renderer === '2d') { start(createStage2d); break; }
      let waiting = true, telling = 0;
      const go = () => {
        if (!waiting) return;
        waiting = false;
        clearInterval(telling);
        try {
          start(createStage3d);
          keepFiles();
        } catch (e) {
          bridge.emit({ type: 'error', message: `starting: ${e && e.stack || e}`, fatal: true });
        }
      };
      const missing = [[scenes, config.scene], [vessels, config.vessel]].filter(([kind, key]) => kind.knows(key) && !kind.now(key));
      if (!missing.length) { go(); break; }
      telling = setInterval(() => bridge.emit({ type: 'loading' }), STILL_LOADING);
      Promise.all(missing.map(([kind, key]) => kind.load(key))).then(go);
      setTimeout(go, FILES_WAIT);
      break;
    }
    case 'tip':
      if (!bridge.isReady) { queued.push(msg); break; }
      controller.applyTip(msg);
      break;
    case 'syncState':
      if (!bridge.isReady) { queued.push(msg); break; }
      controller.syncState(msg.state || {}, !!msg.instant);
      break;
    case 'setConfig':
      if (!bridge.isReady) { queued.push(msg); break; }
      controller.setConfig(msg.config || {});
      break;
    case 'setPaused':
      hostPaused = !!msg.paused;
      applyPaused();
      break;
    case 'celebrate':
      // the goal moment is host-commanded: the renderer only sees capacity
      // fractions and cannot know when the night's goal is crossed
      if (!bridge.isReady) { queued.push(msg); break; }
      controller.celebrate(msg);
      break;
    case 'demoPulse':
      if (bridge.isReady) demoPulse();
      break;
    default:
      // Unknown types are ignored by contract — forward compatibility.
      break;
  }
}

bridge.onMessage = handle;
bridge.debug = () => (controller && controller.debug ? controller.debug() : null);

// Belt-and-braces alongside the host's setPaused: a hidden page stops burning
// the battery even if the host forgot to pause us.
document.addEventListener('visibilitychange', () => {
  docHidden = document.hidden;
  applyPaused();
});

// Heartbeat: perf telemetry doubles as the host watchdog's liveness signal,
// so it must tick even while the render loop idles or is paused.
setInterval(() => {
  if (controller && bridge.isReady) bridge.emit({ type: 'perf', ...controller.perf() });
}, 5000);

bridge.emit({ type: 'hello', protocol: PROTOCOL });
