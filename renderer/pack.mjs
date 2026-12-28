/**
 * Packs a .glb for the stage: about a third of its size with plain deflate, and nothing
 * is lost. src/stage3d/unpack.js is the other half.
 *
 * Neighbouring corners of a model differ little. So each number is stored as the step
 * from the one before, high and low bytes apart, and everything is deflated together:
 *
 *   4 bytes  length of what follows, unpacked
 *   deflate( 4 bytes length of the header, header as JSON, then for each mesh its planes )
 *
 * Header, one entry per mesh:
 *   name, n corners, i indices, least: how many of the indices to draw without the small
 *   details (if there are any), has: letters of what is stored, in this order
 *     p  positions as whole numbers; stage units = min(32767, p * step) / 32767 * s + t
 *     f  positions as 32-bit floats, already in place
 *     n  normals, a signed byte each       u  texture coordinates, 16 bits each
 *     c  colours: green, red - green, blue - green
 */
import { deflateRawSync } from 'node:zlib';

const TYPES = { 5120: Int8Array, 5121: Uint8Array, 5122: Int16Array, 5123: Uint16Array, 5125: Uint32Array, 5126: Float32Array };
const SIZES = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 };

/** The meshes of a .glb: { name, node, index, at: { POSITION: { size, values }, … } } */
export function readGlb(buf) {
  const length = buf.readUInt32LE(12), j = JSON.parse(buf.subarray(20, 20 + length)), bin = buf.subarray(28 + length);
  const read = (i) => {
    const a = j.accessors[i], v = j.bufferViews[a.bufferView], T = TYPES[a.componentType], size = SIZES[a.type];
    const bytes = T.BYTES_PER_ELEMENT * size, stride = v.byteStride || bytes, values = [];
    for (let k = 0; k < a.count; k++) {
      const s = bin.byteOffset + (v.byteOffset || 0) + (a.byteOffset || 0) + k * stride;
      values.push(...new T(bin.buffer.slice(s, s + bytes)));
    }
    return { type: a.componentType, size, count: a.count, values };
  };
  return j.nodes.filter((n) => n.mesh !== undefined).map((node) => {
    const p = j.meshes[node.mesh].primitives[0];
    return { name: node.name, node, index: read(p.indices).values, at: Object.fromEntries(Object.entries(p.attributes).map(([k, i]) => [k, read(i)])) };
  });
}

const steps = (values) => values.map((v, i) => v - (i ? values[i - 1] : 0));
const zigzag = (v) => (v < 0 ? -2 * v - 1 : 2 * v);
const wrap = (v) => ((v + 32768) & 65535) - 32768;
const byteSteps = (values) => steps(values).map((v) => v & 255);
const wordSteps = (values) => { const q = steps(values).map((v) => zigzag(wrap(v))); return [...q.map((v) => v & 255), ...q.map((v) => v >> 8)]; };

function place({ rotation = [0, 0, 0, 1], scale = [1, 1, 1], translation = [0, 0, 0] }, p) {
  const [x, y, z, w] = rotation, [a, b, c] = p.map((v, i) => v * scale[i]);
  const u = 2 * (y * c - z * b), v = 2 * (z * a - x * c), q = 2 * (x * b - y * a);
  return [a + w * u + y * q - z * v, b + w * v + z * u - x * q, c + w * q + x * v - y * u].map((k, i) => k + translation[i]);
}

/**
 * part: 'shape' leaves the colours out, 'colour0' and 'colour1' pack nothing but one of the
 * colours, for a model that is shown in two lights (scenes/fairground.js).
 */
export function packGlb(buf, part = '') {
  const only = /^colour(\d)$/.exec(part);
  if (part && part !== 'shape' && !only) throw new Error(`no part '${part}'`);
  const head = [], planes = [];
  for (const { name, node, index, at } of readGlb(buf)) {
    const { POSITION: p, NORMAL: nn, TEXCOORD_0: uv, [`COLOR_${only ? only[1] : 0}`]: col } = at;
    const order = new Map(); // corner in the file → its place here
    for (const i of index) if (!order.has(i)) order.set(i, order.size);
    const corners = [...order.keys()], n = corners.length;
    const pick = (a, c) => corners.map((k) => a.values[k * a.size + c]);
    const colours = () => {
      entry.has += 'c';
      const [r, g, b] = [0, 1, 2].map((c) => pick(col, c));
      planes.push(byteSteps(g), byteSteps(r.map((v, k) => v - g[k])), byteSteps(b.map((v, k) => v - g[k])));
    };
    if (node.children || node.matrix || n > 65535) throw new Error(`${name}: not a flat model with up to 65535 corners`);
    const entry = { name, n, i: only ? 0 : index.length, least: only || !node.extras ? undefined : node.extras.least, has: '' };
    if (only) { colours(); head.push(entry); continue; }
    // corners stand in the order of their first use, so an index is a small step back from the newest
    let newest = 0;
    const back = index.map((i) => { const v = newest - order.get(i); if (!v) newest++; return v; });
    planes.push(back.map((v) => v & 255), back.map((v) => v >> 8));
    if (p.type === 5122) {
      entry.step = [8, 1].find((s) => p.values.every((v) => v % s === 0 || Math.abs(v) === 32767));
      entry.t = node.translation; entry.s = node.scale[0]; entry.has += 'p';
      if (node.rotation || node.scale.some((v) => v !== entry.s)) throw new Error(`${name}: turned or stretched`);
      for (const c of [0, 1, 2]) planes.push(wordSteps(pick(p, c).map((v) => Math.round(v / entry.step))));
    } else { // glass from another exporter: the stage reads only its outline
      entry.has += 'f';
      const f = new Uint8Array(new Float32Array(corners.flatMap((k) => place(node, p.values.slice(k * 3, k * 3 + 3)))).buffer);
      planes.push(...[0, 1, 2, 3].map((b) => Array.from(f).filter((_, k) => k % 4 === b)));
    }
    if (nn && nn.type === 5120) { entry.has += 'n'; for (const c of [0, 1, 2]) planes.push(byteSteps(pick(nn, c))); }
    if (uv && uv.type === 5123) { entry.has += 'u'; for (const c of [0, 1]) planes.push(wordSteps(pick(uv, c))); }
    if (col && part !== 'shape') colours();
    head.push(entry);
  }
  const u32 = (v) => { const b = Buffer.alloc(4); b.writeUInt32LE(v); return b; };
  const json = Buffer.from(JSON.stringify(head)), body = Buffer.concat([u32(json.length), json, ...planes.map((p) => Buffer.from(p))]);
  return Buffer.concat([u32(body.length), deflateRawSync(body, { level: 9 })]);
}
