"""The leather purse that keeps a full hat: closed for the row at the side, open for the pour.

Blender -b --factory-startup --python bag.py -- ../src/stage3d/models/bag.glb [preview.png]
Parts: closed, open. Both stand on the origin, about 0.95 and 0.78 high.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

reset()
# dark saddle brown: only the money is gold (decision on TIP-29)
HIDE, HIDE_D, CORD, SEAL = map(hexc, ('#6b3d22', '#43230f', '#c9a878', '#e2ae45'))
hide = lambda u, v: mix(HIDE_D, HIDE, .6 + .4 * math.sin(u * 2 * TAU + v * 7) * math.sin(v * 9 + u * TAU))


def crumple(folds, y0, y1, amp):
    def w(x, y, z):
        a = math.atan2(z, x)
        k = 1 + amp * math.sin(a * folds) * ss(y0, y1, y) + .035 * math.sin(a * 3 + 1) + .02 * math.sin(a * 5 + y * 6)
        return (x * k, y + .03 * math.sin(a * 4) * ss(y1, y1 + .2, y), z * k)
    return w


shut = lathe('shut', smooth_profile([(.001, 0), (.30, 0), (.45, .07), (.50, .24), (.43, .44), (.25, .60), (.135, .68), (.15, .74), (.23, .84), (.27, .93)], 15),
             24, hide, soft=True, warp=crumple(8, .45, .66, .13))
mouth = lathe('mouth', [(.262, .925), (.15, .80), (.05, .74)], 24, HIDE_D, warp=crumple(8, .45, .66, .13))
cord = tube('cord', [(math.cos(i / 16 * TAU) * .165, .685 + .012 * math.sin(i), math.sin(i / 16 * TAU) * .165) for i in range(16)], .032, 5, CORD, closed=True)
ends = [tube('end', [(.03 * s, .68, .16), (.09 * s, .60, .27), (.12 * s, .47, .41)], .016, 4, CORD) for s in (-1, 1)]
knots = [lathe('knot', [(.001, -.035), (.03, -.02), (.036, 0), (.001, .035)], 6, CORD) for s in (-1, 1)]
for s, k in zip((-1, 1), knots):
    place(k, (.12 * s, .455, .425))
# a coin-shaped seal, the only gold on it
seal = lathe('seal', [(.001, .03), (.085, .03), (.105, .012), (.105, -.01)], 16, SEAL)
seal.rotation_euler = (math.radians(90 - 8), 0, 0)
seal.location = B((0, .27, .505))
closed = join([shut, mouth, cord, *ends, *knots, seal], 'closed')

F = crumple(9, .35, .7, .055)
side = lathe('side', smooth_profile([(.001, 0), (.31, 0), (.47, .08), (.52, .28), (.47, .48), (.43, .60), (.49, .70), (.55, .76)], 12), 28, hide, soft=True, warp=F)
inside = lathe('inside', smooth_profile([(.55, .765), (.47, .70), (.40, .60), (.43, .45), (.36, .30), (.001, .28)], 8), 28, lambda u, v: mix(HIDE, (.02, .01, .005), ss(.1, .7, v)), soft=True, warp=F)
rope = tube('rope', [F(math.cos(i / 24 * TAU) * .45, .60, math.sin(i / 24 * TAU) * .45) for i in range(24)], .026, 5, CORD, closed=True)
opened = join([side, inside, rope], 'open')
place(opened, (3, 0, 0))
bake_ao(closed, floor=.3); bake_ao(opened, floor=.3)
prev = len(sys.argv) > sys.argv.index('--') + 2
if prev:
    for m in (closed, opened):
        for i, d in enumerate(m.data.color_attributes['Col'].data):
            m.data.color_attributes['Alb'].data[i].color = d.color
    sun_and_sky(strength=2.5, sky_strength=.6)
    place(opened, (1.3, 0, 0))
    preview(out_path(1), 600, 360, eye=(.6, 1.3, 4), at=(.6, .42, 0), fov=24)
place(opened, (0, 0, 0)); bpy.context.view_layer.update()
write_glb(out_path(), [closed, opened])
