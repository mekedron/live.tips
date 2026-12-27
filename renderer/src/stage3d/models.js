/**
 * Real vessel meshes — .glb files that build.mjs packs into the bundle (pack.mjs),
 * unpacked when first used (unpack.js), normalized, cached.
 *
 * The contract with vessels.js: a model is a VISUAL stand-in only. The
 * container's analytic spec (rIn, fillTop, mouthR…) keeps driving liquid,
 * packing and camera — the mesh is never raycast. Normalization therefore
 * only has to make the mesh WEAR the declared dimensions: merge every mesh
 * node (Blender exports curves as several), bake world transforms, stand it
 * on the origin, and scale its bounding height to the spec's topY.
 *
 * A broken file gives null and the caller keeps the procedural
 * lathe — the stage never dies over a bad export.
 */
import * as THREE from '../vendor/three.module.min.js';
import { mergeGeometries } from '../vendor/BufferGeometryUtils.js';
import { unpack } from './unpack.js';
import pintGlb from './models/pint.glb';
import hatGlb from './models/hat.glb';
import bagGlb from './models/bag.glb';
import tinGlb from './models/tin.glb';
import bucketGlb from './models/bucket.glb';

// An exporter may ship dedicated volumes as named objects alongside the
// glass; then the fill uses the exact modeled shapes instead of a profile
// approximation. The pint's contract (and any future glass's):
//   Outside          → the glass itself
//   Inside           → the liquid volume, sharp top — clipped by fill level
//   Inside rounded   → left out: the foam is modelled in liquid.js
// (generic aliases liquid/beer/fill/drink keep working for the live volume)
const FULL_NAME = /inside[\s_.-]*round/i;
const LIQUID_NAME = /\binside\b|liquid|beer|fill|drink/i;

function normalize(meshes, key) {
  const glassGeos = [], liquidGeos = [];
  for (const m of meshes) {
    if (FULL_NAME.test(m.name)) continue;
    // the stage dresses models in its own materials — only positions and
    // normals matter, and merge demands identical attribute sets
    const g = new THREE.BufferGeometry();
    g.setIndex(new THREE.BufferAttribute(m.index, 1));
    g.setAttribute('position', new THREE.BufferAttribute(m.position, 3));
    if (m.normal) g.setAttribute('normal', new THREE.BufferAttribute(m.normal, 3));
    (LIQUID_NAME.test(m.name) ? liquidGeos : glassGeos).push(g.toNonIndexed());
  }
  if (!glassGeos.length) {
    console.warn(`model '${key}': no meshes inside — keeping procedural glass`);
    return null;
  }
  const geo = glassGeos.length === 1 ? glassGeos[0] : mergeGeometries(glassGeos, false);
  if (!geo) {
    console.warn(`model '${key}': merge failed — keeping procedural glass`);
    return null;
  }
  if (!geo.attributes.normal) geo.computeVertexNormals();
  const mergeAux = (geos) => {
    if (!geos.length) return null;
    const g = geos.length === 1 ? geos[0] : mergeGeometries(geos, false);
    if (g && !g.attributes.normal) g.computeVertexNormals();
    return g;
  };
  const liquidGeo = mergeAux(liquidGeos);

  // A glass is taller than it is wide. If the export lies on its side (an
  // unapplied rotation), stand the longest axis up rather than render a
  // fallen glass — and say so, because the fix belongs in the export.
  geo.computeBoundingBox();
  let size = new THREE.Vector3();
  geo.boundingBox.getSize(size);
  if (size.y < Math.max(size.x, size.z) * 0.8) {
    console.warn(`model '${key}': lying on its side (bbox ${size.x.toFixed(2)}×${size.y.toFixed(2)}×${size.z.toFixed(2)}) — auto-standing it up; re-export with rotation applied`);
    geo.applyMatrix4(new THREE.Matrix4().makeRotationZ(
      size.x >= size.z ? Math.PI / 2 : 0));
    if (size.z > size.x) geo.applyMatrix4(new THREE.Matrix4().makeRotationX(-Math.PI / 2));
    geo.computeBoundingBox();
    geo.boundingBox.getSize(size);
  }

  // bottom-center on the origin (the liquid rides the same offset so the
  // two meshes stay registered); height is applied per-spec in modelGeometry
  const c = new THREE.Vector3();
  geo.boundingBox.getCenter(c);
  const minY = geo.boundingBox.min.y;
  const height = geo.boundingBox.max.y - minY || 1;
  geo.translate(-c.x, -minY, -c.z);
  geo.computeBoundingBox();
  if (liquidGeo) {
    liquidGeo.translate(-c.x, -minY, -c.z);
    liquidGeo.computeBoundingBox();
    // through the thick round wall a drink looks as wide as the glass itself
    const outer = smooth(innerProfile(geo, { solid: true, height }).rs);
    const inner = smooth(innerProfile(liquidGeo, { solid: true, height, from: 0 }).rs);
    geo.userData.shape = { outer, inner, floor: liquidGeo.boundingBox.min.y / height };
    geo.userData.innerProfile = { rs: outer.map((r) => r * 0.955) };
  } else {
    geo.userData.innerProfile = innerProfile(geo, { height });
  }
  // survives every disposeGroup sweep — the cache owns this geometry
  geo.userData.keepForever = true;
  return geo;
}

