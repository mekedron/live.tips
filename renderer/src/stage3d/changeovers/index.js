/**
 * The change of vessels: what the audience sees between "full" and the next
 * empty one. The motions: `pour` for a heap, `spill` for a long case, `shut` for a chest, `push` for a glass on a
 * bar and `slide` for everything else; and `still` for artists who switched motion off.
 *
 * A changeover only moves things. It knows no counts and no money: the
 * director in app.js owns those and tells it where the full copy goes.
 *
 *   start(ctx) → { update(t) → { arrived, done }, cancel() }
 *
 *   t        seconds since "full", added up from the frame times. No timers, no
 *            clock: a paused app pauses the change and continues it correctly.
 *   arrived  the next vessel stands in the middle and can be filled
 *   done     the full copy stands at its place at the side
 *   cancel() put everything back at rest, at any moment
 *
 *   ctx.k       size of the vessel's world (1 = the hat)
 *   ctx.live    the group of the current vessel, at rest on the origin
 *   ctx.next    the empty twin that comes in (slide), hidden at rest
 *   ctx.lid     child of `live`, hidden at rest; null for a beer glass
 *   ctx.bag     the open leather bag (pour, spill), hidden at rest
 *   ctx.rim     [radius, height] of a stiff edge (pour); a soft one has none
 *   ctx.chute   an open case (spill): left, right: [distance, height] of the end its money runs
 *               over on that side; yaw: how far it stands turned at rest, in radians
 *   ctx.hinge   the lid of a chest (shut): hinge(f) turns it, 0 = open, 1 = closed, and
 *               returns the angle that is left open, in radians
 *   ctx.press   how high the heap still is (shut): press(1) at rest, press(0.2) flat
 *   ctx.money   the coins of the full vessel, child of `live`: level(0..1)
 *   ctx.stream  falling coins: at(i, x, y, z), show(n)
 *   ctx.spot    { x, y, z, scale, side, turn, lane, near } where the full copy will stand
 *   ctx.copy    the full copy at the side: put(x, y, z, scale, turn), hide()
 *   ctx.shade   contact shadows (push): spot(a) the one in the middle; under(i, x, z, scale, a)
 *               the one that travels with the full (0) or the empty (1) glass; a = 0..1
 *   ctx.glow    warm light behind the vessel, 0..1
 */
import { ease } from './ease.js';

export { pour } from './pour.js';
export { slide } from './slide.js';
export { shut } from './shut.js';
export { spill } from './spill.js';
export { push, lanePlace } from './push.js';

/** Without motion: the moment lands, then the new picture stands there. */
export function still(ctx) {
  const s = ctx.spot;
  return {
    update(t) {
      const k = ease(1.0, 1.4, t);
      if (t >= 1.0) { ctx.money.level(0); ctx.copy.put(s.x, s.y, s.z, s.scale * k, s.turn); }
      return { arrived: t >= 1.4, done: t >= 1.4 };
    },
    cancel() { ctx.money.level(0); },
  };
}
