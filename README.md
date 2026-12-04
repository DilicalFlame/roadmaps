# Roadmaps

Project driven roadmaps that take you from knowing nothing about a field to operating at its frontier, presented as a pixel art leveling system.

Every roadmap is a large catalog of quests (drills, projects, dungeons and boss fights) ordered on a logarithmic difficulty curve across seven hunter ranks. A short assessment figures out what you already know, clears those quests for you, and hands you **every quest still ahead of you**, nothing held back.

## Why

Good roadmaps must assume you know nothing. That is great for a beginner and painful for anyone who already has some general computer science behind them: you are left guessing which early items you can skip, and a long column of unchecked beginner boxes is just noise. When you are solving the roadmap live on stream, beginner material also makes for slow content.

So each roadmap here is built in two layers:

1. **The catalog.** A complete, researched list of everything worth building in the field, from the first `hello world` to research level work. It is much larger than 500 items, so that no matter where you start, there are at least 500 meaningful quests ahead of you.
2. **The System.** A small command line tool that assesses you with simple questions per skill track, places you at the right rank in each track, auto clears what you have already mastered (you still get the XP), and generates your personal quest log with everything that is left.

## The ranks

| Rank | Title | What it means |
|------|-------|---------------|
| E | Awakened | You just got the power. Tools, syntax, first programs. |
| D | Initiate | The fundamentals of the field, used correctly. |
| C | Hunter | Real programs with real structure and real tooling. |
| B | Gate Breaker | Systems, internals and projects that take days. |
| A | Elite | Professional depth. Things companies pay for. |
| S | Sovereign | Rare skill. Building the things other people build on. |
| N | National Level | The frontier. Original work, research, contribution. |

Quests award XP that doubles with every rank, so your level (1 to 100) grows quickly at first and slows down as the real challenges begin. Clearing the boss quest of a rank is how you rank up. The full rules live in [docs/THE_SYSTEM.md](docs/THE_SYSTEM.md).

## Roadmaps

