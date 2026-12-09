# The Rust Workspace

How to organize the code you write while walking the Rust roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/rust/workspace ~/src/rust-hunter
```

```bash
cd ~/src/rust-hunter && git init && ./q new e install-the-toolchain
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

If every quest is its own `cargo new`, you rewrite the same helpers again and again, every project downloads and compiles its own copy of every dependency, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One Cargo workspace gives you one `target/` directory, one `Cargo.lock`, one place to run every test, and a library that grows with you.

## Layout

```
rust-hunter/
├── Cargo.toml            the workspace: members, shared dependencies, lints, edition
├── playground/src/main.rs   the quest you are on right now (ignored by git)
├── quests/src/bin/       every cleared drill and quest, one binary each: <rank>-<id>.rs
├── hunter/               your own library crate: grows as the roadmap goes on
├── projects/<id>/        dungeons, raids and bosses: full crates, picked up by projects/*
├── data/                 input files shared by quests
├── templates/main.rs     the blank playground
├── q                     helper script for the playground cycle
└── q.ps1                 the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `main.rs` in the playground with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`, or `./q play --release args...` for an optimized build. Keep `cargo clippy` and `cargo test -p playground` close.
3. When the quest is cleared, `./q save` archives the file to `quests/src/bin/<rank>-<id>.rs`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `hunter/` with a doc comment and a test. Archived quests then shrink to their `main` and a `use hunter::...` line.
- **hunter is a real library.** No `main`, no printing unless that is the function's job, errors as `Result`, no `unwrap` on user input. `./q test` must stay green and `cargo clippy --workspace` clean.
- **Dependencies are shared.** `./q add <crate>` adds a crate to both the playground and the archive, so a saved quest keeps compiling. Projects declare their own dependencies.
- **Archived quests are regression tests.** Keep the tests inside each quest file. If a change in `hunter` breaks an old quest, fix the quest or keep a compatible function: `./q test` runs them all.
- **Big things get a crate.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `cargo new projects/<id>` (or `--lib`), which joins the workspace automatically and can depend on `hunter`. Many of them become libraries later (the JSON parser, the thread pool, the collections crate); promote the reusable parts into `hunter` or keep them as their own crate.
- **Firmware and kernels are the exception.** Quests for bare metal targets need their own target and often their own toolchain settings. Keep them in a separate repository or exclude them from the workspace with `exclude = ["projects/<id>"]`.
- **One commit per cleared quest.** The message names the quest (`Clear quest rust/hash-map-from-scratch`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status rust`.

## Streaming tips

- Keep `playground/src/main.rs` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- `cargo watch -x 'run -q -p playground'` (or `bacon`) reruns the playground on every save.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status rust` makes a good end of stream screen.
