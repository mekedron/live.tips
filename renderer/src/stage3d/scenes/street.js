/**
 * Night street — a busker's corner after the rain. The table is a row of old crates;
 * behind the vessel a dark alley opens between a bakery and a music shop, whose lit
 * windows and lanterns stand at the sides.
 *
 * The street is a model with its light baked in (models-src/street.py). Bricks, cobbles,
 * grain, shop windows, signs and posters are drawn in code. The signs are pictures, so
 * they need no translation.
 */
import * as THREE from './three.js';
import { mulberry32 } from '../../shared/ui.js';
import { canvasTexture, repeating, paintGrain, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';
import streetGlb from '../models/street.glb';

// bricks in running bond, 4 x 10 on one repeat
function paintBricks(g, w, h) {
  const r = mulberry32(41), cols = 4, rows = 10, bw = w / cols, bh = h / rows;
  g.fillStyle = '#8f8a86';
  g.fillRect(0, 0, w, h);
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x < cols; x++) {
      const v = 178 + r() * 62, warm = r() * 16;
      g.fillStyle = `rgb(${v + 10 | 0},${v - warm | 0},${v - warm * 1.5 | 0})`;
      for (const o of [0, cols]) { // the half brick at the edge comes back on the other side
        const px = (x + o - (y % 2) / 2) * bw;
        g.fillRect(px + 2, y * bh + 2, bw - 4, bh - 4);
      }
    }
  }
}

// large worn setts in wavy rows, wet: a dark joint, a light upper edge
function paintSetts(g, w, h) {
  const r = mulberry32(29), cols = 5, rows = 6, sw = w / cols, sh = h / rows;
  g.fillStyle = '#23262e';
  g.fillRect(0, 0, w, h);
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x < cols; x++) {
      const v = 150 + r() * 80, a = r() * 5, b = r() * 5;
      for (const o of [0, cols]) {
        const px = (x + o - (y % 2) / 2) * sw + 3 + a, py = y * sh + 3 + b;
        const grad = g.createLinearGradient(px, py, px + sw * 0.2, py + sh);
        grad.addColorStop(0, `rgb(${v + 25 | 0},${v + 25 | 0},${v + 25 | 0})`);
        grad.addColorStop(1, `rgb(${v - 60 | 0},${v - 58 | 0},${v - 50 | 0})`);
        g.fillStyle = grad;
        g.beginPath();
        g.roundRect(px, py, sw - 7 - a, sh - 7 - b, 13);
        g.fill();
      }
    }
  }
}

const INK = 'rgba(46,18,6,0.94)';

// a guitar or a violin that hangs by its head; (0, 0) is the top, s its length
function strings(g, x, y, s, body, violin) {
  g.save();
  g.translate(x, y);
  g.scale(s, s);
  g.fillStyle = INK;
  g.fillRect(-0.035, 0, 0.07, 0.12);
  g.fillRect(-0.02, 0.1, 0.04, 0.5);
  g.fillStyle = body;
  g.strokeStyle = INK;
  g.lineWidth = 0.02;
  g.beginPath();
  g.moveTo(0, 0.5);
  g.bezierCurveTo(0.17, 0.48, 0.19, 0.6, 0.11, 0.68);
  g.bezierCurveTo(0.08, 0.72, 0.13, 0.75, 0.17, 0.8);
  g.bezierCurveTo(0.23, 0.94, 0.13, 1, 0, 1);
  g.bezierCurveTo(-0.13, 1, -0.23, 0.94, -0.17, 0.8);
  g.bezierCurveTo(-0.13, 0.75, -0.08, 0.72, -0.11, 0.68);
  g.bezierCurveTo(-0.19, 0.6, -0.17, 0.48, 0, 0.5);
  g.fill(); g.stroke();
  g.fillStyle = INK;
  if (violin) { g.fillRect(-0.075, 0.68, 0.02, 0.12); g.fillRect(0.055, 0.68, 0.02, 0.12); g.fillRect(-0.02, 0.5, 0.04, 0.2); g.fillRect(-0.04, 0.78, 0.08, 0.02); }
  else { g.beginPath(); g.arc(0, 0.7, 0.05, 0, 7); g.fill(); g.fillRect(-0.07, 0.87, 0.14, 0.025); }
  g.restore();
}

