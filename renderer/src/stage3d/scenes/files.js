/**
 * Brings a scene or a vessel in when it is chosen.
 *
 * Each file is a script beside stage.js, `scene-<name>.js` or `vessel-<name>.js`. A
 * script tag works everywhere the stage runs: in the app (file:// allows no fetch), in
 * the web app and on the website. The file calls __stageScene with its name, its version
 * and a function that makes the scene, or the vessel with its model. A scene file goes by
 * its name alone, a vessel file by `vessel-<name>`.
 *
 * stage.js knows the version of every file it was built with. It asks for exactly
 * that one (?v=) and takes no other, so files of two builds never run together, whatever
 * a browser kept.
 *
 * The web app keeps the files of the chosen look, so that a set can start without a
 * connection. It then opens the page from a copy too, whose address says nothing about
 * the server. So it tells in `__stageFiles` where the files are (`from`) and which ones it
 * has (`kept`: file name → address of the copy). It checked their versions.
 */
import VERSIONS from 'scene-versions'; // { file: version }, made by build.mjs
import { BUILT_IN, SCENE_FILES } from './index.js';
import { VESSEL_FILES } from '../vessel-files/index.js';
import { CONTAINERS } from '../vessels.js';
import { addModels } from '../models.js';
import { kit } from './kit.js';

const APP = (() => {
  try {
    return (window.parent !== window && window.parent.__stageFiles) || null;
  } catch { return null; } // a page of another site shows the stage
})();
const HERE = APP ? APP.from : ((document.currentScript && document.currentScript.src) || '').replace(/[^/]*$/, '');
const RETRY = [5, 15, 30, 60];   // seconds until the next try; the last one repeats
const HANGS = 30000;             // a request without an answer counts as failed

const OUTDATED = 4;              // so many files of another build, then no more requests

const given = new Map();         // file → function(kit) that makes its content
const asked = new Map();         // file → Promise<boolean> while a request runs
const tries = new Map();         // file → failed requests so far
const outdated = new Map();      // file → how often it came from another build
const refused = new Set();       // addresses of copies that did not fit

window.__stageScene = (file, version, make) => {
  if (VERSIONS[file] === version) given.set(file, make);
  else outdated.set(file, (outdated.get(file) || 0) + 1);
};
// The server has another build than this open stage. Its file will not fit later either.
const hopeless = (file) => !given.has(file) && outdated.get(file) >= OUTDATED;

function loadFile(file) {
  if (given.has(file)) return Promise.resolve(true);
  if (asked.has(file)) return asked.get(file);
  const p = new Promise((resolve) => {
    const el = document.createElement('script'), n = tries.get(file) || 0;
    const name = `${file.startsWith('vessel-') ? file : `scene-${file}`}.js`;
    let copy = APP && APP.kept[name], timer = 0;
    if (refused.has(copy)) copy = null;
    const end = () => {
      clearTimeout(timer);
      asked.delete(file);
      el.remove();
      if (!given.has(file)) {
        tries.set(file, n + 1);
        if (copy) refused.add(copy);
      }
      resolve(given.has(file));
    };
    el.onload = el.onerror = end;
    timer = setTimeout(end, HANGS);
    // a browser may have kept a broken answer, so another try has another address
    el.src = copy || `${HERE}${name}?v=${VERSIONS[file]}${n ? `&try=${n}` : ''}`;
    document.head.append(el);
  });
  asked.set(file, p);
  return p;
}

/**
 * One kind of things that come in files. Each kind has a wish of its own, so a vessel and
 * a scene that are chosen together do not cancel each other.
 * files: name → the files it needs, the last one makes it. builtIn: what needs no file.
 */
function store(files, builtIn = []) {
  const made = new Map(builtIn);
  const knows = (key) => made.has(key) || Object.prototype.hasOwnProperty.call(files, key);

  /** The thing, or null while one of its files is missing. */
  function now(key) {
    if (made.has(key)) return made.get(key);
    if (!knows(key) || !files[key].every((f) => given.has(f))) return null;
    let thing = null;
    try {
      for (const f of files[key]) {
        thing = given.get(f)(kit);
        addModels(thing.models);
      }
    } catch (e) {
      console.warn(`'${key}': broken`, e);
      return null;
    }
    made.set(key, thing);
    return thing;
  }

  /** Asks once for everything it needs. Resolves with the thing or null. */
  function load(key) {
    if (!knows(key) || made.has(key)) return Promise.resolve(now(key));
    return Promise.all(files[key].map(loadFile)).then(() => now(key));
  }

  let wish = 0, again = null;
  /**
   * Calls show(thing) once it is here: at once when it already is, else as often as
   * needed until it is, or until another one is wanted. The last wish wins. `failed` is
   * called after the first try without success. When the server has only files of another
   * build, it stops after a few tries, until something is wanted again.
   */
  function want(key, show, failed) {
    const mine = ++wish;
    again = null;
    const here = now(key);
    if (here) { show(here); return; }
    if (!knows(key)) return;
    if (files[key].some(hopeless)) files[key].forEach((f) => outdated.delete(f)); // chosen again: a few more
    let n = 0, timer = 0;
    const attempt = () => {
      clearTimeout(timer);
      again = null;
      load(key).then((thing) => {
        if (mine !== wish) return;
        if (thing) { show(thing); return; }
        if (!n && failed) failed();
        if (files[key].some(hopeless)) return;
        timer = setTimeout(() => { if (mine === wish) attempt(); }, RETRY[Math.min(n++, RETRY.length - 1)] * 1000);
        again = attempt;
      });
    };
    attempt();
  }
  addEventListener('online', () => { if (again) again(); });

  return { knows, now, load, want };
}

export const scenes = store(SCENE_FILES, [[BUILT_IN.key, BUILT_IN]]);
export const vessels = store(VESSEL_FILES, CONTAINERS.filter((c) => !VESSEL_FILES[c.key]).map((c) => [c.key, c]));

/**
 * In the web app an artist can lose the connection and still pick any scene or vessel. So once the
 * stage has run for a while there, it fetches the other files too, one after the other.
 * The app on a phone has them all on the device, and the website shows a demo whose
 * visitors should not pay for what they never chose. Only the web app serves the
 * stage from Flutter's folder assets/stage/.
 */
export function keepFiles(wait = 20000, pause = 1000) {
  if (!APP && (!/^http/.test(location.protocol) || !/\/assets\/stage\/[^/]*$/.test(location.pathname))) return;
  const files = Object.keys(VERSIONS);
  const next = () => {
    const f = files.find((k) => !given.has(k) && !hopeless(k));
    if (!f) return;
    loadFile(f).then((ok) => {
      if (!ok) files.push(files.splice(files.indexOf(f), 1)[0]); // the others first
      setTimeout(next, ok ? pause : RETRY[RETRY.length - 1] * 1000);
    });
  };
  setTimeout(next, wait);
}
