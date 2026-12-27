/** A heap vessel (hat, tin, bucket) lifts, tips and pours its coins into a leather bag; the bag hops aside. */
import { ease, lerp } from './ease.js';

const TIP = 1.95;            // how far the vessel tips, in radians
const BAG = { x: 1.74, z: 0.42, scale: 0.98 };

export function pour(ctx) {
  const { k, live, bag, money, stream, spot, copy } = ctx;
  const side = spot.side;    // -1 pours to the left, 1 to the right
  const rest = () => {
    live.position.set(0, 0, 0);
    live.rotation.set(0, 0, 0);
    bag.visible = false;
    stream.show(0);
    ctx.glow(0);
    money.level(0);
  };
  return {
    update(t) {
      ctx.glow(ease(0, 0.2, t) * (1 - ease(0.4, 0.9, t)));
      const lift = ease(0.4, 0.9, t) * (1 - ease(1.9, 2.4, t));
      const tip = ease(0.55, 1.1, t) * (1 - ease(1.8, 2.3, t));
      // on the right it first turns around, so the feather or the lid stays up and out of the way
      const spin = side > 0 ? Math.PI * ease(0.4, 0.85, t) * (1 - ease(1.95, 2.45, t)) : 0;
      live.rotation.set(0, spin, -side * TIP * tip, 'ZYX');
      live.position.set(side * (0.12 * lift - 0.50 * tip) * k, (1.02 * lift + 0.62 * tip) * k, 0.24 * tip * k);

      const open = ease(0.4, 0.62, t);
      bag.visible = t > 0.4 && t < 2.25;
      bag.position.set(side * BAG.x * k, -0.01, BAG.z * k);
      // it bulges a little while it fills
      const fill = ease(0.9, 1.7, t);
      bag.scale.set((BAG.scale * open + 0.05 * fill) * k, BAG.scale * open * k, (BAG.scale * open + 0.05 * fill) * k);

      // an avalanche: slow at first, then all at once
      money.level(1 - ease(0.82, 1.62, t));
      if (t > 0.84 && t < 1.88) {
        const n = 46;
        stream.show(n);
        for (let i = 0; i < n; i++) {
          const f = (i / n + t * 1.7) % 1;
          const born = t - f / 1.7;     // only coins that left while it was pouring
          const on = born > 0.80 && born < 1.62;
          const d = ((i * 37) % 11 - 5) * 0.019, e = ((i * 53) % 13 - 6) * 0.02;
          stream.at(i, side * (lerp(0.66, BAG.x, Math.pow(f, 0.8)) + d) * k, on ? (lerp(1.98, 0.55, f * f) + d) * k : -99, (lerp(0.32, BAG.z, f) + e) * k);
        }
      } else stream.show(0);

      if (t >= 2.25) {                  // closed now: it hops to its place
        const h = ease(2.25, 2.6, t);
        copy.put(lerp(side * BAG.x * k, spot.x, h), lerp(-0.01, spot.y, h) + Math.sin(h * Math.PI) * 0.45 * k,
          lerp(BAG.z * k, spot.z, h), lerp(BAG.scale * k, spot.scale, h), spot.turn * h);
      }
      return { arrived: t >= 2.45, done: t >= 2.6 };
    },
    cancel: rest,
  };
}
