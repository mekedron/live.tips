/**
 * Metro underpass — a busker's spot under the street: cream tiles, strip lamps,
 * posters, a dark tunnel mouth behind the vessel and an amplifier as its table.
 *
 * The room is a model with its light baked in (models-src/metro.py), so it needs
 * no lamps here. Tiles, cloth, posters and signs are drawn in code and laid over it.
 */
import * as THREE from '../../vendor/three.module.min.js';
import { mulberry32 } from '../../shared/ui.js';
import { canvasTexture, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';

const FIELD = 40; // the model's texture coordinates span this many units

// bricks laid in running bond, 4 x 8 on one repeat of 2.4 x 2.4 units
function paintTiles(g, w, h) {
  const r = mulberry32(83), cols = 4, rows = 8, tw = w / cols, th = h / rows;
  g.fillStyle = '#a59c86'; // joints
  g.fillRect(0, 0, w, h);
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x <= cols; x++) {
      const seed = (x % cols) * 7 + y * 31;
      const v = ((seed * 7919) % 97) / 97;
      const c = Math.round(232 + v * 20);
      const px = (x - (y % 2) / 2) * tw;
      g.fillStyle = `rgb(${c},${c - 1},${c - 4})`;
      g.fillRect(px + 1.5, y * th + 1.5, tw - 3, th - 3);
      g.fillStyle = 'rgba(255,255,255,0.55)'; // glazed upper edge
      g.fillRect(px + 2, y * th + 2, tw - 4, 2);
      g.fillStyle = 'rgba(80,66,40,0.16)';
      g.fillRect(px + 2, (y + 1) * th - 5, tw - 4, 3);
    }
  }
  for (let i = 0; i < 40; i++) { // age
    g.fillStyle = `rgba(120,98,60,${0.03 + r() * 0.05})`;
    g.fillRect(r() * w, r() * h, 3 + r() * 14, 2 + r() * 8);
  }
}

function paintCloth(g, w, h) {
  g.fillStyle = '#b9ada0';
  g.fillRect(0, 0, w, h);
  for (let i = 0; i < 16; i++) {
    for (let j = 0; j < 16; j++) {
      g.fillStyle = (i + j) % 2 ? 'rgba(20,14,10,0.6)' : 'rgba(255,240,214,0.5)';
      g.fillRect(i * w / 16, j * h / 16, w / 16 - 1, h / 16 - 1);
    }
  }
}

const POSTERS = [
  { word: 'LIVE', bg: '#c5402f', ink: '#f6ead2', dot: '#1f2a3a' },
  { word: 'FOLK', bg: '#e8dcc0', ink: '#29543f', dot: '#cf7a33' },
  { word: 'SOUL', bg: '#4b2f6e', ink: '#f2c9b8', dot: '#dd6a5b' },
  { word: 'JAZZ', bg: '#1d5f86', ink: '#f3ecd8', dot: '#eeb350' },
];

