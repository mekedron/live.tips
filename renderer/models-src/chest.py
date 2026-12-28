"""A treasure chest: oak boards, steel straps, its lid open behind the money.
  chest.py -- chest.glb
The dark lining of the lid is what the money is seen against, in every scene.
Sizes are repeated in HEAPS.chest of src/stage3d/vessels.js.
Parts: paint, metal (the box) - lid, lidmetal, lidcloth (modelled open, hinged at HINGE) - full (closed small copy).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *
out = out_path(0)
reset()
OAK, OAK_D, OAK_L, STEEL, STEEL_L, LINE, LINE_D = map(hexc, ('#6a4426', '#2e1b0e', '#80562f', '#737b84', '#b4bcc4', '#0e2338', '#060f1a'))
W, D, H = 1.04, .62, .86            # half width, half depth at the rim, height
TAPER = .93
HINGE = (H, -D)                     # y, z
OPEN = math.radians(102)
RISE = .40

def taper(y): return TAPER + (1 - TAPER) * y / H

def boxy(parts_paint, parts_metal):
    # four boards in front and at the sides
    rows = 4
    for face in ('front', 'left', 'right', 'back'):
        for r in range(rows):
            y0, y1 = r * H / rows + .008, (r + 1) * H / rows - .008
            tone = rnd.random()
            def f(u, v, face=face, y0=y0, y1=y1):
                y = y0 + v * (y1 - y0); k = taper(y); s = (u - .5) * 2
                if face == 'front': return (s * W * k, y, D * k)
                if face == 'back': return (-s * W * k, y, -D * k)
                if face == 'left': return (-W * k, y, s * D * k)
                return (W * k, y, -s * D * k)
            n, m = {'front': (2, 3), 'back': (1, 1)}.get(face, (1, 3))
            c = mix(OAK, OAK_D, .15 + .35 * tone)
            parts_paint.append(surf('board', f, n, m, lambda u, v, c=c, q=r: mix(c, (OAK_L, OAK_D, OAK, OAK_D, OAK_L)[(int(v * 3) + q * 2) % 5], .22 + .10 * math.sin(q * 3)), soft=False, flip=True))
    # dark joints behind the boards
    parts_paint.append(mesh('core', [(sx * W * .985 * taper(y), y, sz * D * .975 * taper(y)) for y in (0.0, H - .01) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))],
                            [(0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], OAK_D, smooth=False))
    # feet and corner irons, straps, the light steel edge on top
    for sx in (-1, 1):
        for sz in (-1, 1):
            for y0, y1 in ((0, .20), (H - .20, H)):
                k = taper((y0 + y1) / 2)
                parts_metal.append(box('corner', (sx * (W * k - .075), (y0 + y1) / 2, sz * (D * k - .075)), (.20, y1 - y0, .20), STEEL, bevel=.018 if sz > 0 else 0))
    for x in (-.56, .56):
        parts_metal.append(strap([(x * taper(y), y, D * taper(y) + .012) for y in (0.0, .3, .6, H)], .13))
    for z0, w in ((D, W), (-D, W)):
        parts_metal.append(box('edge', (0, H - .012, z0 - math.copysign(.035, z0)), (2 * W + .04, .05, .09), STEEL_L, bevel=.014))
    for x0 in (-W, W):
        parts_metal.append(box('edge', (x0 - math.copysign(.035, x0), H - .012, 0), (.09, .05, 2 * D), STEEL_L, bevel=.014))
    # studs on the straps
    for x in (-.56, .56):
        for y in (.14, .43, .70):
            parts_metal.append(lathe('stud', [(.034, 0), (.026, .020), (.001, .030)], 7, STEEL_L, warp=lambda a, b, c, x=x, y=y: (x * taper(y) + a, y + c, D * taper(y) + .03 + b)))

def strap(P, w, up=(1, 0, 0)):
    vs, fs = [], []
    P = [Vector(p) for p in P]; s = Vector(up) * w / 2
    n = len(P)
    for i, p in enumerate(P):
        d = (P[min(n - 1, i + 1)] - P[max(0, i - 1)]).normalized(); q = s.cross(d).normalized() * .022
        vs += [tuple(p - s), tuple(p - s * .86 + q), tuple(p + s * .86 + q), tuple(p + s)]
    for i in range(n - 1):
        for j in range(3):
            a = i * 4 + j; fs.append((a, a + 1, a + 5, a + 4))
    return mesh('strap', vs, fs, STEEL, smooth=False)

paint, metal = [], []
boxy(paint, metal)
# the lock plate with a key hole
metal.append(mesh('plate', [(-.15, .80, D + .035), (.15, .80, D + .035), (.17, .60, D + .03), (.0, .47, D + .025), (-.17, .60, D + .03)], [(0, 1, 2, 3, 4)], STEEL_L, smooth=False))
paint.append(mesh('hole', [(-.022, .70, D + .04), (.022, .70, D + .04), (.038, .585, D + .04), (-.038, .585, D + .04)], [(0, 1, 2, 3)], (.006, .005, .005), smooth=False))
# rings at the ends to carry it
for s in (-1, 1):
    metal.append(tube('ring', [(s * (W * .97 + .05 + .035 * math.sin(a)), .47 + .14 * math.sin(a) - .05, .19 * math.cos(a)) for a in (i / 12 * TAU for i in range(12))], .024, 4, STEEL, closed=True, axis=(1, 0, 0)))
# lining: sides and the false floor just under the rim
IW, ID, FL = W - .085, D - .085, .735
def inner(u, v):
    P = [(-IW, ID), (IW, ID), (IW, -ID), (-IW, -ID), (-IW, ID)]
    t = u * 4; i = min(3, int(t)); w = t - i
    return (P[i][0] + (P[i + 1][0] - P[i][0]) * w, H - v * (H - FL), P[i][1] + (P[i + 1][1] - P[i][1]) * w)
paint.append(surf('lining', inner, 16, 1, LINE))
paint.append(surf('floor', lambda u, v: ((u - .5) * 2 * IW, FL, (v - .5) * 2 * ID), 8, 5, LINE_D))

# ---- the lid, in its closed place, then swung open
def swing(p, a=OPEN):
    x, y, z = p; dy, dz = y - HINGE[0], z - HINGE[1]
    return (x, HINGE[0] + dz * math.sin(a) + dy * math.cos(a), HINGE[1] + dz * math.cos(a) - dy * math.sin(a))

def dome(t, d=0.0, w=W):            # t 0..1 from the back edge over the top to the front
    a = math.pi * (1 - t)
    c, s = math.cos(a), math.sin(a)
    return (H + .06 + (RISE - d) * abs(s) ** .8, math.copysign(abs(c) ** .8, c) * (D - d))

def lid_parts(pt, wood, met, low=False):
    n = 7 if not low else 5
    N = 12 if not low else 8
    for b in range(n):
        tone = rnd.random(); c = mix(OAK, OAK_D, .1 + .4 * tone)
        def f(u, v, b=b):
            t = (b + .03 + v * .94) / n
            y, z = dome(t); return pt((( u - .5) * 2 * W, y, z))
        wood.append(surf('lboard', f, 2 if not low else 1, 2 if not low else 1, lambda u, v, c=c, q=b: mix(c, (OAK_L, OAK_D, OAK)[(int(v * 3) + q) % 3], .22)))
    for s in (-1, 1):                # the two ends
        P = [dome(i / N) for i in range(N + 1)]
        vs = [pt((s * (W - .004), H + .02, 0))] + [pt((s * (W - .004), y, z)) for y, z in P]
        wood.append(mesh('lend', vs, [(0, i + 1, i + 2) for i in range(N)], mix(OAK, OAK_D, .35), smooth=False))
        met.append(tube('lrim', [pt((s * (W - .01), y + .006, z * 1.01)) for y, z in P], .035 if not low else .045, 4, STEEL_L, axis=(1, 0, 0)))
    for x in (-.56, .56):
        Q = [dome(i / N, -.014) for i in range(N + 1)]
        vs, fs = [], []
        for y, z in Q:
            vs += [pt((x - .065, y, z)), pt((x + .065, y, z))]
        for i in range(N): fs.append((i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2))
        met.append(mesh('lstrap', vs, fs, STEEL, smooth=False))
    for z in (-D, D):
        met.append(bar(pt, z, low))

def bar(pt, z, low):
    x, y0, y1, d = W + .015, H + .015, H + .075, .03
    vs = [pt((sx * x, y, z + sz * d)) for sx in (-1, 1) for y in (y0, y1) for sz in (-1, 1)]
    return mesh('lbar', vs, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], STEEL_L, smooth=False)

lid, lidmetal = [], []
lid_parts(swing, lid, lidmetal)
# inside of the lid: quilted dark cloth
def cloth(u, v):
    y, z = dome(.03 + v * .94, .055)
    q = .012 * math.sin(u * TAU * 5) * math.sin(v * TAU * 3)
    return swing(((u - .5) * 2 * (W - .05), y - q - .03, z))
lcloth = []
lcloth.append(surf('cloth', cloth, 15, 8, lambda u, v: mix(LINE, LINE_D, .25 + .35 * v), soft=True))
for s in (-1, 1):
    P = [dome(.03 + i / 10 * .94, .055) for i in range(11)]
    vs = [swing((s * (W - .05), H + .03, 0))] + [swing((s * (W - .05), y - .03, z)) for y, z in P]
    lcloth.append(mesh('cend', vs, [(0, i + 1, i + 2) for i in range(10)], LINE_D, smooth=False))
# ---- the closed copy for the sides
fw, fm = [], []
lid_parts(lambda p: p, fw, fm, low=True)
sm = []
for face in range(4):
    def f(u, v, face=face):
        y = v * H; k = taper(y); s = (u - .5) * 2
        return [(s * W * k, y, D * k), (W * k, y, -s * D * k), (-s * W * k, y, -D * k), (-W * k, y, s * D * k)][face]
    sm.append(surf('cf', f, 1, 4, lambda u, v: mix(OAK, OAK_D, .15 + .35 * ((int(v * 4) * 7) % 3) / 2), flip=True))
for x in (-.56, .56):
    sm.append(strap([(x * TAPER, 0, D * TAPER + .012), (x, H, D + .012)], .15))
for sx in (-1, 1):
    for y in (.09, H - .09):
        sm.append(box('cc', (sx * (W * taper(y) - .08), y, D * taper(y) - .08), (.23, .19, .23), STEEL, bevel=0))
sm.append(box('ce', (0, H - .015, D - .02), (2 * W + .04, .055, .09), STEEL_L, bevel=0))
sm.append(box('lock', (0, H - .04, D + .03), (.26, .34, .05), STEEL_L, bevel=0))
full = fw + fm + sm

M = [join(paint, 'paint'), join(metal, 'metal'), join(lid, 'lid'), join(lidmetal, 'lidmetal'), join(lcloth, 'lidcloth'), join(full, 'full')]
orient(M)
place(M[5], (6, 0, 0)); bpy.context.view_layer.update()
for m in M: bake_ao(m, 64, floor=.34)
place(M[5], (0, 0, 0)); bpy.context.view_layer.update()
write_glb(out, M)
