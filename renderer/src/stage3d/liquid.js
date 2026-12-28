/**
 * Liquid fill for drink vessels — the beer inside the glass.
 *
 * What the audience reads as "how full" is the top of the foam where it meets
 * the glass. So that line IS the level: spec.levelFromPct(), the same height
 * for every drink. The head hangs below it and the beer below the head; a thick
 * stout head takes its room from the beer and never moves the level.
 *
 * Three shapes, all from the inner wall of the glass (spec.rIn):
 *  - the beer, a lathe that the shader cuts at the lower side of the foam
 *  - the foam, rings that follow the wall and close in a rounded top; the shader
 *    puts them in place from a few numbers, so a pour uploads no geometry
 *  - the drops on the cold outside, as high as the beer stands
 * They are shaded here and not by the lamps of the scene: beer has to read the
 * same in every set.
 *
 * Render order inside the glass: glass back (1) → beer (2) → foam (3) →
 * bubbles (4) → glass front (5) → outline (6) → drops (7).
 */
import * as THREE from '../vendor/three.module.min.js';
import { mulberry32 } from '../shared/ui.js';
import { canvasTexture } from './tex.js';

const WALL = 6, TOP = 9;          // rings of foam along the glass, over the top
const RINGS = WALL + TOP;
const DOME = 0.17;                // how high the top is rounded, part of its radius
const GAP = 0.004;                // between the drink and the glass
/** Seconds the poured beer takes from the tap to the glass. */
export const FALL = 0.16;

/** The foam at a level: { beerY, top, rings: [[r, y, normal r, normal y]] }. */
export function foamShape(spec, drink, pct) {
  const top = spec.levelFromPct(pct);
  const R = Math.max(0.01, spec.rIn(top) - GAP);
  const h = Math.min(spec.topY * drink.foam.h, (top - spec.fillBottom) * 0.55);
  const beerY = top - h;
  const d = R * DOME * Math.min(1, h / (spec.topY * 0.06));
  const rings = [];
  for (let i = 0; i < WALL; i++) {
    const y = beerY + h * (i / (WALL - 1)) * 0.97;
    rings.push([Math.max(0.01, spec.rIn(y) - GAP) + 0.0015, y, 1, 0]);
  }
  for (let i = 0; i < TOP; i++) {   // a flat ellipse, steep where it leaves the glass
    const a = (i / (TOP - 1)) * Math.PI / 2;
    const c = Math.cos(a) ** 0.8, s = Math.sin(a) ** 0.8;
    const nl = Math.hypot(c * d, s * R) || 1;
    rings.push([Math.max(0.0005, R * c), top + d * s, (c * d) / nl, (s * R) / nl]);
  }
  return { beerY, top, rings };
}

const NOISE = `
  float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
  }`;
const PLACE = `
  mat4 mv = modelViewMatrix;
  #ifdef USE_INSTANCING
  mv = mv * instanceMatrix;
  #endif`;

