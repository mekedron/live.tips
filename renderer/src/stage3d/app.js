/**
 * live.tips stage — 3D renderer (three.js), embedded-library edition.
 *
 * Ported from the tip-jar-5 prototype. Gamedev approach — no physics engine:
 *  - The full pile (100%) is precomputed once as a deterministic, layered packing.
 *  - Pouring animates only the delta: items fall with parametric gravity + tumble,
 *    get funneled through the neck so they never clip the glass, land on their
 *    precomputed spot and do a small fake bounce. Cost is O(airborne) per frame.
 *  - All coins are ONE InstancedMesh per denomination → ~7 draw calls for money.
 *  - Glass jar = lathe geometry rendered twice (back faces, then front faces).
 *
 * Library rules (differences from the prototype):
 *  - No DOM chrome, no URL params, no localStorage — the HOST owns all state and
 *    drives everything through the bridge (see ../main.js and PROTOCOL.md).
 *  - The host speaks fill fractions (0..1 of the vessel's capacity); this file
 *    converts them to item counts internally. Inside this file a coin vessel
 *    counts 0–200 and a liquid one 0–100 — see pctScale(). The level shows in
 *    or on the vessel itself all the way; a dozen coins on the table mark
 *    "full". Money truth lives in the host — we are spectacle.
 *  - Rollovers are COMMANDED: a tip message says how many vessels retire. We
 *    never decide that ourselves; we only choreograph the moment.
 */
import * as THREE from '../vendor/three.module.min.js';
import { mulberry32 } from '../shared/ui.js';
import { THEMES, applyCssTheme, hexGl } from '../shared/themes.js';
import { createSound } from '../shared/sound.js';
import { BUILT_IN } from './scenes/index.js';
import { scenes, vessels } from './scenes/files.js';
import { CONTAINERS, DEFAULT_CONTAINER, containerSpec, vesselProfile, applyModelProfile, lidShape, facet, clipParts } from './vessels.js';
import { paintTinLabel, paintPickleLabel } from './labels.js';
import { shelfClass, shelfLayout } from './pyramid.js';
import { heapPlaces } from './heap.js';
import { pour, shut, spill, slide, push, lanePlace, still } from './changeovers/index.js';
import { DEFAULT_DRINK, drinkByKey } from './drinks.js';
import { FALL, createLiquid, fullGlass } from './liquid.js';
import { modelGeometry, turnedGlass, dressedModel } from './models.js';
import { createMoney, coinGeometry, moneyLook } from './money.js';
import { createBloom } from './bloom.js';
import { canvasTexture } from './tex.js';

const CFG = {
  billW: 0.50, billH: 0.26,
  billRatio: 0.10,
  gravity: 14,
  dprMax: 1.75, dprLow: 1.25, // device pixels for a point of the page at most, and with "Low"
  tableCoins: 12,    // the coins around a full vessel
};

