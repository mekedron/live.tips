/**
 * Money assets — the LOOK of the coins and notes (textures, tints, geometry).
 *
 * Four looks. `eur` is euro-like, `usd` dollar-like, `gold` fantasy coins and
 * `plain` serves every other currency. All are our own drawings: colours,
 * sizes and numerals do the talking. No portrait, no seal, no words of a real
 * note and no currency sign anywhere.
 *
 * The pour/pile simulation in app.js only consumes what createMoney() returns:
 * `buckets` (one InstancedMesh each) and the weights to draw from.
 */
import * as THREE from '../vendor/three.module.min.js';
import { canvasTexture } from './tex.js';

export const MONEY_KEYS = ['eur', 'usd', 'gold', 'plain'];

/**
 * Which look the stage wears. The artist's own choice wins, else the currency
 * decides. Without either (an app that does not send them) it stays euros.
 */
export function moneyLook(money, currency) {
  if (MONEY_KEYS.includes(money)) return money;
  const c = String(currency || 'eur').toLowerCase();
  return c === 'eur' ? 'eur' : c === 'usd' ? 'usd' : 'plain';
}

const GOLD_TINTS = [0xf0c25e, 0xf6cc6c, 0xe2af4c];
const COPPER_TINTS = [0xd18a50, 0xc47c42, 0xdd9c64];
const SILVER_TINTS = [0xd4d9e0, 0xc4cad3, 0xe2e6eb];
const PLAIN_TINTS = [0xffffff, 0xf4f4f4, 0xebebeb];   // colours are in the picture itself

// ---------------------------------------------------------------- coins
// The face fills the inscribed circle; the corners outside it hold the colour
// of the coin's edge, so one material (one draw call) dresses the whole coin.

function star(g, r, n = 5) {
  g.beginPath();
  for (let i = 0; i < n * 2; i++) {
    const a = -Math.PI / 2 + (i * Math.PI) / n, q = i % 2 ? r * 0.42 : r;
    g.lineTo(64 + Math.cos(a) * q, 64 + Math.sin(a) * q);
  }
  g.closePath();
}

function crown(g) {
  g.beginPath();
  for (const [x, y] of [[37, 86], [32, 48], [49, 63], [64, 37], [79, 63], [96, 48], [91, 86]]) g.lineTo(x, y);
  g.closePath();
}

// mark: a numeral, or a painter of a shape (star, crown)
function coinTexture(mark, { bimetal = false, dots = false } = {}) {
  return canvasTexture(128, 128, (g) => {
    g.fillStyle = bimetal ? '#d6dade' : '#dedede';
    g.fillRect(0, 0, 128, 128);
    const grad = g.createRadialGradient(50, 46, 10, 64, 64, 86);
    if (bimetal) {
      grad.addColorStop(0, '#eef0f3'); grad.addColorStop(0.72, '#d6dade'); grad.addColorStop(1, '#a9afb7');
    } else {
      grad.addColorStop(0, '#ffffff'); grad.addColorStop(0.72, '#efefef'); grad.addColorStop(1, '#c8c8c8');
    }
    g.fillStyle = grad;
    g.beginPath(); g.arc(64, 64, 63, 0, 7); g.fill();
    if (bimetal) {
      const cg = g.createRadialGradient(56, 54, 6, 64, 64, 40);
      cg.addColorStop(0, '#f4d98c'); cg.addColorStop(0.8, '#e2b04f'); cg.addColorStop(1, '#bb8d33');
      g.fillStyle = cg;
      g.beginPath(); g.arc(64, 64, 38, 0, 7); g.fill();
      g.strokeStyle = 'rgba(96,82,48,0.5)';
      g.lineWidth = 2;
      g.beginPath(); g.arc(64, 64, 38, 0, 7); g.stroke();
    }
    g.strokeStyle = 'rgba(84,84,88,0.5)';
    g.lineWidth = 4;
    g.beginPath(); g.arc(64, 64, 58, 0, 7); g.stroke();
    g.fillStyle = g.strokeStyle = 'rgba(88,88,92,0.5)';
    if (dots) { // ring of 12 dots
      for (let i = 0; i < 12; i++) {
        const a = (i / 12) * Math.PI * 2;
        g.beginPath(); g.arc(64 + Math.cos(a) * 49, 64 + Math.sin(a) * 49, 2.6, 0, 7); g.fill();
      }
    } else {    // fine rays inside the rim
      g.lineWidth = 1.6;
      for (let i = 0; i < 44; i++) {
        const a = (i / 44) * Math.PI * 2;
        g.beginPath(); g.moveTo(64 + Math.cos(a) * 47, 64 + Math.sin(a) * 47);
        g.lineTo(64 + Math.cos(a) * 53, 64 + Math.sin(a) * 53); g.stroke();
      }
    }
    // engraved mark: light offset below, ink on top
    const ink = bimetal ? 'rgba(80,60,22,0.72)' : 'rgba(62,56,50,0.66)';
    if (typeof mark === 'function') {
      g.save(); g.translate(1.5, 1.8); g.fillStyle = 'rgba(255,255,255,0.6)'; mark(g); g.fill(); g.restore();
      g.fillStyle = ink; mark(g); g.fill();
    } else {
      g.font = `800 ${mark.length > 1 ? 46 : 54}px Georgia, serif`;
      g.textAlign = 'center'; g.textBaseline = 'middle';
      g.fillStyle = 'rgba(255,255,255,0.5)';
      g.fillText(mark, 65.5, 67.5);
      g.fillStyle = ink;
      g.fillText(mark, 64, 66);
    }
  });
}

