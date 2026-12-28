/**
 * Vessels — real-world containers and their derived geometry.
 *
 * Scale anchor: a €2 coin is Ø25.75 mm and renders at world Ø0.21 → MM u/mm.
 * Capacity math (COINS ONLY — notes are a future overflow mechanic):
 * loose-poured coins pack at ~0.55, the euro mix averages ≈0.99 cm³/coin
 * → ≈556 coins per litre; the mix (20% ×5c, 55% ×50c, 25% ×€2) is worth
 * ≈€0.785 per coin → a vessel's goal is what physically fits inside it.
 *
 * These lathe profiles are placeholders for future real 3D models — swapping
 * them means replacing vesselProfile()/the glass build, while the spec's
 * packing fields (rIn, fillBottom/fillTop, mouthR…) keep driving the pour.
 */
import * as THREE from '../vendor/three.module.min.js';
import { mergeGeometries } from '../vendor/BufferGeometryUtils.js';

export const MM = 0.21 / 25.75;
export const COINS_PER_LITER = 556;
export const AVG_COIN_VALUE = 0.785;

// Sorted by capacity: the picker reads as a ladder of about
// 20 / 50 / 100 / 125 / 250 / 500 / 1,000 / 1,500 / 3,000 / 6,000 euros.
// Full means full to the top: the height decides, not the worth of the coins.
export const CONTAINERS = [
  //
  // What makes the jars tell apart: `lid` (LIDS below), `sides` a faceted body,
  // `belly` a rounded one, `clip` the wire of a clip-top jar, `paper` a label.
  // `coinR` larger coins: small ones turn into noise in a big vessel.
  { key: 'caviar', kind: 'jar',    label: 'Caviar jar — 95 ml',  liters: 0.095, bodyD: 76,  bodyH: 50,  neckD: 64, lid: 'flat' },
  // Heap vessels: not transparent, so the money grows over the rim (heap.js).
  // `standIn`: the model has a file of its own (vessel-files/), and until it is here this
  // vessel of the same capacity stands in its place.
  { key: 'tin',    kind: 'heap',   label: 'Tin can — 0.3 L', model: 'tin', change: 'pour' },
  { key: 'mug',    kind: 'mug',    label: 'Beer mug — 0.5 L',    liters: 0.5,   bodyD: 82,  bodyH: 98,  fill: 0.97, handle: true },
  // Holds 100 like the beer mug, which an older app shows in its place.
  { key: 'hat',    kind: 'heap',   label: 'Hat with a feather', model: 'hat', change: 'pour' },
  { key: 'jar05',  kind: 'jar',    label: 'Jar — 0.5 L',         liters: 0.5,   bodyD: 98,  bodyH: 114, neckD: 74, sides: 8 },
  { key: 'guitar-case', kind: 'heap', label: 'Guitar case', model: 'guitar-case', change: 'spill', standIn: 'jar05' },
  { key: 'jar1',   kind: 'jar',    label: 'Jar — 1 L',           liters: 1,     bodyD: 104, bodyH: 166, neckD: 88, lid: 'dome', clip: true },
  { key: 'cauldron', kind: 'heap', label: 'Cauldron', model: 'cauldron', change: 'pour', standIn: 'jar1' },
  { key: 'jar2',   kind: 'jar',    label: 'Jar — 2 L',           liters: 2,     bodyD: 124, bodyH: 218, neckD: 74, lid: 'zinc' },
  { key: 'stage',  kind: 'stage',  label: 'Stage jar — stylized 2 L' },
  { key: 'chest',  kind: 'heap',   label: 'Treasure chest', model: 'chest', change: 'shut', standIn: 'jar2' },
  { key: 'jar3',   kind: 'jar',    label: 'Jar — 3 L',           liters: 3,     bodyD: 190, bodyH: 212, neckD: 112, belly: 0.2, lid: 'button', coinR: 0.118 },
  { key: 'jar5',   kind: 'jar',    label: 'Pickle jar — 5 L',    liters: 5,     bodyD: 182, bodyH: 280, neckD: 146, lid: 'green', paper: 'pickle', coinR: 0.145 },
  { key: 'bucket', kind: 'heap',   label: 'Bucket — 10 L', model: 'bucket', change: 'pour' },
  { key: 'bowl',   kind: 'sphere', label: 'Fishbowl — 20 L',     liters: 20,    bodyD: 340, bodyH: 330, neckD: 180, fill: 0.64, coinR: 0.2 },

  // Drink vessels: they fill with LIQUID, not coins (fillMode), and their
  // visual mesh comes from a real model when `model` names one (models.js;
  // the lathe profile below stays as the fallback and the packing truth).
  // pint-proc is the dev-harness twin that keeps the procedural silhouette
  // for comparing against the modeled glass — the app never offers it.
  { key: 'pint',      kind: 'glass', fillMode: 'liquid', label: 'Beer glass — pint', liters: 0.57, bodyD: 88, bodyH: 150, botD: 60, fill: 0.97, model: 'pint' },
  { key: 'pint-proc', kind: 'glass', fillMode: 'liquid', label: 'Beer glass — pint (procedural)', liters: 0.57, bodyD: 88, bodyH: 150, botD: 60, fill: 0.97 },
];
export const DEFAULT_CONTAINER = 'stage';

