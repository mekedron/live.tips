/**
 * Liquid fill for drink vessels — the beer inside the glass.
 *
 * ONE dense lathe of the vessel's inner profile carries the whole pour:
 * the beer body, the foam head (a painted band of the same surface) and
 * the cut at the head's top. Level and head are pure shader state on a
 * single geometry, so beer and foam can never mis-register — no scaling,
 * no seams, nothing to mushroom. A pour costs uniform writes per frame.
 * The lathe extends one head above the rim so a full glass wears a proud
 * crown; an opaque cap disc closes the cut.
 *
 * Render order inside the glass: glass back (1) → pour body (2) →
 * cap disc (3) → bubbles (4) → glass front (5).
 */
import * as THREE from '../vendor/three.module.min.js';
import { mulberry32 } from '../shared/ui.js';

// The modeled pour's cross-sections, ring by ring: every vertex ring's
// angles and per-angle radii. The lid is fitted VERTEX-TO-VERTEX to this
// table each frame — the exact polygon the mesh has at the cut height,
// not a circle approximating it.
function meshRings(geo) {
  const p = geo.attributes.position;
  const ys = [];
  const rows = new Map(); // ring y -> Map(angle -> max r)
  for (let i = 0; i < p.count; i++) {
    const y = p.getY(i), x = p.getX(i), z = p.getZ(i);
    const r = Math.hypot(x, z);
    let yk = ys.find((v) => Math.abs(v - y) < 1e-5);
    if (yk === undefined) { yk = y; ys.push(y); rows.set(yk, new Map()); }
    if (r < 0.003) continue; // axis verts carry no usable angle
    const a = Math.atan2(z, x);
    const row = rows.get(yk);
    let hit = null;
    for (const k of row.keys()) if (Math.abs(k - a) < 0.02) { hit = k; break; }
    if (hit === null) row.set(a, r);
    else if (r > row.get(hit)) row.set(hit, r);
  }
  ys.sort((a, b) => a - b);
  let core = null;
  for (const y of ys) {
    const row = rows.get(y);
    if (!core || row.size > core.size) core = row;
  }
  if (!core || core.size < 8) return null;
  const angs = [...core.keys()].sort((a, b) => a - b);
  const near = (k, a) => Math.abs(k - a) < 0.02
    || Math.abs(Math.abs(k - a) - Math.PI * 2) < 0.02;
  const table = ys.map((y) => angs.map((a) => {
    for (const [k, r] of rows.get(y)) if (near(k, a)) return r;
    return NaN;
  }));
  // a ring missing an angle (the top disc's sparse verts) inherits the
  // radius from its neighbor rings in the same angular column
  for (let j = 0; j < angs.length; j++) {
    let last = NaN;
    for (let i = 0; i < ys.length; i++) {
      if (Number.isFinite(table[i][j])) last = table[i][j];
      else table[i][j] = last;
    }
    last = NaN;
    for (let i = ys.length - 1; i >= 0; i--) {
      if (Number.isFinite(table[i][j])) last = table[i][j];
      else table[i][j] = last;
    }
  }
  return { ys, angs, table };
}

