"""Cosy café in the evening: a long walnut table in front of a tall dark window, blue-green
walls, a coffee machine at one side, shelves and a sleeping cat at the other.

Blender -b --factory-startup --python cafe.py -- set  ../src/stage3d/models/cafe.glb
Blender -b --factory-startup --python cafe.py -- look preview.png [phone]

`set` bakes the light of the lamps into every part; the stage shows them unlit. Parts:
  set    painted in the vertices
  wood   table, frames and shelves, wears a grain   (u, v = (along the grain, across) / 40 + .5)
  art    the two framed pictures                    (fields of the picture that cafe.js paints)
  view   the town behind the window, unlit          (a field of the same picture)
  lamps  simply bright
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

detail('cup', 'ear', 'plate', 'berry', 'steam', 'bracket')

mode, out = out_path(0), out_path(1)
sc = reset()
WALL, PANEL, PANEL_D, RAIL = map(hexc, ('#2f7f80', '#1f5c60', '#123c40', '#2a6d70'))
WALNUT, WALNUT_D, OAK, BRASS, CREAM = map(hexc, ('#4a2f20', '#2a1a12', '#7a5233', '#b98a45', '#e6dcc6'))
TILE_A, TILE_B, STEEL, INK = map(hexc, ('#36413f', '#1b2322', '#9aa3a6', '#17191b'))
WARM = hexc('#ffd08a')
GY, WZ = -2.5, -3.7                                   # floor, wall
F_VIEW, F_CUP, F_BUN = (0, 0, .5, 1), (.5, 0, .75, 1), (.75, 0, 1, 1)
rest, wood, art, view, GLOW = [], [], [], [], []
add = rest.append
UV = lambda a, b: (a / 40 + .5, b / 40 + .5)


def plank(c, s, col, along=0, bevel=.012, cuts=0, seed=0.0):
    """a wooden bar whose grain runs along its long side"""
    ob = box('wood', c, s, col, bevel=bevel, cuts=cuts)
    bpy.context.view_layer.update()
    m = ob.matrix_world
    def uv(x, y, z):
        p = (x + c[0], y + c[1], z + c[2])
        q = [i for i in range(3) if i != along]
        return UV(p[along] + seed, p[q[0]] + p[q[1]])
    with_uv(ob, uv); wood.append(ob)
    return ob


def table():
    X, Z0, Z1, n = 3.34, -1.50, 1.16, 5
    for i in range(n):
        z0, z1 = Z0 + (Z1 - Z0) * i / n, Z0 + (Z1 - Z0) * (i + 1) / n
        ob = surf('top', lambda u, v: ((u - .5) * 2 * X, -.02, z0 + .006 + v * (z1 - z0 - .012)), 22, 2, mix(WALNUT, WALNUT_D, .15 + .5 * rnd.random()))
        wood.append(with_uv(ob, lambda x, y, z, i=i: UV(x + i * 4.1, z)))
    add(surf('gap', lambda u, v: ((u - .5) * 2 * X, -.032, Z0 + v * (Z1 - Z0)), 2, 1, hexc('#080504')))
    e = surf('edge', rect(-X, X, -.02, -.18, Z1), 22, 2, lambda u, v: mix(OAK, WALNUT, .35 + .5 * v))
    wood.append(with_uv(e, lambda x, y, z: UV(x, y)))
    for s in (-1, 1):
        e = surf('edge', lambda u, v, s=s: (s * X, -.02 - .16 * v, Z1 - u * (Z1 - Z0)), 4, 1, WALNUT)
        wood.append(with_uv(e, lambda x, y, z: UV(z, y)))
    e = surf('apron', rect(-X + .22, X - .22, -.18, -.62, Z1 - .16), 20, 3, WALNUT_D)
    wood.append(with_uv(e, lambda x, y, z: UV(x + 9, y)))
    for s in (-1, 1):
        for z in (Z1 - .32, Z0 + .3):
            prof = [(.17, -.60), (.17, -.95), (.10, -1.0), (.15, -1.08), (.16, -1.3), (.09, -1.9), (.12, -2.0), (.09, GY)]
            add(lathe('leg', prof, 8, WALNUT, warp=lambda a, b, c, s=s, z=z: (s * (X - .42) + a, b, z + c)))


def floor():
    w, n, m = .92, 14, 11
    for i in range(n):
        for j in range(m):
            x0, z0 = (i - n / 2) * w, 5.4 - (j + 1) * w
            if z0 < WZ - w or (abs(x0 + w / 2) > 6 and z0 > 3):
                continue
            c = TILE_A if (i + j) % 2 else TILE_B
            k = .85 + .3 * rnd.random()
            add(surf('tile', lambda u, v: (x0 + u * (w - .02), GY, max(WZ, z0 + v * (w - .02))), 1, 1, tuple(q * k for q in c)))
    add(surf('joint', lambda u, v: ((u - .5) * 15, GY - .01, WZ + v * 9.6), 1, 1, hexc('#0a0d0e')))


def wall(s):
    """from the window to the corner and round it"""
    g = lambda x0, x1, y1, y0, z, nu, nv, c, name='wall': add(surf(name, lambda u, v: (s * (x0 + u * (x1 - x0)), y1 + v * (y0 - y1), z), nu, nv, c, soft=callable(c)))
    X0, X1, DADO = 2.02, 6.6, .28
    g(X0, X1, 7.2, DADO, WZ, 12, 13, WALL)
    for i in range(9):                                 # boards of the panelling
        a, b = X0 + (X1 - X0) * i / 9, X0 + (X1 - X0) * (i + 1) / 9
        g(a + .02, b - .02, DADO, GY, WZ + .03, 2, 5, PANEL, 'panel')
        g(a - .02, a + .02, DADO, GY, WZ + .005, 1, 2, PANEL_D, 'panel')
    add(box('rail', (s * (X0 + X1) / 2, DADO + .03, WZ + .07), (X1 - X0, .10, .14), RAIL, bevel=0, cuts=9))
    add(surf('side', lambda u, v: (s * X1, 7.2 + v * (GY - 7.2), WZ + u * 8), 5, 7, mix(WALL, PANEL, .5)))


def window():
    """tall and dark, with no bar behind the vessel; the town is far away and low"""
    X, Y0, Y1 = 1.80, -.95, 7.0
    view.append(pictured(F_VIEW, rect(-2.6, 2.6, 7.4, -1.5, WZ - 1.1), 1, 1))
    for s in (-1, 1):
        plank((s * (X + .11), (Y0 + Y1) / 2, WZ + .06), (.22, Y1 - Y0, .22), OAK, along=1, seed=s)
        plank((s * (X - .03), (Y0 + Y1) / 2, WZ - .03), (.09, Y1 - Y0, .12), WALNUT, along=1, bevel=0, seed=3)
        # a linen curtain drawn to the side
        n = 22
        def f(u, v):
            fold = math.sin(u * TAU * 4.2 + s) * .05 * (1 + .3 * v)
            w = .52 - .20 * ss(.0, .62, v) + .16 * ss(.62, 1, v)
            return (s * (X + .16 + .50 - w + u * w * 1.0), 7.1 + v * (-.4 - 7.1), WZ + .30 + fold)
        add(surf('curtain', f, n, 7, lambda u, v: mix(hexc('#8a3f2e'), hexc('#5a2219'), .5 + .5 * math.sin(u * TAU * 4.2 + s)), soft=True))
        add(tube('tie', [(s * (X + .32), 2.44, WZ + .26), (s * (X + .5), 2.38, WZ + .42), (s * (X + .68), 2.46, WZ + .26)], .035, 6, BRASS))
    plank((0, Y0 - .02, WZ + .12), (2 * X + .6, .12, .42), OAK, bevel=.02, cuts=6)


def shelf(x0, x1, y, z=WZ + .28):
    plank(((x0 + x1) / 2, y, z), (x1 - x0, .07, .50), OAK, cuts=6, bevel=0, seed=y)
    for x in (x0 + .25, x1 - .25):
        add(tube('bracket', [(x, y - .04, z + .16), (x, y - .10, z + .05), (x, y - .28, z - .22), (x, y - .04, z - .22)], .018, 4, BRASS, axis=(1, 0, 0)))
    return y + .035


def cup(x, y, z, s=1.0, col=CREAM, turn=0.0, saucer=False):
    P = lambda a, b, c: (x + a * s, y + b * s, z + c * s)
    if saucer:
        add(lathe('saucer', [(.001, .01), (.10, .012), (.19, .045), (.19, .035), (.10, 0)], 14, col, warp=P))
    add(lathe('cup', [(.07, .02), (.115, .09), (.14, .22), (.125, .22), (.001, .12)], 9, col, warp=P))
    c, q = math.cos(turn), math.sin(turn)
    add(tube('ear', [P((.13 + a) * c, b, (.13 + a) * q) for a, b in ((0, .19), (.075, .18), (.08, .10), (-.01, .07))], .016 * s, 4, col, axis=(-q, 0, c)))


def jar(x, y, z, h, r, col, lid=OAK):
    P = lambda a, b, c: (x + a, y + b, z + c)
    add(lathe('jar', [(r * .95, 0), (r, h * .1), (r, h * .8), (r * .8, h * .9)], 12, col, warp=P))
    add(lathe('lid', [(r * .86, h * .88), (r * .86, h), (.001, h * 1.01)], 10, lid, warp=P))
    add(lathe('knob', [(.045, h), (.045, h + .04), (.001, h + .06)], 6, lid, warp=P))


def leaf(p, d, l, w, col, sag=.35):
    """one leaf, folded along its middle"""
    p, d = Vector(p), Vector(d).normalized()
    side = d.cross(Vector((0, 1, 0)))
    side = side.normalized() if side.length > .01 else Vector((1, 0, 0))
    up = side.cross(d)
    def f(u, v):
        k = (u - .5) * 2
        wd = w * math.sin(math.pi * min(1, .06 + .94 * v) ** .8)
        return tuple(p + d * (l * v) + side * (k * wd) + up * (abs(k) * wd * .35) + Vector((0, -sag * l * v * v, 0)))
    ob = surf('leaf', f, 2, 4, lambda u, v: mix(col, hexc('#8fc46a'), .22 if u < .5 else 0), smooth=False)
    ob['loose'] = True
    add(ob)


def pot(x, y, z, r, h, col):
    P = lambda a, b, c: (x + a, y + b, z + c)
    add(lathe('pot', [(r * .7, 0), (r * .92, h * .78), (r, h * .78), (r, h), (r * .85, h), (r * .82, h * .88), (.001, h * .9)], 10, lambda u, v: hexc('#1c130c') if v > .84 else col, warp=P))


def bush(x, y, z, n, l, w, col, up=(.2, 1.0), sag=.45):
    for i in range(n):
        a = i * 2.4 + rnd.random() * .4
        e = up[0] + (up[1] - up[0]) * ((i * .618) % 1)
        leaf((x, y, z), (math.cos(a) * math.cos(e), math.sin(e), math.sin(a) * math.cos(e)), l * (.75 + .5 * rnd.random()), w, mix(col, hexc('#123a22'), .5 * rnd.random()), sag)


def trailing(x, y, z, dx):
    """a plant that hangs over the edge of its shelf"""
    for i, k in enumerate((-1, .1, 1)):
        q = [(x + k * .10 + dx * t * .1, y + .10 - (t ** 1.6) * (.55 + .22 * (i % 2)), z + .22 + .12 * math.sin(min(1, t * 2) * 1.5)) for t in (0, .25, .5, .75, 1)]
        add(tube('vine', q, .01, 3, hexc('#2f5b30')))
        for j, p in enumerate(q[1:]):
            for s in (-1, 1):
                leaf(p, (s * .9, -.3, .5), .17, .055, hexc('#4c8a44'))


def left():
    """a sideboard with a sleeping cat, shelves with cups, jars and plants"""
    x0, x1, top = -5.9, -2.35, -.18
    plank(((x0 + x1) / 2, top - .05, WZ + .62), (x1 - x0, .10, 1.10), OAK, cuts=8)
    add(surf('front', rect(x0 + .06, x1 - .06, top - .10, GY, WZ + 1.10), 8, 5, hexc('#234c50')))
    for s, x in ((1, x1 - .06), (-1, x0 + .06)):
        add(surf('end', lambda u, v: (x, top - .10 + v * (GY - top + .10), WZ + .06 + u * 1.04), 2, 4, hexc('#1d4246')))
    cat(-3.08, top, WZ + .74)
    jar(-4.05, top, WZ + .50, .50, .19, hexc('#c98a3a')); jar(-4.52, top, WZ + .55, .40, .17, hexc('#7a3b22')); jar(-4.98, top, WZ + .50, .60, .20, hexc('#d9c79c'))
    a = shelf(-5.7, -2.55, 1.18); b = shelf(-5.7, -2.55, 2.28)
    for i, c in enumerate(('#e6dcc6', '#d98a5a', '#e6dcc6', '#6fb0a6')):
        cup(-2.85 - i * .40, a, WZ + .34, .98, hexc(c), turn=.5 + .3 * i)
    pot(-4.75, a, WZ + .32, .17, .26, hexc('#c4663c')); bush(-4.75, a + .24, WZ + .32, 9, .42, .07, hexc('#4c9048'))
    jar(-5.30, a, WZ + .32, .38, .15, hexc('#a8502e'))
    pot(-2.92, b, WZ + .32, .17, .24, CREAM); trailing(-2.92, b + .16, WZ + .32, -1); bush(-2.92, b + .22, WZ + .32, 7, .28, .06, hexc('#5a9a4c'))
    for i, h in enumerate((.42, .52, .36)):
        jar(-3.48 - i * .42, b, WZ + .32, h, .15, hexc(('#d9c79c', '#8a4a26', '#c98a3a')[i]))
    for i in range(3):                                   # a pile of saucers
        add(lathe('plate', [(.001, 0), (.12, 0), (.22, .05), (.12, .01)], 12, hexc('#6fb0a6') if i == 1 else CREAM, warp=lambda p, q, c, i=i: (-4.95 + p, b + .02 + i * .045 + q, WZ + .32 + c)))


def cat(x, y, z, k=1.18):
    """asleep, curled up on a cushion"""
    P = lambda a, b, c: (x + a * k, y + b * k, z + c * k)
    fur, dark, white = hexc('#6d7280'), hexc('#3a3d48'), hexc('#e9e4da')
    add(lathe('cushion', smooth_profile([(.001, 0), (.44, .01), (.50, .06), (.44, .11), (.001, .10)], 6), 14, hexc('#c9b48c'), warp=P))
    stripe = lambda u, v: dark if math.sin(u * TAU * 6) > .5 and v > .3 else fur
    add(lathe('cat', smooth_profile([(.001, .0), (.30, .02), (.37, .14), (.29, .27), (.13, .33), (.001, .335)], 7), 18, stripe, warp=lambda a, b, c: P(a - .04, .09 + b, c * .8)))
    H = lambda a, b, c: P(.24 + a, .27 + b, .20 + c)
    add(lathe('head', smooth_profile([(.001, -.13), (.11, -.10), (.155, 0), (.11, .10), (.001, .12)], 6), 12, fur, warp=lambda a, b, c: H(a * 1.08, b, c)))
    add(lathe('nose', smooth_profile([(.001, -.05), (.07, -.02), (.06, .03), (.001, .05)], 4), 8, white, warp=lambda a, b, c: H(a, -.05 + b, .125 + c)))
    add(box('tip', H(0, -.02, .195), (.034, .022, .02), hexc('#d98a86'), bevel=0))
    for s in (-1, 1):
        a = s * .10
        ob = mesh('earC', [H(a - .065, .06, .03), H(a + .065, .06, .03), H(a + s * .03, .25, .0), H(a, .06, -.05)], [(0, 1, 2), (1, 3, 2), (3, 0, 2)], lambda f, v: hexc('#c98f8c') if f == 0 else dark, smooth=False); ob['solid'] = True; add(ob)
        add(tube('eye', [H(s * .07 - .03, .03, .148), H(s * .07, .015, .158), H(s * .07 + .03, .03, .148)], .008, 3, INK))
    add(tube('tail', [P(-.38, .14, .02), P(-.30, .13, .25), P(-.06, .12, .345), P(.14, .13, .36)], lambda t: .055 - .015 * t, 6, lambda f, v: white if f >= 12 else dark))


def machine(x, y, z):
    """our own coffee machine: a rounded red body on a steel tray, two groups, a brass dome"""
    P = lambda a, b, c: (x + a, y + b, z + c)
    red, W = hexc('#b8402f'), 1.50
    add(box('tray', P(0, .07, .05), (W, .14, .86), STEEL, bevel=.02, cuts=3))
    add(box('grid', P(0, .145, .22), (W - .14, .012, .44), INK, bevel=0, cuts=3))
    add(box('back', P(0, .48, -.20), (W - .10, .70, .30), STEEL, bevel=.02, cuts=3))
    n = 10                                                # the head: round in front
    def head(u, v):
        a = v * math.pi * 1.0 - .1
        return P((u - .5) * W, .98 + .22 * math.cos(a), .02 + .42 * math.sin(a))
    add(surf('head', head, 8, n, red))
    for s in (-1, 1):
        ob = mesh('cheek', [P(s * W / 2, .98, 0)] + [head(.5 + s * .5, j / n) for j in range(n + 1)], [(0, j + 1, j + 2) for j in range(n)], hexc('#d8d2c4'), smooth=False)
        add(ob)
    add(box('rear', P(0, .98, -.16), (W, .44, .38), red, bevel=.03, cuts=3))
    add(tube('trim', [P((t - .5) * W, .985, .455) for t in (0, .25, .5, .75, 1)], .022, 5, BRASS))
    for a in (-.38, .38):
        add(lathe('group', [(.001, .0), (.10, 0), (.12, .06), (.12, .17), (.001, .17)], 12, STEEL, warp=lambda p, q, c, a=a: P(a + p, .62 + q, .22 + c)))
        add(tube('grip', [P(a, .64, .30), P(a, .62, .46), P(a, .60, .60)], .034, 6, INK))
        cup(*P(a, .15, .24), .85, CREAM, turn=.4)
    for a in (-.62, .62):
        add(tube('steam', [P(a, .82, .40), P(a, .70, .47), P(a, .30, .43)], .014, 4, STEEL))
    add(lathe('dial', [(.001, .03), (.075, .03), (.09, 0)], 14, CREAM, warp=lambda p, q, c: P(p, .98 - c, .445 + q)))
    add(tube('hand', [P(0, .98, .482), P(.03, 1.03, .482)], .008, 3, INK))
    add(lathe('dome', smooth_profile([(.26, 1.19), (.25, 1.34), (.14, 1.46), (.04, 1.50), (.04, 1.55), (.001, 1.58)], 9), 16, BRASS, warp=lambda p, q, c: P(p, q, -.08 + c)))
    for a in (-.55, .55):
        for i in range(2):
            cup(*P(a, 1.20 + i * .12, -.10), .8, CREAM, turn=.8 + i)


def right():
    x0, x1, top = 2.35, 5.9, -.18
    plank(((x0 + x1) / 2, top - .05, WZ + .62), (x1 - x0, .10, 1.10), OAK, cuts=8, seed=5)
    add(surf('front', rect(x0 + .06, x1 - .06, top - .10, GY, WZ + 1.10), 8, 5, hexc('#234c50')))
    for x in (x1 - .06, x0 + .06):
        add(surf('end', lambda u, v: (x, top - .10 + v * (GY - top + .10), WZ + .06 + u * 1.04), 2, 4, hexc('#1d4246')))
    machine(3.45, top, WZ + .58)
    # a cake stand
    P = lambda a, b, c: (4.95 + a, top + b, WZ + .62 + c)
    add(lathe('stand', [(.17, 0), (.05, .05), (.04, .22), (.34, .26), (.36, .30), (.001, .30)], 16, CREAM, warp=P))
    add(lathe('cake', [(.27, .30), (.27, .52), (.001, .53)], 16, lambda u, v: hexc('#f0dcc0') if v > .5 else hexc('#7a3a24'), warp=P))
    for i in range(6):
        a = i / 6 * TAU
        add(lathe('berry', [(.001, -.04), (.04, 0), (.001, .04)], 6, hexc('#c42f36'), warp=lambda p, q, c, a=a: P(math.cos(a) * .18 + p, .57 + q, math.sin(a) * .18 + c)))
    for fld, x, y, w, h in ((F_CUP, 3.32, 2.35, .92, 1.22), (F_BUN, 4.62, 2.35, .92, 1.22)):
        art.append(pictured(fld, rect(x - w / 2, x + w / 2, y + h / 2, y - h / 2, WZ + .05), 4, 5))
        for q in (-1, 1):
            plank((x, y + q * (h / 2 + .03), WZ + .06), (w + .14, .07, .08), WALNUT, bevel=.012, seed=q)
            plank((x + q * (w / 2 + .035), y, WZ + .06), (.07, h, .08), WALNUT, along=1, bevel=.012, seed=q)


def pendant(x, y, z):
    P = lambda a, b, c: (x + a, y + b, z + c)
    add(tube('cord', [(x, y + .5, z), (x, 7.5, z)], .012, 3, INK))
    add(lathe('cap', [(.05, .56), (.07, .44), (.09, .40)], 10, BRASS, warp=P))
    add(lathe('shade', smooth_profile([(.09, .42), (.20, .36), (.34, .18), (.40, 0)], 4), 14, hexc('#1d5054'), warp=P))
    GLOW.append(lathe('inside', smooth_profile([(.385, .004), (.32, .16), (.18, .32), (.001, .36)], 3), 14, lambda u, v: mix(hexc('#ffcf8a'), hexc('#a8703a'), 1 - v), warp=P, soft=True))
    GLOW.append(lathe('bulb', smooth_profile([(.001, -.07), (.09, -.03), (.11, .06), (.05, .18)], 3), 8, hexc('#fff0cc'), warp=P))
    light('SPOT', (x, y - .10, z), 260, '#ffc27a', .15, at=(x, y - 3, z - .1), angle=150)
    light('POINT', (x, y - .16, z), 26, '#ffc27a', .15)


def garland(pts, n):
    """a string of small lamps at the upper edge of the picture"""
    path = []
    for a, b in zip(pts, pts[1:]):
        for i in range(n):
            t = i / n
            path.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t - .34 * math.sin(math.pi * t), a[2] + (b[2] - a[2]) * t))
    path.append(pts[-1])
    add(tube('string', path, .012, 3, INK))
    for i, p in enumerate(path):
        if i % 2 == 0:
            GLOW.append(lathe('lamp', [(.02, -.02), (.052, -.08), (.04, -.14), (.001, -.165)], 6, hexc('#ffd793'), warp=lambda a, b, c: (p[0] + a, p[1] + b, p[2] + c)))


def tall_plant(x, z, s):
    pot(x, GY, z, .50, .80, hexc('#b9673f'))
    for i in range(9):
        a = i * 2.4 + s
        e = .55 + .8 * ((i * .618) % 1)
        d = Vector((math.cos(a) * math.cos(e), math.sin(e), math.sin(a) * math.cos(e)))
        l = 1.0 + .75 * ((i * .37) % 1)
        p0 = Vector((x, GY + .7, z)); p1 = p0 + d * l
        add(tube('stem', [tuple(p0), tuple(p0 + d * l * .5 + Vector((0, .08, 0))), tuple(p1)], .018, 3, hexc('#3d6b34')))
        q = Vector((d.x, .15, d.z)).normalized()
        leaf(p1, q, .85, .26, mix(hexc('#3f8a4a'), hexc('#1f5a34'), rnd.random()), .5)


table(); floor(); wall(-1); wall(1); window(); left(); right()
pendant(-2.62, 3.42, -2.35); pendant(2.62, 3.42, -2.35); pendant(-5.0, 3.42, -2.35); pendant(5.0, 3.42, -2.35)
for s in (-1, 1):
    garland([(s * 2.15, 4.95, WZ + .5), (s * 3.75, 4.75, WZ + .6), (s * 5.4, 4.8, WZ + .8), (s * 6.4, 4.7, WZ + 1.6)], 6)
tall_plant(-4.95, -1.0, 0); tall_plant(4.95, -1.0, 1.3)

light('SPOT', (.7, 5.2, 3.2), 420, '#ffdcb0', .3, at=(0, 0, .1), angle=62)
for s in (-1, 1):
    light('SPOT', (s * 1.4, 4.6, 5.0), 230, '#ffd8b0', .6, at=(s * 3.9, .2, -2.8), angle=52)
light('SPOT', (0, 5.0, 5.5), 150, '#ffce9a', .6, at=(0, GY, 2.6), angle=50)   # on the floor in front
light('AREA', (0, 3.4, 8.0), 130, '#cfe0e6', at=(0, -1.0, 0)); bpy.data.lights[-1].size = 4 if hasattr(bpy.data.lights[-1], 'size') else 0
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (.12, .17, .20, 1)
w.node_tree.nodes['Background'].inputs[1].default_value = .40

glow = glowing('glow', 1.0)
for ob in GLOW:
    ob.data.materials.clear(); ob.data.materials.append(glow)

if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3:
        preview(out, 390, 844, eye=(0, 3.4, 11.5), at=(0, 1.15, 0), fov=42, samples=16)
    else:
        preview(out, 1100, 620, eye=(0, 2.7, 8.2), at=(0, 1.15, 0), samples=16)
else:
    write_set(out, {'set': rest, 'wood': wood, 'art': art, 'view': view, 'lamps': GLOW}, unlit=('view', 'lamps'), uvs=('wood', 'art', 'view'))
