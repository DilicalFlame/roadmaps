# The C Workspace

How to organize the code you write while walking the C roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/c/workspace ~/src/c-hunter
```

```bash
cd ~/src/c-hunter && git init && ./q new e awakening
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own isolated project, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One repository, one shared library, one place to run things.

## Layout

```
c-hunter/
├── playground.c       the quest you are on right now (ignored by git)
├── quests/<rank>/     every cleared drill and quest, one file each, each with its own main
├── lib/               your standard library: grows as the roadmap goes on
│   ├── include/hunter/*.h
│   └── src/*.c
├── tests/             one test program per lib module
├── projects/<id>/     dungeons, raids and bosses: multi file projects with their own Makefile
├── data/              input files shared by quests
├── templates/         the blank playground
├── Makefile           builds the playground, archived quests, lib and tests
├── q                  helper script for the playground cycle
└── q.ps1              the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `main` in `playground.c` with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `make` (or `./q play args...`). `make SAN=1` adds AddressSanitizer and UBSan, `make OPT=1` builds optimized. Each flag combination builds into its own folder.
3. When the quest is cleared, `./q save` archives the file to `quests/<rank>/<id>.c`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `lib/` with a header in `lib/include/hunter/` and a test in `tests/`. Archived quests then shrink to just their `main`.
- **lib is a real library.** No `main`, no global state, no printing unless that is the function's job. Document ownership in the header. `make test` must stay green, and run it under `make SAN=1 test` regularly.
- **Do not edit archived quests to fit new lib changes in silly ways.** If a lib change breaks an old quest, fix the quest or keep a compatible function. `make run` on old quests is your regression check.
- **Big things get a folder.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `projects/<id>/` with their own Makefile that links `../../lib`. Many of them become libraries later (the JSON parser, the event loop, the allocator); promote the reusable parts into `lib/`.
- **One commit per cleared quest.** The message names the quest (`Clear quest c/hash-table-chaining`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status c`.

## Streaming tips

- Keep `playground.c` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status c` makes a good end of stream screen.
