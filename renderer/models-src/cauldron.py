"""A cast-iron cauldron on three feet with a wooden ladle.
  cauldron.py -- cauldron.glb
Sizes are repeated in HEAPS.cauldron of src/stage3d/vessels.js.
Parts: iron (body, lit half shiny), metal (worn rim, rings), paint (inside, ladle)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *
out = out_path(0)
reset()
IRON, IRON_D, RIM, DARK, WOOD, WOOD_D = map(hexc, ('#3a424b', '#1b2025', '#a9b3bb', '#07080a', '#a8713f', '#6e4424'))
prof = smooth_profile([(.001, .15), (.42, .17), (.74, .34), (.915, .64), (.90, .90), (.79, 1.08), (.765, 1.15), (.82, 1.215), (.885, 1.245)], 15)
hammer = lambda u, v: mix(IRON_D, IRON, .55 + .25 * ss(.1, .9, v) + .2 * math.sin(u * TAU * 7 + v * 13) * math.sin(v * 21 + u * TAU * 3))
body = lathe('body', prof, 34, hammer, soft=True)
bands = [tube('band', [(math.cos(a) * r, y, math.sin(a) * r) for a in (i / 30 * TAU for i in range(30))], .022, 3, mix(IRON, RIM, .25), closed=True) for y, r in ((.86, .915), (.60, .907))]
# a row of bosses between the two bands
boss = []
for i in range(12):
    a = (i + .5) / 12 * TAU
    n = Vector((math.cos(a), .06, math.sin(a))); s = Vector((-math.sin(a), 0, math.cos(a)))
    c = Vector((math.cos(a) * .912, .73, math.sin(a) * .912))
    boss.append(lathe('boss', [(.062, 0), (.045, .03), (.001, .042)], 6, mix(IRON, RIM, .45), warp=lambda x, y, z, n=n, s=s, c=c: tuple(c + s * x + n * y + Vector((0, 1, 0)) * z)))
feet = []
for i in range(3):
    a = math.radians(270 + i * 120)
    ax, az = math.cos(a), math.sin(a)
    feet.append(tube('foot', [(ax * .52, .34, az * .52), (ax * .66, .20, az * .66), (ax * .70, .08, az * .70), (ax * .76, .0, az * .76)], lambda t: .115 - .055 * ss(0, .8, t) + .03 * ss(.8, 1, t), 7, IRON))
rim = tube('rim', [(math.cos(a) * .885, 1.255, math.sin(a) * .885) for a in (i / 34 * TAU for i in range(34))], .040, 5, RIM, closed=True)
rings = []
for s in (-1, 1):
    rings.append(tube('lug', [(s * .80, 1.10, -.10), (s * .97, 1.10, -.06), (s * .99, 1.10, 0), (s * .97, 1.10, .06), (s * .80, 1.10, .10)], .034, 5, IRON, axis=(0, 1, 0)))
    rings.append(tube('ring', [(s * (1.00 + .05 * (1 - math.cos(t)) * .5), .94 + .17 * math.cos(t), .17 * math.sin(t)) for t in (i / 14 * TAU for i in range(14))], .026, 4, RIM, closed=True, axis=(1, 0, 0)))
inner = lathe('inner', [(.86, 1.25), (.79, 1.20), (.75, 1.155), (.001, 1.15)], 30, lambda u, v: mix(IRON_D, DARK, ss(0, .5, v)))
P = smooth_profile([(.42, 1.10, -.36), (.72, 1.55, -.46), (.98, 2.02, -.52), (1.12, 2.30, -.55), (1.20, 2.40, -.52), (1.27, 2.36, -.47)], 11)
ladle = tube('ladle', P, lambda t: .050 - .012 * math.sin(t * math.pi) + .012 * ss(.85, 1, t), 6, lambda f, v: mix(WOOD, WOOD_D, .3 * ((f // 6) % 3 == 0)))
lugs, hoops = rings[::2], rings[1::2]
M = [join([inner, ladle], 'paint'), join([body, *bands, *feet, *lugs, *boss], 'iron'), join([rim, *hoops], 'metal')]
orient([])
for m in M: bake_ao(m, 64, floor=.42)
write_glb(out, M)
