"""A wooden pail: staves, two iron hoops and a bow handle that hangs down in front.

Blender -b --factory-startup --python bucket.py -- set ../src/stage3d/models/bucket.glb [preview.png]
The stage's numbers for the heap (opening, floor) live in vessels.js, key `bucket`.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

out = out_path(1)
reset()
OAK, OAK_D, IRON, DARK, GRIP = map(hexc, ('#80502c', '#4a2a16', '#6a7078', '#2a170c', '#a5764a'))
RT, RB, H, S = 1.00, .77, 1.22, 18           # rim, foot, height, number of staves
rad = lambda y: RB + (RT - RB) * y / H + .03 * math.sin(y / H * math.pi)
tone = [rnd.random() for _ in range(S)]
long_ = [rnd.uniform(-.018, .02) for _ in range(S)]

# each stave: slightly round, with a dark joint on both sides
vs, fs, cs = [], [], []
ROWS = [0, .05, .3, .6, .9, 1.12, H]
A = [(-.5, -.028), (-.44, 0), (0, .014), (.44, 0), (.5, -.028)]
for k in range(S):
    a0 = (k + .5) / S * TAU
    b = len(vs)
    for y in ROWS:
        top = y == H
        for d, out_ in A:
            a, r = a0 + d / S * TAU, rad(y) + out_ - (.012 if top or y == 0 else 0)
            vs.append((math.cos(a) * r, y + (long_[k] if top else 0), math.sin(a) * r))
            c = mix(OAK, OAK_D, .1 + .5 * tone[k])
            cs.append(mix(c, DARK, .75) if abs(d) == .5 else mix(c, OAK_D, .22 * ((len(cs) * 7) % 3)))
    m = len(vs)
    for d, _ in A:                            # over the top edge to the inside
        a = a0 + d / S * TAU
        for r, y in ((RT - .085, H + long_[k]), (RT - .10, 1.07)):
            vs.append((math.cos(a) * r, y, math.sin(a) * r)); cs.append(mix(OAK, GRIP, .35) if y > 1 else DARK)
    for j in range(len(ROWS) - 1):
        for i in range(4):
            p = b + j * 5 + i
            fs.append((p, p + 5, p + 6, p + 1))
    e = b + (len(ROWS) - 1) * 5
    for i in range(4):
        fs.append((e + i, m + i * 2, m + i * 2 + 2, e + i + 1))
        fs.append((m + i * 2, m + i * 2 + 1, m + i * 2 + 3, m + i * 2 + 2))
staves = mesh('staves', vs, fs, lambda f, v: cs[v]); staves['solid'] = True
floor = lathe('floor', [(RT - .09, 1.065), (.001, 1.065)], 24, DARK)

def hoop(y, w):
    r0, r1 = rad(y - w / 2) + .012, rad(y + w / 2) + .012
    return lathe('hoop', [(r0, y - w / 2), (r0 + .02, y - w / 2), (r1 + .02, y + w / 2), (r1, y + w / 2)], 36, IRON)
hoops = [hoop(.22, .12), hoop(.95, .12)]
rivets = [lathe('rivet', [(.022, 0), (.001, .016)], 6, IRON, warp=lambda x, y, z, q=q, h=h: (math.cos(q) * (rad(h) + .032 + y) - math.sin(q) * x, h + z, math.sin(q) * (rad(h) + .032 + y) + math.cos(q) * x))
          for h in (.22, .95) for q in (1.15, 1.25)]
# ears and the bow
ears = [lathe('ear', [(.085, -.02), (.085, .02), (.001, .035)], 10, IRON, warp=lambda x, y, z, s=s: (s * (rad(1.07) + .02 + y), 1.07 + z, x)) for s in (-1, 1)]
X = rad(1.07) + .075
arc = [(X * math.cos(t), 1.07 - .70 * math.sin(t), 1.10 * math.sin(t) ** .7 if 0 < t < math.pi else 0) for t in (math.pi * i / 24 for i in range(25))]
bow = tube('bow', arc, .022, 6, IRON, axis=(0, 1, .6))
grip = tube('grip', arc[9:16], lambda t: .052 + .012 * math.sin(t * math.pi), 9, GRIP, axis=(0, 1, .6))

paint = join([staves, floor, grip], 'paint')
metal = join([*hoops, *rivets, *ears, bow], 'metal')
bake_ao(paint, floor=.36); bake_ao(metal, floor=.45)
write_glb(out, [paint, metal])
if len(sys.argv) > sys.argv.index('--') + 3:
    for m in (metal, paint):
        for i, d in enumerate(m.data.color_attributes['Col'].data):
            m.data.color_attributes['Alb'].data[i].color = d.color
    sun_and_sky(strength=2.5, sky_strength=.6)
    preview(out_path(2), 600, 480, eye=(0, 2.4, 6.5), at=(.1, 1.0, 0), fov=28)
