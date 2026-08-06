/**
 * Drinks — what pours into a `fillMode: 'liquid'` vessel. One registry row
 * per drink; a future whiskey is another row, not another system.
 *
 * body: the liquid material (top/deep = the height tint gradient).
 * foam: the head — height as a fraction of the glass height, pore density
 *       for the canvas noise, and how long a pour's surge takes to settle
 *       (a stout's slow nitro cascade is most of its character).
 * bubbles: count, rise speed range (world u/s), sprite size range, alpha.
 */
export const DRINKS = [
  {
    key: 'lager',
    // glow: the self-lit fraction of the body color — the golden "backlit
    // beer" read that survives stage lighting (0 = at the lights' mercy).
    // Colors sit DEEP on purpose: ACES rolls bright yellows off to white,
    // so a dark amber is what actually shows up golden on stage.
    body: { top: 0xc47a0a, deep: 0x5a3202, opacity: 0.96, glow: 0.34 },
    // depth: how far below the crown the visible head reaches, in modeled
    // head-heights — a lager's stops at the liquid line
    foam: { color: 0xf6eedd, h: 0.09, depth: 1.0, pore: 1.0, settleT: 1.2 },
    // size in WORLD units (the shared uScale convention — a €2 coin is 0.21)
    bubbles: { n: 140, speed: [0.16, 0.34], size: [0.008, 0.02], alpha: 0.5 },
  },
  {
    key: 'stout',
    // near-black with a ruby warmth; a low glow keeps it DARK on stage
    body: { top: 0x2b0d06, deep: 0x080302, opacity: 0.995, glow: 0.1 },
    // depth stays 1: a deeper band exposes crown regions that stripe against
    // the body — a true deep Guinness head wants its own modeled foam volume
    foam: { color: 0xe9dbc4, h: 0.16, depth: 1.0, pore: 2.2, settleT: 3.0 },
    bubbles: { n: 26, speed: [0.05, 0.11], size: [0.006, 0.013], alpha: 0.25 },
  },
];
export const DEFAULT_DRINK = 'lager';

export function drinkByKey(key) {
  return DRINKS.find((d) => d.key === key) || DRINKS[0];
}