export function containerLabel(c) {
  if (c.fillMode === 'liquid') return c.label; // coin math means nothing here
  const L = c.liters || 2;
  return `${c.label} · ~€${Math.round(L * COINS_PER_LITER * AVG_COIN_VALUE).toLocaleString('en')}`;
}

// Derive world-space geometry + packing parameters from real dimensions.
export function containerSpec(c) {
  const spec = shapeSpec(c);
  // The size of the vessel's world, 1 = the hat. Sets that scale with the
  // vessel, the side pyramids and the change of vessels all measure in it.
  spec.k = Math.max(spec.topY / 2.5, spec.R / 0.98);
  if (c.kind === 'heap') spec.k = 1;
  spec.coinR = spec.coinR || 0.105;
  spec.change = c.change || 'slide';
  return spec;
}

// The upper side of the hat's brim, as models-src/hat.py bends it.
function hatBrim(d, a) {
  const t = Math.min(1, Math.max(0, (d - 0.70) / 0.54));
  const wave = 0.105 * Math.sin(2 * a + 0.5) + 0.035 * Math.sin(5 * a) - 0.05 * Math.max(0, Math.sin(a)) ** 2;
  return 0.99 + 0.2 * Math.max(0, d - 0.75) + t * t * (3 - 2 * t) * wave;
}

// Numbers of the models in models-src. The floor lies just under the rim: the front
// of the rim hides everything deeper at the stage's 11° camera, and the first coin
// has to be seen lying on something. `rim`: [radius, height] of a stiff edge, over which
// the coins are poured (changeovers/pour.js); the hat's brim is soft.
// Oblong vessels: `shade` stretches the contact shade. `table` are the places of the coins
// that lie around a full one, all of them on the narrowest table, `outline` its shape from above, for the tests.
//   hinge  [y, z, angle] of a lid that shuts (changeovers/shut.js); 0 is closed
//   chute  the ends of a case, over which its money runs (changeovers/spill.js)
//   aside  [x, z] moves the full copies out and forward, where a long vessel needs the room
//   copy   the size of its own full copy, the part `full` of the model; else a leather bag
const HEAPS = {
  hat: { R: 1.24, footR: 0.66, topY: 1.1, mouthR: 0.62, heap: { floor: 0.875, height: 1.30, open: 0.735, openY: 1.0, r0: 0.60, r1: 1.02, brim: hatBrim } },
  tin: { R: 0.91, footR: 0.88, topY: 1.28, mouthR: 0.58, rim: [0.88, 1.28], heap: { floor: 1.145, height: 1.02, open: 0.80, openY: 1.28, r0: 0.50, r1: 0.86, brim: () => 1.25 } },
  bucket: { R: 1.05, footR: 0.80, topY: 1.24, mouthR: 0.62, rim: [0.99, 1.24], heap: { floor: 1.085, height: 1.12, open: 0.89, openY: 1.24, r0: 0.56, r1: 0.97, brim: () => 1.22 } },
};

