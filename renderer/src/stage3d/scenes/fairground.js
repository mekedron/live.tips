/**
 * What the fair by day and the fair in the evening share: a striped booth on a meadow,
 * tents and a castle far away. The inside of the booth stays dark, so the money is the
 * brightest thing.
 *
 * The booth is a model with its light baked in, the fairground behind it one wide
 * picture (both from models-src/fair.py). The shape is a file of its own (fair-set.js),
 * so that nobody loads it twice.
 */
import * as THREE from './three.js';
import { canvasTexture, paintPlanks, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';

const D2R = Math.PI / 180;

// the picture covers 150 degrees by 60, seen from the audience
function skyDome(picture) {
  const geo = new THREE.SphereGeometry(60, 40, 18, Math.PI * 1.5 - 75 * D2R, 150 * D2R, 62 * D2R, 60 * D2R);
  const tex = new THREE.TextureLoader().load(picture);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = THREE.RepeatWrapping;
  tex.repeat.x = -1; // seen from inside
  const m = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({ map: tex, side: THREE.BackSide, toneMapped: false, depthWrite: false }));
  m.renderOrder = -2;
  m.frustumCulled = false;
  return m;
}

/** The glow of a small lamp. */
export const glowPicture = () => canvasTexture(64, 64, (c) => {
  const grad = c.createRadialGradient(32, 32, 1, 32, 32, 31);
  grad.addColorStop(0, 'rgba(255,226,170,1)');
  grad.addColorStop(0.12, 'rgba(255,190,105,0.75)');
  grad.addColorStop(0.35, 'rgba(255,150,60,0.18)');
  grad.addColorStop(1, 'rgba(255,140,50,0)');
  c.fillStyle = grad;
  c.fillRect(0, 0, 64, 64);
});

/**
 * Builds the set in the light `colours` (a key of dressedModel) before the far `picture`.
 * Returns the group of the near things and the sky, which travels with the camera.
 */
export function fairground(gr, spec, colours, picture, fade) {
  const m = dressedModel(colours);
  if (!m) return null;
  const set = new THREE.Group();
  set.scale.setScalar(spec.k);
  set.position.y = -0.02 + 0.02 * spec.k;
  const wood = canvasTexture(1024, 256, (g, w, h) => paintPlanks(g, w, h, { base: '#e8dccb', planks: 1, seed: 31, light: 60, horizontal: true }));
  wood.wrapS = wood.wrapT = THREE.RepeatWrapping;
  wood.anisotropy = 8;
  set.add(bakedMesh(m.ground, { fade }), bakedMesh(m.set), bakedMesh(m.table, { map: wood }), softShadow(spec));
  gr.add(set);
  const sky = skyDome(picture);
  gr.add(sky);
  return { set, sky };
}
