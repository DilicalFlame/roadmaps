# Reactive Programming: Signals, Streams and UI Frameworks

From your first hand written observer to rebuilding React, Vue, Svelte, Solid, Angular and RxJS, and designing a reactive engine of your own.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your code while you play |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

The tracks cover reactivity foundations, reactive streams with RxJS, React, Next.js and Server Components, Svelte and SvelteKit, Vue and Nuxt, SolidJS, Angular, state management, server state and sync, rendering architectures, compilers and transforms, and testing and performance. Each framework track goes from first component to a rebuilt mini version of the framework at B-Rank and a production grade one at S-Rank. Smaller libraries (Redux Toolkit, Zustand, Jotai, MobX, XState, TanStack Query, Astro, Qwik) are covered inside the shared tracks.

The roadmap assumes working JavaScript (see the `js` roadmap) and uses TypeScript throughout. JVM reactive libraries and mobile frameworks are out of scope.

```bash
python3 ../../system.py assess reactive
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
