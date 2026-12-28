"""The bard's hat: an upturned felt hat with a wavy brim, a band, a buckle and a feather.

Blender -b --factory-startup --python hat.py -- ../src/stage3d/models/hat.glb [preview.png]
The stage's numbers for the heap (opening, floor) live in vessels.js, key `hat`.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

reset()
FELT, FELT_D, LINING, BAND, GOLD = map(hexc, ('#356b3a', '#214c2a', '#451221', '#a81f2c', '#e2ae45'))


def brim(a):
    """height of the brim's wave at angle a: it dips to the front so the audience sees in"""
    return .105 * math.sin(2 * a + .5) + .035 * math.sin(5 * a) - .05 * max(0, math.sin(a)) ** 2


def warp(x, y, z):
    r = math.hypot(x, z)
    a = math.atan2(z, x)
    y += ss(.70, 1.24, r) * brim(a)
    if y < .4:                          # hand-made crown: never quite round
        k = 1 + .03 * math.sin(3 * a) * ss(.45, .1, y)
        x, z = x * k, z * k
    y += .02 * math.sin(3 * a + 1) * ss(.3, .6, r) * ss(.12, 0, y)   # soft dent under the crown
    return (x, y, z)


outer = smooth_profile([(.001, .05), (.34, .035), (.53, .03), (.625, .10), (.655, .30), (.70, .62), (.745, .90), (.80, .985),
                        (.95, 1.01), (1.12, 1.05), (1.235, 1.10)], 15)
inner = smooth_profile([(1.235, 1.115), (1.12, 1.07), (.95, 1.035), (.82, 1.02), (.752, .975), (.72, .90), (.68, .855), (.55, .845), (.001, .843)], 13)
felt = lambda u, v: mix(FELT_D, FELT, .6 + .4 * math.sin(u * 3 * TAU + v * 9) * math.sin(v * 11 + u * 2 * TAU))
N = 36
body = lathe('outer', outer, N, felt, soft=True, warp=warp)
lining = lathe('inner', inner, N, soft=True, col=lambda u, v: mix(LINING, hexc('#350c18'), ss(.45, .9, v)), warp=warp)
band = lathe('band', [(.70, .60), (.742, .615), (.772, .79), (.742, .815)], N, BAND, warp=warp)
rim = tube('rim', [warp(math.cos(i / N * TAU) * 1.238, 1.108, math.sin(i / N * TAU) * 1.238) for i in range(N)], .03, 5, GOLD, closed=True)
edge = [tube('edge', [warp(math.cos(i / N * TAU) * r, y, math.sin(i / N * TAU) * r) for i in range(N)], .013, 3, GOLD, closed=True)
        for r, y in ((.722, .61), (.757, .80))]
# buckle on the band, to the right of the middle
bk = [(.17 * c, .115 * s) for c, s in ((math.cos(t / 16 * TAU), math.sin(t / 16 * TAU)) for t in range(16))]
bend = lambda x, y, d: (math.sin(.42 + x / .77) * (.775 + d), .705 + y, math.cos(.42 + x / .77) * (.775 + d))
buckle = tube('buckle', [bend(x, y, .015) for x, y in bk], .027, 5, GOLD, closed=True)
pin = tube('pin', [bend(x, 0, .03) for x in (-.16, 0, .19)], .017, 5, GOLD)

# the feather: a long plume that leans out to the right and curls at the top
P = smooth_profile([(.62, .70, .46), (.98, .96, .50), (1.38, 1.42, .34), (1.60, 1.98, .06), (1.52, 2.46, -.18), (1.20, 2.74, -.34)], 32)
P = [Vector(p) for p in P]
QU, QL, QT = hexc('#fff8ea'), hexc('#f4dcc0'), hexc('#d9694a')
vs, fs, cs = [], [], []
for i, p in enumerate(P):
    t = i / (len(P) - 1)
    d = (P[min(len(P) - 1, i + 1)] - P[max(0, i - 1)]).normalized()
    side = d.cross(Vector((.25, .1, 1))).normalized()
    nrm = side.cross(d)
    w = 0 if t < .12 else .235 * max(0, math.sin(math.pi * min(1, ((t - .12) / .88)) ** .72)) ** .75 + .008
    if t > .985:
        w = .01
    split = .62 if i in (12, 19, 25) else 1          # gaps between the barbs
    for s in (-1, -.5, 0, .5, 1):
        k = w * (split if abs(s) == 1 else 1) * (1 if s > 0 else .8)
        q = p + side * s * k - d * abs(s) ** 1.5 * w * .75 + nrm * (-.10 * abs(s) ** 2 * w * 2)
        vs.append(tuple(q))
        cs.append(mix(mix(QT, QL, ss(.12, .34, t)), QU, ss(.3, .55, t)) if abs(s) else mix(QT, QU, ss(.1, .4, t)))
for i in range(len(P) - 1):
    for s in range(4):
        a = i * 5 + s
        fs.append((a, a + 1, a + 6, a + 5))
feather = mesh('feather', vs, fs, lambda f, v: mix(cs[v], (.62, .5, .4), .22 * (v // 5 % 3 == 0)))
quill = tube('quill', [tuple(p) for p in P[::3]], lambda t: .017 * (1 - t) + .004, 5, hexc('#f3e6cf'))

cloth = join([body, lining, band], 'cloth')
plume = join([feather, quill], 'plume')
metal = join([rim, *edge, buckle, pin], 'metal')
bake_ao(cloth, floor=.30)
bake_ao(plume, floor=.78)
bake_ao(metal, floor=.55)
write_glb(out_path(), [cloth, plume, metal])
if len(sys.argv) > sys.argv.index('--') + 2:
    for m in (cloth, plume, metal):
        for i, d in enumerate(m.data.color_attributes['Col'].data):
            m.data.color_attributes['Alb'].data[i].color = d.color
    sun_and_sky(strength=2.5, sky_strength=.6)
    preview(out_path(1), 700, 560, eye=(0, 2.6, 6.5), at=(.1, 1.25, 0), fov=32)
