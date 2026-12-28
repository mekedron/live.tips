"""An open guitar case; its lid stands behind the money, so the picture always brings its own dark back.
  guitar-case.py -- guitar-case.glb
Local axes: a = along the case (the neck to the right), z towards the audience. The case is turned by YAW.
Its outline and sizes are repeated in HEAPS['guitar-case'] of src/stage3d/vessels.js.
Parts: paint (shell, stickers), plush (the lining), edge (the light cord), metal (latches, grip)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *
out = out_path(0)
reset()
SHELL, SHELL_L, PLUSH, PLUSH_D, EDGE, STEEL = map(hexc, ('#2f2a2b', '#453c3a', '#4a0c1e', '#1f050d', '#e3d3ae', '#b9c0c6'))
YAW = math.radians(24)
H, LID, OPEN = .42, .15, math.radians(101)
OUT = [(-1.04, .001), (-1.03, .20), (-.97, .42), (-.82, .62), (-.55, .74), (-.28, .72), (-.04, .585), (.12, .545), (.30, .565), (.47, .60), (.64, .545), (.76, .40), (.84, .275), (.98, .235), (1.20, .235), (1.38, .265), (1.52, .265), (1.60, .20), (1.63, .001)]
half = smooth_profile(OUT, 32)
half = [(a, max(.001, w)) for a, w in half]
loop = [(a, w) for a, w in half] + [(a, -w) for a, w in half[-2:0:-1]]          # front side first, then back
N = len(loop)
HZ = -.74                           # the hinge runs along the widest place at the back

def inset(d):
    r = []
    for i in range(N):
        p, q = Vector((*loop[i - 1], 0)), Vector((*loop[(i + 1) % N], 0))
        t = (q - p).normalized(); n = Vector((-t.y, t.x, 0))          # to the inside or outside
        c = Vector((*loop[i], 0))
        if n.dot(Vector((.0, 0, 0)) - c) < 0 and abs(c.x) < .9: n = -n
        elif abs(c.x) >= .9: n = n if n.dot(Vector((math.copysign(.6, c.x), 0, 0)) - c) > 0 else -n
        c += n * d
        r.append((c.x, c.y))
    return r

def turn(p):
    x, y, z = p; c, s = math.cos(YAW), math.sin(YAW)
    return (x * c + z * s, y, -x * s + z * c)
def swing(p):
    x, y, z = p; dy, dz = y - H, z - HZ
    return (x, H + dz * math.sin(OPEN) + dy * math.cos(OPEN), HZ + dz * math.cos(OPEN) - dy * math.sin(OPEN))

def band(name, rings, col, pt, **k):
    vs = [pt((a, y, z)) for ring, y in rings for a, z in ring]
    fs = [(j * N + i, j * N + (i + 1) % N, (j + 1) * N + (i + 1) % N, (j + 1) * N + i) for j in range(len(rings) - 1) for i in range(N)]
    cs = col if callable(col) else (lambda f, v: col)
    return mesh(name, vs, fs, cs, **k)

def cap(name, ring, y, col, pt, bump=0, M=2):
    """a flat sheet inside the outline: strips from the front side to the back side"""
    h = len(half)
    vs, fs, cs = [], [], []
    for i in range(h):
        f = ring[i]; b = ring[(N - i) % N]
        for j in range(M + 1):
            t = j / M
            a, z = f[0] + (b[0] - f[0]) * t, f[1] + (b[1] - f[1]) * t
            q = bump * math.sin(a * 11 + z * 11) * math.sin(a * 11 - z * 11)
            vs.append(pt((a, y + q, z))); cs.append(col(a, z) if callable(col) else col)
    for i in range(h - 1):
        for j in range(M):
            p = i * (M + 1) + j
            fs.append((p, p + 1, p + M + 2, p + M + 1))
    return mesh(name, vs, fs, lambda f, v: cs[v])

T = turn
L = lambda p: turn(swing(p))
o0, i1, i2 = inset(0), inset(.045), inset(.10)
FL = .30
paint = [band('shell', [(inset(.05), 0), (inset(.012), .035), (o0, .10), (o0, H - .02)], lambda f, v: mix(SHELL, SHELL_L, .5 * (v // N >= 2)), T),
         band('wall', [(i1, H), (i2, FL)], PLUSH, T), cap('floor', i2, FL, lambda a, z: mix(PLUSH, PLUSH_D, .72), T)]
# the lid: outside, rim, plush inside. In its closed place it lies on y = H .. H + LID
paint += [band('lshell', [(o0, H + .02), (o0, H + LID - .06), (inset(.05), H + LID)], SHELL_L, L), cap('ltop', inset(.05), H + LID, SHELL, L),
          band('lwall', [(i1, H + .02), (i2, H + LID - .05)], PLUSH_D, L), cap('lplush', i2, H + LID - .05, lambda a, z: mix(PLUSH, PLUSH_D, .45 + .25 * math.sin(a * 9) * math.sin(z * 9)), L, bump=.012, M=5)]
# a light cord along both edges: the guitar's outline, also from far away
closed = lambda ring, y, pt: [pt((a, y, z)) for a, z in ring]
metal = [tube('edge', closed(inset(.022), H + .004, T), .027, 4, EDGE, closed=True, axis=(0, 1, 0)),
         tube('edge', closed(inset(.022), H + .014, L), .027, 4, EDGE, closed=True)]
# latches on the front, a grip
steel = []
def on_front(a):
    i = next(i for i in range(1, len(half)) if half[i][0] >= a); p, q = half[i - 1], half[i]
    return p[1] + (q[1] - p[1]) * (a - p[0]) / (q[0] - p[0])
for a in (-.62, .44, 1.20):
    z = on_front(a)
    steel.append(place(box('latch', (0, 0, 0), (.12, .17, .035), STEEL, bevel=.01), turn((a, H - .10, z + .012)), ry=YAW))
z = on_front(-.10) + .035
steel.append(tube('grip', [turn((-.26 + i / 8 * .36, .23 - .05 * math.sin(i / 8 * math.pi), .575 + .11 * math.sin(i / 8 * math.pi) + .03)) for i in range(9)], .030, 5, hexc('#8a5a34')))
# invented stickers on the front of the shell: a sun, a leaf, a wave - no logos
def sticker(a, y, r, col, pts):
    z = on_front(a); d = (on_front(a + r) - on_front(a - r)) / (2 * r)
    n = Vector((-d, 0, 1)).normalized(); s = Vector((1, 0, d)).normalized(); c = Vector((a, y, z)) + n * .022
    vs = [turn(tuple(c))] + [turn(tuple(c + s * p * r + Vector((0, q * r, 0)))) for p, q in pts]
    return mesh('sticker', vs, [(0, k + 1, (k + 1) % len(pts) + 1) for k in range(len(pts))], hexc(col), smooth=False)
circ = [(math.cos(i / 14 * TAU), math.sin(i / 14 * TAU)) for i in range(14)]
sq = [(-1, -.7), (1, -.8), (1, .7), (-1, .8)]
paint += [sticker(-.80, .20, .11, '#d95b43', circ), sticker(-.38, .22, .12, '#3f8f8b', sq), sticker(.62, .20, .10, '#e6dcc0', circ), sticker(1.02, .19, .10, '#7d5a9c', sq)]
plush = [o for o in paint if o.name.split('.')[0] in ('wall', 'floor', 'lwall', 'lplush')]
paint = [o for o in paint if o not in plush]
M = [join(paint, 'paint'), join(plush, 'plush'), join(metal, 'edge'), join(steel, 'metal')]
for m in M: bake_ao(m, 64, floor=.42)
write_glb(out, M)
