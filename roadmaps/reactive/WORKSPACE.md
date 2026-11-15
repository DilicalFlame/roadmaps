# The Reactive Workspace

How to organize the code you write while walking the reactive programming roadmap. A ready to copy template lives in [`workspace/`](workspace). It needs Node 22 or newer.

```bash
cp -r roadmaps/reactive/workspace ~/src/reactive-hunter
```

```bash
cd ~/src/reactive-hunter && git init && npm install && npm run new -- e imperative-counter
```

## Why one workspace

This roadmap is built so that your own code grows into a framework. The value box from E-Rank becomes a signal library at D, gains push-pull propagation and ownership at C, becomes the core of mini frameworks at B and a production engine at S. If each quest lives in its own throwaway project, that thread is lost. Keep everything in one npm workspace where your libraries are packages every app can import.

## Layout

```
reactive-hunter/
├── packages/<name>/        your libraries: signals, rx, mini-react, mini-vue, store, query, compiler...
├── drills/<rank>/<id>/     framework free drills, each an index.html and main.ts served by Vite
├── sandboxes/<framework>/  one long lived app per framework, one file per drill
├── apps/<id>/              quests, dungeons, raids and bosses that are real apps
├── templates/drill/        the blank drill
├── tools/new.mjs           creates drills and sandbox files with the quest brief as a header
├── tsconfig.base.json      strict settings every package extends
└── package.json            npm workspaces and the root scripts
```

## The cycle

1. **Framework free drills** (foundations, RxJS, rendering experiments): `npm run new -- <rank> <id>` creates `drills/<rank>/<id>/` with the brief as a comment. `npm run drills` starts Vite on the `drills` folder, so each drill is at `http://localhost:5173/<rank>/<id>/`. Node only drills run with `node drills/<rank>/<id>/main.ts` (Node 23.6 and newer strips types by default).
2. **Framework drills**: the first E-Rank drill of each framework creates its sandbox with the official generator, for example `npm create vite@latest sandboxes/react -- --template react-ts`, `npx sv create sandboxes/svelte`, `npm create vue@latest sandboxes/vue`, `npx degit solidjs/templates/ts sandboxes/solid`, `npx @angular/cli new sandbox --directory sandboxes/angular` and `npx create-next-app@latest sandboxes/next`. After that, `npm run new -- <rank> <id> --in react` adds one drill file to the sandbox (a route for Next and SvelteKit). List the drills on the sandbox's home page so you can click through your history.
3. **Quests and bigger**: anything with its own routes, server or dependencies gets `apps/<id>/`, created with the framework generator. Name the folder after the quest id.
4. **One commit per cleared quest**, with the quest id in the message (`Clear quest d/signal-effect`). Then tick it in your hunter log and run `python3 system.py status reactive`.

Set `ROADMAPS` to your clone of this repository and `new` copies the quest brief into the file header.

## Rules that keep the workspace healthy

- **Your libraries are packages.** Code you wrote for a quest and need again moves to `packages/<name>/`, with a `package.json` named `@hunter/<name>`, tests next to the source and an entry in its README. Apps import it as `@hunter/signals`, never by relative path.
- **Keep the signal test suite alive.** The D-Rank quest *A Test Suite for Signals* creates tests that every later version of your library must pass. Every rewrite (push-pull, versioning, linked lists, the S-Rank engine) runs them first. `npm test` runs every package's tests.
- **Mini frameworks run real apps.** When a B-Rank quest says to run an earlier app on your mini framework, point a copy of that app at your package instead of the real one, and keep both. The difference in behavior is your bug list.
- **Pin framework versions per app.** Each sandbox and app has its own dependencies. Upgrading one should never break another. Record major upgrades in the commit message.
- **Measure before you claim.** Performance quests keep their scripts and raw numbers in the app folder, so you can rerun them after each change.
- **Security stays local.** The quests that attack server actions, SSR serialization or caches target only your own apps on your machine.

## Streaming tips

- Keep the editor, the browser with the framework devtools open and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- The sandboxes double as a gallery: open a sandbox's home page to show any earlier drill.
- `python3 system.py status reactive` makes a good end of stream screen.
