"""`system.py new <id>`: create the skeleton of a new roadmap.

Every placeholder contains TODO, which `lint` reports, so an unfinished
roadmap can never pass the checklist.
"""

from __future__ import annotations

import os
from pathlib import Path

from .model import RANKS, ROADMAPS_DIR

RANK_GUIDE = {
    "E": "Absolute beginner. Tools, first programs, core vocabulary. Mostly drills.",
    "D": "Fundamentals used correctly. Mostly drills and quests.",
    "C": "Real structure and real tooling. Quests, some dungeons.",
    "B": "Internals, systems, projects of days. Quests and dungeons, a few raids.",
    "A": "Professional depth. Dungeons and raids.",
    "S": "Build what others build on. Multi part raid campaigns.",
    "N": "The frontier: upstream work, research, standards, teaching. Raids.",
}

ROADMAP_TOML = '''id = "{id}"
title = "{title}"
subtitle = "TODO one line subtitle"
language = ""
quest_count = 500        # design target for the 500 rule in stats, never a cap on hunter logs

# PDF colors drawn from the field (its logo or mascot). paper is a very
# light page tint, accent a darker brand color that reads on it.
[colors]
paper = "TODO"
accent = "TODO"

# Rank themes for this field. All seven are required.
{ranks}
# Skill tracks: 8 to 14 is a good range. Every quest belongs to one.
# stat is a 3 letter label for status windows; precheck is a yes or no question.

[[track]]
id = "todo-track"
name = "TODO Track Name"
stat = "TOD"
summary = "TODO what this track trains."
precheck = "TODO Have you ever ...?"
'''

RANK_BLOCK = '''[rank.{code}]
theme = "TODO"
summary = "TODO"
unlocks = "TODO"
'''

QUEST_TOML = '''# {code}-Rank: TODO theme
# Level of this rank: {guide}
# List quests in the recommended order. Keep the boss block last.

[[quest]]
id = "{lower}-boss-todo"
title = "BOSS: TODO"
track = "todo-track"
kind = "boss"
brief = "TODO the rank exam: one project that combines everything from {code}-Rank."
skills = ["everything from {code}-Rank"]
'''

ASSESSMENT_TOML = '''# Assessment bank. Two questions per (track, gate) for every gate E, D, C, B, A
# where the track has quests. answer is the 1 based index of the right option.
# Run `python3 system.py lint {id}` to see which gates still need questions.
'''

BRIEFING_TEX = r'''% Hand written chapter, included after the shared rules of the System.

\clearpage
\pqUseAccent{pqSys}
\renewcommand\pqRunningRank{BRIEFING}
\pqChapter[chest]{BEFORE THE GATE}

\begin{pqWindow}[SYSTEM]
TODO why this field matters, in three sentences.
\end{pqWindow}

\pqSection{Equipment}
\begin{itemize}
  \item TODO tools to install, per OS.
\end{itemize}

\pqSection{The library}
\begin{itemize}
  \item TODO the few books, specs and references worth having.
\end{itemize}
'''

README_MD = '''# {title}

TODO one line pitch.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank |
| [assessment.toml](assessment.toml) | the question bank |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess {id}
```
'''

BUILD_SH = '''#!/bin/sh
# Build CATALOG.md and every PDF for this roadmap. Extra args go to system.py build.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
exec python3 "$here/../../system.py" build {id} "$@"
'''

BUILD_PS1 = '''#!/usr/bin/env pwsh
# Build CATALOG.md and every PDF for this roadmap, the PowerShell twin of build.sh.
# Extra arguments go to `system.py build`, for example: ./build.ps1 --rank B
$python = Get-Command py, python3, python -CommandType Application -ErrorAction Ignore | Select-Object -First 1
if (-not $python) {{ [Console]::Error.WriteLine('build: Python 3.11 or newer is needed'); exit 1 }}
& $python (Join-Path $PSScriptRoot '../../system.py') build {id} @args
exit $LASTEXITCODE
'''


def create(rid: str, title: str) -> Path:
    if not rid or not all(ch.islower() or ch.isdigit() or ch == "-" for ch in rid):
        raise SystemExit("roadmap id must be lowercase letters, digits and hyphens")
    folder = ROADMAPS_DIR / rid
    if folder.exists():
        raise SystemExit(f"{folder} already exists")
    (folder / "quests").mkdir(parents=True)
    (folder / "latex").mkdir()
    ranks = "\n".join(RANK_BLOCK.format(code=r.code) for r in RANKS)
    (folder / "roadmap.toml").write_text(ROADMAP_TOML.format(id=rid, title=title, ranks=ranks))
    for r in RANKS:
        (folder / "quests" / f"{r.code}.toml").write_text(
            QUEST_TOML.format(code=r.code, lower=r.code.lower(), guide=RANK_GUIDE[r.code])
        )
    (folder / "assessment.toml").write_text(ASSESSMENT_TOML.format(id=rid))
    (folder / "latex" / "briefing.tex").write_text(BRIEFING_TEX)
    (folder / "README.md").write_text(README_MD.format(id=rid, title=title))
    build = folder / "build.sh"
    build.write_text(BUILD_SH.format(id=rid))
    os.chmod(build, 0o755)
    build_ps1 = folder / "build.ps1"
    build_ps1.write_text(BUILD_PS1.format(id=rid))
    os.chmod(build_ps1, 0o755)
    return folder
