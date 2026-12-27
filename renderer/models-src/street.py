"""Night street: a row of old crates as the table, a dark alley behind the vessel, lit shop
windows and lanterns at its sides, wet cobbles and a night sky.

Blender -b --factory-startup --python street.py -- set  ../src/stage3d/models/street.glb
Blender -b --factory-startup --python street.py -- look preview.png [phone]

`set` bakes the light of moon, lanterns and windows into every part; the stage shows them
unlit. Parts:
  set     painted in the vertices
  brick   wears bricks             (u, v = (x or z, y) / 40 + .5)
  stones  wet cobbles              (u, v = (x, z) / 40 + .5)
  wood    wears a grain            (u, v = (along the grain, across) / 40 + .5)
  art     signs and posters, painted by scenes/street.js into one picture
  shop    what lies behind the lit windows, from the same picture; not baked, it glows
  sign    the board on the middle crate; the stage may leave it out
  lamps   simply bright
  gloss   light mirrored on the wet ground; the stage adds it to what is there
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

mode, out = out_path(0), out_path(1)
sc = reset()
WALL_L, WALL_R, STONE, STONE_D = map(hexc, ('#6f6258', '#5d6470', '#7d7a78', '#3b3d44'))
TEAL, TEAL_D, PLUM, PLUM_D = map(hexc, ('#1f5058', '#0d2a30', '#5c2436', '#2c1019'))
WOOD, WOOD_D, WOOD_L, IRON = map(hexc, ('#5a4030', '#2a1c14', '#745540', '#181a1f'))
WARM, CREAM = map(hexc, ('#ffc27a', '#d8cbb0'))
GY, BZ, FZ, WX, AX, TOP = -2.5, -4.0, 12.5, 5.7, 1.95, 6.3   # ground, house fronts, front end, side walls, alley, eaves
UV = lambda a, y: (a / 40 + .5, y / 40 + .5)
rest, brick, stones, wood, pics, shop, sign, GLOW, gloss = [], [], [], [], [], [], [], [], []

# fields of the painted picture: x0, y0, x1, y1 from the top left
F_BAKERY, F_MUSIC = (0, 0, .5, .5), (.5, 0, 1, .5)
F_SIGN_L, F_SIGN_R = (0, .5, .5, .625), (.5, .5, 1, .625)
F_ROOM, F_POST1, F_POST2, F_BOARD = (0, .625, .25, 1), (.25, .625, .5, 1), (.5, .625, .75, 1), (.75, .625, 1, 1)


def light(kind, p, energy, col, size=.1, at=None, angle=60):
    l = bpy.data.lights.new('l', kind); l.energy, l.color = energy, hexc(col)
    if kind == 'SUN':
        l.angle = size
    else:
        l.shadow_soft_size = size
    if kind == 'SPOT':
        l.spot_size, l.spot_blend = math.radians(angle), 1
    o = bpy.data.objects.new('l', l); bpy.context.collection.objects.link(o); o.location = B(p)
    if at:
        o.rotation_euler = (Vector(B(at)) - Vector(B(p))).to_track_quat('-Z', 'Y').to_euler()


def art(field, f, nu, nv, to=None, col=(.8, .8, .8)):
    x0, y0, x1, y1 = field
    e = .004
    ob = surf('art', f, nu, nv, col, soft=callable(col))
    l = ob.data.uv_layers.new(name='UV')
    for lp in ob.data.loops:
        k = lp.vertex_index
        u, v = k % (nu + 1) / nu, k // (nu + 1) / nv
        l.data[lp.index].uv = (x0 + e + u * (x1 - x0 - 2 * e), 1 - (y0 + e + v * (y1 - y0 - 2 * e)))
    (pics if to is None else to).append(ob)
    return ob


def rect(x0, x1, y1, y0, z):
    """a sheet facing the audience, v runs downwards"""
    return lambda u, v: (x0 + u * (x1 - x0), y1 + v * (y0 - y1), z)


def bar(x0, x1, y0, y1, z, col, to=rest, deep=.10):
    ob = box('bar', ((x0 + x1) / 2, (y0 + y1) / 2, z), (x1 - x0, y1 - y0, deep), col, bevel=0)
    to.append(ob)
    return ob


def bricks(f, nu, nv, col, side=False, **k):
    brick.append(with_uv(surf('brick', f, nu, nv, col, soft=callable(col), **k), (lambda x, y, z: UV(z, y)) if side else (lambda x, y, z: UV(x, y))))


def panes(x0, x1, y0, y1, z, nx, ny, frame):
    """glazing bars"""
    w = .045
    for i in range(1, nx):
        x = x0 + (x1 - x0) * i / nx
        rest.append(surf('pane', rect(x - w / 2, x + w / 2, y1, y0, z), 1, 3, frame))
    for i in range(1, ny):
        y = y0 + (y1 - y0) * i / ny
        rest.append(surf('pane', rect(x0, x1, y + w / 2, y - w / 2, z + .004), 3, 1, frame))


def lantern(x, y, z, s=1.0, hang=True):
    """a street lantern: four panes under an iron roof"""
    at = lambda a, b, c: (x + a * s, y + b * s, z + c * s)
    GLOW.append(lathe('glass', [(.085, -.19), (.15, .13)], 4, hexc('#ffd08a'), smooth=False, warp=at))
    rest.append(lathe('roof', [(.20, .12), (.15, .20), (.05, .31), (.03, .36), (.001, .40)], 8, IRON, warp=at))
    rest.append(lathe('foot', [(.10, -.18), (.09, -.23), (.001, -.26)], 6, IRON, warp=at))
    for i in range(4):
        a = i / 4 * TAU
        rest.append(tube('rib', [at(math.cos(a) * .09, -.19, math.sin(a) * .09), at(math.cos(a) * .155, .13, math.sin(a) * .155)], .012 * s, 3, IRON))
    light('POINT', (x, y - .02, z + .02), 34 * s, '#ffbd73', .14)


# ------------------------------------------------------------------ the crates
def planks(x0, x1, y, z0, z1, n, col, cut):
    """boards that lie along x, with gaps"""
    d = (z1 - z0) / n
    for i in range(n):
        a, b = z0 + i * d + .012, z0 + (i + 1) * d - .012
        c = mix(col, WOOD_D, .08 + .3 * rnd.random())
        prof = [(a, -.10), (a, -.012), (a + .02, 0), ((a + b) / 2, 0), (b - .02, 0), (b, -.012), (b, -.10)]
        ob = surf('plank', lambda u, v: (x0 + u * (x1 - x0), y + prof[round(v * 6)][1], prof[round(v * 6)][0]), cut, 6, c, flip=True)
        wood.append(with_uv(ob, lambda x, y, z, i=i: UV(x + i * 7.3, z + y)))


def crate(x0, x1, z, board=False):
    """the front and the ends of a crate made of slats"""
    y1, y0, n = -.12, GY + .02, 5
    h = (y1 - y0) / n
    for i in range(n):
        c = mix(WOOD, WOOD_D, .1 + .35 * rnd.random())
        ob = surf('slat', rect(x0, x1, y1 - i * h - .02, y1 - (i + 1) * h + .02, z), 8, 2, c)
        wood.append(with_uv(ob, lambda x, y, z, i=i: UV(x + i * 5.1 + x0, y)))
        for s, x in ((-1, x0), (1, x1)):
            ob = surf('end', lambda u, v, x=x: (x, y1 - i * h - .02 - v * (h - .04), z - u * 2.0), 3, 1, mix(c, WOOD_D, .3))
            wood.append(with_uv(ob, lambda x, y, z, i=i: UV(z + i * 5.1, y)))
    rest.append(surf('gap', rect(x0 + .01, x1 - .01, y1, y0, z - .05), 2, 4, hexc('#070605')))
    for x in (x0 + .11, x1 - .11):
        for d in (-.10, .10):
            rest.append(surf('edge', lambda u, v, x=x + d: (x, y1 + v * (y0 - y1), z + .055 - u * .055), 1, 6, mix(WOOD_L, WOOD_D, .5)))
        ob = surf('post', rect(x - .10, x + .10, y1, y0, z + .055), 2, 9, WOOD_L)
        wood.append(with_uv(ob, lambda a, b, c: UV(b, a)))
        for y in (y1 - .14, y0 + .16):
            rest.append(surf('iron', rect(x - .085, x + .085, y + .09, y - .09, z + .062), 1, 1, hexc('#3a3d44')))


def table():
    planks(-3.36, 3.36, -.02, -1.55, 1.24, 6, WOOD, 20)
    crate(-1.14, 1.14, 1.06)
    for s in (-1, 1):
        crate(*sorted((s * 1.24, s * 3.22)), .96)
    # the painted board on the middle crate
    sign.append(art(F_BOARD, rect(-.56, .56, -.25, -1.14, 1.10), 6, 6)); pics.remove(sign[0])


# ------------------------------------------------------------------ the houses
def house(s):
    """left (s = -1): the bakery; right: the music shop. x runs from the alley outwards"""
    X = lambda a: s * a
    main, dark = (TEAL, TEAL_D) if s < 0 else (PLUM, PLUM_D)
    col = WALL_L if s < 0 else WALL_R
    R = lambda a, b, y1, y0, z: rect(*sorted((X(a), X(b))), y1, y0, z)
    # upper floors, with a hole for nothing: windows sit in front of the wall
    bricks(R(AX, WX, TOP, 2.45, BZ), 9, 9, lambda u, v: mix(mix(col, STONE_D, .55), col, ss(.1, .9, v)))
    # corner stones at the alley, up to the eaves
    n = 15
    for i in range(n):
        h = (TOP - GY) / n
        w = .42 if i % 2 else .28
        rest.append(surf('quoin', R(AX - .005, AX + w, GY + (i + 1) * h - .015, GY + i * h + .015, BZ + .045), 2, 2, mix(STONE, STONE_D, .15 + .35 * rnd.random())))
    # shop front
    a0, a1, d0, d1 = AX + .52, 4.45, 4.62, WX - .12          # window, door
    z = BZ + .16
    bar(*sorted((X(AX + .40), X(WX))), 1.92, 2.46, z, main)                     # board for the name
    bar(*sorted((X(AX + .34), X(WX))), 2.46, 2.56, z + .08, mix(main, CREAM, .22), deep=.34)
    rest.append(surf('riser', R(AX + .44, 4.56, -1.06, GY, z), 8, 5, main))
    for i in range(3):                                                          # raised panels under the window
        w = (a1 - a0) / 3
        rest.append(surf('panel', R(a0 + i * w + .08, a0 + (i + 1) * w - .08, -1.24, -2.22, z + .02), 2, 3, mix(main, dark, .55)))
    bar(*sorted((X(a0 - .08), X(a1 + .08))), -1.10, -1.0, z + .07, mix(main, CREAM, .2), deep=.24)
    for a in (AX + .46, 4.535, WX - .06):
        bar(*sorted((X(a - .07), X(a + .07))), GY, 1.92, z + .02, mix(main, CREAM, .07), deep=.14)
    art(F_BAKERY if s < 0 else F_MUSIC, R(a0, a1, 1.92, -1.0, BZ - .28), 6, 6, shop, lambda u, v: mix((1, 1, 1), (.46, .42, .40), ss(.25, .8, math.hypot((u - .5) * 1.5, (v - .42) * 1.2))))
    panes(*sorted((X(a0), X(a1))), -1.0, 1.92, BZ + .19, 3, 3, mix(main, CREAM, .10))
    for a, b in ((AX, a0), (a1, d0), (d1, WX)):                                  # wall between them
        rest.append(surf('wall', R(a, b, 2.5, GY, BZ), 1, 5, mix(STONE_D, dark, .3)))
    for a in (a0, a1):                                                          # reveals
        rest.append(surf('reveal', lambda u, v, a=a: (X(a), -1.0 + v * 2.92, BZ + .2 - u * .5), 1, 3, main))
    # door with a small lit pane
    rest.append(surf('door', R(d0, d1, 1.92, GY, BZ + .02), 4, 8, dark))
    rest.append(surf('leaf', R(d0 + .10, d1 - .10, -.55, GY + .25, BZ + .05), 2, 3, main))
    art(F_ROOM, R(d0 + .14, d1 - .14, 1.55, -.35, BZ + .05), 2, 3, shop, (.55, .50, .46))
    # the name
    art(F_SIGN_L if s < 0 else F_SIGN_R, R(a0 + .05, a1 + .1, 2.42, 1.96, BZ + .222), 8, 2, shop, (.42, .37, .32))
    # windows upstairs
    for k, (c, y) in enumerate(((2.98, 3.35), (4.55, 3.35), (2.98, 5.05), (4.55, 5.05))):
        lit = k in ((1, 2) if s < 0 else (0,))
        y1 = y + 1.10
        bar(*sorted((X(c - .48), X(c + .48))), y - .10, y, BZ + .10, STONE, deep=.26)
        bar(*sorted((X(c - .46), X(c + .46))), y1, y1 + .10, BZ + .06, STONE, deep=.16)
        if lit:
            art(F_ROOM, R(c - .38, c + .38, y1, y, BZ + .02), 2, 2, shop, (.62, .56, .50))
        else:
            rest.append(surf('dark', R(c - .38, c + .38, y1, y, BZ + .02), 2, 2, lambda u, v: mix(hexc('#24344c'), hexc('#0b1018'), v), soft=True))
        panes(*sorted((X(c - .38), X(c + .38))), y, y1, BZ + .05, 2, 2, STONE)
        for q in (-1, 1):                                                       # shutters
            b = c + q * .60
            rest.append(surf('shutter', R(b - .17, b + .17, y1, y, BZ + .05), 1, 7, lambda u, v: mix(main, dark, .15 + .5 * (int(v * 7) % 2))))
    # eaves and roof
    bar(*sorted((X(AX - .12), X(WX))), TOP - .06, TOP + .10, BZ + .14, STONE_D, deep=.5)
    rest.append(surf('roof', lambda u, v: (X(AX - .1 + u * (WX - AX + .1)), TOP + .1 + v * 1.7, BZ + .3 - v * 1.7), 6, 4, lambda u, v: mix(hexc('#39404d'), hexc('#20242d'), v), soft=True))
    # a lantern at the corner of the alley
    lx, ly, lz = X(AX + .20), 2.98, BZ + .62
    rest.append(tube('arm', [(lx, ly + .15, BZ + .04), (lx, ly + .55, BZ + .22), (lx, ly + .60, lz - .10), (lx, ly + .38, lz)], .022, 5, IRON))
    lantern(lx, ly, lz)


def awning():
    """striped cloth over the music shop"""
    x0, x1 = AX + .42, 4.6
    f = lambda u, v: (x0 + u * (x1 - x0), 2.02 - v * .42 - .03 * math.sin(v * math.pi), BZ + .24 + v * .82)
    S, C = hexc('#7c2f3c'), hexc('#b9ab93')
    rest.append(surf('awning', f, 18, 3, lambda u, v: (S, C)[int(u * 9) % 2]))
    rest.append(surf('valance', lambda u, v: (x0 + u * (x1 - x0), 1.60 - v * (.10 + .07 * abs(math.sin(u * 9 * math.pi))), BZ + 1.06), 36, 1, lambda u, v: (S, C)[int(u * 9) % 2]))


def alley():
    """narrow and dark; far behind stands one more roof"""
    E = -14.5
    for s in (-1, 1):
        bricks(lambda u, v, s=s: (s * AX, GY + v * (TOP - GY), BZ - u ** 1.4 * (BZ - E)), 7, 9, lambda u, v: mix(hexc('#4c5262'), hexc('#262b38'), ss(0, .35, u)), side=True)
    far = hexc('#090e19')
    GLOW.append(surf('far', rect(-AX, AX, 3.0, GY, E), 2, 3, far))
    GLOW.append(mesh('gable', [(-AX, 3.0, E), (AX, 3.0, E), (.35, 4.35, E)], [(0, 1, 2)], far))
    GLOW.append(surf('chimney', rect(.62, 1.0, 4.75, 3.6, E - .02), 1, 1, far))
    GLOW.append(surf('pot', rect(.56, 1.06, 4.86, 4.72, E - .01), 1, 1, far))


def sides():
    """the houses left and right, up to behind the audience's eye"""
    for s in (-1, 1):
        zf = lambda u: BZ + u ** 1.6 * (FZ - BZ)
        c = WALL_L if s < 0 else WALL_R
        bricks(lambda u, v, s=s: (s * WX, GY + v * (TOP + 1.6 - GY), zf(u)), 14, 12, lambda u, v: mix(c, STONE_D, .25 + .3 * v), side=True)
        rest.append(surf('plinth', lambda u, v, s=s: (s * (WX - .07), GY + v * .62, zf(u)), 14, 2, STONE_D))
        # a poster near the shop, a dark door further on
        rest.append(surf('back', lambda u, v, s=s: (s * (WX - .03), 1.30 - v * 1.75, -1.9 + s * (u - .5) * 1.26), 2, 3, hexc('#241a14')))
        art(F_POST1 if s < 0 else F_POST2, lambda u, v, s=s: (s * (WX - .06), 1.22 - v * 1.60, -1.9 + s * (u - .5) * 1.10), 4, 5)