function paintArt(g, w, h) {
  const pw = w / 4, ph = h / 2;
  POSTERS.forEach((p, i) => {
    g.save();
    g.beginPath(); g.rect(i * pw, 0, pw, ph); g.clip();
    g.translate(i * pw, 0);
    g.fillStyle = p.bg;
    g.fillRect(0, 0, pw, ph);
    const cx = pw / 2, cy = ph * 0.62;
    g.fillStyle = p.dot;
    if (i === 0) { // rays and a record
      for (let k = 0; k < 18; k += 2) {
        g.beginPath(); g.moveTo(cx, cy);
        g.arc(cx, cy, pw * 1.2, (k / 18) * 6.283, ((k + 1) / 18) * 6.283); g.fill();
      }
      g.fillStyle = p.ink; g.beginPath(); g.arc(cx, cy, pw * 0.32, 0, 7); g.fill();
      g.fillStyle = p.bg; g.beginPath(); g.arc(cx, cy, pw * 0.11, 0, 7); g.fill();
    } else if (i === 1) { // a guitar from above
      g.beginPath(); g.arc(cx, cy + ph * 0.13, pw * 0.29, 0, 7); g.arc(cx, cy - ph * 0.05, pw * 0.21, 0, 7); g.fill();
      g.fillStyle = p.ink; g.beginPath(); g.arc(cx, cy, pw * 0.085, 0, 7); g.fill();
      g.fillRect(cx - pw * 0.03, cy - ph * 0.33, pw * 0.06, ph * 0.33);
    } else if (i === 2) { // rings of sound
      for (let k = 5; k > 0; k--) {
        g.fillStyle = k % 2 ? p.dot : p.ink;
        g.beginPath(); g.arc(cx, cy, pw * 0.078 * k, 0, 7); g.fill();
      }
    } else { // piano keys and a moon
      g.beginPath(); g.arc(cx + pw * 0.12, cy - ph * 0.10, pw * 0.21, 0, 7); g.fill();
      for (let k = 0; k < 7; k++) {
        g.fillStyle = p.ink; g.fillRect(pw * (0.11 + k * 0.113), ph * 0.72, pw * 0.1, ph * 0.2);
      }
      g.fillStyle = '#14202c';
      for (const k of [0, 1, 3, 4, 5]) g.fillRect(pw * (0.19 + k * 0.113), ph * 0.72, pw * 0.05, ph * 0.12);
    }
    g.fillStyle = p.ink;
    g.textAlign = 'center';
    g.font = `900 ${pw * 0.33}px Georgia, 'Times New Roman', serif`;
    g.fillText(p.word, cx, ph * 0.21, pw * 0.86);
    g.fillRect(pw * 0.1, ph * 0.255, pw * 0.8, 4);
    g.restore();
  });
  ['EXIT', 'TRAINS'].forEach((t, i) => {
    const x = i * w / 2, sh = ph / 2;
    g.fillStyle = '#173a63';
    g.fillRect(x, ph, w / 2, sh);
    g.strokeStyle = '#eef2f2';
    g.lineWidth = 5;
    g.strokeRect(x + 10, ph + 10, w / 2 - 20, sh - 20);
    g.fillStyle = '#eef2f2';
    g.textAlign = 'center';
    g.font = `700 ${sh * 0.56}px 'Helvetica Neue', Arial, sans-serif`;
    g.fillText(i ? 'TRAINS \u2192' : '\u2190 EXIT', x + w / 4, ph + sh * 0.7, w * 0.41);
  });
}

function repeating(size, w, h, paint) {
  const t = canvasTexture(w, h, paint);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(FIELD / size, FIELD / size);
  t.anisotropy = 8;
  return t;
}

export default {
  key: 'metro', label: 'Metro underpass',
  needs: ['metro'], fit: true, sides: true, film: true, orbit: 0.42,
  dome: ['#15181b', '#3a3a38', '#8d7c60', '#ffe3b4'],
  hemi: [0xffe9cc, 0x1c2126, 0.75],
  keyL: [0xfff0d8, 3.4], rimL: [0xbfe0ff, 1.0], coinEnv: 1.5,
  exposure: 1.05, bloom: { threshold: 0.9, strength: 0.28 },
  bg: ['#050708', '#050708', '#050708'], glassEnv: 0.3, glassEdge: 0xcfe0ea,
  archY: -2.2,

  build(gr, spec) {
    const m = dressedModel('metro');
    if (!m) return null;
    const room = new THREE.Group();
    room.scale.setScalar(spec.k);
    room.position.y = -0.02 + 0.02 * spec.k;
    const art = canvasTexture(1024, 768, paintArt);
    art.flipY = false; // the model counts from the top
    art.anisotropy = 8;
    room.add(
      bakedMesh(m.set),
      bakedMesh(m.lamps, { bright: 1.15 }),
      bakedMesh(m.tiles, { map: repeating(2.4, 512, 512, paintTiles) }),
      bakedMesh(m.cloth, { map: repeating(0.36, 128, 128, paintCloth) }),
      bakedMesh(m.art, { map: art, bright: 1.3 }),
      softShadow(spec),
    );
    gr.add(room);
    return null;
  },
};
