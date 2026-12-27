"""The medieval fair by day and in the evening: a striped booth with a table, and the fairground behind it.

Blender -b --factory-startup --python fair.py -- set  ../src/stage3d/models/fair.glb
Blender -b --factory-startup --python fair.py -- sky  ../src/stage3d/models/fair-sky.jpg
Blender -b --factory-startup --python fair.py -- sky  ../src/stage3d/models/fair-evening-sky.jpg evening
Blender -b --factory-startup --python fair.py -- look preview.png [phone] [evening]

`set` bakes sun, sky and bounce light into the near set (one unlit mesh on the stage),
then once more the light of the evening: the same corners with a second colour each.
`sky` renders everything further away as one wide picture: 150 degrees by 60.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

detail('tufts', 'dot', 'cap', 'stem')

mode, out = out_path(0), out_path(1)
more_args = sys.argv[sys.argv.index('--') + 3:]
EVENING = 'evening' in more_args
sc = reset()
WINE, WINE_D, RED, GOLD, CREAM = map(hexc, ('#7c2030', '#4b1420', '#a52a33', '#d9a441', '#efe4c8'))
WOOD, NIGHT, GRASS, GRASS2 = map(hexc, ('#5b3a22', '#1f2450', '#6f9440', '#8fae52'))
GY = -2.4                      # ground
FZ, PX, BW = -1.9, 3.05, 6.9   # booth: front plane, posts, width of the awning
NS = 9                         # stripes


def noise(x, z):
    return .5 + .25 * math.sin(x * 1.7 + math.sin(z * 1.1) * 2) + .25 * math.sin(z * 2.3 + math.sin(x * 1.3) * 2.2)


# ------------------------------------------------------------------ the near set
def booth():
    o = []
    # awning: swoops up and back, sags a little between its ribs
    def roof(u, v):
        f = (u * NS) % 1 if u < 1 else 0
        y = 2.50 + 5.4 * v ** 1.12 - .10 * math.sin(math.pi * f) * (1 - .5 * v)
        return ((u - .5) * BW * (1 - .30 * v), y, FZ + .12 - 3.4 * v ** .82)
    stripe = lambda u: WINE if int(u * NS) % 2 == 0 else WINE_D
    o.append(surf('roof', roof, NS * 4, 7, lambda u, v: stripe(u)))
    # valance: round tabs with a gold cord
    def tab(u, v):
        f = min(1, max(0, u * NS - min(NS - 1, int(u * NS))))
        drop = .14 + .40 * math.sqrt(max(0, 1 - (2 * f - 1) ** 2))
        return ((u - .5) * BW, 2.50 - drop * v, FZ + .13 + .05 * math.sin(math.pi * f) * v)
    vs, fs, cs = [], [], []
    cord = []
    for n in range(NS):
        for i in range(9):
            f = i / 8
            drop = .14 + .40 * math.sqrt(max(0, 1 - (2 * f - 1) ** 2))
            for v in range(4):
                vs.append(((((n + f) / NS) - .5) * BW, 2.50 - drop * v / 3, FZ + .13 + .06 * math.sin(math.pi * f) * v / 3))
            cord.append(((((n + f) / NS) - .5) * BW, 2.50 - drop, FZ + .15 + .06 * math.sin(math.pi * f)))
        b = n * 36
        for i in range(8):
            for v in range(3):
                a = b + i * 4 + v
                fs.append((a, a + 1, a + 5, a + 4)); cs.append(WINE_D if n % 2 == 0 else WINE)
    o.append(mesh('valance', vs, fs, lambda f, v: cs[f]))
    o.append(tube('cord', cord, .026, 4, GOLD))
    o.append(tube('cord', [((i / 12 - .5) * BW, 2.52, FZ + .16) for i in range(13)], .035, 5, GOLD))
    # posts with gilt knobs
    for s in (-1, 1):
        o.append(lathe('post', [(.085, GY), (.085, 0), (.075, 2.6)], 10, WOOD, nv=6, warp=lambda x, y, z, s=s: (x + s * PX, y, z + FZ)))
        # curtain: gathered at the tie, flares above and below
        def curt(u, v, s=s):
            y = 2.45 + v * (GY - 2.45)
            t = abs(v - .56) / (.56 if v < .56 else .44)
            w = 1.42 * (.30 + .70 * t ** .72)
            f = .085 * math.sin(u * TAU * 4.5) * (.35 + .65 * t)
            return (s * (PX + .05 - u * w), y, FZ - .06 + f)
        o.append(surf('curtain', curt, 27, 10, lambda u, v: mix(RED, WINE, .35 + .3 * math.sin(u * TAU * 4.5)), soft=True, flip=s > 0))
        o.append(tube('tie', [(s * (PX + .05 - .23 + .30 * math.cos(a)), 2.45 - .56 * 4.85 + .05 * math.cos(a * 2), FZ - .02 + .17 * math.sin(a))
                              for a in (i / 14 * TAU for i in range(14))], .04, 5, GOLD, closed=True))
    # the dark inside: folded back wall, side walls, floor
    dark, dark2 = hexc('#2c161f'), hexc('#1d0f17')
    o.append(surf('back', lambda u, v: ((u - .5) * 6.0, 4.6 + v * (GY - 4.6), -4.9 + .10 * math.sin(u * TAU * 13)), 52, 4, lambda u, v: mix(dark, dark2, .5 + .5 * math.sin(u * TAU * 13)), soft=True))
    for s in (-1, 1):
        def wall(u, v, s=s):           # its top follows the awning
            z = FZ + .05 - u * 3.0
            w = ((FZ + .12 - z) / 3.4) ** (1 / .82)
            top = 2.44 + 5.4 * w ** 1.12
            return (s * (BW / 2 * (1 - .30 * w) - .10), top + v * (GY - top), z)
        o.append(surf('side', wall, 8, 6, hexc('#4a1a24'), flip=s < 0))
    # shields on the posts
    for s in (-1, 1):
        n = 12
        edge = [(-.40, .48), (0, .50), (.40, .48), (.42, .1), (.36, -.22), (.2, -.46), (0, -.62), (-.2, -.46), (-.36, -.22), (-.42, .1)]
        A, C = (hexc('#2f5f96'), CREAM) if s < 0 else (hexc('#8f2130'), hexc('#d9a441'))
        cx, cy, cz = s * PX, 1.20, FZ + .14
        # three rings: a corner hidden under the rim or the boss would bake black
        rings = [(.16, .115), (.55, .085), (.93, .018), (1, 0)]
        vs = [(cx + x * k, cy + y * k, cz + d) for k, d in rings for x, y in edge]
        fs, cs = [], []
        for q in range(3):
            for i in range(10):
                a, b = i, (i + 1) % 10
                fs.append((q * 10 + a, q * 10 + b, q * 10 + 10 + b, q * 10 + 10 + a))
                mx, my = edge[a][0] + edge[b][0], (edge[a][1] + edge[b][1]) / 2
                cs.append(A if (mx < 0) == (my > .05) else C)
        o.append(mesh('shield', vs, fs, lambda f, v, cs=cs: cs[f], smooth=False))
        o.append(tube('rimS', [(cx + x, cy + y, cz + .01) for x, y in edge], .03, 5, GOLD, closed=True))
        o.append(lathe('boss', [(.001, .10), (.07, .075), (.10, 0)], 10, GOLD, warp=lambda x, y, z, c=(cx, cy, cz): (c[0] + x, c[1] - z, c[2] + .07 + y)))
        # lantern
        L = (s * PX, 2.06, FZ + .30)
        iron = hexc('#2b2522')
        w = lambda x, y, z, L=L: (L[0] + x, L[1] + y, L[2] + z)
        o.append(lathe('lantT', [(.001, .34), (.05, .30), (.17, .19), (.17, .165)], 8, iron, warp=w))
        o.append(lathe('lantG', [(.115, .17), (.115, -.12)], 8, GLASS, warp=w))
        o.append(lathe('lantB', [(.14, -.10), (.15, -.15), (.001, -.17)], 8, iron, warp=w))
    return o


def garlands():
    """leaves and flowers up both posts"""
    lv, lf, lc = [], [], []
    greens = [hexc(c) for c in ('#3f7a35', '#5d9440', '#2f6230')]
    blooms = [hexc(c) for c in ('#fff0dc', '#f2a0bd', '#b493e0')]
    for s in (-1, 1):
        for i in range(230):
            t = i / 229
            y = GY + .15 + t * 4.95
            if .60 < t < .86:          # leave the shield free
                continue
            a = t * TAU * 3.2
            c = Vector((s * PX + math.cos(a) * .15, y, FZ + .10 + math.sin(a) * .10))
            d = Vector((rnd.uniform(-1, 1), rnd.uniform(-.5, 1), rnd.uniform(.1, 1))).normalized()
            q = d.cross(Vector((rnd.random(), rnd.random(), .3))).normalized()
            L = rnd.uniform(.16, .25)
            b = len(lv)
            for p in (c, c + d * L * .5 + q * L * .33, c + d * L, c + d * L * .5 - q * L * .33):
                lv.append(tuple(p))
            col = rnd.choice(greens)
            lf.append((b, b + 1, b + 2, b + 3)); lc.append(col)
            if i % 7 == 0:             # a five-petal flower facing the audience
                f = c + Vector((rnd.uniform(-.1, .1), 0, .16)); r = rnd.uniform(.06, .085); col = rnd.choice(blooms)
                for k in range(5):
                    a0 = k / 5 * TAU; b = len(lv)
                    for dx, dy, dz in ((0, 0, 0), (math.cos(a0 - .5) * r, math.sin(a0 - .5) * r, .025), (math.cos(a0) * r * 1.35, math.sin(a0) * r * 1.35, .01), (math.cos(a0 + .5) * r, math.sin(a0 + .5) * r, .025)):
                        lv.append((f.x + dx, f.y + dy, f.z + dz))
                    lf.append((b, b + 1, b + 2, b + 3)); lc.append(col)
                b = len(lv)
                for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    lv.append((f.x + dx * .018, f.y + dy * .018, f.z + .04))
                lf.append((b, b + 1, b + 2, b + 3)); lc.append(hexc('#e8b440'))
    g = mesh('garland', lv, lf, lambda f, v: lc[f], smooth=False)
    g['loose'] = True
    return [g]


def table():
    """dark walnut boards on trestles, a midnight-blue runner. Texture coordinates run along the grain."""
    W, D = 6.1, 2.5
    top = []
    for i in range(5):
        z0 = -1.40 + i * D / 5
        top.append(surf('board', lambda u, v, z0=z0: ((u - .5) * W, -.02, z0 + .012 + v * (D / 5 - .024)), 24, 2, WOOD, uvs=True))
    front = surf('front', lambda u, v: ((u - .5) * W, -.02 - .15 * v, -1.40 + D), 24, 1, WOOD, uvs=True)
    ends = [surf('end', lambda u, v, s=s: (s * W / 2, -.02 - .15 * v, -1.40 + u * D), 4, 1, WOOD, uvs=True, flip=s > 0) for s in (-1, 1)]
    t = join([*top, front, *ends], 'table')
    o = [surf('under', lambda u, v: ((u - .5) * (W - .02), -.10, -1.39 + v * (D - .03)), 2, 2, hexc('#23140a'))]
    for x in (-2.45, 2.45):
        for z in (-1.15, .85):
            o.append(box('leg', (x, -1.27, z), (.17, 2.24, .17), hexc('#3c2514'), bevel=.02))
        o.append(box('rail', (x, -1.75, -.15), (.12, .14, 2.1), hexc('#3c2514'), bevel=.015))
    # runner: borders are real faces, so they stay sharp
    xs = [-1.32, -1.24, -1.20, -1.14, -1.11, -.7, -.35, 0, .35, .7, 1.11, 1.14, 1.20, 1.24, 1.32]
    path = [(-.012, -1.38), (-.012, -.9), (-.012, -.4), (-.012, 0), (-.012, .4), (-.012, .8), (-.012, 1.08), (-.03, 1.125), (-.09, 1.14), (-.45, 1.15), (-.8, 1.155), (-1.15, 1.16), (-1.5, 1.165), (-1.80, 1.17), (-1.86, 1.17), (-1.90, 1.17), (-1.98, 1.17)]
    vs = [(x, y, z + (.035 * math.sin(x * 5.2 + 1) * ss(-.1, -1.6, y))) for y, z in path for x in xs]
    fs, cs = [], []
    n = len(xs)
    for j in range(len(path) - 1):
        for i in range(n - 1):
            a = j * n + i
            fs.append((a, a + n, a + n + 1, a + 1))
            g = i in (1, n - 3) or i in (3, n - 5) or (j == len(path) - 3 and 0 < i < n - 2)
            cs.append(GOLD if g else NIGHT)
    o.append(mesh('runner', vs, fs, lambda f, v: cs[f]))
    # embroidered lute on the hanging part: flat patches, `a` across and `b` along the neck, leaning to the right.
    # It hangs high, so that wide pictures, which cut the cloth, still show the rose.
    lean, cy, size = math.radians(32), -.80, .92
    ca, sa = size * math.cos(lean), size * math.sin(lean)

    def patch(pts, col, layer):
        P = [(a * ca + b * sa, cy - a * sa + b * ca, 1.215 + .006 * layer) for a, b in pts]
        m = (sum(p[0] for p in P) / len(P), sum(p[1] for p in P) / len(P), P[0][2])
        return mesh('lute', [m, *P], [(0, (i + 1) % len(P) + 1, i + 1) for i in range(len(P))], col, smooth=False)

    def bar(a0, b0, a1, b1, w0, w1, col, layer):
        d = math.hypot(a1 - a0, b1 - b0)
        x, y = (b1 - b0) / d, -(a1 - a0) / d
        return patch([(a0 - x * w0, b0 - y * w0), (a0 + x * w0, b0 + y * w0), (a1 + x * w1, b1 + y * w1), (a1 - x * w1, b1 - y * w1)], col, layer)

    def body(g, col, layer):       # a pear, g wider all around; no corner under the rose, it would bake black
        half = smooth_profile([(.001, -.62 - g), (.17 + g * .6, -.575 - g * .8), (.285 + g, -.38), (.255 + g, -.17), (.14 + g, .05), (.05 + g, .20)], 14)
        n = len(half)
        P = [(s * a * ca + b * sa, cy - s * a * sa + b * ca, 1.215 + .006 * layer) for s in (-1, 1) for a, b in half]
        return mesh('lute', P, [(i, n + i, n + i + 1, i + 1) for i in range(n - 1)], col, smooth=False)

    def ring(r, b0, k=16):
        return [(r * math.cos(i / k * TAU), b0 + r * math.sin(i / k * TAU)) for i in range(k)]
    o += [body(.035, GOLD, 0), body(0, CREAM, 1)]
    o += [bar(0, .10, 0, .60, .052, .042, GOLD, 2), bar(.03, .585, -.25, .52, .045, .03, GOLD, 3)]      # neck, and the head bent back
    o += [bar(a, .555 + a * .23 - .075, a, .555 + a * .23 + .10, .013, .013, CREAM, 1) for a in (-.07, -.135, -.20)]     # pegs
    o += [patch(ring(.105, -.17), NIGHT, 2), patch(ring(.062, -.17, 12), GOLD, 3)]                       # rose
    o.append(bar(-.12, -.44, .12, -.44, .022, .022, NIGHT, 2))                                              # bridge
    return t, o


def props():
    o = []
    straw = [hexc(c) for c in ('#c79c46', '#b2873a', '#d8b05a', '#a87c34')]
    for x, y, z, r in ((-4.55, GY + .42, -.9, .25), (-4.75, GY + 1.26, -1.05, -.12), (-5.9, GY + .42, -1.6, -.3)):
        b = surf('bale', lambda u, v, x=x, y=y, z=z, r=r: _bale(u, v, x, y, z, r), 20, 10, lambda u, v: mix(straw[int(u * 20) * 7 % 4], straw[int(v * 12) % 4], .35 * rnd.random()) if abs(abs(v - .5) - .2) > .03 else hexc('#7a4f22'), close_u=True)
        b['solid'] = True
        o.append(b)
    # a barrel of apples
    oak, hoop = hexc('#7d532c'), hexc('#3a3230')
    bx, bz = 4.45, -.95
    w = lambda x, y, z: (bx + x, GY + y, bz + z)
    bar = smooth_profile([(.40, 0), (.50, .35), (.53, .62), (.50, .90), (.42, 1.25)], 10)
    o.append(lathe('barrel', bar, 18, lambda u, v: mix(oak, hexc('#694323'), int(u * 18) % 2) if not (.12 < v < .2 or .8 < v < .88) else hoop, warp=w))
    o.append(lathe('lid', [(.42, 1.25), (.37, 1.25), (.36, 1.15), (.001, 1.15)], 18, hexc('#5c3a1e'), warp=w))
    for i in range(11):
        a, rr = i * 2.4, .27 * math.sqrt((i % 8) / 8)
        c = (bx + math.cos(a) * rr, GY + 1.27 + (.13 if i > 7 else 0), bz + math.sin(a) * rr)
        col = hexc(('#b5282a', '#c8462e', '#a9b03c')[i % 3])
        o.append(lathe('apple', [(.001, .09), (.07, .10), (.115, .02), (.08, -.08), (.001, -.09)], 6, col, warp=lambda x, y, z, c=c: (c[0] + x, c[1] + y, c[2] + z)))
    # toadstools: the touch of fairy tale
    for x, z, s in ((-3.75, .75, 1.0), (-4.12, 1.05, .68), (3.75, .55, .85), (4.15, .9, 1.1)):
        w = lambda a, y, b, x=x, z=z, s=s: (x + a * s, GY + y * s, z + b * s)
        o.append(lathe('stem', smooth_profile([(.12, 0), (.075, .2), (.07, .44)], 3), 7, hexc('#f0e6d2'), warp=w))
        o.append(lathe('cap', smooth_profile([(.001, .74), (.16, .70), (.29, .56), (.32, .44), (.29, .40), (.06, .43)], 6), 12, hexc('#c02a26'), warp=w))
        for i in range(6):
            a = i * 2.4; r = .07 + .22 * (i / 9); y = .735 - 1.55 * r * r * (1.05 + r)
            c = w(math.cos(a) * r, y, math.sin(a) * r)
            o.append(lathe('dot', [(.001, .03), (.032, .018), (.038, -.012)], 5, hexc('#fff6e6'), warp=lambda x, y, z, c=c, s=s: (c[0] + x * s, c[1] + y * s, c[2] + z * s)))
    # bunting from the posts to tall poles outside the picture
    cols = [hexc(c) for c in ('#c4473c', '#e0a63a', '#2f7f9a', '#efe4c8')]
    for s in (-1, 1):
        P = [(s * (PX + .1 + t * 6.4), 2.5 - math.sin(t * math.pi) * .85 + t * .9, FZ + .1 - t * 1.6) for t in (i / 24 for i in range(25))]
        o.append(tube('line', P, .012, 3, hexc('#5b4630')))
        vs, fs, cs = [], [], []
        for i in range(1, 24):
            a, b = Vector(P[i]), Vector(P[i]) + (Vector(P[i + 1]) - Vector(P[i])) * .82
            m = (a + b) / 2 + Vector((0, -.34, .05 * math.sin(i)))
            q = len(vs); vs += [tuple(a), tuple(b), tuple(m)]; fs.append((q, q + 1, q + 2)); cs.append(cols[i % 4])
        o.append(mesh('flags', vs, fs, lambda f, v, cs=cs: cs[f], smooth=False))
    return o


def _bale(u, v, x, y, z, r):
    a = u * TAU
    # a soft box: superellipse around, rounded towards both ends
    p = lambda c: math.copysign(abs(c) ** .35, c)
    e = (1 - (2 * v - 1) ** 6) ** .5 if 0 < v < 1 else 0
    X = (v - .5) * 1.65
    Y, Z = p(math.sin(a)) * .42 * e, p(math.cos(a)) * .45 * e
    k = 1 + .035 * math.sin(a * 9 + v * 40) - (.05 if abs(abs(v - .5) - .2) < .03 else 0)
    Y, Z = Y * k, Z * k
    return (x + X * math.cos(r) + Z * math.sin(r), y + Y, z - X * math.sin(r) + Z * math.cos(r))


def ground(n=34, size=26.0):
    c = lambda u, v: mix(GRASS, GRASS2, noise((u - .5) * size, (v - .5) * size) * .8 + rnd.random() * .2)
    return surf('ground', lambda u, v: ((u - .5) * size, GY, -9 + v * 22 + 0), n, n, c, soft=True)


def grass_tufts():
    vs, fs, cs = [], [], []
    for i in range(210):
        x, z = rnd.uniform(-7.5, 7.5), rnd.uniform(-2.6, 3.4)
        if abs(x) < 3.0 and z < 1.0 and rnd.random() < .8:
            continue
        col = mix(hexc('#4f7a2c'), hexc('#a3bf5c'), rnd.random())
        for k in range(3):
            a = rnd.uniform(0, TAU); h = rnd.uniform(.12, .30); q = len(vs)
            dx, dz = math.cos(a) * .025, math.sin(a) * .025
            vs += [(x - dx, GY, z - dz), (x + dx, GY, z + dz), (x + rnd.uniform(-.09, .09), GY + h, z + rnd.uniform(-.09, .09))]
            fs.append((q, q + 1, q + 2)); cs.append(col)
        if i % 9 == 0:                 # daisies
            q = len(vs); h = GY + .24
            vs += [(x - .05, h, z), (x, h + .02, z + .05), (x + .05, h, z), (x, h + .02, z - .05)]
            fs.append((q, q + 1, q + 2, q + 3)); cs.append(hexc('#fffaf0'))
    g = mesh('tufts', vs, fs, lambda f, v: cs[f], smooth=False)
    g['loose'] = True
    return [g]


# ------------------------------------------------------------------ the fairground
def tent(x, z, s, a, b, ry=0.0, flag=None):
    o = []
    n = 24
    st = lambda u, v: a if int(u * n) // 2 % 2 == 0 else b
    P = smooth_profile([(1.95, 2.0), (1.45, 2.35), (.8, 3.0), (.30, 3.8), (.03, 4.6)], 12)
    o.append(lathe('cone', P, n, st, warp=lambda X, y, Z: (X, y - .07 * abs(math.sin(math.atan2(Z, X) * n / 4)) * ss(3.6, 2, y), Z)))
    o.append(lathe('wall', [(1.72, 2.05), (1.82, 0)], n * 2, lambda u, v: st(u, v), nv=2, warp=lambda X, y, Z: (X * (1 + .02 * math.sin(math.atan2(Z, X) * 24)), y, Z)))
    o.append(lathe('skirt', [(1.95, 2.0), (1.97, 1.72)], n, lambda u, v: b if int(u * n) // 2 % 2 == 0 else a, nv=1))
    d = hexc('#1d1116')
    o.append(mesh('door', [(-.42, 0, 1.86), (.42, 0, 1.86), (.05, 1.75, 1.86), (-.05, 1.75, 1.86)], [(0, 1, 2, 3)], d, mat=glowing('door', 1.0, hexc('#e08038')) if EVENING else None))
    o.append(tube('pole', [(0, 4.5, 0), (0, 5.9, 0)], .035, 5, WOOD))
    fl = flag or a
    o.append(surf('flag', lambda u, v: (u * 1.3, 5.8 - .55 * v * (1 - u * .85) - .2 * u, .12 * math.sin(u * 5)), 10, 2, fl))
    t = join(o, 'tent')
    place(t, (x, GY, z), s, ry)
    return t


def tree(x, z, s, col):
    vs = []
    for i in range(6):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=rnd.uniform(.8, 1.25), location=B((rnd.uniform(-.9, .9), 2.5 + rnd.uniform(-.2, 1.5), rnd.uniform(-.8, .8))))
        q = bpy.context.object
        for v in q.data.vertices:
            v.co *= 1 + .16 * math.sin(v.co.x * 9 + i) * math.sin(v.co.y * 8) * math.sin(v.co.z * 10)
        at = q.data.color_attributes.new('Alb', 'FLOAT_COLOR', 'CORNER')
        for d in at.data:
            d.color = (*(c * rnd.uniform(.75, 1.25) for c in col), 1)
        q.data.materials.append(paint_material()); q['part'] = 't'
        for p in q.data.polygons:
            p.use_smooth = True
        vs.append(q)
    vs.append(lathe('trunk', [(.2, 0), (.14, 2.4)], 8, hexc('#4c3522')))
    t = join(vs, 'tree')
    return place(t, (x, GY, z), s, rnd.uniform(0, 6))


def castle(x, y, z, s, haze):
    st, rf = mix(hexc('#a39c90'), haze, .45), mix(hexc('#4f5f86'), haze, .45)
    o = []
    def tower(tx, tz, r, h, roof=True):
        w = lambda a, b, c: (tx + a, b, tz + c)
        o.append(lathe('tw', [(r, 0), (r, h), (r * 1.18, h + .1), (r * 1.18, h + .55)], 16, st, warp=w))
        if roof:
            o.append(lathe('rf', [(r * 1.3, h + .5), (r * .5, h + r * 2.2), (.01, h + r * 3.6)], 16, rf, warp=w))
            o.append(surf('fl', lambda u, v: (tx + u * .9, h + r * 3.6 + .5 - .35 * v * (1 - u) - .1 * u, tz), 2, 1, mix(hexc('#a52a33'), haze, .3)))
    tower(-3, 0, .8, 4.2); tower(3, 0, .8, 3.8); tower(-.8, -1.5, 1.1, 6.4); tower(1.2, -1.2, .7, 5.2); tower(-5, -.8, .6, 2.8)
    o.append(box('wall', (0, 1.4, 0), (6, 2.8, 1), st, bevel=0)); o.append(box('wall2', (-4, 1, -.5), (2.4, 2, .8), st, bevel=0))
    for i in range(9):
        o.append(box('cr', (-2.4 + i * .6, 2.95, .4), (.32, .35, .2), st, bevel=0))
    return place(join(o, 'castle'), (x, y, z), s, .25)


def fairground():
    haze = hexc('#c9ddea')
    P = {'r': '#b63a35', 'c': '#f2e8d0', 'b': '#2c7597', 'y': '#dda035', 'v': '#7a4b8c', 'g': '#4a8352'}
    P = {k: hexc(v) for k, v in P.items()}
    for x, z, s, a, b, ry in ((-8.2, -9.5, 1.15, 'r', 'c', .4), (8.3, -10, 1.2, 'b', 'c', -.4), (-14.5, -15, 1.35, 'y', 'c', .5), (14.8, -16, 1.35, 'v', 'c', -.5),
                              (-20, -11, 1.3, 'g', 'c', .7), (21, -11, 1.3, 'r', 'c', -.7), (-24, -22, 1.5, 'b', 'c', .5), (24, -23, 1.5, 'y', 'c', -.4),
                              (-11, -24, 1.3, 'v', 'c', .3), (11.5, -25, 1.3, 'g', 'c', -.2), (3, -26, 1.4, 'r', 'c', 0), (-4, -28, 1.4, 'b', 'c', 0), (-29, -4, 1.4, 'r', 'c', 1), (30, -4, 1.4, 'v', 'c', -1)):
        tent(x, z, s, P[a], P[b], ry)
    for i in range(46):
        a = -1.35 + 2.7 * i / 45 + rnd.uniform(-.02, .02)
        if abs(a + .50) < .07:         # leave the view to the castle
            continue
        d = rnd.uniform(42, 62)
        c = mix(mix(hexc('#3f6b33'), hexc('#7c9a45'), rnd.random()), haze, .25)
        tree(math.sin(a) * d, 9 - math.cos(a) * d, rnd.uniform(1.0, 1.9), c)
    # rolling hills, paler the further away
    for d, h, k, seed in ((66, 6, .35, 1), (92, 11, .55, 2.6), (130, 19, .72, 4.1)):
        c = mix(hexc('#6d8f48'), haze, k)
        surf('hill', lambda u, v, d=d, h=h, seed=seed: (math.sin((u - .5) * 3) * d, GY - 1 + v * h * (.55 + .28 * math.sin(u * 9 + seed) + .17 * math.sin(u * 21 + seed * 3)), 9 - math.cos((u - .5) * 3) * d), 120, 2, c)
    castle(-37, 3.0, -58, 1.05, haze)
    # bunting between masts, and long banners
    cols = [P['r'], P['y'], P['b'], P['c']]
    for x0, z0, x1, z1 in ((-12, -11.5, -5, -14), (5, -13, 12.5, -12), (-18, -17, -11, -19), (12, -20, 20, -17)):
        for x, z in ((x0, z0), (x1, z1)):
            tube('mast', [(x, GY, z), (x, 3.0, z)], .07, 6, WOOD)
            surf('ban', lambda u, v, x=x, z=z: (x + .1 + u * .7, 2.7 - v * 2.2 + .25 * abs(u - .5) * (v > .9), z + .08 * math.sin(v * 5)), 4, 6, rnd.choice(cols[:3]))
        for i in range(16):
            t = (i + .5) / 16
            p = (x0 + (x1 - x0) * t, 2.9 - 1.1 * math.sin(t * math.pi), z0 + (z1 - z0) * t)
            mesh('b', [(p[0] - .17, p[1], p[2]), (p[0] + .17, p[1], p[2]), (p[0], p[1] - .45, p[2])], [(0, 1, 2)], cols[i % 4])
    c = lambda u, v: mix(GRASS, GRASS2, noise((u - .5) * 160, (v - .5) * 160) * .8 + rnd.random() * .2)
    surf('far', lambda u, v: ((u - .5) * 160, GY - .02, -70 + v * 84), 90, 60, c, soft=True)


GLASS = hexc('#f0d79a')            # of the lanterns


def dusk(far=False):
    """The sun is down: an orange sky with violet above it. Two lanterns and a string of small lamps are lit."""
    for o in [o for o in bpy.data.objects if o.type == 'LIGHT']:
        bpy.data.objects.remove(o)
    w = bpy.data.worlds.new('dusk')
    sc.world = w
    w.use_nodes = True
    n, lk = w.node_tree.nodes, w.node_tree.links
    g, r, s, m = n.new('ShaderNodeNewGeometry'), n.new('ShaderNodeValToRGB'), n.new('ShaderNodeSeparateXYZ'), n.new('ShaderNodeMath')
    m.operation = 'MULTIPLY'; m.inputs[1].default_value = -1
    lk.new(g.outputs['Incoming'], s.inputs[0]); lk.new(s.outputs[2], m.inputs[0]); lk.new(m.outputs[0], r.inputs[0])
    e = r.color_ramp.elements
    while len(e) < 6:
        e.new(.5)
    for q, (at, c) in zip(e, ((0, '#f7a45c'), (.09, '#ee8a5a'), (.20, '#c8686c'), (.32, '#86507f'), (.48, '#4d3d76'), (1, '#2b2a58'))):
        q.position, q.color = at, (*hexc(c), 1)
    lk.new(r.outputs[0], n['Background'].inputs[0])
    n['Background'].inputs[1].default_value = 1.0 if far else .85
    if far:
        return
    for q in (-1, 1):
        light('POINT', (q * (PX - .06), 2.02, FZ + .72), 60, '#ffab58', .10)      # the lantern, in front of its post
        light('POINT', (q * 1.9, 1.95, FZ - .75), 18, '#ff8f45', .25)              # a glow on the curtains from inside
        light('POINT', (q * 5.6, 1.9, FZ + .5), 34, '#ffb469', .3)                 # the string of lamps over the meadow
    light('POINT', (0, 3.3, FZ + 2.4), 190, '#ffc083', .6)                          # and what all of them give to the table


def lit(ob):
    """the glass of the lanterns glows by itself"""
    al, c = ob.data.color_attributes['Alb'].data, ob.data.color_attributes['Col'].data
    for a, q in zip(al, c):
        if max(abs(a.color[i] - GLASS[i]) for i in range(3)) < .004:
            q.color = (*hexc('#ffe7ae'), 1)


def evening_lamps():
    """small lamps on the lines between the masts, and light in front of the tents"""
    glow = glowing('lamp', 9, hexc('#ffc67a'))
    for x0, z0, x1, z1 in ((-12, -11.5, -5, -14), (5, -13, 12.5, -12), (-18, -17, -11, -19), (12, -20, 20, -17)):
        for i in range(12):
            t = (i + .5) / 12
            c = (x0 + (x1 - x0) * t, 3.0 - 1.1 * math.sin(t * math.pi), z0 + (z1 - z0) * t)
            lathe('bulb', [(.001, .09), (.09, 0), (.001, -.09)], 8, CREAM, mat=glow, warp=lambda x, y, z, c=c: (c[0] + x, c[1] + y, c[2] + z))
    for x, z in ((-7.1, -6.3), (7.1, -6.8), (-13, -11.5), (13, -12.4), (-3, -24), (3, -22.5), (-18, -8.6), (19, -8.6), (-10, -21), (10, -22)):
        light('POINT', (x, -.6, z), 80, '#ff9c4c', .3)


sun_and_sky(sun=(-.60, .80, .62), strength=3.1, sky=('#5fa4dc', '#d8ebf6'), sky_strength=.95)
sc.view_settings.exposure = 0

if mode in ('set', 'look'):
    g = ground()
    b = booth() + garlands() + props() + grass_tufts()
    t, more = table()
    t['loose'] = True
    orient([*b, *more, t, g])
    near = join(b + more, 'set')
if mode == 'look':
    if EVENING:
        dusk()
    fairground()
    if 'phone' in more_args:
        preview(out, 300, 640, eye=(0, 3.4, 12.5), at=(0, .95, 0), fov=42, samples=32)
    else:
        preview(out, 1100, 620, eye=(0, 2.75, 8.6), at=(0, 1.05, 0), samples=32)
if mode == 'set':
    g['part'] = 'ground'
    for light_of in ('Day', 'Evening'):
        if light_of == 'Evening':
            dusk()
        for ob, n in ((near, 160), (t, 160), (g, 128)):
            bake_light(ob, n if light_of == 'Day' else 2 * n)
            if light_of == 'Evening' and ob is near:
                lit(ob)
            keep_light(ob, light_of)
    write_glb(out, [near, t, g], normals=False, uvs=('table',), step=8, lights=('Day', 'Evening'))
if mode == 'sky':
    if EVENING:
        dusk(far=True)
    fairground()
    if EVENING:
        evening_lamps()
    c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
    bpy.context.collection.objects.link(c)
    c.location = B((0, 1.6, 9)); c.rotation_euler = (math.pi / 2, 0, 0)
    d = c.data
    d.type = 'PANO'; d.panorama_type = 'EQUIRECTANGULAR'
    d.longitude_min, d.longitude_max = math.radians(-75), math.radians(75)
    d.latitude_min, d.latitude_max = math.radians(-32), math.radians(28)
    sc.camera = c
    sc.render.resolution_x, sc.render.resolution_y = 1792, 717
    sc.cycles.samples, sc.cycles.use_denoising = 48, True
    sc.render.image_settings.file_format = 'JPEG'
    sc.render.image_settings.quality = 80
    sc.render.filepath = out
    bpy.ops.render.render(write_still=True)
    # softly out of focus and a little paler, so that the vessel stays the star
    im = bpy.data.images.load(out)
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)
    for ax in (0, 1):
        k = np.exp(-np.arange(-5, 6) ** 2 / (2 * 1.6 ** 2)); k /= k.sum()
        p = np.pad(a, [(5, 5) if i == ax else (0, 0) for i in range(3)], mode='edge')
        a = sum(np.take(p, range(i, i + a.shape[ax]), axis=ax) * k[i] for i in range(11))
    veil, k = ((.62, .42, .44), .06) if EVENING else ((.80, .88, .92), .14)
    a[..., :3] = a[..., :3] * (1 - k) + np.array(veil) * k
    im.pixels = a.astype(np.float32).ravel().tolist()
    im.save(filepath=out, quality=60)
    print('MODEL file', out, 'bytes', os.path.getsize(out))
