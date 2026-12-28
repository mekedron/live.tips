/**
 * Medieval fair in the evening: the sun is down, the lanterns on the posts and a string
 * of small lamps are lit, an orange sky with violet above it. See fairground.js.
 */
import * as THREE from './three.js';
import { fairground, glowPicture } from './fairground.js';
import colours from '../models/fair.glb#colour1';
import sky from '../models/fair-evening-sky.jpg';

// [x, y, z, size]. Few, and clear of the edge of every glass, which has to be seen.
const SPARKS = [[-1.97, 1.66, -2.6, 0.55], [-1.88, 1.12, -2.6, 0.4], [1.97, 1.68, -2.6, 0.5]];
const LANTERNS = [-1, 1].map((s) => [s * 3.05, 2.08, -1.42, 1.9]);
// on the line of the flags, see props() in models-src/fair.py
const LINE = [-1, 1].flatMap((s) => Array.from({ length: 16 }, (_, i) => {
  const t = (i + 0.5) / 16;
  return [s * (3.15 + t * 6.4), 2.47 - Math.sin(t * Math.PI) * 0.85 + t * 0.9, -1.76 - t * 1.6, 0.6];
}));

// all glows of one kind in one mesh
function glows(places, map) {
  const pos = [], uv = [], index = [];
  places.forEach(([x, y, z, s], i) => {
    for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) { pos.push(x + a * s / 2, y + b * s / 2, z); uv.push((a + 1) / 2, (b + 1) / 2); }
    index.push(...[0, 1, 2, 0, 2, 3].map((k) => i * 4 + k));
  });
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  g.setIndex(index);
  return new THREE.Mesh(g, new THREE.MeshBasicMaterial({ map, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, toneMapped: false }));
}

export default {
  key: 'fair-evening', label: 'Medieval fair in the evening',
  models: { 'fair/evening': colours }, orbit: 0.5,
  dome: ['#2a1c18', '#8f5a34', '#d08a5c', '#ffdca0'],
  hemi: [0xffd9b8, 0x4a3050, 0.55],
  keyL: [0xffd08c, 1.4], rimL: [0xffdcc4, 0.7],
  coinEnv: 0.8, exposure: 1.05, bloom: { threshold: 0.86, strength: 0.32 },
  bg: ['#6b4a7e', '#c8686c', '#ee8a5a'], glassEnv: 0.7, glassEdge: 0xfff4ec,

  build(gr, spec) {
    const f = fairground(gr, spec, 'fair/evening', sky, [6, 8.8]);
    if (!f) return null;
    const map = glowPicture();
    const [sparks, lanterns, line] = [SPARKS, LANTERNS, LINE].map((p) => glows(p, map));
    f.set.add(sparks, lanterns, line);
    // the flames move a little, the string of lamps does not
    gr.userData.tick = (t) => {
      sparks.material.opacity = 0.7 + 0.1 * Math.sin(t * 0.9);
      lanterns.material.opacity = 0.5 + 0.04 * Math.sin(t * 5.1) + 0.04 * Math.sin(t * 3.3 + 1);
    };
    return f.sky;
  },
};