HEAPS.chest = {
  R: 1.06, footR: 1.0, shade: [1.02, 0.66], topY: 0.86, mouthR: 0.5, hinge: [0.86, -0.62, 102 * Math.PI / 180],
  copy: { R: 1.20, H: 1.30, stack: 0.80, under: 1.20 },
  outline: [[-1.06, 0.68], [1.06, 0.68], [1.06, -0.66], [-1.06, -0.66]],
  table: [[-1.60, 0.34], [-1.32, 0.48], [-1.54, 0.80], [-1.22, 0.76], [-1.34, 1.03], [-0.86, 0.98], [0.30, 0.94], [0.62, 1.03], [1.02, 0.88], [1.30, 1.02], [1.34, 0.68], [1.62, 0.52]],
  // behind it stands the lid, and no coin may lie in its hinge
  heap: { floor: 0.735, height: 1.06, r0: 0.62, r1: 0.90, sx: 1.17, sz: 0.70,
    // over the rim a coin may reach a little further, but not past the front: the lid presses it down there
    taken: (x, y, z, c) => { const room = y < 0.95 ? c : c * 0.4; return z < -0.50 || z > 0.535 - room || Math.abs(x) > 0.955 - room; } },
};

HEAPS.cauldron = {
  R: 0.97, footR: 0.80, topY: 1.29, mouthR: 0.55, rim: [0.91, 1.28],
  table: [[-1.62, 0.42], [-1.32, 0.62], [-1.27, 0.14], [-1.36, 1.00], [-1.00, 0.86], [-0.64, 1.01], [0.66, 1.00], [0.92, 0.78], [1.18, 1.03], [1.28, 0.20], [1.34, 0.60], [1.62, 0.84]],
  heap: { floor: 1.155, height: 1.04, open: 0.79, openY: 1.27, r0: 0.50, r1: 0.88, brim: () => 1.26 },
};

// Half the width of the guitar case along its length, the neck to the right: OUT in
// models-src/guitar-case.py. It stands turned by YAW.
const YAW = 24 * Math.PI / 180;
const CASE = [[-1.04, 0], [-1.03, 0.20], [-0.97, 0.42], [-0.82, 0.62], [-0.55, 0.74], [-0.28, 0.72], [-0.04, 0.585], [0.12, 0.545], [0.30, 0.565], [0.47, 0.60], [0.64, 0.545], [0.76, 0.40], [0.84, 0.275], [0.98, 0.235], [1.20, 0.235], [1.38, 0.265], [1.52, 0.265], [1.60, 0.20], [1.63, 0]];
function caseHalf(a) {
  const i = CASE.findIndex(([x]) => a <= x);
  if (i < 1) return 0;
  const [p, q] = [CASE[i - 1], CASE[i]];
  return p[1] + (q[1] - p[1]) * (a - p[0]) / (q[0] - p[0]);
}
HEAPS['guitar-case'] = {
  R: 1.30, footR: 1.0, shade: [1.10, 0.80], topY: 0.44, mouthR: 0.5, aside: [0.10, 0.40],
  chute: { left: [1.04, 0.42], right: [1.63, 0.42], yaw: YAW },
  outline: [...CASE, ...CASE.slice(1, -1).reverse().map(([a, w]) => [a, -w])].map(([a, z]) => [a * Math.cos(YAW) + z * Math.sin(YAW), z * Math.cos(YAW) - a * Math.sin(YAW)]),
  table: [[-1.62, 0.66], [-1.30, 0.40], [-1.28, 0.86], [-0.94, 1.02], [1.02, 0.34], [0.34, 0.86], [0.66, 1.00], [0.74, 0.62], [1.06, 0.84], [1.38, 0.62], [1.42, 1.00], [1.74, 0.80]],
  heap: { floor: 0.305, height: 1.06, r0: 0.60, r1: 0.90, sx: 1.0, sz: 0.74, yaw: YAW,
    // the neck begins with a corner: the whole coin has to fit there, not only its middle
    taken: (x, y, z, c) => z < -0.60 || (y < 0.50 && (Math.abs(z) > caseHalf(x) - 0.10 - c * 0.8
      || [-0.9, -0.6, 0.6, 0.9].some((o) => Math.abs(z) + c * Math.sqrt(1 - o * o) > caseHalf(x + o * c) - 0.08))) },
};

