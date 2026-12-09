# Shell Scripting: Bash, PowerShell, cmd

From your first prompt to writing shells, interpreters and standards. Bash 5.3, POSIX sh, PowerShell 7 and cmd.exe side by side, with the text tools, processes, administration of Linux and Windows, testing and automation that real scripts live on.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your quests while you play |
| [workspace/](workspace) | a ready to copy workspace with quest skeletons, linter settings and a helper |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess shell
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
