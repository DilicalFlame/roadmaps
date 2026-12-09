# Linux: Administration, systemd and the Kernel

From the first login prompt to running fleets and reading every corner of the kernel: shell, users, storage, boot, systemd and its whole toolbox, networks, services, security, monitoring, automation, containers and reliability, then the source tree from `arch/` entry code through the scheduler, memory, VFS, block, networking, drivers, tracing and isolation, up to upstream patches and maintainership. Every risky experiment runs in lab VMs you own.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the 26 skill tracks (15 administration, 11 kernel) |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize notes, lab VMs, scripts, modules and projects while you play |
| [workspace/](workspace) | a ready to copy workspace with the `q` helper, a QEMU lab script and quest starters |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess linux
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
