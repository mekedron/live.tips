# Stage bridge protocol — v2

The stage library is chromeless and stateless-by-design: the HOST (the Flutter
app, or `dev.html`) owns all money truth and all persisted state; the stage is
pure spectacle. One JSON message channel each way; every message carries
`"v": 2`. Unknown `type`s and unknown fields are ignored on both sides
(forward compatibility). A `hello.protocol` the host doesn't support means:
fall back to another stage style.

v2 over v1: fill fractions changed domain — v1 spoke 0..2 of the session
GOAL, v2 speaks 0..1 of the VESSEL CAPACITY (the money that fills one
vessel). The goal is HUD-only on the host; the renderer never sees it, so
the goal celebration became the host-commanded `celebrate` message and the
renderer-emitted `goalReached`/`zoneFull` events collapsed into `vesselFull`.

## Transport

- **JS → host**: `window.LiveTips.postMessage(jsonString)` — a
  webview_flutter `JavaScriptChannel` named `LiveTips` (Android/iOS/macOS).
  On Flutter Web (no JavaScriptChannel — there's no embedding WebView), the
  stage runs in a same-origin `<iframe>` and falls back to
  `window.parent.postMessage({liveTipsStage: jsonString}, origin)`. When
  neither is available (plain browser / `dev.html`), messages go to
  `console.log('[stage→host]', …)`.
- **Host → JS**: `window.__stage.dispatch(jsonStringOrObject)` — the
  webview_flutter host calls it via `runJavaScript(…)`; the Flutter Web host
  calls it directly as `iframe.contentWindow.__stage.dispatch(…)` (same-origin
  property access — safe because the host never dispatches before it has
  already received `hello`, and `window.__stage` is always assigned,
  synchronously, before `hello` is ever emitted).

## Handshake

```
page load ──▶ JS: hello{protocol:2}
host      ──▶ init{renderer, config, state}
JS renders its first frame
JS        ──▶ ready{}            (host reveals the WebView)
…messages flow…
```

A WebView render-process death reloads the page → `hello` arrives again → the
host re-sends `init` built from its authoritative snapshot. Tips/syncs that
arrive between `init` and `ready` are queued and replayed in order.

## Units

`jarPct`/`jarPctAfter`/`deltaPct` are **fractions of the vessel's capacity in
[0, 1]**: `1.0` = the vessel is full and (with a commanded rollover) retires
to the trophy pyramid. Internally a COIN vessel spreads its capacity across
the whole interior-plus-overflow-mound spectacle (a full jar is a full jar
AND coins heaped around it); a LIQUID vessel is simply a full glass. The
renderer maps fractions to item counts or liquid levels; euros never cross
the bridge, and neither does the goal.

## Host → JS

| type | payload | notes |
|---|---|---|
| `init` | `renderer:'3d'\|'2d'`, `config{…}`, `state{jarPct, bankedJars}` | once per page load; a second `init` is ignored |
| `tip` | `id, deltaPct, jarPctAfter, rollovers` | one per tip, in arrival order; `rollovers ≥ 1` commands that many retire-to-pyramid cycles before landing on `jarPctAfter` |
| `syncState` | `state{jarPct, bankedJars}`, `instant?:bool` | absolute resync (goal/capacity edit, restore, reconciliation); animated unless `instant` |
| `setConfig` | any subset of `config` | live-applies; `vessel`/`scene`/`quality`/`drink` are ignored by the 2D renderer |
| `celebrate` | `kind?:'goalReached'` | the night's GOAL was crossed — full confetti + chime + beam flare. Host-commanded: with capacity-based fill the renderer cannot see the goal |
| `setPaused` | `paused:bool` | stop/resume all rendering (app backgrounded); `visibilitychange` is honored as backup |
| `demoPulse` | — | preview screens: the stage invents a small tip itself |

`config`: `vessel` (`caviar tin mug jar05 jar1 jar2 stage jar3 jar5 bucket
bowl pint`; the dev harness also knows `pint-proc`, the procedural twin of
the modeled pint), `drink` (`lager stout` — what pours into a liquid vessel;
jars remember it silently), `scene` (`abstract pub concert street metro
cafe`), `theme` (`golden-hour nord-sky forest-signal rose-pulse cobalt-stage
graphite-lime`), `notes:bool` (banknotes in the mix; coin vessels only),
`sound:bool` (synth coin clinks / pour glugs + milestone chimes; muted
default), `tipSound:bool` (a throttled "ta-da!" fanfare on every
`tip`/`demoPulse` so the artist HEARS money arrive; muted default,
independent of `sound`), `quality:'auto'|'high'|'low'` (bloom tier, 3D),
`reducedMotion:bool`, `insets:{top,bottom,right?,left?}` (logical px the
host's native HUD/chrome occupies — the vessel frames itself into the free
band; `right` reserves the wide-stage QR rail so the jar centres to its
left, panning the pivot/camera; omitted sides default to 0).

## JS → host

| type | payload | notes |
|---|---|---|
| `hello` | `protocol:2` | on every page load |
| `ready` | — | first frame rendered |
| `event` | `kind:'milestone'\|'vesselFull'\|'rolloverDone'`, `jarPct` | cosmetic lifecycle beats (haptics, HUD pulses) — **never accounting input**; the host already banked before commanding the rollover. `vesselFull` fires at capacity, right before the retire theater |
| `perf` | `fps, quality` | every ~5 s, even while paused/idle — doubles as the host watchdog's liveness signal (`fps:0` while paused, `quality:'idle'` when the 2D loop sleeps) |
| `error` | `message, fatal` | `fatal:true` before `ready` → host should fall back |

## Rollover contract (the important part)

The host accounts eagerly: on every tip (and capacity edit) it banks
`1 × capacity` per earned vessel **immediately** and persists. The renderer
is then COMMANDED via `tip.rollovers`: it fills to the visual brim,
celebrates `vesselFull`, plays the retire-to-pyramid animation (per
rollover; intermediate vessels of a multi-roll fast-fill instantly), and
finally pours to `jarPctAfter`. `rolloverDone` fires per performed retire.
If config changes mid-theater, pending retires are folded silently into the
pyramid — its count always converges to the host's `bankedJars` (capped at
the pyramid's 36 slots; the HUD carries the true count beyond).

## Vessel models

A vessel may name a real mesh (`CONTAINERS[].model` → `src/stage3d/models/`,
baked into the bundle as bytes). The mesh is VISUAL: the container's
analytic spec keeps driving packing and camera, and a sampled radial
profile of the model's inner wall re-fits the liquid/foam/bubbles to the
real silhouette. An export may also include a dedicated liquid-volume mesh
(any node named `liquid`/`beer`/`fill`/`drink`, same origin and scale as
the glass): the fill then clips that exact shape by height. Parse failures
fall back to the procedural lathe — the stage never dies over a bad export.
