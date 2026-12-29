/**
 * Glasses on a bar: the full one is pushed along the counter to the others, an empty
 * one comes gliding in from the other side. Nothing leaves the counter.
 *
 * The row at the side stands further back, so everything moves on a lane in front of
 * it and turns in at its own place.
 */
import { ease, lerp } from './ease.js';

/**
 * Where a glass is on its way, p = 0 … 1. `from` { x, z, scale }, `spot` its place.
 * With `from.clear` it goes around the glass in the middle and stays that far from it.
 */
export function lanePlace(spot, k, from, p) {
  const s = spot.side;
  let x = lerp(from.x, spot.x, p);
  const lane = spot.lane, left = Math.abs(spot.x - x), way = Math.abs(spot.x - from.x) || 1;
  const out = ease(0, 0.4, p), home = 1 - ease(0, Math.min(way * 0.5, spot.near), left);
  const z = lerp(lerp(from.z, lane, out), spot.z, home);
  if (from.clear && Math.abs(z) < from.clear) x = s * Math.max(Math.abs(x), Math.sqrt(from.clear ** 2 - z ** 2));
  return { x, z, scale: lerp(from.scale, spot.scale, ease(0, 0.82, p)), lean: s * Math.sin(Math.PI * p) };
}

export function push(ctx) {
  const { k, live, next, money, spot, copy } = ctx;
  const side = spot.side;
  const rest = () => {
    live.position.set(0, 0, 0);
    live.rotation.set(0, 0, 0);
    live.scale.setScalar(1);
    live.visible = true;
    next.visible = false;
    next.position.set(0, 0, 0);
    next.rotation.set(0, 0, 0);
    ctx.glow(0);
    ctx.shade.spot(1); ctx.shade.under(0, 0, 0, 1, 0); ctx.shade.under(1, 0, 0, 1, 0);
    money.level(0);
  };
  let home = false;
  return {
    update(t) {
      if (home) return { arrived: true, done: true };
      ctx.glow(0.9 * ease(0, 0.2, t) * (1 - ease(0.4, 0.8, t)));
      if (t >= 1.75) {
        home = true; rest();
        copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn);
        return { arrived: true, done: true };
      }
      // a short push, then a long glide
      const f = Math.min(1, Math.max(0, (t - 0.5) / 0.95)), p = f < 0.25 ? f * f * 2.2857 : 1 - (1 - f) ** 2 * 1.5238;
      const a = lanePlace(spot, k, { x: 0, z: 0, scale: 1 }, p);
      live.position.set(a.x, spot.y * p, a.z);
      live.scale.setScalar(a.scale);
      live.rotation.set(0, spot.turn * p, -0.05 * a.lean * (1 - p));
      if (f >= 1) { live.visible = false; copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn); }

      const g = Math.min(1, Math.max(0, (t - 0.72) / 0.98)), q = 1 - (1 - g) ** 3;
      next.visible = t > 0.72;
      next.position.set(-side * 4.9 * k * (1 - q), 0, 0.55 * k * (1 - ease(0.72, 1, q)));
      // each glass takes its shadow along; the spot in the middle fades out and in again
      const off = ease(0.32, 0.5, t), back = ease(1.52, 1.74, t);
      ctx.shade.under(0, a.x, a.z, a.scale, f < 1 ? off * lerp(1, 0.75, p) : 0);
      ctx.shade.under(1, next.position.x, next.position.z, 1, next.visible ? 1 - back : 0);
      ctx.shade.spot(Math.max(1 - off, back));
      next.rotation.z = -side * 0.04 * Math.sin(Math.PI * g) * (1 - g);
      return { arrived: false, done: f >= 1 };
    },
    cancel: rest,
  };
}
