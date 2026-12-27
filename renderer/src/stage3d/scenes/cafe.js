/**
 * Cozy café in the evening — a long walnut table in front of a tall dark window. Blue-green
 * walls, a coffee machine, shelves and a sleeping cat at the sides; lamps hang only there
 * and at the upper edge, so nothing bright crosses the money or the amount.
 *
 * The room is a model with its light baked in (models-src/cafe.py). The town behind the
 * window, the two pictures on the wall and the grain of the wood are drawn in code.
 */
import * as THREE from '../../vendor/three.module.min.js';
import { mulberry32 } from '../../shared/ui.js';
import { canvasTexture, repeating, paintGrain, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';

// left half: the town at night, dark and low; right half: two pictures without words
function paintArt(g, w, h) {
  const r = mulberry32(91), W = w / 2;
  const sky = g.createLinearGradient(0, 0, 0, h);
  sky.addColorStop(0, '#050914'); sky.addColorStop(0.75, '#0c1630'); sky.addColorStop(1, '#16213c');
  g.fillStyle = sky;
  g.fillRect(0, 0, W, h);
  for (const [col, base, step] of [['#0a1226', 0.70, 64], ['#060b18', 0.79, 88]]) { // two rows of roofs
    for (let x = -20; x < W; x += step * (0.8 + r() * 0.3)) {
      const y = h * (base + r() * 0.05), b = step * 0.98;
      g.fillStyle = col;
      g.beginPath();
      g.moveTo(x, h); g.lineTo(x, y); g.lineTo(x + b / 2, y - step * 0.42); g.lineTo(x + b, y); g.lineTo(x + b, h);
      g.fill();
      g.fillRect(x + b * 0.68, y - step * 0.42, step * 0.13, step * 0.4);
      g.fillStyle = 'rgba(190,130,70,0.30)'; // a few windows, too dim to compete
      for (let k = 0; k < 2; k++) if (r() > 0.45) g.fillRect(x + b * (0.24 + k * 0.32), y + step * 0.18, step * 0.13, step * 0.2);
    }
  }
  const P = W / 2, card = (i, bg) => { g.setTransform(1, 0, 0, 1, W + i * P, 0); g.fillStyle = bg; g.fillRect(0, 0, P, h); };
  const cx = P / 2;
  card(0, '#e9d9b8'); // a steaming cup
  g.fillStyle = '#d9793f'; g.beginPath(); g.arc(cx, h * 0.45, P * 0.36, 0, 7); g.fill();
  g.fillStyle = '#1f5c60'; g.beginPath(); g.ellipse(cx, h * 0.76, P * 0.36, h * 0.035, 0, 0, 7); g.fill();
  g.beginPath(); g.moveTo(cx - P * 0.25, h * 0.5); g.bezierCurveTo(cx - P * 0.24, h * 0.8, cx + P * 0.24, h * 0.8, cx + P * 0.25, h * 0.5); g.fill();
  g.strokeStyle = '#1f5c60'; g.lineWidth = P * 0.05; g.beginPath(); g.arc(cx + P * 0.26, h * 0.58, P * 0.09, -1.6, 1.7); g.stroke();
  g.fillStyle = '#3a2016'; g.beginPath(); g.ellipse(cx, h * 0.5, P * 0.25, h * 0.024, 0, 0, 7); g.fill();
  g.strokeStyle = '#f6ecd6'; g.lineWidth = P * 0.035; g.lineCap = 'round';
  for (const k of [-0.1, 0, 0.1]) { g.beginPath(); g.moveTo(cx + k * P, h * 0.44); g.bezierCurveTo(cx + (k + 0.08) * P, h * 0.38, cx + (k - 0.08) * P, h * 0.34, cx + k * P, h * 0.26); g.stroke(); }
  card(1, '#24504f'); // a croissant under a moon
  g.fillStyle = '#efdcae'; g.beginPath(); g.arc(cx, h * 0.33, P * 0.2, 0, 7); g.fill();
  for (let i = 0; i < 7; i++) {
    const a = Math.PI * (0.10 + i * 0.133), s = 1 - Math.abs(i - 3) * 0.2;
    g.save();
    g.translate(cx + Math.cos(a) * P * 0.27, h * 0.76 - Math.sin(a) * P * 0.25);
    g.rotate(-a + Math.PI / 2);
    g.fillStyle = i % 2 ? '#d58a3c' : '#e7a552';
    g.beginPath(); g.ellipse(0, 0, P * 0.085, P * 0.17 * s, 0, 0, 7); g.fill();
    g.restore();
  }
  g.setTransform(1, 0, 0, 1, 0, 0);
}

export default {
  key: 'cafe', label: 'Cozy café',
  needs: ['cafe'], fit: true, sides: true, film: true, orbit: 0.42,
  dome: ['#1a1410', '#3a3428', '#8a6c48', '#ffe0ac'],
  hemi: [0xffe6c8, 0x1c2624, 0.7],
  keyL: [0xfff0d8, 3.0], rimL: [0xffc890, 1.0], coinEnv: 1.4,
  exposure: 1.05, bloom: { threshold: 0.88, strength: 0.28 },
  bg: ['#070b14', '#070b14', '#070b14'], glassEnv: 0.3, glassEdge: 0xdbe8ee,
  archY: -2.5,

  build(gr, spec) {
    const m = dressedModel('cafe');
    if (!m) return null;
    const set = new THREE.Group();
    set.scale.setScalar(spec.k);
    set.position.y = -0.02 + 0.02 * spec.k;
    const art = canvasTexture(1024, 512, paintArt);
    art.flipY = false; // the model counts from the top
    art.anisotropy = 4;
    set.add(
      bakedMesh(m.set, { bright: 1.25 }),
      bakedMesh(m.lamps, { bright: 1.15 }),
      bakedMesh(m.wood, { map: repeating(5.2, 1.3, 512, 256, paintGrain), bright: 1.6 }),
      bakedMesh(m.art, { map: art, bright: 1.3 }),
      bakedMesh(m.view, { map: art, bright: 1.1 }),
      softShadow(spec),
    );
    gr.add(set);
    return null;
  },
};
