# The JavaScript Programming Language

From your first `console.log` to building engines, browsers and runtimes, and shaping the language itself.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your JavaScript code while you play |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

The tracks cover the core language, async and the event loop, algorithms, the browser and the DOM, UI architecture, graphics and games, Node and the runtime, servers and data, TypeScript, tooling, testing, parsers and engines, and performance. UI, servers, TypeScript and performance start at D or C, so web developers who already know the basics are placed straight into real work.

```bash
python3 ../../system.py assess js
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
