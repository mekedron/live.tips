/**
 * Real vessel meshes — .glb files baked into the bundle as bytes (see
 * build.mjs), parsed once at module load, normalized, cached.
 *
 * The contract with vessels.js: a model is a VISUAL stand-in only. The
 * container's analytic spec (rIn, fillTop, mouthR…) keeps driving liquid,
 * packing and camera — the mesh is never raycast. Normalization therefore
 * only has to make the mesh WEAR the declared dimensions: merge every mesh
 * node (Blender exports curves as several), bake world transforms, stand it
 * on the origin, and scale its bounding height to the spec's topY.
 *
 * A parse failure resolves to null and the caller keeps the procedural
 * lathe — the stage never dies over a bad export.
 */
import * as THREE from '../vendor/three.module.min.js';
import { GLTFLoader } from '../vendor/GLTFLoader.js';
import { mergeGeometries } from '../vendor/BufferGeometryUtils.js';
import { inflate } from './inflate.js';
import pintGlb from './models/pint.glb';
import hatGlb from './models/hat.glb';
import bagGlb from './models/bag.glb';
import fairGlb from './models/fair.glb';
import metroGlb from './models/metro.glb';
import pubGlb from './models/pub.glb';
import streetGlb from './models/street.glb';
import concertGlb from './models/concert.glb';
import cafeGlb from './models/cafe.glb';
import tinGlb from './models/tin.glb';
import bucketGlb from './models/bucket.glb';

const BYTES = { pint: pintGlb };

// what build.mjs packed: 4 bytes length, then the data
const unpack = (b) => inflate(b.subarray(4), b[0] | (b[1] << 8) | (b[2] << 16) | (b[3] << 24)).buffer;

const parsed = new Map();   // key → Promise<BufferGeometry|null> (raw, unscaled)
const ready = new Map();    // key → BufferGeometry|null once the promise settled

function parseModel(key) {
  const bytes = BYTES[key];
  if (!bytes) return Promise.resolve(null);
  return new Promise((resolve) => {
    new GLTFLoader().parse(unpack(bytes), '', (gltf) => {
      try {
        resolve(normalize(gltf.scene, key));
      } catch (e) {
        console.warn(`model '${key}': normalize failed — keeping procedural glass`, e);
        resolve(null);
      }
    }, (e) => {
      console.warn(`model '${key}': parse failed — keeping procedural glass`, e);
      resolve(null);
    });
  });
}

// An exporter may ship dedicated volumes as named objects alongside the
// glass; then the fill uses the exact modeled shapes instead of a profile
// approximation. The pint's contract (and any future glass's):
//   Outside          → the glass itself
//   Inside           → the liquid volume, sharp top — clipped by fill level
//   Inside rounded   → left out: the foam is modelled in liquid.js
// (generic aliases liquid/beer/fill/drink keep working for the live volume)
const FULL_NAME = /inside[\s_.-]*round/i;
const LIQUID_NAME = /\binside\b|liquid|beer|fill|drink/i;

function normalize(root, key) {
  root.updateWorldMatrix(true, true);
  const glassGeos = [], liquidGeos = [];
  root.traverse((o) => {
    if (!o.isMesh || !o.geometry) return;
    const label = `${o.name} ${(o.parent && o.parent.name) || ''}`;
    if (FULL_NAME.test(label)) return;
    let g = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry.clone();
    g.applyMatrix4(o.matrixWorld);
    // the stage dresses models in its own materials — only positions and
    // normals matter, and merge demands identical attribute sets
    for (const name of Object.keys(g.attributes)) {
      if (name !== 'position' && name !== 'normal') g.deleteAttribute(name);
    }
    if (LIQUID_NAME.test(label)) liquidGeos.push(g);
    else glassGeos.push(g);
  });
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

/** Kick all parses now — by the time init arrives they are usually done. */
for (const key of Object.keys(BYTES)) {
  const p = parseModel(key);
  parsed.set(key, p);
  p.then((g) => ready.set(key, g));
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
  const raw = ready.get(key);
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
// one mesh per part, colours and baked light in the vertices. Parsed on first
// use, so an artist who never picks the fair never pays for it.

const DRESSED = { hat: hatGlb, tin: tinGlb, bucket: bucketGlb, bag: bagGlb, fair: fairGlb, metro: metroGlb, pub: pubGlb, street: streetGlb, concert: concertGlb, cafe: cafeGlb };
const dressed = new Map();       // key → { part: BufferGeometry } once parsed
const dressing = new Map();      // key → Promise

const TO_LINEAR = Uint16Array.from({ length: 256 }, (_, i) => {
  const v = i / 255;
  return Math.round((v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4) * 65535);
});

function dress(gltf) {
  const parts = {};
  gltf.scene.updateWorldMatrix(true, true);
  gltf.scene.traverse((o) => {
    if (!o.isMesh) return;
    const src = o.geometry, g = new THREE.BufferGeometry();
    g.setIndex(src.index);
    // the file holds 16-bit positions; the stage wants plain floats in its own units
    const p = src.attributes.position, xyz = new Float32Array(p.count * 3);
    const v = new THREE.Vector3();
    for (let i = 0; i < p.count; i++) v.fromBufferAttribute(p, i).applyMatrix4(o.matrixWorld).toArray(xyz, i * 3);
    g.setAttribute('position', new THREE.BufferAttribute(xyz, 3));
    if (src.attributes.normal) {
      const n = src.attributes.normal, nn = new Float32Array(n.count * 3);
      for (let i = 0; i < n.count; i++) v.fromBufferAttribute(n, i).normalize().toArray(nn, i * 3);
      g.setAttribute('normal', new THREE.BufferAttribute(nn, 3));
    }
    if (src.attributes.uv) g.setAttribute('uv', src.attributes.uv);
    // colours travel as sRGB bytes (finer steps in the dark), the shader wants linear
    const c = src.attributes.color, rgba = new Uint16Array(c.count * 4);
    for (let i = 0; i < c.count; i++) {
      rgba[i * 4] = TO_LINEAR[Math.round(c.getX(i) * 255)];
      rgba[i * 4 + 1] = TO_LINEAR[Math.round(c.getY(i) * 255)];
      rgba[i * 4 + 2] = TO_LINEAR[Math.round(c.getZ(i) * 255)];
      rgba[i * 4 + 3] = 65535;
    }
    g.setAttribute('color', new THREE.BufferAttribute(rgba, 4, true));
    g.computeBoundingBox();
    g.computeBoundingSphere();
    g.userData.keepForever = true;
    parts[o.name] = g;
  });
  return parts;
}

/** The parts of a dressed model, or null until it is parsed (see whenDressed). */
export function dressedModel(key) {
  return dressed.get(key) || null;
}

/** Parses on first call; resolves with the parts, or null when the file is broken. */
export function whenDressed(key) {
  if (!dressing.has(key)) {
    const b = DRESSED[key];
    dressing.set(key, new Promise((resolve) => {
      new GLTFLoader().parse(unpack(b), '', (gltf) => {
        const parts = dress(gltf);
        dressed.set(key, parts);
        resolve(parts);
      }, (e) => { console.warn(`model '${key}': parse failed`, e); resolve(null); });
    }));
  }
  return dressing.get(key);
}

/** Resolves when `key`'s parse settles (with the geometry or null). */
export function whenModelReady(key) {
  return parsed.get(key) || Promise.resolve(null);
}
