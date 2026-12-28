/** Fails when a model or picture of the stage has no row in ASSETS.md, or a row has no file. */
import { readdirSync, readFileSync } from 'node:fs';

const files = readdirSync(new URL('src/stage3d/models/', import.meta.url)).filter((f) => !f.startsWith('.'));
const rows = readFileSync(new URL('ASSETS.md', import.meta.url), 'utf8').split('\n')
  .filter((l) => l.startsWith('| `'))
  .map((l) => l.split('|').slice(1, -1).map((c) => c.trim()));
const listed = rows.map((r) => r[0].replace(/`/g, ''));
const bad = [
  ...files.filter((f) => !listed.includes(f)).map((f) => `${f}: no row in ASSETS.md`),
  ...listed.filter((f) => !files.includes(f)).map((f) => `${f}: listed, but the file is missing`),
  ...rows.filter((r) => r.length !== 6 || r.some((c) => !c)).map((r) => `${r[0]}: a column is empty`),
];
if (bad.length) { console.error(bad.join('\n')); process.exit(1); }
console.log(`${files.length} files, all listed with source and licence`);
