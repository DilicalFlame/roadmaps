# Computational Methods: Numerics, Simulation and Scientific Computing

From your first rounding error to simulations that run on whole machines: floating point and error analysis, dense and sparse linear algebra, approximation and quadrature, nonlinear equations and optimization, ODEs and dynamical systems, finite differences, finite volumes, finite elements and spectral methods, Monte Carlo and stochastic simulation, particle and molecular methods, inverse problems and uncertainty quantification, and high performance computing. Written in Python with NumPy and SciPy, C++, OpenMP, MPI and CUDA, reading Fortran, with Julia accepted throughout.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the error estimate rule, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your projects, studies, runs and reports |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess comp-methods
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
