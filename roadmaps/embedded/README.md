# Embedded Systems: Microcontrollers, Firmware and Real Time

From your first blinking LED to your own RTOS, boards, soft core silicon and upstream kernel work.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the eighteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize firmware, boards, hardware and captures while you play |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

The field is wide, so the catalog is larger than most: 1062 quests across electronics, firmware, peripherals, buses, processors, RTOS, architecture, signals and control, power, PCB design, FPGA, embedded Linux, wireless, testing and security. Expect to need real hardware: the briefing chapter lists the kit per rank.

```bash
python3 ../../system.py assess embedded
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
