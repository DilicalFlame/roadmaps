#!/usr/bin/env node
// q: manage the playground and the archive of cleared quests.
//
//   ./q new <rank> <id>          start a quest in playground/ (the old playground is stashed first)
//   ./q save [-f]                archive playground/ to quests/<rank>/<id>/ and reset it
//   ./q load <rank>/<id>         copy an archived quest back into playground/ to keep working on it
//   ./q run <rank>/<id> [args]   run an archived quest in Node without touching playground/
//   ./q play [args]              run playground/index.js (or index.ts) in Node
//   ./q serve [port]             serve the workspace; open /playground/ in a browser
//   ./q list                     list archived quests
//   ./q stash                    list stashed playgrounds (nothing is ever thrown away)
//
// If ROADMAPS points to your clone of the roadmaps repository, `new` copies the
// quest brief into the playground header:  export ROADMAPS=~/src/roadmaps

import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
process.chdir(ROOT);

const PLAY = 'playground';
const TEMPLATE = path.join('templates', 'playground');
const ROADMAP_ID = process.env.ROADMAP_ID ?? 'js';

function die(message) {
  console.error(`q: ${message}`);
  process.exit(1);
}

function files(dir) {
  return fs
    .readdirSync(dir, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => path.relative(dir, path.join(entry.parentPath ?? entry.path, entry.name)))
    .sort();
}

function sameTree(a, b) {
  if (!fs.existsSync(a) || !fs.existsSync(b)) return false;
  const fa = files(a);
  const fb = files(b);
  if (fa.join('\n') !== fb.join('\n')) return false;
  return fa.every((f) => fs.readFileSync(path.join(a, f)).equals(fs.readFileSync(path.join(b, f))));
}

function entryFile(dir) {
  for (const name of ['index.ts', 'index.js']) {
    if (fs.existsSync(path.join(dir, name))) return path.join(dir, name);
  }
  return null;
}

function questOf(dir) {
  const file = entryFile(dir);
  if (!file) return null;
  const match = fs.readFileSync(file, 'utf8').match(/^ \* Quest: *(\S+)/m);
  return match && match[1] !== 'none' ? match[1] : null;
}

function stash() {
  if (!fs.existsSync(PLAY) || sameTree(PLAY, TEMPLATE)) return;
  const quest = questOf(PLAY);
  if (quest && sameTree(PLAY, path.join('quests', quest))) return;
  const stamp = new Date().toISOString().replace(/[-:]/g, '').replace('T', '-').slice(0, 15);
  const dest = path.join('.stash', `${stamp}-${(quest ?? 'none').replace('/', '-')}`);
  fs.cpSync(PLAY, dest, { recursive: true });
  console.log(`q: stashed the previous playground in ${dest}`);
}

function reset(from) {
  fs.rmSync(PLAY, { recursive: true, force: true });
  fs.cpSync(from, PLAY, { recursive: true });
}

function brief(id) {
  const roadmaps = process.env.ROADMAPS;
  if (!roadmaps || !fs.existsSync(path.join(roadmaps, 'system.py'))) return [];
  const out = spawnSync('python3', [path.join(roadmaps, 'system.py'), 'show', ROADMAP_ID, id], {
    encoding: 'utf8',
    env: { ...process.env, NO_COLOR: '1' },
  });
  if (out.status !== 0) return [];
  return out.stdout.trimEnd().split('\n').map((line) => ` * ${line}`.trimEnd());
}

function runNode(dir, args) {
  const file = entryFile(dir);
  if (!file) die(`no index.js or index.ts in ${dir}`);
  const flags = file.endsWith('.ts') && Number(process.versions.node.split('.')[0]) < 23 ? ['--experimental-strip-types'] : [];
  const result = spawnSync(process.execPath, [...flags, file, ...args], { stdio: 'inherit' });
  process.exit(result.status ?? 1);
}

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.gif': 'image/gif',
  '.webp': 'image/webp',
  '.wav': 'audio/wav',
  '.mp3': 'audio/mpeg',
  '.wasm': 'application/wasm',
  '.txt': 'text/plain; charset=utf-8',
};

