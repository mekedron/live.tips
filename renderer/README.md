# live.tips stage library

The tip-jar stage visualization the app embeds in a WebView: a glass vessel
that fills toward its CAPACITY — coin jars, a hat, a tin, a bucket, a treasure chest, a cauldron
and a guitar case with a heap of coins, the
beer glass with shader-clipped lager or stout under a foam head — and puts
full vessels into two small pyramids at its sides; open beer glasses stand in
rows there. The money can look like
euros, dollars, gold or no currency at all. Two renderers, one bridge:

- **`src/stage3d/`** — three.js (vendored r180): 16 vessels, 9 scenes. The
  pint, the six vessels with a heap and all scenes but `abstract` are models baked into
  the files (see `src/stage3d/models.js`), the rest is made in code; PMREM reflections, bloom quality tier,
  orbit camera.
- **`src/stage2d/`** — pure Canvas 2D for the weakest tablets: pre-rendered
  sprites, settled money baked to offscreen layers, rAF stops when idle;
  coin jars only (`vessel`/`drink` are ignored by contract).

Both are driven exclusively through the JSON bridge documented in
**[PROTOCOL.md](PROTOCOL.md)** — no UI of their own, no URL params, no
localStorage. `init.renderer: '3d' | '2d'` picks the variant. Ported from the
tip-jar-5 prototype; the packing/pour simulation is deterministic (seeded) —
no physics engine (see the header comment in `src/stage3d/app.js`).

## Build

```sh
npm install        # once (esbuild only)
npm run build      # → ../app/assets/stage/: stage.js, scene-*.js, vessel-*.js, the version in index.html
npm run watch      # rebuild on save
```

**The built files are committed** (`app/assets/stage/`), so `flutter build` never needs
node. Re-run the build and commit all of them whenever `src/` changes.

**Build with Node 25.6.0**, as `package.json` says. The same source then gives exactly the
committed files. Another version may compress the models differently: the stage works, but
every built file shows up as changed.

## Scenes and vessels in files of their own

`stage.js` holds everything shared, 13 vessels and one scene, `abstract`. Every other
scene is a script beside it, `scene-<name>.js`. The treasure chest, the cauldron and the
guitar case are scripts too, `vessel-<name>.js`. Each is loaded when it is chosen. A script
works everywhere without a fetch, also from `file://` in the app.

- **Only the model moves out.** The size of every vessel and its `standIn` stay in
  `src/stage3d/vessels.js`, so the stage knows them before the file is there.
- **At the start** the stage waits three seconds in all for the scene and the vessel. Then
  it shows `abstract` for a missing scene and the `standIn`, a glass jar, for a missing
  vessel, and says `ready`. While it waits it sends `loading` every 2 seconds.
- **During a show** the scene and the vessel that show now stay until the new file is there.
  A file that arrives while a full vessel is being changed waits until that has ended.
- **Only the newest wish counts,** for the scene and for the vessel on its own: hat, chest
  and quickly hat again leaves the hat.
- **A file cannot be loaded:** the stage tries again after 5, 15, 30 and then every 60
  seconds, and as soon as the connection is back.
- **Two builds never mix:** every file has a version, a hash of its content. `stage.js`
  accepts only the files it was built with, and `index.html` asks for exactly its
  `stage.js`. The web app opens `index.html` with a version too, `kStageWebPage` in
  `stage_version.g.dart`, which the build writes. The website adds its own.
- **A stage that is older than the server** gets only files of the other build. It refuses
  four of them, then it stops asking until something is chosen again.
- **A start without a connection:** the web app keeps `stage.js` and the files of
  the chosen look in memory. It opens the page from its copy and tells the stage in
  `window.parent.__stageFiles` where the server's files are (`from`) and which copies there
  are (`kept`). The stage takes a copy before it asks the server. A copy that
  did not fit is not tried again.
- **Without a connection:** the app has all files on the device. In the web app the stage
  fetches the missing ones 20 seconds after its start, one after the other. The demo on the
  website never does, so a visitor downloads only what was chosen.

The code is in `src/stage3d/scenes/files.js`. What a scene file takes from `stage.js` is in
`src/stage3d/scenes/kit.js`. Models are packed without loss by `pack.mjs`.

| First download, packed with gzip | KB |
|---|---|
| `stage.js` with the scene `abstract` | 242 |
| and the pub | 37 more |
| and the café | 40 more |
| and the metro | 33 more |
| and the concert stage | 31 more |
| and the night street | 25 more |
| and the fair by day (25 for the shape, 70 for its light and sky) | 95 more |
| and the fair in the evening (the same 25, and 63) | 88 more |
| and the tavern | 80 more |
| and the treasure chest | 11 more |
| and the cauldron | 11 more |
| and the guitar case | 15 more |

`npm run build` prints these sizes.

## Models

All vessels with a heap, the money bag and all scenes but `abstract` come from Blender scripts in
[`models-src/`](models-src/README.md). Every model and picture is listed with
its source and licence in [`ASSETS.md`](ASSETS.md); `npm run check:assets` fails
when one is missing there.

## Budgets

| | Limit |
|---|---|
| `stage.js` | 260 KB packed with gzip (now 242) |
| All files of one scene together | 120 KB packed with gzip |
| Whole frame | 90 draw calls, 160,000 triangles |
| Scene | 40 draw calls, 60,000 triangles, pictures up to 2048 pixels |
| Vessel | 3,000 triangles, 1,500 for its full copy, file 60 KB |
| Start | 150 ms, 400 ms with the processor slowed four times |
| Longest stop during a change of vessels | 50 ms, slowed four times |
| After many changes of scene or vessel | no new objects on the graphics card |

`dev.html` shows frames per second, draw calls, triangles and live graphics
objects while you try things.

## Tests

`http://127.0.0.1:8917/renderer/contract.html` plays the message sequences of
[PROTOCOL.md](PROTOCOL.md) against the built `stage.js` and prints PASS or FAIL.
It takes about a minute. Run it after every change in `src/stage3d/`. It also
compares what is asked for with what is really drawn, so a new case can read
both from `__stage.debug()`.

## Dev harness

```sh
# from the repo root
python3 -m http.server 8917
# → http://127.0.0.1:8917/renderer/dev.html
```

`dev.html` fakes the host side of the bridge: boot either renderer, fire tips
(including rollover storms), sync absolute states, toggle scene/vessel/theme/
notes/sound, pause — and watch the JS→host message log live. Screenshots for
visual QA belong on the issue or in `.validation/` (gitignored), never in the repo.