function shapeSpec(c) {
  if (c.kind === 'heap') {
    const { heap, ...size } = HEAPS[c.key];
    return {
      key: c.key, kind: 'heap', heap, model: c.model,
      coinR: 0.15, coinH: 0.032, layerStep: 0.031, ...size,
      dropY: heap.floor + heap.height + 0.25,
      fillBottom: heap.floor, fillTop: heap.floor + heap.height,
      rIn: (y) => (y < heap.openY ? heap.open : 9), // an oblong one has no round neck
    };
  }
  if (c.kind === 'stage') {
    // The original stylized look with its loose theatrical packing, scaled so
    // the simulated capacity matches a REAL 2 L jar (≈€485): the unscaled body
    // held €947 — nearly the 3 L jar — which broke the picker's honest ladder.
    const S = 0.84;
    return {
      key: c.key, kind: 'jar', stage: true, liters: 2,
      R: 0.84 * S, wall: 0.06 * S, coinH: 0.032, layerStep: 0.052, density: 0.66,
      wallTop: 2.55 * S, shoulderEnd: 2.90 * S, neckR: 0.554 * S, topY: 3.28 * S,
      fillBottom: 0.16 * S, fillTop: 2.90 * S + 0.06, mouthR: 0.49 * S,
      rIn(y) {
        if (y <= 2.55 * S) return 0.81 * S;
        if (y >= 2.90 * S) return 0.53 * S;
        const k = (y - 2.55 * S) / (0.35 * S), s = k * k * (3 - 2 * k);
        return (0.81 + (0.53 - 0.81) * s) * S;
      },
    };
  }
  const R = (c.bodyD / 2) * MM;
  const H = c.bodyH * MM;
  const wall = Math.max(0.02, Math.min(0.04, R * 0.07));
  const big = (c.coinR || 0.105) / 0.105;
  const spec = {
    key: c.key, kind: c.kind, liters: c.liters, handle: c.handle,
    R, H, wall,
    coinR: c.coinR || 0.105,
    coinH: 0.018 * big,               // real €2 thickness (2.2 mm)
    layerStep: 0.018 * 1.42 * big,    // settled layer pitch incl. tilts
    lid: c.lid, sides: c.sides, clip: c.clip, paper: c.paper,
    density: 0.86,              // coins per layer ≈ (rIn/coinR)² × density
    fillBottom: wall + 0.05,
  };
  if (c.kind === 'jar') {
    const neckR = (c.neckD / 2) * MM;
    const shoulderH = Math.max(0.06, Math.min(H * 0.18, (R * (1 - (c.belly || 0)) - neckR) * 1.2 + 0.04));
    const neckH = Math.max(0.05, Math.min(15 * MM, H * 0.2));
    spec.wallTop = H - shoulderH - neckH;
    spec.shoulderEnd = spec.wallTop + shoulderH;
    spec.neckR = neckR;
    spec.topY = H;
    spec.fillTop = Math.min(spec.shoulderEnd + 0.06, H - 0.06); // up into the neck, under the lid
    spec.mouthR = neckR - wall * 0.8;
    // the body's radius: straight, or rounded with its widest place a little below the middle
    spec.body = (y) => R * (1 - (c.belly || 0) * ((y / spec.wallTop - 0.45) / 0.55) ** 2);
    const flat = c.sides ? Math.cos(Math.PI / c.sides) : 1; // coins fit between the flat faces
    spec.rIn = (y) => {
      if (y <= spec.wallTop) return spec.body(y) * flat - wall;
      const rb = spec.body(spec.wallTop) * flat - wall, rn = neckR - wall * 0.8;
      if (y >= spec.shoulderEnd) return rn;
      const k = (y - spec.wallTop) / (spec.shoulderEnd - spec.wallTop);
      const s = k * k * (3 - 2 * k);
      return rb + (rn - rb) * s;
    };
  } else if (c.kind === 'mug') {
    spec.topY = H;
    spec.fillTop = H * (c.fill || 0.88);
    spec.mouthR = R - wall;
    spec.rIn = () => R - wall;
  } else if (c.kind === 'glass') {
    // Tapered drinking glass: straight cone from foot to rim. The analytic
    // rIn stays authoritative for the liquid even when a modeled mesh stands
    // in visually — the pour must never depend on raycasting a model.
    const rBot = (c.botD / 2) * MM;
    spec.rBot = rBot;
    spec.topY = H;
    spec.fillTop = H * (c.fill || 0.84);
    spec.mouthR = R - wall;
    spec.rIn = (y) => rBot + (R - rBot) * Math.min(1, Math.max(0, y / H)) - wall;
  } else { // sphere fishbowl
    const mouthR = (c.neckD / 2) * MM;
    const cy = R * 0.92;
    spec.cy = cy;
    spec.mouthR = mouthR;
    spec.topY = cy + Math.sqrt(Math.max(0.01, R * R - mouthR * mouthR));
    spec.fillTop = cy + R * (c.fill || 0.5); // he's right: there IS room up top
    spec.rIn = (y) => Math.sqrt(Math.max(0.0004, R * R - (y - cy) * (y - cy))) - wall;
  }
  if (c.fillMode === 'liquid') {
    spec.fillMode = 'liquid';
    spec.model = c.model;
    spec.fillBottom = wall + 0.012; // liquid pools from the floor — no coin clearance
    rebuildLiquidMaps(spec);
  }
  return spec;
}