// Radial profile, sampled once per model and normalized by the GLASS height
// so it survives the per-spec scale. Two modes:
//  - glass wall (default): per height bin, the inner-wall vertex cluster's
//    radius — floor/axis vertices excluded by the 55%-of-max cut;
//  - solid (a dedicated liquid mesh): the shape's own radius, per-bin max.
// This is what keeps liquid and foam INSIDE a modeled glass whose real wall
// curves away from the container's analytic taper — a fit, not a raycast:
// deterministic, computed from vertex data alone.
function innerProfile(geo, { solid = false, height, from }) {
  const pos = geo.attributes.position;
  geo.computeBoundingBox();
  const h = height || (geo.boundingBox.max.y - geo.boundingBox.min.y) || 1;
  const yBase = from !== undefined ? from : solid ? geo.boundingBox.min.y : 0;
  // fine bins: the rim's rounding spans only a few millimetres — coarse
  // bins smear it downward and the pour reads as an inset cylinder up top
  const BINS = 64;
  const maxR = new Float64Array(BINS);
  const minWall = new Float64Array(BINS).fill(Infinity);
  const rOf = new Float64Array(pos.count);
  const binOf = new Int32Array(pos.count);
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i), y = pos.getY(i), z = pos.getZ(i);
    const r = Math.hypot(x, z);
    const b = Math.min(BINS - 1, Math.max(0, Math.floor(((y - yBase) / h) * BINS)));
    rOf[i] = r; binOf[i] = b;
    if (r > maxR[b]) maxR[b] = r;
  }
  if (!solid) {
    for (let i = 0; i < pos.count; i++) {
      const b = binOf[i];
      if (rOf[i] >= maxR[b] * 0.55 && rOf[i] < minWall[b]) minWall[b] = rOf[i];
    }
  }
  // A sparse export leaves most bins empty (vertices sit only on its edge
  // rings). Empty bins interpolate LINEARLY between the known neighbors —
  // that reconstructs the mesh's straight wall segments exactly; holding
  // the last value instead turns them into a staircase that a dense lathe
  // renders as ribs. Ends extend flat from the outermost known bins.
  const src = solid ? maxR : minWall;
  const known = [];
  for (let b = 0; b < BINS; b++) {
    if (Number.isFinite(src[b]) && src[b] > 0) known.push(b);
  }
  const rs = new Array(BINS).fill(0);
  if (known.length) {
    for (let b = 0; b <= known[0]; b++) rs[b] = src[known[0]];
    for (let k = 0; k + 1 < known.length; k++) {
      const a = known[k], c = known[k + 1];
      for (let b = a; b <= c; b++) {
        rs[b] = src[a] + ((src[c] - src[a]) * (b - a)) / (c - a);
      }
    }
    for (let b = known[known.length - 1]; b < BINS; b++) {
      rs[b] = src[known[known.length - 1]];
    }
  }
  return { bins: BINS, rs: rs.map((r) => r / h) };
}

// The model is drawn with few rings. A curve through them shows no corners.
function smooth(rs) {
  for (let n = 0; n < 12; n++) rs = rs.map((r, i) => (rs[Math.max(0, i - 1)] + 2 * r + rs[Math.min(rs.length - 1, i + 1)]) / 4);
  return rs;
}

/** The glass turned from the model's outline; `small` for the full copies at the sides. */
export function turnedGlass({ outer, inner, floor }, H, small = false) {
  const at = (rs, y) => { const t = Math.min(rs.length - 1.001, Math.max(0, y * rs.length)), i = Math.floor(t); return rs[i] + (rs[i + 1] - rs[i]) * (t - i); };
  const pts = [], P = (r, y) => pts.push(new THREE.Vector2(Math.max(0.0005, r * H), y * H));
  P(0, 0.010); P(at(outer, 0) * 0.90, 0.004); P(at(outer, 0) * 0.965, 0); P(at(outer, 0), 0.012);
  const n = small ? 8 : 16, lip = 0.975;
  for (let i = 1; i <= n; i++) P(at(outer, (i / n) * lip), (i / n) * lip);
  const R = at(outer, lip);
  P(R + 0.0015, 0.987); P(R - 0.004, 0.998);
  if (!small) {
    P(R - 0.011, 1); P(R - 0.016, 0.992);
    for (let i = 0; i <= 6; i++) { const y = 0.97 + (floor + 0.03 - 0.97) * (i / 6); P(at(inner, y), y); }
    P(at(inner, floor + 0.03) * 0.86, floor + 0.006); P(0, floor);
  }
  return new THREE.LatheGeometry(pts, small ? 20 : 40);
}

