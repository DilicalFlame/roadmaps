# The Vision Hunter Workspace

How to organize the code, data, experiments and reports you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/cv/workspace ~/src/vision-hunter
```

```bash
cd ~/src/vision-hunter && git init && make test
```

Without GNU make (on Windows, for example), `./make.ps1 test` in PowerShell 7 runs the same targets.

## Why one workspace

Vision programs feed each other: `pixkit` filters feed `stitch`, `camrig` calibrations feed `sfmlite` and `vslam`, `tagger` labels feed `detlab`, `forge` trains everything, `evalkit` scores everything and `edgebox` ships it. Keeping them in one repository means a B-Rank quest can import your C-Rank calibration and your D-Rank loader without copying code, and every number in a report can be traced to a commit.

## The one rule

Record only people who agreed and places where you may record. Keep personal data (faces, plates, homes, medical images) out of git and out of shared datasets unless consent and licenses allow it, and blur what a quest does not need. Attacks and fuzzing target only models and services you own.

## Layout

```
vision-hunter/
├── Makefile              runs the tests of every project, Python, C++ and Rust
├── make.ps1              the same targets for PowerShell, without make
├── projects/             one folder per long lived program, each with its own build
│   ├── pixkit/  pixcore/  pixcore-rs/  cukern/  gradlet/  forge/  datakit/
│   ├── tagger/  evalkit/  camrig/  rawlab/  stitch/  sfmlite/  vslam/  trackr/
│   └── detlab/  diffkit/  splat/  seeker/  edgebox/  ...
├── configs/              experiment configs read by forge, one file per run family
├── data/
│   ├── manifests/        small files listing images, labels, splits and checksums (in git)
│   ├── LICENSES.md       where each dataset came from and what its license allows
│   └── raw/  cache/      the large files themselves (ignored by git)
├── runs/                 checkpoints, logs and outputs of every experiment (ignored by git)
├── reports/              figures, tables and write ups that prove each quest (in git)
└── notes/                paper notes and derivations
```

## The experiment cycle

1. Write or extend the code in its project, with unit tests that run in seconds on tiny inputs: a 16x16 image, three boxes, a two view synthetic scene.
2. Describe the run in `configs/`. A run is a config plus a commit plus a data manifest; nothing else may change its result.
3. Run it with `forge` (or the project's own runner). Outputs go to `runs/<date>-<name>/` with the config, the commit, the environment and the metrics.
4. Copy the figures and the table that answer the quest into `reports/<quest-id>/`, with a short README saying which run produced them.
5. `make test` runs every project's tests. CI runs them from C-Rank on, with a GPU job once you have one.

## Data

Never commit large files. `data/manifests/` holds what you need to rebuild a dataset: file lists with checksums, labels in your `datakit` format, fixed splits. Add a line to `data/LICENSES.md` the day you download anything. Use a data versioning tool once datasets change (C-Rank: Version the Data).

## Papers

For every paper you implement, copy `notes/paper-template.md`: the numbers you want to reproduce, the details the paper leaves out, and what you chose for each. These notes become the reproduction reports of B-Rank and A-Rank.
