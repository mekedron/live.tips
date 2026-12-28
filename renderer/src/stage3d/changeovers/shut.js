/** The lid of a chest falls shut over the money; the closed chest slides aside like a jar, the next one comes down open. */
import { ease, lerp } from './ease.js';

const TOUCH = 0.70;          // the lid lies on the heap from here on, in radians left open
const FLAT = 0.24;           // so much of the heap's height fits under the closed lid

export function shut(ctx) {
  const { k, live, next, money, spot, copy, hinge, press } = ctx;
  const rest = () => {
    live.position.set(0, 0, 0);
    live.rotation.set(0, 0, 0);
    live.scale.setScalar(1);
    live.visible = true;
    next.visible = false;
    next.position.set(0, 0, 0);
    hinge(0);
    press(1);
    ctx.glow(0);
    money.level(0);
  };
  let home = false;
  return {
    update(t) {
      if (home) return { arrived: true, done: true };
      ctx.glow(0.9 * ease(0, 0.2, t) * (1 - ease(0.35, 0.7, t)));
      if (t >= 2.15) {
        home = true; rest();
        copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn);
        return { arrived: true, done: true };
      }
      // it falls, slowly at first, and gives a little when it lands
      const fall = Math.min(1, Math.max(0, (t - 0.35) / 0.5));
      const open = hinge(fall ** 2.2 - 0.045 * Math.sin(Math.PI * ease(0.85, 1.02, t)));
      // the heap gives way only under the lid
      press(fall < 1 ? lerp(FLAT, 1, Math.min(1, open / TOUCH)) : FLAT);

      const s = ease(1.10, 1.92, t);
      live.position.set(spot.x * s, spot.y * s + Math.sin(s * Math.PI) * 0.32 * k, spot.z * s + Math.sin(s * Math.PI) * 0.5 * k);
      live.scale.setScalar(lerp(1, spot.scale, s));
      live.rotation.y = spot.turn * s;
      if (t >= 1.92) { live.visible = false; copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn); }

      next.visible = t > 1.2;
      const f = Math.min(1, Math.max(0, (t - 1.2) / 0.72));
      next.position.y = 3.4 * k * (1 - f * f) + 0.05 * k * Math.sin(Math.PI * ease(1.92, 2.14, t));
      return { arrived: false, done: t >= 1.92 };
    },
    cancel: rest,
  };
}
