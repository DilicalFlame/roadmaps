# Web3 and Blockchain: Ledgers, Contracts and Decentralized Systems

From your first hash and testnet wallet to execution clients, rollups, zkVMs and protocol research, across Bitcoin, Ethereum and the chains beyond them. Every exploit runs against your own contracts on your own chains.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your contracts, scripts and projects while you play |
| [workspace/](workspace) | a ready to copy Foundry and TypeScript workspace with the `q` helper |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess web3
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