// Unit lid polygon over the ring table's angles; fitLid() morphs it to the
// mesh's exact cross-section at a given height. The lid lies down via
// rotation.x = -PI/2, which maps local angle f to world -f — vertices are
// emitted at negated angles so the corners land on the wall's.
function lidForRings(rings) {
  const { angs } = rings;
  const verts = [0, 0, 0];
  for (const a of angs) verts.push(Math.cos(-a), Math.sin(-a), 0);
  const idx = [];
  for (let i = 1; i <= angs.length; i++) {
    idx.push(0, i === angs.length ? 1 : i + 1, i);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

export function createLiquid(spec, drink, glassEnv, { reduced = false, foamH = 0, fullProfile = null, crownTop = 0, pourGeo = null } = {}) {
  const group = new THREE.Group();
  const y0 = spec.fillBottom;
  const y1 = spec.fillTop;
  // the exporter sized the head — a measured foamH is honored verbatim
  const fh = foamH > 0.02 ? foamH : Math.max(0.06, spec.topY * drink.foam.h);
  // The pour's silhouette: the FULL-pour profile when the export ships one
  // (below the head it matches the liquid volume bin-for-bin; at the top it
  // carries the modeled rounded shoulders, so a full head keeps the
  // original mesh's shape instead of a squared-off cut), else the wall.
  const H = spec.topY;
  const rPour = fullProfile
    ? (y) => {
      const rs = fullProfile.rs;
      const t = Math.min(0.999, Math.max(0, y / H)) * rs.length;
      const i = Math.min(rs.length - 1, Math.floor(t));
      const j = Math.min(rs.length - 1, i + 1);
      return Math.max(0.005, (rs[i] + (rs[j] - rs[i]) * (t - i)) * H - 0.012);
    }
    : (y) => Math.max(0.005, spec.rIn(y) - 0.008);
  const latheTop = fullProfile && crownTop > y1 - fh ? Math.min(crownTop, H) : y1;
  const uni = {
    uLiquidY: { value: y0 }, // beer→foam boundary (and the bubbles' ceiling)
    uFoamTop: { value: y0 }, // the cut — nothing above survives
    uDeep: { value: new THREE.Color(drink.body.deep) },
    uTop: { value: new THREE.Color(drink.body.top) },
    uBandY0: { value: y0 },
    uBandY1: { value: y1 },
    uGlow: { value: drink.body.glow },
    uFoamCol: { value: new THREE.Color(drink.foam.color) },
  };

  // ---- the pour: the modeled full-pour mesh VERBATIM when the export
  // ships one — its silhouette (rim rounding, base, bulge) is the artist's,
  // not a profile approximation's. Without a model, a lathe stands in.
  let pourGeometry = pourGeo;
  if (!pourGeometry) {
    const pts = [new THREE.Vector2(0.001, Math.max(0.015, y0 - 0.002))];
    for (let i = 0; i <= 96; i++) {
      const y = y0 + (latheTop - y0) * (i / 96);
      pts.push(new THREE.Vector2(rPour(y), y));
    }
    pts.push(new THREE.Vector2(0.001, latheTop));
    pourGeometry = new THREE.LatheGeometry(pts, 64);
  }
  const bodyMat = new THREE.MeshStandardMaterial({
    color: 0xffffff, // replaced by the height gradient / head band in the shader
    transparent: true, opacity: drink.body.opacity,
    // matte + barely reflective: a liquid reads through its own color, and
    // under the stage key light a smooth surface washes out to white
    roughness: 0.55, metalness: 0,
    depthWrite: false, envMapIntensity: 0.1 * glassEnv,
  });
  bodyMat.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, uni);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vLp;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvLp = position;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>',
        '#include <common>\nvarying vec3 vLp;\nuniform float uLiquidY;\nuniform float uFoamTop;' +
        '\nuniform vec3 uDeep;\nuniform vec3 uTop;\nuniform float uBandY0;\nuniform float uBandY1;' +
        '\nuniform float uGlow;\nuniform vec3 uFoamCol;')
      .replace('#include <color_fragment>',
        '#include <color_fragment>\nif (vLp.y > uFoamTop) discard;' +
        '\nfloat foamB = vLp.y > uLiquidY ? 1.0 : 0.0;' +
        '\nvec3 liquidTint = mix(uDeep, uTop, smoothstep(uBandY0, uBandY1, vLp.y));' +
        // position-hash speckle for the head — no UVs on a lathe band
        '\nfloat foamN = fract(sin(dot(floor(vLp.xz * 160.0) + floor(vLp.y * 160.0), vec2(12.9898, 78.233))) * 43758.5453);' +
        '\nvec3 headCol = uFoamCol * (0.93 + 0.11 * foamN);' +
        '\ndiffuseColor.rgb = mix(diffuseColor.rgb * liquidTint, headCol, foamB);' +
        '\ndiffuseColor.a = mix(diffuseColor.a, 1.0, foamB);')
      // a creamy head scatters, a liquid glosses — split the roughness too
      .replace('#include <roughnessmap_fragment>',
        '#include <roughnessmap_fragment>\nroughnessFactor = mix(roughnessFactor, 0.92, foamB);')
      // the backlit-beer glow: the color must carry even where the lights
      // don't reach, or the pour reads as murky water; the head gets a
      // whisper of it so it never turns grey in the shadowed half
      .replace('#include <emissivemap_fragment>',
        '#include <emissivemap_fragment>\ntotalEmissiveRadiance += mix(liquidTint * uGlow, headCol * 0.12, foamB);');
  };
  bodyMat.customProgramCacheKey = () => 'liquid-pour';
  const body = new THREE.Mesh(pourGeometry, bodyMat);
  body.renderOrder = 2;
  group.add(body);

  // ---- caps riding the cut: the beer surface while the head grows in,
  // the foam lid once it's on (one transform per frame each)
  const surfMat = new THREE.MeshStandardMaterial({
    color: new THREE.Color(drink.body.top).lerp(new THREE.Color(0xffffff), 0.06),
    transparent: true, opacity: Math.min(0.97, drink.body.opacity + 0.02),
    roughness: 0.3, metalness: 0,
    depthWrite: false, envMapIntensity: 0.25 * glassEnv,
    emissive: new THREE.Color(drink.body.top), emissiveIntensity: 0.12,
  });
  const rings = pourGeo ? meshRings(pourGeo) : null;
  const lidGeo = rings ? lidForRings(rings) : new THREE.CircleGeometry(1, 48);
  // morph the lid to the mesh's exact cross-section polygon at height y —
  // corner for corner on the wall's vertex columns, radii lerped between
  // the two rings the cut runs through
  const fitLid = rings ? (y) => {
    const { ys, angs, table } = rings;
    let i = 0;
    while (i + 1 < ys.length && ys[i + 1] < y) i++;
    const j = Math.min(ys.length - 1, i + 1);
    const t = ys[j] > ys[i]
      ? Math.min(1, Math.max(0, (y - ys[i]) / (ys[j] - ys[i]))) : 0;
    const pos = lidGeo.attributes.position;
    for (let k = 0; k < angs.length; k++) {
      const r = table[i][k] + (table[j][k] - table[i][k]) * t;
      pos.setXYZ(k + 1, Math.cos(-angs[k]) * r, Math.sin(-angs[k]) * r, 0);
    }
    pos.needsUpdate = true;
  } : null;
  const surface = new THREE.Mesh(lidGeo, surfMat);
  surface.rotation.x = -Math.PI / 2;
  surface.renderOrder = 3;
  group.add(surface);

  const capMat = new THREE.MeshStandardMaterial({
    color: drink.foam.color, roughness: 0.92, metalness: 0,
    envMapIntensity: 0.25 * glassEnv,
  });
  capMat.onBeforeCompile = (shader) => {
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vLp;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvLp = position;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vLp;')
      .replace('#include <color_fragment>',
        '#include <color_fragment>' +
        '\nfloat foamN = fract(sin(dot(floor(vLp.xy * 220.0), vec2(12.9898, 78.233))) * 43758.5453);' +
        '\ndiffuseColor.rgb *= 0.93 + 0.11 * foamN;');
  };
  capMat.customProgramCacheKey = () => 'liquid-foam-cap';
  const cap = new THREE.Mesh(lidGeo, capMat);
  cap.rotation.x = -Math.PI / 2;
  cap.renderOrder = 3;
  cap.visible = false;
  group.add(cap);

  // ---- bubbles: shader-looped risers bounded by the analytic liquid cone
  let bubbles = null, bubbleMat = null;
  if (!reduced && drink.bubbles.n > 0) {
    const N = drink.bubbles.n;
    const rng = mulberry32(700 + N);
    const pos = new Float32Array(N * 3); // unused by the shader, three needs it
    const seed = new Float32Array(N);
    const rad = new Float32Array(N);
    const theta = new Float32Array(N);
    const size = new Float32Array(N);
    const [s0, s1] = drink.bubbles.size;
    for (let i = 0; i < N; i++) {
      seed[i] = rng();
      rad[i] = Math.sqrt(rng()); // area-uniform across the disc
      theta[i] = rng() * Math.PI * 2;
      size[i] = s0 + rng() * (s1 - s0);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aSeed', new THREE.BufferAttribute(seed, 1));
    geo.setAttribute('aRad', new THREE.BufferAttribute(rad, 1));
    geo.setAttribute('aTheta', new THREE.BufferAttribute(theta, 1));
    geo.setAttribute('aSize', new THREE.BufferAttribute(size, 1));
    const foamCol = new THREE.Color(drink.foam.color);
    bubbleMat = new THREE.ShaderMaterial({
      transparent: true,
      depthWrite: false,
      blending: THREE.AdditiveBlending,
      uniforms: {
        uTime: { value: 0 },
        uScale: { value: 600 },
        uLiquidY: uni.uLiquidY,
        uExcite: { value: 0 },
        uCone: { value: new THREE.Vector4(spec.liquidCone.y0, spec.liquidCone.y1, spec.liquidCone.r0, spec.liquidCone.r1) },
        uSpeed: { value: new THREE.Vector2(drink.bubbles.speed[0], drink.bubbles.speed[1]) },
        uAlpha: { value: drink.bubbles.alpha },
        uColor: { value: new THREE.Vector3(foamCol.r * 1.1, foamCol.g * 1.05, foamCol.b) },
      },
      vertexShader: `
        attribute float aSeed; attribute float aRad; attribute float aTheta; attribute float aSize;
        uniform float uTime; uniform float uScale; uniform float uLiquidY; uniform float uExcite;
        uniform vec4 uCone; uniform vec2 uSpeed; uniform float uAlpha;
        varying float vA;
        void main() {
          float span = max(0.03, uLiquidY - uCone.x);
          float rate = mix(uSpeed.x, uSpeed.y, aSeed) * (1.0 + 1.8 * uExcite);
          float y = uCone.x + mod(aSeed * 9.7 * span + uTime * rate, span);
          float k = clamp((y - uCone.x) / max(0.001, uCone.y - uCone.x), 0.0, 1.0);
          float r = aRad * max(0.0, mix(uCone.z, uCone.w, k) - 0.025);
          float th = aTheta + sin(uTime * (0.5 + aSeed * 0.7) + aSeed * 40.0) * 0.14;
          vec3 p = vec3(cos(th) * r, y, sin(th) * r);
          float fadeIn = smoothstep(uCone.x, uCone.x + 0.05, y);
          float pop = 1.0 - smoothstep(uLiquidY - 0.045, uLiquidY - 0.006, y);
          vA = uAlpha * (0.5 + 0.5 * aSeed) * fadeIn * pop * (1.0 + 0.9 * uExcite);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = aSize * (1.0 + 0.22 * k) * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
        }`,
      fragmentShader: `
        varying float vA; uniform vec3 uColor;
        void main() {
          vec2 q = gl_PointCoord * 2.0 - 1.0;
          float r = length(q);
          if (r > 1.0) discard;
          float rim = smoothstep(0.4, 0.92, r) * (1.0 - smoothstep(0.92, 1.0, r));
          float core = (1.0 - r) * 0.22;
          gl_FragColor = vec4(uColor, vA * (rim * 0.85 + core));
        }`,
    });
    bubbles = new THREE.Points(geo, bubbleMat);
    bubbles.frustumCulled = false;
    bubbles.renderOrder = 4;
    group.add(bubbles);
  }

  let excite = 0;
  let surge = 0;
  let levelY = y0;
  let levelPct = 0;

  function place() {
    // a young pour wears a thin head — full height only past ~a third; a
    // pour's surge swells it a little beyond
    const grown = Math.min(1, 0.3 + levelPct / 30) * (1 + 0.22 * surge);
    const foamOn = levelPct > 2;
    const above = fh * grown;
    // the head never leaves the modeled silhouette: once it meets the top
    // it keeps its height by pressing the beer line down instead
    const foamTop = foamOn
      ? Math.min(latheTop - 0.002, levelY + above)
      : levelY;
    // Under a DEEP head (a stout) the beer's visible top sits at the cream
    // band's bottom — same wall, just painted foam further down.
    const bandDrop = fh * ((drink.foam.depth || 1) - 1);
    const liquidTop = Math.max(y0 + 0.005,
      (foamOn ? foamTop - above : levelY) - bandDrop);
    uni.uLiquidY.value = liquidTop;
    uni.uFoamTop.value = foamOn ? foamTop : liquidTop;
    cap.visible = foamOn;
    // a whisker above the cut so the wall's severed edge never shows as a
    // dark slit ring from a high camera
    cap.position.y = foamTop + 0.0005;
    surface.visible = !foamOn;
    surface.position.y = liquidTop + 0.004;
    if (fitLid) {
      // vertex-fitted to the mesh — one lid geometry serves whichever disc
      // is visible, at its own height
      fitLid(foamOn ? foamTop : liquidTop);
      cap.scale.setScalar(1);
      surface.scale.setScalar(1);
    } else {
      cap.scale.setScalar(Math.max(0.01, rPour(foamTop) + 0.001));
      surface.scale.setScalar(Math.max(0.01, spec.rIn(liquidTop) - 0.008));
    }
  }

  return {
    group,
    /** Fill in internal pct [0,100]; height derives from the volume map. */
    setLevel(pct) {
      levelPct = pct;
      levelY = spec.levelFromPct(pct);
      place();
    },
    /** A pour is running: livelier bubbles, swollen foam. */
    setExcite(k) {
      excite = Math.max(excite, k);
      surge = Math.max(surge, k);
      if (bubbleMat) bubbleMat.uniforms.uExcite.value = excite;
      place();
    },
    update(dt, time) {
      if (bubbleMat) {
        bubbleMat.uniforms.uTime.value = time;
        if (excite > 0) {
          excite = Math.max(0, excite - dt / 1.4);
          bubbleMat.uniforms.uExcite.value = excite;
        }
      }
      if (surge > 0) {
        surge = Math.max(0, surge - dt / drink.foam.settleT);
        place(); // re-derives the surge-swollen head
      }
    },
    /** The shared uScale hookup — joins the resize() uniform list. */
    get pointMaterials() {
      return bubbleMat ? [bubbleMat] : [];
    },
  };
}
