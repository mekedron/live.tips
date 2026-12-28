"""The Irish pub: a mahogany counter as the table, a dark niche in the back bar behind the
vessel, lit bottles and green tiles at its sides, a brass rail and a tap tower.

Blender -b --factory-startup --python pub.py -- set  ../src/stage3d/models/pub.glb
Blender -b --factory-startup --python pub.py -- look preview.png [phone]

`set` bakes the light of the lamps into every part; the stage shows them unlit. Parts:
  set     painted in the vertices
  wood    wears a grain            (u, v = (along the grain, across) / 40 + .5)
  tiles   glazed tiles             (u, v = (x or z, y) / 40 + .5)
  art     mirrors, painted by scenes/pub.js into one picture of 2 x 2 fields
  sign    the sign on the counter, from the same picture; the stage may leave it out
  glass   bottles, lit from behind; the stage adds the gloss
  brass   rails, taps and trims; only shaded here, the stage lights the metal live
  lamps   simply bright
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

detail('ball', 'jug', 'jugh', 'cloth', 'stripe', 'tooth', 'flute')

mode, out = out_path(0), out_path(1)
sc = reset()
MAHO, MAHO_D, MAHO_L = map(hexc, ('#6b3a22', '#3a1c12', '#875030'))
GREEN, GREEN_D, IRON = map(hexc, ('#1f6a4c', '#0f3528', '#1a1614'))
BRASS, CREAM = map(hexc, ('#c99a4a', '#efe2c4'))
GY, BZ, FZ = -2.5, -4.0, 12.5        # floor, back bar, front end (behind the audience's eye)
WX, CEIL = 5.3, 5.15                 # side walls, ceiling
NX, NY, NR = 1.98, 2.25, 1.02        # niche: half width, where its arch starts, its rise
CB, CF = -2.05, 1.22                 # counter: back and front edge
UV = lambda a, y: (a / 40 + .5, y / 40 + .5)
wood, rest, tiles, pics, sign, brass, glass, GLOW = [], [], [], [], [], [], [], []


def W(ob, along='x'):
    """grain along x, y or z"""
    f = {'x': lambda x, y, z: UV(x, y + z * 1.03), 'y': lambda x, y, z: UV(y, x + z * 1.03), 'z': lambda x, y, z: UV(z, y + x * 1.03)}[along]
    ob['grain'] = along
    wood.append(with_uv(ob, f))
    return ob


def wbox(c, s, col=MAHO, along='x', **k):
    """a board; its grain follows the place where it stands"""
    k.setdefault('bevel', 0)
    ob = box('board', c, s, col, **k)
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return W(ob, along)


def panel(x0, x1, y0, y1, z, col=MAHO, deep=.07, m=.11):
    """a raised field in a frame, facing the audience"""
    vs, fs, cs = [], [], []
    rings = [(0, 0), (m * .55, -deep), (m * 1.25, -deep), (m * 2.0, -.012)]
    for d, dz in rings:
        vs += [(x0 + d, y0 + d, z + dz), (x1 - d, y0 + d, z + dz), (x1 - d, y1 - d, z + dz), (x0 + d, y1 - d, z + dz)]
    for r in range(3):
        for i in range(4):
            a, b = r * 4 + i, r * 4 + (i + 1) % 4
            fs.append((a, b, b + 4, a + 4)); cs.append(mix(col, MAHO_D, (.55, .75, .2)[r]))
    fs.append((12, 13, 14, 15)); cs.append(col)
    return W(mesh('panel', vs, fs, lambda f, v: cs[f], smooth=False), 'y' if y1 - y0 > x1 - x0 else 'x')


# ------------------------------------------------------------------ the counter
def counter():
    # top: one long polished board with a rounded front edge
    prof = [(CB, -.16), (CB, -.02)] + [(CB + (CF - .10 - CB) * i / 6, -.02) for i in range(1, 7)] + \
           [(CF - .03, -.045), (CF, -.12), (CF - .03, -.195), (CF - .20, -.22)]
    n = len(prof) - 1
    W(surf('top', lambda u, v: ((u - .5) * 2 * WX, prof[min(n, round(v * n))][1], prof[min(n, round(v * n))][0]), 26, n,
           lambda u, v: MAHO, soft=True, flip=True))
    # front: frame, tall panels, skirting
    z = CF - .24
    W(surf('front', lambda u, v: ((u - .5) * 2 * WX, -.20 - v * 2.3, z - .08), 12, 5, MAHO_D, soft=False), 'x')
    wbox((0, -.31, z - .02), (2 * WX, .20, .14), MAHO_L, cuts=14)
    wbox((0, -2.36, z), (2 * WX, .30, .18), MAHO_D, cuts=14)
    P = 1.36
    for i in range(-4, 5):
        if i:                               # the middle field is the sign
            panel(i * P - P / 2 + (.32 if i == 1 else 0) + .10, i * P + P / 2 - (.32 if i == -1 else 0) - .10, -2.16, -.46, z)
        for s in ((-1, 1) if i == 0 else (0,)):
            x = s * (P / 2 + .32) if i == 0 else (i + .5 * (1 if i > 0 else -1)) * P
            wbox((x, -1.31, z), (.17, 1.86, .13), MAHO_L, 'y')
    # the sign: a painted board
    sign.append(art(0, lambda u, v: ((u - .5) * 1.78, -.50 - v * 1.60, z - .02), 8, 8))
    pics.remove(sign[0])
    # behind it a panel like the others, for a picture that has no room for the sign
    panel(-.87, .87, -2.16, -.46, z - .045)
    # brass: hand rail, foot rail, a thin inlay along the top
    for y, zz, r in ((-.42, CF + .13, .042), (-2.08, CF + .34, .052)):
        brass.append(tube('rail', [((i / 6 - .5) * 2 * WX, y, zz) for i in range(7)], r, 10, BRASS))
        for i in range(-4, 5):
            x = (i + .5 * (1 if i > 0 else -1)) * P if i else None
            for x in ((x,) if i else (-1.0, 1.0)):
                brass.append(tube('arm', [(x, y - .03, z + .05), (x, y - .03, (z + zz) / 2), (x, y, zz)], .028, 6, BRASS))
                brass.append(lathe('ball', [(.001, .072), (.062, .03), (.062, -.03), (.001, -.072)], 8, BRASS, warp=lambda a, b, c, x=x, y=y, zz=zz: (x + a, y + b, zz + c)))


# ------------------------------------------------------------------ the back bar
def art(i, f, nu, nv):
    """fields of the painted picture, from the top left"""
    c, r = i % 2, i // 2
    ob = surf('art', f, nu, nv, (.8, .8, .8))
    l = ob.data.uv_layers.new(name='UV')
    for lp in ob.data.loops:
        k = lp.vertex_index
        l.data[lp.index].uv = ((c + .01 + k % (nu + 1) / nu * .98) / 2, 1 - (r + .01 + k // (nu + 1) / nv * .98) / 2)
    pics.append(ob)
    return ob


def arch(u, grow=0.0):
    """the niche's outline from the lower left over the top to the lower right"""
    w, h, y0 = NX + grow, NR + grow, -.9
    leg, L = NY - y0, 2 * (NY - y0) + 3.4
    d = u * L
    if d < leg:
        return -w, y0 + d
    if d > L - leg:
        return w, y0 + L - d
    a = math.pi * (1 - (d - leg) / 3.4)
    return w * math.cos(a), NY + h * math.sin(a)