/** A coin whose faces show the picture's circle and whose edge its corner. */
export function coinGeometry(r, h, corners = 16) {
  const g = new THREE.CylinderGeometry(r, r, h, corners);
  const uv = g.attributes.uv, n = g.attributes.normal;
  for (let i = 0; i < uv.count; i++) if (Math.abs(n.getY(i)) < 0.5) uv.setXY(i, 0.03, 0.03);
  g.clearGroups();
  return g;
}

// ---------------------------------------------------------------- notes

const EURO_NOTES = [
  { n: '5',  bg: '#bcc0c5', dk: '#565b61', band: '#dfe2e6' }, // grey
  { n: '10', bg: '#d89b94', dk: '#8a4a44', band: '#eecfcb' }, // red
  { n: '20', bg: '#92aed6', dk: '#40608c', band: '#d3e0f0' }, // blue
  { n: '50', bg: '#e0a95e', dk: '#8f6222', band: '#f2ddb4' }, // orange
];

// Euro-note look: tinted paper, light central band, arch motif, big numeral.
function euroNote(bs) {
  return canvasTexture(256, 128, (g) => {
    g.fillStyle = bs.bg;
    g.fillRect(0, 0, 256, 128);
    g.fillStyle = bs.band;
    g.fillRect(150, 8, 62, 112);
    g.strokeStyle = bs.dk;
    g.globalAlpha = 0.55; g.lineWidth = 3;
    g.strokeRect(7, 7, 242, 114);
    g.globalAlpha = 0.35; g.lineWidth = 1.5;
    g.strokeRect(13, 13, 230, 102);
    // arch / window motif on the left half
    g.globalAlpha = 0.5; g.lineWidth = 4;
    g.beginPath(); g.moveTo(42, 102); g.lineTo(42, 62); g.arc(70, 62, 28, Math.PI, 0); g.lineTo(98, 102); g.stroke();
    g.globalAlpha = 0.3; g.lineWidth = 2.5;
    g.beginPath(); g.moveTo(52, 102); g.lineTo(52, 64); g.arc(70, 64, 18, Math.PI, 0); g.lineTo(88, 102); g.stroke();
    g.globalAlpha = 1;
    g.fillStyle = bs.dk;
    g.textAlign = 'center'; g.textBaseline = 'middle';
    g.font = '900 46px Georgia, serif';
    g.fillText(bs.n, 222, 94);
    g.font = '900 26px Georgia, serif';
    g.fillText(bs.n, 28, 27);
  });
}

const DOLLAR_NOTES = [
  { n: '1',  bg: '#a9c19a', dk: '#1f4330', oval: '#d5e2c4' }, // green
  { n: '5',  bg: '#b9b6cc', dk: '#43406a', oval: '#dedbe6' }, // grey-violet
  { n: '10', bg: '#dcc08a', dk: '#7a4a1a', oval: '#efe0bb' }, // sand
  { n: '20', bg: '#8fb79a', dk: '#174a33', oval: '#cfe3cd' }, // green
];