function note(g, x, y, s, col) { // two quavers
  g.save(); g.translate(x, y); g.scale(s, s); g.fillStyle = col;
  for (const d of [-0.3, 0.3]) {
    g.beginPath(); g.ellipse(d - 0.09, 0.36 - d * 0.15, 0.15, 0.105, -0.4, 0, 7); g.fill();
    g.fillRect(d + 0.01, -0.42 - d * 0.15, 0.05, 0.78);
  }
  g.beginPath(); g.moveTo(-0.29, -0.38); g.lineTo(0.36, -0.48); g.lineTo(0.36, -0.28); g.lineTo(-0.29, -0.18); g.fill();
  g.restore();
}

function loaf(g, x, y, w, h, col) {
  g.fillStyle = col;
  g.beginPath(); g.moveTo(x - w / 2, y); g.bezierCurveTo(x - w * 0.62, y - h * 1.3, x + w * 0.62, y - h * 1.3, x + w / 2, y); g.fill();
  g.strokeStyle = 'rgba(255,226,170,0.75)'; g.lineWidth = Math.max(1.5, h * 0.09);
  for (const d of [-0.22, 0, 0.22]) { g.beginPath(); g.moveTo(x + (d - 0.05) * w, y - h * 0.35); g.lineTo(x + (d + 0.07) * w, y - h * 0.8); g.stroke(); }
}

function pretzel(g, x, y, s, col) {
  g.save(); g.translate(x, y); g.scale(s, s); g.strokeStyle = col; g.lineWidth = 0.17; g.lineCap = 'round';
  g.beginPath();
  g.moveTo(-0.34, 0.36);
  g.bezierCurveTo(0.15, 0.1, 0.62, -0.1, 0.42, -0.36);
  g.bezierCurveTo(0.28, -0.52, 0.04, -0.4, 0, -0.18);
  g.bezierCurveTo(-0.04, -0.4, -0.28, -0.52, -0.42, -0.36);
  g.bezierCurveTo(-0.62, -0.1, -0.15, 0.1, 0.34, 0.36);
  g.stroke(); g.restore();
}

function room(g, w, h, top, low) { // a lit room behind a window
  const grad = g.createLinearGradient(0, 0, 0, h);
  grad.addColorStop(0, top); grad.addColorStop(1, low);
  g.fillStyle = grad; g.fillRect(0, 0, w, h);
}