export function createStage(ctx) {
  const { host, emit } = ctx;
  const config = ctx.config || {};
  const REDUCED = !!ctx.reduced;
  const rng = mulberry32(20260703);

  // ---------------------------------------------------------------- state

  let theme = THEMES.find(t => t.key === config.theme) || THEMES[0];
  applyCssTheme(theme);
  let confPalette = theme.confetti.map(hexGl);
  const sound = createSound();
  sound.setCoins(!!config.sound);
  sound.setFanfare(!!config.tipSound);

  const named = (key) => CONTAINERS.find((c) => c.key === key);
  let container = named(config.vessel) || named(DEFAULT_CONTAINER);
  // main.js has asked for the files of the vessel and the scene
  if (!vessels.now(container.key)) container = named(container.standIn);
  let spec = containerSpec(container);
  let SCENE = scenes.now(config.scene) || BUILT_IN;
  let billsOn = !!config.notes;
  let moneyWish = config.money, currency = config.currency;
  let drinkKey = drinkByKey(config.drink || DEFAULT_DRINK).key;
  let insets = { top: 0, bottom: 0, ...(config.insets || {}) };

  // liquid vessels: the beer inside the current glass (null for coin vessels)
  let liquid = null;      // createLiquid handle
  let liquidPct = 0;      // internal 0..100 — the settled/displayed level
  let liquidTarget = 0;   // where the running pour ends
  let liquidPour = null;  // { from, to, t, dur } while pouring

  // full vessels already banked (host-authoritative count restores the shelf)
  let bankedJars = Math.max(0, Math.floor((ctx.state && ctx.state.bankedJars) || 0));

  // host-commanded rollover choreography (see applyTip)
  let pendingRollovers = 0;
  let afterPct = -1; // internal pct target once the queue drains; -1 = none
  let levelPct = 0;  // the last commanded level, exact; coin counts round it

  // The bridge speaks fractions of vessel capacity in [0,1]; internally a coin
  // vessel spreads its capacity over the scale 0–200 while a
  // liquid one is simply 0–100. All boundary conversions go through these.
  function pctScale(s = spec) { return s.fillMode === 'liquid' ? 100 : 200; }
  function toInternalPct(frac) {
    return THREE.MathUtils.clamp(+frac || 0, 0, 1) * pctScale();
  }

  function setTheme(t) {
    theme = t;
    applyCssTheme(t);
    paintBackdrop();
    if (SCENE.themed) buildScenery();
    confPalette = t.confetti.map(hexGl);
  }

  // ---------------------------------------------------------------- renderer

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, powerPreference: 'high-performance' });
  let quality = config.quality || 'high';
  const sharpness = () => Math.min(devicePixelRatio || 1, quality === 'low' ? CFG.dprLow : CFG.dprMax);
  renderer.setPixelRatio(sharpness());
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.06;
  host.appendChild(renderer.domElement);

  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(36, 1, 0.1, 80);
  const camTarget = new THREE.Vector3(0, 1.55, 0);

  // Cheap studio environment for metal/glass reflections: a few emissive planes
  // baked through PMREM. No HDR download, ~1 ms. Re-baked on scene switch with
  // the scene's dome palette so coin reflections match the set (amber in the
  // pub, moonlit blue on the street…).
  function buildEnvironment(stops) {
    const es = new THREE.Scene();
    // full-coverage gradient dome: metals reflect their environment, and with
    // only a few bright planes in blackness coins went dark from many camera
    // angles — the dome guarantees there is always *something* to reflect
    const domeCanvas = document.createElement('canvas');
    domeCanvas.width = 4;
    domeCanvas.height = 256;
    const dg = domeCanvas.getContext('2d');
    const dgrad = dg.createLinearGradient(0, 256, 0, 0);
    dgrad.addColorStop(0, stops[0]);    // floor
    dgrad.addColorStop(0.45, stops[1]); // walls
    dgrad.addColorStop(0.8, stops[2]);
    dgrad.addColorStop(1, stops[3]);    // zenith
    dg.fillStyle = dgrad;
    dg.fillRect(0, 0, 4, 256);
    const domeTex = new THREE.CanvasTexture(domeCanvas);
    domeTex.colorSpace = THREE.SRGBColorSpace;
    es.add(new THREE.Mesh(
      new THREE.SphereGeometry(20, 16, 12),
      new THREE.MeshBasicMaterial({ map: domeTex, side: THREE.BackSide })
    ));
    const put = (hex, intensity, w, h, x, y, z) => {
      const m = new THREE.Mesh(
        new THREE.PlaneGeometry(w, h),
        new THREE.MeshBasicMaterial({ color: new THREE.Color(hex).multiplyScalar(intensity), side: THREE.DoubleSide })
      );
      m.position.set(x, y, z);
      m.lookAt(0, 0, 0);
      es.add(m);
    };
    put(0xfff2dd, 12, 7, 4, 0, 8, 0);      // warm key overhead
    put(0xfff8ee, 7, 4, 1.4, 2.5, 4, 6);   // front strip → tall glass highlight
    put(0xcfe0ff, 4, 3, 7, -8, 2, 2);      // cool left fill
    put(0xffd0e8, 3.5, 3, 7, 8, 1, -2);    // rose right (brand)
    put(0x333344, 1.5, 14, 14, 0, -6, 0);  // dim floor bounce
    const pmrem = new THREE.PMREMGenerator(renderer);
    const target = pmrem.fromScene(es, 0); // sharp env → crisp glints on coins/glass
    pmrem.dispose();
    disposeGroup(es);
    return target;
  }
  let envTarget = null;
  function applyEnvironment() {
    if (envTarget) envTarget.dispose(); // the target owns the picture AND its frame buffer
    envTarget = buildEnvironment(SCENE.dome);
    scene.environment = envTarget.texture;
  }
  applyEnvironment();

  // Backdrop drawn inside the scene (not CSS) so post-processing composites a
  // fully-opaque frame — premultiplied-alpha clamping would band otherwise.
  // Scenes bring their own painter (street = night sky) or gradient stops.
  let bgCanvas = null, bgTex = null;
  function paintBackdrop() {
    if (!bgCanvas) {
      bgCanvas = document.createElement('canvas');
      bgCanvas.width = bgCanvas.height = 512;
      bgTex = new THREE.CanvasTexture(bgCanvas);
      bgTex.colorSpace = THREE.SRGBColorSpace;
    }
    const g = bgCanvas.getContext('2d');
    if (typeof SCENE.bg === 'function') {
      SCENE.bg(g);
    } else {
      const stops = SCENE.bg === 'theme' ? [theme.bg1, '#14101f', theme.bg0] : SCENE.bg;
      const grad = g.createRadialGradient(256, 118, 30, 256, 180, 520);
      grad.addColorStop(0, stops[0]);
      grad.addColorStop(0.52, stops[1]);
      grad.addColorStop(1, stops[2]);
      g.fillStyle = grad;
      g.fillRect(0, 0, 512, 512);
    }
    bgTex.needsUpdate = true;
    scene.background = bgTex;
  }
  paintBackdrop();

  const hemi = new THREE.HemisphereLight(SCENE.hemi[0], SCENE.hemi[1], SCENE.hemi[2]);
  scene.add(hemi);
  // key + rim FOLLOW the camera azimuth (see updateCamera) — the lit side of
  // the money always faces the viewer, like a product-shot light rig
  const key = new THREE.DirectionalLight(SCENE.keyL[0], SCENE.keyL[1]);
  key.position.set(3, 6, 2.5);
  scene.add(key);
  const rim = new THREE.DirectionalLight(SCENE.rimL[0], SCENE.rimL[1]);
  rim.position.set(-3, 3.5, -4);
  scene.add(rim);

  // Every scene may set its own exposure and glow (see scenes/index.js)
  function applyGrade() {
    renderer.toneMappingExposure = SCENE.exposure || 1.06;
  }
  applyGrade();

  // scene switch re-bakes the reflection env + relights the rig
  function applySceneAtmosphere() {
    applyEnvironment();
    applyGrade();
    hemi.color.setHex(SCENE.hemi[0]);
    hemi.groundColor.setHex(SCENE.hemi[1]);
    hemi.intensity = SCENE.hemi[2];
    key.color.setHex(SCENE.keyL[0]);
    key.intensity = SCENE.keyL[1];
    rim.color.setHex(SCENE.rimL[0]);
    rim.intensity = SCENE.rimL[1];
    paintBackdrop();
  }

  // ---------------------------------------------------------------- vessel

  // The two-pass transparent glass over one geometry — back faces then front
  // faces, shared by the live vessel, the mug handle and the full copies. The
  // glass front closes the in-glass render order chain (liquid body 2 →
  // surface 3 → bubbles 4 → glass front 5); coin vessels simply have nothing
  // at 2–4. `thin` is for modeled DOUBLE-WALL meshes: they stack twice the
  // layers, so each must carry half the milk or the beer behind them washes
  // out to cream.
  function makeGlassPair(geo, ge, thin = false) {
    const veil = SCENE.glassEdge ? 0.55 : 1; // with an outline the pane itself can stay clearer
    const back = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({
      color: 0xbfd9e8, roughness: 0.06, metalness: 0,
      transparent: true, opacity: (thin ? 0.028 : 0.055) * veil, side: THREE.BackSide,
      depthWrite: false, envMapIntensity: (thin ? 0.3 : 0.5) * ge,
    }));
    back.renderOrder = 1;
    const front = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({
      color: 0xdceef8, roughness: 0.05, metalness: 0,
      transparent: true, opacity: (thin ? 0.045 : 0.09) * veil, side: THREE.FrontSide,
      depthWrite: false, envMapIntensity: (thin ? 0.9 : 1.55) * ge,
    }));
    front.renderOrder = 5;
    return [back, front];
  }

  // Everything that belongs to the current vessel hangs in `live`, its coins
  // included, so the change of vessels moves it as one thing. At rest the group
  // sits on the origin. `next` is the empty twin that comes in when it leaves.
  const live = new THREE.Group(), next = new THREE.Group();
  next.visible = false;
  scene.add(live, next);
  let vesselMeshes = [], lidMesh = null, bagMesh = null;

  // A clear glass still needs a readable outline: a thin light that only
  // appears where the wall turns away from the eye.
  // The full copies are small: theirs is thinner.
  // `shine`: 'glass' (modelled) and 'jar' (turned) also mirror two tall windows.
  // `sharp`: how close to the outline the light stays; a thin round cord needs a wide one.
  function makeGlassEdge(geo, copy = false, shine = false, sharp = shine === 'glass' ? 3 : 4) {
    const m = new THREE.Mesh(geo, new THREE.ShaderMaterial({
      transparent: true, depthWrite: false,
      uniforms: { uCol: { value: new THREE.Color(SCENE.glassEdge) } },
      vertexShader: `varying vec3 vN; varying vec3 vV; ${shine ? 'varying vec4 vS; varying float vOut;' : ''}
        void main() {
          mat4 m = modelMatrix;
          #ifdef USE_INSTANCING
          m = m * instanceMatrix;
          #endif
          vec4 w = m * vec4(position, 1.0);
          vN = normalize(mat3(m) * normal);
          vV = normalize(cameraPosition - w.xyz);
          ${shine ? 'vS = vec4((viewMatrix * vec4(vN, 0.0)).xyz, position.y); vOut = dot(normal.xz, position.xz);' : ''}
          gl_Position = projectionMatrix * viewMatrix * w;
        }`,
      fragmentShader: `varying vec3 vN; varying vec3 vV; uniform vec3 uCol; ${shine ? 'varying vec4 vS; varying float vOut;' : ''}
        void main() {
          float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), ${sharp.toFixed(1)});
          float a = ${copy ? 'f * 0.5' : shine === 'glass' ? 'f * 0.85' : '1.0 - pow(1.0 - f * 0.5, 10.0)'};
          ${shine ? `if (vOut > 0.0) {
            float x = normalize(vS.xyz).x, tall = smoothstep(${(spec.topY * 0.10).toFixed(3)}, ${(spec.topY * 0.2).toFixed(3)}, vS.w) * smoothstep(${(spec.topY * 0.97).toFixed(3)}, ${(spec.topY * 0.86).toFixed(3)}, vS.w);
            float win = smoothstep(0.50, 0.55, x) * smoothstep(0.76, 0.70, x) * 0.34 + smoothstep(-0.80, -0.77, x) * smoothstep(-0.66, -0.70, x) * 0.22;
            a = max(a, win * tall${shine === 'jar' ? ' * 0.55' : ''});
            ${shine === 'jar' ? '' : `// the thick foot gathers light
            float foot = smoothstep(${(spec.topY * 0.075).toFixed(3)}, ${(spec.topY * 0.03).toFixed(3)}, vS.w);
            a = max(a, foot * (0.10 + 0.30 * smoothstep(0.1, 0.9, x) + 0.35 * smoothstep(0.022, 0.012, abs(vS.w / ${spec.topY.toFixed(3)} - 0.022))));`}
          }` : ''}
          gl_FragColor = vec4(uCol, a);
        }`,
    }));
    m.renderOrder = 6;
    return m;
  }

  // painted parts of a dressed model (models.js), lit by the stage
  function dressedMesh(geo, o = {}) {
    return new THREE.Mesh(geo, new THREE.MeshStandardMaterial({
      vertexColors: true, roughness: 0.86, metalness: 0, envMapIntensity: 0.5,
      side: THREE.DoubleSide, ...o,
    }));
  }
  const METAL = { roughness: 0.32, metalness: 0.75, envMapIntensity: 1.1 }, CLOTH = { roughness: 1, envMapIntensity: 0.12 };
  const PARTS = { // by the part's name
    plume: { roughness: 0.7, envMapIntensity: 0.7 },
    iron: { roughness: 0.58, metalness: 0.2, envMapIntensity: 0.55 },
    edge: { roughness: 0.6, envMapIntensity: 0.6 },
    metal: { ...METAL, side: THREE.FrontSide }, lidmetal: METAL,
    plush: CLOTH, lidcloth: CLOTH, // the dark behind the money: any shine would make it grey
  };

  function dropMeshes(list) {
    for (const m of list) {
      m.removeFromParent();
      if (!m.geometry.userData.keepForever) m.geometry.dispose();
      if (m.material.map) m.material.map.dispose();
      m.material.dispose();
    }
  }

  function buildVessel() {
    dropMeshes(vesselMeshes);
    vesselMeshes = [];
    lidMesh = bagMesh = null;
    next.clear();
    if (liquid) {
      disposeGroup(liquid.group);
      liquid = null;
    }
    if (spec.kind === 'heap') { buildHeapVessel(); return; }
    // warm scene domes reflect across the whole glass and read as frosting —
    // scenes tune the glass reflectivity down via glassEnv
    const ge = SCENE.glassEnv;
    // the modeled mesh, or the lathe when its file is broken
    const modelGeo = spec.model ? modelGeometry(spec.model, spec.topY) : null;
    const geo = modelGeo || turnedVessel();
    vesselMeshes = makeGlassPair(geo, ge, !!modelGeo);
    if (SCENE.glassEdge) vesselMeshes.push(makeGlassEdge(geo, false, modelGeo ? 'glass' : 'jar'));
    vesselMeshes.push(...trims());
    if (spec.handle) vesselMeshes.push(...buildMugHandle(ge));
    // the twin wears the very same glass
    for (const m of vesselMeshes) {
      const t = new THREE.Mesh(m.geometry, m.material);
      t.position.copy(m.position);
      t.rotation.copy(m.rotation);
      t.renderOrder = m.renderOrder;
      next.add(t);
    }
    live.add(...vesselMeshes);
    if (spec.fillMode === 'liquid') {
      // the modeled wall replaces the analytic taper before the liquid is
      // built — beer inside the REAL glass, not inside the approximation
      if (modelGeo) {
        applyModelProfile(spec, modelGeo.userData.innerProfile, modelGeo.userData.floorY);
      }
      liquid = createLiquid(spec, drinkByKey(drinkKey), { reduced: REDUCED, glassGeo: geo });
      liquid.setLevel(liquidPct);
      live.add(liquid.group);
      return;
    }
    const L = lidShape(spec);
    lidMesh = new THREE.Mesh(lidGeometry(L), lidMaterial(L));
    lidMesh.position.y = L.y;
    lidMesh.visible = false;
    live.add(lidMesh);
    vesselMeshes.push(lidMesh);
  }

  // A lid on a hinge, and the heap under it (changeovers/shut.js). Only the chest has one.
  let hinge = null;
  function pressMoney(s) {
    meshes.forEach((m, b) => { if (b !== tableBucket) { m.scale.y = s; m.position.y = spec.heap.floor * (1 - s); } });
  }
  function hingeFor(lids) {
    const [y, z, wide] = spec.hinge;
    return function turn(f) {
      turn.shut = f;
      const a = wide * f, c = Math.cos(a), s = Math.sin(a);
      for (const m of lids) { m.rotation.x = a; m.position.set(0, y - (y * c - z * s), z - (y * s + z * c)); }
      return wide - a;
    };
  }

  function buildHeapVessel() {
    hinge = null;
    const parts = dressedModel(spec.model), bag = dressedModel('bag');
    if (!parts || !bag) return;
    const names = Object.keys(parts).filter((part) => part !== 'full');
    vesselMeshes = names.map((part) => dressedMesh(parts[part], part === 'label' ? { map: canvasTexture(512, 160, paintTinLabel), roughness: 0.7 } : PARTS[part]));
    live.add(...vesselMeshes);
    if (spec.hinge) {
      hinge = hingeFor(vesselMeshes.filter((_, i) => names[i].startsWith('lid')));
      hinge(0);
      for (const m of vesselMeshes) next.add(new THREE.Mesh(m.geometry, m.material)); // it stays open
    }
    bagMesh = dressedMesh(bag.open);
    bagMesh.visible = false;
    scene.add(bagMesh);
    vesselMeshes.push(bagMesh);
  }

  /** The glass of the current vessel; `small` for the full copies at the sides. */
  function turnedVessel(small = false) {
    const geo = new THREE.LatheGeometry(vesselProfile(spec, small), small ? (spec.sides ? 24 : 20) : 48);
    return spec.sides ? facet(geo, spec) : geo;
  }

  // what a jar wears besides its glass: wire and rubber ring, a paper label
  function trims(small = false) {
    const out = [], add = (geo, o) => out.push(new THREE.Mesh(geo, new THREE.MeshStandardMaterial(o)));
    if (spec.clip) {
      const { wire, rubber } = clipParts(spec, small);
      add(wire, { color: 0xb9c2c9, roughness: 0.3, metalness: 0.8, envMapIntensity: 1.2 });
      add(rubber, { color: 0x8a3524, roughness: 0.85, metalness: 0 });
    }
    if (spec.paper) { // turned to the right, so the level can be read beside it
      const h = spec.topY * 0.2, geo = new THREE.CylinderGeometry(spec.R * 1.008, spec.R * 1.008, h, small ? 6 : 16, 1, true, 0.12, 1.05).translate(0, spec.topY * 0.24, 0);
      add(geo, { map: canvasTexture(256, 160, paintPickleLabel), roughness: 0.85, metalness: 0, envMapIntensity: 0.4 });
    }
    return out;
  }

  function lidGeometry({ r, h, line }, around = 32) {
    return new THREE.LatheGeometry(line.map(([x, y]) => new THREE.Vector2(Math.max(0.001, x * r), y * h)), around);
  }
  function lidMaterial({ color, metal, shiny }) {
    return new THREE.MeshStandardMaterial({ color, roughness: shiny ? 0.2 : 0.34, metalness: metal || 0.15, envMapIntensity: shiny ? 0.35 : 0.7, side: THREE.DoubleSide });
  }

  // D-shaped glass handle for the beer mug — a C-arc torus whose open ends bury
  // themselves in the wall. Rendered back-then-front like the vessel body, with
  // the same transparent-glass materials, so it reads as one piece of glass.
  function buildMugHandle(ge, copy = false) {
    const rH = spec.topY * 0.3;
    const arc = 2.8; // ~160° — the ends turn INTO the wall, not along it
    const geo = new THREE.TorusGeometry(rH, 0.042, 12, 32, arc);
    const make = (side, color, op, env) => {
      const m = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({
        color, roughness: 0.05, metalness: 0,
        transparent: true, opacity: op, side,
        depthWrite: false, envMapIntensity: env * ge,
      }));
      m.position.set(spec.R - rH * Math.cos(arc / 2) - 0.02, spec.topY * 0.5, 0);
      m.rotation.z = -arc / 2; // center the C on +X — the default camera's profile
      return m;
    };
    const back = make(THREE.BackSide, 0xbfd9e8, 0.03, 0.4);
    back.renderOrder = 1;
    const front = make(THREE.FrontSide, 0xdceef8, 0.07, 1.4);
    front.renderOrder = 5;
    if (!SCENE.glassEdge) return [back, front];
    const edge = makeGlassEdge(geo, copy, false, copy ? 4 : 2.2);
    edge.position.copy(front.position);
    edge.rotation.copy(front.rotation);
    return [back, front, edge];
  }

  // ------------------------------------------------------- the full vessels
  // Two small pyramids beside the current vessel (pyramid.js). A full copy is
  // CHEAP: a leather bag, or glass + lid around one solid "money mass" that
  // wears a picture of the real pile. All copies of a part are one
  // InstancedMesh, made with room for every place up front, so a change of
  // vessels creates nothing: it only writes matrices.

  // The real pile, photographed once from the front. The copies are small and
  // seen from the front, so the picture on a round body reads as real coins.
  // It always shows the complete pile at rest, whatever the live coins do, and
  // stays valid until the money is built again or the graphics are lost.
  let pileShot = null, topShot = null; // from the front, from above
  let shotStale = true;
  function pileTarget() {
    if (!pileShot) {
      [pileShot, topShot] = [0, 1].map(() => {
        const t = new THREE.WebGLRenderTarget(256, 256, {
          samples: 4, colorSpace: THREE.SRGBColorSpace, generateMipmaps: true, minFilter: THREE.LinearMipmapLinearFilter,
        });
        t.texture.anisotropy = 4;
        return t;
      });
    }
    return pileShot;
  }
  function shootPile() {
    if (!shotStale) return;
    shotStale = false;
    pileTarget();
    const now = meshes.map((m) => m.instanceMatrix.array.slice());
    for (const it of items) setTransform(it, it.pos.x, it.pos.y, it.pos.z, it.quat, it.s);
    for (const m of meshes) m.instanceMatrix.needsUpdate = true;
    const home = { p: live.position.clone(), r: live.rotation.clone(), s: live.scale.x, v: live.visible };
    // during a change it may stand anywhere
    live.position.set(0, 0, 0); live.rotation.set(0, 0, 0); live.scale.setScalar(1); live.visible = true;
    const cam = new THREE.OrthographicCamera(-spec.R, spec.R, spec.fillTop + 0.03, 0, 0.1, 20);
    cam.position.set(0, 0, 8);
    const counts = meshes.map((m) => m.count);
    const hidden = scene.children.filter((o) => o.visible && !o.isLight && o !== live);
    const inside = live.children.filter((o) => o.visible && !meshes.includes(o));
    for (const o of [...hidden, ...inside]) o.visible = false;
    meshes.forEach((m, b) => { m.count = b === tableBucket ? 0 : pile.bucketCounts[b]; });
    const bg = scene.background;
    scene.background = new THREE.Color(0x2a1804);
    key.position.set(2, 5.5, 3.4);
    renderer.setRenderTarget(pileShot);
    renderer.render(scene, cam);
    const down = new THREE.OrthographicCamera(-1, 1, 1, -1, 0.1, 20);
    const rTop = Math.max(0.05, spec.rIn(spec.fillTop - 0.05) - spec.coinR);
    down.left = down.bottom = -rTop; down.right = down.top = rTop;
    down.updateProjectionMatrix();
    down.position.set(0, spec.topY + 2, 0);
    down.up.set(0, 0, -1);
    down.lookAt(0, 0, 0);
    renderer.setRenderTarget(topShot);
    // the lamp overhead shines right back at this camera
    scene.environmentIntensity = 0.3;
    key.intensity *= 0.45;
    renderer.render(scene, down);
    scene.environmentIntensity = 1;
    key.intensity = SCENE.keyL[1];
    renderer.setRenderTarget(null);
    scene.background = bg;
    meshes.forEach((m, b) => {
      m.count = counts[b];
      m.instanceMatrix.array.set(now[b]);
      m.instanceMatrix.needsUpdate = true;
    });
    live.position.copy(home.p); live.rotation.copy(home.r); live.scale.setScalar(home.s); live.visible = home.v;
    for (const o of [...hidden, ...inside]) o.visible = true;
  }

  // One set of geometries/materials per rebuild. Each part carries its local
  // transform.
  function copyParts() {
    const ge = SCENE.glassEnv;
    const P = (geo, mat, local, renderOrder) => ({ geo, mat, local, renderOrder });
    const I = new THREE.Matrix4();
    // soft contact shadow so the copy sits on the table instead of floating
    const shadow = (r) => P(new THREE.PlaneGeometry(r * 3, r * 3), new THREE.MeshBasicMaterial({
      map: canvasTexture(64, 64, (g) => {
        const grad = g.createRadialGradient(32, 32, 4, 32, 32, 31);
        grad.addColorStop(0, 'rgba(0,0,0,0.62)');
        grad.addColorStop(0.45, 'rgba(0,0,0,0.34)');
        grad.addColorStop(1, 'rgba(0,0,0,0)');
        g.fillStyle = grad;
        g.fillRect(0, 0, 64, 64);
      }),
      transparent: true, depthWrite: false,
    }), new THREE.Matrix4().makeRotationX(-Math.PI / 2).setPosition(0, 0.03, 0), 0);

    if (spec.copy) { // the closed chest
      const { full } = dressedModel(spec.model) || {};
      return { ...spec.copy, parts: full ? [shadow(spec.copy.R * 0.9), P(full, dressedMesh(full, { roughness: 0.75 }).material, I, 0)] : [] };
    }
    if (spec.kind === 'heap') {
      const bag = dressedModel('bag');
      if (!bag) return { R: 0.5, H: 0.95, stack: 0.52, under: 0.95, parts: [] };
      const m = dressedMesh(bag.closed);
      return { R: 0.5, H: 0.95, stack: 0.52, under: 0.95, parts: [shadow(0.5), P(bag.closed, m.material, I, 0)] };
    }

    const modelGeo = spec.model ? modelGeometry(spec.model, spec.topY) : null;
    const geo = modelGeo ? turnedGlass(modelGeo.userData.shape, spec.topY, true) : turnedVessel(true);
    // so small, the far side of the glass is not worth drawing
    const [back, front] = makeGlassPair(geo, ge, !!modelGeo);
    back.material.dispose();
    const parts = [shadow(spec.R)];
    let H = spec.topY;
    if (spec.fillMode === 'liquid') {
      // a full glass keeps its foam; nothing moves in it any more
      const full = fullGlass(spec, drinkByKey(drinkKey));
      for (const p of full.parts) parts.push(P(p.geo, p.mat, I, 0));
      H = Math.max(H, full.H);
    } else {
      // solid body along the inner wall, domed like a heaped pour
      const top = spec.fillTop + 0.01;
      const pts = [new THREE.Vector2(0.001, 0.03)];
      for (let i = 0; i <= 12; i++) {
        const y = 0.03 + (top - 0.03) * (i / 12);
        pts.push(new THREE.Vector2(Math.max(0.01, spec.rIn(y) - 0.012), y));
      }
      pts.push(new THREE.Vector2(0.001, top));
      const body = new THREE.LatheGeometry(pts, 24);
      const p = body.attributes.position, uv = body.attributes.uv;
      for (let i = 0; i < p.count; i++) uv.setXY(i, p.getX(i) / spec.R / 2 + 0.5, p.getY(i) / (spec.fillTop + 0.03));
      shootPile();
      parts.push(P(body, new THREE.MeshBasicMaterial({ map: pileShot.texture }), I, 0));
      const L = lidShape(spec);
      parts.push(P(lidGeometry(L, 18), lidMaterial(L), new THREE.Matrix4().setPosition(0, L.y, 0), 0));
      H = L.y + L.h;
    }
    for (const m of trims(true)) parts.push(P(m.geometry, m.material, I, 0));
    parts.push(P(geo, front.material, I, 5));
    if (SCENE.glassEdge) parts.push(P(geo, makeGlassEdge(geo, true).material, I, 6));
    if (spec.handle) { // retired mugs keep the handle
      const hs = buildMugHandle(ge, true);
      for (const h of hs) { h.updateMatrix(); parts.push(P(h.geometry, h.material, h.matrix.clone(), h.renderOrder)); }
    }
    return { R: spec.R, H, stack: spec.fillMode === 'liquid' ? 0 : 0.99, under: 1, parts };
  }

  let shelfCls = null, shelfGroup = null, shelfParts = [], shelf = null, shelfStale = false;
  const OUT = 2;            // spare places, one per side: vessels that find the shelf full

  const pv = new THREE.Vector3(), sv = new THREE.Vector3(), pq = new THREE.Quaternion();
  const PM = new THREE.Matrix4(), PL = new THREE.Matrix4(), UPY = new THREE.Vector3(0, 1, 0);
  function putCopy(i, x, y, z, scale, turn) {
    PL.compose(pv.set(x, y, z), pq.setFromAxisAngle(UPY, turn), sv.setScalar(Math.max(1e-4, scale)));
    for (const p of shelfParts) {
      p.mesh.setMatrixAt(i, PM.multiplyMatrices(PL, p.local));
      p.mesh.instanceMatrix.needsUpdate = true;
      p.mesh.count = Math.max(p.mesh.count, i + 1);
    }
  }
  const hideCopy = (i) => putCopy(i, 0, -50, 0, 0, 0);
  // places after the last vessel are not drawn at all
  const trimCopies = () => { for (const p of shelfParts) p.mesh.count = leaving.length ? shelf.capacity + OUT : standing(); };
  const standing = () => Math.min(bankedJars, shelf.capacity);

  /** Where full vessel number i (from 0) goes; past the last place it lands in front of the row. */
  function shelfSpot(i) {
    const s = shelf.spot(i);
    const over = i >= shelf.capacity;
    if (over) { s.x = s.side * (shelf.x0 + shelf.step * 0.5); s.y = -0.02; s.z = shelf.flat ? s.lane : shelf.z + shelf.r * 2.1; }
    return { ...s, scale: shelf.scale, slot: over ? shelf.capacity + (i % 2) : i, over };
  }

  function buildShelf() {
    if (shelfGroup) disposeGroup(shelfGroup);
    shelfGroup = new THREE.Group();
    shelfStale = false;
    leaving = []; // a place that was spare may be a real one on the new shelf
    const copy = copyParts();
    shelf = shelfLayout(shelfCls || 'wide', spec, copy); // no size yet: any valid one
    shelfParts = copy.parts.map((part) => {
      const mesh = new THREE.InstancedMesh(part.geo, part.mat, shelf.capacity + OUT);
      mesh.renderOrder = part.renderOrder;
      mesh.frustumCulled = false; // instance bounds don't follow the matrices
      shelfGroup.add(mesh);
      return { mesh, local: part.local };
    });
    for (let i = 0; i < shelf.capacity + OUT; i++) {
      if (i < standing()) {
        const s = shelfSpot(i);
        putCopy(i, s.x, s.y, s.z, s.scale, s.turn);
      } else hideCopy(i);
    }
    trimCopies();
    scene.add(shelfGroup);
    cold = true;
  }

  // ---------------------------------------------------------------- scenery

  let poolCanvas = null, poolTex = null, poolMesh = null;
  function paintPool() {
    const g = poolCanvas.getContext('2d');
    const sh = g.createRadialGradient(128, 128, 8, 128, 128, 52);
    sh.addColorStop(0, 'rgba(0,0,0,0.55)');
    sh.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = sh;
    g.fillRect(0, 0, 256, 256);
  }

  // Dispose a prop group fully — geometries, materials, canvas maps,
  // instances. Model geometries are cache-owned (userData.keepForever) and
  // survive every sweep: vessel, full copies and the next rebuild share them.
  function disposeGroup(gr) {
    gr.removeFromParent();
    gr.traverse((o) => {
      if (o.isInstancedMesh) o.dispose();
      if (o.geometry && !o.geometry.userData.keepForever) o.geometry.dispose();
      if (o.material) {
        for (const m of (Array.isArray(o.material) ? o.material : [o.material])) {
          if (m.map) m.map.dispose();
          if (m.bumpMap && m.bumpMap !== m.map) m.bumpMap.dispose();
          m.dispose();
        }
      }
    });
  }

  // Swap the whole set: dispose the previous group, build the new one sized to
  // the vessel.
  let sceneryGroup = null, sky = null;  // sky: a far picture that travels with the camera
  // "Low" leaves out what a scene calls a detail. In a model the details come last.
  function simplify() {
    const low = quality === 'low';
    for (const m of sceneryGroup.userData.detail || []) m.visible = !low;
    sceneryGroup.traverse(({ geometry: g }) => { if (g && g.userData.least) g.setDrawRange(0, low ? g.userData.least : Infinity); });
  }

  // triangles of the scene that are drawn
  function sceneSize() {
    let n = 0;
    sceneryGroup.traverseVisible(({ geometry: g }) => { if (g) n += Math.min(g.drawRange.count, (g.index || g.attributes.position).count) / 3; });
    return n;
  }

  function buildScenery() {
    if (sceneryGroup) disposeGroup(sceneryGroup);
    sceneryGroup = new THREE.Group();
    sky = SCENE.build(sceneryGroup, spec, theme) || null;
    scene.add(sceneryGroup);
    simplify();
    buildShades();
    frameScenery();
    if (!poolMesh) {
      // one texture: spotlight pool on the support + contact shadow under the vessel
      poolCanvas = document.createElement('canvas');
      poolCanvas.width = poolCanvas.height = 256;
      poolTex = new THREE.CanvasTexture(poolCanvas);
      paintPool();
      poolMesh = new THREE.Mesh(
        new THREE.PlaneGeometry(3.4, 3.4),
        new THREE.MeshBasicMaterial({ map: poolTex, transparent: true, depthWrite: false })
      );
      poolMesh.rotation.x = -Math.PI / 2;
      poolMesh.position.y = 0.012;
      scene.add(poolMesh);
    }
    poolMesh.scale.setScalar((spec.footR || spec.R) * 1.5);
  }

  // On a bar the glasses slide, and each takes its contact shadow along. These are twins
  // of the one the set has in the middle, hidden while nothing moves.
  let shades = [];
  function buildShades() {
    const rest = SCENE.bar && sceneryGroup.userData.shade;
    shades = rest ? [0, 1].map(() => {
      const m = new THREE.Mesh(rest.geometry, rest.material.clone());
      m.rotation.copy(rest.rotation);
      m.visible = false;
      rest.parent.add(m);
      return m;
    }) : [];
    cold = true;
  }
  const shadeCtl = {
    spot(a) {
      const rest = sceneryGroup && sceneryGroup.userData.shade;
      if (rest) rest.material.opacity = a;
      if (poolMesh) poolMesh.material.opacity = a;
    },
    under(i, x, z, scale, a) {
      const m = shades[i], rest = sceneryGroup.userData.shade;
      if (!m) return;
      m.visible = a > 0;
      m.material.opacity = a;
      m.scale.setScalar(scale);
      m.position.set(x / spec.k + rest.position.x * scale, rest.position.y, z / spec.k + rest.position.z * scale);
    },
  };

  // Things of a set that must not be cut at the lower edge (userData.whole): seen from
  // the place of rest they are in the picture completely, or not at all. One that hangs
  // from its origin may get smaller to fit, down to its userData.least. Things at the
  // sides (userData.wide) must fit between the left and the right edge.
  const restCam = new THREE.PerspectiveCamera();
  function frameScenery() {
    const { whole = [], wide = [] } = sceneryGroup ? sceneryGroup.userData : {};
    if (!(whole.length || wide.length) || !host.clientHeight) return;
    const lean = 11 * Math.PI / 180;
    restCam.projectionMatrix.copy(camera.projectionMatrix);
    restCam.position.set(camTarget.x, camTarget.y + autoRadius * Math.sin(lean), camTarget.z + autoRadius * Math.cos(lean));
    restCam.lookAt(camTarget);
    restCam.updateMatrixWorld();
    sceneryGroup.updateMatrixWorld(true);
    const at = (m, x, y, z) => m.localToWorld(new THREE.Vector3(x, y, z)).project(restCam);
    const edge = -1 + 2 * insets.bottom / host.clientHeight;
    for (const m of whole) {
      m.geometry.computeBoundingBox();
      const b = m.geometry.boundingBox;
      m.visible = false;
      for (let s = 1; s >= (m.userData.least || 1) - 1e-6 && !m.visible; s -= 0.05) {
        m.scale.setScalar(s);
        m.updateWorldMatrix(false, true);
        m.visible = at(m, (b.min.x + b.max.x) / 2, b.min.y, b.max.z).y > edge + (m.userData.least ? 0.02 : 0.05);
      }
    }
    for (const m of wide) {
      m.geometry.computeBoundingBox();
      const b = m.geometry.boundingBox;
      m.visible = [b.min.x, b.max.x].every((x) => Math.abs(at(m, x, (b.min.y + b.max.y) / 2, b.min.z).x) < 1);
    }
  }
  // the same things as they are now: seen, size, and how far above the reserved space, in pixels
  function framed() {
    const { whole = [], wide = [] } = sceneryGroup.userData;
    return {
      whole: whole.map((m) => {
        const b = m.geometry.boundingBox, y = m.localToWorld(new THREE.Vector3(0, b.min.y, b.max.z)).project(camera).y;
        return { seen: m.visible, size: m.scale.x, above: Math.round((y + 1) / 2 * host.clientHeight - insets.bottom) };
      }),
      wide: wide.map((m) => m.visible),
    };
  }

  // How much of the vessel the camera cannot see, 0..1, because something solid of the
  // scene is in between: a wall, or the side of a room (for debug()).
  function hidden() {
    const solid = [], ray = new THREE.Raycaster(), to = new THREE.Vector3(), side = new THREE.Vector3();
    scene.updateMatrixWorld(true);
    sceneryGroup.traverseVisible((m) => { if (m.isMesh && ![].concat(m.material)[0].transparent) solid.push(m); });
    side.setFromMatrixColumn(camera.matrixWorld, 0);
    let n = 0, behind = 0;
    for (let y = 0.1; y < 1; y += 0.2) for (let x = -0.8; x < 1; x += 0.4) {
      to.set(0, THREE.MathUtils.lerp(spec.fillBottom, spec.fillTop, y), 0).addScaledVector(side, x * spec.R).sub(camera.position);
      ray.far = to.length() - spec.R;
      ray.set(camera.position, to.normalize());
      n++;
      if (ray.intersectObjects(solid, false).length) behind++;
    }
    return behind / n;
  }

  // ---------------------------------------------------------------- pile precompute

  let money = createMoney(moneyLook(moneyWish, currency), CFG);
  // one extra kind at the end: the gold coins that lie on the table
  let KINDS = [], tableBucket = -1;
  function applyMoney() {
    KINDS = [...money.buckets, money.buckets.find((b) => b.key === 'gold')];
    tableBucket = KINDS.length - 1;
  }
  applyMoney();

  // Coins of a heap vessel, in the order that keeps the heap round (heap.js).
  // Notes stand upright in the middle and stick out at the top.
  function heapItems(rng, billRatio) {
    const eul = new THREE.Euler();
    return heapPlaces(spec.heap, spec.coinR, spec.coinH, rng).map((p) => {
      const isBill = p.d < 0.5 && rng() < billRatio * 1.15;
      const bucket = isBill ? money.pickBill(rng) : money.pickCoin(rng);
      const B = KINDS[bucket];
      const quat = new THREE.Quaternion();
      if (isBill) {
        const turn = (rng() - 0.5) * 1.7 + (rng() < 0.3 ? Math.PI : 0); // some show their back
        quat.setFromEuler(eul.set((rng() - 0.5) * 0.4, turn, (rng() - 0.5) * 0.55, 'YXZ'));
      } else {
        quat.setFromEuler(eul.set(
          (rng() - 0.5) * 0.5 + Math.sin(p.dir) * p.lean, rng() * Math.PI * 2,
          (rng() - 0.5) * 0.5 - Math.cos(p.dir) * p.lean, 'XZY'));
      }
      return {
        kind: B.kind, bucket, pos: new THREE.Vector3(p.x, p.y + (isBill ? 0.09 : 0), p.z), quat,
        tint: Math.floor(rng() * B.tints.length),
        s: B.scale[0] + rng() * (B.scale[1] - B.scale[0]), slot: 0,
      };
    });
  }

  function buildPile() {
    let items = [];
    const eul = new THREE.Euler();
    const qYaw = new THREE.Quaternion(), qTilt = new THREE.Quaternion(), qFlat = new THREE.Quaternion();
    qFlat.setFromEuler(new THREE.Euler(-Math.PI / 2, 0, 0));

    // per-vessel deterministic stream → a vessel's pile is identical every
    // session, independent of build order
    const rng = mulberry32(9000 + [...spec.key].reduce((a, ch) => a + ch.charCodeAt(0), 0) + (billsOn && money.bills.length ? 7 : 0));

    // notes only when enabled, and never in vessels narrower than a folded bill
    const billRatio = (billsOn && money.bills.length && spec.rIn(spec.fillBottom + 0.05) > 0.32) ? money.billRatio : 0;
    // Dollar notes lie against the glass, face outwards: in the middle of a jar
    // nobody would see them. Enough to cover about half of the wall, so that the
    // coins still show the level.
    const wallNotes = billRatio > 0 && money.atWall;
    // They end under the shoulder: a stiff note does not fit through a neck.
    const wallTop = Math.min(spec.fillTop, spec.kind === 'jar' ? spec.wallTop : 9);
    const wallH = wallTop - 0.12 - spec.fillBottom;
    const wallCount = wallNotes ? Math.round(1.05 * Math.PI * spec.rIn(spec.fillBottom + wallH * 0.4) * wallH / (money.noteW * money.noteH)) : 0;
    let wallNext = spec.fillBottom + 0.10, wallTurn = rng() * 7;

    if (spec.kind === 'heap') items = heapItems(rng, billRatio);

    const cr = spec.coinR;
    let y = spec.fillBottom;
    while (spec.kind !== 'heap' && y <= spec.fillTop) {
      const rl = spec.rIn(y);
      const mr = Math.max(0.02, rl + 0.012 - cr); // the outermost coins touch the glass
      const rlcr = rl / cr;
      // narrow vessels leave no room to tilt — coins lie nearly flat, like real
      // coins in a tiny jar; wide vessels get a gently tumbled look
      const tiltMax = spec.stage ? 0.35 : THREE.MathUtils.clamp((rlcr - 2.2) * 0.2, 0.03, 0.24);
      const slots = [];
      if (spec.stage) {
        // the stylized jar keeps its original Vogel-spiral pile
        const n = Math.max(3, Math.floor((mr * mr) / (cr * cr) * spec.density));
        const rot0 = rng() * Math.PI * 2;
        for (let i = 0; i < n; i++) {
          slots.push({
            rad: mr * Math.sqrt((i + 0.5) / n) * (0.94 + rng() * 0.1),
            th: i * 2.399963 + rot0 + (rng() - 0.5) * 0.6,
          });
        }
      } else {
        // exact concentric-ring packing for ALL real vessels: coins in a layer
        // can never overlap sideways (inner rings first)
        const rings = [];
        for (let r = mr; r > cr * 0.55; r -= cr * 2.02) rings.push(r);
        if (!rings.length || rings[rings.length - 1] >= cr * 2.0) rings.push(0);
        rings.reverse();
        for (const rr of rings) {
          const cnt = rr < cr * 1.02
            ? 1
            : Math.max(1, Math.floor(Math.PI / Math.asin(Math.min(1, cr / rr))));
          const phase = rng() * Math.PI * 2;
          for (let j = 0; j < cnt; j++) {
            slots.push({
              rad: rr === mr ? rr * (1 - rng() * 0.01) : Math.min(mr, rr * (1 + (rng() - 0.5) * 0.05)),
              th: phase + ((j + (rng() - 0.5) * 0.14) / cnt) * Math.PI * 2,
            });
          }
        }
      }
      for (const slot of slots) {
        let rad = slot.rad;
        const th = slot.th;
        const quat = new THREE.Quaternion();
        const isBill = !wallNotes && rng() < billRatio;
        // bills are wide — keep them off the glass wall
        if (isBill) rad = Math.min(rad, Math.max(0.03, spec.rIn(y) - 0.04 - 0.27));
        const yJit = spec.stage ? 0.03 : spec.coinH;
        const pos = new THREE.Vector3(Math.cos(th) * rad, y + (rng() - 0.5) * yJit, Math.sin(th) * rad);
        if (isBill) {
          qYaw.setFromEuler(eul.set(0, rng() * Math.PI * 2, 0));
          qTilt.setFromEuler(eul.set((rng() - 0.5) * 0.5, 0, (rng() - 0.5) * 0.5));
          quat.multiplyQuaternions(qYaw, qTilt).multiply(qFlat);
        } else {
          quat.setFromEuler(eul.set((rng() - 0.5) * 2 * tiltMax, rng() * Math.PI * 2, (rng() - 0.5) * 2 * tiltMax));
        }
        let bucket;
        if (isBill) {
          bucket = money.pickBill(rng);
        } else {
          bucket = money.pickCoin(rng);
        }
        const B = KINDS[bucket];
        items.push({
          kind: B.kind, bucket, pos, quat,
          tint: Math.floor(rng() * B.tints.length),
          s: B.scale[0] + rng() * (B.scale[1] - B.scale[0]),
          slot: 0,
        });
      }
      while (wallNotes && y >= wallNext && y <= wallTop - 0.12) {
        const bucket = money.pickBill(rng), th = wallTurn;
        wallTurn += 2.399963; // golden angle: they never line up
        wallNext += wallH / wallCount;
        // right behind the glass, in front of the coins, leaning with the wall
        const lean = Math.atan((spec.rIn(y + 0.11) - spec.rIn(y - 0.05)) / 0.16);
        const rad = spec.rIn(y + 0.03) + (spec.kind === 'sphere' ? -0.012 : 0.012);
        items.push({
          kind: 'bill', bucket, tint: 0, s: 1, slot: 0,
          pos: new THREE.Vector3(Math.cos(th) * rad, y + 0.03, Math.sin(th) * rad),
          quat: new THREE.Quaternion().setFromEuler(eul.set(lean, Math.PI / 2 - th, (rng() - 0.5) * 0.9, 'YXZ')),
        });
      }
      // flatter coins stack tighter (real small-jar behaviour)
      const stepF = spec.stage ? 1 : (1.16 + tiltMax) / 1.42;
      y += spec.layerStep * stepF * (0.94 + rng() * 0.12);
    }

    // The last few bills stand up in the neck, poking out of the mouth —
    // the iconic full-tip-jar look. Only for jars with a real neck.
    const poked = [];
    if (spec.kind === 'jar' && spec.mouthR > 0.17 && !wallNotes) {
      const pokeY = Math.min(spec.topY - 0.42, spec.fillTop + 0.05); // stays under the lid
      for (let i = items.length - 1; i >= Math.floor(items.length * 0.86) && poked.length < 6; i--) {
        const it = items[i];
        if (it.kind !== 'bill') continue;
        poked.push(i);
        const a = rng() * Math.PI * 2, rr = rng() * Math.min(0.14, spec.mouthR * 0.35);
        it.pos.set(Math.cos(a) * rr, pokeY + rng() * 0.16, Math.sin(a) * rr);
        qYaw.setFromEuler(eul.set(0, rng() * Math.PI * 2, 0));
        qTilt.setFromEuler(eul.set((rng() - 0.5) * 0.35, 0, Math.PI / 2 + (rng() - 0.5) * 0.3));
        it.quat.copy(qYaw).multiply(qTilt);
      }
    }

    // ---- the large jars hold very many coins, and the ones deep inside are
    // never seen: `core` with its picture stands there. Keep the wall, the top
    // of the full pile and enough of the rest for a lively surface on the way up.
    if (spec.kind !== 'heap' && items.length > 900) {
      const top = spec.fillTop - 3.2 * spec.layerStep;
      const keep = 0.45 - items.length / 12000;
      items = items.filter((it) => it.kind === 'bill' || it.pos.y > top
        || Math.hypot(it.pos.x, it.pos.z) > spec.rIn(it.pos.y) - 0.02 - cr * 2.6 || rng() < keep);
    }

    // ---- "full": up to a dozen coins roll onto the table around the vessel. They
    // are decoration for the last moment; the level itself is all inside.
    const nIn = items.length;
    const gold = KINDS[tableBucket], lying = [];
    // Some vessels name the places. For the others there is this room, for all scenes: the
    // narrowest table ends 1.1 k in front of the middle, and further back than 0.3 k stand the
    // full vessels. Small jars have large coins for their table, so fewer than a dozen may fit there.
    const r0 = spec.kind === 'heap' ? Math.max(spec.R + 0.05, spec.footR + cr + 0.02) : spec.R + cr + 0.05, r1 = Math.max(r0 + 3.5 * cr, 1.9 * spec.k);
    const front = 1.1 * spec.k - cr, back = cr - 0.3 * spec.k;
    // beside the smallest ones an upright phone shows only this much, and less further in front
    const tooWide = (x, z) => spec.k < 0.5 && Math.abs(x) + cr > 1.98 * spec.k - 0.3 * z;
    for (let n = 0; n < 1500 && lying.length < CFG.tableCoins; n++) {
      const th = (rng() - 0.5) * Math.PI, rad = r0 + (r1 - r0) * rng();
      let x = Math.cos(th) * rad * (lying.length % 2 ? 1 : -1), z = Math.sin(th) * rad;
      if (spec.table) [x, z] = spec.table[lying.length];
      else if (z > front || z < back || tooWide(x, z) || lying.some((o) => Math.hypot(o.x - x, o.z - z) < 2.08 * cr)) continue;
      const pos = new THREE.Vector3(x, -0.02 + spec.coinH * 0.5 + 0.004 + 0.012, z);
      lying.push(pos);
      items.push({
        kind: 'coin', bucket: tableBucket, out: true, pos,
        quat: new THREE.Quaternion().setFromEuler(eul.set((rng() - 0.5) * 0.1, rng() * Math.PI * 2, (rng() - 0.5) * 0.1, 'XYZ')),
        tint: Math.floor(rng() * gold.tints.length),
        s: gold.scale[0] + rng() * (gold.scale[1] - gold.scale[0]), slot: 0,
      });
    }

    // per-bucket slots + prefix counts (sequence prefix → InstancedMesh.count)
    const bucketCounts = KINDS.map(() => 0);
    const prefs = KINDS.map(() => [0]);
    for (const it of items) {
      it.slot = bucketCounts[it.bucket]++;
      for (let b = 0; b < KINDS.length; b++) prefs[b].push(bucketCounts[b]);
    }
    return { items, bucketCounts, prefs, poked, nIn };
  }

  let pile = { items: [], bucketCounts: [], prefs: [], poked: [], nIn: 0 };
  let items = [];
  let meshes = [];
  let coinGeo = null;

  let bentGeo = null, stream = null, core = null;

  // a note that lies against the inside of a round glass
  function bendNote(geo, radius) {
    const g = geo.clone(), p = g.attributes.position;
    for (let i = 0; i < p.count; i++) {
      const a = p.getX(i) / radius, rr = radius + p.getZ(i) * 0.6;
      p.setX(i, Math.sin(a) * rr);
      p.setZ(i, Math.cos(a) * rr - radius);
    }
    g.computeVertexNormals();
    return g;
  }

  function coinMaterial(B) {
    // metalness < 1 leaves a diffuse floor so coins never go fully black
    return new THREE.MeshStandardMaterial({
      map: B.map, metalness: 0.82, roughness: 0.34, envMapIntensity: 1.25 * (SCENE.coinEnv || 1),
      emissive: SCENE.coinWarm || 0, emissiveMap: SCENE.coinWarm ? B.map : null,
    });
  }

  function buildMoney() {
    for (const m of meshes) {
      m.removeFromParent();
      m.material.dispose();
      m.dispose(); // frees instance buffers
    }
    if (stream) { stream.removeFromParent(); for (const m of stream.children) { m.material.dispose(); m.dispose(); } }
    if (coinGeo) coinGeo.dispose();
    if (bentGeo) bentGeo.dispose();
    bentGeo = null;
    coinGeo = coinGeometry(spec.coinR, spec.coinH);
    if (spec.fillMode === 'liquid') {
      buildStream();
      // beer, not coins: the whole instanced-money machinery goes dormant
      // (empty pile → every coin path in the loop self-disables)
      pile = { items: [], bucketCounts: KINDS.map(() => 0), prefs: KINDS.map(() => [0]), poked: [], nIn: 0 };
      items = pile.items;
      buildCore();
      meshes = [];
      return;
    }

    pile = buildPile();
    items = pile.items;
    shotStale = true;
    buildCore();
    if (items.length > 900) { // coins so small that fewer corners look round
      coinGeo.dispose();
      coinGeo = coinGeometry(spec.coinR, spec.coinH, 10);
    }
    buildStream();
    if (money.atWall && spec.kind !== 'heap') {
      bentGeo = bendNote(money.billGeo, spec.rIn(spec.fillBottom + 0.3) + 0.012);
    }

    meshes = KINDS.map((B, b) => {
      const cap = Math.max(1, pile.bucketCounts[b]);
      const mesh = B.kind === 'coin'
        ? new THREE.InstancedMesh(coinGeo, coinMaterial(B), cap)
        : new THREE.InstancedMesh(bentGeo || money.billGeo, new THREE.MeshStandardMaterial({
          map: B.map, metalness: 0, roughness: 0.8, envMapIntensity: 0.4,
          side: money.look === 'usd' ? THREE.FrontSide : THREE.DoubleSide,
        }), cap);
      mesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
      mesh.frustumCulled = false; // matrices stream in; geometry-based culling would be wrong
      // the money moves with the vessel, the coins on the table stay
      (b === tableBucket ? scene : live).add(mesh);
      return mesh;
    });

    const col = new THREE.Color();
    const M = new THREE.Matrix4();
    for (const it of items) {
      const mesh = meshes[it.bucket];
      col.setHex(KINDS[it.bucket].tints[it.tint]);
      mesh.setColorAt(it.slot, col);
      M.compose(it.pos, it.quat, new THREE.Vector3(it.s, it.s, it.s));
      mesh.setMatrixAt(it.slot, M);
    }
    for (const m of meshes) {
      if (m.instanceColor) m.instanceColor.needsUpdate = true;
      m.count = 0;
    }
  }

  // Coins in the air during a change of vessels: poured into the bag, or
  // raining into the vessel while a large tip fills several. They are the same mix
  // as the money inside, one mesh for each kind.
  const STREAM = 56;
  let falling = [];                // coin number i → { mesh, slot, s }
  function buildStream() {
    const rng = mulberry32(61), c = new THREE.Color(), kinds = new Map();
    stream = new THREE.Group();
    stream.visible = false;
    falling = [];
    for (let i = 0; i < STREAM; i++) {
      const b = money.pickCoin(rng), B = KINDS[b];
      if (!kinds.has(b)) {
        const m = new THREE.InstancedMesh(coinGeo, coinMaterial(B), STREAM);
        m.frustumCulled = false;
        m.count = 0;
        kinds.set(b, m);
        stream.add(m);
      }
      const mesh = kinds.get(b), slot = mesh.count++;
      mesh.setColorAt(slot, c.setHex(B.tints[i % B.tints.length]));
      falling.push({ mesh, slot, s: (B.scale[0] + B.scale[1]) / 2 });
    }
    for (const m of stream.children) m.count = 0;
    scene.add(stream);
  }
  const SE = new THREE.Euler(), SQ = new THREE.Quaternion(), SP = new THREE.Vector3(), SS = new THREE.Vector3(), SM = new THREE.Matrix4();
  const streamCtl = {
    show(n) {
      stream.visible = n > 0;
      for (const m of stream.children) m.count = 0;
      for (let i = 0; i < n; i++) falling[i].mesh.count++;
    },
    at(i, x, y, z) {
      SQ.setFromEuler(SE.set(i * 1.7 + y * 2.6, i * 2.9, i * 0.8 + y * 1.9));
      const { mesh, slot, s } = falling[i];
      mesh.setMatrixAt(slot, SM.compose(SP.set(x, y, z), SQ, SS.setScalar(s)));
      mesh.instanceMatrix.needsUpdate = true;
    },
  };

  // ---------------------------------------------------------------- sparkles

  const SPARKS = 96;
  const sparkGeo = new THREE.BufferGeometry();
  const sparkPos = new Float32Array(SPARKS * 3);
  const sparkLife = new Float32Array(SPARKS);
  const sparkSize = new Float32Array(SPARKS);
  sparkGeo.setAttribute('position', new THREE.BufferAttribute(sparkPos, 3));
  sparkGeo.setAttribute('aLife', new THREE.BufferAttribute(sparkLife, 1));
  sparkGeo.setAttribute('aSize', new THREE.BufferAttribute(sparkSize, 1));
  const sparkMat = new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
    uniforms: { uScale: { value: 600 } },
    vertexShader: `
      attribute float aLife; attribute float aSize;
      uniform float uScale; varying float vLife;
      void main() {
        vLife = aLife;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        float s = aSize * (1.7 - aLife * 0.7) * step(0.001, aLife);
        gl_PointSize = s * uScale / max(0.1, -mv.z);
        gl_Position = projectionMatrix * mv;
      }`,
    fragmentShader: `
      varying float vLife;
      void main() {
        vec2 p = gl_PointCoord * 2.0 - 1.0;
        float r = length(p);
        float star = max(0.0, 1.0 - abs(p.x * p.y) * 6.0);
        float a = vLife * (pow(max(0.0, 1.0 - r), 1.6) + pow(star, 4.0) * 0.6);
        gl_FragColor = vec4(1.0, 0.88, 0.55, a);
      }`,
  });
  const sparks = new THREE.Points(sparkGeo, sparkMat);
  sparks.frustumCulled = false;
  scene.add(sparks);
  let sparkCursor = 0, sparksAlive = 0;

  function sparkleAt(p, s) {
    const i = sparkCursor;
    sparkCursor = (sparkCursor + 1) % SPARKS;
    sparkPos[i * 3] = p.x; sparkPos[i * 3 + 1] = p.y + 0.05; sparkPos[i * 3 + 2] = p.z;
    sparkLife[i] = 1;
    sparkSize[i] = s !== undefined ? s : 0.06 + rng() * 0.06;
    sparksAlive++;
    sparkGeo.attributes.position.needsUpdate = true;
  }

  function updateSparks(dt) {
    if (!sparksAlive) return;
    sparksAlive = 0;
    for (let i = 0; i < SPARKS; i++) {
      if (sparkLife[i] > 0) {
        sparkLife[i] = Math.max(0, sparkLife[i] - dt * 2.6);
        if (sparkLife[i] > 0) sparksAlive++;
      }
    }
    sparkGeo.attributes.aLife.needsUpdate = true;
  }

  // ---------------------------------------------------------------- star glints
  // The proper "✨": now and then a coin catches the light with a slow 4-ray
  // star flash — bigger and hotter than the landing dust above, colors >1 so
  // the bloom pass flares it. Each star gets a random ray orientation.

  const STARS = 10;
  const starGeo = new THREE.BufferGeometry();
  const starPos = new Float32Array(STARS * 3);
  const starLife = new Float32Array(STARS);
  const starSizeA = new Float32Array(STARS);
  const starRot = new Float32Array(STARS);
  starGeo.setAttribute('position', new THREE.BufferAttribute(starPos, 3));
  starGeo.setAttribute('aLife', new THREE.BufferAttribute(starLife, 1));
  starGeo.setAttribute('aSize', new THREE.BufferAttribute(starSizeA, 1));
  starGeo.setAttribute('aRot', new THREE.BufferAttribute(starRot, 1));
  const starMat = new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
    uniforms: { uScale: { value: 600 } },
    vertexShader: `
      attribute float aLife; attribute float aSize; attribute float aRot;
      uniform float uScale; varying float vLife; varying float vRot;
      void main() {
        vLife = aLife; vRot = aRot;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        float k = 1.0 - aLife;
        float pop = sin(3.14159 * min(1.0, k * 1.15)); // quick bloom, soft fade
        gl_PointSize = aSize * (0.35 + pop) * uScale / max(0.1, -mv.z) * step(0.001, aLife);
        gl_Position = projectionMatrix * mv;
      }`,
    fragmentShader: `
      varying float vLife; varying float vRot;
      void main() {
        float c = cos(vRot), s = sin(vRot);
        vec2 p = gl_PointCoord * 2.0 - 1.0;
        p = mat2(c, -s, s, c) * p;
        float r = length(p);
        // 4 long rays on the rotated axes + 4 short diagonals + a hot core;
        // the ray term fades with radius so the cross tapers like a real glint
        float rays = max(0.0, 1.0 - abs(p.x * p.y) * 7.0) * max(0.0, 1.0 - r * 0.8);
        vec2 d = mat2(0.7071, -0.7071, 0.7071, 0.7071) * p;
        float diag = max(0.0, 1.0 - abs(d.x * d.y) * 26.0) * max(0.0, 1.0 - r * 1.15);
        float core = pow(max(0.0, 1.0 - r * 1.6), 2.2);
        float k = 1.0 - vLife;
        float glow = sin(3.14159 * min(1.0, k * 1.15));
        float a = glow * (pow(rays, 4.0) + pow(diag, 5.0) * 0.4 + core);
        vec3 col = vec3(1.35, 1.18, 0.85) * (0.7 + 0.6 * glow); // >1 → blooms
        gl_FragColor = vec4(col, a);
      }`,
  });
  const stars = new THREE.Points(starGeo, starMat);
  stars.frustumCulled = false;
  scene.add(stars);
  let starCursor = 0, starsAlive = 0;
  const STAR_V = new THREE.Vector3();

  function starAt(p, s) {
    const i = starCursor;
    starCursor = (starCursor + 1) % STARS;
    // nudge toward the camera so neighbouring coins don't clip the rays
    STAR_V.copy(camera.position).sub(p).normalize().multiplyScalar(0.09);
    starPos[i * 3] = p.x + STAR_V.x;
    starPos[i * 3 + 1] = p.y + 0.03 + STAR_V.y;
    starPos[i * 3 + 2] = p.z + STAR_V.z;
    starLife[i] = 1;
    starSizeA[i] = s !== undefined ? s : 0.26 + rng() * 0.2;
    starRot[i] = rng() * Math.PI;
    starsAlive++;
    starGeo.attributes.position.needsUpdate = true;
    starGeo.attributes.aRot.needsUpdate = true;
    starGeo.attributes.aSize.needsUpdate = true;
  }

  function updateStars(dt) {
    if (!starsAlive) return;
    starsAlive = 0;
    for (let i = 0; i < STARS; i++) {
      if (starLife[i] > 0) {
        starLife[i] = Math.max(0, starLife[i] - dt * 1.15);
        if (starLife[i] > 0) starsAlive++;
      }
    }
    starGeo.attributes.aLife.needsUpdate = true;
  }

  // ------------------------------------------------------------ confetti (goal!)

  const CONF = 160;
  const confGeo = new THREE.BufferGeometry();
  const confPos = new Float32Array(CONF * 3);
  const confLife = new Float32Array(CONF);
  const confSize = new Float32Array(CONF);
  const confCol = new Float32Array(CONF * 3);
  const confVel = new Float32Array(CONF * 3);
  confGeo.setAttribute('position', new THREE.BufferAttribute(confPos, 3));
  confGeo.setAttribute('aLife', new THREE.BufferAttribute(confLife, 1));
  confGeo.setAttribute('aSize', new THREE.BufferAttribute(confSize, 1));
  confGeo.setAttribute('aCol', new THREE.BufferAttribute(confCol, 3));
  // normal blending, not additive — flakes must read as paper against the
  // bright beam the burst flies through
  const confMat = new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: THREE.NormalBlending,
    uniforms: { uScale: { value: 600 } },
    vertexShader: `
      attribute float aLife; attribute float aSize; attribute vec3 aCol;
      uniform float uScale;
      varying float vLife; varying vec3 vCol;
      void main() {
        vLife = aLife; vCol = aCol;
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        gl_PointSize = aSize * uScale * step(0.001, aLife) / max(0.1, -mv.z);
        gl_Position = projectionMatrix * mv;
      }`,
    fragmentShader: `
      varying float vLife; varying vec3 vCol;
      void main() {
        float r = length(gl_PointCoord * 2.0 - 1.0);
        float a = smoothstep(1.0, 0.72, r) * min(1.0, vLife * 2.2);
        gl_FragColor = vec4(vCol, a);
      }`,
  });
  const confetti = new THREE.Points(confGeo, confMat);
  confetti.frustumCulled = false;
  scene.add(confetti);
  let confAlive = 0;

  let confCursor = 0;

  // rotating pool → goal bursts and milestone mini-bursts can overlap freely
  function spawnConfetti(n, sizeMul = 1) {
    for (let k = 0; k < n; k++) {
      const i = confCursor;
      confCursor = (confCursor + 1) % CONF;
      confPos[i * 3] = (rng() - 0.5) * 0.6;
      confPos[i * 3 + 1] = (spec.dropY || spec.topY) + 0.15 + rng() * 0.2;
      confPos[i * 3 + 2] = (rng() - 0.5) * 0.6;
      confVel[i * 3] = (rng() - 0.5) * 3.6;
      confVel[i * 3 + 1] = 2.0 + rng() * 2.6;
      confVel[i * 3 + 2] = (rng() - 0.5) * 3.6;
      confLife[i] = 1;
      confSize[i] = (0.1 + rng() * 0.12) * sizeMul;
      const c = confPalette[k % confPalette.length];
      confCol[i * 3] = c[0]; confCol[i * 3 + 1] = c[1]; confCol[i * 3 + 2] = c[2];
    }
    confAlive = Math.min(CONF, confAlive + n);
    confGeo.attributes.aCol.needsUpdate = true;
  }

  function updateConfetti(dt) {
    if (!confAlive) return;
    confAlive = 0;
    // paper physics: pop up, heavy drag, then flutter down past the jar
    const drag = 1 - 1.1 * dt;
    for (let i = 0; i < CONF; i++) {
      if (confLife[i] <= 0) continue;
      confLife[i] = Math.max(0, confLife[i] - dt * 0.22);
      if (confLife[i] > 0) confAlive++;
      confVel[i * 3 + 1] -= 2.4 * dt;
      confVel[i * 3] *= drag; confVel[i * 3 + 1] *= drag; confVel[i * 3 + 2] *= drag;
      confPos[i * 3] += confVel[i * 3] * dt + Math.sin((1 - confLife[i]) * 9 + i) * dt * 0.35;
      confPos[i * 3 + 1] += confVel[i * 3 + 1] * dt;
      confPos[i * 3 + 2] += confVel[i * 3 + 2] * dt;
    }
    confGeo.attributes.position.needsUpdate = true;
    confGeo.attributes.aLife.needsUpdate = true;
  }

  // ---------------------------------------------------------------- pour / drain state

  let spawnedN = 0;           // items spawned (airborne + settled + draining)
  let targetN = 0;
  let spawnAcc = 0, spawnInterval = 0.03;
  const air = [];             // {i, t, dur, from, q0, axis, w, sparked}
  const drains = [];          // {i, t}  t<0 → stagger delay
  const drainedDone = new Set();

  const M4 = new THREE.Matrix4();
  const V3 = new THREE.Vector3();
  const SC = new THREE.Vector3();
  const Q1 = new THREE.Quaternion();

  function setTransform(it, x, y, z, q, s) {
    V3.set(x, y, z);
    SC.setScalar(Math.max(0.0001, s));
    M4.compose(V3, q, SC);
    meshes[it.bucket].setMatrixAt(it.slot, M4);
  }

  function restoreItem(i) {
    const it = items[i];
    setTransform(it, it.pos.x, it.pos.y, it.pos.z, it.quat, it.s);
  }

  function updateCounts() {
    for (let b = 0; b < meshes.length; b++) meshes[b].count = pile.prefs[b][spawnedN];
    fillCore(spawnedN - air.length);
  }

  // Coins lie loosely, and through a clear jar one would see the gaps between
  // them. A body behind the outer coins wears the picture of the pile and ends
  // a little below its top.
  function buildCore() {
    if (core) {
      for (const m of [core, core.userData.cap]) { m.removeFromParent(); m.geometry.dispose(); m.material.dispose(); }
      core = null;
    }
    if (spec.kind === 'heap' || !items.length || spec.rIn(spec.fillBottom + 0.05) < 0.3) return;
    const pts = [];
    for (let i = 0; i <= 12; i++) {
      const y = spec.fillBottom + (spec.fillTop - spec.fillBottom) * (i / 12);
      pts.push(new THREE.Vector2(Math.max(0.02, spec.rIn(y) - spec.coinR * 1.5), y));
    }
    const geo = new THREE.LatheGeometry(pts, 24);
    const p = geo.attributes.position, uv = geo.attributes.uv;
    // half a coin aside from the real ones, or it would only repeat their gaps
    for (let i = 0; i < p.count; i++) uv.setXY(i, 0.5 - p.getX(i) / spec.R / 2, (p.getY(i) + 0.05) / (spec.fillTop + 0.09));
    const mat = new THREE.MeshBasicMaterial({ map: pileTarget().texture, side: THREE.DoubleSide });
    const top = { value: 0 };
    mat.onBeforeCompile = (sh) => {
      sh.uniforms.uTop = top;
      sh.vertexShader = sh.vertexShader.replace('void main() {', 'varying float vUp;\nvoid main() {\n vUp = position.y;');
      sh.fragmentShader = sh.fragmentShader.replace('void main() {', 'varying float vUp; uniform float uTop;\nvoid main() {\n if (vUp > uTop) discard;');
    };
    core = new THREE.Mesh(geo, mat);
    core.userData.top = top;
    core.userData.radius = (y) => Math.max(0.02, spec.rIn(y) - spec.coinR * 1.5);
    const cap = new THREE.Mesh(new THREE.CircleGeometry(1, 24), new THREE.MeshBasicMaterial({ map: topShot.texture, color: mat.color }));
    cap.rotation.x = -Math.PI / 2;
    cap.visible = false;
    core.userData.cap = cap;
    live.add(cap);
    core.visible = false;
    live.add(core);
  }
  function fillCore(n) {
    if (!core) return;
    const top = n > 12 ? items[Math.min(pile.nIn, n) - 1].pos.y - 0.07 : 0;
    core.visible = top > spec.fillBottom;
    core.userData.top.value = top;
    const cap = core.userData.cap;
    cap.visible = core.visible;
    cap.position.y = top;
    cap.scale.setScalar(core.userData.radius(top));
  }

  function randomQuat() {
    return new THREE.Quaternion().setFromEuler(
      new THREE.Euler(rng() * Math.PI * 2, rng() * Math.PI * 2, rng() * Math.PI * 2)
    );
  }

  let spawnSeq = 0;
  function spawnItem(i) {
    const it = items[i];
    let from;
    if (it.out) {
      // the coins on the table fall OUTSIDE the glass: spawn on a ring just past
      // the widest radius, roughly above the landing angle (a short chord never
      // crosses the vessel)
      const a = Math.atan2(it.pos.z, it.pos.x) + (rng() - 0.5) * 0.5;
      const sr = Math.max(spec.R + 0.2, Math.hypot(it.pos.x, it.pos.z)) + rng() * 0.1;
      from = new THREE.Vector3(
        Math.cos(a) * sr,
        (spec.dropY || spec.topY) + 0.25 + rng() * 0.35,
        Math.sin(a) * sr
      );
    } else {
      // golden-angle sequence over the mouth → consecutive coins never share a
      // column, so they don't visibly overlap each other mid-air
      const sr = Math.max(0.03, spec.mouthR * 0.42);
      const ga = spawnSeq * 2.39996;
      const gr = Math.sqrt(((spawnSeq % 9) + 0.5) / 9) * sr;
      spawnSeq++;
      from = new THREE.Vector3(
        Math.cos(ga) * gr,
        (spec.dropY || spec.topY) + 0.2 + rng() * 0.32,
        Math.sin(ga) * gr
      );
    }
    const dur = Math.sqrt((2 * Math.max(0.15, from.y - it.pos.y)) / CFG.gravity);
    const axis = new THREE.Vector3(rng() - 0.5, rng() - 0.5, rng() - 0.5).normalize();
    air.push({ i, t: 0, dur, from, q0: randomQuat(), axis, w: 4 + rng() * 7, sparked: false });
    setTransform(it, from.x, from.y, from.z, Q1.copy(it.quat), it.s * 0.9);
  }

  // The level: everything below "full" happens in or on the vessel (nIn items);
  // only "full" itself adds the coins on the table.
  function countFromPct(pct) {
    if (pct >= 199.95) return items.length;
    if (pct <= 0) return 0;
    return Math.max(1, Math.round((pile.nIn * pct) / 200)); // the first tip is always seen
  }

  function pctFromCount(c) {
    return pile.nIn ? Math.min(200, (c / pile.nIn) * 200) : 0;
  }

  // ------------------------------------------------------- the change of vessels
  // The HOST already did the accounting. The director here owns the counts and
  // the order; the motion comes from changeovers/. The contract (PROTOCOL.md):
  // one `vesselFull` per tip that fills a vessel, one `rolloverDone` per full
  // vessel that reaches the side, and at rest the picture always equals the
  // host's numbers.

  let change = null;       // the running change, see beginChange
  const owed = [];         // vessels to retire, one entry per tip that filled any
  let leaving = [];        // full copies that found no place and fade away

  const glowMesh = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.MeshBasicMaterial({
    map: canvasTexture(128, 128, (g) => {
      const grad = g.createRadialGradient(64, 64, 4, 64, 64, 63);
      grad.addColorStop(0, 'rgba(255,205,110,0.75)');
      grad.addColorStop(0.4, 'rgba(255,190,90,0.28)');
      grad.addColorStop(1, 'rgba(255,190,90,0)');
      g.fillStyle = grad;
      g.fillRect(0, 0, 128, 128);
    }),
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, toneMapped: false,
  }));
  glowMesh.visible = false;
  scene.add(glowMesh);
  function setGlow(v) {
    glowMesh.visible = v > 0.01;
    glowMesh.material.opacity = v;
    glowMesh.material.color.setHex(SCENE.glow || 0xffffff);
    glowMesh.scale.setScalar(4.4 * spec.k);
    glowMesh.position.set(0, 1.1 * spec.k, -0.45 * spec.k);
  }

  const FULL_LEVEL = {
    level(f) {
      if (liquid) { liquid.setLevel(f * 100); return; }
      const n = Math.round(pile.nIn * f);
      for (let b = 0; b < meshes.length; b++) if (b !== tableBucket) meshes[b].count = pile.prefs[b][n];
      fillCore(n);
    },
  };

  function tableCoins(f) { // 1 = they lie there, 0 = gone
    if (!meshes.length) return;
    const m = meshes[tableBucket];
    m.count = f > 0 ? pile.bucketCounts[tableBucket] : 0;
    for (let i = pile.nIn; i < items.length; i++) {
      const it = items[i];
      setTransform(it, it.pos.x, it.pos.y, it.pos.z, it.quat, it.s * (f > 0 ? f : 1));
    }
    m.instanceMatrix.needsUpdate = true;
  }

  function beginChange() {
    const n = owed.shift();
    const spot = shelfSpot(bankedJars);
    // from here on the pile is empty; what the audience sees is the full
    // vessel in the hands of the changeover
    targetN = 0; spawnedN = 0; spawnAcc = 0; levelPct = 0;
    air.length = 0; drains.length = 0; drainedDone.clear();
    liquidPour = null; liquidPct = 0; liquidTarget = 0;
    milestonesFired.clear();
    FULL_LEVEL.level(1);
    if (liquid) { liquid.pour(false); liquid.calm(); }
    const motion = REDUCED ? still : spec.change === 'shut' && hinge ? shut : bagMesh && spec.change === 'spill' ? spill : bagMesh && spec.change === 'pour' ? pour : liquid && SCENE.bar ? push : slide;
    change = {
      n, first: bankedJars, t: 0, landed: 0, arrived: false, rainAt: -1, table: 1,
      co: motion({
        k: spec.k, rim: spec.rim, chute: spec.chute, hinge, press: pressMoney, live, next, lid: lidMesh, bag: bagMesh, money: FULL_LEVEL, stream: streamCtl, spot,
        // once it has landed it belongs to the shelf, and may already fade
        copy: { put: (x, y, z, s, turn) => { if (!change || !change.landed) putCopy(spot.slot, x, y, z, s, turn); }, hide: () => hideCopy(spot.slot) },
        glow: setGlow, shade: shadeCtl,
      }),
    };
  }

  // one full vessel stands at the side: count it, say so
  function land(i) {
    const s = shelfSpot(i);
    putCopy(s.slot, s.x, s.y, s.z, s.scale, s.turn);
    if (s.over) leaving = [...leaving.filter((o) => o.slot !== s.slot), { ...s, t: 0 }];
    change.landed++;
    bankedJars++;
    pendingRollovers = Math.max(0, pendingRollovers - 1);
    sparkleAt(V3.set(s.x, s.y + 0.5 * spec.k, s.z), 0.09 * Math.max(0.5, spec.k));
    sound.clink();
    emit({ type: 'event', kind: 'rolloverDone', jarPct: 0 });
  }

  function updateChange(dt) {
    const had = leaving.length;
    leaving = leaving.filter((s) => {
      s.t += dt;
      const f = Math.min(1, s.t / 0.45);
      if (f < 1) putCopy(s.slot, s.x, s.y + f * 0.25 * spec.k, s.z, s.scale * (1 - f * f), s.turn);
      else hideCopy(s.slot);
      return f < 1;
    });
    if (!change && had && !leaving.length) trimCopies();
    if (!change) return;
    const c = change;
    c.t += dt;
    const st = c.co.update(c.t);
    if (c.table > 0) {
      const f = 1 - easeSm((c.t - 0.45) / 0.4);
      c.table = f;
      tableCoins(f);
    }
    if (st.done && c.landed === 0) land(c.first);
    if (st.arrived) c.arrived = true;
    if (!c.arrived || c.landed === 0) return;

    // a large tip: coins rain into the vessel without a pause while one full
    // vessel after another lands at the side
    const more = c.n - 1;
    if (more > 0) {
      if (c.rainAt < 0) c.rainAt = c.t;
      const gap = REDUCED ? 0 : Math.min(0.4, 1.5 / more), along = liquid && SCENE.bar;
      const fall = REDUCED ? 0.01 : along ? 0.55 : 0.3;
      const t = c.t - c.rainAt;
      for (let j = c.landed - 1; j < more; j++) {
        const f = (t - j * gap) / fall;
        if (f < 0) break;
        if (f >= 1) { land(c.first + 1 + j); continue; }
        const s = shelfSpot(c.first + 1 + j);
        if (leaving.some((o) => o.slot === s.slot)) continue; // one still fades at this very spot
        if (along) { // it comes out from behind the glass that is being filled
          const a = lanePlace(s, spec.k, { x: s.side * 0.2 * spec.k, z: -1.15 * spec.k, scale: s.scale, clear: spec.R + shelf.r + 0.06 * spec.k }, 1 - (1 - f) ** 2);
          putCopy(s.slot, a.x, s.y, a.z, a.scale, s.turn * f);
        } else putCopy(s.slot, s.x, s.y + (1 - f * f) * 1.3 * spec.k, s.z, s.scale, s.turn);
      }
      if (!REDUCED && !liquid) {
        const k = spec.k, top = (spec.dropY || spec.topY) + 1.6 * k, low = spec.fillBottom + 0.05;
        const wide = spec.kind === 'heap' ? 0.42 : Math.max(0.04, spec.mouthR * 0.7);
        for (let i = 0; i < STREAM; i++) {
          const f = (i / STREAM + t * 1.3) % 1;
          const on = t - f / 1.3 > 0;
          streamCtl.at(i, (((i * 37) % 23) / 11 - 1) * wide, on ? top + (low - top) * f * f : -99, (((i * 53) % 19) / 9 - 1) * wide);
        }
        streamCtl.show(STREAM);
      } else if (!REDUCED) {
        // the tap stays open and one glass after another gets full; never faster than the eye likes
        // the first beer has to land before the level rises
        const all = more * gap, run = Math.max(0, t - FALL) / (all - FALL), times = Math.max(1, Math.min(more, Math.floor(all / 0.4)));
        liquid.pour(t < all);
        liquid.setExcite(0.7);
        FULL_LEVEL.level(t < all ? (run ? easeSm((run * times) % 1) * 0.99 + 0.01 : 0) : 0);
      }
      if (c.landed < c.n) return;
    }
    endChange();
    if (owed.length) fillTo(pctScale());      // another tip filled one meanwhile
    else landRemainder();
  }

  // Everything back at rest: vessel on its place, nothing in the air.
  function endChange() {
    if (!change) return;
    change.co.cancel();
    change = null;
    if (liquid) liquid.pour(false);
    streamCtl.show(0);
    tableCoins(0);
    celebrated200 = false;
    refreshShelf();
    if (shelfStale) { buildShelf(); resize(); } // turned meanwhile: a new shelf, and the picture that fits it
  }

  function landRemainder() {
    const p = Math.max(0, afterPct);
    afterPct = -1;
    if (REDUCED) fillInstant(p); else fillTo(p);
  }

  // the shelf shows exactly the vessels that are counted
  function refreshShelf() {
    for (let i = 0; i < shelf.capacity + OUT; i++) {
      if (leaving.some((o) => o.slot === i)) continue;
      if (i >= standing()) { hideCopy(i); continue; }
      const s = shelfSpot(i);
      putCopy(i, s.x, s.y, s.z, s.scale, s.turn);
    }
    trimCopies();
  }

  // Settings changed or the vessel was rebuilt while a change was owed or
  // running: the host has already banked those vessels, so they stand at the
  // side at once. Returns the level that was waiting, or null if none was.
  function settle() {
    if (!change && pendingRollovers === 0) return null;
    const waiting = Math.max(0, afterPct);
    bankedJars += pendingRollovers;
    pendingRollovers = 0;
    owed.length = 0;
    afterPct = -1;
    leaving = [];
    endChange();
    refreshShelf();
    levelPct = waiting;
    return waiting;
  }

  function pourToCount(n) {
    targetN = Math.max(0, Math.min(items.length, n));

    // items mid-drain that must live again → snap back to settled
    for (let d = drains.length - 1; d >= 0; d--) {
      if (drains[d].i < targetN) { restoreItem(drains[d].i); drains.splice(d, 1); }
    }
    for (const i of Array.from(drainedDone)) {
      if (i < targetN) { drainedDone.delete(i); restoreItem(i); }
    }
    for (const m of meshes) m.instanceMatrix.needsUpdate = true;

    if (targetN > spawnedN) {
      const delta = targetN - spawnedN;
      // big vessels pour longer (a bucket holds thousands of coins)
      const durCap = THREE.MathUtils.clamp(2.2 + (spec.liters || 2) * 0.55, 4.4, 9);
      const dur = THREE.MathUtils.clamp(0.4 + delta * 0.028, 0.7, durCap);
      spawnInterval = Math.max(0.0015, dur / delta);
      spawnAcc = spawnInterval; // first one drops immediately
    } else if (targetN < spawnedN) {
      const airSet = new Set(air.map(a => a.i));
      const inDrain = new Set(drains.map(d => d.i));
      // whole drain finishes in ~1.4s no matter how many items leave
      const step = Math.min(0.022, 1.4 / Math.max(1, spawnedN - targetN));
      let st = 0;
      for (let i = spawnedN - 1; i >= targetN; i--) {
        if (airSet.has(i) || inDrain.has(i) || drainedDone.has(i)) continue;
        drains.push({ i, t: -st });
        st += step;
      }
    }
  }

  const easeSm = (k) => k <= 0 ? 0 : k >= 1 ? 1 : k * k * (3 - 2 * k);
  const BOUNCE_DUR = 0.26;

  // ---------------- the fill seam: coins pour item counts, liquid pours a
  // level; everything above (tips, syncs, rollovers) speaks internal pct only

  function pourToLevel(pct) {
    pct = THREE.MathUtils.clamp(pct, 0, 100);
    liquidTarget = pct;
    const delta = Math.abs(pct - liquidPct);
    if (liquid && pct <= liquidPct) liquid.pour(false);
    if (delta < 0.01) { liquidPour = null; return; }
    const dur = REDUCED ? 0.3 : THREE.MathUtils.clamp(0.6 + delta * 0.03, 0.7, 3.0);
    liquidPour = { from: liquidPct, to: pct, t: 0, dur };
    if (pct > liquidPct) {
      if (liquid) liquidPour.t = -liquid.landsIn; // the level starts when the beer lands
      if (liquid) { liquid.setExcite(Math.min(1, 0.45 + delta / 60)); liquid.pour(true); }
      sound.pour(dur);
    }
  }

  function fillTo(pct) {
    levelPct = pct;
    if (spec.fillMode === 'liquid') pourToLevel(pct);
    else pourToCount(countFromPct(pct));
  }

  function fillInstant(pct) {
    if (spec.fillMode !== 'liquid') { setInstant(pct); return; }
    pct = THREE.MathUtils.clamp(pct || 0, 0, 100);
    levelPct = pct;
    liquidPour = null;
    liquidPct = pct;
    liquidTarget = pct;
    if (liquid) { liquid.setLevel(pct); liquid.pour(false); }
    // "already celebrated" only while a change is owed: a glass that merely
    // LOOKS full must still celebrate when the next tip fills it
    celebrated200 = pct >= 100 && pendingRollovers > 0;
    milestonesFired.clear();
    for (const m of MILESTONES) if (pct >= m) milestonesFired.add(m);
  }

  const displayPct = () =>
    spec.fillMode === 'liquid' ? liquidPct : pctFromCount(hudCount());

  // how much room a falling coin needs to the glass; a heap has none around it
  const coinReach = () => (spec.kind === 'heap' ? 0.115 : spec.coinR + 0.01);

  function tickMoney(dt) {
    let touched = false;

    // spawner
    if (spawnedN < targetN) {
      spawnAcc += dt;
      while (spawnAcc >= spawnInterval && spawnedN < targetN) {
        spawnAcc -= spawnInterval;
        spawnItem(spawnedN++);
      }
      updateCounts();
      touched = true;
    } else {
      spawnAcc = 0;
    }

    // airborne
    for (let a = air.length - 1; a >= 0; a--) {
      const f = air[a];
      const it = items[f.i];
      f.t += dt;
      touched = true;
      if (f.t < f.dur) {
        const k = f.t / f.dur;
        const y = Math.max(it.pos.y, f.from.y - 0.5 * CFG.gravity * f.t * f.t);
        const ke = easeSm(Math.min(1, k / 0.85));
        let x = f.from.x + (it.pos.x - f.from.x) * ke;
        let z = f.from.z + (it.pos.z - f.from.z) * ke;
        // funnel: never let a falling item poke through the neck/shoulder glass
        // (coins for the table fall OUTSIDE the glass — no funnel for them)
        if (!it.out) {
          const ext = it.kind === 'coin' ? coinReach() : 0.27;
          const rr = Math.hypot(x, z);
          const rMax = Math.max(0.02, spec.rIn(y) - 0.03 - ext);
          if (rr > rMax) { const c = rMax / rr; x *= c; z *= c; }
        }
        Q1.setFromAxisAngle(f.axis, f.w * f.t).premultiply(f.q0);
        Q1.slerp(it.quat, easeSm((k - 0.5) / 0.45));
        setTransform(it, x, y, z, Q1, it.s);
      } else {
        if (!f.sparked) { f.sparked = true; sparkleAt(it.pos); sound.clink(); }
        const bt = f.t - f.dur;
        if (bt < BOUNCE_DUR) {
          const y = it.pos.y + 0.04 * Math.exp(-bt * 10) * Math.abs(Math.sin(bt * 24));
          setTransform(it, it.pos.x, y, it.pos.z, it.quat, it.s);
        } else {
          restoreItem(f.i);
          air.splice(a, 1);
          if (f.i >= targetN) drains.push({ i: f.i, t: 0 }); // landed but no longer wanted
        }
      }
    }

    // draining (fly up + shrink)
    for (let d = drains.length - 1; d >= 0; d--) {
      const dr = drains[d];
      dr.t += dt;
      if (dr.t < 0) continue;
      touched = true;
      const it = items[dr.i];
      const k = Math.min(1, dr.t / 0.38);
      const y = it.pos.y + k * k * (spec.topY * 0.3 + 0.35);
      // same funnel on the way out (items shrink, so allowance shrinks too);
      // coins from the table rise outside the glass — no funnel
      let dx = it.pos.x, dz = it.pos.z;
      if (!it.out) {
        const ext = (it.kind === 'coin' ? coinReach() : 0.27) * (1 - k);
        const rr = Math.hypot(dx, dz);
        const rMax = Math.max(0.02, spec.rIn(Math.min(spec.topY - 0.05, y)) - 0.02 - ext);
        if (rr > rMax) { const c = rMax / rr; dx *= c; dz *= c; }
      }
      setTransform(it, dx, y, dz, it.quat, it.s * (1 - k));
      if (k >= 1) {
        drains.splice(d, 1);
        drainedDone.add(dr.i);
      }
    }
    // pop fully-drained items off the top so counts shrink contiguously
    let popped = false;
    while (spawnedN > 0 && drainedDone.has(spawnedN - 1)) {
      drainedDone.delete(spawnedN - 1);
      spawnedN--;
      popped = true;
    }
    if (popped) { updateCounts(); touched = true; }

    if (touched) {
      fillCore(spawnedN - air.length - drains.length);
      for (const m of meshes) m.instanceMatrix.needsUpdate = true;
    }
    return touched;
  }

  // ---------------------------------------------------------------- camera controls

  let theta = 0.0, phi = Math.PI / 2 - 11 * Math.PI / 180; // looks down 11°
  let zoomK = 1, autoRadius = 8.0; // base distance comes from resize() framing
  let lastInteract = -10, swayAmp = 1;
  const pointers = new Map();
  let pinchDist = 0;

  const el = renderer.domElement;
  el.addEventListener('pointerdown', (e) => {
    el.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pointers.size === 2) {
      const [p1, p2] = [...pointers.values()];
      pinchDist = Math.hypot(p1.x - p2.x, p1.y - p2.y);
    }
    sound.unlock(); // any gesture revives an autoplay-suspended AudioContext
  });
  el.addEventListener('pointermove', (e) => {
    const p = pointers.get(e.pointerId);
    if (!p) return;
    lastInteract = clockTime;
    if (pointers.size === 1) {
      theta -= (e.clientX - p.x) * 0.005;
      phi = THREE.MathUtils.clamp(phi - (e.clientY - p.y) * 0.004, 0.92, 1.47);
      limitOrbit();
    }
    p.x = e.clientX; p.y = e.clientY;
    if (pointers.size === 2) {
      const [p1, p2] = [...pointers.values()];
      const d = Math.hypot(p1.x - p2.x, p1.y - p2.y);
      if (pinchDist > 0) zoomK = THREE.MathUtils.clamp(zoomK * pinchDist / d, 0.5, 1.5);
      pinchDist = d;
    }
  });
  const endPointer = (e) => { pointers.delete(e.pointerId); pinchDist = 0; };
  el.addEventListener('pointerup', endPointer);
  el.addEventListener('pointercancel', endPointer);
  el.addEventListener('wheel', (e) => {
    e.preventDefault();
    lastInteract = clockTime;
    zoomK = THREE.MathUtils.clamp(zoomK * (1 + e.deltaY * 0.0012), 0.5, 1.5);
  }, { passive: false });

  // a set that is built like a theatre can only be seen from the front
  function limitOrbit() {
    theta = THREE.MathUtils.clamp(theta, -SCENE.orbit, SCENE.orbit);
    phi = Math.max(phi, 1.12);
  }

  function updateCamera(t) {
    const idle = (t - lastInteract) > 3 && pointers.size === 0;
    swayAmp += (((idle && !REDUCED) ? 1 : 0) - swayAmp) * 0.02;
    // A short move towards the vessel at the start. It has to stay small: further to the
    // side or further back the camera stands behind the walls of a room or the curtain of a stage.
    const ik = REDUCED ? 1 : easeSm(Math.min(1, t / 1.7));
    const th = theta - 0.2 * (1 - ik) + Math.sin(t * 0.3) * 0.055 * swayAmp;
    const ph = phi + Math.sin(t * 0.21) * 0.012 * swayAmp;
    const radius = autoRadius * zoomK * (1 + 0.08 * (1 - ik));
    camera.position.set(
      camTarget.x + radius * Math.sin(ph) * Math.sin(th),
      camTarget.y + radius * Math.cos(ph),
      camTarget.z + radius * Math.sin(ph) * Math.cos(th)
    );
    camera.lookAt(camTarget);
    if (sky) sky.position.copy(camera.position);
    // light rig tracks the camera: key ~30° to the right, rim from behind-left
    key.position.set(Math.sin(th + 0.55) * 4, 5.5, Math.cos(th + 0.55) * 4);
    rim.position.set(Math.sin(th + Math.PI - 0.5) * 4, 3.5, Math.cos(th + Math.PI - 0.5) * 4);
  }

  // ---------------------------------------------------------------- bloom + render

  // quality: 'low' disables bloom, draws fewer pixels and leaves the small details of
  // the scene out, anything else keeps all of it. The performer's
  // pick stands as-is — no fps monitor second-guesses it. (A transient dip
  // during a pour used to latch the whole stage into low quality.)
  function bloomFromQuality(q) {
    return q !== 'low';
  }
  let bloomOn = bloomFromQuality(quality);

  const bloomFx = createBloom(renderer);

  // Things that first show up during a change would stop the picture for a
  // moment while the graphics card takes them in. After every rebuild they are
  // drawn once, and the real frame is drawn over them before anybody sees it.
  let cold = true;
  function warmUp() {
    cold = false;
    const hidden = [next, glowMesh, stream, lidMesh, bagMesh, ...shades, core, core && core.userData.cap, ...(liquid ? liquid.late : [])].filter((o) => o && !o.visible);
    const none = [...stream.children, ...meshes, ...shelfParts.map((p) => p.mesh)].filter((m) => !m.count);
    for (const o of hidden) o.visible = true;
    for (const m of none) m.count = 1;
    renderFrame();
    for (const o of hidden) o.visible = false;
    for (const m of none) m.count = 0;
  }

  function renderFrame() {
    if (cold) warmUp();
    if (!bloomOn) {
      renderer.setRenderTarget(null);
      renderer.render(scene, camera);
      return;
    }
    bloomFx.render(scene, camera, SCENE.bloom);
  }

  // ---------------------------------------------------------------- resize + loop

  function resize() {
    const w = host.clientWidth, h = host.clientHeight;
    if (!w || !h) return;
    renderer.setSize(w, h);
    camera.aspect = w / h;
    camera.fov = w < h * 0.75 ? 42 : 36;
    camera.updateProjectionMatrix();
    const pScale = (h * renderer.getPixelRatio() * 0.5) / Math.tan((camera.fov * Math.PI) / 360);
    sparkMat.uniforms.uScale.value = pScale;
    starMat.uniforms.uScale.value = pScale;
    confMat.uniforms.uScale.value = pScale;
    if (liquid) for (const m of liquid.pointMaterials) m.uniforms.uScale.value = pScale;

    // frame the jar into the free band the host left us between its native
    // HUD (insets.top) and bottom chrome (insets.bottom)
    const topPad = insets.top + 6;
    const botPad = insets.bottom + 24;
    const bandFrac = Math.max(0.3, (h - topPad - botPad) / h);
    // the set scales with the vessel, so it always keeps the same picture
    const camSpan = 3.3 * spec.k, centerY = 1.155 * spec.k;
    const span = camSpan / bandFrac; // world units visible vertically
    autoRadius = span / (2 * Math.tan((camera.fov * Math.PI) / 360));
    const bandCenterFrac = (topPad + (h - topPad - botPad) / 2) / h;
    camTarget.y = centerY + (bandCenterFrac - 0.5) * span;
    // the vessel and the full ones at its sides must fit the free width, which
    // is what the QR panel leaves over
    const freeRatio = Math.max(0.2, (w - (insets.left || 0) - (insets.right || 0)) / h);
    const cls = shelfClass(freeRatio, shelfCls);
    if (cls !== shelfCls) {
      shelfCls = cls;
      // never touch a running change; it finishes on the old shelf
      if (change) shelfStale = true;
      else if (shelf) buildShelf();
    }
    const needHalf = shelf ? shelf.halfWidth + 0.06 * spec.k : spec.R * 2.1 + 0.4;
    const halfW = Math.tan((camera.fov * Math.PI) / 360) * freeRatio * autoRadius;
    if (halfW < needHalf) {
      // further away: keep the vessel's foot where it is, show more above it
      autoRadius *= needHalf / halfW;
      camTarget.y = centerY + (bandCenterFrac - 0.5) * span * (needHalf / halfW);
    }
    // On wide stages the host reserves a strip on the right for the QR rail
    // (insets.right). Frame the jar into the band to its LEFT with an off-axis
    // LENS shift — a projection nudge, NOT a camTarget move: camTarget stays on
    // the jar's axis so drag-to-rotate keeps spinning the jar in place instead
    // of swinging it around an off-jar pivot. projectionMatrix[8] is the
    // horizontal frustum asymmetry (0 = centred); a point at screen centre maps
    // to NDC.x = -[8], so [8] = 2·(0.5 − bandCenterFracX) lands the jar exactly
    // at the band centre. updateProjectionMatrix() above rebuilds the matrix
    // each resize, so this re-applies after it; no rail → 0 → dead centre.
    const rightPad = insets.right || 0, leftPad = insets.left || 0;
    const bandCenterFracX = (leftPad + (w - leftPad - rightPad) / 2) / w;
    camera.projectionMatrix.elements[8] = 2 * (0.5 - bandCenterFracX);
    frameScenery();
    bloomFx.resize();
  }
  addEventListener('resize', resize);

  // Tablets take the graphics away when memory runs short and give them back
  // empty. three.js uploads its own things again; pictures that were drawn
  // here once have to be drawn again.
  function redrawPictures() {
    applyEnvironment();
    shotStale = true;
    if (pileShot && pile.nIn && spec.kind !== 'heap') shootPile();
    cold = true;
  }
  renderer.domElement.addEventListener('webglcontextrestored', redrawPictures);

  let clockTime = 0, lastT = performance.now();
  let emaDt = 1 / 60;
  let twinkleAcc = 0, twinkleNext = 0.5;
  let celebrated200 = false;
  let celebrateUntil = -1; // host-commanded goal celebration: when its glow ends
  const MILESTONES = [25, 50, 75, 100, 125, 150, 175];
  const milestonesFired = new Set();
  const E1 = new THREE.Euler();

  function hudCount() {
    let started = 0;
    for (const d of drains) if (d.t >= 0) started++;
    return Math.max(0, spawnedN - air.length - started - drainedDone.size);
  }

  let drawn = false; // the first picture is there
  const loop = () => {
    const now = performance.now();
    const dt = Math.min(0.05, (now - lastT) / 1000);
    lastT = now;
    clockTime += dt;

    tickMoney(dt);
    updateChange(dt);
    if (calm()) showDue();
    updateSparks(dt);
    updateStars(dt);
    updateConfetti(dt);

    // liquid vessels: advance the pour, keep foam/bubbles alive
    if (liquid) {
      if (liquidPour) {
        liquidPour.t += dt;
        const k = Math.max(0, Math.min(1, liquidPour.t / liquidPour.dur));
        liquidPct = liquidPour.from + (liquidPour.to - liquidPour.from) * easeSm(k);
        liquid.setLevel(liquidPct);
        if (k >= 1) liquidPour = null;
        else if (liquidPour.dur - liquidPour.t < 0.15) liquid.pour(false);
      }
      liquid.update(dt, clockTime);
    }

    const hn = hudCount();
    const pctNow = displayPct();

    // near-full escalation: livelier glints over the last quarter
    const heat = Math.max(0, Math.min(1, (pctNow / pctScale() - 0.75) / 0.25));
    // the host's goal celebration: warm light behind the vessel, fading out
    if (!change) setGlow(0.8 * Math.min(1, (celebrateUntil - clockTime) / 2));

    twinkleAcc += dt;
    if (twinkleAcc > twinkleNext && !REDUCED) {
      twinkleAcc = 0;
      twinkleNext = (0.25 + rng() * 0.6) * (1 - 0.62 * heat);
      if (hn > 8) {
        // the money that landed last lies on top and is easiest to see
        const gi = rng() < 0.6 ? Math.floor(hn * (0.8 + rng() * 0.2)) : Math.floor(rng() * hn);
        // most twinkles are a proper 4-ray star flash, the rest stay tiny dust
        if (rng() < 0.6) starAt(items[gi].pos);
        else sparkleAt(items[gi].pos, 0.045 + rng() * 0.05);
      }
    }

    // gentle flutter on the bills poking out of the mouth
    if (!REDUCED) for (const pi of pile.poked) {
      if (pi >= spawnedN || drainedDone.has(pi)) continue;
      let busy = false;
      for (const a of air) if (a.i === pi) { busy = true; break; }
      if (!busy) for (const d of drains) if (d.i === pi) { busy = true; break; }
      if (busy) continue;
      const it = items[pi];
      Q1.setFromEuler(E1.set(Math.sin(clockTime * 1.1 + pi) * 0.05, 0, Math.sin(clockTime * 0.8 + pi * 2.1) * 0.06));
      Q1.multiply(it.quat);
      setTransform(it, it.pos.x, it.pos.y, it.pos.z, Q1, it.s);
      meshes[it.bucket].instanceMatrix.needsUpdate = true;
    }

    // milestone mini-bursts on the way up
    for (const m of MILESTONES) {
      if (m >= pctScale() || change) break;
      if (pctNow >= m && pctNow < pctScale() - 0.1 && !milestonesFired.has(m)) {
        milestonesFired.add(m);
        if (!REDUCED) spawnConfetti(45, 0.7);
        sound.blip();
        emit({ type: 'event', kind: 'milestone', jarPct: m / pctScale() });
      } else if (pctNow < m - 8) {
        milestonesFired.delete(m);
      }
    }

    // the vessel is full, the last coin has landed AND the host owes us a
    // rollover → the big moment, and the change of vessels begins at once.
    // Without a commanded rollover it simply stays full.
    const full = spec.fillMode === 'liquid'
      ? liquidPct >= 99.9 && !liquidPour
      : items.length > 0 && hn === items.length;
    if (!change && full && owed.length && !celebrated200) {
      celebrated200 = true;
      if (!REDUCED) spawnConfetti(CONF, Math.max(0.6, spec.k));
      sound.chime();
      emit({ type: 'event', kind: 'vesselFull', jarPct: 1 });
      beginChange();
    } else if (!change && pctNow < pctScale() * 0.95) {
      celebrated200 = false;
    }
    if (sceneryGroup && sceneryGroup.userData.tick && !REDUCED) sceneryGroup.userData.tick(clockTime);

    updateCamera(clockTime);
    renderFrame();
    if (!drawn) { drawn = true; ctx.drawn(); }

    // smoothed frame time, kept only for the perf() readout the host polls —
    // quality never auto-drops from it (the performer's pick stands).
    emaDt += (dt - emaDt) * 0.05;
  };

  // ------------------------------------------------------------ container / scene switch

  // fill the vessel instantly (restore / vessel switch) — no pour animation
  function setInstant(pct) {
    pct = THREE.MathUtils.clamp(pct || 0, 0, 200);
    levelPct = pct;
    // whatever was in the air is where it belongs
    air.length = 0; drains.length = 0; drainedDone.clear(); spawnAcc = 0;
    for (let i = 0; i < items.length; i++) restoreItem(i);
    targetN = countFromPct(pct);
    spawnedN = targetN;
    updateCounts();
    for (const m of meshes) m.instanceMatrix.needsUpdate = true;
    // "already celebrated" only while a change is owed (see fillInstant)
    celebrated200 = targetN === items.length && items.length > 0 && pendingRollovers > 0;
    milestonesFired.clear();
    for (const m of MILESTONES) if (pct >= m) milestonesFired.add(m);
  }

  // the level to carry over: what waits for the next vessel, else the last one asked for
  function currentPct() {
    return change || pendingRollovers > 0 ? Math.max(0, afterPct) : levelPct;
  }

  function setContainer(key, opts = {}) {
    const c = CONTAINERS.find(x => x.key === key);
    if (!c) return;
    const flushed = settle();
    const keepPct = opts.pct !== undefined ? opts.pct
      : flushed !== null ? flushed
      : currentPct();
    // internal pct is scale-relative (coin 0–200, liquid 0–100): carry the
    // fill across a vessel swap as a capacity fraction, not a raw pct
    const keepFrac = keepPct / pctScale();
    container = c;
    spec = containerSpec(c);
    air.length = 0;
    drains.length = 0;
    drainedDone.clear();
    spawnedN = 0; targetN = 0; spawnAcc = 0;
    liquidPour = null; // a jar would never finish what the beer began
    buildVessel();
    buildScenery();
    buildMoney();
    resize();       // decides wide or narrow
    buildShelf();   // photographs the new pile, so after the money
    resize();       // fits the new shelf into the width
    fillInstant(keepFrac * pctScale());
  }

  // swap the backdrop set: rebuild the scenery around the same vessel + pile,
  // re-bake reflections and retint beam/dust/pool/background
  function setScene(s) {
    const flushed = settle();
    const keepPct = flushed !== null ? flushed : currentPct();
    SCENE = s;
    air.length = 0;
    drains.length = 0;
    drainedDone.clear();
    spawnedN = 0; targetN = 0; spawnAcc = 0;
    buildVessel();  // per-scene glass reflectivity
    buildScenery();
    buildMoney();   // per-scene coin light and table
    applySceneAtmosphere();
    buildShelf();
    limitOrbit();
    resize();
    fillInstant(keepPct);
  }

  // What stands there stays until the file of the new one is here. A file that arrives
  // while a full vessel is changed waits, or it would cut the celebration off.
  const due = {};             // what → function that shows it
  const calm = () => !change && !pendingRollovers;
  function choose(what, from, key, show) {
    if (!from.knows(key)) return;
    delete due[what];
    let late = false;
    from.want(key, (thing) => { if (late && !calm()) due[what] = () => show(thing); else show(thing); },
      () => emit({ type: 'error', message: `${what} '${key}' could not be loaded, trying again`, fatal: false }));
    late = true;
  }
  function showDue() {
    for (const what of Object.keys(due)) {
      const show = due[what];
      delete due[what];
      show();
    }
  }
  const chooseScene = (key) => choose('scene', scenes, key, (s) => { if (s !== SCENE) setScene(s); });
  const chooseVessel = (key) => choose('vessel', vessels, key, () => { if (key !== container.key) setContainer(key); });

  // full copies that can really be seen, read back from what is drawn
  // What is really on the stage, read back from what gets drawn (for debug()).
  function drawnMoney() {
    let coins = 0, top = 0, table = 0, middle = 0, edge = 0;
    meshes.forEach((m, b) => {
      const a = m.instanceMatrix.array;
      for (let i = 0; i < m.count; i++) {
        if (Math.hypot(a[i * 16], a[i * 16 + 1], a[i * 16 + 2]) < 1e-3) continue;
        if (b === tableBucket) { table++; continue; }
        coins++;
        const y = a[i * 16 + 13], d = Math.hypot(a[i * 16 + 12], a[i * 16 + 14]) / spec.k;
        top = Math.max(top, y);
        if (d < 0.2) middle = Math.max(middle, y);
        if (d > 0.45) edge = Math.max(edge, y);
      }
    });
    if (core && core.visible) top = Math.max(top, core.userData.top.value);
    if (liquid) top = liquid.drawn.top;
    const part = (y) => Math.max(0, (y - spec.fillBottom) / (spec.fillTop - spec.fillBottom));
    return { coins, table, height: part(top), middle: part(middle), edge: part(edge), beer: liquid ? part(liquid.drawn.beer) : 0 };
  }
  // how far the worst coin reaches through the glass that is drawn, in parts of its radius
  function coinsOutside() {
    const ray = new THREE.Raycaster(), from = new THREE.Vector3(), dir = new THREE.Vector3();
    let worst = -9;
    live.updateMatrixWorld(true);
    meshes.forEach((m, b) => {
      if (b === tableBucket) return;
      for (let i = 0; i < m.count; i += 2) {
        const [x, y, z] = m.instanceMatrix.array.subarray(i * 16 + 12, i * 16 + 15), d = Math.hypot(x, z);
        if (d < spec.coinR) continue;
        ray.set(from.set(0, y, 0), dir.set(x / d, 0, z / d));
        const hit = ray.intersectObject(vesselMeshes[0])[0];
        if (hit) worst = Math.max(worst, (d + spec.coinR - hit.distance) / spec.coinR);
      }
    });
    return worst;
  }
  // The coins around a full vessel: place, radius, the size of the vessel's world, and the part
  // of each that has no table of this scene under it. A gap between two boards is a small part,
  // a coin past the edge a large one.
  function coinsAround() {
    const solid = [], ray = new THREE.Raycaster(), from = new THREE.Vector3(), down = new THREE.Vector3(0, -1, 0);
    scene.updateMatrixWorld(true);
    sceneryGroup.traverseVisible((m) => { if (m.isMesh && ![].concat(m.material)[0].transparent) solid.push(m); });
    return items.filter((it) => it.out).map(({ pos: { x, z } }) => {
      let off = 0;
      for (let i = 0; i < 40; i++) { // evenly over the coin
        const r = spec.coinR * Math.sqrt((i + 0.5) / 40), a = i * 2.39996;
        ray.set(from.set(x + Math.cos(a) * r, 0.1, z + Math.sin(a) * r), down);
        const hit = ray.intersectObjects(solid, false)[0];
        if (!hit || Math.abs(hit.point.y + 0.02) > 0.03) off++;
      }
      // how far its outer edge is from the middle of the picture, 1 is the edge of the picture
      const side = Math.abs(from.set(x + Math.sign(x) * spec.coinR, 0, z).project(camera).x);
      return { x, z, r: spec.coinR, k: spec.k, off: off / 40, side };
    });
  }
  // the outline of the glass in the picture: points [x, y, outwards x, outwards y] in pixels of the stage
  function glassOutline() {
    if (spec.kind === 'heap') return null;
    live.updateMatrixWorld(true);
    const geo = vesselMeshes[0].geometry, w = host.clientWidth, h = host.clientHeight, out = { left: [], right: [] };
    const at = (x, y) => { const v = new THREE.Vector3(x, y, 0).project(camera); return [(v.x * 0.5 + 0.5) * w, (0.5 - v.y * 0.5) * h]; };
    // the first column of a turned body is its profile, from the foot over the rim to the inside
    const p = geo.attributes.position, line = [];
    for (let i = 0; i < geo.parameters.points.length; i++) line.push([Math.hypot(p.getX(i), p.getZ(i)), p.getY(i)]);
    for (let i = 1; i < line.length && line[i - 1][1] < spec.topY * 0.985; i++) {
      const [x0, y0] = line[i - 1], [x1, y1] = line[i], l = Math.hypot(x1 - x0, y1 - y0) || 1, nx = (y1 - y0) / l, ny = (x0 - x1) / l;
      if (nx < 0.5) continue; // the underside
      for (let k = 0, n = Math.max(1, Math.round((l / spec.topY) * 20)); k < n; k++) {
        const f = (k + 0.5) / n, x = x0 + (x1 - x0) * f, y = y0 + (y1 - y0) * f;
        if (y < spec.topY * 0.05) continue;
        // the wire of a clip-top jar hangs beside its neck
        if (spec.clip && y > spec.topY * 0.7) continue;
        out.left.push([...at(-x, y), -nx, -ny]);
        out.right.push([...at(x, y), nx, -ny]);
      }
    }
    if (spec.handle) {
      const r = spec.topY * 0.3, cx = spec.R - r * Math.cos(1.4) - 0.02;
      out.handle = [-1.1, -0.8, -0.4, 0, 0.4, 0.8, 1.1].map((a) => [...at(cx + Math.cos(a) * (r + 0.042), spec.topY * 0.5 + Math.sin(a) * (r + 0.042)), Math.cos(a), -Math.sin(a)]);
      out.right = out.right.filter((q) => out.handle.every((c) => Math.abs(c[1] - q[1]) > 14));
    }
    return out;
  }
  // the lowest point of a stiff rim and the open bag under it, while a heap vessel pours
  function pouring() {
    if (!(spec.rim || spec.chute) || !bagMesh || !bagMesh.visible) return null;
    live.updateMatrixWorld(true);
    const p = new THREE.Vector3(), low = { x: 0, y: 99, z: 0 }, height = spec.rim ? spec.rim[1] : spec.topY;
    const edge = spec.outline || Array.from({ length: 63 }, (_, i) => [Math.cos(i / 10) * spec.rim[0], Math.sin(i / 10) * spec.rim[0]]);
    for (const [x, z] of edge) {
      p.set(x, height, z).applyMatrix4(live.matrixWorld);
      if (p.y < low.y) Object.assign(low, { x: p.x, y: p.y, z: p.z });
    }
    // behind the wall: in the round ones everything under the opening, in the open case what lies under its floor
    const deep = spec.outline ? spec.heap.floor : height * 0.97;
    bagMesh.geometry.computeBoundingBox();
    const b = bagMesh.position, box = bagMesh.geometry.boundingBox;
    const coins = [];
    for (const m of stream.visible ? stream.children : []) {
      for (let i = 0; i < m.count; i++) {
        const [x, y, z] = m.instanceMatrix.array.slice(i * 16 + 12, i * 16 + 15);
        if (y > -9) coins.push({ x, y, z, buried: live.worldToLocal(new THREE.Vector3(x, y, z)).y < deep });
      }
    }
    return { coins, low, bag: { x: b.x, z: b.z, top: b.y + box.max.y * bagMesh.scale.y, r: 0.45 * bagMesh.scale.x }, kinds: stream.children.filter((m) => stream.visible && m.count).length };
  }
  // the least room between a pouring vessel and the bags, seen from above, as long as it is not higher than they are
  function clearance() {
    if (!bagMesh) return 9;
    live.updateMatrixWorld(true);
    const wall = spec.outline || Array.from({ length: 24 }, (_, i) => [Math.cos(i / 24 * 6.283) * spec.footR, Math.sin(i / 24 * 6.283) * spec.footR]);
    const pts = wall.flatMap(([x, z]) => [0.02, spec.topY * 0.5, spec.topY].map((y) => new THREE.Vector3(x, y, z).applyMatrix4(live.matrixWorld)));
    bagMesh.geometry.computeBoundingBox();
    const top = bagMesh.geometry.boundingBox.max.y, bags = copiesDrawn().map((c) => ({ ...c, r: c.r * 0.92, top: 0.6 * spec.k }));
    if (bagMesh.visible) bags.push({ x: bagMesh.position.x, z: bagMesh.position.z, r: 0.45 * bagMesh.scale.x, top: top * bagMesh.scale.y });
    let least = 9;
    for (const b of bags) for (const p of pts) if (p.y < b.top) least = Math.min(least, Math.hypot(p.x - b.x, p.z - b.z) - b.r);
    return least;
  }
  // mean colour of the picture of the full pile, 0..255
  function pilePicture() {
    if (!pileShot) return null;
    const px = new Uint8Array(256 * 256 * 4), sum = [0, 0, 0];
    renderer.readRenderTargetPixels(pileShot, 0, 0, 256, 256, px);
    for (let i = 0; i < px.length; i += 4) for (let c = 0; c < 3; c++) sum[c] += px[i + c];
    return sum.map((v) => +(v / 65536).toFixed(1));
  }
  function spareScales() {
    const a = shelfParts.length ? shelfParts[0].mesh.instanceMatrix.array : [];
    return [0, 1].map((n) => Math.hypot(a[(shelf.capacity + n) * 16] || 0, a[(shelf.capacity + n) * 16 + 2] || 0)).map((v) => (v > 1e-3 ? v : 0));
  }
  function copiesDrawn() {
    const p = shelfParts[shelfParts.length - 1], out = [];
    for (let i = 0; p && i < p.mesh.count; i++) {
      const a = p.mesh.instanceMatrix.array.subarray(i * 16, i * 16 + 16);
      if (a[13] > -10) out.push({ x: a[12] / spec.k, z: a[14] / spec.k, r: shelf.r / shelf.scale * Math.hypot(a[0], a[1], a[2]) / spec.k });
    }
    return out;
  }
  function shownCopies() {
    const p = shelfParts[shelfParts.length - 1];
    if (!p) return standing();
    let n = 0;
    for (let i = 0; i < p.mesh.count; i++) if (p.mesh.instanceMatrix.array[i * 16 + 13] > -10) n++;
    return n;
  }

  // ---------------------------------------------------------------- controller

  let paused = false;

  function applyTip(m) {
    // the moment the artist must not miss: ta-da (if enabled) + a small
    // in-scene confetti pop, a bigger one when the tip is ≥10% of the vessel
    sound.tada();
    if (!REDUCED) spawnConfetti((+m.deltaPct || 0) >= 0.1 ? 70 : 30, 0.7);
    const after = toInternalPct(m.jarPctAfter);
    const rolls = Math.max(0, Math.floor(m.rollovers || 0));
    if (rolls > 0) {
      pendingRollovers += rolls;
      afterPct = after;
      // each tip that fills a vessel gets its own moment; from the third in a
      // row on they join the last one, so the show never falls behind
      if (owed.length >= 2) {
        owed[owed.length - 1] += rolls;
        emit({ type: 'event', kind: 'vesselFull', jarPct: 1 });
      } else owed.push(rolls);
      if (!change) fillTo(pctScale()); // drive to the brim; the loop takes it from there
    } else if (pendingRollovers > 0 || change) {
      afterPct = after; // tip landed during a change — the newest level wins
    } else {
      fillTo(after);
    }
  }

  function syncState(state, instant) {
    pendingRollovers = 0;
    owed.length = 0;
    afterPct = -1;
    leaving = [];
    endChange();
    bankedJars = Math.max(0, Math.floor(state.bankedJars || 0));
    refreshShelf();
    const pct = toInternalPct(state.jarPct);
    if (instant) fillInstant(pct);
    else fillTo(pct);
  }

  function setConfig(cfg) {
    if (cfg.insets) { insets = { top: 0, bottom: 0, ...cfg.insets }; resize(); }
    if (cfg.theme !== undefined) {
      const t = THEMES.find(x => x.key === cfg.theme);
      if (t) setTheme(t);
    }
    if (cfg.sound !== undefined) sound.setCoins(!!cfg.sound);
    if (cfg.tipSound !== undefined) sound.setFanfare(!!cfg.tipSound);
    if (cfg.quality !== undefined) {
      cold = true; // the two tiers use different shaders
      quality = cfg.quality;
      bloomOn = bloomFromQuality(quality);
      simplify();
      if (renderer.getPixelRatio() !== sharpness()) { renderer.setPixelRatio(sharpness()); resize(); }
    }
    if (cfg.notes !== undefined && !!cfg.notes !== billsOn) {
      billsOn = !!cfg.notes;
      setContainer(container.key); // rebuild the pile with/without bills
    }
    if (cfg.money !== undefined || cfg.currency !== undefined) {
      if (cfg.money !== undefined) moneyWish = cfg.money;
      if (cfg.currency !== undefined) currency = cfg.currency;
      const look = moneyLook(moneyWish, currency);
      if (look !== money.look) {
        const old = money;
        money = createMoney(look, CFG);
        applyMoney();
        setContainer(container.key);
        old.dispose();
      }
    }
    if (cfg.drink !== undefined) {
      const dk = drinkByKey(cfg.drink).key;
      if (dk !== drinkKey) {
        drinkKey = dk;
        // only liquid vessels wear the drink; jars remember it silently
        if (spec.fillMode === 'liquid') {
          const waiting = settle();
          buildVessel();
          buildShelf();
          if (waiting !== null) fillInstant(waiting);
          else if (liquidPour && liquidPour.to > liquidPour.from) { // the tap stays open
            liquid.pour(true, liquidPour.t >= 0);
            liquid.setExcite(0.6);
          }
          resize(); // the fresh bubble material joins the uScale list
        }
      }
    }
    if (cfg.vessel !== undefined) chooseVessel(cfg.vessel);
    if (cfg.scene !== undefined) chooseScene(cfg.scene);
  }

  function setPaused(v) {
    v = !!v;
    if (v === paused) return;
    paused = v;
    if (paused) {
      renderer.setAnimationLoop(null);
    } else {
      lastT = performance.now();
      renderer.setAnimationLoop(loop);
    }
  }

  // The night's goal is the HOST's moment — with capacity-based fill the
  // renderer can't see it, so the celebration arrives as a command: full
  // confetti, chime, and a glow behind the vessel that fades over ~2 s.
  function celebrate() {
    if (!REDUCED) spawnConfetti(CONF);
    sound.chime();
    celebrateUntil = clockTime + 2;
  }

  // ---------------------------------------------------------------- boot

  const restorePct = toInternalPct(ctx.state && ctx.state.jarPct);
  setContainer(container.key, { pct: restorePct });
  renderer.setAnimationLoop(loop);
  // Announce from boot, not from the render loop: an embedded WebView can
  // sit paused/invisible at init and the first frame may be far away — the
  // host only needs the handshake to complete. `drawn` follows with the first frame.
  ctx.ready();
  // A file did not arrive in time: the built-in scene or the stand-in shows, and the
  // chosen one follows.
  chooseVessel(config.vessel);
  chooseScene(config.scene);

  return {
    applyTip,
    syncState,
    setConfig,
    setPaused,
    celebrate,
    jarPct: () => THREE.MathUtils.clamp(currentPct() / pctScale(), 0, 1),
    perf: () => ({
      fps: paused ? 0 : Math.round(1 / emaDt),
      quality: bloomOn ? 'high' : 'low',
    }),
    // read-only, for contract.html and the dev page
    debug: () => ({
      banked: bankedJars, pending: pendingRollovers, changing: !!change,
      level: displayPct() / pctScale(), asked: currentPct() / pctScale(),
      shelf: {
        cls: shelf.cls, capacity: shelf.capacity, shown: shownCopies(), stale: shelfStale, spare: spareScales(),
      },
      changeTime: change ? change.t : 0,
      // where the current vessel and the one that comes in stand, in sizes of the vessel's world
      places: [live, next].map((g) => g.visible && { x: g.position.x / spec.k, y: g.position.y / spec.k }), distance: autoRadius,
      // contact shadows on a bar: how dark the one in the middle is, and the two that travel
      shades: { spot: shades.length ? sceneryGroup.userData.shade.material.opacity : 1, glasses: shades.map((m) => m.visible && { x: m.position.x - sceneryGroup.userData.shade.position.x * m.scale.x, a: m.material.opacity }) },
      // the full copies that are drawn: place and radius, in sizes of the vessel's world
      copies: copiesDrawn(), radius: spec.R / spec.k,
      jet: liquid && liquid.jetEnd !== null ? (liquid.jetEnd - spec.fillBottom) / (spec.fillTop - spec.fillBottom) : null,
      get drawn() { return drawnMoney(); },
      get picture() { return pilePicture(); },
      get outside() { return coinsOutside(); },
      get around() { return coinsAround(); },
      get pour() { return pouring(); },
      get clear() { return clearance(); },
      // the chest: how far its lid is shut, 0..1, and how high its heap still is
      lid: hinge ? hinge.shut : 0, heap: meshes.length ? meshes[0].scale.y : 1,
      due: Object.keys(due),  // arrived during a change, shown after it
      get inAir() { return air.filter((f) => !items[f.i].out).map(({ i }) => { const it = items[i], a = meshes[it.bucket].instanceMatrix.array, n = it.slot * 16; return { i, x: a[n + 12], y: a[n + 13], z: a[n + 14] }; }); },
      get table() { return { r: spec.coinR, foot: spec.kind === 'heap' ? spec.footR : spec.R, rim: spec.topY, outline: spec.outline || Array.from({ length: 24 }, (_, i) => [Math.cos(i * Math.PI / 12) * spec.R, Math.sin(i * Math.PI / 12) * spec.R]), coins: items.filter((it) => it.out).map((it) => [it.pos.x, it.pos.z]) }; },
      get framed() { return framed(); },
      get edge() { return glassOutline(); },
      get hidden() { return hidden(); },
      atRest: !change && !leaving.length && spawnedN === targetN && !air.length && !drains.length && !liquidPour,
      // anything a change may leave behind
      stray: [
        live.position.lengthSq() > 1e-9 && 'vessel moved', live.scale.x !== 1 && 'vessel scaled', !live.visible && 'vessel hidden',
        Math.abs(live.rotation.x) + Math.abs(live.rotation.y) + Math.abs(live.rotation.z) > 1e-6 && 'vessel tilted',
        next.visible && 'twin', hinge && hinge.shut && 'lid not open', meshes.some((m) => m.scale.y !== 1) && 'heap pressed', lidMesh && lidMesh.visible && 'lid', bagMesh && bagMesh.visible && 'bag',
        stream.visible && 'falling coins', liquid && liquid.pouring && 'falling beer', glowMesh.visible && 'glow',
        shades.some((m) => m.visible) && 'travelling shadow', shades.length && sceneryGroup.userData.shade.material.opacity !== 1 && 'no shadow',
      ].filter(Boolean),
      scene: SCENE.key, sceneSize: sceneSize(), sharpness: renderer.getPixelRatio(), vessel: spec.key, money: money.look, pieces: items.length, notes: items.filter((it) => KINDS[it.bucket].kind === 'bill').length, inside: pile.nIn,
      gpu: { textures: renderer.info.memory.textures, geometries: renderer.info.memory.geometries, programs: renderer.info.programs.length },
    }),
  };
}
