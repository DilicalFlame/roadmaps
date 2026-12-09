# Machine Learning and Deep Learning: From Zero to Intelligent Systems

From your first array to models that read, see, speak, reason and act: the mathematics, probability and optimization underneath, classical and Bayesian learning, neural networks and your own autograd framework, training craft, vision, OCR and document AI, sequences, NLP, transformers, language models and their alignment, retrieval and agents, generative and diffusion models, speech, multimodal and self supervised learning, graphs, reinforcement learning, recommenders, distributed training, GPU kernels, inference and edge deployment, MLOps, interpretability, safety and ML for science.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the thirty seven skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the one rule, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your projects, data, runs and reports |
| [workspace/](workspace) | a ready to copy workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess ml
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
