#!/usr/bin/env node
// new: start a drill with the quest brief as its header.
//
//   npm run new -- <rank> <id>                 drills/<rank>/<id>/ from templates/drill
//   npm run new -- <rank> <id> --in <sandbox>  one drill file inside sandboxes/<sandbox>/
//
// Sandboxes: react, solid, vue, svelte, angular, next. Create each one first with the
// framework's own generator (see WORKSPACE.md). If ROADMAPS points to your clone of the
// roadmaps repository, the brief is copied into the header:  export ROADMAPS=~/src/roadmaps

import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
process.chdir(ROOT);

const RANKS = ['e', 'd', 'c', 'b', 'a', 's', 'n'];

// Where a drill file goes inside each sandbox, and how comments look there.
const SANDBOXES = {
  react: { file: (r, id) => `src/drills/${r}-${id}.tsx`, comment: 'js' },
  solid: { file: (r, id) => `src/drills/${r}-${id}.tsx`, comment: 'js' },
  vue: { file: (r, id) => `src/drills/${r}-${id}.vue`, comment: 'html' },
  svelte: { file: (r, id) => `src/routes/drills/${r}-${id}/+page.svelte`, comment: 'html' },
  angular: { file: (r, id) => `src/app/drills/${r}-${id}.component.ts`, comment: 'js' },
  next: { file: (r, id) => `app/drills/${r}-${id}/page.tsx`, comment: 'js' },
};

function die(message) {
  console.error(`new: ${message}`);
  process.exit(1);
}

function brief(id) {
  const roadmaps = process.env.ROADMAPS;
  if (!roadmaps || !fs.existsSync(path.join(roadmaps, 'system.py'))) return [`Quest ${id}`];
  const out = spawnSync('python3', [path.join(roadmaps, 'system.py'), 'show', 'reactive', id], {
    encoding: 'utf8',
    env: { ...process.env, NO_COLOR: '1' },
  });
  if (out.status !== 0) return [`Quest ${id}`];
  return out.stdout.trimEnd().split('\n');
}

function header(lines, style) {
  if (style === 'html') return ['<!--', ...lines.map((l) => `  ${l}`.trimEnd()), '-->', ''].join('\n');
  return ['/*', ...lines.map((l) => ` * ${l}`.trimEnd()), ' */', ''].join('\n');
}

function writeNew(file, text) {
  if (fs.existsSync(file)) die(`${file} already exists`);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, text);
  console.log(`created ${file}`);
}

const [rankArg, id, flag, sandbox] = process.argv.slice(2);
const rank = (rankArg ?? '').toLowerCase();
if (!RANKS.includes(rank) || !id) die('usage: npm run new -- <rank> <id> [--in <sandbox>]');
const lines = brief(id);

if (flag === '--in') {
  const box = SANDBOXES[sandbox];
  if (!box) die(`unknown sandbox "${sandbox}", use one of: ${Object.keys(SANDBOXES).join(', ')}`);
  const dir = path.join('sandboxes', sandbox);
  if (!fs.existsSync(dir)) die(`${dir} does not exist yet, create it with the framework generator first`);
  writeNew(path.join(dir, box.file(rank, id)), header(lines, box.comment));
} else {
  const dir = path.join('drills', rank, id);
  if (fs.existsSync(dir)) die(`${dir} already exists`);
  const main = fs.readFileSync(path.join('templates', 'drill', 'main.ts'), 'utf8');
  writeNew(path.join(dir, 'main.ts'), header(lines, 'js') + main);
  const html = fs.readFileSync(path.join('templates', 'drill', 'index.html'), 'utf8');
  writeNew(path.join(dir, 'index.html'), html.replace('<title>Drill</title>', `<title>${rank}/${id}</title>`));
}
console.log(`when cleared: git add -A && git commit -m "Clear quest ${rank}/${id}"`);
