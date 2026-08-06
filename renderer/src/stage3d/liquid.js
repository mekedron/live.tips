/**
 * Liquid fill for drink vessels — the beer inside the glass.
 *
 * One static lathe of the vessel's inner profile; the fill level is a
 * SHADER CLIP (`discard` above uLiquidY injected via onBeforeCompile), so a
 * pour costs one uniform write per frame and stays exact on tapered
 * profiles — no geometry rebuilds, no scale distortion. A surface disc
 * rides the level, an OPAQUE foam head sits on top (opaque = it needs no
 * transparency sorting at all), and the bubbles are a fully shader-animated
 * Points cloud in buildDust's mold: per-particle seed, mod()-looped rise,
 * zero CPU per frame.
 *
 * Render order inside the glass: glass back (1) → liquid body (2) →
 * surface disc (3) → bubbles (4) → glass front (5).
 */
import * as THREE from '../vendor/three.module.min.js';
import { mulberry32 } from '../shared/ui.js';
import { canvasTexture } from './tex.js';

function paintFoam(color, pore) {
  return (g, w, h) => {
    const r = mulberry32(400 + Math.round(pore * 10));
    const c = new THREE.Color(color);
    g.fillStyle = `rgb(${(c.r * 255) | 0},${(c.g * 255) | 0},${(c.b * 255) | 0})`;
    g.fillRect(0, 0, w, h);
    // pores: small darker speckles, a few brighter glints — creamier heads
    // (higher pore) get finer, denser speckling
    const n = Math.round(260 * pore);
    for (let i = 0; i < n; i++) {
      const x = r() * w, y = r() * h, cr = (0.6 + r() * 1.6) / Math.sqrt(pore);
      g.fillStyle = r() < 0.75
        ? `rgba(120,95,60,${0.08 + r() * 0.1})`
        : `rgba(255,255,255,${0.1 + r() * 0.12})`;
      g.beginPath(); g.arc(x, y, cr, 0, 7); g.fill();
    }
  };
}

