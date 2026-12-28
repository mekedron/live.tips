/** Building blocks the sets share: drawn patterns, parts of a baked model, the contact shade. */
import * as THREE from '../../vendor/three.module.min.js';
import { mulberry32 } from '../../shared/ui.js';
import { canvasTexture } from '../tex.js';

export { canvasTexture };

// Painted wood planks — the workhorse texture for floors, seats and crates.
export function paintPlanks(g, w, h, o = {}) {
  const r = mulberry32(o.seed || 3);
  const n = o.planks || 9;
  g.fillStyle = o.base || '#3f2a18';
  g.fillRect(0, 0, w, h);
  for (let i = 0; i < n; i++) {
    const v = (r() - 0.5) * (o.light || 24);
    g.fillStyle = v > 0 ? `rgba(255,214,160,${v / 255})` : `rgba(0,0,0,${-v / 255})`;
    const x = o.horizontal ? 0 : (w / n) * i, y = o.horizontal ? (h / n) * i : 0;
    g.fillRect(x, y, o.horizontal ? w : w / n + 1, o.horizontal ? h / n + 1 : h);
    g.strokeStyle = 'rgba(16,8,3,0.3)';
    g.lineWidth = 1;
    for (let k = 0; k < 3; k++) {
      const off = r();
      g.beginPath();
      for (let s = 0; s <= 6; s++) {
        const t = s / 6;
        const gx = o.horizontal ? w * t : x + (w / n) * off + Math.sin(t * 6 + off * 9) * 2;
        const gy = o.horizontal ? y + (h / n) * off + Math.sin(t * 6 + off * 9) * 2 : h * t;
        if (s) g.lineTo(gx, gy); else g.moveTo(gx, gy);
      }
      g.stroke();
    }
  }
  g.fillStyle = 'rgba(0,0,0,0.5)';
  for (let i = 1; i < n; i++) {
    if (o.horizontal) g.fillRect(0, (h / n) * i - 1, w, 2);
    else g.fillRect((w / n) * i - 1, 0, 2, h);
  }
}

// Wood grain for models: light, so that the baked colour under it decides.
export function paintGrain(g, w, h) {
  const r = mulberry32(17);
  g.fillStyle = '#e9e0d8';
  g.fillRect(0, 0, w, h);
  for (let i = 0; i < 300; i++) { // long soft streaks, drawn twice so that the picture repeats
    const y = r() * h, a = r() * 6.28, amp = 1 + r() * 4, dark = r() < 0.62;
    g.strokeStyle = dark ? `rgba(58,22,10,${0.05 + r() * 0.17})` : `rgba(255,236,214,${0.05 + r() * 0.15})`;
    g.lineWidth = 0.6 + r() * 2.6;
    for (const o of [-h, 0, h]) {
      g.beginPath();
      for (let x = 0; x <= w; x += w / 32) g.lineTo(x, y + o + Math.sin((x / w) * 6.283 + a) * amp + Math.sin((x / w) * 12.566 + a * 2) * amp * 0.4);
      g.stroke();
    }
  }
}

// the woven front of an amplifier
export function paintCloth(g, w, h) {
  g.fillStyle = '#b9ada0';
  g.fillRect(0, 0, w, h);
  for (let i = 0; i < 16; i++) {
    for (let j = 0; j < 16; j++) {
      g.fillStyle = (i + j) % 2 ? 'rgba(20,14,10,0.6)' : 'rgba(255,240,214,0.5)';
      g.fillRect(i * w / 16, j * h / 16, w / 16 - 1, h / 16 - 1);
    }
  }
}

const FIELD = 40; // a model's texture coordinates span this many units

/** A pattern that repeats every `along` x `across` units of a model. */
export function repeating(along, across, w, h, paint) {
  const t = canvasTexture(w, h, paint);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(FIELD / along, FIELD / across);
  t.anisotropy = 8;
  return t;
}

/**
 * A part of a model whose light is already baked into its colours. `map` is a
 * pattern laid over it, `bright` a factor, `fade` [from, to] the distance from
 * the middle, to the sides and the back, over which it dissolves into the far
 * picture.
 */
export function bakedMesh(geo, o = {}) {
  const mat = new THREE.MeshBasicMaterial({
    vertexColors: true, toneMapped: false, side: THREE.DoubleSide, map: o.map || null,
    color: new THREE.Color().setScalar(o.bright || 1), transparent: !!o.fade,
  });
  if (o.fade) {
    mat.onBeforeCompile = (sh) => {
      sh.vertexShader = sh.vertexShader
        .replace('void main() {', 'varying float vFar;\nvoid main() {\n vFar = length(vec2(position.x, min(0.0, position.z)));');
      sh.fragmentShader = sh.fragmentShader
        .replace('void main() {', 'varying float vFar;\nvoid main() {')
        .replace('#include <opaque_fragment>', `diffuseColor.a *= 1.0 - smoothstep(${o.fade[0].toFixed(2)}, ${o.fade[1].toFixed(2)}, vFar);\n#include <opaque_fragment>`);
    };
  }
  const m = new THREE.Mesh(geo, mat);
  if (o.fade) m.renderOrder = -1;
  return m;
}

/** The contact shade under the vessel, in the units of a set that scales with it. */
export function softShadow(spec) {
  const r = (spec.footR || spec.R) / spec.k;
  const m = new THREE.Mesh(new THREE.PlaneGeometry(r * 4, r * 4), new THREE.MeshBasicMaterial({
    map: canvasTexture(128, 128, (g) => {
      const grad = g.createRadialGradient(64, 64, 14, 64, 64, 63);
      grad.addColorStop(0, 'rgba(0,0,0,0.8)');
      grad.addColorStop(0.48, 'rgba(0,0,0,0.6)');
      grad.addColorStop(0.7, 'rgba(0,0,0,0.2)');
      grad.addColorStop(1, 'rgba(0,0,0,0)');
      g.fillStyle = grad;
      g.fillRect(0, 0, 128, 128);
    }),
    transparent: true, depthWrite: false,
  }));
  m.rotation.x = -Math.PI / 2;
  m.position.set(0.05 * r, -0.004, -0.06 * r);
  if (spec.shade) m.scale.set(spec.shade[0], spec.shade[1], 1); // an oblong vessel
  return m;
}
