/**
 * Real vessel meshes — .glb files baked into the bundle as bytes (see
 * build.mjs `loader`), parsed once at module load, normalized, cached.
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
import pintGlb from './models/pint.glb';

const BYTES = { pint: pintGlb };

const parsed = new Map();   // key → Promise<BufferGeometry|null> (raw, unscaled)
const ready = new Map();    // key → BufferGeometry|null once the promise settled

function parseModel(key) {
  const bytes = BYTES[key];
  if (!bytes) return Promise.resolve(null);
  return new Promise((resolve) => {
    const buf = bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
    new GLTFLoader().parse(buf, '', (gltf) => {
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
//   Inside rounded   → the FULL pour with rounded shoulders — trophies
// (generic aliases liquid/beer/fill/drink keep working for the live volume)
const FULL_NAME = /inside[\s_.-]*round/i;
const LIQUID_NAME = /\binside\b|liquid|beer|fill|drink/i;

function normalize(root, key) {
  root.updateWorldMatrix(true, true);
  const glassGeos = [], liquidGeos = [], fullGeos = [];
  root.traverse((o) => {
    if (!o.isMesh || !o.geometry) return;
    let g = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry.clone();
    g.applyMatrix4(o.matrixWorld);
    // the stage dresses models in its own materials — only positions and
    // normals matter, and merge demands identical attribute sets
    for (const name of Object.keys(g.attributes)) {
      if (name !== 'position' && name !== 'normal') g.deleteAttribute(name);
    }
    const label = `${o.name} ${(o.parent && o.parent.name) || ''}`;
    if (FULL_NAME.test(label)) fullGeos.push(g);
    else if (LIQUID_NAME.test(label)) liquidGeos.push(g);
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
  const fullGeo = mergeAux(fullGeos);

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
    liquidGeo.userData.keepForever = true;
    geo.userData.liquidGeo = liquidGeo;
    geo.userData.innerProfile = innerProfile(liquidGeo, { solid: true, height });
  } else {
    geo.userData.innerProfile = innerProfile(geo, { height });
  }
  if (fullGeo) {
    fullGeo.translate(-c.x, -minY, -c.z);
    fullGeo.computeBoundingBox();
    fullGeo.userData.keepForever = true;
    geo.userData.fullGeo = fullGeo;
    // The exporter SIZED the head: the rounded volume pulls away from the
    // straight one where the foam begins — that divergence-to-crown span is
    // the modeled head height, and the liquid renderer honors it verbatim.
    // The full volume's own radial profile rides along so the renderer can
    // re-seat the crown onto the wall at any fill height.
    const pf = innerProfile(fullGeo, { solid: true, height });
    fullGeo.userData.profile = pf;
    if (liquidGeo) {
      const pi = innerProfile(liquidGeo, { solid: true, height });
      let div = -1;
      for (let b = pi.rs.length - 1; b >= 0; b--) {
        if (pf.rs[b] < pi.rs[b] * 0.985) div = b;
        else if (div >= 0) break;
      }
      if (div >= 0) {
        const divY = liquidGeo.boundingBox.min.y + (div / pi.bins) * height;
        geo.userData.foamH = Math.max(0, fullGeo.boundingBox.max.y - divY);
      }
    }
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
function innerProfile(geo, { solid = false, height }) {
  const pos = geo.attributes.position;
  geo.computeBoundingBox();
  const h = height || (geo.boundingBox.max.y - geo.boundingBox.min.y) || 1;
  const yBase = solid ? geo.boundingBox.min.y : 0;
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
    const k = height / h;
    g.scale(k, k, k);
    g.computeBoundingBox();
    g.userData = { ...raw.userData, keepForever: true };
    if (raw.userData.foamH) g.userData.foamH = raw.userData.foamH * k;
    for (const aux of ['liquidGeo', 'fullGeo']) {
      if (!raw.userData[aux]) continue;
      const ag = raw.userData[aux].clone();
      ag.scale(k, k, k);
      ag.computeBoundingBox();
      // profiles are height-normalized — they survive the scale as-is
      ag.userData = { keepForever: true, profile: raw.userData[aux].userData.profile };
      g.userData[aux] = ag;
    }
    sized.set(id, g);
  }
  return g;
}

/** Resolves when `key`'s parse settles (with the geometry or null). */
export function whenModelReady(key) {
  return parsed.get(key) || Promise.resolve(null);
}
