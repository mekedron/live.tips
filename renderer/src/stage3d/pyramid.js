/**
 * Where the full vessels stand: two small pyramids, left and right of the
 * current one, on the same table and slightly further back. Nothing ever
 * stands behind the vessel, so its level can be read through clear glass.
 *
 * They fill in turn: left, right, left. A full vessel keeps its place once it
 * stands: slot i is a pure function of i, never of the number of vessels.
 */

// [steps outwards, row] of a slot within one side
const PLACES = [[0, 0], [1, 0], [0.5, 1], [2, 0], [1.5, 1], [1, 2]];
// Open glasses do not stand on each other: two rows, the one at the back first
const FLAT = [[0, 0], [1, 0], [0.5, 1], [2, 0], [1.5, 1], [2.5, 1]];

/** Full vessels that fit on one side. */
export const SIDE_CAPACITY = { wide: 6, narrow: 3 };

/**
 * 'narrow' or 'wide', from the free width over the height of the stage (the QR
 * panel does not count as free). The gap between the two limits keeps the
 * stage from flipping back and forth while the artist drags the panel.
 */
export function shelfClass(ratio, current) {
  if (current === 'wide') return ratio < 0.90 ? 'narrow' : 'wide';
  if (current === 'narrow') return ratio > 1.00 ? 'wide' : 'narrow';
  return ratio < 0.95 ? 'narrow' : 'wide';
}

/**
 * The layout for one vessel. `copy` is the full copy at its natural size:
 * { R, H, stack } with `stack` = how much of its height the next row climbs,
 * 0 for open glasses, whose next row stands in front.
 */
export function shelfLayout(cls, spec, copy) {
  const k = spec.k, wide = cls === 'wide';
  const scale = Math.min((wide ? 0.78 : 0.58) * k / copy.H, (wide ? 0.29 : 0.215) * k / copy.R);
  const r = copy.R * scale;
  const step = r * 2 + 0.03 * k;
  const [out, forward] = spec.aside || [0, 0];
  const x0 = Math.max((wide ? 1.55 : 1.34) * k, spec.R * (copy.under || 1) + r + 0.1 * k) + (wide ? out * k : 0);
  const rise = copy.H * scale * copy.stack;
  const perSide = SIDE_CAPACITY[cls], flat = !copy.stack;
  const zBack = (flat ? -0.78 : -0.55) * k + forward * k, deep = r * 1.9;
  return {
    cls, scale, r, step, x0, perSide,
    capacity: perSide * 2,
    halfWidth: x0 + step * (wide ? (flat ? 2.5 : 2) : 1) + r,
    z: zBack, flat,
    spot(i) {
      const side = i % 2 ? 1 : -1;
      const [out, row] = (flat ? FLAT : PLACES)[Math.min(i >> 1, perSide - 1) % PLACES.length];
      return {
        x: side * (x0 + out * step), y: -0.02 + row * rise, z: this.z + (flat ? row * deep : -row * 0.02 * k),
        lane: zBack + deep + r * 2.1, near: step * 0.7, // the way in front of the rows, and where to turn in
        side, row, turn: Math.sin(i * 2.4) * 0.22,
      };
    },
  };
}
