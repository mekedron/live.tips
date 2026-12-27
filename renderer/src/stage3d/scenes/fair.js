/** Medieval fair by day: sun on the booth, a pale blue sky. See fairground.js. */
import * as THREE from './three.js';
import { fairground, glowPicture } from './fairground.js';
import colours from '../models/fair.glb#colour0';
import sky from '../models/fair-sky.jpg';

// A few lanterns deep in the booth, left and right of where the money stands.
const LAMPS = [[-1.95, 1.62, 1], [-1.45, 1.30, 0.7], [-1.12, 1.78, 0.6], [1.22, 1.30, 0.6], [1.62, 1.80, 0.8], [2.10, 1.72, 1]];
function lanterns() {
  const g = new THREE.Group();
  const map = glowPicture();
  for (const [x, y, s] of LAMPS) {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(0.64 * s, 0.64 * s), new THREE.MeshBasicMaterial({
      map, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, opacity: 0.72,
    }));
    m.position.set(x, y, -2.6);
    g.add(m);
  }
  return g;
}

export default {
  key: 'fair', label: 'Medieval fair by day',
  models: { 'fair/day': colours }, orbit: 0.5,
  dome: ['#4a4a30', '#8f8a6a', '#bcd4e6', '#fff6e0'],
  hemi: [0xe6f1ff, 0x6a5a3a, 0.6],
  keyL: [0xfff0d2, 1.6], rimL: [0xfff2dc, 0.8],
  exposure: 1.05, bloom: { threshold: 0.92, strength: 0.22 },
  bg: ['#bcd9ec', '#bcd9ec', '#bcd9ec'], glassEnv: 0.7, glassEdge: 0xcfe2f0,

  build(gr, spec) {
    const f = fairground(gr, spec, 'fair/day', sky, [6, 8.8]);
    if (!f) return null;
    const lamps = lanterns();
    f.set.add(lamps);
    gr.userData.tick = (t) => lamps.children.forEach((l, i) => { l.material.opacity = 0.72 + 0.12 * Math.sin(t * (0.9 + i * 0.13) + i * 2); });
    return f.sky;
  },
};