function paintArt(g, W) {
  const field = (x0, y0, x1, y1, paint) => {
    g.save(); g.beginPath(); g.rect(x0 * W, y0 * W, (x1 - x0) * W, (y1 - y0) * W); g.clip(); g.translate(x0 * W, y0 * W);
    paint((x1 - x0) * W, (y1 - y0) * W); g.restore();
  };
  // the bakery: shelves with bread
  field(0, 0, 0.5, 0.5, (w, h) => {
    room(g, w, h, '#f0a95a', '#b8622a');
    const r = mulberry32(5);
    for (let i = 0; i < 4; i++) {
      const y = h * (0.25 + i * 0.235);
      let x = w * 0.09;
      while (x < w * 0.95) {
        const k = r(), bw = w * (0.10 + k * 0.10), c = ['#7a3a12', '#94501c', '#6a2f0e', '#a8622a'][Math.floor(r() * 4)];
        if (i === 1 && k < 0.45) { // baguettes in a basket
          for (let n = 0; n < 4; n++) { g.fillStyle = c; g.save(); g.translate(x + n * w * 0.028, y); g.rotate(-0.12 + n * 0.09); g.fillRect(-w * 0.012, -h * 0.17, w * 0.024, h * 0.17); g.restore(); }
          g.fillStyle = '#5a2c10'; g.fillRect(x - w * 0.03, y - h * 0.07, w * 0.15, h * 0.07);
        } else loaf(g, x + bw / 2, y, bw, h * (0.07 + r() * 0.05), c);
        x += bw + w * 0.035;
      }
      g.fillStyle = INK; g.fillRect(0, y, w, h * 0.022);
      g.fillStyle = 'rgba(255,220,160,0.4)'; g.fillRect(0, y - 1.5, w, 2);
    }
  });
  // the music shop: instruments on the wall, a drum and an accordion below
  field(0.5, 0, 1, 0.5, (w, h) => {
    room(g, w, h, '#e9a35c', '#a4532c');
    g.fillStyle = INK; g.fillRect(0, h * 0.16, w, h * 0.012);
    strings(g, w * 0.15, h * 0.17, h * 0.52, '#8a3c14'); strings(g, w * 0.38, h * 0.17, h * 0.40, '#a4581c', true);
    strings(g, w * 0.60, h * 0.17, h * 0.54, '#5a2412'); strings(g, w * 0.84, h * 0.17, h * 0.42, '#8f4416', true);
    g.fillStyle = INK; g.fillRect(0, h * 0.965, w, h * 0.04);
    g.fillStyle = '#7c2430'; g.fillRect(w * 0.07, h * 0.80, w * 0.24, h * 0.17);
    g.fillStyle = '#e8d2a4'; g.beginPath(); g.ellipse(w * 0.19, h * 0.80, w * 0.12, h * 0.025, 0, 0, 7); g.fill(); g.fillRect(w * 0.07, h * 0.945, w * 0.24, h * 0.014);
    g.fillStyle = '#3c1a22'; g.fillRect(w * 0.44, h * 0.74, w * 0.09, h * 0.225); g.fillRect(w * 0.67, h * 0.74, w * 0.09, h * 0.225);
    for (let i = 0; i < 7; i++) { g.fillStyle = i % 2 ? '#c9a27a' : '#5c1e2a'; g.fillRect(w * (0.53 + i * 0.02), h * 0.76, w * 0.021, h * 0.2); }
  });
  // signs over the shops
  field(0, 0.5, 0.5, 0.625, (w, h) => {
    g.fillStyle = '#21535b'; g.fillRect(0, 0, w, h);
    g.strokeStyle = '#e8d8b4'; g.lineWidth = 3; g.strokeRect(9, 9, w - 18, h - 18);
    for (const [x, s] of [[0.5, 0.9], [0.27, 0.6], [0.73, 0.6]]) pretzel(g, w * x, h * 0.51, h * s * 0.82, '#f0dcae');
  });
  field(0.5, 0.5, 1, 0.625, (w, h) => {
    g.fillStyle = '#5e2638'; g.fillRect(0, 0, w, h);
    g.strokeStyle = '#e8d8b4'; g.lineWidth = 3; g.strokeRect(9, 9, w - 18, h - 18);
    for (const [x, s] of [[0.5, 0.9], [0.27, 0.6], [0.73, 0.6]]) note(g, w * x, h * 0.51, h * s * 0.8, '#f0dcae');
  });
  // a room upstairs: curtains and a lamp
  field(0, 0.625, 0.25, 1, (w, h) => {
    room(g, w, h, '#f2b264', '#c87a3a');
    g.fillStyle = 'rgba(255,236,190,0.9)'; g.beginPath(); g.moveTo(w * 0.42, h * 0.30); g.lineTo(w * 0.58, h * 0.30); g.lineTo(w * 0.64, h * 0.42); g.lineTo(w * 0.36, h * 0.42); g.fill();
    for (const s of [0, 1]) {
      g.fillStyle = '#b0563a';
      g.beginPath(); g.moveTo(s * w, 0); g.lineTo(w * (s ? 0.52 : 0.48), 0); g.quadraticCurveTo(w * (s ? 0.70 : 0.30), h * 0.6, w * (s ? 0.80 : 0.20), h); g.lineTo(s * w, h); g.fill();
    }
  });
  // posters: a guitar player's night, and an old concert
  field(0.25, 0.625, 0.5, 1, (w, h) => {
    g.fillStyle = '#d9c9a4'; g.fillRect(0, 0, w, h);
    g.fillStyle = '#b8402e'; g.beginPath(); g.arc(w / 2, h * 0.42, w * 0.40, 0, 7); g.fill();
    strings(g, w / 2, h * 0.08, h * 0.72, '#e8b468');
    g.fillStyle = '#2a2420'; for (const [y, k] of [[0.86, 0.72], [0.92, 0.5]]) g.fillRect(w * (1 - k) / 2, h * y, w * k, h * 0.026);
  });
  field(0.5, 0.625, 0.75, 1, (w, h) => {
    g.fillStyle = '#28506a'; g.fillRect(0, 0, w, h);
    g.fillStyle = '#e8d6ac'; g.beginPath(); g.arc(w * 0.62, h * 0.26, w * 0.18, 0, 7); g.fill();
    note(g, w * 0.46, h * 0.52, w * 0.72, '#e8d6ac');
    for (const [y, k] of [[0.84, 0.72], [0.90, 0.5]]) g.fillRect(w * (1 - k) / 2, h * y, w * k, h * 0.026);
  });
  // the board on the crate: chalk on slate
  field(0.75, 0.625, 1, 1, (w, H) => {
    const h = w * 0.8; // the board is wider than its field
    g.scale(1, H / h);
    g.fillStyle = '#8a6242'; g.fillRect(0, 0, w, h);
    g.fillStyle = '#1f282c'; g.fillRect(w * 0.05, h * 0.065, w * 0.9, h * 0.87);
    const chalk = 'rgba(240,236,224,0.92)';
    for (const [x, y, s] of [[0.5, 0.44, 0.50], [0.2, 0.36, 0.2], [0.8, 0.36, 0.2]]) note(g, w * x, h * y, w * s, chalk);
    g.strokeStyle = chalk; g.lineWidth = 3; g.lineCap = 'round';
    g.beginPath(); g.moveTo(w * 0.24, h * 0.82); g.quadraticCurveTo(w * 0.5, h * 0.75, w * 0.76, h * 0.82); g.stroke();
  });
}

