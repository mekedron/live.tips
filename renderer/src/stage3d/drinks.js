/**
 * Drinks — what pours into a `fillMode: 'liquid'` vessel. One registry row
 * per drink; a future whiskey is another row, not another system.
 *
 * body:   thin / thick — colour where the glass is thin (its sides) and deep
 *         (its middle); edge — the light that shines through at the very rim
 *         of the silhouette, and how strong; low — how much brighter the foot is
 * foam:   the head, modelled in liquid.js. h — its height as a part of the
 *         glass, taken from the TOP of the fill: the top of the foam is the
 *         level, for every drink. shade — its colour in the shadow, pore —
 *         size of its bubbles
 * settle: after a pour the drink is full of fine bubbles and clears from the
 *         bottom up. col, amount, seconds; fall — they sink along the glass (a
 *         stout's cascade) instead of rising
 * bubbles: count, rise speed range (world u/s), sprite size range, alpha
 * jet:    colour of the falling beer; shine: light that falls through it onto the table
 */
export const DRINKS = [
  {
    key: 'lager',
    body: { thin: 0xe9a01a, thick: 0xd48004, edge: 0xffc845, edgeK: 0.34, low: 0.75 },
    foam: { color: 0xfffaf0, shade: 0xc9b285, h: 0.105, pore: 1.0 },
    settle: { col: 0xf0c266, amount: 0.55, t: 1.6, fall: -1 },
    // size in WORLD units (the shared uScale convention — a €2 coin is 0.21)
    bubbles: { n: 150, speed: [0.13, 0.30], size: [0.010, 0.022], alpha: 0.75 },
    jet: 0xf0b83a, shine: 0x6a4206,
  },
  {
    key: 'stout',
    body: { thin: 0x1c0503, thick: 0x060202, edge: 0x8a2408, edgeK: 0.75, low: 0.5 },
    foam: { color: 0xf3e2c3, shade: 0x9a7348, h: 0.15, pore: 0.35 },
    settle: { col: 0xa67a54, amount: 0.92, t: 5.0, fall: 1 },
    bubbles: { n: 0 },
    jet: 0x5a2c14,
  },
];
export const DEFAULT_DRINK = 'lager';

export function drinkByKey(key) {
  return DRINKS.find((d) => d.key === key) || DRINKS[0];
}
