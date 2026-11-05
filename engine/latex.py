"""LaTeX renderer: the full codex, one book per rank and the personal hunter log.

Generated .tex files go to roadmaps/<id>/build/ and are compiled with
latexmk and XeLaTeX. The look lives in assets/latex/pixelquest.sty;
this module only emits content and a few layout macros.
"""

from __future__ import annotations

import os
import shutil
import subprocess
from pathlib import Path

from .model import ASSETS_DIR, KIND_BY_CODE, KINDS, RANK_BY_CODE, RANKS, Quest, Roadmap
from .progression import (
    Profile,
    auto_cleared,
    cumulative_levels,
    hunter_rank,
    level_for,
    rank_label,
    rank_level_span,
    select,
)
from .term import c

ELITE_RANKS = {"S", "N"}

_TEX_ESCAPES = {
    "\\": r"\textbackslash{}",
    "&": r"\&",
    "%": r"\%",
    "$": r"\$",
    "#": r"\#",
    "_": r"\_",
    "{": r"\{",
    "}": r"\}",
    "~": r"\textasciitilde{}",
    "^": r"\textasciicircum{}",
}


def _escape(text: str) -> str:
    out = "".join(_TEX_ESCAPES.get(ch, ch) for ch in text)
    while "--" in out:
        out = out.replace("--", "-{}-")
    return out


def tex(text: str) -> str:
    """Escape plain text for LaTeX. Double hyphens are split so they never become dashes.
    Spans in `backticks` are set as code, in the mono font."""
    parts = text.split("`")
    if len(parts) % 2 == 0:  # unbalanced backtick: keep it literal
        return _escape(text)
    return "".join(_escape(p) if i % 2 == 0 else rf"\pqCode{{{_escape(p)}}}" for i, p in enumerate(parts))


def _accent(rank: str) -> str:
    return "pqElite" if rank in ELITE_RANKS else "pqSys"


# --------------------------------------------------------------------------
# Building blocks


def _preamble(rm: Roadmap, theme: str, title: str) -> str:
    assets = os.path.relpath(ASSETS_DIR, rm.build_dir).replace(os.sep, "/")
    return "\n".join(
        [
            r"\documentclass{article}",
            rf"\def\pqAssets{{{assets}}}",
            *(rf"\def\pq{name}Hex{{{rm.colors[key]}}}" for key, name in (("paper", "Paper"), ("accent", "Accent")) if key in rm.colors),
            rf"\usepackage[{theme}]{{pixelquest}}",
            rf"\hypersetup{{pdftitle={{{tex(title)}}}, pdfauthor={{The System}}}}",
            rf"\renewcommand\pqRunningTitle{{{tex(rm.title.upper())}}}",
            _defs(rm),
            r"\begin{document}",
        ]
    )


def _defs(rm: Roadmap) -> str:
    """Macros the shared hand written chapters may use."""
    return "\n".join(
        [
            rf"\newcommand\pqRoadmapTitle{{{tex(rm.title)}}}",
            rf"\newcommand\pqRoadmapId{{{tex(rm.id)}}}",
            rf"\newcommand\pqQuestCount{{{rm.quest_count}}}",
            rf"\newcommand\pqTotalQuests{{{len(rm.quests)}}}",
            rf"\newcommand\pqTotalXP{{{rm.total_xp}}}",
            rf"\newcommand\pqRankTable{{{_rank_table(rm)}}}",
            rf"\newcommand\pqKindTable{{{_kind_table(rm)}}}",
            rf"\newcommand\pqTrackTable{{{_track_table(rm)}}}",
        ]
    )