const GLASS = { pint: pintGlb };
const glass = new Map(); // key → BufferGeometry, null when the file is broken (raw, unscaled)
function glassModel(key) {
  if (!glass.has(key)) {
    let g = null;
    try {
      if (GLASS[key]) g = normalize(unpack(GLASS[key]), key);
    } catch (e) {
      console.warn(`model '${key}': broken — keeping procedural glass`, e);
    }
    glass.set(key, g);
  }
  return glass.get(key);
}

/**
 * The model's geometry scaled so its height equals `height`, or null when
 * absent/broken. Scaled clones share the cached position buffers' lineage
 * but are independent geometries — still marked keepForever because vessel
 * and trophies share each returned instance across rebuilds via the cache
 * below.
 */
const sized = new Map(); // `${key}@${height}` → BufferGeometry

export function modelGeometry(key, height) {
  const raw = glassModel(key);
  if (!raw) return null;
  const id = `${key}@${height.toFixed(3)}`;
  let g = sized.get(id);
  if (!g) {
    g = raw.clone();
    const h = raw.boundingBox.max.y - raw.boundingBox.min.y || 1;
    if (raw.userData.shape) {
      g = turnedGlass(raw.userData.shape, height);
      g.userData.floorY = raw.userData.shape.floor * height;
    } else g.scale(height / h, height / h, height / h);
    g.computeBoundingBox();
    // profiles are height-normalized — they survive the scale as-is
    g.userData = { ...raw.userData, ...g.userData, keepForever: true };
    sized.set(id, g);
  }
  return g;
}

// ---------------------------------------------------------------- dressed models
// Our own scripts (renderer/models-src) write models that bring their paint:
// one mesh per part, colours and baked light in the vertices. Unpacked on first
// use, so an artist who never picks a scene never pays for it.

const DRESSED = { hat: hatGlb, tin: tinGlb, bucket: bucketGlb, bag: bagGlb };
const dressed = new Map();       // key → { part: BufferGeometry }, null when the file is broken

/** The models a scene file brings along. */
export function addModels(models) {
  Object.assign(DRESSED, models);
}

const TO_LINEAR = Uint16Array.from({ length: 256 }, (_, i) => {
  const v = i / 255;
  return Math.round((v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4) * 65535);
});

// `shape`: the parts whose corners these colours belong to; both lights of a model share them
function dress(meshes, shape = null) {
  const parts = {};
  for (const m of meshes) {
    const g = new THREE.BufferGeometry();
    if (shape) {
      const s = shape[m.name];
      if (s.attributes.position.count !== m.color.length / 3) throw new Error(`${m.name}: colours of another model`);
      g.setIndex(s.index);
      g.userData.least = s.userData.least;
      for (const [k, a] of Object.entries(s.attributes)) g.setAttribute(k, a);
    } else {
      g.setIndex(new THREE.BufferAttribute(m.index, 1));
      g.userData.least = m.least; // see simplify() in app.js
      g.setAttribute('position', new THREE.BufferAttribute(m.position, 3));
      if (m.normal) g.setAttribute('normal', new THREE.BufferAttribute(m.normal, 3));
      if (m.uv) g.setAttribute('uv', new THREE.BufferAttribute(m.uv, 2, true));
    }
    // colours travel as sRGB bytes (finer steps in the dark), the shader wants linear
    const n = m.color ? m.color.length / 3 : 0, rgba = new Uint16Array(n * 4).fill(65535);
    for (let i = 0; i < n; i++) for (let c = 0; c < 3; c++) rgba[i * 4 + c] = TO_LINEAR[m.color[i * 3 + c]];
    if (n) g.setAttribute('color', new THREE.BufferAttribute(rgba, 4, true));
    g.computeBoundingBox();
    g.computeBoundingSphere();
    g.userData.keepForever = true;
    parts[m.name] = g;
  }
  return parts;
}

/**
 * The parts of a dressed model, or null when its file is broken. 'fair/day' is the model
 * 'fair', which has only a shape, in the colours of the day.
 */
export function dressedModel(key) {
  if (!dressed.has(key)) {
    let parts = null;
    try {
      const [shape, light] = key.split('/');
      parts = dress(unpack(DRESSED[key]), light && dressedModel(shape));
    } catch (e) {
      console.warn(`model '${key}': broken`, e);
    }
    dressed.set(key, parts);
  }
  return dressed.get(key);
}
