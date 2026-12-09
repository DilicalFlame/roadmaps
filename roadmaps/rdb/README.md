# Relational Databases: SQL, Engines and Beyond

From your first `SELECT` to building, operating and changing database engines, with PostgreSQL as the main server, SQLite as the embedded engine, and DuckDB for analytics.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your SQL and code while you play |
| [workspace/](workspace) | a ready to copy workspace template with the `q` helper |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

MySQL appears only in quests that compare its design, and a PostgreSQL compatible distributed database only from B-Rank on. The build your own quests take any systems language and assume Rust.

```bash
python3 ../../system.py assess rdb
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
