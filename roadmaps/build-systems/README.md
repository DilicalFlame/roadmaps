# Build Systems: Make, CMake and Beyond

From your first Makefile rule to designing build engines, toolchains and package ecosystems. GNU Make 4.4, CMake 4.x, Ninja, Meson and Bazel 9, treated as general engines for dependencies and commands, not only for C.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your quests while you play |
| [workspace/](workspace) | a ready to copy workspace with a quest template, a specimen library and a kit |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess build-systems
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