// Dollar-note look: front with a lute in an oval in the upper half of the
// picture, a printed back with a rosette in the lower half.
function dollarNote(b) {
  return canvasTexture(256, 220, (g) => {
    const W = 256, H = 110;
    for (const back of [false, true]) {
      g.save();
      g.translate(0, back ? H : 0);
      g.fillStyle = b.bg; g.fillRect(0, 0, W, H);
      g.strokeStyle = b.dk; g.lineWidth = 3; g.strokeRect(7, 7, W - 14, H - 14);
      g.globalAlpha = 0.34; g.lineWidth = 1;
      for (let i = 0; i < 13; i++) {
        g.beginPath();
        for (let x = 11; x < W - 11; x += 5) g.lineTo(x, 15 + i * 6.7 + Math.sin(x * 0.075 + i * 0.5 * (back ? -1 : 1)) * 4);
        g.stroke();
      }
      g.globalAlpha = 1;
      g.fillStyle = b.oval; g.lineWidth = 2;
      if (back) {
        g.fillStyle = b.dk; g.textAlign = 'center'; g.textBaseline = 'middle';
        g.lineWidth = 1.4;
        for (let i = 0; i < 9; i++) { g.beginPath(); g.ellipse(W / 2, H / 2, 58, 17, (i / 9) * Math.PI, 0, 7); g.stroke(); }
        g.fillStyle = b.oval; g.beginPath(); g.arc(W / 2, H / 2, 22, 0, 7); g.fill(); g.stroke();
        g.fillStyle = b.dk; g.font = '900 27px Georgia, serif'; g.fillText(b.n, W / 2, H / 2 + 1);
        g.font = '900 22px Georgia, serif';
        for (const x of [27, W - 27]) for (const y of [26, H - 25]) g.fillText(b.n, x, y);
      } else {
        g.beginPath(); g.ellipse(W / 2, H / 2, 31, 38, 0, 0, 7); g.fill(); g.stroke();
        g.save();                       // the lute
        g.translate(W / 2, H / 2 + 3); g.rotate(0.42);
        g.fillStyle = b.dk;
        g.beginPath(); g.ellipse(0, 11, 12.5, 16, 0, 0, 7); g.fill();
        g.fillRect(-2.6, -29, 5.2, 30); g.fillRect(-6, -32, 12, 5);
        g.fillStyle = b.oval; g.beginPath(); g.arc(0, 8, 4, 0, 7); g.fill();
        g.restore();
        g.fillStyle = b.dk; g.textAlign = 'center'; g.textBaseline = 'middle';
        g.font = '900 38px Georgia, serif';
        g.fillText(b.n, 51, H / 2 + 2); g.fillText(b.n, W - 51, H / 2 + 2);
        g.font = '800 15px Georgia, serif';
        g.fillText(b.n, 22, 21); g.fillText(b.n, W - 22, H - 20);
      }
      g.restore();
    }
  });
}

// A note with a baked-in gentle crumple. `printedBack` gives it a second face
// that shows the lower half of the picture, readable, not mirrored.
function noteGeometry(w, h, printedBack) {
  const front = new THREE.PlaneGeometry(w, h, 12, 5);
  const pos = front.attributes.position;
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i), y = pos.getY(i);
    const n = Math.sin(x * 91.7 + y * 57.3) * 43758.5453;
    pos.setZ(i, 0.02 * Math.sin(x * 12.0) + 0.016 * Math.sin(y * 16.0 + x * 6.0) + (n - Math.floor(n) - 0.5) * 0.014);
  }
  front.computeVertexNormals();
  if (!printedBack) return front;
  const N = pos.count, g = new THREE.BufferGeometry();
  const P = new Float32Array(N * 6), M = new Float32Array(N * 6), U = new Float32Array(N * 4), I = [];
  const uv = front.attributes.uv, nn = front.attributes.normal, ix = front.index.array;
  for (let i = 0; i < N; i++) {
    for (const b of [0, 1]) {
      const o = (i + b * N) * 3, s = b ? -1 : 1;
      P[o] = pos.getX(i); P[o + 1] = pos.getY(i); P[o + 2] = pos.getZ(i);
      M[o] = s * nn.getX(i); M[o + 1] = s * nn.getY(i); M[o + 2] = s * nn.getZ(i);
      U[(i + b * N) * 2] = b ? 1 - uv.getX(i) : uv.getX(i);
      U[(i + b * N) * 2 + 1] = uv.getY(i) * 0.5 + (b ? 0 : 0.5);
    }
  }
  for (let i = 0; i < ix.length; i += 3) {
    I.push(ix[i], ix[i + 1], ix[i + 2], ix[i] + N, ix[i + 2] + N, ix[i + 1] + N);
  }
  g.setAttribute('position', new THREE.BufferAttribute(P, 3));
  g.setAttribute('normal', new THREE.BufferAttribute(M, 3));
  g.setAttribute('uv', new THREE.BufferAttribute(U, 2));
  g.setIndex(I);
  front.dispose();
  return g;
}

