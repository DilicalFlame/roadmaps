# The C# Programming Language

From your first `dotnet run` to contributing to the runtime, the compiler and the .NET ecosystem.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your C# code while you play |
| [workspace/](workspace) | a ready to copy workspace template with file based apps |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess csharp
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