| Roadmap | Folder | Quests |
|---------|--------|--------|
| The C Programming Language | [roadmaps/c](roadmaps/c) | 858 quests, 12 tracks, 108 assessment questions |
| The JavaScript Programming Language | [roadmaps/js](roadmaps/js) | 901 quests, 13 tracks, 118 assessment questions |
| The Rust Programming Language | [roadmaps/rust](roadmaps/rust) | 894 quests, 14 tracks, 122 assessment questions |
| The C# Programming Language | [roadmaps/csharp](roadmaps/csharp) | 889 quests, 13 tracks, 118 assessment questions |
| Build Systems: Make, CMake and Beyond | [roadmaps/build-systems](roadmaps/build-systems) | 889 quests, 14 tracks, 118 assessment questions |
| Shell Scripting: Bash, PowerShell, cmd | [roadmaps/shell](roadmaps/shell) | 883 quests, 14 tracks, 122 assessment questions |
| The Python Programming Language | [roadmaps/python](roadmaps/python) | 890 quests, 14 tracks, 122 assessment questions |
| Relational Databases: SQL, Engines and Beyond | [roadmaps/rdb](roadmaps/rdb) | 884 quests, 13 tracks, 122 assessment questions |
| Non-Relational Databases: Documents, Keys, Graphs and Beyond | [roadmaps/nrdb](roadmaps/nrdb) | 889 quests, 13 tracks, 128 assessment questions |
| Servers, Identity and Security: From Sockets to Zero Trust | [roadmaps/server](roadmaps/server) | 1737 quests, 20 tracks, 200 assessment questions |
| The Go Programming Language | [roadmaps/go](roadmaps/go) | 897 quests, 14 tracks, 138 assessment questions |
| Cybersecurity: Attack, Defend, Investigate | [roadmaps/cyber](roadmaps/cyber) | 1213 quests, 16 tracks, 150 assessment questions |
| Reactive Programming: Signals, Streams and UI Frameworks | [roadmaps/reactive](roadmaps/reactive) | 894 quests, 13 tracks, 128 assessment questions |
| Cryptography: Ciphers, Proofs and Protocols | [roadmaps/crypto](roadmaps/crypto) | 1096 quests, 14 tracks, 122 assessment questions |
| The Dart Programming Language | [roadmaps/dart](roadmaps/dart) | 885 quests, 14 tracks, 122 assessment questions |
| Embedded Systems: Microcontrollers, Firmware and Real Time | [roadmaps/embedded](roadmaps/embedded) | 1062 quests, 18 tracks, 162 assessment questions |
| Data Structures and Algorithms | [roadmaps/dsa](roadmaps/dsa) | 990 quests, 16 tracks, 144 assessment questions |
| Computer Network Programming: Sockets, Protocols and Packets | [roadmaps/netprog](roadmaps/netprog) | 1049 quests, 16 tracks, 152 assessment questions |
| Computer Vision: Pixels, Geometry and Learned Perception | [roadmaps/cv](roadmaps/cv) | 1306 quests, 19 tracks, 160 assessment questions |
| Software Testing: Think, Build and Break with Tests | [roadmaps/testing](roadmaps/testing) | 2539 quests, 35 tracks, 316 assessment questions |
| Computational Methods: Numerics, Simulation and Scientific Computing | [roadmaps/comp-methods](roadmaps/comp-methods) | 1133 quests, 14 tracks, 134 assessment questions |
| Computer Graphics: Pixels, Shaders, Engines and Light | [roadmaps/graphics](roadmaps/graphics) | 2027 quests, 24 tracks, 228 assessment questions |
| Data Analytics: Statistics, Tools, Visualization and Big Data | [roadmaps/data-analytics](roadmaps/data-analytics) | 4573 quests, 53 tracks, 516 assessment questions |
| Web3 and Blockchain: Ledgers, Contracts and Decentralized Systems | [roadmaps/web3](roadmaps/web3) | 883 quests, 14 tracks, 138 assessment questions |
| Linux: Administration, systemd and the Kernel | [roadmaps/linux](roadmaps/linux) | 1393 quests, 26 tracks, 260 assessment questions |
| The Java Programming Language | [roadmaps/java](roadmaps/java) | 893 quests, 14 tracks, 138 assessment questions |
| The Ruby Programming Language | [roadmaps/ruby](roadmaps/ruby) | 889 quests, 14 tracks, 126 assessment questions |
| LaTeX: Typesetting, Drawing and Publishing Anything | [roadmaps/latex](roadmaps/latex) | 2799 quests, 40 tracks, 340 assessment questions |
| Proof Systems and Lean: Logic, Type Theory and Formal Mathematics | [roadmaps/lean](roadmaps/lean) | 1058 quests, 17 tracks, 138 assessment questions |
| Cloud and Microservices: Containers, Orchestration and Distributed Services | [roadmaps/cloud](roadmaps/cloud) | 1146 quests, 18 tracks, 174 assessment questions |
| Machine Learning and Deep Learning: From Zero to Intelligent Systems | [roadmaps/ml](roadmaps/ml) | 2621 quests, 37 tracks, 360 assessment questions |

## Quick start

Requirements: Python 3.11 or newer (standard library only). For PDFs: a TeX distribution with XeLaTeX and `latexmk`.

```bash
python3 system.py assess c
```

```bash
python3 system.py quests c
```

```bash
python3 system.py build c
```

```bash
python3 system.py status c
```

`assess` asks the questions and saves your profile, `quests` writes your personal Markdown tasklist (every open quest, no cap), `build` renders the PDF codex (one book per rank, a full codex and your personal hunter log) and `status` reads your checked boxes and prints your level, rank and XP. Run `python3 system.py --help` for every option.

Everything, for every roadmap, in one go:

```bash
python3 system.py arsenal
```

It compiles all books in parallel (only the ones whose sources changed), asks whether you want to take the assessment of each roadmap that has no hunter log yet while they compile (`--regenerate <id>` retakes one later), and gathers every PDF and hunter log in `arsenal/` at the repository root, ignored by git. Open `arsenal/INDEX.md`.

## Repository layout

```
assets/        shared fonts, LaTeX theme and pixel art used by every roadmap
docs/          rules of the system and the guide for authoring new roadmaps
engine/        the Python engine behind system.py (catalog, assessment, renderers)
roadmaps/<id>/ one folder per field: catalog, assessment, LaTeX chapters, build script
system.py      the command line entry point
AGENTS.md      self contained instructions for AI agents (CLAUDE.md imports it)
arsenal/       generated and ignored: every book and hunter log, gathered by `system.py arsenal`
```

Each roadmap folder is self contained apart from the shared `assets/` and `engine/`. See [docs/AUTHORING.md](docs/AUTHORING.md) to add a new field, or start with `python3 system.py new <id> --title "..."`.

## License

Fonts in `assets/fonts` are distributed under the SIL Open Font License, see the license files next to them.