def niche():
    # inside: dark green cloth-like panelling that fades to black at the top
    deep = 1.05
    c0, c1 = hexc('#17392c'), hexc('#0c1d17')
    def rev(u, v):
        x, y = arch(u)
        return (x, y, BZ + .02 - v * deep)
    rest.append(surf('reveal', rev, 28, 2, lambda u, v: mix(MAHO_D, hexc('#160c09'), .4 + .5 * v), soft=True, flip=True))
    def back(u, v):
        x = (u - .5) * 2 * (NX + .1)          # a little larger than the opening: no light gets past it
        top = NY + .1 + (NR + .06) * math.sqrt(max(0, 1 - (x / (NX + .1)) ** 2))
        return (x, -.9 + v * (top + .9), BZ - deep)
    rest.append(surf('inside', back, 14, 8, lambda u, v: mix(c0, c1, ss(.1, .8, v)), soft=True))
    # moulding around the opening
    for grow, r, dz, c in ((.05, .07, .05, MAHO_L), (.17, .045, .08, MAHO)):
        ob = tube('mould', [(*arch(i / 32, grow), BZ + dz) for i in range(33)], r, 5, c, axis=(0, 0, 1))
        l = ob.data.uv_layers.new(name='UV')         # the grain runs along the arch
        for lp in ob.data.loops:
            i, j = divmod(lp.vertex_index, 5)
            l.data[lp.index].uv = UV(i * .30, j * .05 + grow * 3)
        wood.append(ob)
    key = box('key', (0, NY + NR + .14, BZ + .13), (.30, .42, .20), MAHO_L, bevel=.03)
    rest.append(key)


