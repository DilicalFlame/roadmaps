"""Markdown renderers: the full catalog and the personal hunter log."""

from __future__ import annotations

import re
from datetime import date
from pathlib import Path

from .model import KIND_BY_CODE, RANKS, Quest, Roadmap
from .progression import (
    Profile,
    Selection,
    hunter_rank,
    level_for,
    rank_label,
    rank_level_span,
)

ITEM_RE = re.compile(r"^\s*[-*] \[([ xX])\] .*<!-- q:([a-z0-9-]+)( auto)? -->\s*$")


def esc(text: str) -> str:
    """Escape authored text so Markdown shows it literally."""
    for ch in "\\`*_":
        text = text.replace(ch, "\\" + ch)
    return text.replace("<", "&lt;")


def _item(rm: Roadmap, q: Quest, checked: bool = False, auto: bool = False) -> str:
    kind = KIND_BY_CODE[q.kind].label.upper()
    track = rm.track_by_id[q.track].name
    box = "x" if checked else " "
    line = f"- [{box}] **#{q.number:04d} {esc(q.title)}** · `{kind}` · {q.xp} XP · _{track}_<br>{esc(q.brief)}"
    if q.stretch:
        line += f" **Bonus:** {esc(q.stretch)}"
    marker = f"q:{q.id} auto" if auto else f"q:{q.id}"
    return f"{line} <!-- {marker} -->"


def _rank_heading(rm: Roadmap, code: str, spans: dict[str, tuple[int, int]]) -> list[str]:
    info = rm.ranks.get(code)
    lo, hi = spans.get(code, (1, 1))
    theme = f": {info.theme}" if info and info.theme else ""
    lines = [f"## {code}-Rank Gate{theme}", ""]
    lines.append(f"> **[SYSTEM]** Gate {code} opened. Levels {lo} to {hi}.")
    if info and info.summary:
        lines.append(f"> {info.summary}")
    lines.append("")
    return lines


def _track_table(rm: Roadmap) -> list[str]:
    lines = ["| Track | Stat | Quests | What it trains |", "|---|---|---|---|"]
    for t in rm.tracks:
        n = sum(1 for q in rm.quests if q.track == t.id)
        lines.append(f"| {t.name} | {t.stat} | {n} | {t.summary} |")
    return lines + [""]


def _rank_table(rm: Roadmap, spans) -> list[str]:
    lines = ["| Rank | Theme | Quests | XP | Levels |", "|---|---|---|---|---|"]
    for r in RANKS:
        qs = rm.quests_in(r.code)
        if not qs:
            continue
        lo, hi = spans[r.code]
        theme = rm.ranks[r.code].theme if r.code in rm.ranks else ""
        lines.append(f"| {r.code} | {theme} | {len(qs)} | {sum(q.xp for q in qs)} | {lo} to {hi} |")
    return lines + [""]


def render_catalog(rm: Roadmap) -> str:
    spans = rank_level_span(rm)
    out = [
        f"# {rm.title}: Quest Catalog",
        "",
        f"> Generated from `quests/*.toml` by `python3 system.py build {rm.id}`. Edit the TOML files, not this file.",
        "",
        f"The complete catalog: **{len(rm.quests)} quests** worth **{rm.total_xp} XP**. "
        f"You do not have to walk all of it: run `python3 system.py assess {rm.id}` and the System "
        f"clears what you already know and hands you every quest still ahead of you.",
        "",
        *_rank_table(rm, spans),
        *_track_table(rm),
    ]
    for r in RANKS:
        qs = rm.quests_in(r.code)
        if not qs:
            continue
        out += _rank_heading(rm, r.code, spans)
        out += [_item(rm, q) for q in qs]
        out.append("")
    return "\n".join(out)


def _bar(fraction: float, width: int = 20) -> str:
    filled = round(max(0.0, min(1.0, fraction)) * width)
    return "█" * filled + "░" * (width - filled)


def render_log(rm: Roadmap, profile: Profile, sel: Selection) -> str:
    spans = rank_level_span(rm)
    total = rm.total_xp
    done_ids = {q.id for q in sel.cleared} | {q.id for q in sel.done}
    xp = sum(q.xp for q in sel.cleared) + sum(q.xp for q in sel.done)
    lvl = level_for(xp, total)
    rank = hunter_rank(rm, done_ids)

    out = [
        f"# Hunter Log: {rm.title}",
        "",
        f"> **[SYSTEM]** Assessment complete on {profile.created}. "
        f"{len(sel.cleared)} quests cleared by assessment, {len(sel.issued) + len(sel.done)} quests ahead of you.",
        "> Check a box when you clear a quest, then run "
        f"`python3 system.py status {rm.id}` to see your level.",
        "",
        "| Level | Rank | XP | Cleared |",
        "|---|---|---|---|",
        f"| {lvl} | {rank_label(rank)} | {xp} / {total} | {len(done_ids)} / {len(rm.quests)} |",
        "",
        "### Placement",
        "",
        "| Track | Placed above | Cleared |",
        "|---|---|---|",
    ]
    for t in rm.tracks:
        placed = profile.placement.get(t.id)
        n_all = sum(1 for q in rm.quests if q.track == t.id)
        n_clear = sum(1 for q in sel.cleared if q.track == t.id)
        out.append(f"| {t.name} | {placed + '-Rank' if placed else 'none'} | `{_bar(n_clear / n_all if n_all else 0, 10)}` {n_clear}/{n_all} |")
    out.append("")

    cleared_ids = {q.id for q in sel.cleared}
    visible_ids = {q.id for q in sel.visible}
    for r in RANKS:
        in_rank = rm.quests_in(r.code)
        cleared = [q for q in in_rank if q.id in cleared_ids]
        visible = [q for q in in_rank if q.id in visible_ids]
        if not cleared and not visible:
            continue
        out += _rank_heading(rm, r.code, spans)
        for q in visible:
            out.append(_item(rm, q, checked=q in sel.done))
        if cleared:
            out += [
                "",
                "<details>",
                f"<summary>{len(cleared)} quests cleared by assessment ({sum(q.xp for q in cleared)} XP)</summary>",
                "",
                *[_item(rm, q, checked=True, auto=True) for q in cleared],
                "",
                "</details>",
            ]
        out.append("")
    if sel.sealed:
        out += [
            "## Sealed Gates",
            "",
            f"> **[SYSTEM]** {sel.sealed} more quests wait beyond this log because it was capped with `--count`. "
            f"Run `python3 system.py quests {rm.id}` without it to list them all. Your checked boxes are kept.",
            "",
        ]
    out.append(f"<sub>Generated {date.today().isoformat()} by the System.</sub>")
    return "\n".join(out) + "\n"


def parse_log(path: Path) -> tuple[set[str], set[str]]:
    """Return (done_ids, auto_ids) from a hunter log."""
    done, auto = set(), set()
    if not path.is_file():
        return done, auto
    for line in path.read_text(encoding="utf-8").splitlines():
        m = ITEM_RE.match(line)
        if not m or m.group(1) == " ":
            continue
        (auto if m.group(3) else done).add(m.group(2))
    return done, auto
