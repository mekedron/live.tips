/**
 * Tavern by torchlight: grey stone, barrels, a blue night window, and a dark square doorway
 * behind the vessel with a torch on each of its posts.
 *
 * The room is a model with its light baked in (models-src/tavern.py). Grain, stone and the
 * flames are drawn in code; only the flames move.
 */
import * as THREE from './three.js';
import { canvasTexture, repeating, paintGrain, bakedMesh, softShadow } from './lib.js';
import { mulberry32 } from '../../shared/ui.js';
import { dressedModel } from '../models.js';
import tavernGlb from '../models/tavern.glb';

// rough stone, light: the baked colour under it decides. Drawn nine times so that it repeats
function paintStone(g, w, h) {
  const r = mulberry32(7);
  g.fillStyle = '#dcdcdc';
  g.fillRect(0, 0, w, h);
  for (let i = 0; i < 900; i++) {
    const x = r() * w, y = r() * h, a = 2 + r() * 13, flat = 0.4 + r() * 0.1;
    g.fillStyle = r() < 0.55 ? `rgba(30,32,38,${0.03 + r() * 0.12})` : `rgba(255,255,255,${0.04 + r() * 0.16})`;
    for (const ox of [-w, 0, w]) for (const oy of [-h, 0, h]) { g.beginPath(); g.ellipse(x + ox, y + oy, a, a * flat, 0.4, 0, 7); g.fill(); }
  }
}

// One flame, its foot at the lower edge. Its soft edge is worked out for each point, because
// iPhones and iPads have no blur for canvases.
function paintFlame(g, w, h) {
  const img = g.createImageData(w, h), soft = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
  // how far inside a drop a point lies, 0..1; `wide` in halves of the picture
  const drop = (x, y, wide, tall) => {
    const v = y / tall;
    if (v <= 0 || v >= 1) return 0;
    const half = wide * 1.9 * Math.sqrt(v) * (1 - v) ** 1.15;
    return soft(0, 0.10 + 0.35 * half, half - Math.abs(x - 0.10 * Math.sin(v * 5.2) * v));
  };
  for (let j = 0; j < h; j++) {
    for (let i = 0; i < w; i++) {
      const x = (i + 0.5) / w * 2 - 1, y = 1.02 - (j + 0.5) / h;
      const red = drop(x, y, 0.62, 1.0) * (1 - 0.75 * y), orange = drop(x, y, 0.48, 0.76), white = drop(x, y, 0.30, 0.50);
      const k = (j * w + i) * 4, mix = (a, b, c) => a + (b - a) * orange + (c - (a + (b - a) * orange)) * white;
      img.data[k] = 255;
      img.data[k + 1] = mix(96, 168, 238);
      img.data[k + 2] = mix(14, 48, 180);
      img.data[k + 3] = 255 * Math.max(red, orange * 0.95, white);
    }
  }
  g.putImageData(img, 0, 0);
}
function paintHalo(g, w) {
  const q = g.createRadialGradient(w / 2, w / 2, 1, w / 2, w / 2, w / 2 - 1);
  q.addColorStop(0, 'rgba(255,170,80,0.75)'); q.addColorStop(0.3, 'rgba(255,130,45,0.22)'); q.addColorStop(1, 'rgba(255,110,30,0)');
  g.fillStyle = q;
  g.fillRect(0, 0, w, w);
}

const TORCH = [2.11, 1.80, -3.23]; // to each side, the foot of its flame

export default {
  key: 'tavern', label: 'Tavern by torchlight',
  models: { tavern: tavernGlb }, orbit: 0.42,
  dome: ['#120d0a', '#4a3626', '#8a6238', '#ffd090'],
  hemi: [0xffdcb4, 0x20242c, 0.65],
  keyL: [0xffe2b8, 2.9], rimL: [0xff9c50, 1.2], coinEnv: 1.45,
  exposure: 1.05, bloom: { threshold: 0.86, strength: 0.34 },
  bg: ['#08080a', '#08080a', '#08080a'], glassEnv: 0.3, glassEdge: 0xdfe6ee,
  glow: 0xff9a5a,
  build(gr, spec) {
    const m = dressedModel('tavern');
    if (!m) return null;
    const room = new THREE.Group();
    room.scale.setScalar(spec.k);
    room.position.y = -0.02 + 0.02 * spec.k;
    room.add(
      bakedMesh(m.set, { bright: 1.1 }),
      bakedMesh(m.wood, { map: repeating(5.2, 1.3, 512, 256, paintGrain), bright: 1.75 }),
      bakedMesh(m.stone, { map: repeating(2.6, 2.6, 256, 256, paintStone), bright: 1.45 }),
      bakedMesh(m.lamps, { bright: 1.0 }),
      softShadow(spec),
    );
    const lights = (map, w, h, y) => [-1, 1].map((side) => {
      const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h).translate(0, y, 0), new THREE.MeshBasicMaterial({
        map, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, toneMapped: false,
      }));
      m.position.set(side * TORCH[0], TORCH[1], TORCH[2]);
      room.add(m);
      return m;
    });
    const halos = lights(canvasTexture(64, 64, paintHalo), 2.5, 2.5, 0.3), flames = lights(canvasTexture(128, 256, paintFlame), 0.62, 1.10, 0.46);
    gr.add(room);
    // slow enough not to pull the eye from the money
    gr.userData.tick = (t) => flames.forEach((f, i) => {
      const q = t + i * 3.7, w = Math.sin(q * 9.1) * 0.5 + Math.sin(q * 5.3 + 1) * 0.3 + Math.sin(q * 14.7) * 0.2;
      f.scale.set((i ? -1 : 1) * (1 + 0.06 * w), 1 + 0.10 * w, 1);
      f.rotation.z = 0.05 * Math.sin(q * 3.1);
      halos[i].material.opacity = 0.85 + 0.12 * w;
    });
    return null;
  },
};
