/**
 * Medieval fair by day — a striped booth on a meadow, tents and a castle in the
 * haze. The inside of the booth stays dark, so the money is the brightest thing.
 *
 * The booth is a model with sun and sky baked in, the fairground behind it one
 * wide picture (both from models-src/fair.py).
 */
import * as THREE from '../../vendor/three.module.min.js';
import { canvasTexture, paintPlanks, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';
import skyJpg from '../models/fair-sky.jpg';

const D2R = Math.PI / 180;

// the picture covers 150 degrees by 60, seen from the audience
function skyDome() {
  const geo = new THREE.SphereGeometry(60, 40, 18, Math.PI * 1.5 - 75 * D2R, 150 * D2R, 62 * D2R, 60 * D2R);
  const tex = new THREE.TextureLoader().load(skyJpg);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = THREE.RepeatWrapping;
  tex.repeat.x = -1; // seen from inside
  const m = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({ map: tex, side: THREE.BackSide, toneMapped: false, depthWrite: false }));
  m.renderOrder = -2;
  m.frustumCulled = false;
  return m;
}

// A few lanterns deep in the booth, left and right of where the money stands.
const LAMPS = [[-1.95, 1.62, 1], [-1.45, 1.30, 0.7], [-1.12, 1.78, 0.6], [1.22, 1.30, 0.6], [1.62, 1.80, 0.8], [2.10, 1.72, 1]];
function lanterns() {
  const g = new THREE.Group();
  const map = canvasTexture(64, 64, (c) => {
    const grad = c.createRadialGradient(32, 32, 1, 32, 32, 31);
    grad.addColorStop(0, 'rgba(255,226,170,1)');
    grad.addColorStop(0.12, 'rgba(255,190,105,0.75)');
    grad.addColorStop(0.35, 'rgba(255,150,60,0.18)');
    grad.addColorStop(1, 'rgba(255,140,50,0)');
    c.fillStyle = grad;
    c.fillRect(0, 0, 64, 64);
  });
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
  key: 'fair', label: 'Medieval fair',
  needs: ['fair'], fit: true, sides: true, film: true, orbit: 0.5,
  dome: ['#4a4a30', '#8f8a6a', '#bcd4e6', '#fff6e0'],
  hemi: [0xe6f1ff, 0x6a5a3a, 0.6],
  keyL: [0xfff0d2, 1.6], rimL: [0xfff2dc, 0.8],
  exposure: 1.05, bloom: { threshold: 0.92, strength: 0.22 },
  bg: ['#bcd9ec', '#bcd9ec', '#bcd9ec'], glassEnv: 0.7, glassEdge: 0xcfe2f0,
  archY: -2.4,

  build(gr, spec) {
    const m = dressedModel('fair');
    if (!m) return null;
    const set = new THREE.Group();
    set.scale.setScalar(spec.k);
    set.position.y = -0.02 + 0.02 * spec.k;
    const wood = canvasTexture(1024, 256, (g, w, h) => paintPlanks(g, w, h, { base: '#e8dccb', planks: 1, seed: 31, light: 60, horizontal: true }));
    wood.wrapS = wood.wrapT = THREE.RepeatWrapping;
    wood.anisotropy = 8;
    set.add(bakedMesh(m.ground, { fade: [6, 8.8] }), bakedMesh(m.set), bakedMesh(m.table, { map: wood }), softShadow(spec));
    const lamps = lanterns();
    set.add(lamps);
    gr.add(set);
    gr.userData.tick = (t) => lamps.children.forEach((l, i) => { l.material.opacity = 0.72 + 0.12 * Math.sin(t * (0.9 + i * 0.13) + i * 2); });
    const sky = skyDome();
    gr.add(sky);
    return sky;
  },
};
