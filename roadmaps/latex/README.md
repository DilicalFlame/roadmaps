# LaTeX: Typesetting, Drawing and Publishing Anything

From your first compile to engines, fonts and standards of national level: every kind of document, drawing and publication that TeX can make, and the tools underneath.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the forty skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your TeX lab while you play |
| [workspace/](workspace) | a ready to copy lab template (latexmkrc, Makefile, lab.sty) |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess latex
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## What this roadmap is

LaTeX is not only A4 papers. This roadmap covers everything TeX can typeset or draw, in **2799 quests across 40 tracks**:

- **Foundations**: engines and workflow, text and typography, classes and page formats of any size or shape, mathematics, tables and data driven content, code and software docs.
- **Drawing**: TikZ and PGF, mathematical figures and geometry, software and systems diagrams, electronics and circuits, technical drawing and CAD, plots, infographics, illustration and generative art, animation.
- **Screens and the web**: UI mockups and design systems kept in sync with CSS, LaTeX on the web (SVG, HTML, MathJax, WASM), ebooks and reflowable output, presentations and posters.
- **Fields**: chemistry, physics and life sciences, music notation, books and journals, bibliographies and indexes, languages and linguistics (right to left, CJK, Indic, critical editions), legal and government documents, business documents, teaching and exams, games and puzzles, crafts and paper projects, cartography, GIS and geodata.
- **Production and internals**: print production and paper engineering, interactive and accessible PDF, TeX programming (expl3 and Lua), automation and toolchains, package and class development, font engineering, ConTeXt and other TeX systems, and TeX internals.

Everything lives in one **TeX lab** whose shared packages (`lab.sty`, then `labtype`, `labtikz`, `labplots`, `labui`, `labmap` and more) grow rank by rank until they are released packages. The high ranks build the tools other typesetters use: a layout engine, a math renderer, a diagram compiler, a music engraver, a map renderer, a PDF library, a font family and a typesetting engine of your own.

## The ranks

| Rank | Theme | What you reach |
|------|-------|----------------|
| E | First Compile | A clean PDF of any everyday document, and a log you can read |
| D | The Preamble | Correct, good looking documents of almost any kind from templates you understand |
| C | Boxes and Glue | Reusable house styles, data driven documents, web, ebook and print output |
| B | The Macro Dungeon | Classes, libraries, pipelines and tested packages others import |
| A | The Output Routine | Professional production: books, design systems, atlases, accessible and print ready PDF |
| S | The Engine Room | Engines, compilers, renderers and platforms other typesetters build on |
| N | Beyond the Page | Upstream work, research, standards and teaching |

## Shell escape

Some quests need shell escape (minted, LilyPond, PythonTeX). Enable it per project and compile files you did not write only in a container. Security quests are about your own build setup: break it, fix it, add a test.
