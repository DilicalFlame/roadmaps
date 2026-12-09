# Software Testing: Think, Build and Break with Tests

From your first assertion to the oracle of the field: test design, test driven development, the testing frameworks of every major language, every layer from unit to production, and the adversarial arts of fuzzing, load, chaos and security testing, all practiced on your own code and on real open source projects.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirty five skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your workbench while you play |
| [workspace/](workspace) | a ready to copy workbench template (lab services, justfile, journal templates) |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess testing
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## What this roadmap is

Testing is the craft of asking a program questions a machine can ask again forever, and of knowing what the answers prove. This roadmap covers it end to end in **2539 quests across 35 tracks**, the largest catalog in the series:

- **Thinking in tests**: foundations and test design techniques, unit testing craft, TDD, test doubles, BDD and acceptance testing, property based and generative testing, coverage and mutation, and exploratory testing.
- **Frameworks by language**: Python, JavaScript and TypeScript, Java and Kotlin, C# and .NET, C and C++, Go, Rust, and a polyglot track for Ruby, PHP, Swift, Elixir, Haskell, Scala, Dart, shell, SQL and more.
- **Every layer**: integration and component tests, API testing, schemas and contracts, web end to end, visual and accessibility testing, mobile and desktop, data and databases, and infrastructure.
- **Non functional and adversarial**: performance and load, security testing of your own systems, fuzzing, concurrency and distributed systems, chaos and production testing, and ML and LLM systems.
- **Practice and mastery**: test automation in pipelines, strategy and leadership, formal methods, field work on open source projects, and building testing tools yourself.

The targets grow with you: a kata kit and a notes API at E-Rank, the Ledger library and the Taskboard app at D-Rank, the Market at C-Rank, which becomes a platform of services at B-Rank, an open source project you adopt for the whole of B-Rank, and from S-Rank on, tools that other testers rely on.

## The one rule

Load tests, scans, fuzzers, chaos experiments and attacks run only against software you own or run locally, and every attack quest ends in a fix and a regression test. Security findings in other people's projects go privately through their security policy.

## The ranks

| Rank | Theme | What you reach |
|------|-------|----------------|
| E | First Assertion | Tests and runners in every major language, test vocabulary, first bug reports |
| D | The Red Bar | Test design techniques, TDD katas, doubles, a suite that runs on every push |
| C | The Safety Net | Integration, contracts, end to end, properties, mutation, fuzzing basics on the Market |
| B | Into the Machinery | Framework internals, an adopted open source project, your own fuzzer and property library |
| A | Quality at Scale | Test platforms, simulation and Jepsen style testing, performance, security and ML programs |
| S | The Proving Ground | Campaigns that build runners, fuzzers, mutation engines, simulators and scanners |
| N | The Oracle | Research, maintainership, standards, books and teaching |
