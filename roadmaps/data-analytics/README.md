# Data Analytics: Statistics, Tools, Visualization and Big Data

From your first spreadsheet cell to the research frontier of statistics and data science: probability, descriptive statistics, inference, regression, GLMs and survival, Bayesian statistics, simulation, experiments, causal inference, forecasting, multivariate methods, surveys, machine learning and clustering; Excel and Google Sheets, the command line, Python, NumPy, pandas, Polars, DuckDB, Arrow, R, SQL, SAS, Stata, SPSS and Julia; data formats, compression, acquisition, cleaning, quality, governance and privacy; visualization design, matplotlib to D3, scientific visualization, Power BI, Tableau, Grafana and data apps; metrics, storytelling, pipelines, warehouses, OLAP engines, Spark and streaming; and text, geospatial, network, product, financial, optimization and domain analytics. It is the largest roadmap in the repository, by request: 4573 quests in 53 tracks.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fifty three skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: a number is a claim, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your projects, analyses, data and reports |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess data-analytics
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