def wall():
    """wood above and beside the arch, up to the cornice"""
    top = 3.90
    def f(u, v):
        x, y = arch(u, .12)
        if y < NY + .001:
            return (x + math.copysign(.24, x) * v, y, BZ + .03)
        # rays out to a rectangle
        X, Y = NX + .36, top
        dx, dy = x, y - NY
        k = min(X / abs(dx) if abs(dx) > 1e-4 else 1e9, (Y - NY) / dy if dy > 1e-4 else 1e9)
        return (x + (dx * k - dx) * v, y + (dy * k - dy) * v, BZ + .03)
    W(surf('field', f, 32, 4, lambda u, v: mix(MAHO, MAHO_D, ss(2.4, 3.6, f(u, v)[1])), soft=True), 'x')
    for s in (-1, 1):                       # the last strip up to the side wall
        W(surf('strip', lambda u, v, s=s: (s * (4.44 + u * (WX - 4.42)), -1.0 + v * 4.8, BZ - .02), 3, 8, lambda u, v: mix(MAHO, MAHO_D, .4 + .4 * v), soft=True, flip=s < 0), 'y')
    # pilasters
    for x in (NX + .27, 4.62):
        for s in (-1, 1):
            wbox((s * x, 1.42, BZ + .12), (.30, 4.6, .20), MAHO, 'y')
            for d in (-.075, 0, .075):
                rest.append(surf('flute', lambda u, v, x=s * x + d: (x + (u - .5) * .03, .55 + v * 2.55, BZ + .224), 1, 4, MAHO_D))
            wbox((s * x, 3.38, BZ + .15), (.40, .13, .30), MAHO_L)
            wbox((s * x, .30, BZ + .15), (.38, .16, .27), MAHO_L)
    # cornice: steps, a row of teeth, a dark frieze that carries the amount
    for y, h, d, c in ((3.62, .16, .34, MAHO), (3.90, .10, .56, MAHO_L), (4.00, .10, .68, MAHO)):
        wbox((0, y, BZ + d / 2 - .1), (2 * WX, h, d), mix(c, MAHO_D, .45), cuts=10)
    for i in range(-17, 18):
        rest.append(box('tooth', (i * .30, 3.765, BZ + .22), (.16, .11, .16), mix(MAHO, MAHO_D, .5), bevel=0))
    W(surf('frieze', lambda u, v: ((u - .5) * 2 * WX, 4.0 + v * 1.3, BZ - .02), 20, 4, lambda u, v: mix(MAHO_D, hexc('#1c0e0a'), v), soft=True))


