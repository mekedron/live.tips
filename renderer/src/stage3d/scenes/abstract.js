/**
 * Abstract glow — nothing but a floating table with an edge of light in the colour of the
 * theme. Behind the vessel it stays dark; thin arcs of light stand only at the sides.
 * The one set that follows the theme: the stage builds it again when the theme changes.
 */
import * as THREE from '../../vendor/three.module.min.js';
import { canvasTexture, softShadow } from './lib.js';

const HALF = 3.3, BACK = -1.45, FRONT = 1.2, ROUND = 1.05, THICK = 0.2;

// the table from above
function outline(grow = 0) {
  const x = HALF + grow, z0 = BACK - grow, z1 = FRONT + grow, r = ROUND + grow, s = new THREE.Shape();
  s.moveTo(-x + r, -z1);
  s.lineTo(x - r, -z1); s.absarc(x - r, -z1 + r, r, -Math.PI / 2, 0);
  s.lineTo(x, -z0 - r); s.absarc(x - r, -z0 - r, r, 0, Math.PI / 2);
  s.lineTo(-x + r, -z0); s.absarc(-x + r, -z0 - r, r, Math.PI / 2, Math.PI);
  s.lineTo(-x, -z1 + r); s.absarc(-x + r, -z1 + r, r, Math.PI, Math.PI * 1.5);
  return s;
}

export default {
  key: 'abstract', label: 'Abstract glow',
  orbit: 0.42, themed: true,
  dome: ['#1c1a24', '#3a3846', '#7c766c', '#ffe6c0'],
  hemi: [0xe2e2ff, 0x1e1830, 0.65],
  keyL: [0xfff1e0, 3.0], rimL: [0xa9c0ff, 1.0], coinEnv: 1.4,
  exposure: 1.05, bloom: { threshold: 0.88, strength: 0.28 },
  bg: 'theme', glassEnv: 0.3, glassEdge: 0xdbe4f2,

  build(gr, spec, theme) {
    const accent = new THREE.Color(theme.accent), second = new THREE.Color(theme.accent2);
    const rgba = (c, a) => `rgba(${c.getStyle().match(/\d+/g).slice(0, 3)},${a})`;
    const plain = (o) => new THREE.MeshBasicMaterial({ toneMapped: false, ...o });
    const light = (o) => plain({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, ...o });
    const set = new THREE.Group();
    set.scale.setScalar(spec.k);
    set.position.y = -0.02 + 0.02 * spec.k;
    const add = (geo, mat, y = 0, flat = false) => {
      const m = new THREE.Mesh(geo, mat);
      if (flat) m.rotation.x = -Math.PI / 2;
      m.position.y = y;
      set.add(m);
      return m;
    };

    // the top: dark, with the light of the edge fading inwards
    const top = new THREE.ShapeGeometry(outline(), 14), p = top.attributes.position, uv = top.attributes.uv;
    for (let i = 0; i < p.count; i++) uv.setXY(i, (p.getX(i) + HALF) / (2 * HALF), (p.getY(i) + FRONT) / (FRONT - BACK));
    add(top, plain({ map: canvasTexture(512, 208, (g, w, h) => {
      g.fillStyle = '#0d0d16';
      g.fillRect(0, 0, w, h);
      const k = w / (2 * HALF), r = ROUND * k;
      g.beginPath(); g.roundRect(0, 0, w, h, r); g.clip();
      for (let i = 0; i < 26; i++) {
        g.strokeStyle = rgba(accent, 0.011);
        g.lineWidth = 2 + i * 3.2;
        g.beginPath(); g.roundRect(0, 0, w, h, r); g.stroke();
      }
    }) }), -0.02, true);

    // the side, darker towards the bottom, and the edge of light around the top
    const pts = outline().getPoints(14), n = pts.length, pos = [], col = [], idx = [];
    const up = accent.clone().multiplyScalar(0.10).add(new THREE.Color('#0e0e18')), low = new THREE.Color('#050509');
    pts.forEach((q, i) => {
      pos.push(q.x, -0.02, -q.y, q.x * 0.985, -0.02 - THICK, -q.y * 0.97);
      col.push(up.r, up.g, up.b, low.r, low.g, low.b);
      if (i < n - 1) idx.push(i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2);
    });
    const side = new THREE.BufferGeometry();
    side.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    side.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    side.setIndex(idx);
    add(side, plain({ vertexColors: true, side: THREE.DoubleSide }));
    const rim = new THREE.CatmullRomCurve3(pts.slice(0, -1).map((q) => new THREE.Vector3(q.x, -0.045, -q.y)), true, 'catmullrom', 0.1);
    add(new THREE.TubeGeometry(rim, 150, 0.024, 6, true), plain({ color: accent }));

    // the light that falls from the edge into the dark below
    add(new THREE.PlaneGeometry(11, 6.4), light({ map: canvasTexture(256, 128, (g, w, h) => {
      g.fillStyle = '#000';
      g.fillRect(0, 0, w, h);
      g.setTransform(1, 0, 0, h / w, 0, 0);
      const c = g.createRadialGradient(w / 2, w / 2, 0, w / 2, w / 2, w / 2);
      c.addColorStop(0, rgba(accent, 0.20)); c.addColorStop(0.45, rgba(accent, 0.11)); c.addColorStop(1, rgba(accent, 0));
      g.fillStyle = c;
      g.fillRect(0, 0, w, w);
    }) }), -1.5, true);

    // arcs of light at the sides, open at the top and at the bottom
    const arc = (r, width, c, bright, reach) => {
      const seg = 40, P = [], C = [], I = [];
      for (const s of [-1, 1]) {
        const at = P.length / 3;
        for (let i = 0; i <= seg; i++) {
          const a = -0.5 + (i / seg) * (reach + 0.5), f = Math.sin((i / seg) * Math.PI) ** 1.5 * bright;
          for (const q of [-1, 0, 1]) {
            P.push(s * Math.cos(a) * (r + q * width), 1.1 + Math.sin(a) * (r + q * width), -3.2);
            const v = q ? 0 : f;
            C.push(c.r * v, c.g * v, c.b * v);
          }
          if (i < seg) for (const q of [0, 1]) { const b = at + i * 3 + q; I.push(b, b + 1, b + 3, b + 1, b + 4, b + 3); }
        }
      }
      const geo = new THREE.BufferGeometry();
      geo.setAttribute('position', new THREE.Float32BufferAttribute(P, 3));
      geo.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
      geo.setIndex(I);
      return add(geo, light({ vertexColors: true, side: THREE.DoubleSide }));
    };
    // on a narrow screen only short pieces of them would be left at the edges
    gr.userData.wide = [
      arc(3.5, 0.03, accent, 0.55, 0.85), arc(3.5, 0.42, accent, 0.09, 0.85),
      arc(4.5, 0.025, second, 0.34, 0.75), arc(5.6, 0.02, accent, 0.2, 0.65),
    ];
    set.add(softShadow(spec));
    gr.add(set);
    return null;
  },
};
