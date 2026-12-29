/**
 * Measuring helper for dev.html and for budgets. Not part of the stage.
 * Load it BEFORE stage.js. Then:
 *   await __sample(2500)  -> { fps, jsMsAvg, jsMsP95, gapP95, gapMax, calls, tris }
 *   __m.live              -> live graphics objects { tex, buf, fb, prog }
 */
(() => {
  const S = window.__m = { frames: [], calls: 0, tris: 0, perFrame: [], on: false, live: { tex: 0, buf: 0, fb: 0, prog: 0 } };
  const raf = window.requestAnimationFrame.bind(window);
  window.requestAnimationFrame = (cb) => raf((t) => {
    const c0 = S.calls, t0 = S.tris, a = performance.now();
    cb(t);
    const d = performance.now() - a;
    if (S.on && S.calls > c0) { S.frames.push([a, d]); S.perFrame.push([S.calls - c0, S.tris - t0]); }
  });
  const P = WebGL2RenderingContext.prototype;
  const wrap = (name, f) => { const o = P[name]; P[name] = function (...a) { S.calls++; S.tris += f(a); return o.apply(this, a); }; };
  wrap('drawElements', a => a[1] / 3);
  wrap('drawArrays', a => a[0] === 4 ? a[2] / 3 : 0);
  wrap('drawElementsInstanced', a => a[1] / 3 * a[4]);
  wrap('drawArraysInstanced', a => a[0] === 4 ? a[2] / 3 * a[3] : 0);
  for (const [k, c, d] of [['tex', 'createTexture', 'deleteTexture'], ['buf', 'createBuffer', 'deleteBuffer'], ['fb', 'createFramebuffer', 'deleteFramebuffer'], ['prog', 'createProgram', 'deleteProgram']]) {
    const oc = P[c], od = P[d];
    P[c] = function (...a) { S.live[k]++; return oc.apply(this, a); };
    P[d] = function (...a) { if (a[0]) S.live[k]--; return od.apply(this, a); };
  }
  window.__sample = (ms) => new Promise((res) => {
    S.frames = []; S.perFrame = []; S.on = true;
    setTimeout(() => {
      S.on = false;
      const f = S.frames; if (f.length < 2) return res({ frames: f.length });
      const span = f[f.length - 1][0] - f[0][0];
      const ds = f.map(x => x[1]).sort((x, y) => x - y);
      const gaps = []; for (let i = 1; i < f.length; i++) gaps.push(f[i][0] - f[i - 1][0]); gaps.sort((x, y) => x - y);
      const pf = S.perFrame;
      res({
        fps: +((f.length - 1) / span * 1000).toFixed(1),
        jsMsAvg: +(ds.reduce((x, y) => x + y, 0) / ds.length).toFixed(2),
        jsMsP95: +ds[Math.floor(ds.length * 0.95)].toFixed(2),
        gapP95: +gaps[Math.floor(gaps.length * 0.95)].toFixed(1),
        gapMax: +gaps[gaps.length - 1].toFixed(1),
        calls: Math.round(pf.reduce((x, y) => x + y[0], 0) / pf.length),
        tris: Math.round(pf.reduce((x, y) => x + y[1], 0) / pf.length),
      });
    }, ms);
  });
})();