def _rank_table(rm: Roadmap) -> str:
    spans = rank_level_span(rm)
    rows = []
    for r in RANKS:
        qs = rm.quests_in(r.code)
        if not qs:
            continue
        lo, hi = spans[r.code]
        theme = rm.ranks[r.code].theme if r.code in rm.ranks else ""
        color = _accent(r.code)
        rows.append(
            rf"{{\pqPixel\color{{{color}}}{r.code}}} & {tex(r.title)} & {tex(theme)} & {len(qs)} & "
            rf"{{\color{{pqGold}}{r.base_xp}}} & {lo} to {hi} \\"
        )
    head = r"{\pqLabel\color{pqDim}RANK} & {\pqLabel\color{pqDim}TITLE} & {\pqLabel\color{pqDim}THEME} & {\pqLabel\color{pqDim}QUESTS} & {\pqLabel\color{pqDim}BASE XP} & {\pqLabel\color{pqDim}LEVELS} \\"
    return r"\begin{tabular}{@{}L{12mm}L{30mm}L{42mm}L{17mm}L{18mm}L{22mm}@{}}" + head + "".join(rows) + r"\end{tabular}"


def _kind_table(rm: Roadmap) -> str:
    rows = []
    for k in KINDS:
        n = sum(1 for q in rm.quests if q.kind == k.code)
        rows.append(
            rf"\pqSprite[1.1pt]{{{k.code}}} & {{\pqLabel\bfseries {k.label.upper()}}} & x{k.multiplier} & {tex(k.effort)} & {n} \\"
        )
    head = r" & {\pqLabel\color{pqDim}KIND} & {\pqLabel\color{pqDim}XP} & {\pqLabel\color{pqDim}EFFORT} & {\pqLabel\color{pqDim}COUNT} \\"
    return r"\begin{tabular}{@{}L{9mm}L{26mm}L{12mm}L{40mm}L{16mm}@{}}" + head + "".join(rows) + r"\end{tabular}"


def _track_table(rm: Roadmap) -> str:
    rows = []
    for t in rm.tracks:
        n = sum(1 for q in rm.quests if q.track == t.id)
        rows.append(rf"{{\pqLabel\color{{pqAccent}}{tex(t.stat)}}} & {{\pqSemi {tex(t.name)}}} & {n} & {{\small {tex(t.summary)}}} \\")
    head = r"{\pqLabel\color{pqDim}STAT} & {\pqLabel\color{pqDim}TRACK} & {\pqLabel\color{pqDim}QUESTS} & {\pqLabel\color{pqDim}TRAINS} \\"
    return r"\begin{tabular}{@{}L{11mm}L{44mm}L{15mm}L{95mm}@{}}" + head + "".join(rows) + r"\end{tabular}"


def _quest(rm: Roadmap, q: Quest, level: int, checked: bool = False) -> str:
    track = rm.track_by_id[q.track].name.upper()
    env = "pqBossQuest" if q.kind == "boss" else "pqQuest"
    body = [tex(q.brief)]
    if q.skills:
        body.append(rf"\pqSkills{{{tex(' / '.join(q.skills))}}}")
    if q.stretch:
        body.append(rf"\pqBonus{{{tex(q.stretch)}}}")
    return "\n".join(
        [
            rf"\begin{{{env}}}{{{q.kind}}}{{{q.number:04d}}}{{{tex(q.title)}}}{{{q.xp}}}{{{tex(track)}}}{{{level}}}{{{1 if checked else 0}}}",
            "\n".join(body),
            rf"\end{{{env}}}",
        ]
    )


