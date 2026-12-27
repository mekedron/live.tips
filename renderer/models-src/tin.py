"""An old tin can: ribbed, with a paper label and its lid bent open to the right.

Blender -b --factory-startup --python tin.py -- set ../src/stage3d/models/tin.glb [preview.png]
The stage's numbers for the heap (opening, floor) live in vessels.js, key `tin`.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

out = out_path(1)
reset()
TIN, TIN_D, INSIDE = map(hexc, ('#b9bec4', '#7d848c', '#23272c'))
R, H, N = .88, 1.28, 40

# the wall: foot rim, ribs above and below the label, top rim
prof = [(.001, .03), (R - .06, .03), (R - .05, 0), (R - .01, .0), (R + .012, .03), (R - .012, .07)]
for y in (.13, .21):
    prof += [(R - .012, y - .03), (R + .008, y), (R - .012, y + .03)]
prof += [(R - .010, .28), (R - .010, 1.02)]
prof += [(R - .012, 1.05), (R + .008, 1.08), (R - .012, 1.11), (R - .012, 1.17), (R + .022, 1.20), (R + .028, 1.25), (R, H), (R - .03, 1.25)]
wall = lathe('wall', prof, N, TIN)
inner = lathe('inner', [(R - .03, 1.25), (R - .045, 1.16), (R - .06, 1.13), (.001, 1.125)], N, lambda u, v: mix(TIN_D, INSIDE, ss(0, .5, v)))   # dark, so that the first coins stand out

# the label, painted by the stage (labels.js): u around the front half, v from the top.
# The back half is its mirror image, so the two meet without a seam when the tin turns.
def paper(side):
    return lambda u, v: (math.cos(math.pi * (1 - u)) * (R + .004), 1.0 - v * .69, side * math.sin(math.pi * (1 - u)) * (R + .004))
label = surf('label', paper(1), 22, 2, (.8, .8, .8), uvs=True)
back = surf('back', paper(-1), 18, 2, (.8, .8, .8), uvs=True, flip=True)
back['solid'] = label['solid'] = False

# the lid, still held by a strip at the right; turned up and away from the money
hinge, tilt = Vector((R + .02, H, -.10)), math.radians(52)
def lid(rad, y):
    def f(x, _, z):
        p = Vector((x + rad, y + .008 * math.sin(2 * math.atan2(z, x)), z))
        q = Vector((p.x * math.cos(tilt) - p.y * math.sin(tilt), p.x * math.sin(tilt) + p.y * math.cos(tilt), p.z))
        q += hinge
        c, s = math.cos(.35), math.sin(.35)   # a little towards the audience
        x0, z0 = q.x - hinge.x, q.z - hinge.z
        return (hinge.x + x0 * c + z0 * s, q.y, hinge.z - x0 * s + z0 * c)
    return f
L = .62
disc = lathe('lid', [(.001, .0), (L * .42, .0), (L * .46, .022), (L * .50, 0), (L * .78, 0), (L * .82, .022), (L * .86, 0), (L, .004), (L + .015, -.012), (L, -.028), (.001, -.024)], 28, TIN, warp=lid(L, 0))
strip = tube('strip', [(R - .02, H - .04, -.10), (R + .02, H + .01, -.10), (R + .06, H + .06, -.115)], .045, 6, TIN)

metal = join([wall, disc, strip], 'metal')
paint = join([inner], 'paint')
label = join([label, back], 'label')
for o in (metal, paint, label):
    bake_ao(o, floor=.45)
write_glb(out, [paint, label, metal], uvs=('label',))
if len(sys.argv) > sys.argv.index('--') + 3:
    for m in (metal, paint, label):
        for i, d in enumerate(m.data.color_attributes['Col'].data):
            m.data.color_attributes['Alb'].data[i].color = d.color
    sun_and_sky(strength=2.5, sky_strength=.6)
    preview(out_path(2), 600, 480, eye=(0, 2.4, 6.5), at=(.1, 1.0, 0), fov=28)