function serve(port) {
  const server = http.createServer((req, res) => {
    let file;
    try {
      file = path.join(ROOT, decodeURIComponent(new URL(req.url, 'http://localhost').pathname));
    } catch {
      res.writeHead(400).end('bad request');
      return;
    }
    if (!file.startsWith(ROOT + path.sep) && file !== ROOT) {
      res.writeHead(403).end('forbidden');
      return;
    }
    if (fs.existsSync(file) && fs.statSync(file).isDirectory()) file = path.join(file, 'index.html');
    fs.readFile(file, (err, body) => {
      if (err) {
        res.writeHead(404, { 'content-type': 'text/plain' }).end('not found');
        return;
      }
      const type = TYPES[path.extname(file)] ?? 'application/octet-stream';
      res.writeHead(200, { 'content-type': type, 'cache-control': 'no-store' }).end(body);
    });
  });
  server.listen(port, () => console.log(`q: serving the workspace at http://localhost:${port}/playground/`));
}

const [cmd = 'help', ...rest] = process.argv.slice(2);

switch (cmd) {
  case 'new': {
    if (rest.length !== 2) die('usage: ./q new <rank> <quest-id>   (for example: ./q new e hello-console)');
    const rank = rest[0].toLowerCase();
    const id = rest[1];
    if (fs.existsSync(path.join('quests', rank, id))) die(`quests/${rank}/${id} already exists. Use ./q load ${rank}/${id}`);
    stash();
    reset(TEMPLATE);
    const index = path.join(PLAY, 'index.js');
    const body = fs.readFileSync(index, 'utf8').replace(/^\/\*[\s\S]*?\*\/\n/, '');
    const header = ['/*', ` * Quest: ${rank}/${id}`, ` * Started: ${new Date().toISOString().slice(0, 10)}`];
    const lines = brief(id);
    if (lines.length) header.push(' *', ...lines);
    header.push(' */');
    fs.writeFileSync(index, `${header.join('\n')}\n${body}`);
    console.log(`q: playground ready for ${rank}/${id}`);
    break;
  }
  case 'save': {
    const force = rest[0] === '-f';
    if (!fs.existsSync(PLAY)) die('no playground to save');
    const quest = questOf(PLAY);
    if (!quest) die("the playground has no 'Quest: <rank>/<id>' header. Start quests with ./q new");
    const dest = path.join('quests', quest);
    if (fs.existsSync(dest) && !force && !sameTree(PLAY, dest)) die(`${dest} exists and differs. Use ./q save -f to overwrite it`);
    fs.rmSync(dest, { recursive: true, force: true });
    fs.cpSync(PLAY, dest, { recursive: true });
    reset(TEMPLATE);
    console.log(`q: saved ${dest} and reset the playground`);
    console.log(`q: next: git add ${dest} && git commit -m "Clear quest ${quest}"`);
    break;
  }
  case 'load': {
    if (rest.length !== 1) die('usage: ./q load <rank>/<id>');
    const src = path.join('quests', rest[0]);
    if (!fs.existsSync(src)) die(`no such quest: ${src}`);
    stash();
    reset(src);
    console.log(`q: loaded ${src} into the playground`);
    break;
  }
  case 'run': {
    if (rest.length < 1) die('usage: ./q run <rank>/<id> [args...]');
    const src = path.join('quests', rest[0]);
    if (!fs.existsSync(src)) die(`no such quest: ${src}`);
    runNode(src, rest.slice(1));
    break;
  }
  case 'play':
    if (!fs.existsSync(PLAY)) reset(TEMPLATE);
    runNode(PLAY, rest);
    break;
  case 'serve':
    if (!fs.existsSync(PLAY)) reset(TEMPLATE);
    serve(Number(rest[0] ?? 8080));
    break;
  case 'list':
    if (fs.existsSync('quests')) {
      for (const rank of fs.readdirSync('quests').sort()) {
        const dir = path.join('quests', rank);
        if (!fs.statSync(dir).isDirectory()) continue;
        for (const id of fs.readdirSync(dir).sort()) console.log(`${rank}/${id}`);
      }
    }
    break;
  case 'stash':
    if (fs.existsSync('.stash')) console.log(fs.readdirSync('.stash').sort().join('\n'));
    else console.log('q: stash is empty');
    break;
  default:
    console.log(
      fs
        .readFileSync(fileURLToPath(import.meta.url), 'utf8')
        .split('\n')
        .slice(1, 15)
        .map((line) => line.replace(/^\/\/ ?/, ''))
        .join('\n'),
    );
}
