# Your TeX lab

Every quest in this roadmap leaves something behind: a source, a PDF, a package, a pipeline. Keep all of it in one git repository, the **TeX lab**, started from [workspace/](workspace).

## Layout

```
tex-lab/
  latexmkrc              shared build settings (LuaLaTeX, build/ folder, biber, glossaries)
  Makefile               make, make Q=quests/<track>/<quest>, make check, make clean
  make.ps1               the same targets for PowerShell, without make
  texmf/tex/latex/lab/   your packages: lab.sty first, then labtype, labtikz, labplots, ...
  templates/quest/       the starting main.tex for a new quest
  quests/<track>/<quest>/main.tex
  scripts/               new-quest.sh, check-logs.sh, their .ps1 twins, and the tools you write
```

- **One folder per quest**, named after its id in the catalog (`quests/tikz/first-tikz-picture`). `scripts/new-quest.sh <track> <quest>` (or `scripts/new-quest.ps1` in PowerShell) creates it from the template.
- **One shared texmf tree.** The Makefile puts `texmf/` on `TEXINPUTS`, so every quest can `\usepackage{lab}`. When a quest says "add this to `labtikz.sty`", it goes here, and every earlier drawing picks it up. At B-Rank these files become real packages with `l3build` tests.
- **One build command.** `make` builds every quest that changed, `make check` lists warnings in every log and fails when there are any. CI runs the same two commands, ideally in a pinned TeX Live container. Without make, `./make.ps1` and `./make.ps1 check` do the same in PowerShell 7.
- **Outputs stay in `build/`** next to each `main.tex` and are ignored by git. Commit the sources, the data and the scripts that make figures, not the PDFs.

## Habits

- Read the log before you search the web. A clean log is part of done.
- Keep data next to the document that uses it, and generate tables and plots from it instead of typing numbers.
- Enable shell escape per quest in a local `latexmkrc`, never globally. Compile files you did not write only in a container or in the sandboxed build service you make in the engines track.
- Capstones reuse earlier work. When a boss names your `lab.sty`, your mockup kit or your map pipeline, extend what you already have.
- Projects that grow beyond a quest (an engraver, a map renderer, a typesetting engine) get their own repository and are linked from the quest folder.