function beerUniforms(spec, drink) {
  const b = drink.body, s = drink.settle, C = (h) => ({ value: new THREE.Color(h) });
  return {
    uCut: { value: 99 }, uFoot: { value: spec.fillBottom }, uH: { value: spec.topY },
    uThin: C(b.thin), uThick: C(b.thick), uEdge: C(b.edge), uEdgeK: { value: b.edgeK }, uLow: { value: b.low },
    uCloud: { value: 0 }, uCloudCol: C(s.col), uCloudK: { value: s.amount }, uFall: { value: s.fall }, uTime: { value: 0 },
  };
}
function beerMaterial(uniforms) {
  return new THREE.ShaderMaterial({
    uniforms,
    vertexShader: `varying vec3 vP; varying vec3 vN; varying vec3 vE;
      void main() { ${PLACE}
        vP = position; vN = normalize(mat3(mv) * normal);
        vec4 e = mv * vec4(position, 1.0); vE = -e.xyz; gl_Position = projectionMatrix * e; }`,
    fragmentShader: `varying vec3 vP; varying vec3 vN; varying vec3 vE;
      uniform float uCut, uFoot, uH, uEdgeK, uLow, uCloud, uCloudK, uFall, uTime;
      uniform vec3 uThin, uThick, uEdge, uCloudCol;
      ${NOISE}
      void main() {
        if (vP.y > uCut) discard;
        vec3 n = normalize(vN);
        float face = abs(dot(n, normalize(vE)));                 // 1 in the middle, 0 at the sides
        float up = clamp((vP.y - uFoot) / uH, 0.0, 1.0);
        vec3 c = mix(uThin, uThick, smoothstep(0.15, 1.0, face));
        c *= 1.0 + 0.30 * n.x;                                   // the lamp stands on the right
        c *= 1.0 + uLow * pow(1.0 - smoothstep(0.0, 0.42, up), 1.6);     // light gathers in the thick foot
        float rim = pow(1.0 - face, 3.2) * smoothstep(0.0, 0.10, up);
        c += uEdge * uEdgeK * rim * (0.7 + 0.5 * smoothstep(-0.2, 0.9, n.x));
        c *= 1.0 - 0.45 * smoothstep(0.90, 1.0, 1.0 - face);     // a dark hem closes the shape
        // fine bubbles after a pour: they clear from the bottom up
        float height = clamp((vP.y - uFoot) / max(0.02, uCut - uFoot), 0.0, 1.0);
        float a = atan(vP.x, vP.z);
        float flow = uTime * 0.55 * uFall;
        float veil = noise(vec2(a * 5.0, vP.y * 10.0 + flow * 4.0)) * 0.55 + noise(vec2(a * 12.0 + 3.0, vP.y * 19.0 + flow * 8.5)) * 0.45;
        float mask = smoothstep(1.0 - uCloud * 1.25, 1.25 - uCloud * 1.25 + 0.05, height + (veil - 0.5) * 0.30);
        mask *= smoothstep(0.0, 0.12, uCloud);
        c = mix(c, uCloudCol * (0.35 + 0.95 * veil) * (0.55 + 0.45 * face), mask * uCloudK);
        gl_FragColor = vec4(c, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  });
}

function foamMaterial(uniforms, ringed) {
  return new THREE.ShaderMaterial({
    uniforms,
    vertexShader: `varying vec3 vP; varying vec3 vN;
      ${ringed ? `uniform vec4 uRing[${RINGS}];` : ''}
      void main() { ${PLACE}
        ${ringed ? `vec4 g = uRing[int(position.y + 0.5)];
        vec3 p = vec3(position.x * g.x, g.y, position.z * g.x), nn = vec3(position.x * g.z, g.w, position.z * g.z);`
    : 'vec3 p = position, nn = normal;'}
        vP = p; vN = normalize(mat3(mv) * nn);
        gl_Position = projectionMatrix * mv * vec4(p, 1.0); }`,
    fragmentShader: `varying vec3 vP; varying vec3 vN;
      uniform vec3 uCol, uShade; uniform float uPore, uLow, uTop;
      ${NOISE}
      void main() {
        vec3 n = normalize(vN);
        float light = dot(n, normalize(vec3(0.45, 0.75, 0.55))) * 0.5 + 0.5;
        // cream lies in the light on top and gathers colour towards the beer
        float deep = clamp((uTop - vP.y) / max(0.01, uTop - uLow), 0.0, 1.0);
        float a = atan(vP.x, vP.z);
        vec2 q = n.y > 0.75 ? vP.xz * 60.0 : vec2(a * 22.0, vP.y * 60.0);
        float grain = noise(q) * 0.6 + noise(q * 2.3) * 0.4 - 0.5;
        float k = smoothstep(0.10, 0.98, light) - 0.26 * deep - 0.42 * smoothstep(0.72, 1.0, deep + grain * 0.10);
        vec3 c = mix(uShade, uCol, clamp(k + grain * 0.34 * uPore, 0.0, 1.0));
        gl_FragColor = vec4(c, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  });
}
const foamUniforms = (drink) => ({
  uCol: { value: new THREE.Color(drink.foam.color) }, uShade: { value: new THREE.Color(drink.foam.shade) },
  uPore: { value: drink.foam.pore }, uLow: { value: 0 }, uTop: { value: 1 },
});

function beerLathe(spec, top, around, rows) {
  const y0 = spec.fillBottom, pts = [new THREE.Vector2(0.001, y0)];
  for (let i = 0; i <= rows; i++) {
    const y = y0 + (top - y0) * (i / rows);
    pts.push(new THREE.Vector2(Math.max(0.005, spec.rIn(y) - GAP), y));
  }
  return new THREE.LatheGeometry(pts, around);
}

/** The parts of a full glass that stands at the side: [{ geo, mat }], and its height. */
export function fullGlass(spec, drink) {
  const { beerY, top, rings } = foamShape(spec, drink, 100);
  const fu = foamUniforms(drink);
  fu.uLow.value = beerY; fu.uTop.value = top;
  const geo = new THREE.LatheGeometry(rings.filter((_, i) => i % 3 === 0 || i === RINGS - 1).map(([r, y]) => new THREE.Vector2(r, y)), 20);
  return {
    H: rings[RINGS - 1][1],
    parts: [
      { geo: beerLathe(spec, beerY + 0.01, 20, 5), mat: beerMaterial(beerUniforms(spec, drink)) },
      { geo, mat: foamMaterial(fu, false) },
    ],
  };
}

// Drops on the cold glass. One picture, laid around it three times.
function paintDrops(g, w, h) {
  const r = mulberry32(77);
  g.clearRect(0, 0, w, h);
  for (let i = 0; i < 210; i++) {
    const big = r() < 0.16, s = big ? 5 + r() * 5 : 1.4 + r() * 2.8, x = r() * w, y = r() * h;
    for (const ox of [-w, 0, w]) {
      for (const oy of [-h, 0, h]) {
        const X = x + ox, Y = y + oy;
        if (X < -20 || X > w + 20 || Y < -30 || Y > h + 30) continue;
        const grad = g.createRadialGradient(X, Y - s * 0.4, s * 0.1, X, Y, s);
        grad.addColorStop(0, 'rgba(40,24,10,0.20)');
        grad.addColorStop(0.6, 'rgba(190,170,140,0.14)');
        grad.addColorStop(0.92, 'rgba(255,246,230,0.55)');
        grad.addColorStop(1, 'rgba(255,246,230,0)');
        g.fillStyle = grad;
        g.beginPath(); g.ellipse(X, Y, s * 0.86, s * (big ? 1.25 : 1.05), 0, 0, 7); g.fill();
        g.fillStyle = 'rgba(255,255,255,0.95)';
        g.beginPath(); g.arc(X + s * 0.28, Y - s * 0.42, Math.max(0.6, s * 0.2), 0, 7); g.fill();
      }
    }
  }
}

export function createLiquid(spec, drink, { reduced = false, glassGeo = null } = {}) {
  const group = new THREE.Group();
  const add = (mesh, order) => { mesh.renderOrder = order; mesh.frustumCulled = false; group.add(mesh); return mesh; };

  const bu = beerUniforms(spec, drink);
  const body = add(new THREE.Mesh(beerLathe(spec, spec.fillTop, 48, 18), beerMaterial(bu)), 2);

  // foam: a unit grid, x and z = direction, y = number of the ring
  const fu = foamUniforms(drink);
  fu.uRing = { value: Array.from({ length: RINGS }, () => new THREE.Vector4()) };
  const AROUND = 56, verts = [], idx = [];
  for (let j = 0; j < RINGS; j++) {
    for (let i = 0; i <= AROUND; i++) { const a = (i / AROUND) * Math.PI * 2; verts.push(Math.sin(a), j, Math.cos(a)); }
  }
  for (let j = 0; j + 1 < RINGS; j++) {
    for (let i = 0; i < AROUND; i++) { const a = j * (AROUND + 1) + i, b = a + AROUND + 1; idx.push(a, a + 1, b, a + 1, b + 1, b); }
  }
  const foamGeo = new THREE.BufferGeometry();
  foamGeo.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
  foamGeo.setIndex(idx);
  const foam = add(new THREE.Mesh(foamGeo, foamMaterial(fu, true)), 3);

  // ---- drops on the outside, only where the glass is cold
  if (glassGeo) {
    const map = canvasTexture(512, 512, paintDrops);
    map.wrapS = map.wrapT = THREE.RepeatWrapping;
    add(new THREE.Mesh(glassGeo, new THREE.ShaderMaterial({
      transparent: true, depthWrite: false,
      uniforms: { map: { value: map }, uCut: bu.uCut, uFoot: bu.uFoot, uSpan: { value: spec.topY } },
      vertexShader: `varying vec3 vP; varying float vOut; varying float vFace;
        void main() {
          vP = position; vOut = dot(normal.xz, position.xz);
          vec4 e = modelViewMatrix * vec4(position, 1.0);
          vFace = dot(normalize(normalMatrix * normal), normalize(-e.xyz));
          gl_Position = projectionMatrix * e; }`,
      fragmentShader: `varying vec3 vP; varying float vOut; varying float vFace; uniform sampler2D map; uniform float uCut, uFoot, uSpan;
        void main() {
          if (vOut <= 0.0 || vP.y > uCut) discard;
          vec4 t = texture2D(map, vec2(atan(vP.x, vP.z) * 0.4775, vP.y / uSpan * 1.45));
          float a = t.a * smoothstep(0.02, 0.30, vFace) * smoothstep(uCut, uCut - 0.06, vP.y) * smoothstep(uFoot, uFoot + 0.05, vP.y);
          gl_FragColor = vec4(t.rgb, a * 0.62);
        }`,
    })), 7).material.map = map; // so that it is thrown away with the glass
  }

  // ---- the falling beer while it is poured
  const ju = { uA: { value: 0 }, uB: { value: 0 }, uFade: { value: spec.topY + 1.0 * spec.k }, uCol: { value: new THREE.Color(drink.jet) }, uTime: bu.uTime };
  const jet = add(new THREE.Mesh(new THREE.CylinderGeometry(1, 1, 1, 12, 14, true), new THREE.ShaderMaterial({
    uniforms: ju, transparent: true, depthWrite: false,
    vertexShader: `uniform float uA, uB, uTime; varying float vY; varying vec3 vN;
      void main() {
        float v = position.y + 0.5; vY = mix(uA, uB, v);
        float r = ${(0.045 * spec.k).toFixed(4)} * (0.72 + 0.45 * v) * (1.0 + 0.10 * sin(vY * 24.0 / ${spec.k.toFixed(3)} + uTime * 30.0));
        vN = normalize(normalMatrix * vec3(position.x, 0.0, position.z));
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position.x * r, vY, position.z * r, 1.0); }`,
    fragmentShader: `uniform vec3 uCol; uniform float uFade; varying float vY; varying vec3 vN;
      void main() {
        vec3 c = uCol * (0.55 + 0.6 * vN.z) + vec3(0.8) * pow(max(0.0, dot(normalize(vN), normalize(vec3(0.5, 0.0, 0.86)))), 24.0);
        gl_FragColor = vec4(c, 0.92 * (1.0 - smoothstep(uFade - ${(0.75 * spec.k).toFixed(3)}, uFade, vY)));
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  })), 3);
  jet.visible = false;

  // ---- bubbles: shader-looped risers bounded by the analytic liquid cone.
  // Half of them rise in chains from fixed points, as they do in a real glass.
  let bubbleMat = null;
  if (!reduced && drink.bubbles.n > 0) {
    const N = drink.bubbles.n;
    const rng = mulberry32(700 + N);
    const at = { aSeed: [], aRad: [], aTheta: [], aSize: [] };
    const [s0, s1] = drink.bubbles.size;
    const CHAINS = 9, links = Math.floor(N / 2 / CHAINS);
    for (let i = 0; i < N; i++) {
      const c = i < CHAINS * links ? i % CHAINS : -1;
      at.aSeed.push(c < 0 ? rng() : (c * 0.37) % 1);
      at.aRad.push(c < 0 ? Math.sqrt(rng()) : 0.55 + 0.42 * ((c * 0.618) % 1));
      at.aTheta.push(c < 0 ? rng() * Math.PI * 2 : (c / CHAINS) * Math.PI * 2 + 0.4);
      at.aSize.push(c < 0 ? s0 + rng() * (s1 - s0) : s0 * 1.15);
    }
    const phase = Array.from({ length: N }, (_, i) => (i < CHAINS * links ? Math.floor(i / CHAINS) / links : rng()));
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(N * 3), 3)); // unused by the shader, three needs it
    for (const k of Object.keys(at)) geo.setAttribute(k, new THREE.Float32BufferAttribute(at[k], 1));
    geo.setAttribute('aPhase', new THREE.Float32BufferAttribute(phase, 1));
    bubbleMat = new THREE.ShaderMaterial({
      transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      uniforms: {
        uTime: bu.uTime, uCut: bu.uCut, uExcite: bu.uCloud, uScale: { value: 600 },
        uCone: { value: new THREE.Vector4(spec.liquidCone.y0, spec.liquidCone.y1, spec.liquidCone.r0, spec.liquidCone.r1) },
        uSpeed: { value: new THREE.Vector2(...drink.bubbles.speed) },
        uAlpha: { value: drink.bubbles.alpha },
      },
      vertexShader: `
        attribute float aSeed, aRad, aTheta, aSize, aPhase;
        uniform float uTime, uScale, uCut, uExcite, uAlpha; uniform vec4 uCone; uniform vec2 uSpeed;
        varying float vA;
        void main() {
          float full = uCone.y - uCone.x;
          float y = uCone.x + mod(aPhase * full + uTime * mix(uSpeed.x, uSpeed.y, aSeed), full);
          float k = clamp((y - uCone.x) / full, 0.0, 1.0);
          float r = aRad * max(0.0, mix(uCone.z, uCone.w, k) - 0.025);
          float th = aTheta + sin(uTime * (0.5 + aSeed * 0.7) + aSeed * 40.0 + y * 6.0) * 0.05;
          vec3 p = vec3(sin(th) * r, y, cos(th) * r);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          // beer is solid here, so a bubble shows where the look at it enters the beer: that point
          // decides if foam covers it, and lies in depth among everything else on the table
          vec3 eye = (inverse(modelViewMatrix) * vec4(0.0, 0.0, 0.0, 1.0)).xyz, d = normalize(eye - p), f = p;
          float a = max(1e-4, dot(d.xz, d.xz)), b = dot(p.xz, d.xz);
          for (int i = 0; i < 2; i++) {
            float R = mix(uCone.z, uCone.w, clamp((f.y - uCone.x) / full, 0.0, 1.0));
            f = p + d * (sqrt(max(0.0, b * b - a * (dot(p.xz, p.xz) - R * R))) - b) / a;
          }
          float top = uCut - aSize;
          vA = uAlpha * (0.45 + 0.55 * aSeed) * smoothstep(uCone.x, uCone.x + 0.05, y) * (1.0 - smoothstep(top - 0.03, top - 0.004, f.y)) * (1.0 + 0.6 * uExcite);
          gl_PointSize = aSize * (0.75 + 0.55 * k) * length(modelViewMatrix[0].xyz) * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
          vec4 front = projectionMatrix * modelViewMatrix * vec4(f + d * uCone.z * 0.25, 1.0);
          gl_Position.z = front.z / front.w * gl_Position.w;
        }`,
      fragmentShader: `
        varying float vA;
        void main() {
          vec2 q = gl_PointCoord * 2.0 - 1.0;
          float r = length(q);
          if (r > 1.0) discard;
          float rim = smoothstep(0.35, 0.85, r) * (1.0 - smoothstep(0.85, 1.0, r));
          float glint = smoothstep(0.42, 0.0, length(q - vec2(0.3, -0.35)));
          gl_FragColor = vec4(1.0, 0.86, 0.55, vA * (rim * 0.55 + glint * 0.8));
        }`,
    });
    add(new THREE.Points(geo, bubbleMat), 4);
  }

  // ---- light that falls through the beer onto the table
  if (drink.shine) {
    add(new THREE.Mesh(new THREE.PlaneGeometry(2.5 * spec.k, 1.7 * spec.k).rotateX(-Math.PI / 2).translate(-0.62 * spec.k, 0.006, 0.42 * spec.k), new THREE.ShaderMaterial({
      transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      uniforms: { uCol: { value: new THREE.Color(drink.shine) }, uCut: bu.uCut, uH: bu.uH },
      vertexShader: 'varying vec2 vUv; void main() { vUv = uv * 2.0 - 1.0; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
      fragmentShader: `varying vec2 vUv; uniform vec3 uCol; uniform float uCut, uH;
        void main() { float r = length(vUv); gl_FragColor = vec4(uCol * pow(max(0.0, 1.0 - r), 1.7) * smoothstep(0.0, 0.8, uCut / uH), 1.0); }`,
    })), 0);
  }

  const wet = group.children.filter((o) => o !== jet); // an empty glass shows none of it
  let cloud = 0, hurry = false;
  let shape = null;
  let flow = 0, flowEnd = false; // the jet: seconds since it began, or since it ended

  function setLevel(pct) {
    for (const o of wet) o.visible = pct > 0;
    shape = foamShape(spec, drink, pct);
    bu.uCut.value = shape.beerY + 0.004;
    fu.uLow.value = shape.beerY; fu.uTop.value = shape.top;
    shape.rings.forEach((g, i) => fu.uRing.value[i].set(...g));
  }
  setLevel(0);

  return {
    group,
    setLevel,
    /** What is drawn right now, in world height: the top of the foam at the glass, its lower side. */
    get drawn() { return body.visible ? { top: fu.uRing.value[WALL].y, beer: bu.uCut.value } : { top: spec.fillBottom, beer: spec.fillBottom }; },
    /** A pour is running; `k` 0..1 = how much of the drink it stirs up. */
    setExcite(k) { if (!reduced) { cloud = Math.max(cloud, k); hurry = false; } },
    /** The glass is about to leave: it clears within a moment. */
    calm() { hurry = true; },
    pour(on, running = false) {
      if (reduced) return;
      if (on && (!jet.visible || flowEnd)) { flow = running ? FALL : 0; flowEnd = false; jet.visible = true; }
      if (!on && jet.visible && !flowEnd) { flow = 0; flowEnd = true; }
    },
    get pouring() { return jet.visible; },
    /** Seconds until the falling beer lands; 0 when it already runs into the drink. */
    get landsIn() { return reduced ? 0 : !jet.visible || flowEnd ? FALL : Math.max(0, FALL - flow); },
    /** For debug(): where the falling beer ends below, or null. */
    get jetEnd() { return jet.visible ? ju.uA.value : null; },
    /** Hidden at first; the stage draws them once ahead of time. */
    late: [...wet, jet],
    update(dt, time) {
      bu.uTime.value = time;
      if (cloud > 0) cloud = Math.max(0, cloud - dt / (hurry ? 0.5 : drink.settle.t));
      bu.uCloud.value = cloud;
      if (!jet.visible) return;
      flow += dt;
      const from = ju.uFade.value, to = shape.top + 0.01, fallen = Math.min(1, flow / FALL);
      if (flowEnd) { ju.uA.value = to; ju.uB.value = from + (to - from) * fallen * fallen; if (fallen >= 1) jet.visible = false; }
      else { ju.uB.value = from; ju.uA.value = from + (to - from) * fallen * fallen; }
    },
    /** The shared uScale hookup — joins the resize() uniform list. */
    get pointMaterials() {
      return bubbleMat ? [bubbleMat] : [];
    },
  };
}
