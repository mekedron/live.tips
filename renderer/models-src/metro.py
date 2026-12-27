"""The metro underpass: cream tiles, a dark tunnel mouth, posters, an amplifier as the table.

Blender -b --factory-startup --python metro.py -- set  ../src/stage3d/models/metro.glb
Blender -b --factory-startup --python metro.py -- look preview.png [phone]

`set` bakes the light of the lamps into every part; the stage shows them unlit. Parts:
  set     painted in the vertices
  tiles   walls, wear a tile pattern   (u, v = (z or x, y) / 40 + .5)
  cloth   the amplifier's grille       (same rule)
  art     posters and signs, painted by scenes/metro.js into one picture of 4 x 2 fields
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

mode, out = out_path(0), out_path(1)
sc = reset()
TILE, GREEN, GREEN_D, IRON = map(hexc, ('#e6dcc0', '#1f6e58', '#123f35', '#20272b'))
VAULT, FLOOR, TOLEX = map(hexc, ('#33424a', '#565a61', '#343036'))
GY, BZ, FZ = -2.2, -5.6, 13.0        # floor, back wall, front end (behind the audience's eye)
WX, SPRING, APEX = 4.7, 3.15, 4.95   # side walls, where the vault starts, its top
AR, AC = 2.8, 1.0                    # tunnel mouth: radius, height of its centre
UV = lambda a, y: (a / 40 + .5, y / 40 + .5)


def with_uv(ob, f):
    """uv from the stage position: f(x, y, z)"""
    me = ob.data
    l = me.uv_layers.get('UV') or me.uv_layers.new(name='UV')
    for lp in me.loops:
        p = me.vertices[lp.vertex_index].co
        l.data[lp.index].uv = f(p.x, p.z, -p.y)
    return ob


def vault_y(x):
    return SPRING + (APEX - SPRING) * math.sqrt(max(0, 1 - (x / WX) ** 2))


def sooty(y):
    """tiles darken towards the vault: the amount stands there in white"""
    return mix(TILE, hexc('#4d4a42'), ss(2.2, 3.9, y))


def walls():
    tiles, rest = [], []
    # side walls: skirting, tiles, green band, tiles
    rows = [(GY, -1.75, GREEN_D), (-1.75, 1.72, None), (1.72, 2.0, GREEN), (2.0, SPRING + .02, None)]
    zs = 44
    for s in (-1, 1):
        for y0, y1, c in rows:
            n = max(1, round((y1 - y0) / .42))
            off = .035 if c else 0         # skirting and band stand out a little
            ob = surf('wall', lambda u, v, s=s: (s * (WX - off), y0 + v * (y1 - y0), BZ + u ** 1.25 * (FZ - BZ)), zs, n, c or (lambda u, v: sooty(y0 + v * (y1 - y0))), soft=not c, flip=s > 0)
            if c:
                rest.append(ob)
                rest.append(surf('lip', lambda u, v, s=s: (s * (WX - off * v), y1, BZ + u ** 1.25 * (FZ - BZ)), zs, 1, c, flip=s < 0))
            else:
                tiles.append(with_uv(ob, lambda x, y, z: UV(z, y)))
    # the back wall around the tunnel mouth
    leg = AC - GY
    L = 2 * leg + math.pi * AR
    def path(u):
        d = u * L
        if d < leg:
            return (-AR, GY + d), (-1, 0)
        if d > L - leg:
            return (AR, GY + L - d), (1, 0)
        a = math.pi - (d - leg) / AR
        return (AR * math.cos(a), AC + AR * math.sin(a)), (math.cos(a), math.sin(a))
    def back(u, v):
        (x, y), (dx, dy) = path(u)
        far = (WX + .1 - AR) if abs(dx) == 1 else 0
        if not far:                        # until the ray leaves the hall
            while abs(x + dx * far) < WX + .1 and y + dy * far < vault_y(min(WX, abs(x + dx * far))) + .12:
                far += .02
        return (x + dx * far * v, y + dy * far * v, BZ)
    tiles.append(with_uv(surf('back', back, 64, 8, lambda u, v: sooty(back(u, v)[1]), soft=True), lambda x, y, z: UV(x, y)))
    # iron ring and the tunnel behind it, black after a few metres
    ring = [(path(i / 40)[0][0] * 1.0, path(i / 40)[0][1], BZ + .04) for i in range(41)]
    rest.append(tube('ring', ring, .15, 7, GREEN, axis=(0, 0, 1)))
    rest.append(tube('ring', [(x * .955, AC + (y - AC) * (.955 if y > AC else 1), BZ - .10) for x, y, z in ring], .06, 4, IRON, axis=(0, 0, 1)))
    depth = 13
    c0, c1 = hexc('#2a3338'), hexc('#090c0f')
    def tun(u, v):
        (x, y), _ = path(u)
        return (x * .97, AC + (y - AC) * (.97 if y > AC else 1), BZ - .05 - v * depth)
    rest.append(surf('tunnel', tun, 24, 9, lambda u, v: mix(c0, c1, v ** .5) if int(v * 9) % 2 else mix(hexc('#1b2226'), c1, v ** .5), flip=True))
    rest.append(surf('bed', lambda u, v: ((u - .5) * 5.6, GY - .02, BZ - v * depth), 4, 8, lambda u, v: mix(hexc('#23282c'), c1, v ** .5), flip=False))
    rest.append(surf('end', lambda u, v: ((u - .5) * 6, GY + v * 7, BZ - depth), 2, 2, (0.002, .003, .004)))
    return tiles, rest


def hall():
    o = []
    # vault: dark panels between iron ribs, calm enough to carry the amount on a phone
    def v0(u, v):
        x = -WX * math.cos(u * math.pi)
        return (x, vault_y(x), BZ + v * (FZ - BZ))
    o.append(surf('vault', v0, 24, 20, lambda u, v: mix(VAULT, hexc('#2b383f'), int(u * 24) % 4 == 0), flip=False))
    for i in range(7):
        z = BZ + .35 + i * 2.45
        pts = [(-WX * .985 * math.cos(a), vault_y(-WX * .985 * math.cos(a)) - .05, z) for a in (j / 20 * math.pi for j in range(21))]
        o.append(tube('rib', pts, .085, 5, GREEN_D))
        for s in (-1, 1):
            o.append(box('foot', (s * (WX - .12), SPRING - .12, z), (.26, .42, .30), GREEN_D, bevel=0))
    # floor: large dark slabs with thin joints
    vs, fs, cs = [], [], []
    S = 1.55
    for i in range(-4, 4):
        for j in range(13):
            x0, z0 = i * S + .012, BZ - .02 + j * S
            c = mix(FLOOR, hexc('#3f4248'), rnd.random())
            b = len(vs)
            for q in range(3):
                for p in range(3):
                    vs.append((x0 + p * (S - .024) / 2, GY, z0 + q * (S - .024) / 2))
            for q in range(2):
                for p in range(2):
                    a = b + q * 3 + p
                    fs.append((a, a + 3, a + 4, a + 1)); cs.append(c)
    o.append(mesh('floor', vs, fs, lambda f, v: cs[f]))
    o.append(surf('joint', lambda u, v: ((u - .5) * 13, GY - .01, BZ + v * (FZ - BZ)), 2, 6, hexc('#1a1b1e'), flip=True))
    # strip lamps along both walls, a pipe and two cables above the band
    for s in (-1, 1):
        for i in range(4):
            z = -3.3 + i * 4.1
            o.append(box('housing', (s * (WX - .24), 2.93, z), (.34, .10, 2.3), hexc('#c9ccc8'), bevel=0))
            o.append(lamp((s * (WX - .26), 2.83, z), (.20, .08, 2.16)))
        for y, r, c in ((2.52, .035, IRON), (2.43, .022, hexc('#6b2b25')), (2.37, .022, IRON)):
            o.append(tube('cable', [(s * (WX - .05), y + .012 * math.sin(i * 1.9), BZ + i * (FZ - BZ) / 10) for i in range(11)], r, 4, c))
    return o


GLOW = []


def lamp(c, s):
    m = bpy.data.materials.get('lamp') or bpy.data.materials.new('lamp')
    m.use_nodes = True
    p = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
    p.inputs['Emission Color'].default_value = (*hexc('#ffe6c2'), 1)
    p.inputs['Emission Strength'].default_value = 30
    ob = box('glow', c, s, (1, 1, 1), bevel=0, mat=m)
    GLOW.append(ob)
    return ob


def art():
    """Fields of the painted picture, counted from the top left: 0-3 posters, 4-5 signs."""
    o = []
    def field(i, hx=1.0):
        c, r = i % 4, i // 4
        return lambda u, v: ((c + .5 + (u - .5) * .98) / 4, 1 - (r + v) / 2) if r == 0 else ((i - 4 + u) / 2, .5 - v * .25)
    grey = (.8, .8, .8)
    def panel(i, f, w, h):
        F = field(i)
        ob = surf('art', f, 6, 6, grey)
        l = ob.data.uv_layers.new(name='UV')
        for lp in ob.data.loops:
            k = lp.vertex_index
            l.data[lp.index].uv = F(k % 7 / 6, k // 7 / 6)
        o.append(ob)
    fr = []
    W, H = 1.5, 2.15
    for i, (s, z) in enumerate(((-1, -1.05), (-1, -3.6), (1, -3.6), (1, -1.05))):
        panel(i, lambda u, v, s=s, z=z: (s * (WX - .06), 1.42 - v * H, z + s * (u - .5) * W), W, H)
        x = s * (WX - .05)
        for a, b in (((x, 1.45, z), (.07, .07, W + .14)), ((x, 1.42 - H - .03, z), (.07, .07, W + .14)),
                     ((x, 1.42 - H / 2, z - W / 2 - .035), (.07, H + .07, .07)), ((x, 1.42 - H / 2, z + W / 2 + .035), (.07, H + .07, .07))):
            fr.append(box('frame', a, b, hexc('#2a2d30'), bevel=0))
    for i, s in ((4, -1), (5, 1)):
        x = s * 3.72
        panel(i, lambda u, v, x=x: (x + (u - .5) * 1.5, 2.30 - v * .50, BZ + .13), 1.5, .5)
        fr.append(box('frame', (x, 2.05, BZ + .06), (1.58, .58, .12), hexc('#e8e4d8'), bevel=.02))
    return o, fr


def amplifier():
    """our own cabinet: black leathercloth, cream piping, steel corners, cream knobs"""
    W, D, H = 6.2, 2.5, 1.9
    z0, z1 = -1.40, -1.40 + D
    o, cl = [], []
    c = (0, -.02 - H / 2, (z0 + z1) / 2)
    o.append(surf('top', lambda u, v: ((u - .5) * (W - .1), -.02, z0 + .05 + v * (D - .1)), 26, 12, TOLEX, flip=False))
    b = box('cab', (c[0], c[1] - .012, c[2]), (W, H, D), TOLEX, bevel=.05, seg=2)
    o.append(b)
    fz = z1 + .004
    pipe = hexc('#cfc6ae')
    for y in (-.13, -.62, -1.80):
        o.append(tube('pipe', [(-W / 2 + .12 + i * (W - .24) / 8, y, fz + .005) for i in range(9)], .017, 5, pipe))
    for s in (-1, 1):
        o.append(tube('pipe', [(s * (W / 2 - .12), -.13 - i * 1.67 / 4, fz + .005) for i in range(5)], .017, 5, pipe))
    o.append(surf('panel', lambda u, v: ((u - .5) * (W - .30), -.16 - v * .43, fz), 20, 3, hexc('#4b5157'), flip=False))
    cl.append(with_uv(surf('cloth', lambda u, v: ((u - .5) * (W - .28), -.65 - v * 1.12, fz), 20, 6, hexc('#6a5f55')), lambda x, y, z: UV(x, y)))
    for i in range(9):
        x = -2.35 + i * .47
        w = lambda a, y, b, x=x: (x + a, -.375 - b, fz + y)
        o.append(lathe('knob', [(.001, .15), (.085, .15), (.105, .125), (.125, 0)], 12, hexc('#ddd3bb'), warp=w))
        a = -.9 + (i * 37 % 19) / 10
        o.append(box('mark', (x + math.sin(a) * .06, -.375 + math.cos(a) * .06, fz + .155), (.018, .09, .012), IRON, bevel=0, rz=-a))
    o.append(lathe('jewel', [(.001, .06), (.05, .05), (.075, 0)], 10, hexc('#d23a2a'), warp=lambda a, y, b: (2.62 + a, -.375 - b, fz + y)))
    o.append(box('switch', (2.2, -.375, fz + .03), (.07, .16, .06), hexc('#b9bdc0'), bevel=.01))
    steel = hexc('#8f969c')
    for sx in (-1, 1):
        for sy in (0, 1):
            y = -.02 - sy * H
            for z in (z1,):
                o.append(box('corner', (sx * (W / 2 - .085), y + (.085 if sy else -.085), z - .085), (.19, .19, .19), steel, bevel=.05, seg=2))
        o.append(box('footr', (sx * 2.5, GY + .14, z1 - .4), (.4, .28, .4), IRON, bevel=.03))
        o.append(box('footr', (sx * 2.5, GY + .14, z0 + .4), (.4, .28, .4), IRON, bevel=.03))
    return o, cl


def guitar(x, z, lean, turn):
    """leans against the amplifier"""
    n = 40
    def r(a):                               # outline: two round halves and a waist
        return .62 + .13 * math.cos(2 * a) - .10 * math.sin(a) + .03 * math.cos(4 * a)
    face, side = hexc('#b5743a'), hexc('#5a2a1a')
    rim = [(math.cos(i / n * TAU) * r(i / n * TAU) * .86, math.sin(i / n * TAU) * r(i / n * TAU) * 1.22) for i in range(n)]
    vs = [(a, b, .11) for a, b in rim] + [(a, b, -.11) for a, b in rim] + [(0, 0, .11), (0, 0, -.11)]
    fs, cs = [], []
    for i in range(n):
        j = (i + 1) % n
        fs.append((i, j, 2 * n)); cs.append(face)
        fs.append((n + i, n + j, j, i)); cs.append(side)
        fs.append((n + j, n + i, 2 * n + 1)); cs.append(side)
    o = [mesh('body', vs, fs, lambda f, v: cs[f], smooth=False)]
    o[0]['solid'] = True
    dark = hexc('#1a120d')
    def disc(cx, cy, rr, zz, col, k=18):
        P = [(cx, cy, zz)] + [(cx + math.cos(i / k * TAU) * rr, cy + math.sin(i / k * TAU) * rr, zz) for i in range(k)]
        return mesh('d', P, [(0, i + 1, (i + 1) % k + 1) for i in range(k)], col, smooth=False)
    o += [disc(0, .16, .225, .113, hexc('#e8dcc0')), disc(0, .16, .19, .116, dark)]
    o.append(box('neck', (0, 1.25, .13), (.13, 1.95, .07), hexc('#3a2115'), bevel=0))
    o.append(box('head', (0, 2.36, .115), (.21, .40, .06), side, bevel=.02))
    o.append(box('bridge', (0, -.42, .13), (.42, .07, .05), dark, bevel=0))
    for i in range(4):
        o.append(tube('s', [(-.035 + i * .023, -.42, .165), (-.035 + i * .023, 2.2, .172)], .005, 3, hexc('#d8d4c8')))
    orient(o)
    g = join(o, 'guitar')
    g['done'] = True
    g.location = B((x, GY + .72, z)); g.rotation_euler = (lean, 0, turn)
    return g


def lights():
    for s in (-1, 1):                       # a soft fill from the front so that near things keep their shape
        l = bpy.data.lights.new('fill', 'AREA'); l.energy, l.size, l.color = 260, 3, hexc('#ffe6c4')
        o = bpy.data.objects.new('fill', l); bpy.context.collection.objects.link(o)
        o.location = B((s * 2.6, 4.3, 5.5)); o.rotation_euler = (Vector(B((0, -.4, 0))) - Vector(o.location)).to_track_quat('-Z', 'Y').to_euler()
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (.10, .13, .18, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = .5


tiles, rest = walls()
rest += hall()
pics, frames = art()
amp, cloth = amplifier()
g = guitar(3.62, .15, -.20, -.35)
lights()

if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3:
        preview(out, 300, 640, eye=(0, 3.3, 12.0), at=(0, 1.0, 0), fov=40, samples=32)
    else:
        preview(out, 1100, 620, eye=(0, 2.5, 7.4), at=(0, 1.1, 0), samples=32)
else:
    lamps = join(GLOW, 'lamps')
    orient([o for o in bpy.context.scene.objects if o.type == 'MESH' and not o.get('done')], eye=(0, 1.6, 7))
    keep = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    names = {o.name for o in tiles}, {o.name for o in pics}, {o.name for o in cloth}
    near = join([o for o in keep if o.name != lamps.name and not any(o.name in n for n in names)], 'set')
    t, a, c = join(tiles, 'tiles'), join(pics, 'art'), join(cloth, 'cloth')
    for ob in (near, t, a, c):
        bake_light(ob, 240)
    soften(t, 3); soften(c, 6); soften(a, 4); soften(near, 6, flat=True)
    # the lamps themselves are simply bright
    at = lamps.data.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
    for d in at.data:
        d.color = (*hexc('#fff1d6'), 1)
    lamps['part'] = 'lamps'
    write_glb(out, [near, t, a, c, lamps], normals=False, uvs=('tiles', 'art', 'cloth'), step=8)