export function createLiquid(spec, drink, glassEnv, { reduced = false, foamGeo = null, foamH = 0 } = {}) {
  const group = new THREE.Group();
  const y0 = spec.fillBottom;
  const y1 = spec.fillTop;
  const uni = {
    uLiquidY: { value: y0 },
    uDeep: { value: new THREE.Color(drink.body.deep) },
    uTop: { value: new THREE.Color(drink.body.top) },
    uBandY0: { value: y0 },
    uBandY1: { value: y1 },
    uGlow: { value: drink.body.glow },
  };

  // ---- body: inner-profile lathe, clipped at uLiquidY in the fragment stage.
  // Always the lathe, even when the export ships a liquid volume: the
  // sampled profile IS that volume's shape (applyModelProfile), and a dense
  // lathe stays perfectly round where a low-poly export shows its polygon
  // hem the moment the fill sits in the base fillet.
  const pts = [new THREE.Vector2(0.001, Math.max(0.015, y0 - 0.01))];
  for (let i = 0; i <= 48; i++) {
    const y = y0 + (y1 - y0) * (i / 48);
    pts.push(new THREE.Vector2(Math.max(0.005, spec.rIn(y) - 0.008), y));
  }
  pts.push(new THREE.Vector2(0.001, y1));
  const bodyMat = new THREE.MeshStandardMaterial({
    color: 0xffffff, // replaced by the height gradient in the shader
    transparent: true, opacity: drink.body.opacity,
    // matte + barely reflective: a liquid reads through its own color, and
    // under the stage key light a smooth surface washes out to white
    roughness: 0.55, metalness: 0,
    depthWrite: false, envMapIntensity: 0.1 * glassEnv,
  });
  bodyMat.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, uni);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying float vWy;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvWy = position.y;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>',
        '#include <common>\nvarying float vWy;\nuniform float uLiquidY;' +
        '\nuniform vec3 uDeep;\nuniform vec3 uTop;\nuniform float uBandY0;\nuniform float uBandY1;' +
        '\nuniform float uGlow;')
      .replace('#include <color_fragment>',
        '#include <color_fragment>\nif (vWy > uLiquidY) discard;' +
        '\nvec3 liquidTint = mix(uDeep, uTop, smoothstep(uBandY0, uBandY1, vWy));' +
        '\ndiffuseColor.rgb *= liquidTint;')
      // the backlit-beer glow: the color must carry even where the lights
      // don't reach, or the pour reads as murky water
      .replace('#include <emissivemap_fragment>',
        '#include <emissivemap_fragment>\ntotalEmissiveRadiance += liquidTint * uGlow;');
  };
  bodyMat.customProgramCacheKey = () => 'liquid-body';
  const body = new THREE.Mesh(new THREE.LatheGeometry(pts, 64), bodyMat);
  body.renderOrder = 2;
  group.add(body);

  // ---- surface: a flat disc riding the level (one transform per frame)
  const surfMat = new THREE.MeshStandardMaterial({
    color: new THREE.Color(drink.body.top).lerp(new THREE.Color(0xffffff), 0.06),
    transparent: true, opacity: Math.min(0.97, drink.body.opacity + 0.02),
    roughness: 0.3, metalness: 0,
    depthWrite: false, envMapIntensity: 0.25 * glassEnv,
    emissive: new THREE.Color(drink.body.top), emissiveIntensity: 0.12,
  });
  const surface = new THREE.Mesh(new THREE.CircleGeometry(1, 48), surfMat);
  surface.rotation.x = -Math.PI / 2;
  surface.renderOrder = 3;
  group.add(surface);

  // ---- foam head — OPAQUE, so it lives in the depth pass and never sorts.
  // With a modeled full-pour volume (the export's rounded "crown"), the head
  // IS that mesh: everything below the head band is discarded in the shader
  // and the crown rides the fill level, squeezed to the wall radius there.
  // The exporter sized the crown — a measured foamH is honored verbatim;
  // the drink's `depth` then stretches the visible band downward (Guinness).
  // Without a model, a procedural rounded lathe stands in.
  const fh = foamH > 0.02 ? foamH : Math.max(0.06, spec.topY * drink.foam.h);
  let foam, foamCut = null, foamFit = null, crownTop = 0, crownR = 1, rimR = 1;
  if (foamGeo) {
    foamGeo.computeBoundingBox();
    crownTop = foamGeo.boundingBox.max.y;
    crownR = Math.max(0.02, spec.rIn(Math.min(y1, crownTop - fh)));
    rimR = Math.max(0.02, spec.rIn(Math.min(y1, crownTop)));
    foamCut = { value: crownTop - fh };
    // The crown was modeled against the RIM, where a tulip wall leans in.
    // Re-seated mid-glass the wall leans the other way, so a single squeeze
    // leaves the head narrowing while the glass widens — a cake. The fix is
    // a height-blended squeeze: band bottom fits the wall at the fill line,
    // band top fits the wall where the head tops out. One smooth mix in the
    // vertex stage — nothing per-height to stripe on.
    foamFit = { s0: { value: 1 }, s1: { value: 1 }, band: { value: fh } };
    const mat = new THREE.MeshStandardMaterial({
      color: drink.foam.color, roughness: 0.92, metalness: 0,
      envMapIntensity: 0.25 * glassEnv,
    });
    mat.onBeforeCompile = (shader) => {
      shader.uniforms.uFoamCut = foamCut;
      shader.uniforms.uFoamS0 = foamFit.s0;
      shader.uniforms.uFoamS1 = foamFit.s1;
      shader.uniforms.uFoamBand = foamFit.band;
      shader.vertexShader = shader.vertexShader
        .replace('#include <common>', '#include <common>\nvarying vec3 vLp;' +
          '\nuniform float uFoamCut;\nuniform float uFoamS0;\nuniform float uFoamS1;\nuniform float uFoamBand;')
        .replace('#include <begin_vertex>', '#include <begin_vertex>\nvLp = position;' +
          '\nfloat foamK = mix(uFoamS0, uFoamS1, clamp((position.y - uFoamCut) / max(0.001, uFoamBand), 0.0, 1.0));' +
          '\ntransformed.x *= foamK; transformed.z *= foamK;');
      shader.fragmentShader = shader.fragmentShader
        .replace('#include <common>',
          '#include <common>\nvarying vec3 vLp;\nuniform float uFoamCut;')
        .replace('#include <color_fragment>',
          '#include <color_fragment>\nif (vLp.y < uFoamCut) discard;' +
          // position-hash speckle — the mesh ships no UVs, so pores are procedural
          '\nfloat foamN = fract(sin(dot(floor(vLp.xz * 160.0) + floor(vLp.y * 160.0), vec2(12.9898, 78.233))) * 43758.5453);' +
          '\ndiffuseColor.rgb *= 0.93 + 0.11 * foamN;');
    };
    mat.customProgramCacheKey = () => 'liquid-foam-cut';
    foam = new THREE.Mesh(foamGeo, mat);
  } else {
    const fpts = [];
    const F = (r, y) => fpts.push(new THREE.Vector2(Math.max(0.001, r), y));
    F(0.96, 0); F(1.005, fh * 0.3); F(0.985, fh * 0.62);
    F(0.82, fh * 0.86); F(0.5, fh * 0.975); F(0.001, fh);
    const foamTex = canvasTexture(128, 128, paintFoam(drink.foam.color, drink.foam.pore));
    foamTex.wrapS = foamTex.wrapT = THREE.RepeatWrapping;
    foamTex.repeat.set(8, 3); // fine speckle — big repeats smear on the skirt
    foam = new THREE.Mesh(new THREE.LatheGeometry(fpts, 40), new THREE.MeshStandardMaterial({
      color: drink.foam.color, roughness: 0.92, metalness: 0,
      map: foamTex, bumpMap: foamTex, bumpScale: 0.9,
      envMapIntensity: 0.25 * glassEnv,
    }));
  }
  foam.visible = false;
  group.add(foam);

  // ---- bubbles: shader-looped risers bounded by the analytic liquid cone
  let bubbles = null, bubbleMat = null;
  if (!reduced && drink.bubbles.n > 0) {
    const N = drink.bubbles.n;
    const rng = mulberry32(700 + N);
    const pos = new Float32Array(N * 3); // unused by the shader, three needs it
    const seed = new Float32Array(N);
    const rad = new Float32Array(N);
    const theta = new Float32Array(N);
    const size = new Float32Array(N);
    const [s0, s1] = drink.bubbles.size;
    for (let i = 0; i < N; i++) {
      seed[i] = rng();
      rad[i] = Math.sqrt(rng()); // area-uniform across the disc
      theta[i] = rng() * Math.PI * 2;
      size[i] = s0 + rng() * (s1 - s0);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aSeed', new THREE.BufferAttribute(seed, 1));
    geo.setAttribute('aRad', new THREE.BufferAttribute(rad, 1));
    geo.setAttribute('aTheta', new THREE.BufferAttribute(theta, 1));
    geo.setAttribute('aSize', new THREE.BufferAttribute(size, 1));
    const foamCol = new THREE.Color(drink.foam.color);
    bubbleMat = new THREE.ShaderMaterial({
      transparent: true,
      depthWrite: false,
      blending: THREE.AdditiveBlending,
      uniforms: {
        uTime: { value: 0 },
        uScale: { value: 600 },
        uLiquidY: uni.uLiquidY,
        uExcite: { value: 0 },
        uCone: { value: new THREE.Vector4(spec.liquidCone.y0, spec.liquidCone.y1, spec.liquidCone.r0, spec.liquidCone.r1) },
        uSpeed: { value: new THREE.Vector2(drink.bubbles.speed[0], drink.bubbles.speed[1]) },
        uAlpha: { value: drink.bubbles.alpha },
        uColor: { value: new THREE.Vector3(foamCol.r * 1.1, foamCol.g * 1.05, foamCol.b) },
      },
      vertexShader: `
        attribute float aSeed; attribute float aRad; attribute float aTheta; attribute float aSize;
        uniform float uTime; uniform float uScale; uniform float uLiquidY; uniform float uExcite;
        uniform vec4 uCone; uniform vec2 uSpeed; uniform float uAlpha;
        varying float vA;
        void main() {
          float span = max(0.03, uLiquidY - uCone.x);
          float rate = mix(uSpeed.x, uSpeed.y, aSeed) * (1.0 + 1.8 * uExcite);
          float y = uCone.x + mod(aSeed * 9.7 * span + uTime * rate, span);
          float k = clamp((y - uCone.x) / max(0.001, uCone.y - uCone.x), 0.0, 1.0);
          float r = aRad * max(0.0, mix(uCone.z, uCone.w, k) - 0.025);
          float th = aTheta + sin(uTime * (0.5 + aSeed * 0.7) + aSeed * 40.0) * 0.14;
          vec3 p = vec3(cos(th) * r, y, sin(th) * r);
          float fadeIn = smoothstep(uCone.x, uCone.x + 0.05, y);
          float pop = 1.0 - smoothstep(uLiquidY - 0.045, uLiquidY - 0.006, y);
          vA = uAlpha * (0.5 + 0.5 * aSeed) * fadeIn * pop * (1.0 + 0.9 * uExcite);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = aSize * (1.0 + 0.22 * k) * uScale / max(0.1, -mv.z);
          gl_Position = projectionMatrix * mv;
        }`,
      fragmentShader: `
        varying float vA; uniform vec3 uColor;
        void main() {
          vec2 q = gl_PointCoord * 2.0 - 1.0;
          float r = length(q);
          if (r > 1.0) discard;
          float rim = smoothstep(0.4, 0.92, r) * (1.0 - smoothstep(0.92, 1.0, r));
          float core = (1.0 - r) * 0.22;
          gl_FragColor = vec4(uColor, vA * (rim * 0.85 + core));
        }`,
    });
    bubbles = new THREE.Points(geo, bubbleMat);
    bubbles.frustumCulled = false;
    bubbles.renderOrder = 4;
    group.add(bubbles);
  }

  let excite = 0;
  let surge = 0;
  let levelY = y0;
  let levelPct = 0;

  function place() {
    const r = Math.max(0.01, spec.rIn(levelY) - 0.008);
    // Under a DEEP head (a stout) the liquid's visible top sits at the cream
    // band's bottom — the body must not exist inside the band, or it pokes
    // through wherever the squeezed crown drifts a millimetre off the wall.
    const bandDrop = foamCut ? fh * ((drink.foam.depth || 1) - 1) : 0;
    const liquidTop = Math.max(y0 + 0.005, levelY - bandDrop);
    uni.uLiquidY.value = liquidTop;
    surface.position.y = liquidTop + 0.004;
    surface.scale.setScalar(Math.max(0.01, spec.rIn(liquidTop) - 0.008));
    // a young pour wears a thin head — full height only past ~a third; a
    // pour's surge swells it a little beyond
    const grown = Math.min(1, 0.3 + levelPct / 30) * (1 + 0.22 * surge);
    if (foamCut) {
      // the modeled crown slides down to the fill line, its base sunk into
      // the liquid so the seam hides under the surface; the cut runs `depth`
      // head-heights below (a Guinness band). The squeeze is height-blended
      // (see foamFit above) so the head follows the LOCAL wall slope at any
      // fill instead of keeping the rim's inward lean.
      const above = fh * grown;
      const cutDrop = fh * ((drink.foam.depth || 1) - 1);
      foam.position.y = levelY + above - crownTop;
      const rT = Math.max(0.01, spec.rIn(Math.min(y1, levelY + above)) - 0.002);
      foamFit.s0.value = (r + 0.006) / crownR;
      foamFit.s1.value = (rT + 0.006) / rimR;
      foamFit.band.value = above + cutDrop + 0.008;
      // just enough overlap to close the seam — any more and the skirt
      // reads as foam dipping into the beer
      foamCut.value = crownTop - above - cutDrop - 0.008;
    } else {
      foam.position.y = levelY;
      foam.scale.set(r + 0.002, grown, r + 0.002);
    }
    foam.visible = levelPct > 2;
  }

  return {
    group,
    /** Fill in internal pct [0,100]; height derives from the volume map. */
    setLevel(pct) {
      levelPct = pct;
      levelY = spec.levelFromPct(pct);
      place();
    },
    /** A pour is running: livelier bubbles, swollen foam. */
    setExcite(k) {
      excite = Math.max(excite, k);
      surge = Math.max(surge, k);
      if (bubbleMat) bubbleMat.uniforms.uExcite.value = excite;
      place();
    },
    update(dt, time) {
      if (bubbleMat) {
        bubbleMat.uniforms.uTime.value = time;
        if (excite > 0) {
          excite = Math.max(0, excite - dt / 1.4);
          bubbleMat.uniforms.uExcite.value = excite;
        }
      }
      if (surge > 0) {
        surge = Math.max(0, surge - dt / drink.foam.settleT);
        place(); // re-derives the surge-swollen head
      }
    },
    /** The shared uScale hookup — joins the resize() uniform list. */
    get pointMaterials() {
      return bubbleMat ? [bubbleMat] : [];
    },
  };
}
