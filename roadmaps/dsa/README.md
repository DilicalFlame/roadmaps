# Data Structures and Algorithms

Build every structure first, then hunt with it: each one designed with a PCA schema held by invariants and a CMDQ API, implemented in C and checked after every mutation, from your first dynamic array to research level structures.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the sixteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the PCA, invariants and CMDQ model with a worked example |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your structures, tests and benchmarks |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess dsa
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
