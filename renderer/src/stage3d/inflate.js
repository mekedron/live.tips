/**
 * Unpacks raw DEFLATE data (RFC 1951). The build packs the models with it, see
 * build.mjs; the browser's own DecompressionStream is missing on old tablets.
 * `size` is the unpacked length, which the build stores beside the data.
 */
const LEN = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
const LEN_X = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
const DIST = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577];
const DIST_X = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13];
const ORDER = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];

// a lookup by 15 bits: entry = symbol << 4 | code length
function table(lengths) {
  const count = new Uint16Array(16), next = new Uint16Array(16), t = new Uint16Array(32768);
  for (const l of lengths) count[l]++;
  count[0] = 0;
  for (let i = 1, code = 0; i < 16; i++) { code = (code + count[i - 1]) << 1; next[i] = code; }
  for (let s = 0; s < lengths.length; s++) {
    const l = lengths[s];
    if (!l) continue;
    let code = next[l]++, rev = 0;
    for (let i = 0; i < l; i++) { rev = (rev << 1) | (code & 1); code >>= 1; }
    for (let i = rev; i < 32768; i += 1 << l) t[i] = (s << 4) | l;
  }
  return t;
}

export function inflate(src, size) {
  const out = new Uint8Array(size);
  let at = 0, pos = 0, bits = 0, n = 0;
  const need = (k) => { while (n < k) { bits |= (src[pos++] || 0) << n; n += 8; } };
  const take = (k) => { need(k); const v = bits & ((1 << k) - 1); bits >>>= k; n -= k; return v; };
  const symbol = (t) => { need(15); const e = t[bits & 32767]; bits >>>= e & 15; n -= e & 15; return e >> 4; };
  for (let last = 0; !last;) {
    last = take(1);
    const type = take(2);
    if (type === 0) { // stored as it is
      pos -= n >> 3; bits = 0; n = 0;
      const len = src[pos] | (src[pos + 1] << 8);
      out.set(src.subarray(pos + 4, pos + 4 + len), at);
      pos += 4 + len; at += len;
      continue;
    }
    let lit, dist;
    if (type === 1) {
      const l = new Uint8Array(288).fill(8);
      l.fill(9, 144, 256); l.fill(7, 256, 280);
      lit = table(l); dist = table(new Uint8Array(30).fill(5));
    } else {
      const a = take(5) + 257, b = take(5) + 1, c = take(4) + 4;
      const cl = new Uint8Array(19);
      for (let i = 0; i < c; i++) cl[ORDER[i]] = take(3);
      const ct = table(cl), all = new Uint8Array(a + b);
      for (let i = 0; i < a + b;) {
        const s = symbol(ct);
        if (s < 16) { all[i++] = s; continue; }
        const v = s === 16 ? all[i - 1] : 0;
        for (let k = s === 16 ? 3 + take(2) : s === 17 ? 3 + take(3) : 11 + take(7); k > 0; k--) all[i++] = v;
      }
      lit = table(all.subarray(0, a)); dist = table(all.subarray(a));
    }
    for (;;) {
      const s = symbol(lit);
      if (s < 256) { out[at++] = s; continue; }
      if (s === 256) break;
      const len = LEN[s - 257] + take(LEN_X[s - 257]);
      const d = symbol(dist), back = DIST[d] + take(DIST_X[d]);
      for (let i = 0; i < len; i++, at++) out[at] = out[at - back];
    }
  }
  return out;
}
