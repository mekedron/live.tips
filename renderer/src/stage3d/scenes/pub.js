/**
 * Irish pub — a mahogany bar with a brass rail. Behind the vessel is a dark niche
 * of the back bar; lit bottles, green tiles and the tap tower stand at its sides.
 *
 * The room is a model with its light baked in (models-src/pub.py), only the brass is
 * lit live, so that it shines. Grain, tiles, mirrors and the sign are drawn in code.
 */
import * as THREE from '../../vendor/three.module.min.js';
import { mulberry32 } from '../../shared/ui.js';
import { canvasTexture, bakedMesh, softShadow } from './lib.js';
import { dressedModel } from '../models.js';

const FIELD = 40; // the model's texture coordinates span this many units
const NAME = ['Fiddle', '& Jar']; // an invented house

function paintGrain(g, w, h) {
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

function paintTiles(g, w, h) {
  const cols = 4, rows = 2, tw = w / cols, th = h / rows;
  g.fillStyle = '#6f7a70';
  g.fillRect(0, 0, w, h);
  for (let y = 0; y < rows; y++) {
    for (let x = 0; x < cols; x++) {
      const v = 205 + ((x * 37 + y * 53) % 5) * 11;
      const px = x * tw, py = y * th, grad = g.createLinearGradient(px, py, px + tw * 0.3, py + th);
      grad.addColorStop(0, `rgb(${v},${v},${v})`);
      grad.addColorStop(1, `rgb(${v - 42},${v - 34},${v - 40})`);
      g.fillStyle = grad;
      g.fillRect(px + 2, py + 2, tw - 4, th - 4);
      g.fillStyle = 'rgba(255,255,255,0.55)'; // glaze
      g.fillRect(px + 5, py + 5, tw - 10, 3);
      g.fillRect(px + 5, py + 5, 3, th * 0.6);
      g.fillStyle = 'rgba(0,20,10,0.35)';
      g.fillRect(px + 4, py + th - 7, tw - 8, 3);
    }
  }
}

// a fiddle, drawn upright around the origin, 1 high
function fiddle(g, s) {
  g.save();
  g.scale(s, s);
  g.beginPath();
  g.moveTo(0, 0.02);
  g.bezierCurveTo(0.17, 0, 0.20, 0.13, 0.12, 0.20);
  g.bezierCurveTo(0.08, 0.25, 0.10, 0.29, 0.16, 0.33);
  g.bezierCurveTo(0.24, 0.42, 0.18, 0.52, 0, 0.51);
  g.bezierCurveTo(-0.18, 0.52, -0.24, 0.42, -0.16, 0.33);
  g.bezierCurveTo(-0.10, 0.29, -0.08, 0.25, -0.12, 0.20);
  g.bezierCurveTo(-0.20, 0.13, -0.17, 0, 0, 0.02);
  g.fill();
  g.fillRect(-0.025, -0.36, 0.05, 0.42);
  g.beginPath(); g.arc(0, -0.38, 0.042, 0, 7); g.fill();
  for (const y of [-0.33, -0.27]) g.fillRect(-0.075, y, 0.15, 0.022);
  g.restore();
}

function paintArt(g, w, h) {
  const pw = w / 2, ph = h / 2, serif = "Georgia, 'Times New Roman', serif";
  // the sign on the front of the bar
  g.fillStyle = '#123f31';
  g.fillRect(0, 0, pw, ph);
  g.strokeStyle = '#e4d5b0';
  g.lineWidth = 6; g.strokeRect(18, 18, pw - 36, ph - 36);
  g.lineWidth = 2; g.strokeRect(30, 30, pw - 60, ph - 60);
  g.fillStyle = '#efe2c0';
  g.textAlign = 'center';
  g.font = `italic 700 ${pw * 0.20}px ${serif}`;
  g.fillText(NAME[0], pw / 2, ph * 0.29);
  g.fillText(NAME[1], pw / 2, ph * 0.90);
  g.save(); g.translate(pw / 2, ph * 0.52); g.rotate(1.25); g.translate(0, -0.04 * pw); fiddle(g, pw * 0.52); g.restore();
  // two etched mirrors: dark glass with the warm room in it
  for (let i = 1; i < 3; i++) {
    g.save();
    g.beginPath(); g.rect((i % 2) * pw, Math.floor(i / 2) * ph, pw, ph); g.clip();
    g.translate((i % 2) * pw, Math.floor(i / 2) * ph);
    const grad = g.createLinearGradient(0, 0, pw, ph);
    grad.addColorStop(0, '#5a5a4c'); grad.addColorStop(0.42, '#8c7a58'); grad.addColorStop(0.5, '#b9a47c'); grad.addColorStop(0.58, '#75674c'); grad.addColorStop(1, '#3c4038');
    g.fillStyle = grad;
    g.fillRect(0, 0, pw, ph);
    g.strokeStyle = 'rgba(255,248,226,0.8)';
    g.lineWidth = 4;
    g.strokeRect(20, 20, pw - 40, ph - 40);
    g.fillStyle = 'rgba(255,248,226,0.9)';
    g.font = `italic 700 ${pw * 0.155}px ${serif}`;
    if (i === 1) {
      g.fillText(NAME.join(' '), pw / 2, ph * 0.40);
      g.font = `600 ${pw * 0.058}px ${serif}`;
      g.fillText('ALES  \u00b7  STOUTS  \u00b7  SONGS', pw / 2, ph * 0.60);
    } else {
      g.save(); g.translate(pw * 0.5, ph * 0.40); g.rotate(-0.5); fiddle(g, pw * 0.52); g.restore();
      g.font = `600 ${pw * 0.07}px ${serif}`;
      g.fillText('MUSIC  TONIGHT', pw / 2, ph * 0.86);
    }
    g.restore();
  }
}

function paintMat(g, w, h) {
  const c = w / 2;
  const disc = (r, col) => { g.fillStyle = col; g.beginPath(); g.arc(c, h / 2, r * c, 0, 7); g.fill(); };
  disc(0.99, '#b9a98a'); disc(0.96, '#1c5a45'); disc(0.80, '#d9ccac'); disc(0.77, '#1c5a45');
}

function repeating(along, across, w, h, paint) {
  const t = canvasTexture(w, h, paint);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(FIELD / along, FIELD / across);
  t.anisotropy = 8;
  return t;
}

// polished or glowing things: the baked colour stays, the lamps of the stage add the shine
function shiny(geo, glow, o) {
  const mat = new THREE.MeshStandardMaterial({ vertexColors: true, ...o });
  if (glow) {
    mat.onBeforeCompile = (sh) => {
      sh.fragmentShader = sh.fragmentShader.replace('#include <emissivemap_fragment>', `totalEmissiveRadiance += vColor.rgb * ${glow.toFixed(2)};`);
    };
    mat.customProgramCacheKey = () => `shiny${glow}`;
  }
  return new THREE.Mesh(geo, mat);
}

export default {
  key: 'pub', label: 'Irish pub',
  needs: ['pub'], fit: true, sides: true, film: true, orbit: 0.42,
  bar: true, // glasses are pushed along the counter
  dome: ['#1a0f08', '#4a2c16', '#8a5a2c', '#ffd89a'],
  hemi: [0xffe2bd, 0x2a1a10, 0.7],
  keyL: [0xffeccf, 3.0], rimL: [0xffc48a, 0.9], coinEnv: 1.5,
  exposure: 1.05, bloom: { threshold: 0.88, strength: 0.28 },
  bg: ['#0b0604', '#0b0604', '#0b0604'], glassEnv: 0.3, glassEdge: 0xd8e2e4,
  glow: 0xff9a5a, archY: -2.5,

  build(gr, spec) {
    const m = dressedModel('pub');
    if (!m) return null;
    const room = new THREE.Group();
    room.scale.setScalar(spec.k);
    room.position.y = -0.02 + 0.02 * spec.k;
    const art = canvasTexture(1024, 1024, paintArt);
    art.flipY = false; // the model counts from the top
    art.anisotropy = 8;
    const sign = bakedMesh(m.sign, { map: art, bright: 1.3 });
    gr.userData.whole = [sign]; // never cut at the lower edge
    room.add(
      sign,
      bakedMesh(m.set),
      bakedMesh(m.lamps, { bright: 1.05 }),
      bakedMesh(m.wood, { map: repeating(5.2, 1.3, 512, 256, paintGrain), bright: 1.85 }),
      bakedMesh(m.tiles, { map: repeating(1.6, 1.2, 256, 192, paintTiles), bright: 1.5 }),
      bakedMesh(m.art, { map: art, bright: 1.3 }),
      shiny(m.glass, 0.55, { color: 0x6a6a6a, roughness: 0.16, metalness: 0, envMapIntensity: 0.45 }),
      shiny(m.brass, 0, { roughness: 0.27, metalness: 0.9, envMapIntensity: 0.9 }),
    );
    if (spec.fillMode === 'liquid') {
      const mat = new THREE.Mesh(new THREE.CircleGeometry(0.86, 48), new THREE.MeshBasicMaterial({
        map: canvasTexture(256, 256, paintMat), toneMapped: false, color: new THREE.Color().setScalar(1.08),
      }));
      mat.rotation.x = -Math.PI / 2;
      mat.position.y = -0.012;
      room.add(mat);
    }
    gr.userData.shade = softShadow(spec);
    room.add(gr.userData.shade);
    gr.add(room);
    return null;
  },
};