def _rank_opener(rm: Roadmap, code: str) -> str:
    r = RANK_BY_CODE[code]
    info = rm.ranks.get(code)
    qs = rm.quests_in(code)
    lo, hi = rank_level_span(rm)[code]
    boss = next((q for q in qs if q.kind == "boss"), None)
    counts = []
    for k in KINDS:
        n = sum(1 for q in qs if q.kind == k.code)
        if n:
            counts.append(rf"\pqSprite[1pt]{{{k.code}}}\,{n} {k.label.upper()}")
    lines = [
        r"\clearpage",
        rf"\pqUseAccent{{{_accent(code)}}}",
        rf"\renewcommand\pqRunningRank{{{code}-RANK GATE}}",
        r"\thispagestyle{empty}",
        rf"\phantomsection\pdfbookmark[0]{{{code}-Rank: {tex(info.theme if info else '')}}}{{rank{code}}}",
        r"\vspace*{18mm}{\centering",
        r"\pqSprite[3.4pt]{portal}\par\vspace{10mm}",
        rf"{{\pqLabel\large\color{{pqDim}}[ GATE DETECTED ]}}\par\vspace{{6mm}}",
        rf"{{\pqPixel\fontsize{{46pt}}{{50pt}}\selectfont\color{{pqAccent}}{code}}}\par\vspace{{5mm}}",
        rf"{{\pqPixel\fontsize{{14pt}}{{20pt}}\selectfont\color{{pqBright}}{tex((info.theme if info else '').upper())}}}\par\vspace{{3mm}}",
        rf"{{\pqLabel\color{{pqDim}}{tex(r.title.upper())} RANK}}\par}}\vspace{{12mm}}",
        r"\begin{pqWindow}[SYSTEM]",
        tex(info.summary if info else ""),
        r"\par\vspace{4pt}",
        rf"{{\pqLabel\color{{pqDim}}QUESTS}}\enspace {len(qs)}\pqSep{{\pqLabel\color{{pqDim}}XP}}\enspace{{\color{{pqGold}}{sum(q.xp for q in qs)}}}\pqSep{{\pqLabel\color{{pqDim}}LEVELS}}\enspace {lo} to {hi}",
        r"\par\vspace{2pt}",
        r"\enspace ".join(counts),
    ]
    if info and info.unlocks:
        lines += [r"\par\vspace{4pt}", rf"{{\pqLabel\color{{pqAccent}}REWARD}}\enspace {tex(info.unlocks)}"]
    if boss:
        lines += [r"\par\vspace{2pt}", rf"{{\pqLabel\color{{pqDanger}}CLEAR CONDITION}}\enspace Defeat \#{boss.number:04d} {tex(boss.title.replace('BOSS: ', ''))}"]
    lines += [r"\end{pqWindow}", r"\clearpage"]
    return "\n".join(lines)


def _cover(rm: Roadmap, kicker: str, window_lines: list[str], sprite: str = "portal", sprite_px: float = 4.2, compact: bool = False) -> str:
    words = rm.title.upper().split()
    # break the title into lines of at most ~12 characters for the pixel font
    title_lines, cur = [], ""
    for w in words:
        if cur and len(cur) + 1 + len(w) > 12:
            title_lines.append(cur)
            cur = w
        else:
            cur = f"{cur} {w}".strip()
    title_lines.append(cur)
    return "\n".join(
        [
            r"\pqUseAccent{pqSys}",
            r"\thispagestyle{empty}\pdfbookmark[0]{Cover}{cover}",
            r"\vspace*{%s}{\centering" % ("4mm" if compact else "14mm"),
            rf"\pqSprite[{sprite_px}pt]{{{sprite}}}\par\vspace{{{6 if compact else 12}mm}}",
            rf"{{\pqLabel\large\color{{pqAccent}}{tex(kicker)}}}\par\vspace{{7mm}}",
            r"{\pqPixel\fontsize{24pt}{36pt}\selectfont\color{pqBright}" + r"\\".join(tex(t) for t in title_lines) + r"\par}",
            r"\vspace{6mm}",
            rf"{{\pqLabel\color{{pqDim}}{tex(rm.subtitle.upper())}}}\par}}",
            r"\vspace{8mm}" if compact else r"\vfill",
            r"\begin{pqWindow}[SYSTEM]",
            "\n".join(window_lines),
            r"\end{pqWindow}",
            r"\vspace*{6mm}",
            r"\clearpage",
        ]
    )


def _chapters(rm: Roadmap) -> str:
    parts = [r"\input{chapters/system.tex}"]
    local = rm.folder / "latex"
    if local.is_dir():
        for f in sorted(local.glob("*.tex")):
            parts.append(rf"\input{{{f.name}}}")
    return "\n".join(parts)


def _rank_section(rm: Roadmap, code: str, quests: list[Quest], levels: dict[str, int], checked: set[str] = frozenset()) -> str:
    out = [_rank_opener(rm, code)]
    for q in quests:
        out.append(_quest(rm, q, levels[q.id], q.id in checked))
    return "\n\n".join(out)