SHAPES = {   # bottle outlines (r, y), height 1
    'whiskey': [(.13, 0), (.135, .56), (.10, .66), (.045, .73), (.042, .95)],
    'wine': [(.12, 0), (.12, .52), (.095, .62), (.04, .74), (.036, .95)],
    'round': [(.13, 0), (.175, .10), (.18, .25), (.14, .42), (.05, .54), (.042, .95)],
    'tall': [(.095, 0), (.095, .62), (.07, .72), (.034, .80), (.032, .95)],
}
TINTS = [hexc(c) for c in ('#b9651c', '#2f7a3c', '#8c3a14', '#d9b27a', '#1f5a44', '#a4481a', '#cfc7a4', '#5a2010')]


def half(name, prof, n, col, at):
    """the front half of a turned shape: things on a shelf are never seen from behind"""
    m = len(prof) - 1
    return surf(name, lambda u, v: at(-math.cos(u * math.pi) * prof[round(v * m)][0], prof[round(v * m)][1], math.sin(u * math.pi) * prof[round(v * m)][0]), n, m, col, soft=callable(col))


def bottle(x, y, z, shape, h, tint, k):
    prof = SHAPES[shape]
    P = [(r * h * .92, q * h) for r, q in prof]
    at = lambda a, b, c: (x + a, y + b, z + c)
    glass.append(half('bottle', P, 6, lambda u, v: mix(tint, (1, .72, .36), .10 + .22 * (1 - v)), at))
    rest.append(half('cap', [(P[-2][0] * 1.12, h * .90), (P[-2][0] * 1.12, h * 1.02)], 4, (IRON, hexc('#7c1f1c'), hexc('#1d4a38'))[k % 3], at))
    if shape != 'round' or k % 2:
        r = P[1][0] * 1.03
        lo, hi = (.14, .44) if shape != 'round' else (.12, .30)
        if shape == 'round':
            r = .18 * h * .92 * 1.03
        col = (CREAM, hexc('#d9c08a'), hexc('#e8e0d0'), hexc('#b9402f'))[k % 4]
        ob = surf('label', lambda u, v: at(math.sin((u - .5) * 2.0) * r, h * (lo + (hi - lo) * v), math.cos((u - .5) * 2.0) * r), 4, 1, col)
        rest.append(ob)


def bays():
    """left and right: tiles below, three lit shelves above"""
    x0, x1 = NX + .42, 4.47
    for s in (-1, 1):
        X = lambda u: s * (x0 + u * (x1 - x0))
        # warm light behind the bottles
        def lit(u, v):
            return (X(u), .72 + v * 2.88, BZ - .24)
        def warm(u, v):
            f = (v * 2.88 / .93) % 1        # brightest just above each shelf
            return mix(hexc('#c9772c'), hexc('#4a1d0b'), ss(0, .9, f) * .85 + .15 * abs(u - .5) * 2)
        GLOW.append(surf('lit', lit, 6, 15, warm, soft=True, flip=s < 0))
        for i in range(3):
            y = .72 + i * .93
            wbox((s * (x0 + x1) / 2, y - .035, BZ - .02), (x1 - x0, .07, .50), MAHO_L, cuts=5)
            brass.append(tube('lip', [(X(j / 4), y + .035, BZ + .225) for j in range(5)], .012, 5, BRASS))
            x, k = x0 + .16, i * 5 + (0 if s < 0 else 3)
            while x < x1 - .12:
                sh = ('whiskey', 'tall', 'wine', 'round', 'whiskey', 'wine', 'round')[k % 7]
                h = {'whiskey': .62, 'tall': .74, 'wine': .72, 'round': .56}[sh] * (1 + .05 * math.sin(k * 2.3))
                bottle(s * x, y, BZ + .0 + .05 * math.sin(k * 1.7), sh, h, TINTS[(k * 5 + i) % 8], k)
                x += .315 + .03 * math.sin(k)
                k += 1
        wbox((s * (x0 + x1) / 2, .48, BZ + .10), (x1 - x0 + .1, .10, .62), MAHO_L, cuts=5)
        # glazed tiles under the shelves
        tiles.append(with_uv(surf('tile', lambda u, v: (X(u), -1.0 + v * 1.45, BZ + .02), 10, 7, GREEN, soft=False, flip=s < 0), lambda x, y, z: UV(x, y)))


