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
page load ──▶ JS: loading{}      (every 2 s, only while a file is on its way)
          ──▶ JS: hello{protocol:2}
host      ──▶ init{renderer, config, state}
          ──▶ JS: loading{}      (every 2 s, while the scene or the vessel is on its way, 3 s at most)
JS builds the scene            (can take many seconds on the first start after an install)
JS        ──▶ ready{}            (the stage takes messages)
JS renders its first frame
JS        ──▶ drawn{}            (host reveals the WebView)
…messages flow…
```

A WebView render-process death reloads the page → `hello` arrives again → the
host re-sends `init` built from its authoritative snapshot. Tips/syncs that
arrive between `init` and `ready` are queued and replayed in order.

## Units

`jarPct`/`jarPctAfter`/`deltaPct` are **fractions of the vessel's capacity in
[0, 1]**: `1.0` = the vessel is full and (with a commanded rollover) moves
to the full ones at its sides. The level is always read in or on the vessel
itself: money in a jar, a heap on a hat, a tin, a bucket, a chest, a cauldron or a guitar case, beer in a glass. Only `1.0` adds up to a
dozen coins on the table around it; a beer glass is simply full to the rim.
In beer the **top of the foam at the glass is the level**, the same for lager
and stout: the head takes its room from the beer below it, so a thick head
never makes a glass look fuller. The renderer maps fractions to item counts or liquid levels; euros never cross
the bridge, and neither does the goal.

## Host → JS

| type | payload | notes |
|---|---|---|
| `init` | `renderer:'3d'\|'2d'`, `config{…}`, `state{jarPct, bankedJars}` | once per page load; a second `init` is ignored |
| `tip` | `id, deltaPct, jarPctAfter, rollovers` | one per tip, in arrival order; `rollovers ≥ 1` commands that many changes of vessels before landing on `jarPctAfter` |
| `syncState` | `state{jarPct, bankedJars}`, `instant?:bool` | absolute resync (goal/capacity edit, restore, reconciliation); animated unless `instant` |
| `setConfig` | any subset of `config` | live-applies; `vessel`/`scene`/`quality`/`drink` are ignored by the 2D renderer |
| `celebrate` | `kind?:'goalReached'` | the night's GOAL was crossed — full confetti + chime + warm light behind the vessel. Host-commanded: with capacity-based fill the renderer cannot see the goal |
| `setPaused` | `paused:bool` | stop/resume all rendering (app backgrounded); `visibilitychange` is honored as backup |
| `demoPulse` | — | preview screens: the stage invents a small tip itself |

`config`: `vessel` (`hat caviar tin mug jar05 jar1 jar2 stage jar3 jar5 bucket
bowl pint guitar-case cauldron chest`; the last three are loaded when they are chosen, by the rules
of `scene` below, and a jar of the same capacity stands in when one is missing at the start; the dev harness also knows `pint-proc`, the procedural twin of
the modeled pint), `drink` (`lager stout` — what pours into a liquid vessel;
jars remember it silently), `scene` (`abstract pub concert street metro
cafe fair fair-evening tavern`; all but `abstract` are loaded when they are chosen: the scene
of before stays until then, also when that fails, and a non-fatal `error` tells once; when one is missing at the start,
`abstract` stands in after 3 s),
`theme` (`golden-hour nord-sky forest-signal rose-pulse cobalt-stage
graphite-lime`), `notes:bool` (banknotes among the coins, for euros and dollars alike; off when
the field is missing; no effect on beer, on vessels too narrow for a note, nor on
`gold` and `plain`, which have no notes),
`currency` (the session's currency as an ISO code in any case, for example
`usd`), `money` (`auto eur usd gold plain` — how the money looks: `auto`
follows `currency`, which gives euros for `eur`, dollars for `usd` and `plain`
coins without any currency for all others; `gold` is the artist's choice only;
a host that sends neither field gets euros),
`sound:bool` (synth coin clinks / pour glugs + milestone chimes; muted
default), `tipSound:bool` (a throttled "ta-da!" fanfare on every
`tip`/`demoPulse` so the artist HEARS money arrive; muted default,
independent of `sound`), `quality:'auto'|'high'|'low'` (3D; `auto` is
`high`; `low` has no glow around lights, at most 1.25 device pixels for a point of the
page and no small details in the scenes; nothing switches by itself),
`reducedMotion:bool`, `insets:{top,bottom,right?,left?}` (logical px the
host's native HUD/chrome occupies — the vessel frames itself into the free
band; `right` reserves the wide-stage QR rail so the jar centres to its
left, panning the pivot/camera; omitted sides default to 0).

## JS → host

| type | payload | notes |
|---|---|---|
| `loading` | — | every 2 s: from `index.html` until `stage.js` is here or failed, then from the stage between `init` and `ready` while it waits for the scene and the vessel. The host then waits on, about a minute in all, instead of reloading after 8 s |
| `hello` | `protocol:2` | on every page load |
| `ready` | — | the scene is built and messages are taken; the first frame may still be seconds away, or wait until the page is visible |
| `drawn` | — | the first frame is on the page: the host takes its dark cover away. Without it (an older stage) the second `perf` after `ready` does the same |
| `event` | `kind:'milestone'\|'vesselFull'\|'rolloverDone'`, `jarPct` | cosmetic lifecycle beats (haptics, HUD pulses) — **never accounting input**; the host already banked before commanding the rollover. `vesselFull` fires at capacity, right before the change of vessels |
| `perf` | `fps, quality` | every ~5 s, even while paused/idle — doubles as the host watchdog's liveness signal (`fps:0` while paused, `quality:'idle'` when the 2D loop sleeps) |
| `error` | `message, fatal` | `fatal:true` before `ready` → host should fall back |

## Rollover contract (the important part)

The host accounts eagerly: on every tip (and capacity edit) it banks
`1 × capacity` per earned vessel **immediately** and persists. The renderer
is then COMMANDED via `tip.rollovers`: it fills to the visual brim,
celebrates `vesselFull` once per tip that fills a vessel, moves the full one
to the side, and finally pours to `jarPctAfter`. When one tip fills several,
the first change plays in full, and the other vessels land one after another
while coins rain. `rolloverDone` fires for each vessel that reached its place.
A tip that arrives during a change is safe: the newest `jarPctAfter` wins, and
if it fills another vessel, that one follows. If `scene`, `vessel`, `money`,
`notes` or `drink` changes meanwhile, everything still owed stands at the side
at once, without events. The count always converges to the host's `bankedJars`.
The sides show at most 12 full vessels, 6 on a narrow stage; a further one
lands and fades away, and the HUD carries the true count. The motion of the
change belongs to the vessel and the scene: a full hat, tin, bucket
or cauldron is poured into a leather bag, a full guitar case spills into one, a full chest is shut and
put aside, and in a scene with a bar (`pub`) a full beer is pushed along the counter and keeps its foam.

`contract.html` plays these sequences and prints PASS or FAIL.

## Vessel models

A vessel may name a real mesh (`CONTAINERS[].model` → `src/stage3d/models/`,
baked as bytes into `stage.js` or into the vessel's own file). The mesh is VISUAL: the container's
analytic spec keeps driving packing and camera, and a sampled radial
profile of the model's inner wall re-fits the liquid/foam/bubbles to the
real silhouette. An export may also include a dedicated liquid-volume mesh
(any node named `liquid`/`beer`/`fill`/`drink`, same origin and scale as
the glass): the glass is then turned smoothly from its outline and that of the
liquid. The foam is no part of an export, `src/stage3d/liquid.js` shapes it for
each drink. Parse failures fall back to the procedural lathe — the stage never dies over a bad export.