// pct → surface height honoring VOLUME: a tapered glass holds more per
// centimetre near the rim, so equal money must mean equal volume, not equal
// height. The first drop already covers the floor of the glass. 64-sample cumulative ∫π·rIn(y)² dy, inverted by lerp. Re-run after
// anything replaces spec.rIn (a fitted model profile).
function rebuildLiquidMaps(spec) {
  const N = 64;
  const cum = new Float64Array(N + 1);
  for (let i = 1; i <= N; i++) {
    const y = spec.fillBottom + (spec.fillTop - spec.fillBottom) * ((i - 0.5) / N);
    const r = spec.rIn(y);
    cum[i] = cum[i - 1] + r * r; // π·dy cancels in the normalization
  }
  spec.levelFromPct = (pct) => {
    if (pct <= 0) return spec.fillBottom;
    const t = (Math.min(100, pct) / 100) * cum[N], floor = spec.topY * 0.035;
    let i = 1;
    while (i < N && cum[i] < t) i++;
    const seg = cum[i] - cum[i - 1] || 1;
    const k = (i - 1 + (t - cum[i - 1]) / seg) / N;
    return spec.fillBottom + floor + (spec.fillTop - spec.fillBottom - floor) * k;
  };
  // the bubble shader's analytic bounds: radius lerps r0→r1 over y0→y1
  spec.liquidCone = {
    y0: spec.fillBottom, y1: spec.fillTop,
    r0: spec.rIn(spec.fillBottom), r1: spec.rIn(spec.fillTop),
  };
}

// A modeled vessel's sampled wall profile replaces the analytic taper — the
// liquid, foam and bubbles then hug the REAL glass (a tulip pint's waist is
// nowhere near a straight cone). `profile.rs` is normalized by glass height.
export function applyModelProfile(spec, profile, floorY = null) {
  if (!profile || !profile.rs || !profile.rs.length) return;
  const rs = profile.rs;
  const H = spec.topY;
  spec.rIn = (y) => {
    const t = Math.min(0.999, Math.max(0, y / H)) * rs.length;
    const i = Math.min(rs.length - 1, Math.floor(t));
    const j = Math.min(rs.length - 1, i + 1);
    const k = t - i;
    return Math.max(0.02, (rs[i] + (rs[j] - rs[i]) * k) * H - 0.004);
  };
  // the modeled liquid floor beats the analytic wall guess — a real glass
  // has a thick base, and a pour that starts below it prints into the glass
  if (Number.isFinite(floorY)) {
    spec.fillBottom = Math.max(spec.fillBottom, floorY + 0.004);
  }
  spec.mouthR = spec.rIn(spec.fillTop);
  rebuildLiquidMaps(spec);
}