# ------------------------------------------------------------------ the room around it
def room():
    # side walls: tiles up to the dado, dark green above
    for s in (-1, 1):
        zf = lambda u: BZ + u ** 1.25 * (FZ - BZ)
        tiles.append(with_uv(surf('tile', lambda u, v, s=s: (s * WX, GY + v * 3.6, zf(u)), 22, 7, GREEN, flip=s > 0), lambda x, y, z: UV(z, y)))
        W(surf('dado', lambda u, v, s=s: (s * (WX - .09 * math.sin(v * math.pi)), 1.10 + v * .16, zf(u)), 14, 2, MAHO_L, flip=s > 0), 'z')
        rest.append(surf('upper', lambda u, v, s=s: (s * WX, 1.26 + v * (CEIL - 1.26), zf(u)), 16, 6, lambda u, v: mix(hexc('#2c4a3c'), hexc('#10201a'), v), soft=True, flip=s > 0))
        # an etched mirror in a wide frame
        art(1 if s < 0 else 2, lambda u, v, s=s: (s * (WX - .05), 3.02 - v * 1.45, -1.55 + s * (u - .5) * 2.1), 6, 6)
        for a, b in (((s * (WX - .06), 3.10, -1.55), (.12, .16, 2.42)), ((s * (WX - .06), 1.49, -1.55), (.12, .16, 2.42)),
                     ((s * (WX - .06), 2.295, -2.68), (.12, 1.46, .16)), ((s * (WX - .06), 2.295, -.42), (.12, 1.46, .16))):
            wbox(a, b, MAHO_L, 'z' if b[2] > 1 else 'y')
        # globes on brass arms, at the pilasters
        x, y, z = s * (NX + .27), 2.62, BZ + .52
        brass.append(tube('arm', [(x, y - .34, BZ + .22), (x, y - .40, BZ + .36), (x, y - .30, z), (x, y - .16, z)], .024, 6, BRASS))
        brass.append(lathe('cup', [(.03, -.20), (.10, -.15), (.115, -.09)], 12, BRASS, warp=lambda a, b, c, p=(x, y, z): (p[0] + a, p[1] + b, p[2] + c)))
        GLOW.append(lathe('globe', [(max(.001, .15 * math.sin(i / 14 * 2.5)), .15 * math.cos(i / 14 * 2.5)) for i in range(15)], 26, hexc('#ffd79a'), warp=lambda a, b, c, p=(x, y, z): (p[0] + a, p[1] + b, p[2] + c)))
        pt = bpy.data.lights.new('globe', 'POINT'); pt.energy, pt.shadow_soft_size, pt.color = 26, .16, hexc('#ffc98a')
        o = bpy.data.objects.new('globe', pt); bpy.context.collection.objects.link(o); o.location = B((x, y, z + .05))
        # enamel lamps over the two ends of the counter
        lx, ly, lz = s * 3.35, 3.05, -.75
        rest.append(lathe('shade', [(.045, .36), (.06, .24), (.20, .19), (.36, .06), (.40, 0)], 20, GREEN, warp=lambda a, b, c, p=(lx, ly, lz): (p[0] + a, p[1] + b, p[2] + c)))
        GLOW.append(lathe('disc', [(.001, .05), (.20, .05), (.335, .03)], 14, hexc('#ffe2ae'), warp=lambda a, b, c, p=(lx, ly, lz): (p[0] + a, p[1] + b, p[2] + c)))
        rest.append(tube('cord', [(lx, ly + .3, lz), (lx, CEIL, lz)], .014, 4, IRON))
        sp = bpy.data.lights.new('pendant', 'SPOT'); sp.energy, sp.spot_size, sp.spot_blend, sp.shadow_soft_size, sp.color = 170, math.radians(118), .7, .22, hexc('#ffd6a0')
        o = bpy.data.objects.new('pendant', sp); bpy.context.collection.objects.link(o); o.location = B((lx, ly - .02, lz))
    # ceiling: dark boards between beams
    W(surf('ceil', lambda u, v: ((u - .5) * 2 * WX, CEIL, BZ + v * (FZ - BZ)), 6, 10, hexc('#2a1610'), flip=False), 'z')
    for i in range(6):
        wbox((0, CEIL - .14, BZ + 1.2 + i * 2.6), (2 * WX, .28, .26), hexc('#341a12'), cuts=10)
    # floor: small tiles in cream and green
    vs, fs, cs = [], [], []
    S = .62
    for i in range(-9, 9):
        for j in range(15):
            x, z = i * S, -.2 + j * S
            b = len(vs)
            vs += [(x + .008, GY, z + .008), (x + S - .008, GY, z + .008), (x + S - .008, GY, z + S - .008), (x + .008, GY, z + S - .008)]
            fs.append((b, b + 3, b + 2, b + 1)); cs.append(mix(hexc('#8d8268'), hexc('#7a6f58'), rnd.random()) if (i + j) % 2 else mix(GREEN_D, hexc('#0b241c'), rnd.random()))
    rest.append(mesh('floor', vs, fs, lambda f, v: cs[f], smooth=False))
    rest.append(surf('joint', lambda u, v: ((u - .5) * 12, GY - .01, -.2 + v * 9.3), 2, 6, hexc('#120f0c'), flip=True))


