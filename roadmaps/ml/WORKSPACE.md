# The ML Hunter Workspace

How to organize the code, data, experiments and reports you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/ml/workspace ~/src/ml-hunter
```

```bash
cd ~/src/ml-hunter && git init && make test
```

Without GNU make (on Windows, for example), `./make.ps1 test` in PowerShell 7 runs the same targets.

## Why one workspace

The programs of this roadmap feed each other: `numlab` underpins `learnkit` and `ember`, `datayard` feeds every model, `foundry` trains `iris`, `quill`, `bloom` and `echo`, `scorecard` scores all of them, `scout` and `steward` turn `quill` into a system, `kern` speeds up `foundry` and `relay`, `conveyor` ships it and `lens` explains it. Keeping them in one repository means a B-Rank quest can import your D-Rank loader and your C-Rank harness without copying code, and every number in a report can be traced to a commit.

## The one rule

Use data you are allowed to use and record its license the day you download it. Keep personal data out of git and out of shared datasets unless consent allows it, and clone a voice or a face only with that person's consent. Attacks (adversarial examples, jailbreaks, prompt injection, extraction, poisoning) target only models and agents you own, followed by the fix and a regression test.

## Layout

```
ml-hunter/
├── Makefile              runs the tests of every project, Python, C++ and Rust
├── make.ps1              the same targets for PowerShell, without make
├── projects/             one folder per long lived program, each with its own build
│   ├── numlab/  learnkit/  datayard/  scorecard/  ember/  foundry/
│   ├── iris/  glyph/  quill/  scout/  steward/  bloom/  echo/
│   └── arena/  curator/  kern/  relay/  conveyor/  lens/  ...
├── configs/              experiment configs read by foundry, one file per run family
├── data/
│   ├── manifests/        small files listing examples, splits and checksums (in git)
│   ├── LICENSES.md       where each dataset came from and what its license allows
│   └── raw/  cache/      the large files themselves (ignored by git)
├── runs/                 checkpoints, logs and outputs of every experiment (ignored by git)
├── reports/              figures, tables and write ups that prove each quest (in git)
└── notes/                paper notes and derivations
```

## The experiment cycle

1. Write or extend the code in its project, with unit tests that run in seconds on tiny inputs: a ten row table, a batch of four, a two layer model, a 64 token corpus.
2. Describe the run in `configs/`. A run is a config plus a commit plus a data manifest; nothing else may change its result.
3. Run it with `foundry` (or the project's own runner) over at least three seeds. Outputs go to `runs/<date>-<name>/` with the config, the commit, the environment and the metrics.
4. Score it with `scorecard`, then copy the figures and the table that answer the quest into `reports/<quest-id>/`, with a short README saying which runs produced them and the spread over seeds.
5. `make test` runs every project's tests. CI runs them from C-Rank on, with a GPU job once you have one.

## Data and models

Never commit large files: datasets, checkpoints, safetensors, GGUF and ONNX files stay in `data/raw/`, `data/cache/` or `runs/`. `data/manifests/` holds what you need to rebuild a dataset: file lists with checksums, labels, fixed splits and the tokenizer used. Add a line to `data/LICENSES.md` the day you download anything, model weights included. Use a data versioning tool once datasets change (D-Rank: Data Versioning).

## Compute

Note the hardware and the cost of every run in its folder. Before a rented GPU run, run the same config for a few steps locally, overfit one batch, and estimate memory and time with your own calculator. Save checkpoints often enough that a preempted machine loses minutes, not hours.

## Papers

For every paper you implement, copy `notes/paper-template.md`: the numbers you want to reproduce, the details the paper leaves out, and what you chose for each. These notes become the reproduction reports of B-Rank and A-Rank.
