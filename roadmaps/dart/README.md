# The Dart Programming Language

From your first `dart run` to contributing to the Dart SDK, Flutter and the ecosystem around them: command line tools, servers, the web, apps on every platform, native interop and the compilers underneath.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your Dart and Flutter code while you play |
| [workspace/](workspace) | a ready to copy pub workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess dart
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