def ground():
    x1 = WX + .1
    stones.append(with_uv(surf('stones', lambda u, v: ((u - .5) * 2 * x1, GY, -14.5 + (1 - (1 - v) ** 1.0) * (FZ + 14.5)), 20, 44, hexc('#4a505c'), flip=False), lambda x, y, z: UV(x, z)))
    # mirrored light: warm under the windows and lanterns, cool in front of the crates
    def pool(x, z, rx, rz, c, nu=8, nv=8):
        gloss.append(surf('gloss', lambda u, v: (x + (u - .5) * 2 * rx, GY + .012, z + (v - .5) * 2 * rz), nu, nv,
                          lambda u, v: mix((0, 0, 0), c, max(0, 1 - math.hypot((u - .5) * 2, (v - .5) * 2)) ** 1.5), soft=True))
    for s in (-1, 1):
        pool(s * 4.4, -1.4, 1.2, 2.5, hexc('#c77a35'))
        pool(s * 1.9, 3.1, .8, 2.4, hexc('#9a6535'))
    pool(0, 3.3, 1.7, 2.4, hexc('#6c8cc4'))


def lamppost(x, z):
    at = lambda a, b, c: (x + a, b, z + c)
    rest.append(lathe('post', [(.20, GY), (.20, GY + .22), (.13, GY + .34), (.10, GY + .9), (.12, GY + .95), (.065, GY + 1.02), (.05, 2.35), (.09, 2.42), (.05, 2.50), (.05, 2.66)], 8, IRON, warp=at))
    for s in (-1, 1):
        rest.append(tube('cross', [at(0, 2.44, 0), at(s * .30, 2.44, 0)], .02, 4, IRON))
    lantern(x, 2.95, z, 1.35)