# ------------------------------------------------------------------ things on the counter
def taps(x, z):
    """a brass column with a cross bar and three handles"""
    at = lambda a, b, c: (x + a, b, z + c)
    for d in (-.36, .36):
        brass.append(lathe('base', [(.13, .035), (.18, .02), (.185, -.02)], 14, BRASS, warp=lambda a, b, c, d=d: at(a + d, b, c)))
    for d in (-.36, .36):
        brass.append(lathe('col', smooth_profile([(.13, -.02), (.12, .04), (.075, .12), (.065, .5), (.075, .98), (.10, 1.04)], 10), 14, BRASS, warp=lambda a, b, c, d=d: at(a + d, b, c)))
    brass.append(tube('bar', [at((i / 4 - .5) * 1.34, 1.14, 0) for i in range(5)], .115, 14, BRASS))
    for s in (-1, 1):
        brass.append(lathe('end', [(.001, .10), (.07, .08), (.125, .02), (.135, 0), (.115, -.02)], 14, BRASS, warp=lambda a, b, c, s=s: at(s * (.67 + b), 1.14 + a, c)))
    for i, c in enumerate((GREEN, CREAM, hexc('#7c1f1c'))):
        d = (i - 1) * .42
        brass.append(tube('spout', [at(d, 1.12, .08), at(d, 1.12, .24), at(d, 1.03, .30), at(d, .86, .30)], .034, 8, BRASS))
        brass.append(tube('stem', [at(d, 1.18, .16), at(d, 1.33, .19)], .024, 6, BRASS))
        rest.append(lathe('handle', smooth_profile([(.030, 0), (.045, .04), (.040, .14), (.062, .30), (.066, .40), (.001, .46)], 6), 8, c, warp=lambda a, b, e, d=d: at(d + a, 1.32 + b, .20 + e + b * .14)))
        rest.append(lathe('badge', [(.001, .035), (.085, .03), (.10, 0)], 12, c, warp=lambda a, b, e, d=d: at(d + a, 1.14 + e, .10 + b)))
    rest.append(box('drip', at(0, .0, .30), (1.24, .05, .38), hexc('#3a3633'), bevel=0))
    for i in range(9):
        rest.append(surf('slot', lambda u, v, d=(i - 4) * .125: at(d + (u - .5) * .05, .027, .15 + v * .30), 1, 1, IRON))


