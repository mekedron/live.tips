"""Concert stage: a long flight case as the table, red drapes that part to a dark middle,
amplifiers in front of them, lamps on a bar at each side whose beams fan outwards.

Blender -b --factory-startup --python concert.py -- set  ../src/stage3d/models/concert.glb
Blender -b --factory-startup --python concert.py -- look preview.png [phone]

`set` bakes the light of the lamps into every part; the stage shows them unlit. Parts:
  set     painted in the vertices
  boards  the stage floor, wears a grain   (u, v = (along the grain, across) / 40 + .5)
  cloth   the amplifiers' grilles          (u, v = (x, y) / 40 + .5)
  lamps   simply bright
  gloss   beams and coloured light on the floor; the stage adds it to what is there
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

detail('lace', 'lug', 'string', 'wheel')

mode, out = out_path(0), out_path(1)
sc = reset()
CASE, CASE_L, ALU, ALU_D, STEEL = map(hexc, ('#2b2d38', '#3a3d4a', '#a9afb8', '#6a7079', '#16171c'))
RED, RED_D, BOARD, BOARD_D = map(hexc, ('#a02434', '#330a14', '#4a382e', '#211712'))
AMBER, PINK, BLUE = map(hexc, ('#ffb060', '#ff5f96', '#5c8cff'))
GY = -2.5
UV = lambda a, y: (a / 40 + .5, y / 40 + .5)
rest, boards, cloth, GLOW, gloss = [], [], [], [], []
add = rest.append


def case():
    """the table: laminate panels between aluminium edges, ball corners, butterfly locks, castors"""
    X, Y0, Y1, Z0, Z1 = 3.34, -2.16, -.02, -1.52, 1.16
    add(surf('top', lambda u, v: ((u - .5) * 2 * (X - .06), Y1 - .006, Z0 + .06 + v * (Z1 - Z0 - .12)), 20, 9, CASE_L))
    add(surf('front', rect(-X + .05, X - .05, Y1 - .05, Y0 + .05, Z1 - .012), 20, 6, CASE))
    for s in (-1, 1):
        add(surf('end', lambda u, v, s=s: (s * (X - .012), Y1 - .05 - v * (Y1 - Y0 - .1), Z1 - .05 - u * (Z1 - Z0 - .1)), 6, 5, CASE))
        for y in (Y0, Y1 - .035):                              # edges that run to the back
            add(box('edge', (s * (X - .035), y + .01, (Z0 + Z1) / 2), (.09, .07, Z1 - Z0 - .2), ALU, bevel=.012, cuts=0))
        add(box('edge', (s * (X - .035), (Y0 + Y1) / 2, Z1 - .035), (.09, Y1 - Y0 - .2, .09), ALU, bevel=.012))
        for y in (Y0 + .045, Y1 - .045):
            add(lathe('ball', smooth_profile([(.001, -.115), (.08, -.08), (.115, 0), (.08, .08), (.001, .115)], 5), 8, ALU,
                      warp=lambda a, b, c, y=y, s=s: (s * (X - .055) + a, y + min(b, Y1 + .002 - y), Z1 - .055 + c)))
    n = 8
    for i in range(n):                                          # in pieces, so that the light on them can change
        a, b = -X + .1 + i * (2 * X - .2) / n, -X + .1 + (i + 1) * (2 * X - .2) / n
        for y, z, h, d, c in ((Y1 - .036, Z1 - .035, .07, .09, ALU), (Y0 + .035, Z1 - .035, .07, .09, ALU), (-.80, Z1 - .006, .05, .035, ALU), (-.86, Z1 - .008, .045, .03, ALU_D), (Y1 - .036, Z0 + .035, .07, .09, CASE)):   # the far edge stays dark: it runs behind the glass
            add(box('edge', ((a + b) / 2, y, z), (b - a, h, d), c, bevel=0))
    for x in (-2.55, -.98, .98, 2.55):                          # butterfly locks across the seam
        add(box('dish', (x, -.83, Z1 + .008), (.40, .44, .02), ALU_D, bevel=0))
        add(surf('deep', rect(x - .155, x + .155, -.655, -1.005, Z1 + .021), 2, 2, hexc('#33363d')))
        add(lathe('hub', [(.001, .05), (.05, .05), (.062, .035), (.062, 0)], 10, ALU, warp=lambda a, b, c, x=x: (x + a, -.83 - c, Z1 + .022 + b)))
        for q in (-1, 1):
            add(box('wing', (x + q * .072, -.83, Z1 + .045), (.095, .13, .018), ALU, bevel=0, rz=q * .25))
    for x in (-1.77, 1.77):                                     # handles in a dish
        add(box('dish', (x, -1.50, Z1 + .008), (.78, .46, .02), ALU_D, bevel=0))
        add(surf('deep', rect(x - .33, x + .33, -1.32, -1.68, Z1 + .021), 3, 2, hexc('#24262c')))
        add(tube('grip', [(x - .24, -1.42, Z1 + .03), (x - .24, -1.56, Z1 + .06), (x + .24, -1.56, Z1 + .06), (x + .24, -1.42, Z1 + .03)], .032, 6, STEEL, axis=(.2, .1, 1)))
    for x in (-2.85, -.95, .95, 2.85):                          # castors
        add(box('fork', (x, Y0 - .07, Z1 - .42), (.20, .13, .2), ALU_D, bevel=0))
        add(lathe('wheel', [(.001, -.05), (.14, -.05), (.155, -.03), (.155, .03), (.14, .05), (.001, .05)], 12, hexc('#3d5b86'), warp=lambda a, b, c, x=x: (x + b, GY + .155 + a, Z1 - .42 + c)))


def drape(s):
    """one side of the curtain: it starts beside the dark middle and comes round to the audience"""
    pts = [(1.80, -5.9), (1.92, -5.1), (2.5, -4.75), (4.4, -4.6), (5.8, -4.0), (6.7, -2.3), (7.0, .5), (7.0, 13.0)]
    path = smooth_profile(pts, 150)
    L = [0]
    for a, b in zip(path, path[1:]):
        L.append(L[-1] + math.dist(a, b))
    n, end = 108, L[-1]
    def at(d):
        i = max(0, min(len(path) - 2, next((k for k in range(len(L)) if L[k] > d), len(L)) - 1))
        w = (d - L[i]) / (L[i + 1] - L[i])
        a, b = path[i], path[i + 1]
        t = math.atan2(b[1] - a[1], b[0] - a[0])
        return a[0] + (b[0] - a[0]) * w, a[1] + (b[1] - a[1]) * w, -math.sin(t), math.cos(t)
    dist = lambda u: end * (u * .55 + .45 * u ** 2.6)            # tight folds near the middle
    fold = lambda u: math.sin(u * n / 5.4 * TAU + .8 * math.sin(u * 19))
    def f(u, v):
        x, z, nx, nz = at(dist(u) * .9999)
        k = fold(u) * (.10 + .05 * v) * (1 + .3 * math.sin(u * 31))
        return (s * (x + nx * k), 9.0 + (GY + .04 - 9.0) * v ** .8, z + nz * k)
    def col(u, v):
        c = mix(RED_D, RED, ss(-1.0, .9, fold(u)))
        return mix(c, RED_D, .75 * ss(.32, .02, v))               # it gets lost in the dark above
    ob = surf('drape', f, n, 7, col, soft=True)
    add(ob)


def amp(x, z, turn, w=2.05):
    """our own cabinets: two boxes with a woven front, a head with knobs on top"""
    ca, sa = math.cos(turn), math.sin(turn)
    P = lambda a, y, d: (x + a * ca + d * sa, y, z - a * sa + d * ca)
    T, PIPE = hexc('#26262c'), hexc('#c9bda0')
    def block(y0, y1, d, col):
        add(surf('side', lambda u, v: P((u - .5) * w, y1 - v * (y1 - y0), 0), 6, 5, col))
        for q in (-1, 1):
            add(surf('side', lambda u, v, q=q: P(q * w / 2, y1 - v * (y1 - y0), -u * d), 2, 3, col))
        add(surf('lid', lambda u, v: P((u - .5) * w, y1, -v * d), 4, 2, col))
        e = .075
        ring = [(-w / 2 + e, y0 + e), (w / 2 - e, y0 + e), (w / 2 - e, y1 - e), (-w / 2 + e, y1 - e)]
        for (a, b), (c, dd) in zip(ring, ring[1:] + ring[:1]):
            add(tube('pipe', [P(a + (c - a) * t, b + (dd - b) * t, .008) for t in (0, .5, 1)], .017, 3, PIPE, axis=(.3, .2, 1)))
    H = 1.62
    for i in range(2):
        y0 = GY + .06 + i * (H + .03)
        block(y0, y0 + H, 1.0, T)
        def weave(u, v):                                        # the four speakers show through a little
            a, b = (u - .5) * (w - .2), (v - .5) * (H - .2)
            r = min(math.hypot(a - p, b - q) for p in (-.45, .45) for q in (-.36, .36))
            return mix(hexc('#4f4740'), hexc('#8f8069'), ss(.26, .36, r) if r > .12 else .35)
        cloth.append(with_uv(surf('cloth', lambda u, v: P((u - .5) * (w - .2), y0 + H - .1 - v * (H - .2), .006), 13, 10, weave, soft=True), lambda a, y, d: UV(a, y)))
    y0 = GY + .06 + 2 * (H + .03)
    block(y0, y0 + .56, .7, T)
    add(surf('panel', lambda u, v: P((u - .5) * (w - .26), y0 + .46 - v * .22, .010), 6, 2, hexc('#8c8f94')))
    for i in range(7):
        a = -.72 + i * .2
        add(lathe('knob', [(.001, .07), (.045, .07), (.055, 0)], 8, hexc('#1a1a1d'), warp=lambda p, b, c, a=a: P(a + p, y0 + .35 - c, .012 + b)))
    GLOW.append(lathe('jewel', [(.001, .04), (.035, .03), (.045, 0)], 8, hexc('#ff5a3a'), warp=lambda p, b, c: P(.78 + p, y0 + .35 - c, .012 + b)))
    add(surf('mesh', lambda u, v: P((u - .5) * (w - .26), y0 + .20 - v * .10, .010), 6, 1, hexc('#4a4038')))
    add(tube('handle', [P(-.28, y0 + .56, -.3), P(-.2, y0 + .63, -.3), P(.2, y0 + .63, -.3), P(.28, y0 + .56, -.3)], .03, 5, STEEL, axis=(0, 0, 1)))


def beam(p, d, length, r0, r1, c, k):
    """a sheet of light that faces the audience, brightest at the lamp"""
    p, d = Vector(p), Vector(d).normalized()
    side = d.cross(Vector((0, .25, 1))).normalized()
    f = lambda u, v: tuple(p + d * (length * v) + side * ((u - .5) * 2 * (r0 + (r1 - r0) * v)))
    gloss.append(surf('beam', f, 8, 8, lambda u, v: tuple(q * k * math.cos((u - .5) * math.pi) ** 1.6 * (1 - v) ** 1.25 for q in c), soft=True))


def bar(s):
    """a lighting bar at one side; its lamps point away from the middle"""
    y, z, x0, x1 = 3.72, -2.70, 1.95, 7.0
    for dy, dz in ((.16, 0), (-.10, .16), (-.10, -.16)):
        add(tube('chord', [(s * (x0 + i * (x1 - x0) / 5), y + dy, z + dz) for i in range(6)], .03, 5, ALU_D))
    m = 12
    corners = ((.16, 0), (-.10, .16), (-.10, -.16))
    for i in range(m):
        (a, b), (c, d) = corners[i % 3], corners[(i + 1) % 3]
        xa, xb = x0 + (x1 - x0) * i / m, x0 + (x1 - x0) * (i + 1) / m
        add(tube('lace', [(s * xa, y + a, z + b), (s * xb, y + c, z + d)], .016, 3, ALU_D))
        (e, g) = corners[(i + 2) % 3]
        add(tube('lace', [(s * xa, y + e, z + g), (s * xb, y + c, z + d)], .016, 3, ALU_D))
    for x in (2.7, 5.4):
        add(tube('rope', [(s * x, y + .16, z), (s * x, 9.0, z)], .014, 3, STEEL))
    for x, lean, c in ((2.22, .24, AMBER), (3.35, .50, PINK), (4.50, .78, BLUE)):
        d = Vector((s * math.sin(lean), -math.cos(lean), .10)).normalized()
        p = Vector((s * x, y - .34, z + .04))
        e1 = d.cross(Vector((0, 0, 1))).normalized(); e2 = d.cross(e1)
        W = lambda a, b, q: tuple(p + d * b + e1 * a + e2 * q)
        add(lathe('can', [(.001, -.20), (.09, -.19), (.13, -.10), (.13, .12), (.165, .30)], 12, STEEL, warp=W))
        add(tube('yoke', [(s * x - .16, y - .30, z + .04), (s * x - .16, y - .10, z + .04), (s * x + .16, y - .10, z + .04), (s * x + .16, y - .30, z + .04)], .016, 4, STEEL, axis=(0, 0, 1)))
        GLOW.append(lathe('lens', [(.001, .27), (.09, .26), (.145, .25)], 12, mix(c, (1, 1, 1), .45), warp=W))
        tip = p + d * .28
        beam(tip, d, 5.4, .13, 1.05, c, .42)
        light('SPOT', tuple(tip), 520, '#%02x%02x%02x' % tuple(int(255 * q ** (1 / 2.2)) for q in c), .12, at=tuple(tip + d), angle=62)


def floor():
    n, w = 26, .56
    for i in range(n):
        x0 = -n * w / 2 + i * w
        c = mix(BOARD, BOARD_D, .15 + .6 * rnd.random())
        ob = surf('board', lambda u, v: (x0 + .008 + u * (w - .016), GY, -9.5 + v * 22.5), 1, 13, c)
        boards.append(with_uv(ob, lambda x, y, z, i=i: UV(z + i * 3.7, x)))
    add(surf('gap', lambda u, v: ((u - .5) * 15, GY - .02, -9.5 + v * 22.5), 1, 4, hexc('#050404')))
    def pool(x, z, rx, rz, c):
        gloss.append(surf('pool', lambda u, v: (x + (u - .5) * 2 * rx, GY + .012, z + (v - .5) * 2 * rz), 8, 8,
                          lambda u, v: mix((0, 0, 0), c, max(0, 1 - math.hypot((u - .5) * 2, (v - .5) * 2)) ** 1.5), soft=True))
    for s in (-1, 1):
        pool(s * 4.4, -.4, 1.5, 2.6, hexc('#8a3355'))
        pool(s * 2.2, 2.9, 1.2, 2.0, hexc('#7a5230'))
    pool(0, 3.2, 1.6, 2.2, hexc('#4a4f86'))


def back():
    """what lies behind the drapes: nearly nothing"""
    GLOW.append(surf('back', rect(-4, 4, 11, GY, -9.4), 4, 10, lambda u, v: mix(hexc('#0b0c18'), hexc('#05060c'), ss(.3, 1, v)), soft=True))


def tom(x, z):
    """a floor drum and a cymbal on its stand"""
    P = lambda a, b, c: (x + a, b, z + c)
    y0, y1 = GY + .35, GY + 1.75
    shell = hexc('#274a78')
    add(lathe('shell', [(.70, y0), (.70, y0 + .3), (.70, y1 - .3), (.70, y1)], 18, lambda u, v: mix(shell, hexc('#122038'), .5 + .5 * math.sin(u * TAU * 2)), warp=P))
    add(lathe('skin', [(.70, y1), (.40, y1 + .005), (.001, y1 + .005)], 18, hexc('#c9c2b4'), warp=P))
    for y in (y0 + .03, y1 - .03):
        add(lathe('hoop', [(.71, y - .05), (.75, y - .04), (.75, y + .04), (.71, y + .05)], 18, ALU, warp=P))
    for i in range(6):
        a = (i + .5) / 6 * TAU
        add(box('lug', P(math.cos(a) * .74, (y0 + y1) / 2, math.sin(a) * .74), (.05, .9, .05), ALU, bevel=0))
        if i % 2:
            add(tube('leg', [P(math.cos(a) * .77, y0 + .35, math.sin(a) * .77), P(math.cos(a) * .77, GY, math.sin(a) * .77)], .022, 4, ALU_D))
    c = (x + .55, z - .95)
    add(tube('stand', [(c[0], GY, c[1]), (c[0], 1.02, c[1])], .025, 5, ALU_D))
    add(lathe('cymbal', [(.001, .10), (.09, .07), (.13, .02), (.45, -.01), (.78, -.06)], 20, lambda u, v: mix(hexc('#9a7a45'), hexc('#5e4826'), .5 + .5 * math.sin(v * 40)),
              warp=lambda a, b, q: (c[0] + a, 1.02 + b - a * .22, c[1] + q)))


def guitar(x, z, lean, turn):
    """on its stand; our own shape: two round halves and a waist"""
    n = 36
    r = lambda a: .62 + .13 * math.cos(2 * a) - .10 * math.sin(a) + .03 * math.cos(4 * a)
    face, side, dark = hexc('#a8683a'), hexc('#4a2015'), hexc('#1a120d')
    rim = [(math.cos(i / n * TAU) * r(i / n * TAU) * .86, math.sin(i / n * TAU) * r(i / n * TAU) * 1.22) for i in range(n)]
    ct, st, cl, sl = math.cos(turn), math.sin(turn), math.cos(lean), math.sin(lean)
    def W(a, b, c):
        b2, c2 = b * cl - c * sl, b * sl + c * cl
        return (x + a * ct + c2 * st, GY + .95 + b2, z - a * st + c2 * ct)
    vs = [W(a, b, .10) for a, b in rim] + [W(a, b, -.12) for a, b in rim] + [W(0, 0, .10)]
    fs = [(i, (i + 1) % n, 2 * n) for i in range(n)] + [(n + i, n + (i + 1) % n, (i + 1) % n, i) for i in range(n)]
    add(mesh('body', vs, fs, lambda f, v: face if f < n else side, smooth=False))
    def disc(cx, cy, rr, zz, col, k=18):
        add(mesh('disc', [W(cx, cy, zz)] + [W(cx + math.cos(i / k * TAU) * rr, cy + math.sin(i / k * TAU) * rr, zz) for i in range(k)], [(0, i + 1, (i + 1) % k + 1) for i in range(k)], col, smooth=False))
    disc(0, .16, .225, .104, hexc('#d8c8a4')); disc(0, .16, .19, .108, dark)
    def slab(a, b, h, w, zz, col):
        add(surf('slab', lambda u, v: W(a + (u - .5) * w, b + (.5 - v) * h, zz), 1, 4, col))
        for q in (-1, 1):
            add(surf('slab', lambda u, v, q=q: W(a + q * w / 2, b + (.5 - v) * h, zz - u * .06), 1, 3, side))
    slab(0, 1.25, 1.95, .13, .16, hexc('#3a2115')); slab(0, 2.36, .40, .21, .145, side); slab(0, -.42, .07, .42, .14, dark)
    for i in range(4):
        add(tube('string', [W(-.035 + i * .023, -.42, .165), W(-.035 + i * .023, 2.2, .172)], .006, 3, hexc('#cfcabb')))
    for q in (-1, 1):
        add(tube('stand', [(x, GY + .75, z - .35), (x + q * .5, GY, z - .1)], .025, 4, STEEL))


case(); drape(-1); drape(1); floor(); back()
amp(-3.22, -2.95, .22); amp(3.22, -2.95, -.22)
bar(-1); bar(1)
tom(4.95, -1.55); guitar(-4.85, -1.75, -.16, .30)

light('SPOT', (.7, 5.2, 3.2), 620, '#ffe2c0', .3, at=(0, 0, .1), angle=58)      # on the table; its lamp is out of the picture
for s in (-1, 1):
    light('SPOT', (s * 1.2, 4.6, 4.8), 420, '#ffd8b4', .5, at=(s * 3.6, -.2, -2.8), angle=46)
light('AREA', (0, 3.2, 8.0), 300, '#dcd4ee', at=(0, -1.2, 0)); bpy.data.lights[-1].size = 4 if hasattr(bpy.data.lights[-1], 'size') else 0
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (.20, .10, .22, 1)
w.node_tree.nodes['Background'].inputs[1].default_value = .30

for ob in GLOW:
    ob.data.materials.clear(); ob.data.materials.append(glowing('glow', 1.0) if 'glow' not in bpy.data.materials else bpy.data.materials['glow'])
for ob in gloss:                               # no body: it neither casts a shadow nor catches light
    ob.hide_render = True

if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3:
        preview(out, 390, 844, eye=(0, 3.4, 11.5), at=(0, 1.15, 0), fov=42, samples=16)
    else:
        preview(out, 1100, 620, eye=(0, 2.7, 8.2), at=(0, 1.15, 0), samples=16)
else:
    write_set(out, {'set': rest, 'boards': boards, 'cloth': cloth, 'lamps': GLOW, 'gloss': gloss}, unlit=('lamps', 'gloss'), uvs=('boards', 'cloth'))