// ---------------------------------------------------------------- the sets

const coin = (key, map, tints, scale, value) => ({ key, kind: 'coin', map, tints, scale, value });
const bill = (key, map) => ({ key, kind: 'bill', map, tints: PLAIN_TINTS, scale: [0.93, 1.07], value: 0 });

/**
 * One look, ready to pour:
 *   buckets    one entry per kind of coin or note; each becomes one InstancedMesh
 *   coins      [bucket index, weight], weights add up to 1
 *   bills      same, empty for a look without notes. Notes come only when the artist
 *              has switched them on
 *   billRatio  share of notes among the pieces when they are on
 *   atWall     notes stand against the glass instead of lying among the coins
 */
export function createMoney(look, CFG) {
  let set;
  if (look === 'usd') {
    set = {
      buckets: [
        coin('silver', coinTexture('25'), SILVER_TINTS, [1.0, 1.08], 0.25),
        coin('copper', coinTexture('1'), COPPER_TINTS, [0.82, 0.9], 0.01),
        coin('gold', coinTexture('1'), GOLD_TINTS, [1.02, 1.1], 1),
        ...DOLLAR_NOTES.map((b) => bill('d' + b.n, dollarNote(b))),
      ],
      // coins stand alone unless notes are switched on: mostly gold, or the pile looks grey
      coins: [[0, 0.30], [1, 0.20], [2, 0.50]],
      bills: [[3, 0.38], [4, 0.24], [5, 0.18], [6, 0.20]],
      atWall: true, billRatio: 0.25, noteW: 0.60, noteH: 0.258,
    };
  } else if (look === 'gold') {
    set = {
      buckets: [
        coin('gold', coinTexture(crown), GOLD_TINTS, [0.98, 1.1], 1),
        coin('silver', coinTexture((g) => star(g, 27)), SILVER_TINTS, [0.92, 1.0], 1),
      ],
      coins: [[0, 0.9], [1, 0.1]], bills: [], billRatio: 0,
    };
  } else if (look === 'plain') {
    set = {
      buckets: [
        coin('gold', coinTexture((g) => star(g, 27)), GOLD_TINTS, [0.94, 1.04], 1),
        coin('silver', coinTexture((g) => star(g, 27)), SILVER_TINTS, [0.98, 1.06], 1),
        coin('copper', coinTexture((g) => star(g, 27)), COPPER_TINTS, [0.8, 0.88], 1),
      ],
      coins: [[0, 0.5], [1, 0.3], [2, 0.2]], bills: [], billRatio: 0,
    };
  } else {
    set = {
      buckets: [
        coin('gold', coinTexture('50', { dots: true }), GOLD_TINTS, [0.88, 0.97], 0.5),
        coin('copper', coinTexture('5', { dots: true }), COPPER_TINTS, [0.78, 0.86], 0.05),
        coin('bi', coinTexture('2', { dots: true, bimetal: true }), PLAIN_TINTS, [0.98, 1.06], 2),
        ...EURO_NOTES.map((b) => ({ ...bill('b' + b.n, euroNote(b)), value: +b.n })),
      ],
      coins: [[1, 0.2], [0, 0.55], [2, 0.25]],
      bills: [[3, 0.35], [4, 0.30], [5, 0.20], [6, 0.15]],
      billRatio: CFG.billRatio, noteW: CFG.billW, noteH: CFG.billH,
    };
  }
  const draw = (weights) => (rng) => {
    let r = rng();
    for (const [b, w] of weights) { r -= w; if (r < 0) return b; }
    return weights[weights.length - 1][0];
  };
  set.look = look;
  set.pickCoin = draw(set.coins);
  set.pickBill = draw(set.bills);
  set.billGeo = set.bills.length ? noteGeometry(set.noteW, set.noteH, look === 'usd') : null;
  set.dispose = () => {
    for (const b of set.buckets) b.map.dispose();
    if (set.billGeo) set.billGeo.dispose();
  };
  return set;
}
