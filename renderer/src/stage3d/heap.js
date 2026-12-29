/**
 * The heap: how a vessel that is not transparent shows its level. Coins start
 * on a floor just under the rim and grow into a round cone above it.
 *
 * Each coin gets the smallest level at which it lies inside the heap, and the
 * pile is poured in that order. So the heap keeps its shape at every level and
 * no coin ever has to move. (Pouring by height would give a flat top.)
 */
const smooth = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };

/** Height of the heap over its floor at distance d from the middle; m = level 0..1. */
export function heapHeight(h, m, d) {
  const foot = h.r0 + (h.r1 - h.r0) * m ** 0.9;
  return h.height * (0.09 + 0.91 * m ** 1.4) * Math.max(0, 1 - Math.pow(d / foot, 2.1)) ** 0.85;
}

/**
 * Places for the coins of a full heap, in pouring order.
 * h = spec.heap: { floor, height, open, openY, r0, r1, brim(d, dir) → its height }
 * An oblong heap has { sx, sz, yaw, taken(x, y, z, coinR) } instead of open and brim: it is
 * stretched along its own axes, turned by yaw, and `taken` says where the vessel itself is.
 * Only the shape is stretched, the coins keep their round rings, or gaps would open.
 * → [{ x, y, z, lean, dir, d }]; `lean` tips a coin outwards along the slope.
 */
export function heapPlaces(h, coinR, coinH, rng) {
  const out = [], yaw = h.yaw || 0, cy = Math.cos(yaw), sy = Math.sin(yaw);
  for (let s = 0; s < h.height; s += coinH * 1.3) {
    for (let a = 0; a < h.r1 * Math.max(1, h.sx || 1) + 0.02; a += coinR * 1.74) {
      const n = a < 0.05 ? 1 : Math.floor((Math.PI * 2 * a) / (coinR * 1.95));
      const phase = rng() * Math.PI * 2;
      for (let i = 0; i < n; i++) {
        const dir = phase + (i / n) * Math.PI * 2 + (rng() - 0.5) * 0.2;
        const d = Math.max(0, a + (rng() - 0.5) * 0.07);
        const y = h.floor + s, x = Math.cos(dir) * d, z = Math.sin(dir) * d;
        if (h.taken ? h.taken(x, y, z, coinR) : d > h.open - coinR && y < h.brim(d, dir) + 0.10) continue; // that is the vessel itself
        const reach = h.sx ? Math.hypot(x / h.sx, z / h.sz) : d;
        let m = 0.004;
        while (m <= 1 && s > heapHeight(h, m, reach)) m += 0.008;
        if (m > 1) continue;
        out.push({ x: x * cy + z * sy, y, z: z * cy - x * sy, dir: dir - yaw, d, lean: 0.2 + 0.4 * smooth(0, 0.8, d), rank: m + rng() * 0.012 });
      }
    }
  }
  return out.sort((p, q) => p.rank - q.rank);
}