// night sky over the roofs, darkest where the app writes the amount
function paintSky(g, w, h) {
  const grad = g.createLinearGradient(0, 0, 0, h);
  grad.addColorStop(0, '#070c18'); grad.addColorStop(0.5, '#0c1730'); grad.addColorStop(1, '#22385c');
  g.fillStyle = grad;
  g.fillRect(0, 0, w, h);
  const r = mulberry32(77);
  for (let i = 0; i < 120; i++) {
    const s = r();
    g.fillStyle = `rgba(214,226,255,${0.15 + s * 0.45})`;
    g.fillRect(r() * w, r() * h * 0.9, s > 0.86 ? 2 : 1, s > 0.86 ? 2 : 1);
  }
}

export default {
  key: 'street', label: 'Night street',
  models: { street: streetGlb }, orbit: 0.42,
  dome: ['#0c1018', '#26303f', '#6f7280', '#ffe0b0'],
  hemi: [0xd6e0ff, 0x1a1c24, 0.7],
  keyL: [0xfff0d8, 3.2], rimL: [0x9fc0ff, 1.3], coinEnv: 1.5,
  exposure: 1.05, bloom: { threshold: 0.88, strength: 0.3 },
  bg: ['#070c18', '#070c18', '#070c18'], glassEnv: 0.3, glassEdge: 0xd4e4f2,
  glow: 0xffb070,

  build(gr, spec) {
    const m = dressedModel('street');
    if (!m) return null;
    const set = new THREE.Group();
    set.scale.setScalar(spec.k);
    set.position.y = -0.02 + 0.02 * spec.k;
    const art = canvasTexture(1024, 1024, paintArt);
    art.flipY = false; // the model counts from the top
    art.anisotropy = 8;
    const setts = repeating(3.4, 3.4, 512, 512, paintSetts);
    const sky = new THREE.Mesh(new THREE.PlaneGeometry(34, 17), new THREE.MeshBasicMaterial({ map: canvasTexture(1024, 512, paintSky), toneMapped: false, depthWrite: false }));
    sky.position.set(0, 11, -18);
    sky.renderOrder = -2;
    const gloss = bakedMesh(m.gloss, { map: setts });
    Object.assign(gloss.material, { transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
    const sign = bakedMesh(m.sign, { map: art, bright: 1.6 });
    gr.userData.whole = [sign]; // never cut at the lower edge
    gr.userData.detail = [gloss];
    set.add(
      sky, sign, gloss,
      bakedMesh(m.set, { bright: 1.25 }),
      bakedMesh(m.lamps, { bright: 1.2 }),
      bakedMesh(m.shop, { map: art, bright: 1.05 }),
      bakedMesh(m.brick, { map: repeating(1.9, 1.7, 256, 256, paintBricks), bright: 1.7 }),
      bakedMesh(m.stones, { map: setts, bright: 1.9 }),
      bakedMesh(m.wood, { map: repeating(5.2, 1.3, 512, 256, paintGrain), bright: 1.75 }),
      bakedMesh(m.art, { map: art, bright: 1.5 }),
      softShadow(spec),
    );
    gr.add(set);
    return null;
  },
};
