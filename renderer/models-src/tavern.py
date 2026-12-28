"""A tavern by torchlight: grey stone, black oak, a square dark doorway behind the vessel,
two torches on its posts, barrels at the left, a blue window at the right, a slab on two barrels as the table.
  tavern.py -- set tavern.glb | look preview.png [phone]
Parts: set, wood (u, v along the grain), stone (u, v = the picture of rough stone), lamps (simply bright).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *
mode, out = out_path(0), out_path(1)
sc = reset()
OAK, OAK_D, OAK_L, IRON, PEWTER = map(hexc, ('#5e3a20', '#2a170c', '#7c5230', '#23252a', '#8b9097'))
ST = [hexc(c) for c in ('#66758a', '#53637a', '#7a8798', '#5e6b7e', '#4c5b72', '#6f7480')]
MORTAR, NIGHT, STRAW = map(hexc, ('#24262b', '#07080b', '#a4813f'))
GY, BZ, FZ, WX, CEIL = -2.5, -3.9, 12.5, 5.3, 5.15
DX, DY = 1.92, 2.62                 # the doorway: half width, height of its lintel
TB, TF, TW = -1.75, 1.18, 3.25      # table: back, front, half width
UV = lambda a, y: (a / 40 + .5, y / 40 + .5)
rest, wood, stone, lamps = [], [], [], []

def W(ob, along='x'):
    f = {'x': lambda x, y, z: UV(x, y + z * 1.03), 'y': lambda x, y, z: UV(y, x + z * 1.03), 'z': lambda x, y, z: UV(z, y + x * 1.03)}[along]
    wood.append(with_uv(ob, f)); return ob

def beam(c, s, col=OAK, along='x', bevel=.03, rz=0.0, ry=0.0, cuts=0):
    """hewn timber: its edges are never quite straight"""
    ob = box('beam', c, s, col, bevel=bevel, rz=rz, ry=ry, cuts=cuts)
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return W(ob, along)

def masonry(at, u0, u1, y0, y1, hole=None, seed=1, h=.40):
    """courses of rough blocks. at(u, y, d) -> point, d = out of the wall"""
    r = random.Random(seed)
    vs, fs, cs = [], [], []
    y = y0
    while y < y1 - .05:
        hh = min(h * r.uniform(.8, 1.2), y1 - y)
        u = u0 - r.uniform(0, .5)
        while u < u1:
            w = r.uniform(.42, 1.0) * h / .40
            a, b = max(u, u0), min(u + w, u1)
            u += w
            if b - a < .08: continue
            if hole and a < hole[1] and b > hole[0] and y + hh > hole[2] and y < hole[3]:
                if a < hole[0] - .08: b = hole[0]
                elif b > hole[1] + .08: a = hole[1]
                else: continue
            g, d = .016, r.uniform(.015, .06)
            c = mix(ST[r.randrange(6)], ST[r.randrange(6)], r.random())
            j = lambda: r.uniform(-.026, .026)
            q = len(vs)
            m = min(.05, (b - a) / 4)
            for (p, s) in ((a + g, y + g), (b - g, y + g), (b - g, y + hh - g), (a + g, y + hh - g)): vs.append(at(p, s, 0))
            for (p, s) in ((a + g + m, y + g + m * .8), (b - g - m, y + g + m * .8), (b - g - m, y + hh - g - m * .8), (a + g + m, y + hh - g - m * .8)): vs.append(at(p + j(), s + j(), d))
            fs.append((q + 4, q + 5, q + 6, q + 7)); cs.append(c)
            for i in range(4):
                fs.append((q + i, q + (i + 1) % 4, q + 4 + (i + 1) % 4, q + 4 + i)); cs.append(mix(c, MORTAR, .15 if i == 2 else .35))
        y += hh
    ob = mesh('blocks', vs, fs, lambda f, v: cs[f], smooth=False)
    return ob

detail('onion', 'rope', 'nail', 'peg', 'key', 'tap', 'ear', 'cage', 'arm')

# ---- walls
def walls():
    b = masonry(lambda u, y, d: (u, y, BZ + d), -WX, WX, -1.6, CEIL, hole=(-DX - .1, DX + .1, -3, DY + .1), seed=3)
    stone.append(with_uv(b, lambda x, y, z: UV(x, y)))
    for s in (-1, 1):
        rest.append(surf('mort', lambda u, v, s=s: (s * (DX + u * (WX - DX)), GY + v * (CEIL - GY), BZ), 6, 8, MORTAR))
        b = masonry(lambda u, y, d, s=s: (s * (WX - d), y, u), BZ, 6.0, -1.8, CEIL, seed=8 + s, h=.56)
        stone.append(with_uv(b, lambda x, y, z: UV(z, y)))
        rest.append(surf('mort', lambda u, v, s=s: (s * WX, GY + v * (CEIL - GY), BZ + u * (FZ - BZ)), 12, 8, MORTAR))
    rest.append(surf('mort', lambda u, v: ((u - .5) * 2 * DX, DY + v * (CEIL - DY), BZ), 6, 4, MORTAR))
    # the dark hall behind the doorway: plain, nothing in it
    c0, c1 = hexc('#141316'), hexc('#0a0a0d')
    rest.append(surf('hall', lambda u, v: ((u - .5) * 2 * (DX + .5), -1.2 + v * (DY + 1.6), BZ - 1.5), 12, 8, lambda u, v: mix(c0, c1, v), soft=True))
    for s in (-1, 1):
        rest.append(surf('jamb', lambda u, v, s=s: (s * (DX + .02 + .5 * u), -1.2 + v * (DY + 1.6), BZ - 1.5 * u), 4, 8, c0))
    # posts, lintel, and the braces that make the opening eight-sided at the top
    for s in (-1, 1):
        beam((s * (DX + .17), .72, BZ + .16), (.36, 3.95, .36), OAK, 'y')
        beam((s * (DX - .30), DY - .32, BZ + .14), (1.05, .20, .22), OAK_L, 'x', rz=-s * math.radians(45))
        rest.append(lathe('peg', [(.05, 0), (.04, .04), (.001, .05)], 7, OAK_D, warp=lambda x, y, z, s=s: (s * (DX + .17) + x, DY + .02 + z, BZ + .34 + y)))
    beam((0, DY + .22, BZ + .20), (2 * DX + 1.06, .42, .44), hexc('#38200f'), 'x', cuts=6)   # dark: the amount may stand over it

# ---- torches: iron ring and a wooden shaft that leans out; the flames are drawn by the stage
TX, TY, TZ = DX + .19, 1.62, BZ + .62
def torches():
    for s in (-1, 1):
        x = s * TX
        rest.append(box('plate', (x, TY - .42, BZ + .36), (.17, .52, .05), IRON, bevel=.01))
        a, b = Vector((x, TY - .62, BZ + .42)), Vector((x, TY + .12, TZ))
        rest.append(tube('shaft', [tuple(a + (b - a) * t) for t in (0, .35, .7, 1)], lambda t: .045 + .02 * t, 8, OAK_L))
        for t, r in ((.32, .11), (.80, .125)):
            c = a + (b - a) * t
            rest.append(tube('hoop', [(c.x + math.cos(q) * r, c.y, c.z + math.sin(q) * r) for q in (i / 12 * TAU for i in range(12))], .020, 5, IRON, closed=True))
            rest.append(tube('arm', [(x, c.y - .05, BZ + .38), (x, c.y, c.z - r)], .020, 5, IRON))
        for i in range(6):                     # the basket
            q = i / 6 * TAU
            rest.append(tube('cage', [(b.x + math.cos(q) * .07, b.y - .02, b.z + math.sin(q) * .07), (b.x + math.cos(q) * .15, b.y + .10, b.z + math.sin(q) * .15), (b.x + math.cos(q) * .13, b.y + .24, b.z + math.sin(q) * .13)], .014, 4, IRON))
        lamps.append(lathe('ember', smooth_profile([(.001, .20), (.08, .17), (.115, .08), (.07, -.02)], 6), 10, hexc('#ff9a3c'), warp=lambda X, y, z, b=b: (b.x + X, b.y + y, b.z + z)))
        light('POINT', (x - s * .02, TY + .50, TZ + .34), 80, '#ffa458', .16)

# ---- barrels
def barrel(c, r, L, axis='z', seed=0, tap=False):
    prof = smooth_profile([(r * .80, 0), (r * .95, L * .25), (r, L * .5), (r * .95, L * .75), (r * .80, L)], 10)
    def put(x, y, z):
        if axis == 'z': return (c[0] + x, c[1] + z, c[2] + y)
        return (c[0] + x, c[1] + y, c[2] + z)
    n = 20
    rr = random.Random(seed); t = [rr.random() for _ in range(n)]
    hoop = lambda v: any(a < v < b for a, b in ((.06, .15), (.25, .33), (.67, .75), (.85, .94)))
    rest.append(lathe('staves', prof, n, lambda u, v: IRON if hoop(v) else mix(OAK, OAK_D, .1 + .5 * t[int(u * n) % n]), warp=put))
    # the head: boards inside a raised rim
    e = L
    rest.append(lathe('chime', [(r * .80, e), (r * .73, e + .0), (r * .72, e - .07)], n, OAK_L, warp=put))
    k = 6
    for i in range(k):
        x0, x1 = (-1 + 2 * i / k) * r * .73, (-1 + 2 * (i + 1) / k) * r * .73
        f = lambda u, v, x0=x0, x1=x1: put((x0 + .008 + u * (x1 - x0 - .016)), e - .06, (v - .5) * 2 * math.sqrt(max(0, (r * .73) ** 2 - min(abs(x0 + u * (x1 - x0)), r * .729) ** 2)))
        rest.append(surf('head', f, 3, 4, mix(OAK_L, OAK, rr.random())))
    if tap:
        w = lambda x, y, z: (c[0] + x, c[1] - r * .38 + y, c[2] + e - .06 + z)
        rest.append(tube('tap', [w(0, 0, 0), w(0, 0, .20), w(0, -.10, .24)], .038, 7, hexc('#9a7a4a')))
        rest.append(tube('key', [w(-.08, .11, .14), w(.08, .11, .14)], .022, 5, hexc('#9a7a4a')))
        rest.append(tube('key', [w(0, 0, .14), w(0, .11, .14)], .018, 5, hexc('#9a7a4a')))

def left_side():
    # a rack of three barrels
    for x, y, z, r, t in ((-3.18, .62, BZ + .30, .56, True), (-4.36, .62, BZ + .34, .56, True), (-3.77, 1.60, BZ + .26, .54, False)):
        barrel((x, y, z), r, 1.02, 'z', int(-x * 10), t)
    beam((-3.85, -.06, BZ + .80), (2.85, .20, 1.25), OAK, 'x', cuts=5)
    for x in (-2.62, -5.0):
        beam((x, -1.3, BZ + 1.2), (.20, 2.4, .20), OAK_D, 'y')

def right_side():
    # a window of small blue panes in a deep frame, moonlight outside
    x0, x1, y0, y1 = 2.92, 4.66, .98, 2.66
    cols, rows = 4, 5
    g = random.Random(4)
    for i in range(cols):
        for j in range(rows):
            a, b = x0 + (x1 - x0) * i / cols + .02, x0 + (x1 - x0) * (i + 1) / cols - .02
            c, d = y0 + (y1 - y0) * j / rows + .02, y0 + (y1 - y0) * (j + 1) / rows - .02
            t = g.random()
            col = mix(hexc('#16305a'), hexc('#3b699c'), t * .55 + .45 * j / rows)
            lamps.append(surf('pane', rect(a, b, d, c, BZ + .15), 1, 1, col))
    rest.append(surf('lead', rect(x0, x1, y1, y0, BZ + .135), 2, 2, IRON))
    for c, s in (((x0 - .09, (y0 + y1) / 2, BZ + .18), (.20, y1 - y0 + .3, .26)), ((x1 + .09, (y0 + y1) / 2, BZ + .18), (.20, y1 - y0 + .3, .26))):
        beam(c, s, OAK, 'y')
    for y, k in ((y1 + .09, .2), (y0 - .09, .5)):
        beam(((x0 + x1) / 2, y, BZ + .16 + k * .3), (x1 - x0 + .5, .18, .3 + k * .6), OAK_L if k > .3 else OAK, 'x')
    # a shelf with pewter mugs and a jug
    beam((3.75, .02, BZ + .42), (2.7, .13, .70), OAK_L, 'x', cuts=5)
    for x in (2.75, 4.7):
        beam((x, -.24, BZ + .3), (.14, .42, .42), OAK_D, 'y')
    for i, x in enumerate((2.72, 3.16, 3.60)):
        mug(x, .09, BZ + .52, .92)
    c = (4.35, .09, BZ + .46)
    rest.append(lathe('jug', smooth_profile([(.001, 0), (.20, .01), (.26, .18), (.21, .38), (.13, .52), (.16, .64)], 12), 14, hexc('#8a4a2c'), warp=lambda x, y, z: (c[0] + x, c[1] + y, c[2] + z)))
    # onions and garlic hang from the beam above
    x = 4.98
    rest.append(tube('rope', [(x, 3.6, BZ + .75), (x + .02, 1.4, BZ + .75)], .015, 4, STRAW))
    for i in range(12):
        a = i * 2.4; p = (x + math.cos(a) * .13, 2.75 - i * .125, BZ + .75 + math.sin(a) * .13)
        rest.append(lathe('onion', [(.001, .15), (.03, .10), (.105, .02), (.09, -.06), (.001, -.09)], 7, (hexc('#a85a2a'), hexc('#c9b894'))[i % 3 == 0], warp=lambda X, y, z, p=p: (p[0] + X, p[1] + y, p[2] + z)))

def mug(x, y, z, k=1.0, to=1):
    w = lambda a, b, c: (x + a * k, y + b * k, z + c * k)
    rest.append(lathe('mug', [(.001, 0), (.165, 0), (.17, .03), (.150, .06), (.132, .40), (.150, .43), (.120, .43), (.115, .30), (.001, .29)], 14, lambda u, v: mix(PEWTER, IRON, .55 if .72 < v else .15 + .2 * math.sin(u * TAU) ** 2), warp=w))
    rest.append(tube('ear', [w(to * .13, .35, 0), w(to * .25, .33, 0), w(to * .27, .18, 0), w(to * .14, .10, 0)], .022, 6, PEWTER, axis=(0, 0, 1)))

# ---- the table: a slab of oak on two barrels
def table():
    n = 3
    for i in range(n):
        z0, z1 = TB + (TF - TB) * i / n, TB + (TF - TB) * (i + 1) / n
        prof = [(z0 + .012, -.19), (z0 + .012, -.035), (z0 + .035, -.02), ((z0 + z1) / 2, -.02), (z1 - .035, -.02), (z1 - .012, -.035), (z1 - .012, -.20)]
        if i == n - 1: prof += [(z1 - .05, -.27)]
        m = len(prof) - 1
        tone = mix(OAK, OAK_L, (.25, .05, .35)[i])
        W(surf('slab', lambda u, v, prof=prof, m=m, i=i: ((u - .5) * 2 * (TW + .03 * math.sin(i * 5)), prof[min(m, round(v * m))][1], prof[min(m, round(v * m))][0] + (.02 * math.sin(u * 17) + .015 * math.sin(u * 41) if i == n - 1 and v > .5 else 0)), 26, m, lambda u, v, tone=tone: tone, soft=True, flip=True), 'x')
    for s in (-1, 1):                       # sawn ends, iron straps
        W(surf('end', lambda u, v, s=s: (s * (TW - .01), -.03 - .2 * v, TB + u * (TF - TB)), 6, 1, OAK_D, flip=s > 0), 'z')
        rest.append(box('iron', (s * 2.62, -.012, (TB + TF) / 2), (.13, .022, TF - TB + .01), IRON, bevel=0))
        rest.append(box('iron', (s * 2.62, -.12, TF + .015), (.13, .24, .03), IRON, bevel=0))
        for z in (TF - .16, -.2, TB + .2):
            rest.append(lathe('nail', [(.035, 0), (.02, .02), (.001, .025)], 6, PEWTER, warp=lambda x, y, z_, s=s, z=z: (s * 2.62 + x, 0 + y, z + z_)))
        barrel((s * 1.72, GY, -.15), .74, 2.22, 'y', 5 + s)
    # what stands at the far ends
    mug(2.98, -.02, -1.38, 1.05, 1); mug(2.62, -.02, -1.55, 1.0, -1)
    # bread and cheese on a board
    rest.append(box('board', (-2.86, .005, -1.40), (.86, .05, .46), OAK_L, bevel=.015, ry=.12))
    rest.append(lathe('loaf', smooth_profile([(.001, -.30), (.13, -.24), (.17, 0), (.13, .24), (.001, .30)], 10), 12, lambda u, v: mix(hexc('#9a5a26'), hexc('#c98c48'), .5 + .5 * math.sin(v * 26)), warp=lambda x, y, z: (-2.98 + y, .16 + x * .78, -1.44 + z)))
    ch = [(0, 0), (.34, -.10), (.34, .12)]
    vs = [(-2.70 + x, y, -1.36 + z) for y in (.03, .20) for x, z in ch]
    rest.append(mesh('cheese', vs, [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], hexc('#b99a55'), smooth=False))

def room():
    # flagstones and a little straw
    r = random.Random(2); vs, fs, cs = [], [], []
    z = BZ
    while z < FZ:
        d = r.uniform(.7, 1.0); x = -WX - r.random() * .5
        while x < WX:
            w = r.uniform(.7, 1.25); q = len(vs)
            vs += [(x + .02, GY, z + .02), (x + w - .02, GY, z + .02), (x + w - .02, GY, z + d - .02), (x + .02, GY, z + d - .02)]
            fs.append((q, q + 3, q + 2, q + 1)); cs.append(mix(mix(ST[r.randrange(6)], MORTAR, .35), hexc('#5a5146'), r.random() * .5)); x += w
        z += d
    stone.append(with_uv(mesh('flags', vs, fs, lambda f, v: cs[f], smooth=False), lambda x, y, z: UV(x, z)))
    rest.append(surf('joint', lambda u, v: ((u - .5) * 11, GY - .012, BZ + v * (FZ - BZ)), 3, 6, MORTAR, flip=True))
    # black boards and heavy beams: the amount is written over them
    W(surf('ceil', lambda u, v: ((u - .5) * 2 * WX, CEIL, BZ + v * (FZ - BZ)), 6, 10, hexc('#24160d')), 'z')
    for i in range(6):
        beam((0, CEIL - .20, BZ + .95 + i * 2.5), (2 * WX, .42, .36), hexc('#33200f'), 'x', cuts=9)
    for s in (-1, 1):                       # knees under the first beam
        beam((s * (WX - .62), CEIL - .95, BZ + .95), (1.9, .24, .24), hexc('#3a2412'), 'x', rz=s * math.radians(45))

def lights():
    for s in (-1, 1):
        l = bpy.data.lights.new('fill', 'AREA'); l.energy, l.size, l.color = 95, 3, hexc('#ffc890')
        o = bpy.data.objects.new('fill', l); bpy.context.collection.objects.link(o)
        o.location = B((s * 3.2, 3.6, 6.5)); o.rotation_euler = (Vector(B((0, -.8, 0))) - Vector(o.location)).to_track_quat('-Z', 'Y').to_euler()
    light('SPOT', (.5, 5.0, 2.8), 300, '#ffd9a4', .3, at=(0, 0, .1), angle=50)
    light('POINT', (-4.0, 2.6, BZ + 2.6), 55, '#ffc890', .5)     # the barrels keep their shape
    light('POINT', (3.7, 1.9, BZ + .95), 14, '#6fa8ff', .5)          # what the moon leaves on the sill
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (.09, .13, .22, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = 1.05

walls(); torches(); left_side(); right_side(); table(); room(); lights()
g = glowing('glow', 1.2)
for ob in lamps: ob.data.materials.clear(); ob.data.materials.append(g)
if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3: preview(out, 390, 844, eye=(0, 3.4, 11.5), at=(0, 1.15, 0), fov=42, samples=16)
    else: preview(out, 1000, 640, eye=(0, 2.4, 6.6), at=(0, 1.15, 0), samples=16)
else:
    write_set(out, {'set': rest, 'wood': wood, 'stone': stone, 'lamps': lamps}, unlit=('lamps',), uvs=('wood', 'stone'))
