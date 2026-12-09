# Computer Vision: Pixels, Geometry and Learned Perception

From your first pixel array to machines that see the world: image processing and computational photography, features, calibration and multiple view geometry, SLAM and 3D reconstruction, neural rendering, deep architectures, detection, generation and vision language models, data and evaluation, GPU kernels and deployment to phones, browsers and edge devices, written in Python, C++, Rust, CUDA, Triton, shaders, Swift, Kotlin and JavaScript.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the nineteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the consent rule, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your projects, data, runs and reports |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess cv
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
