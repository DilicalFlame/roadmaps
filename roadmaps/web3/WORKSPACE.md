# The Web3 Workspace

How to organize the code you write while walking the web3 roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/web3/workspace ~/src/web3-hunter
```

```bash
cd ~/src/web3-hunter && git init && forge install foundry-rs/forge-std && npm install
```

```bash
./q new e counter-contract
```

On Windows, or in any PowerShell 7 session, run `./q.ps1` wherever this guide says `./q`: the same commands on the same files. Point it at the briefs with `$env:ROADMAPS = "$HOME/src/roadmaps"`.

## Why one workspace

The roadmap stacks: the Merkle library from E-Rank becomes the airdrop of D-Rank, the allowlist of C-Rank and the membership circuit after that. If every quest is a fresh `forge init`, you rebuild the same token, the same `Ownable` and the same RPC client again and again. One Foundry project with a growing library keeps all of it in reach, and one `./q test` keeps every contract you ever wrote passing.

## Layout

```
web3-hunter/
├── foundry.toml            one Foundry project: remapping hunter/ points at src/
├── src/                    your contract library: math, tokens, access control, Merkle helpers
├── test/                   tests of the library
├── lib-ts/                 your off chain library: clients, ABIs, encoders, imported as hunter/...
├── playground/             the quest you are on right now (ignored by git)
├── quests/<rank>/<id>/     every cleared drill and quest, contracts, tests and scripts together
├── projects/<id>/          dungeons, raids and bosses: own Foundry project, Rust crate or npm package
├── data/                   shared inputs: CSVs, test vectors, ABIs, captured transactions
├── templates/              the blank quest files
├── .env.example            RPC endpoints and explorer keys only
├── q                       helper script for the playground cycle
└── q.ps1                   the same helper for PowerShell
```

## The playground cycle

1. `./q new <rank> <id>` fills the playground with a contract and a Foundry test named after the quest (`CounterContract.sol`, `CounterContract.t.sol`). Add `ts` or `py` for an off chain quest (`main.ts` or `main.py`), or `none` for an empty folder. If `ROADMAPS` points to your clone of this repository, the brief lands in `playground/QUEST.md`.
2. Work and run with `./q play`. It runs the Foundry tests it finds, then `main.ts` or `main.py`. Pass forge flags through: `./q play -vvvv --match-test test_Withdraw`.
3. When the quest is cleared, `./q save` archives the whole folder to `quests/<rank>/<id>/`, empties the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest without touching the playground. `./q load <rank>/<id>` brings it back to extend it, as many later quests ask you to.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Keys never enter the workspace.** Deploy with `cast wallet import` keystores and `--account`. `.env` holds RPC endpoints and explorer API keys, and it is ignored by git. Anvil's well known test keys are fine on Anvil and nowhere else.
- **Rule of two.** The second time you write the same contract or helper, move it into `src/` (or `lib-ts/`) with NatSpec and a test, then import it as `hunter/...`. Archived quests shrink to what is new about them.
- **The library is real code.** Pinned compiler, no compiler warnings, `forge fmt` clean, Slither triaged. `./q test` must stay green.
- **Archived quests are regression tests.** Each quest keeps its tests next to it. Every exploit you write in the security track stays in the archive as a test that the fixed version must pass.
- **Dependencies are pinned.** `forge install` with a tag, `npm install` with a lockfile. Update one dependency at a time and run `./q test`.
- **Big things get a project.** Dungeons, raids and bosses get `./q project <id>` (a Foundry project by default, `cargo` or `npm` on request). Clients, provers and nodes in other languages live there too. Promote reusable parts back into `src/` or `lib-ts/`, or publish them.
- **Other chains, other toolchains.** Anchor, Move, Cosmos SDK and Substrate quests are projects of their own kind under `projects/`; keep their build output out of git.
- **One commit per cleared quest.** The message names the quest (`Clear quest web3/reentrancy-lab`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status web3`.

## Streaming tips

- Keep an `anvil` terminal visible: viewers see every transaction you send.
- `forge test --watch` reruns the playground tests on every save; `-vvvv` traces make good live explanations.
- Never show a terminal or browser that holds a real wallet. Use a separate browser profile with test accounts only.
- `python3 system.py status web3` makes a good end of stream screen.
