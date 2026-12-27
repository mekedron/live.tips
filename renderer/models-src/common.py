"""Shared helpers for the model scripts: shapes, light baking, a compact .glb writer.

Coordinates in these scripts are the STAGE's: x right, y up, z towards the audience,
the vessel stands on the origin. `B()` turns them into Blender's.

Every mesh carries its paint in the corner attribute `Alb`. A bake writes `Col`:
  - bake_light(): paint x sun x sky x bounce light. The stage shows it unlit.
  - bake_ao():    paint x soft contact shade. The stage lights it live.
"""
import bpy, json, math, os, random, struct, sys
import numpy as np
from mathutils import Vector

TAU = math.tau
rnd = random.Random(7)


def out_path(i=0):
    return sys.argv[sys.argv.index('--') + 1 + i]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.seed = 1
    sc.view_settings.view_transform = 'Standard'
    sc.cycles.device = 'CPU'
    return sc


def B(p):
    return (p[0], -p[2], p[1])


def hexc(h):
    """'#rrggbb' -> linear rgb"""
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c)


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def ss(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def paint_material(name='paint', rough=1.0):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n = m.node_tree.nodes
    a = n.new('ShaderNodeVertexColor')
    a.layer_name = 'Alb'
    p = next(x for x in n if x.type == 'BSDF_PRINCIPLED')
    p.inputs['Roughness'].default_value = rough
    p.inputs['Specular IOR Level'].default_value = 0.0 if rough >= 1 else 0.4
    m.node_tree.links.new(a.outputs['Color'], p.inputs['Base Color'])
    return m


def mesh(name, verts, faces, col, uv=None, smooth=True, part=None, mat=None):
    """verts in stage coordinates; col = colour, or f(face_index, corner_vertex_index)"""
    me = bpy.data.meshes.new(name)
    me.from_pydata([B(v) for v in verts], [], faces)
    me.update()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    a = me.color_attributes.new('Alb', 'FLOAT_COLOR', 'CORNER')
    fn = col if callable(col) else (lambda f, v: col)
    for poly in me.polygons:
        for li in poly.loop_indices:
            a.data[li].color = (*fn(poly.index, me.loops[li].vertex_index), 1)
        poly.use_smooth = smooth
    if uv:
        l = me.uv_layers.new(name='UV')
        for lp in me.loops:
            l.data[lp.index].uv = uv[lp.vertex_index]
    me.materials.append(mat or paint_material())
    ob['part'] = part or 'set'
    return ob


def with_uv(ob, f):
    """uv from the stage position: f(x, y, z)"""
    me = ob.data
    l = me.uv_layers.get('UV') or me.uv_layers.new(name='UV')
    for lp in me.loops:
        p = me.vertices[lp.vertex_index].co
        l.data[lp.index].uv = f(p.x, p.z, -p.y)
    return ob


def surf(name, f, nu, nv, col, close_u=False, flip=False, **k):
    """Parametric surface f(u, v) -> point. col = colour or f(u, v): at the middle of a
    face (crisp stripes), or with soft=True at the corner points."""
    cu = nu if close_u else nu + 1
    vs = [f(i / nu, j / nv) for j in range(nv + 1) for i in range(cu)]
    uv = [(i / nu, j / nv) for j in range(nv + 1) for i in range(cu)]
    fs = []
    for j in range(nv):
        for i in range(nu):
            a, b = j * cu + i, j * cu + (i + 1) % cu
            q = (a, b, b + cu, a + cu)
            fs.append(q[::-1] if flip else q)
    if k.pop('soft', False):            # paint per corner point: soft changes, few vertices
        c = [col(*q) for q in uv]
        fc = lambda fi, vi: c[vi]
    elif callable(col):
        c = [col((q % nu + .5) / nu, (q // nu + .5) / nv) for q in range(nu * nv)]
        fc = lambda fi, vi: c[fi]
    else:
        fc = col
    return mesh(name, vs, fs, fc, uv=uv if k.pop('uvs', False) else None, **k)


def lathe(name, prof, n, col, warp=None, **k):
    """prof: [(r, y)]; col: colour or f(u around, v along); warp(x, y, z) -> point"""
    def f(u, v):
        t = v * (len(prof) - 1)
        i = min(len(prof) - 2, int(t))
        w = t - i
        r = prof[i][0] + (prof[i + 1][0] - prof[i][0]) * w
        y = prof[i][1] + (prof[i + 1][1] - prof[i][1]) * w
        a = -u * TAU
        p = (math.cos(a) * r, y, math.sin(a) * r)
        return warp(*p) if warp else p
    ob = surf(name, f, n, k.pop('nv', len(prof) - 1), col, close_u=True, flip=k.pop('flip', False), **k)
    ob['solid'] = True
    return ob


def smooth_profile(pts, n):
    """Catmull-Rom through [(r, y)] -> n + 1 points"""
    o = []
    for q in range(n + 1):
        t = q / n * (len(pts) - 1)
        i = min(len(pts) - 2, int(t))
        w = t - i
        g = lambda j: pts[min(len(pts) - 1, max(0, j))]
        p0, p1, p2, p3 = g(i - 1), g(i), g(i + 1), g(i + 2)
        o.append(tuple(.5 * (2 * p1[c] + (p2[c] - p0[c]) * w + (2 * p0[c] - 5 * p1[c] + 4 * p2[c] - p3[c]) * w * w
                             + (3 * p1[c] - p0[c] - 3 * p2[c] + p3[c]) * w ** 3) for c in range(len(p1))))
    return o


def tube(name, pts, r, n, col, closed=False, axis=None, **k):
    """A round cord along points. r = number or f(t); axis = a direction it never runs along"""
    P = [Vector(p) for p in pts]
    m = len(P)
    vs, fs = [], []
    up = Vector((0, 1, 0))
    for i, p in enumerate(P):
        d = (P[(i + 1) % m] - P[i - 1]) if closed else (P[min(m - 1, i + 1)] - P[max(0, i - 1)])
        d.normalize()
        ref = Vector(axis) if axis else up if abs(d.dot(up)) < .95 else Vector((1, 0, 0))
        s = d.cross(ref).normalized()
        t = s.cross(d)
        rr = r(i / (m - 1)) if callable(r) else r
        for j in range(n):
            a = j / n * TAU
            vs.append(tuple(p + s * math.cos(a) * rr + t * math.sin(a) * rr))
    for i in range(m if closed else m - 1):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            c, d = ((i + 1) % m) * n + (j + 1) % n, ((i + 1) % m) * n + j
            fs.append((a, b, c, d))
    ob = mesh(name, vs, fs, col, **k)
    ob['solid'] = True
    return ob


def box(name, c, s, col, bevel=.02, ry=0.0, rz=0.0, seg=1, cuts=0, **k):
    x, y, z = (v / 2 for v in s)
    vs = [(a, b, d) for a in (-x, x) for b in (-y, y) for d in (-z, z)]
    fs = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    ob = mesh(name, vs, fs, col, smooth=False, **k)
    ob['solid'] = True
    bpy.context.view_layer.objects.active = ob
    if cuts:
        import bmesh
        bm = bmesh.new(); bm.from_mesh(ob.data)
        bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if abs((e.verts[0].co - e.verts[1].co).x) > s[0] * .5], cuts=cuts, use_grid_fill=True)
        bm.to_mesh(ob.data); bm.free()
    if bevel:
        m = ob.modifiers.new('b', 'BEVEL'); m.width = bevel; m.segments = seg; m.limit_method = 'ANGLE'
        bpy.ops.object.modifier_apply(modifier='b')
    ob.rotation_euler = (0, -rz, ry)
    ob.location = B(c)
    return ob


def place(ob, p=(0, 0, 0), s=1.0, ry=0.0):
    ob.location = B(p)
    ob.scale = (s, s, s) if not isinstance(s, tuple) else (s[0], s[2], s[1])
    ob.rotation_euler = (ob.rotation_euler[0], ob.rotation_euler[1], ry)
    return ob


def recolour(ob, fn):
    """fn(colour, stage_position) -> colour, per corner"""
    a = ob.data.color_attributes['Alb']
    mw = ob.matrix_world
    for lp in ob.data.loops:
        p = ob.data.vertices[lp.vertex_index].co
        a.data[lp.index].color = (*fn(tuple(a.data[lp.index].color)[:3], (p.x, p.z, -p.y)), 1)


def census(obs):
    """prints where the triangles are"""
    n = {}
    for o in obs:
        k = o.name.split('.')[0]
        n[k] = n.get(k, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
    print('MODEL parts', sorted(n.items(), key=lambda q: -q[1]))


DETAIL = set()


def detail(*names):
    """Names of small things that nobody misses. The quality "Low" leaves them out."""
    DETAIL.update(names)


def join(obs, name):
    for o in obs:
        if o.name.split('.')[0] in DETAIL:
            at = o.data.attributes.new('detail', 'INT', 'FACE')
            at.data.foreach_set('value', [1] * len(at.data))
    if len(obs) > 12:
        census(obs)
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if len(obs) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    ob['part'] = name
    return ob


def orient(obs, eye=(0, 2.2, 8)):
    """A bake only sees the front of a face. Solid things face outwards, sheets face the audience."""
    import bmesh
    e = Vector(B(eye))
    bpy.context.view_layer.update()
    for ob in obs:
        bm = bmesh.new(); bm.from_mesh(ob.data)
        if ob.get('solid'):
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            mid = sum((f.calc_center_median() for f in bm.faces), Vector((0, 0, 0))) / len(bm.faces)
            if sum(f.normal.dot(f.calc_center_median() - mid) * f.calc_area() for f in bm.faces) < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
        else:
            at = ob.matrix_world.inverted() @ e
            side = lambda f: f.normal.dot(at - f.calc_center_median()) * f.calc_area()
            back = [f for f in bm.faces if side(f) < 0]
            if not ob.get('loose') and sum(map(side, bm.faces)) >= 0:
                back = []
            elif not ob.get('loose'):
                back = list(bm.faces)
            bmesh.ops.reverse_faces(bm, faces=back)
        bm.to_mesh(ob.data); bm.free()


def soften(ob, rounds=3, flat=False):
    """Evens out the baked light between neighbours of one colour; flat=True: only on level surfaces."""
    me = ob.data
    c, al = me.color_attributes['Col'], me.color_attributes['Alb']
    keys = [(*(round(v, 3) for v in me.vertices[lp.vertex_index].co), *(round(v, 3) for v in al.data[lp.index].color[:3])) for lp in me.loops]
    val, near = {}, {}
    for po in me.polygons:
        if flat and abs(po.normal.z) < .99:
            continue
        ls = list(po.loop_indices)
        for i, li in enumerate(ls):
            a, b = keys[li], keys[ls[(i + 1) % len(ls)]]
            val[a] = Vector(tuple(c.data[li].color)[:3])
            near.setdefault(a, set()).add(b); near.setdefault(b, set()).add(a)
    for _ in range(rounds):
        val = {k: v * .4 + sum((val[q] for q in near[k]), Vector((0, 0, 0))) * (.6 / len(near[k])) if k in near else v for k, v in val.items()}
    for i, k in enumerate(keys):
        if k in val:
            c.data[i].color = (*val[k], 1)


def _bake(ob, kind, samples):
    sc = bpy.context.scene
    sc.cycles.samples = samples
    me = ob.data
    if 'Col' not in me.color_attributes:
        me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
    me.color_attributes.active_color = me.color_attributes['Col']
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    b = sc.render.bake
    b.target = 'VERTEX_COLORS'
    if kind == 'AO':
        bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
    else:
        b.use_pass_direct = b.use_pass_indirect = b.use_pass_color = True
        bpy.ops.object.bake(type='DIFFUSE', target='VERTEX_COLORS')


def _smooth_bake(ob):
    """One light value per position and direction: takes the sampling noise off smooth surfaces."""
    me = ob.data
    c, a = me.color_attributes['Col'], me.color_attributes['Alb']
    acc = {}
    keys = []
    for lp in me.loops:
        p = me.vertices[lp.vertex_index].co
        n = lp.normal
        k = (round(p.x, 4), round(p.y, 4), round(p.z, 4), round(n.x, 1), round(n.y, 1), round(n.z, 1),
             tuple(round(v, 3) for v in a.data[lp.index].color[:3]))
        keys.append(k)
        acc.setdefault(k, []).append(tuple(c.data[lp.index].color)[:3])
    avg = {k: tuple(sum(x[i] for x in v) / len(v) for i in range(3)) for k, v in acc.items()}
    for lp in me.loops:
        c.data[lp.index].color = (*avg[keys[lp.index]], 1)


def bake_light(ob, samples=256):
    _bake(ob, 'LIGHT', samples)
    _smooth_bake(ob)


def bake_ao(ob, samples=96, floor=.35, tint=(1, 1, 1)):
    """paint x (floor .. 1) contact shade"""
    _bake(ob, 'AO', samples)
    me = ob.data
    c, a = me.color_attributes['Col'], me.color_attributes['Alb']
    for i in range(len(c.data)):
        k = floor + (1 - floor) * min(1, c.data[i].color[0])
        al = a.data[i].color
        c.data[i].color = (*(al[q] * (k + (1 - k) * (1 - tint[q])) for q in range(3)), 1)
    _smooth_bake(ob)


def _srgb8(v):
    v = np.clip(v, 0, 1)
    return np.round(np.where(v <= .0031308, v * 12.92, 1.055 * np.power(v, 1 / 2.4) - .055) * 255).astype(np.uint8)


def keep_light(ob, name):
    """Puts the baked light aside under a name, so that the same model can be baked in another light."""
    me = ob.data
    to = me.color_attributes.new(name, 'FLOAT_COLOR', 'CORNER')
    v = np.empty(len(me.loops) * 4, dtype=np.float32)
    me.color_attributes['Col'].data.foreach_get('color', v)
    to.data.foreach_set('color', v)


def write_glb(path, obs, normals=True, uvs=(), step=1, lights=('Col',)):
    """One mesh node per object, named after its part. 16-bit positions, 8-bit normals and
    sRGB vertex colours (more steps in the dark; the stage turns them back into linear).
    normals: all or none, or the names of the parts that need them. step: rounds positions to that many of the 65536 steps, which makes large sets pack better.
    lights: names of the baked colours, written as COLOR_0, COLOR_1 and so on."""
    bin_ = bytearray()
    j = {'asset': {'version': '2.0', 'generator': 'live.tips models-src'}, 'scene': 0, 'scenes': [{'nodes': []}],
         'nodes': [], 'meshes': [], 'accessors': [], 'bufferViews': [], 'buffers': [],
         'extensionsUsed': ['KHR_mesh_quantization'], 'extensionsRequired': ['KHR_mesh_quantization']}

    def view(data, target, stride=None):
        while len(bin_) % 4:
            bin_.append(0)
        v = {'buffer': 0, 'byteOffset': len(bin_), 'byteLength': len(data), 'target': target}
        if stride:
            v['byteStride'] = stride
        bin_.extend(data)
        j['bufferViews'].append(v)
        return len(j['bufferViews']) - 1

    def acc(v, ct, n, typ, norm, **x):
        j['accessors'].append({'bufferView': v, 'componentType': ct, 'count': n, 'type': typ, **({'normalized': True} if norm else {}), **x})
        return len(j['accessors']) - 1

    total = 0
    for ob in obs:
        nrm = normals if isinstance(normals, bool) else ob['part'] in normals
        me = ob.data
        me.calc_loop_triangles()
        mw = ob.matrix_world
        nm = mw.to_3x3().inverted().transposed()
        uvl = me.uv_layers[0].data if ob['part'] in uvs and me.uv_layers else None
        rows, idx, seen = [], [], {}
        pts = np.array([tuple(mw @ v.co) for v in me.vertices])
        pts = np.stack([pts[:, 0], pts[:, 2], -pts[:, 1]], 1)
        mid = (pts.max(0) + pts.min(0)) / 2
        half = float((pts.max(0) - pts.min(0)).max() / 2) or 1
        qp = np.clip(np.round((pts - mid) / half * 32767 / step).astype(int) * step, -32767, 32767)
        c8 = np.concatenate([_srgb8(np.array([tuple(c.color)[:3] for c in me.color_attributes[l].data])) for l in lights], 1)
        nc = 6 + 3 * len(lights)
        small = me.attributes['detail'].data if 'detail' in me.attributes else None
        is_small = lambda t: small[t.polygon_index].value if small else 0
        least = 0                      # corners of all but the details, which come last
        for t in sorted(me.loop_triangles, key=is_small):
            tri = []
            for li in t.loops:
                vi = me.loops[li].vertex_index
                n = (nm @ me.corner_normals[li].vector).normalized() if nrm else (0, 0, 0)
                key = (*qp[vi], *(round(v * 127) for v in (n[0], n[2], -n[1])), *(int(v) for v in c8[li]),
                       *((round(max(0, min(1, v)) * 65535) for v in uvl[li].uv) if uvl else ()))
                if key not in seen:
                    seen[key] = len(rows); rows.append(key)
                tri.append(seen[key])
            if len(set(tri)) == 3:
                idx += tri
                if not is_small(t):
                    least = len(idx)
        n = len(rows)
        total += len(idx) // 3
        at = {}
        at['POSITION'] = acc(view(b''.join(struct.pack('<4h', *r[:3], 0) for r in rows), 34962, 8), 5122, n, 'VEC3', True,
                             min=[max(-1, min(r[i] for r in rows) / 32767) for i in range(3)], max=[max(r[i] for r in rows) / 32767 for i in range(3)])
        if nrm:
            at['NORMAL'] = acc(view(b''.join(struct.pack('<4b', *r[3:6], 0) for r in rows), 34962, 4), 5120, n, 'VEC3', True)
        for k in range(len(lights)):
            at[f'COLOR_{k}'] = acc(view(b''.join(struct.pack('<4B', *r[6 + 3 * k:9 + 3 * k], 255) for r in rows), 34962, 4), 5121, n, 'VEC4', True)
        if uvl:
            at['TEXCOORD_0'] = acc(view(b''.join(struct.pack('<2H', r[nc], 65535 - r[nc + 1]) for r in rows), 34962, 4), 5123, n, 'VEC2', True)
        big = n > 65535
        ia = acc(view(struct.pack('<%d%s' % (len(idx), 'I' if big else 'H'), *idx), 34963), 5125 if big else 5123, len(idx), 'SCALAR', False)
        j['meshes'].append({'primitives': [{'attributes': at, 'indices': ia}]})
        j['nodes'].append({'name': ob['part'], 'mesh': len(j['meshes']) - 1, 'translation': [float(v) for v in mid], 'scale': [half] * 3,
                           **({'extras': {'least': least}} if least < len(idx) else {})})
        j['scenes'][0]['nodes'].append(len(j['nodes']) - 1)
        print('MODEL', ob['part'], 'triangles', len(idx) // 3, 'without details', least // 3, 'vertices', n)
    while len(bin_) % 4:
        bin_.append(0)
    j['buffers'] = [{'byteLength': len(bin_)}]
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    with open(path, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(bin_)))
        f.write(struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(bin_), b'BIN\0') + bin_)
    print('MODEL file', path, 'bytes', 28 + len(js) + len(bin_), 'triangles', total)


def sun_and_sky(sun=(-.55, .75, .5), strength=3.2, sky=('#8fc1ea', '#dfeefa'), sky_strength=1.0, sun_col='#ffe9c4', angle=2.5):
    """Daylight. `sun` points towards the sun."""
    l = bpy.data.lights.new('sun', 'SUN')
    l.energy, l.angle, l.color = strength, math.radians(angle), hexc(sun_col)
    o = bpy.data.objects.new('sun', l)
    bpy.context.collection.objects.link(o)
    o.rotation_euler = Vector(B(sun)).to_track_quat('Z', 'Y').to_euler()
    w = bpy.data.worlds.new('w')
    bpy.context.scene.world = w
    w.use_nodes = True
    n, lk = w.node_tree.nodes, w.node_tree.links
    g, r, s = n.new('ShaderNodeNewGeometry'), n.new('ShaderNodeValToRGB'), n.new('ShaderNodeSeparateXYZ')
    lk.new(g.outputs['Incoming'], s.inputs[0])
    m = n.new('ShaderNodeMath'); m.operation = 'MULTIPLY'; m.inputs[1].default_value = -1
    lk.new(s.outputs[2], m.inputs[0]); lk.new(m.outputs[0], r.inputs[0])
    r.color_ramp.elements[0].color = (*hexc(sky[1]), 1)
    r.color_ramp.elements[1].color = (*hexc(sky[0]), 1)
    r.color_ramp.elements[1].position = .5
    bg = n['Background']
    lk.new(r.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = sky_strength
    return o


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


def rect(x0, x1, y1, y0, z):
    """a sheet facing the audience, v runs downwards"""
    return lambda u, v: (x0 + u * (x1 - x0), y1 + v * (y0 - y1), z)


def pictured(field, f, nu, nv, col=(.8, .8, .8)):
    """A sheet that shows one field (x0, y0, x1, y1 from the top left) of the scene's painted picture."""
    x0, y0, x1, y1 = field
    e = .004
    ob = surf('art', f, nu, nv, col, soft=callable(col))
    l = ob.data.uv_layers.new(name='UV')
    for lp in ob.data.loops:
        k = lp.vertex_index
        u, v = k % (nu + 1) / nu, k // (nu + 1) / nv
        l.data[lp.index].uv = (x0 + e + u * (x1 - x0 - 2 * e), 1 - (y0 + e + v * (y1 - y0 - 2 * e)))
    return ob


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


def write_set(path, parts, unlit=(), uvs=(), rounds=3):
    """Bakes a whole room and writes it. parts: name -> objects. `unlit` ones keep their paint."""
    orient([o for obs in parts.values() for o in obs], eye=(0, 1.8, 6.5))
    M = {k: join(obs, k) for k, obs in parts.items()}
    for k, ob in M.items():
        if k in unlit:
            at = ob.data.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
            for i, d in enumerate(at.data):
                d.color = ob.data.color_attributes['Alb'].data[i].color
        else:
            bake_light(ob, int(os.environ.get('SAMPLES', 200)))
            if k == 'set':
                soften(ob, rounds, flat=True)
            else:
                soften(ob, rounds)
    write_glb(path, list(M.values()), normals=False, uvs=uvs, step=8)


def preview(path, w=900, h=640, eye=(0, 2.6, 8.2), at=(0, 1.05, 0), fov=36, samples=48):
    """A quick look at the scene from the stage's own camera."""
    sc = bpy.context.scene
    c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
    bpy.context.collection.objects.link(c)
    c.location = B(eye)
    c.rotation_euler = (Vector(B(eye)) - Vector(B(at))).to_track_quat('Z', 'Y').to_euler()
    c.data.sensor_fit = 'VERTICAL'
    c.data.angle = math.radians(fov)
    sc.camera = c
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
