# The JavaScript Workspace

How to organize the code you write while walking the JavaScript roadmap. A ready to copy template lives in [`workspace/`](workspace). It needs only Node 22 or newer and has no dependencies.

```bash
cp -r roadmaps/js/workspace ~/src/js-hunter
```

```bash
cd ~/src/js-hunter && git init && npm install && ./q new e install-node-and-editor
```

## Why one workspace

If every quest is its own isolated project, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack: your text toolkit, event emitter, store, tokenizer and test helpers come back in later quests. Your code should stack too.

One repository, one shared library, one place to run things.

## Layout

```
js-hunter/
├── playground/          the quest you are on right now (ignored by git)
│   ├── index.js         runs in Node with ./q play and in the browser through index.html
│   └── index.html
├── quests/<rank>/<id>/  every cleared drill and quest, one folder each
├── lib/                 your standard library, the npm workspace package @hunter/lib
├── projects/<id>/       dungeons, raids and bosses: npm workspace packages with their own package.json
├── data/                input files shared by quests
├── templates/           the blank playground
├── tools/q.mjs          helper for the playground cycle (./q and ./q.ps1 are shortcuts)
└── package.json         workspaces, and the test, play and serve scripts
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh playground in place with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...` for Node quests, or `./q serve` and open `http://localhost:8080/playground/` for browser quests. For TypeScript quests rename `index.js` to `index.ts`: Node strips the types when it runs it (Node 23.6 and newer by default, 22 with `--experimental-strip-types`), and type checking stays with `tsc`.
3. When the quest is cleared, `./q save` archives the folder to `quests/<rank>/<id>/`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`. On Windows, use `./q.ps1 <command>` in PowerShell 7, `node tools/q.mjs <command>` or `npm run q -- <command>`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `lib/` as an ES module with a `*.test.js` file next to it. Import it as `@hunter/lib/<file>.js`: npm workspaces make that work in Node, and the import map in the playground's `index.html` makes the same line work in the browser. Archived quests then shrink to just their own logic.
- **lib is a real library.** No top level side effects, no global state, no logging unless that is the function's job, and no DOM access in modules that Node also imports. Document each export with a JSDoc comment so your editor shows types. `npm test` must stay green.
- **Do not bend archived quests to fit lib changes.** If a lib change breaks an old quest, fix the quest or keep a compatible function. `./q run` on old quests is your regression check, and `npm test` also runs any tests you archived with them.
- **Big things get a package.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `projects/<id>/` with their own `package.json` (and their own dependencies, bundler and tests), depending on `"@hunter/lib": "*"`. Many of them become libraries later (the virtual DOM, the parser, the test runner); promote the reusable parts into `lib/` or into their own package.
- **Dependencies on purpose.** The roadmap often asks you to build what a package would give you. Add a dependency only when the quest is not about that thing, and record why in the commit message.
- **One commit per cleared quest.** The message names the quest (`Clear quest e/hello-console`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status js`.

## Streaming tips

- Keep `playground/index.js`, the browser and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- `./q run` and `./q load` make it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status js` makes a good end of stream screen.
