# The Relational Databases Workspace

How to organize the SQL and code you write while walking the rdb roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/rdb/workspace ~/src/rdb-hunter
```

```bash
cd ~/src/rdb-hunter && git init && createdb hunter && ./q new e select-star pg
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

This roadmap reuses its own results all the time: the archive from the E-Rank boss, the bookshop, the marketplace, your SQLite reader, your B+ tree and finally Forge. If each quest lives in a random folder, nothing is there when a later quest says "put your B+ tree under ..." or "grow your bookshop to ten million orders". One repository keeps every query, schema and program within reach.

## Layout

```
rdb-hunter/
├── playground.sql        the SQL quest you are on right now (ignored by git)
├── quests/<rank>/<id>.sql   every cleared SQL quest, with its engine in the header
├── schemas/<name>/       databases you build once and reuse: schema.sql and seed.sql
├── data/                 downloaded datasets (ignored by git, sources noted in data/README.md)
├── dbs/                  SQLite and DuckDB files (ignored by git)
├── code/                 a Cargo workspace for every program
│   ├── hunter/           your shared library: grows as the roadmap goes on
│   ├── apps/<id>/        applications: CLIs, services, tools
│   └── engine/<id>/      storage engines, parsers, executors, Raft, Forge
├── templates/playground.sql
├── q                     helper script for the playground cycle
└── q.ps1                 the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id> [pg|sqlite|duckdb]` puts a fresh `playground.sql` in place with a header naming the quest and its engine. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Run it with `./q play`. Many early quests compare engines: `./q play pg sqlite` runs the same file on both and stops at the first error on each. `./q shell sqlite` opens an interactive shell on the same database.
3. When the quest is cleared, `./q save` archives it to `quests/<rank>/<id>.sql`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` reruns any old quest. `./q load <rank>/<id>` brings it back to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Schemas are rebuilt, never hand patched.** A database that later quests reuse gets a folder in `schemas/` with idempotent `schema.sql` and `seed.sql`. `./q reset bookshop pg` rebuilds it from nothing. When you learn migrations at D-Rank, move those schemas to numbered migration files.
- **Data is fetched, not committed.** Datasets go in `data/`, which git ignores. Write the download command or URL in `data/README.md` so a fresh clone can get them back.
- **Rule of two for code.** The second time you write the same helper in Rust (a varint codec, a page file, a test database fixture), move it into `code/hunter` with a doc comment and a test.
- **Engines are projects.** Your log store, B+ tree, SQL parser and executor are crates under `code/engine/`. The roadmap grows them over many ranks, so build them as libraries with tests from the first day, and let later crates depend on earlier ones instead of copying them.
- **Archived quests are regression tests.** `./q test` replays every saved SQL quest on its engine and runs `cargo test` in `code/`. Keep quests runnable from a fresh `./q reset`.
- **Disposable servers only.** Operations quests (replicas, failover, PITR, upgrades, corruption drills) run in containers or VMs with compose files kept under `code/apps/<id>/` or a folder of their own, never against data you care about.
- **One commit per cleared quest.** The message names the quest (`Clear quest rdb/write-skew`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status rdb`.

## Other languages

The SQL cycle is the same whatever language you program in. For the code, replace `code/` with the build tool of your systems language and keep the split: a shared library, applications, and engines that grow over the ranks.

## Streaming tips

- Keep `playground.sql` and a terminal side by side. The quest header tells viewers what is being built.
- `\timing` and `EXPLAIN (ANALYZE, BUFFERS)` output make good on screen evidence. Show the plan before and after every optimization.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status rdb` makes a good end of stream screen.
