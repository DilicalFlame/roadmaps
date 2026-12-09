# Proof Systems and Lean: Logic, Type Theory and Formal Mathematics

From your first proof by hand to machine checked mathematics at the research frontier: informal proof craft, propositional and first order logic, Lean 4 as a language and a prover, tactics and proof engineering, type theory from the lambda calculus to the calculus of inductive constructions and univalence, Mathlib and library design, algebra, analysis, discrete mathematics and foundations formalized, proof theory and metamathematics, metaprogramming, automated reasoning with SAT, SMT and superposition, kernels and other proof assistants, program verification, proof complexity and interactive proofs, and machine learning for proving. Written in Lean 4 with Mathlib, with engines in any language and Rocq, Isabelle and Agda for comparison.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the seventeen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | the briefing chapter: the checking rule, languages, equipment, library and the programs that grow |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your Lean library, engines, notes and blueprints |
| [workspace/](workspace) | a ready to copy Lake workspace template |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess lean
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.
