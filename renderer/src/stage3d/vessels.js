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

export const MM = 0.21 / 25.75;
export const COINS_PER_LITER = 556;
export const AVG_COIN_VALUE = 0.785;

// Sorted by capacity: the picker reads as a ladder of about
// 20 / 50 / 100 / 125 / 250 / 500 / 1,000 / 1,500 / 3,000 / 6,000 euros.
// Full means full to the top: the height decides, not the worth of the coins.
export const CONTAINERS = [
  { key: 'caviar', kind: 'jar',    label: 'Caviar jar — 95 ml',  liters: 0.095, bodyD: 71,  bodyH: 52,  neckD: 56 },
  { key: 'tin',    kind: 'mug',    label: 'Tin can — 0.3 L',     liters: 0.3,   bodyD: 78,  bodyH: 84,  fill: 0.92 },
  { key: 'mug',    kind: 'mug',    label: 'Beer mug — 0.5 L',    liters: 0.5,   bodyD: 82,  bodyH: 98,  fill: 0.97, handle: true },
  // A heap vessel: not transparent, so the money grows over the rim (heap.js).
  // Holds 100 like the beer mug, which an older app shows in its place.
  { key: 'hat',    kind: 'heap',   label: 'Hat with a feather', model: 'hat', change: 'pour' },
  { key: 'jar05',  kind: 'jar',    label: 'Jar — 0.5 L',         liters: 0.5,   bodyD: 86,  bodyH: 130, neckD: 66 },
  { key: 'jar1',   kind: 'jar',    label: 'Jar — 1 L',           liters: 1,     bodyD: 106, bodyH: 166, neckD: 76 },
  { key: 'jar2',   kind: 'jar',    label: 'Jar — 2 L',           liters: 2,     bodyD: 122, bodyH: 214, neckD: 82 },
  { key: 'stage',  kind: 'stage',  label: 'Stage jar — stylized 2 L' },
  { key: 'jar3',   kind: 'jar',    label: 'Jar — 3 L',           liters: 3,     bodyD: 153, bodyH: 242, neckD: 84 },
  { key: 'jar5',   kind: 'jar',    label: 'Pickle jar — 5 L',    liters: 5,     bodyD: 170, bodyH: 290, neckD: 110 },
  { key: 'bucket', kind: 'bucket', label: 'Bucket — 10 L',       liters: 10,    bodyD: 260, bodyH: 230, botD: 220, fill: 0.96 },
  { key: 'bowl',   kind: 'sphere', label: 'Fishbowl — 20 L',     liters: 20,    bodyD: 340, bodyH: 330, neckD: 180, fill: 0.64 },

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

function shapeSpec(c) {
  if (c.kind === 'heap') {
    // Numbers of models-src/hat.py. The lining is a shallow floor just under
    // the rim: the front of the brim hides everything deeper at the stage's 11°
    // camera, and the first coin has to be seen lying on something.
    const heap = { floor: 0.875, height: 1.30, open: 0.735, openY: 1.0, r0: 0.60, r1: 1.02, brim: hatBrim };
    return {
      key: c.key, kind: 'heap', heap, model: c.model,
      R: 1.24, footR: 0.66, coinR: 0.15, coinH: 0.032, layerStep: 0.031,
      topY: 1.1, mouthR: 0.62, dropY: heap.floor + heap.height + 0.25,
      fillBottom: heap.floor, fillTop: heap.floor + heap.height,
      rIn: (y) => (y < heap.openY ? heap.open : 9),
      centerY: 1.155, camSpan: 3.3,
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
      centerY: 1.66 * S, camSpan: 3.95 * S + 0.35,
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
  const spec = {
    key: c.key, kind: c.kind, liters: c.liters, handle: c.handle,
    R, H, wall,
    coinH: 0.018,               // real €2 thickness (2.2 mm)
    layerStep: 0.018 * 1.42,    // settled layer pitch incl. tilts
    density: 0.86,              // coins per layer ≈ (rIn/coinR)² × density
    fillBottom: wall + 0.05,
  };
  if (c.kind === 'jar') {
    const neckR = (c.neckD / 2) * MM;
    const shoulderH = Math.max(0.06, Math.min(H * 0.18, (R - neckR) * 1.2 + 0.04));
    const neckH = Math.max(0.05, Math.min(15 * MM, H * 0.2));
    spec.wallTop = H - shoulderH - neckH;
    spec.shoulderEnd = spec.wallTop + shoulderH;
    spec.neckR = neckR;
    spec.topY = H;
    spec.fillTop = Math.min(spec.shoulderEnd + 0.06, H - 0.06); // up into the neck, under the lid
    spec.mouthR = neckR - wall * 0.8;
    spec.rIn = (y) => {
      const rb = R - wall, rn = neckR - wall * 0.8;
      if (y <= spec.wallTop) return rb;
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
  } else if (c.kind === 'bucket') {
    const rBot = (c.botD / 2) * MM;
    spec.rBot = rBot;
    spec.topY = H;
    spec.fillTop = H * (c.fill || 0.9);
    spec.mouthR = R - wall;
    spec.rIn = (y) => rBot + (R - rBot) * Math.min(1, Math.max(0, y / H)) - wall;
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
  spec.centerY = spec.topY * 0.5;
  spec.camSpan = spec.topY + 1.1;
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

/** The lid that closes a full vessel: { r, h, y }. null for a glass of beer. */
export function lidShape(spec) {
  if (spec.fillMode === 'liquid' || spec.kind === 'heap') return null;
  const r = spec.kind === 'jar' ? spec.neckR * 1.15
    : spec.kind === 'sphere' ? spec.mouthR * 1.02 : spec.R * 1.07;
  const h = Math.max(0.05, Math.min(0.13, r * 0.26));
  return { r, h, y: spec.topY - h * 0.62 };
}

// Lathe profile for a container spec — the glass silhouette.
// `small` is for the full copies at the sides.
export function vesselProfile(spec, small = false) {
  const pts = [];
  const P = (r, y) => pts.push(new THREE.Vector2(Math.max(0.001, r), y));
  if (spec.kind === 'jar') {
    const { R, wallTop, shoulderEnd, neckR, topY } = spec;
    const rimH = Math.min(0.05, (topY - shoulderEnd) * 0.45);
    P(0.001, 0); P(R * 0.8, 0); P(R * 0.95, R * 0.06); P(R, R * 0.2);
    P(R, wallTop);
    P(R * 0.96, wallTop + (shoulderEnd - wallTop) * 0.4);
    P((R + neckR) * 0.5, wallTop + (shoulderEnd - wallTop) * 0.8);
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
  } else if (spec.kind === 'bucket') {
    const { R, rBot, topY } = spec;
    P(0.001, 0); P(rBot * 0.9, 0); P(rBot, 0.04);
    P(R, topY - 0.03);
    P(R * 1.06, topY - 0.015); P(R * 1.06, topY); P(R * 0.93, topY);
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