// Lids: outline from the top, [part of the radius, part of the height]. On a full
// vessel only the money may be gold.
const SCREW = [[0, 1], [0.86, 1], [0.95, 0.93], [1, 0.76], [1, 0.2], [1.02, 0.12], [1.02, 0], [0.9, 0]];
const LIDS = {
  red: { color: 0x9a2a2c, line: SCREW },
  green: { color: 0x2c6a48, line: SCREW },
  flat: { color: 0x24466e, line: SCREW, tall: 0.8 },
  zinc: { color: 0x9aa4ad, metal: 0.7, line: [[0, 0.9], [0.72, 0.9], [0.76, 1], [0.93, 1], [1, 0.86], [1, 0.62], [1.04, 0.56], [1, 0.5], [1, 0.12], [1.05, 0.06], [1.05, 0], [0.9, 0]], tall: 1.25 },
  dome: { color: 0x465c62, shiny: true, line: [[0, 1], [0.4, 0.98], [0.66, 0.86], [0.84, 0.6], [0.92, 0.36], [1.03, 0.34], [1.03, 0.06], [0.9, 0]], tall: 1.1 },
  button: { color: 0x625b4f, line: [[0, 1], [0.2, 1], [0.27, 0.93], [0.27, 0.72], [0.18, 0.6], [0.18, 0.5], [0.8, 0.42], [1, 0.3], [1.02, 0.05], [0.9, 0]], tall: 1.7 },
};

/** The lid that closes a full vessel: { r, h, y, color, line … }. null for a glass of beer. */
export function lidShape(spec) {
  if (spec.fillMode === 'liquid' || spec.kind === 'heap') return null;
  const look = LIDS[spec.lid || 'red'];
  const r = spec.kind === 'jar' ? spec.neckR * 1.15
    : spec.kind === 'sphere' ? spec.mouthR * 1.02 : spec.R * 1.07;
  const h = Math.max(0.05, Math.min(0.13, r * 0.26)) * (look.tall || 1);
  return { ...look, r, h, y: spec.topY - h * (look.line === SCREW ? 0.62 : 0.3) };
}

/** Turns a round body into one with flat faces; the shoulder leads back to a round neck. */
export function facet(geo, spec) {
  const p = geo.attributes.position, step = (Math.PI * 2) / spec.sides;
  for (let i = 0; i < p.count; i++) {
    const x = p.getX(i), y = p.getY(i), z = p.getZ(i);
    const a = Math.atan2(z, x), off = a - Math.round(a / step) * step;
    const up = Math.min(1, Math.max(0, (y - spec.wallTop) / (spec.shoulderEnd - spec.wallTop)));
    const k = 1 + (Math.cos(step / 2) / Math.cos(off) - 1) * (1 - up);
    p.setXYZ(i, x * k, y, z * k);
  }
  geo.computeVertexNormals();
  // the first and the last column are the same place
  const n = geo.attributes.normal, rows = geo.parameters.points.length, last = geo.parameters.segments * rows;
  for (let j = 0; j < rows; j++) {
    const v = [0, 1, 2].map((c) => n.getComponent(j, c) + n.getComponent(last + j, c)), l = Math.hypot(...v) || 1;
    for (let c = 0; c < 3; c++) { n.setComponent(j, c, v[c] / l); n.setComponent(last + j, c, v[c] / l); }
  }
  return geo;
}

