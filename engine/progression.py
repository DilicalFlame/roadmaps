"""XP, levels, hunter rank, placement and quest selection."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

from .model import RANK_BY_CODE, RANKS, Quest, Roadmap

MAX_LEVEL = 100
FINAL_TITLE = "Monarch"


def level_for(xp: int, total_xp: int) -> int:
    """Level 1 at zero XP, level 100 when the whole catalog is cleared.

    The square root makes early levels cheap and late levels expensive,
    the classic leveling curve.
    """
    if total_xp <= 0 or xp <= 0:
        return 1
    if xp >= total_xp:
        return MAX_LEVEL
    return min(MAX_LEVEL - 1, 1 + int((MAX_LEVEL - 1) * math.sqrt(xp / total_xp)))


def xp_for_level(level: int, total_xp: int) -> int:
    """Smallest XP that reaches the given level."""
    if level <= 1:
        return 0
    if level >= MAX_LEVEL:
        return total_xp
    return math.ceil(total_xp * ((level - 1) / (MAX_LEVEL - 1)) ** 2)


def cumulative_levels(rm: Roadmap) -> dict[str, int]:
    """Level you reach right after clearing each quest, walking the catalog in order."""
    total = rm.total_xp
    acc = 0
    out = {}
    for q in rm.quests:
        acc += q.xp
        out[q.id] = level_for(acc, total)
    return out


def rank_level_span(rm: Roadmap) -> dict[str, tuple[int, int]]:
    total = rm.total_xp
    acc = 0
    spans = {}
    for r in RANKS:
        quests = rm.quests_in(r.code)
        if not quests:
            continue
        start = level_for(acc, total)
        acc += sum(q.xp for q in quests)
        spans[r.code] = (start, level_for(acc, total))
    return spans


def hunter_rank(rm: Roadmap, done: set[str]) -> str:
    """Your rank is the first rank whose boss you have not beaten yet."""
    for r in RANKS:
        bosses = [q for q in rm.quests_in(r.code) if q.kind == "boss"]
        if any(b.id not in done for b in bosses):
            return r.code
    return FINAL_TITLE


def rank_label(code: str) -> str:
    if code == FINAL_TITLE:
        return FINAL_TITLE
    return f"{code}-Rank {RANK_BY_CODE[code].title}"


# --------------------------------------------------------------------------
# Profile (the save file produced by the assessment)


@dataclass
class Profile:
    roadmap: str
    placement: dict[str, str | None]
    mode: str = "assessment"
    created: str = field(default_factory=lambda: date.today().isoformat())
    answers: dict[str, int] = field(default_factory=dict)  # track -> correct answers

    def save(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(self.__dict__, indent=2) + "\n", encoding="utf-8")

    @classmethod
    def load(cls, path: Path) -> "Profile":
        data = json.loads(path.read_text(encoding="utf-8"))
        return cls(**data)

    @classmethod
    def blank(cls, rm: Roadmap) -> "Profile":
        return cls(rm.id, {t.id: None for t in rm.tracks}, mode="none")


def profile_path(rm: Roadmap) -> Path:
    return rm.hunter_dir / "profile.json"


def auto_cleared(rm: Roadmap, profile: Profile) -> set[str]:
    cleared = set()
    for q in rm.quests:
        placed = profile.placement.get(q.track)
        if placed and RANK_BY_CODE[q.rank].order <= RANK_BY_CODE[placed].order:
            cleared.add(q.id)
    return cleared


@dataclass
class Selection:
    cleared: list[Quest]   # cleared by assessment
    done: list[Quest]      # completed by the hunter (from an existing log)
    issued: list[Quest]    # open quests handed out
    sealed: int            # open quests beyond the issued window

    @property
    def visible(self) -> list[Quest]:
        ids = {q.id for q in self.done} | {q.id for q in self.issued}
        return [q for q in self.all_sorted if q.id in ids]

    @property
    def all_sorted(self) -> list[Quest]:
        return sorted(self.cleared + self.done + self.issued, key=lambda q: q.number)


def select(rm: Roadmap, profile: Profile, done_ids: set[str], count: int) -> Selection:
    cleared_ids = auto_cleared(rm, profile)
    cleared, done, open_ = [], [], []
    for q in rm.quests:
        if q.id in cleared_ids:
            cleared.append(q)
        elif q.id in done_ids:
            done.append(q)
        else:
            open_.append(q)
    issued = open_[:count] if count > 0 else open_
    return Selection(cleared, done, issued, len(open_) - len(issued))
