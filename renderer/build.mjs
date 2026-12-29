/**
 * Builds the stage library into the Flutter app's assets, app/assets/stage/:
 *   stage.js          the first file: everything shared, most vessels, the built-in scene
 *   scene-<name>.js   one for each file named in src/stage3d/scenes/index.js
 *   vessel-<name>.js  one for each file named in src/stage3d/vessel-files/index.js
 *   index.html        only the version in its link to stage.js
 * and stage_version.g.dart, for the web app: the address of index.html, its text, and the
 * versions of all other files, for the copies that it keeps.
 *
 * The files are COMMITTED so `flutter build` never needs node. Re-run
 * `npm run build` after changing anything under src/ and commit them all.
 * `npm run watch` rebuilds on save (pair with a static server + dev.html).
 *
 * Every file has a version, a hash of its content. stage.js holds the versions of its
 * scene and vessel files and takes no others; index.html holds the version of
 * stage.js, and the web app and the website ask for index.html by its version. So files of
 * two builds never run together (src/stage3d/scenes/files.js).
 */
import * as esbuild from 'esbuild';
import { createHash } from 'node:crypto';
import { watch } from 'node:fs';
import { readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { gzipSync } from 'node:zlib';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { packGlb } from './pack.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const src = join(here, 'src', 'stage3d');
const out = join(here, '..', 'app', 'assets', 'stage');
const dart = join(here, '..', 'app', 'lib', 'features', 'live', 'stage', 'web_stage', 'stage_version.g.dart');

const packedModels = {
  name: 'packed-models',
  setup(build) {
    // '#shape' and the like name a part of the model, see pack.mjs
    build.onLoad({ filter: /\.glb$/ }, async ({ path, suffix }) => ({ contents: packGlb(await readFile(path), suffix.slice(1)), loader: 'binary' }));
  },
};

const options = {
  bundle: true,
  format: 'iife',
  target: ['es2018', 'safari13'], // old Android WebViews & WKWebView floors
  minify: true,
  sourcemap: false,
  legalComments: 'inline', // keep the three.js MIT notice in the artifact
  loader: { '.jpg': 'dataurl' },
  write: false,
  logLevel: 'warning',
};

// what stage.js lends to the scene files, see scenes/kit.js
const LENT = {
  three: join(src, 'scenes', 'three.js'),
  lib: join(src, 'scenes', 'lib.js'),
  models: join(src, 'models.js'),
  ui: join(here, 'src', 'shared', 'ui.js'),
};

async function exportsOf(file) {
  const r = await esbuild.build({ ...options, format: 'esm', entryPoints: [file], metafile: true, plugins: [packedModels], outdir: out });
  return Object.values(r.metafile.outputs)[0].exports;
}

const fromKit = (names) => ({
  name: 'from-kit',
  setup(build) {
    build.onResolve({ filter: /^\.\.?\// }, ({ path, resolveDir }) => {
      const full = join(resolveDir, path);
      const part = Object.keys(LENT).find((k) => LENT[k] === full);
      return part ? { path: part, namespace: 'kit' } : undefined;
    });
    build.onLoad({ filter: /.*/, namespace: 'kit' }, ({ path }) => ({ contents: `export const { ${names[path].join(', ')} } = kit.${path};` }));
  },
});

const versionOf = (text) => createHash('sha256').update(text).digest('hex').slice(0, 10);
const kb = (text) => `${(gzipSync(text, { level: 9 }).length / 1024).toFixed(0)} KB packed`;

async function buildAll() {
  const listIn = async (dir) => {
    const { outputFiles: [index] } = await esbuild.build({ ...options, format: 'esm', entryPoints: [join(src, dir, 'index.js')] });
    return import(`data:text/javascript;base64,${Buffer.from(index.contents).toString('base64')}`);
  };
  const { SCENE_FILES } = await listIn('scenes'), { VESSEL_FILES } = await listIn('vessel-files');
  const files = [...new Set([...Object.values(SCENE_FILES), ...Object.values(VESSEL_FILES)].flat())];
  const isVessel = (name) => name.startsWith('vessel-');
  const fileOf = (name) => isVessel(name) ? `${name}.js` : `scene-${name}.js`;

  const names = Object.fromEntries(await Promise.all(Object.entries(LENT).map(async ([k, f]) => [k, await exportsOf(f)])));
  const versions = {}, written = {};
  await Promise.all(files.map(async (name) => {
    const { outputFiles: [f] } = await esbuild.build({
      ...options,
      entryPoints: [isVessel(name) ? join(src, 'vessel-files', `${name.slice(7)}.js`) : join(src, 'scenes', `${name}.js`)],
      globalName: 'S',
      plugins: [fromKit(names), packedModels],
      // a scene uses something that is missing in scenes/three.js
      logOverride: { 'import-is-undefined': 'error' },
    });
    const make = `function(kit){${f.text.trim()}return S.default}`;
    versions[name] = versionOf(make);
    written[fileOf(name)] = `__stageScene(${JSON.stringify(name)},"${versions[name]}",${make});\n`;
  }));
  const sorted = Object.fromEntries(files.map((f) => [f, versions[f]]));

  const { outputFiles: [stage] } = await esbuild.build({
    ...options,
    entryPoints: [join(here, 'src', 'main.js')],
    plugins: [packedModels, {
      name: 'scene-versions',
      setup(build) {
        build.onResolve({ filter: /^scene-versions$/ }, () => ({ path: 'scene-versions', namespace: 'versions' }));
        build.onLoad({ filter: /.*/, namespace: 'versions' }, () => ({ contents: JSON.stringify(sorted), loader: 'json' }));
      },
    }],
  });
  written['stage.js'] = stage.text;

  const page = await readFile(join(out, 'index.html'), 'utf8');
  const link = /<script src="stage\.js(\?v=\w+)?">/;
  if (page.includes("'''")) throw new Error("index.html: ''' would end its text in stage_version.g.dart");
  if (!link.test(page)) throw new Error('index.html: no link to stage.js');
  const newPage = page.replace(link, `<script src="stage.js?v=${versionOf(stage.text)}">`);
  await writeFile(join(out, 'index.html'), newPage);
  const map = (entries) => entries.map(([k, v]) => `  '${k}': ${v},\n`).join('');
  const looks = (list) => map(Object.entries(list).map(([k, names]) => [k, `[${names.map((n) => `'${fileOf(n)}'`).join(', ')}]`]));
  await writeFile(dart, `// GENERATED — do not edit by hand.
// Regenerate after changing the stage: npm run build in renderer/
library;

/// The page of the stage in the web app. Its version follows the content of the
/// stage, so a browser never opens an older stage that it kept.
const kStageWebPage = 'assets/assets/stage/index.html?v=${versionOf(newPage)}';

/// The same page, for a start without internet. It is part of the app because
/// the server's copy is not safe to keep: Cloudflare writes scripts of its own
/// into every page of live.tips, other ones each time.
const kStagePage = r'''
${newPage}''';

/// Every other file of the stage with its version.
const kStageFileVersions = {
${map([['stage.js', versionOf(stage.text)], ...files.map((f) => [fileOf(f), versions[f]])].map(([k, v]) => [k, `'${v}'`]))}};

/// The scenes and the vessels that need files besides stage.js.
const kStageSceneFiles = {
${looks(SCENE_FILES)}};
const kStageVesselFiles = {
${looks(VESSEL_FILES)}};
`);
  await Promise.all(Object.entries(written).map(([name, text]) => writeFile(join(out, name), text)));
  for (const f of await readdir(out)) if (/^(scene|vessel)-.*\.js$/.test(f) && !written[f]) await rm(join(out, f));

  for (const name of Object.keys(written).sort()) console.log(name.padEnd(24), kb(written[name]));
}

await buildAll();
if (process.argv.includes('--watch')) {
  console.log('watching src/');
  let timer = 0, busy = Promise.resolve();
  watch(join(here, 'src'), { recursive: true }, () => {
    clearTimeout(timer);
    timer = setTimeout(() => { busy = busy.then(buildAll).catch((e) => console.error(e.message)); }, 100);
  });
}
