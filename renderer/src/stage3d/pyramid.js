/**
 * Trophy pyramid layout — where retired (full) vessels stack up behind the
 * stage. One layout for every vessel kind: jars and beer glasses build the
 * same champagne-tower triangle, replacing the old 5-spot fanned shelf.
 *
 * Fill order is bottom-up, each row left→right, every row centered on x=0:
 * 1 → [1], 2 → [2], 3 → [2,1] (the seed pyramid), then the base widens
 * sideways ([3,1], [3,2], [3,2,1], …). Complete pyramids get the half-step
 * stagger for free — an upper glass sits over the gap between two below.
 */

export const PYRAMID_MAX_ROWS = 8;

/** Trophies a pyramid of `rows` rows holds: the triangular number. */
export function pyramidCapacity(rows) {
  return (rows * (rows + 1)) / 2;
}

/** Row sizes, bottom-up, for n trophies: smallest base whose triangle fits
 *  them all, lower rows filled first — [2,1] at 3, [3,1] at 4, [3,2] at 5… */
export function pyramidRows(n) {
  let base = 1;
  while (pyramidCapacity(base) < n) base++;
  const rows = [];
  let left = n;
  for (let r = 0; r < base && left > 0; r++) {
    const take = Math.min(left, base - r);
    rows.push(take);
    left -= take;
  }
  return rows;
}

/**
 * Slot positions for n trophies. Returns [{x, y, z, row}] indexed by slot
 * (banking order). `dx`/`dy` are neighbor spacing / row height in world
 * units, `y0` the floor, `z` the pyramid's stage depth.
 *
 * Upper rows anchor to the GAPS of the row below — a glass stands on the
 * rims of its two neighbors, never on the beer of the one under it. An
 * incomplete upper row takes the most central gaps (leaning half a step
 * until the row completes).
 */
export function pyramidSpots(n, { dx, dy, y0, z }) {
  const rows = pyramidRows(n);
  const spots = [];
  let below = [];
  for (let r = 0; r < rows.length; r++) {
    const count = rows[r];
    let xs;
    if (r === 0) {
      const x0 = -((count - 1) * dx) / 2;
      xs = Array.from({ length: count }, (_, i) => x0 + i * dx);
    } else {
      const gaps = [];
      for (let i = 0; i + 1 < below.length; i++) gaps.push((below[i] + below[i + 1]) / 2);
      const start = Math.floor((gaps.length - count) / 2);
      xs = gaps.slice(start, start + count);
    }
    for (const x of xs) spots.push({ x, y: y0 + r * dy, z, row: r });
    below = xs;
  }
  return spots;
}