def tub(x, z):
    """a small bay tree in a tub"""
    at = lambda a, b, c: (x + a, b, z + c)
    rest.append(lathe('tub', [(.24, GY), (.31, GY + .5), (.34, GY + .5), (.34, GY + .56), (.001, GY + .53)], 10, hexc('#5a3c2a'), warp=at))
    rest.append(tube('stem', [at(0, GY + .5, 0), at(.02, GY + 1.45, 0)], .035, 5, WOOD_D))
    L, D = hexc('#3f6a48'), hexc('#16301f')
    rest.append(lathe('leaves', smooth_profile([(.001, -.46), (.28, -.36), (.45, -.12), (.46, .12), (.30, .36), (.001, .47)], 9), 16, lambda u, v: mix(D, L, .3 + .7 * abs(math.sin(u * 37 + v * 23))),
                      warp=lambda a, b, c: at(a * (1 + .10 * math.sin(b * 19 + a * 13)), GY + 1.80 + b, c * (1 + .1 * math.sin(a * 17)))))


table(); house(-1); house(1); awning(); alley(); sides(); ground()
lamppost(-4.15, -1.95)
tub(4.75, -2.6)

light('SUN', (-5, 9, 6), .42, '#8fb0ff', math.radians(6), at=(0, 0, 0))             # the moon
light('SPOT', (.7, 5.2, 3.2), 560, '#ffdcb0', .3, at=(0, 0, .1), angle=58)          # on the table; its lamp is out of the picture
light('AREA', (0, 3.2, 8.0), 330, '#d8dcf0', at=(0, -1.2, 0)); bpy.data.lights[-1].size = 4 if hasattr(bpy.data.lights[-1], 'size') else 0
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (.10, .15, .30, 1)
w.node_tree.nodes['Background'].inputs[1].default_value = .42