def clean_glasses(x, z):
    """a cloth with a few clean glasses turned upside down, and a jug"""
    rest.append(box('cloth', (x, -.008, z), (1.0, .026, .62), hexc('#3c7a5e'), bevel=0, ry=.06))
    for d in (-.17, .17):
        rest.append(box('stripe', (x, .007, z + d), (1.0, .004, .05), CREAM, bevel=0, ry=.06))
    at = lambda a, b, c: (x - .08 + a, b, z - .05 + c)
    brass.append(lathe('jug', smooth_profile([(.001, .012), (.19, .015), (.23, .14), (.21, .34), (.14, .52), (.125, .62), (.16, .72)], 14), 18, hexc('#c26a3c'), warp=at))
    brass.append(tube('jugh', [at(-.13, .62, 0), at(-.27, .60, 0), at(-.32, .42, 0), at(-.22, .24, 0)], .024, 7, hexc('#c26a3c'), axis=(0, 0, 1)))


def lights():
    for s in (-1, 1):                       # a soft fill from the front keeps the shape of the counter
        l = bpy.data.lights.new('fill', 'AREA'); l.energy, l.size, l.color = 150, 3, hexc('#ffdcb0')
        o = bpy.data.objects.new('fill', l); bpy.context.collection.objects.link(o)
        o.location = B((s * 3.0, 3.9, 6.0)); o.rotation_euler = (Vector(B((0, -.8, 0))) - Vector(o.location)).to_track_quat('-Z', 'Y').to_euler()
    # light on the counter, where the vessel stands; its lamp is out of the picture
    l = bpy.data.lights.new('spot', 'SPOT'); l.energy, l.spot_size, l.spot_blend, l.shadow_soft_size, l.color = 330, math.radians(46), 1, .3, hexc('#ffe0b4')
    o = bpy.data.objects.new('spot', l); bpy.context.collection.objects.link(o); o.location = B((.6, 5.0, 2.6))
    o.rotation_euler = (Vector(B((0, 0, .1))) - Vector(o.location)).to_track_quat('-Z', 'Y').to_euler()
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (.16, .12, .09, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = .32


counter(); niche(); wall(); bays(); room()
taps(2.95, -1.45)
clean_glasses(-3.0, -1.5)
lights()

# what glows also lights its neighbours while baking
gm = bpy.data.materials.new('glow'); gm.use_nodes = True
a = gm.node_tree.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Alb'
p = next(x for x in gm.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
gm.node_tree.links.new(a.outputs['Color'], p.inputs['Emission Color'])
p.inputs['Emission Strength'].default_value = 1.6
for ob in GLOW:
    ob.data.materials.clear(); ob.data.materials.append(gm)

if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3:
        preview(out, 390, 844, eye=(0, 3.4, 11.5), at=(0, 1.15, 0), fov=42, samples=20)
    else:
        preview(out, 1100, 700, eye=(0, 2.4, 6.6), at=(0, 1.15, 0), samples=20)
else:
    parts = {'set': rest, 'wood': wood, 'tiles': tiles, 'art': pics, 'sign': sign, 'glass': glass, 'brass': brass, 'lamps': GLOW}
    orient([o for obs in parts.values() for o in obs], eye=(0, 1.8, 6.5))
    M = {k: join(obs, k) for k, obs in parts.items()}
    for k in ('sign', 'set', 'wood', 'tiles', 'art'):
        bake_light(M[k], 220)
        M['sign'].hide_render = True         # what lies behind it is baked as if it were not there
    bake_ao(M['brass'], 96, floor=.30)
    for k in ('glass', 'lamps'):
        me = M[k].data
        at = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
        for i, d in enumerate(at.data):
            d.color = me.color_attributes['Alb'].data[i].color
    soften(M['tiles'], 3); soften(M['art'], 4); soften(M['sign'], 4); soften(M['wood'], 4, flat=True); soften(M['set'], 3, flat=True)
    write_glb(out, [M[k] for k in parts], normals=('glass', 'brass'), uvs=('wood', 'tiles', 'art', 'sign'), step=8)