/** The wire and the rubber ring of a clip-top jar → { wire, rubber } */
export function clipParts(spec, small = false) {
  const { neckR, topY, shoulderEnd } = spec, r = neckR * 1.05, w = neckR * 0.035, y0 = (shoulderEnd + topY) / 2 - 0.02;
  const ring = new THREE.TorusGeometry(r, w, small ? 3 : 6, small ? 16 : 40).rotateX(Math.PI / 2).translate(0, y0, 0);
  const V = (x, y, z) => new THREE.Vector3(x, y, z), d = neckR * 0.22, out = [ring];
  const line = (pts) => out.push(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts, false, 'catmullrom', 0.2), small ? 8 : 20, w, small ? 3 : 6));
  // the clasp hangs at the right, the hinge stands at the left
  line([V(r, y0, d), V(r * 1.16, y0 - neckR * 0.12, d), V(r * 1.2, y0 - neckR * 0.42, d * 0.8), V(r * 1.2, y0 - neckR * 0.42, -d * 0.8), V(r * 1.16, y0 - neckR * 0.12, -d), V(r, y0, -d)]);
  line([V(-r, y0, d), V(-r * 1.12, y0 + neckR * 0.12, d), V(-r * 1.12, y0 + neckR * 0.12, -d), V(-r, y0, -d)]);
  // on a full copy it shows as a red line under the closed lid
  const rubber = new THREE.TorusGeometry(neckR * (small ? 1.13 : 1.06), neckR * (small ? 0.1 : 0.05), small ? 4 : 8, small ? 16 : 40).rotateX(Math.PI / 2).translate(0, topY - neckR * (small ? 0.1 : 0.02), 0);
  return { wire: mergeGeometries(out.map((g) => g.toNonIndexed())), rubber };
}

// Lathe profile for a container spec — the glass silhouette.
// `small` is for the full copies at the sides.
export function vesselProfile(spec, small = false) {
  const pts = [];
  const P = (r, y) => pts.push(new THREE.Vector2(Math.max(0.001, r), y));
  if (spec.kind === 'jar') {
    const { R, wallTop, shoulderEnd, neckR, topY } = spec;
    const rimH = Math.min(0.05, (topY - shoulderEnd) * 0.45);
    const body = spec.body || (() => R), foot = body(0), top = body(wallTop), low = Math.min(R * 0.2, wallTop * 0.4);
    P(0.001, 0); P(foot * 0.8, 0); P(foot * 0.95, low * 0.3); P(body(low), low);
    if (body(low) !== top) for (let i = 1, n = small ? 5 : 12; i < n; i++) { const y = low + (wallTop - low) * (i / n); P(body(y), y); }
    P(top, wallTop);
    P(top * 0.96, wallTop + (shoulderEnd - wallTop) * 0.4);
    P((top + neckR) * 0.5, wallTop + (shoulderEnd - wallTop) * 0.8);
    P(neckR * 1.02, shoulderEnd);
    P(neckR, shoulderEnd + 0.01);
    P(neckR, topY - rimH);
    P(neckR * 1.09, topY - rimH * 0.6);
    P(neckR * 1.09, topY - rimH * 0.15);
    P(neckR, topY);
    P(neckR * 0.88, topY);
  } else if (spec.kind === 'mug') {
    const { R, topY } = spec;
    P(0.001, 0); P(R * 0.85, 0); P(R, R * 0.15);
    P(R, topY - 0.02); P(R * 1.04, topY - 0.01); P(R * 1.04, topY); P(R * 0.9, topY);
  } else if (spec.kind === 'glass') {
    // procedural pint: thick foot, straight tapered wall, thin rim — the
    // fallback silhouette when the vessel's model is absent or fails to parse
    const { R, rBot, topY } = spec;
    P(0.001, 0); P(rBot * 0.94, 0); P(rBot * 1.04, 0.02); P(rBot, 0.055);
    P(R, topY - 0.02); P(R * 1.015, topY - 0.008); P(R * 1.015, topY); P(R * 0.95, topY);
  } else { // sphere fishbowl
    const { R, cy, mouthR, topY } = spec;
    const a0 = Math.asin(Math.max(-1, (0 - cy) / R));
    const a1 = Math.asin(Math.min(1, (topY - cy) / R));
    P(0.001, 0);
    const n = small ? 11 : 22;
    for (let i = 0; i <= n; i++) {
      const a = a0 + (a1 - a0) * (i / n);
      P(Math.cos(a) * R, cy + Math.sin(a) * R);
    }
    P(mouthR * 0.9, topY);
  }
  return pts;
}