def glowing(name, k, tint=None):
    m = bpy.data.materials.new(name); m.use_nodes = True
    n = m.node_tree.nodes
    p = next(x for x in n if x.type == 'BSDF_PRINCIPLED')
    if tint:
        p.inputs['Emission Color'].default_value = (*tint, 1)
    else:
        a = n.new('ShaderNodeVertexColor'); a.layer_name = 'Alb'
        m.node_tree.links.new(a.outputs['Color'], p.inputs['Emission Color'])
    p.inputs['Emission Strength'].default_value = k
    return m


for obs, m in ((GLOW, glowing('glow', 2.0)), (shop, glowing('window', 1.5, WARM))):
    for ob in obs:
        ob.data.materials.clear(); ob.data.materials.append(m)
for ob in gloss:                               # no body: it neither casts a shadow nor catches light
    ob.hide_render = True

if mode == 'look':
    if len(sys.argv) > sys.argv.index('--') + 3:
        preview(out, 390, 844, eye=(0, 3.4, 11.5), at=(0, 1.15, 0), fov=42, samples=16)
    else:
        preview(out, 1100, 620, eye=(0, 2.7, 8.2), at=(0, 1.15, 0), samples=16)
else:
    parts = {'set': rest, 'brick': brick, 'stones': stones, 'wood': wood, 'art': pics, 'shop': shop, 'sign': sign, 'lamps': GLOW, 'gloss': gloss}
    orient([o for obs in parts.values() for o in obs], eye=(0, 1.8, 6.5))
    M = {k: join(obs, k) for k, obs in parts.items()}
    for k in ('sign', 'set', 'brick', 'stones', 'wood', 'art'):
        bake_light(M[k], int(os.environ.get('SAMPLES', 200)))
        M['sign'].hide_render = True           # what lies behind it is baked as if it were not there
    for k in ('shop', 'lamps', 'gloss'):
        me = M[k].data
        at = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
        for i, d in enumerate(at.data):
            d.color = me.color_attributes['Alb'].data[i].color
    soften(M['stones'], 3); soften(M['brick'], 2); soften(M['art'], 3); soften(M['sign'], 3); soften(M['wood'], 3, flat=True)
    write_glb(out, [M[k] for k in parts], normals=False, uvs=('brick', 'stones', 'wood', 'art', 'shop', 'sign'), step=8)