# --------------------------------------------------------------------------
# Documents


def codex_tex(rm: Roadmap, theme: str) -> str:
    levels = cumulative_levels(rm)
    cover = _cover(
        rm,
        "THE COMPLETE CODEX",
        [
            rf"Gate detected: {tex(rm.title)}. Threat level E to N.",
            r"\par\vspace{3pt}",
            rf"{{\pqLabel\color{{pqDim}}QUESTS}}\enspace {len(rm.quests)}\pqSep{{\pqLabel\color{{pqDim}}TOTAL XP}}\enspace{{\color{{pqGold}}{rm.total_xp}}}\pqSep{{\pqLabel\color{{pqDim}}LEVELS}}\enspace 1 to 100",
            r"\par\vspace{3pt}",
            rf"Take the assessment and the System will issue the {rm.quest_count} quests that fit you: {{\ttfamily python3 system.py assess {tex(rm.id)}}}",
        ],
    )
    body = [_preamble(rm, theme, f"{rm.title}: Codex"), cover, _chapters(rm)]
    for r in RANKS:
        qs = rm.quests_in(r.code)
        if qs:
            body.append(_rank_section(rm, r.code, qs, levels))
    body.append(r"\end{document}")
    return "\n\n".join(body)


def rank_tex(rm: Roadmap, code: str, theme: str) -> str:
    levels = cumulative_levels(rm)
    r = RANK_BY_CODE[code]
    info = rm.ranks.get(code)
    cover = _cover(
        rm,
        f"{code}-RANK GATE: {(info.theme if info else '').upper()}",
        [
            rf"This book holds the {len(rm.quests_in(code))} quests of the {code}-Rank gate ({tex(r.title)}).",
            r"\par\vspace{3pt}",
            "The rules of the System are in the complete codex.",
        ],
        sprite="boss" if code == "N" else "portal",
    )
    body = [
        _preamble(rm, theme, f"{rm.title}: {code}-Rank"),
        cover,
        _rank_section(rm, code, rm.quests_in(code), levels),
        r"\end{document}",
    ]
    return "\n\n".join(body)


def hunter_tex(rm: Roadmap, profile: Profile, done_ids: set[str], count: int, theme: str) -> str:
    levels = cumulative_levels(rm)
    sel = select(rm, profile, done_ids, count)
    cleared = {q.id for q in sel.cleared} | {q.id for q in sel.done}
    xp = sum(rm.quest_by_id[i].xp for i in cleared)
    lvl = level_for(xp, rm.total_xp)
    rank = hunter_rank(rm, cleared)

    stats = []
    for t in rm.tracks:
        ids = [q.id for q in rm.quests if q.track == t.id]
        got = sum(1 for i in ids if i in cleared)
        frac = got / len(ids) if ids else 0
        placed = profile.placement.get(t.id)
        stats.append(
            rf"{{\pqLabel\color{{pqAccent}}{tex(t.stat)}}} & \pqBar{{150}}{{30}}{{{frac:.4f}}}{{pqAccent}} & {got}/{len(ids)} & "
            rf"{{\small {tex(t.name)}}} & {{\pqLabel\color{{pqDim}}{(placed + ' CLEARED') if placed else 'OPEN'}}} \\"
        )
    window = [
        rf"{{\pqLabel\color{{pqDim}}LEVEL}}\enspace{{\pqPixel\fontsize{{16pt}}{{20pt}}\selectfont\color{{pqGold}}{lvl}}}\hfill"
        rf"{{\pqLabel\color{{pqDim}}RANK}}\enspace{{\pqPixel\color{{pqAccent}}{tex(rank_label(rank).upper())}}}",
        r"\par\vspace{6pt}",
        rf"{{\pqLabel\color{{pqDim}}XP}}\enspace {xp} / {rm.total_xp}\pqSep{{\pqLabel\color{{pqDim}}CLEARED}}\enspace {len(cleared)} / {len(rm.quests)}"
        rf"\pqSep{{\pqLabel\color{{pqDim}}ISSUED}}\enspace {len(sel.issued)}",
        r"\par\vspace{6pt}",
        r"\begin{tabular}{@{}L{9mm}L{56mm}L{16mm}L{50mm}L{24mm}@{}}",
        *stats,
        r"\end{tabular}",
    ]
    cover = _cover(rm, "HUNTER LOG", window, sprite_px=2.4, compact=True)
    body = [_preamble(rm, theme, f"{rm.title}: Hunter Log"), cover]
    visible = {q.id for q in sel.visible}
    for r in RANKS:
        qs = [q for q in rm.quests_in(r.code) if q.id in visible]
        if qs:
            body.append(_rank_section(rm, r.code, qs, levels, checked={q.id for q in sel.done}))
    if sel.sealed:
        body.append(
            "\n".join(
                [
                    r"\clearpage\pqUseAccent{pqSys}",
                    r"\vspace*{40mm}{\centering\pqSprite[3pt]{chest}\par\vspace{10mm}",
                    r"{\pqPixel\fontsize{14pt}{20pt}\selectfont\color{pqBright}SEALED GATES}\par}\vspace{10mm}",
                    r"\begin{pqWindow}[SYSTEM]",
                    rf"{sel.sealed} more quests wait beyond this log. Clear what is here, then run "
                    rf"{{\ttfamily python3 system.py quests {tex(rm.id)}}} to refill it. Your checked boxes are kept.",
                    r"\end{pqWindow}",
                ]
            )
        )
    body.append(r"\end{document}")
    return "\n\n".join(body)


