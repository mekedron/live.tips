/** The jar gets its lid and slides aside; the next empty one comes down at the same time. */
import { ease, lerp } from './ease.js';

export function slide(ctx) {
  const { k, live, next, lid, money, spot, copy } = ctx;
  const lidY = lid ? lid.position.y : 0;
  const rest = () => {
    live.position.set(0, 0, 0);
    live.rotation.set(0, 0, 0);
    live.scale.setScalar(1);
    live.visible = true;
    next.visible = false;
    next.position.set(0, 0, 0);
    if (lid) { lid.visible = false; lid.position.y = lidY; }
    ctx.glow(0);
    money.level(0);
  };
  let home = false;
  return {
    update(t) {
      ctx.glow(0.9 * ease(0, 0.2, t) * (1 - ease(0.4, 0.9, t)));
      if (t >= 1.95) {                  // the new one has landed: it IS the vessel now
        if (!home) { home = true; rest(); copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn); }
        return { arrived: true, done: true };
      }
      if (lid) {
        lid.visible = t > 0.28;
        lid.position.y = lidY + 0.9 * k * (1 - ease(0.28, 0.65, t)) + 0.02 * k * Math.sin(Math.PI * ease(0.65, 0.78, t));
      }
      const s = ease(0.85, 1.7, t);
      live.position.set(spot.x * s, spot.y * s + Math.sin(s * Math.PI) * 0.32 * k, spot.z * s + Math.sin(s * Math.PI) * 0.5 * k);
      live.scale.setScalar(lerp(1, spot.scale, s));
      live.rotation.y = spot.turn * s;
      if (t >= 1.7) { live.visible = false; copy.put(spot.x, spot.y, spot.z, spot.scale, spot.turn); }
      next.visible = t > 1.0;
      const f = Math.min(1, Math.max(0, (t - 1.0) / 0.72));
      // falls, lands, gives a little
      next.position.y = 3.4 * k * (1 - f * f) + 0.05 * k * Math.sin(Math.PI * ease(1.72, 1.94, t));
      return { arrived: false, done: t >= 1.7 };
    },
    cancel: rest,
  };
}
