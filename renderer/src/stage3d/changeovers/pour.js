/** A heap vessel (hat, tin, bucket, cauldron) lifts, tips and pours its coins into a leather bag; the bag hops aside. */
import { ease, lerp } from './ease.js';

const TIP = 1.95;            // how far the vessel tips, in radians
const HAT_BAG = { x: 1.74, z: 0.42, scale: 0.98 };
const LIP = { x: -0.2, y: 1.06 };   // where a stiff rim hangs: from the middle of the bag, and over the table

/** The open bag stands at BAG and bulges a little while it fills. open, fill = 0..1 */
export function swell({ k, bag, spot }, BAG, open, fill) {
  bag.position.set(spot.side * BAG.x * k, -0.01, BAG.z * k);
  bag.scale.set((BAG.scale * open + 0.05 * fill) * k, BAG.scale * open * k, (BAG.scale * open + 0.05 * fill) * k);
}

/** Closed now, it hops from BAG to its place, h = 0..1 */
export function hop({ k, spot, copy }, BAG, h) {
  copy.put(lerp(spot.side * BAG.x * k, spot.x, h), lerp(-0.01, spot.y, h) + Math.sin(h * Math.PI) * 0.45 * k,
    lerp(BAG.z * k, spot.z, h), lerp(BAG.scale * k, spot.scale, h), spot.turn * h);
}

export function pour(ctx) {
  const { k, rim, live, bag, money, stream, spot } = ctx;
  // A stiff vessel is held higher, right over its bag, and pours over the lowest point of its rim.
  const BAG = rim ? { x: rim[0] + 0.62, z: 0.42, scale: 0.84 } : HAT_BAG;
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
      const lift = ease(0.4, rim ? 0.8 : 0.9, t) * (1 - ease(rim ? 2.0 : 1.9, rim ? 2.45 : 2.4, t));
      const tip = ease(0.55, rim ? 1.0 : 1.1, t) * (1 - ease(rim ? 1.72 : 1.8, rim ? 2.2 : 2.3, t));
      // on the right it first turns around, so the feather or the lid stays up and out of the way
      const spin = side > 0 ? Math.PI * ease(0.4, 0.85, t) * (1 - ease(1.95, 2.45, t)) : 0;
      // a stiff vessel goes on tipping while it empties
      const lean = rim ? (1.5 + 0.3 * ease(1.0, 1.6, t)) * tip : TIP * tip;
      live.rotation.set(0, spin, -side * lean, 'ZYX');
      if (rim) {
        // the lowest point of the rim, seen from the middle of the foot, stays where it is
        const lx = rim[0] * Math.cos(lean) + rim[1] * Math.sin(lean), ly = rim[1] * Math.cos(lean) - rim[0] * Math.sin(lean);
        live.position.set(side * lerp(0, BAG.x + LIP.x - lx, tip) * lift * k, lerp(1.0, LIP.y - ly, tip) * lift * k, BAG.z * tip * lift * k);
      } else live.position.set(side * (0.12 * lift - 0.50 * tip) * k, (1.02 * lift + 0.62 * tip) * k, 0.24 * tip * k);

      bag.visible = t > 0.4 && t < 2.25;
      swell(ctx, BAG, ease(0.4, 0.62, t), ease(0.9, 1.7, t));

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
          if (rim) {                    // down the open side, over the rim, into the bag
            const slide = Math.min(1, f / 0.6), fall = Math.max(0, f - 0.6) / 0.4;
            const h = (0.2 + ((i * 29) % 17) / 13) * rim[0] * (1 - slide * slide);
            stream.at(i, side * (BAG.x + LIP.x + 0.07 + h * Math.tan(lean - Math.PI / 2) + 0.12 * fall + d * 0.7) * k,
              on ? (LIP.y + 0.03 + h - 0.5 * fall * fall + d) * k : -99, (BAG.z + e * lerp(4, 1.4, f)) * k);
            continue;
          }
          stream.at(i, side * (lerp(0.66, BAG.x, Math.pow(f, 0.8)) + d) * k, on ? (lerp(1.98, 0.55, f * f) + d) * k : -99, (lerp(0.32, BAG.z, f) + e) * k);
        }
      } else stream.show(0);

      if (t >= 2.25) hop(ctx, BAG, ease(2.25, 2.6, t));
      return { arrived: t >= 2.45, done: t >= 2.6 };
    },
    cancel: rest,
  };
}
