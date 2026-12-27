/**
 * Unpacks a model that renderer/pack.mjs packed; the format is described there.
 * Returns its meshes: { name, least?, index, position, normal?, uv?, color? }, positions in
 * stage units, normals of length 1, uv in 0..65535, colours as sRGB bytes.
 */
import { inflate } from './inflate.js';

const u32 = (b) => (b[0] | (b[1] << 8) | (b[2] << 16) | (b[3] << 24)) >>> 0;

export function unpack(bytes) {
  const raw = inflate(bytes.subarray(4), u32(bytes));
  let at = 4 + u32(raw);
  const head = JSON.parse(String.fromCharCode.apply(null, raw.subarray(4, at)));
  const plane = (n) => raw.subarray(at, at += n);
  // `size` numbers for each of n corners, each stored as the step from the one before
  const words = (out, n, size) => {
    for (let c = 0; c < size; c++) {
      const lo = plane(n), hi = plane(n);
      for (let k = 0, v = 0; k < n; k++) { const q = lo[k] | (hi[k] << 8); v += q & 1 ? -(q + 1) / 2 : q / 2; out[k * size + c] = v; }
    }
    return out;
  };
  const bytes3 = (out, n) => {
    for (let c = 0; c < 3; c++) { const p = plane(n); for (let k = 0, v = 0; k < n; k++) { v += p[k]; out[k * 3 + c] = v; } }
    return out;
  };
  return head.map(({ name, n, i, least, has, step, t, s }) => {
    const m = { name, least, index: new Uint16Array(i) };
    const lo = plane(i), hi = plane(i);
    for (let k = 0, newest = 0; k < i; k++) { const back = lo[k] | (hi[k] << 8); m.index[k] = newest - back; if (!back) newest++; }
    if (has.includes('p')) {
      const q = words(new Int16Array(n * 3), n, 3);
      m.position = new Float32Array(n * 3);
      for (let k = 0; k < n * 3; k++) m.position[k] = Math.max(-1, Math.min(1, q[k] * step / 32767)) * s + t[k % 3];
    }
    if (has.includes('f')) {
      const b = new Uint8Array(n * 12);
      for (let c = 0; c < 4; c++) { const p = plane(n * 3); for (let k = 0; k < n * 3; k++) b[k * 4 + c] = p[k]; }
      m.position = new Float32Array(b.buffer);
    }
    if (has.includes('n')) {
      const q = bytes3(new Int8Array(n * 3), n);
      m.normal = new Float32Array(n * 3);
      for (let k = 0; k < n * 3; k += 3) {
        const l = Math.hypot(q[k], q[k + 1], q[k + 2]) || 1;
        for (let c = 0; c < 3; c++) m.normal[k + c] = q[k + c] / l;
      }
    }
    if (has.includes('u')) m.uv = words(new Uint16Array(n * 2), n, 2);
    if (has.includes('c')) {
      m.color = bytes3(new Uint8Array(n * 3), n);
      for (let k = 0; k < n * 3; k += 3) { const g = m.color[k]; m.color[k] = m.color[k + 1] + g; m.color[k + 1] = g; m.color[k + 2] += g; }
    }
    return m;
  });
}
