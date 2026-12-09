# Computer Network Programming: Sockets, Protocols and Packets

From your first ping to the protocols the internet runs on: sockets in C, binary wire formats, a userspace TCP/IP stack, routers, resolvers, HTTP/2 and QUIC, eBPF and kernel bypass, all built and proven with packet captures in a lab of network namespaces on your own machine.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the sixteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the lab rule, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your lab, projects and captures |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess netprog
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
