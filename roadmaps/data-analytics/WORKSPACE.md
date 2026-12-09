# The Data Analytics Hunter Workspace

How to organize the code, data, analyses and reports you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/data-analytics/workspace ~/src/analytics-hunter
```

```bash
cd ~/src/analytics-hunter && git init && make test
```

Without GNU make (on Windows, for example), `./make.ps1 test` in PowerShell 7 runs the same targets.

## Why one workspace

Analytics work feeds itself: `shop` is the dataset most quests analyze, `statlib` and `rstat` compute their statistics, `sqlbook` holds the queries, `pipe` loads the warehouse that dashboards read, `expkit` and `forecast` turn analyses into tools, and `chartlab` sets the style of every chart. Keeping them in one repository means a B-Rank causal study can reuse your C-Rank cleaning functions and your D-Rank `shop` generator without copying code, and every number in a report can be traced to a commit and a data version.

## The one rule

A number is a claim, so prove it. Every reported number is reproducible from raw data with one command, carries its uncertainty, and is checked a second way: by hand on a small case, in a second tool, on simulated data with a known answer or against a published figure.

## Layout

```
analytics-hunter/
├── Makefile              runs the tests of every project and rebuilds every analysis
├── make.ps1              the same targets for PowerShell, without make
├── projects/             one folder per long lived library or tool, each with its own tests
│   ├── shop/  statlib/  rstat/  sqlbook/  chartlab/  expkit/  forecast/
│   └── pipe/  fmtlab/  squeeze/  minicol/  ...
├── analyses/             one folder per analysis: question, code, outputs manifest
├── data/                 never in git
│   ├── raw/              downloaded or generated data, read only, with SOURCES.md
│   ├── processed/        outputs of code, rebuilt at will
│   └── external/         large public datasets fetched by script
├── reports/              memos, charts and tables that answer each quest (in git)
└── notes/                method notes, derivations and paper reproductions
```

## The analysis cycle

1. Copy `notes/analysis-template.md` into `analyses/<quest-id>/README.md` and write the question, the decision it informs and the data you need before writing code.
2. Record every dataset in `data/raw/SOURCES.md` with its URL, access date, license and checksum.
3. Write the analysis as code (a script, a Quarto document or a notebook that runs top to bottom). Check row counts and totals after every join and filter.
4. Validate the method: a hand computed case, a second tool, or a simulation with a known answer.
5. Put the memo, charts and tables that answer the quest in `reports/<quest-id>/`, with the commit and data version they came from.
6. `make test` runs every project's tests; from C-Rank on, CI reruns the analyses and fails when a key number changes without a reason.

## Tests that analytics code needs

- **Unit tests** for statistics and cleaning functions, with tolerances for floats and edge cases such as empty input, NaN and ties.
- **Reference tests** that compare your implementations with SciPy, statsmodels, R or published results.
- **Simulation tests** that check coverage and error rates of intervals and tests on data with a known truth.
- **Data tests** on every pipeline step: schema, uniqueness, referential integrity, freshness and reconciled totals.
- **Snapshot tests** on key report numbers, so that a change is always a deliberate one.

## Data hygiene

Raw data is read only. Personal data stays out of git and out of shared folders, is minimized to what the question needs, and is deleted when the work is done. Secrets live in environment variables, never in code. Scrape only what a site's terms and robots.txt allow, and attack only data and systems you own.

## Methods and papers

For every method or paper you implement, write a short note in `notes/`: what it promises, what you measured, the details the source leaves out and where it breaks. These notes become the reproductions of A-Rank and the papers of N-Rank.
