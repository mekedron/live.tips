/**
 * An open case is too long to be turned over: it lifts, turns straight and tilts, and its
 * money runs out over one end into the leather bag. Its lid stays behind it all the time.
 */
import { ease, lerp } from './ease.js';
import { hop, swell } from './pour.js';

const BAG = { x: 1.76, z: 0.46, scale: 0.72 };
const LIP = { x: 1.58, y: 0.93 };     // where the end hangs while it pours

export function spill(ctx) {
  const { k, chute, live, bag, money, stream, spot } = ctx;
  const side = spot.side;    // -1 pours to the left, over the round end; 1 to the right, along the neck
  const [end, rim] = side < 0 ? chute.left : chute.right;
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
      // it turns only while it is above the bag: on the table the end would sweep through it
      const lift = ease(0.4, 0.78, t) * (1 - ease(2.06, 2.45, t));
      const spin = ease(0.55, 0.85, t) * (1 - ease(1.85, 2.12, t));
      const tip = ease(0.62, 1.0, t) * (1 - ease(1.72, 2.12, t));
      const lean = (0.60 + 0.14 * ease(1.0, 1.5, t)) * tip, c = Math.cos(lean), s = Math.sin(lean);
      live.rotation.set(0, -chute.yaw * spin, -side * lean, 'ZYX');
      // half tilted, its long underside would touch the bag: a little higher there
      const px = lerp(0, LIP.x - (end * c + rim * s), tip) * lift, py = (lerp(1.0, LIP.y - (rim * c - end * s), tip) + 0.14 * Math.sin(Math.PI * tip)) * lift, pz = BAG.z * spin * lift;
      live.position.set(side * px * k, py * k, pz * k);

      swell(ctx, BAG, ease(0.5, 0.72, t), ease(0.95, 1.6, t));
      bag.visible = t > 0.5 && t < 2.25;

      money.level(1 - ease(0.82, 1.55, t));
      if (t > 0.84 && t < 1.95) {
        const n = 46;
        stream.show(n);
        for (let i = 0; i < n; i++) {
          const f = (i / n + t * 1.7) % 1, born = t - f / 1.7;
          const on = born > 0.80 && born < 1.45;
          const e = (((i * 53) % 13) / 6 - 1) * 0.07, glide = Math.min(1, f / 0.55), fall = Math.max(0, f - 0.55) / 0.45;
          // along the floor of the case and over its end, then down
          const a = lerp(end * (0.15 + ((i * 29) % 17) / 28), end + 0.05, glide * glide);
          const h = lerp(rim - 0.06 + 0.10 * (((i * 37) % 11) / 10), rim + 0.09, ease(0.55, 1, glide));
          stream.at(i, side * (px + a * c + h * s + 0.10 * fall) * k,
            on ? (py + h * c - a * s - 0.62 * fall * fall) * k : -99, (pz + e) * k);
        }
      } else stream.show(0);

      if (t >= 2.25) hop(ctx, BAG, ease(2.25, 2.6, t));
      return { arrived: t >= 2.45, done: t >= 2.6 };
    },
    cancel: rest,
  };
}
