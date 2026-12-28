/**
 * Brings a scene in when it is chosen.
 *
 * Each scene file is a script beside stage.js, `scene-<name>.js`. A script tag works
 * everywhere the stage runs: in the app (file:// allows no fetch), in the web app and on
 * the website. The file calls __stageScene with its name, its version and a function
 * that makes the scene.
 *
 * stage.js knows the version of every scene file it was built with. It asks for exactly
 * that one (?v=) and takes no other, so files of two builds never run together, whatever
 * a browser kept.
 */
import VERSIONS from 'scene-versions'; // { file: version }, made by build.mjs
import { BUILT_IN, SCENE_FILES } from './index.js';
import { addModels } from '../models.js';
import { kit } from './kit.js';

const HERE = ((document.currentScript && document.currentScript.src) || '').replace(/[^/]*$/, '');
const RETRY = [5, 15, 30, 60];   // seconds until the next try; the last one repeats
const HANGS = 30000;             // a request without an answer counts as failed

const OUTDATED = 4;              // so many files of another build, then no more requests

const given = new Map();         // file → function(kit) that makes its content
const asked = new Map();         // file → Promise<boolean> while a request runs
const tries = new Map();         // file → failed requests so far
const outdated = new Map();      // file → how often it came from another build
const made = new Map([[BUILT_IN.key, BUILT_IN]]);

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
    let timer = 0;
    const end = () => {
      clearTimeout(timer);
      asked.delete(file);
      el.remove();
      if (!given.has(file)) tries.set(file, n + 1);
      resolve(given.has(file));
    };
    el.onload = el.onerror = end;
    timer = setTimeout(end, HANGS);
    // a browser may have kept a broken answer, so another try has another address
    el.src = `${HERE}scene-${file}.js?v=${VERSIONS[file]}${n ? `&try=${n}` : ''}`;
    document.head.append(el);
  });
  asked.set(file, p);
  return p;
}

export const knowsScene = (key) => key === BUILT_IN.key || Object.prototype.hasOwnProperty.call(SCENE_FILES, key);

/** The scene, or null while one of its files is missing. */
export function sceneNow(key) {
  if (made.has(key)) return made.get(key);
  if (!knowsScene(key) || !SCENE_FILES[key].every((f) => given.has(f))) return null;
  let scene = null;
  try {
    for (const f of SCENE_FILES[key]) {
      scene = given.get(f)(kit);
      addModels(scene.models);
    }
  } catch (e) {
    console.warn(`scene '${key}': broken`, e);
    return null;
  }
  made.set(key, scene);
  return scene;
}

/** Asks once for everything a scene needs. Resolves with the scene or null. */
export function loadScene(key) {
  if (!knowsScene(key) || made.has(key)) return Promise.resolve(sceneNow(key));
  return Promise.all(SCENE_FILES[key].map(loadFile)).then(() => sceneNow(key));
}

let wish = 0, again = null;
/**
 * Calls show(scene) once the scene is here: at once when it already is, else as often as
 * needed until it is, or until another one is wanted. The last wish wins. `failed` is
 * called after the first try without success. When the server has only files of another
 * build, it stops after a few tries, until a scene is wanted again.
 */
export function wantScene(key, show, failed) {
  const mine = ++wish;
  again = null;
  const now = sceneNow(key);
  if (now) { show(now); return; }
  if (knowsScene(key)) SCENE_FILES[key].forEach((f) => outdated.delete(f));
  let n = 0, timer = 0;
  const attempt = () => {
    clearTimeout(timer);
    again = null;
    loadScene(key).then((scene) => {
      if (mine !== wish) return;
      if (scene) { show(scene); return; }
      if (!n && failed) failed();
      if (knowsScene(key) && SCENE_FILES[key].some(hopeless)) return;
      timer = setTimeout(() => { if (mine === wish) attempt(); }, RETRY[Math.min(n++, RETRY.length - 1)] * 1000);
      again = attempt;
    });
  };
  attempt();
}
addEventListener('online', () => { if (again) again(); });

/**
 * In the web app an artist can lose the connection and still pick any scene. So once the
 * stage has run for a while there, it fetches the other files too, one after the other.
 * The app on a phone has them all on the device, and the website shows a demo whose
 * visitors should not pay for scenes they never chose. Only the web app serves the
 * stage from Flutter's folder assets/stage/.
 */
export function keepScenes(wait = 20000, pause = 1000) {
  if (!/^http/.test(location.protocol) || !/\/assets\/stage\/[^/]*$/.test(location.pathname)) return;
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
