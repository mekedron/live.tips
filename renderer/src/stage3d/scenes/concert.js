/**
 * Concert stage — a flight case is the table. Behind the vessel red drapes part to a
 * dark middle; amplifiers, a guitar and a drum stand at the sides, and the lamps above
 * them send their beams outwards, away from the money and the amount.
 *
 * The set is a model with its light baked in (models-src/concert.py). Grain and cloth
 * are drawn in code.
 */
import * as THREE from '../../vendor/three.module.min.js';
import { repeating, paintGrain, paintCloth, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';

export default {
  key: 'concert', label: 'Concert stage',
  needs: ['concert'], fit: true, sides: true, film: true, orbit: 0.42,
  dome: ['#120d14', '#3a2030', '#7c5a58', '#ffe0b4'],
  hemi: [0xffdcd8, 0x201420, 0.65],
  keyL: [0xfff0dc, 3.0], rimL: [0xff9ab8, 1.0], coinEnv: 1.4,
  exposure: 1.05, bloom: { threshold: 0.88, strength: 0.28 },
  bg: ['#07070e', '#07070e', '#07070e'], glassEnv: 0.3, glassEdge: 0xdbe4f2,
  glow: 0xffa070, archY: -2.5,

  build(gr, spec) {
    const m = dressedModel('concert');
    if (!m) return null;
    const set = new THREE.Group();
    set.scale.setScalar(spec.k);
    set.position.y = -0.02 + 0.02 * spec.k;
    const gloss = bakedMesh(m.gloss);
    Object.assign(gloss.material, { transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
    set.add(
      gloss,
      bakedMesh(m.set, { bright: 1.25 }),
      bakedMesh(m.lamps, { bright: 1.2 }),
      bakedMesh(m.boards, { map: repeating(5.2, 1.3, 512, 256, paintGrain), bright: 1.6 }),
      bakedMesh(m.cloth, { map: repeating(0.36, 0.36, 128, 128, paintCloth), bright: 1.8 }),
      softShadow(spec),
    );
    gr.add(set);
    return null;
  },
};