# --------------------------------------------------------------------------
# Build driver


def _compile(rm: Roadmap, tex_path: Path) -> bool:
    if not shutil.which("latexmk") or not shutil.which("xelatex"):
        print(c("[SYSTEM] latexmk or xelatex not found; .tex written but not compiled.", "gold"))
        return False
    env = dict(os.environ)
    sep = os.pathsep
    env["TEXINPUTS"] = sep.join([str(ASSETS_DIR / "latex") + "//", str(rm.folder / "latex") + "//", ""])
    cmd = ["latexmk", "-xelatex", "-interaction=nonstopmode", "-halt-on-error", "-quiet", tex_path.name]
    res = subprocess.run(cmd, cwd=tex_path.parent, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    pdf = tex_path.with_suffix(".pdf")
    if res.returncode != 0:
        print(c(f"[SYSTEM] XeLaTeX failed on {tex_path.name}. See {tex_path.with_suffix('.log')}", "red"))
        tail = "\n".join(res.stdout.splitlines()[-15:])
        print(tail)
        return False
    print(c(f"[SYSTEM] PDF ready: {pdf}", "green"))
    return True


def build(rm: Roadmap, ranks=None, profile: Profile | None = None, log: Path | None = None,
          count: int = 500, compile_pdf: bool = True, hunter_only: bool = False, theme: str = "light") -> int:
    from . import markdown

    rm.build_dir.mkdir(parents=True, exist_ok=True)
    jobs: list[tuple[str, str]] = []
    if not hunter_only:
        if ranks is None:
            jobs.append((f"{rm.id}-codex.tex", codex_tex(rm, theme)))
        for code in ranks or [r.code for r in RANKS]:
            if rm.quests_in(code):
                jobs.append((f"{rm.id}-rank-{code}.tex", rank_tex(rm, code, theme)))
    if profile is not None:
        done, _auto = markdown.parse_log(log) if log else (set(), set())
        jobs.append((f"{rm.id}-hunter.tex", hunter_tex(rm, profile, done, count, theme)))
    elif hunter_only:
        print(c(f"[SYSTEM] No profile yet. Run 'python3 system.py assess {rm.id}' first.", "red"))
        return 1

    ok = True
    for name, text in jobs:
        path = rm.build_dir / name
        path.write_text(text, encoding="utf-8")
        print(c(f"[SYSTEM] Wrote {path}", "dim"))
        if compile_pdf:
            ok = _compile(rm, path) and ok
    return 0 if ok else 1
