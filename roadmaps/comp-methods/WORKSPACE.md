# The Numerics Hunter Workspace

How to organize the code, studies, runs and reports you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/comp-methods/workspace ~/src/numerics-hunter
```

```bash
cd ~/src/numerics-hunter && git init && make test
```

Without GNU make (on Windows, for example), `./make.ps1 test` in PowerShell 7 runs the same targets.

## Why one workspace

Numerical programs feed each other: `densela` and `sparsela` solve the systems `fdlab`, `femto` and `flowsim` assemble, `odekit` steps them in time, `optkit` and `assim` wrap all of them in optimization and inference loops, `convkit` proves their orders and `benchkit` times them. Keeping them in one repository means a B-Rank solver can import your C-Rank preconditioner and your D-Rank convergence harness without copying code, and every number in a report can be traced to a commit.

## The one rule

A number without an error estimate is not a result. Every report states how it was verified: an exact or manufactured solution, an observed order, a confidence interval or a comparison with an independent code.

## Layout

```
numerics-hunter/
├── Makefile              runs the tests of every project, Python, C++ and Julia
├── make.ps1              the same targets for PowerShell, without make
├── projects/             one folder per long lived program, each with its own build
│   ├── numkit/  numcore/  convkit/  benchkit/  densela/  sparsela/  odekit/
│   └── fdlab/  flowsim/  femto/  mcarlo/  mdsim/  optkit/  assim/  ...
├── studies/              one folder per numerical experiment: config, run script, README
├── data/                 small reference solutions, benchmark values and validation data
│   └── raw/  cache/      large downloads (ignored by git)
├── runs/                 outputs of every study run (ignored by git)
├── reports/              convergence plots, tables and write ups that prove each quest (in git)
└── notes/                method notes, derivations and paper reproductions
```

## The study cycle

1. Write or extend the code in its project, with unit tests that run in seconds: a 2x2 system, eight grid points, a hundred samples.
2. Describe the experiment in `studies/<name>/config.toml`. A run is a config plus a commit plus the environment; nothing else may change its result.
3. Run it. Outputs go to `runs/<date>-<name>/` with the config, the commit, package versions, the machine and the timing.
4. Copy the plots and tables that answer the quest into `reports/<quest-id>/`, with a short README naming the run that produced them and the error estimate of every number.
5. `make test` runs every project's tests. CI runs them from D-Rank on, convergence tests included, and nightly scaling runs from A-Rank on.

## Tests that numerical code needs

- **Unit tests** with tolerances derived from the method, never `==` on floats.
- **Convergence tests** that refine and assert the observed order is within a margin of the expected one.
- **Regression tests** against stored outputs, refreshed only with a recorded reason.
- **Statistical tests** for Monte Carlo code, with a fixed seed and a failure probability you chose.
- **Performance tests** with `benchkit`, compared against the noise of earlier runs.

## Parallel and cluster work

Keep job scripts next to their study in `studies/<name>/`, one per machine. Record the module list or Spack environment in the run directory. Never commit scheduler output or large result files; copy only the plots and tables into `reports/`.

## Methods and papers

For every method or paper you implement, copy `notes/method-template.md`: what the theory promises, what you measured, the details the source leaves out and where the method breaks. These notes become the reproduction reports of B-Rank and the papers of N-Rank.
