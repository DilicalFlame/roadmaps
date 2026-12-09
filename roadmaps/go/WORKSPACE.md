# The Go Workspace

How to organize the code you write while walking the Go roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/go/workspace ~/src/go-hunter
```

```bash
cd ~/src/go-hunter && git init && ./q new e install-go
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own `go mod init`, you rewrite the same helpers again and again, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One module for drills and quests gives you one `go.mod`, one place to run every test, and a library that grows with you. A `go.work` file joins the bigger projects, which keep their own modules and dependencies.

## Layout

```
go-hunter/
├── go.mod                  the hunter module: drills, quests and your library
├── go.work                 joins the hunter module and every project module
├── playground/             the quest you are on right now, package main (ignored by git)
├── quests/<rank>/<id>/     every cleared drill and quest, one main package each
├── hunter/                 your own library package: grows as the roadmap goes on
├── projects/<id>/          dungeons, raids and bosses: one module each
├── data/                   input files shared by quests
├── templates/              the blank playground (main.go and main_test.go)
├── q                       helper script for the playground cycle
└── q.ps1                   the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `main.go` in the playground with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`, or `./q play --race args...` with the race detector. Add more files to the playground freely: tests, helpers, `testdata/`.
3. When the quest is cleared, `./q save` archives the whole folder to `quests/<rank>/<id>/`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `hunter/` (or a subpackage such as `hunter/textio`) with a doc comment and a test. Archived quests then shrink to their `main` and an import of `hunter.local/go/hunter`.
- **hunter is a real library.** No `main`, no printing unless that is the function's job, errors returned and wrapped, no `panic` on user input. `./q test` must stay green, and `go vet` and staticcheck clean.
- **Dependencies are shared.** `go get` in the root adds a module for every quest at once, so a saved quest keeps compiling. Projects declare their own dependencies in their own `go.mod`.
- **Archived quests are regression tests.** Keep the tests next to each quest. If a change in `hunter` breaks an old quest, fix the quest or keep a compatible function: `./q test` vets and tests them all.
- **Big things get a module.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `./q project <id>`, which creates `projects/<id>/go.mod` and adds it to `go.work`. Many of them become libraries later (the JSON parser, the worker pool, the storage engine); promote the reusable parts into `hunter` or publish them as their own module.
- **go.work is committed here.** In a library you publish, `go.work` usually stays out of git. This workspace is a private monorepo, so committing it keeps every project building after a fresh clone.
- **Firmware and toolchain work are the exception.** TinyGo firmware and changes to the Go toolchain itself need their own builds. Keep them in separate repositories.
- **One commit per cleared quest.** The message names the quest (`Clear quest go/hash-map-from-scratch`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status go`.

## Streaming tips

- Keep `playground/main.go` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- A file watcher such as `watchexec -e go ./q play` reruns the playground on every save.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status go` makes a good end of stream screen.
