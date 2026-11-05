"""Catalog model: ranks, kinds, tracks, quests and assessment questions.

Everything a roadmap contains is loaded from TOML files inside
roadmaps/<id>/ and validated here. Nothing in this module prints or
renders; it only builds plain data objects.
"""

from __future__ import annotations

import tomllib
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ROADMAPS_DIR = ROOT / "roadmaps"
ASSETS_DIR = ROOT / "assets"


@dataclass(frozen=True)
class Rank:
    code: str
    title: str
    base_xp: int
    order: int


# Seven hunter ranks shared by every roadmap. XP doubles per rank, which
# gives the logarithmic difficulty curve its shape.
RANKS: tuple[Rank, ...] = (
    Rank("E", "Awakened", 10, 0),
    Rank("D", "Initiate", 20, 1),
    Rank("C", "Hunter", 40, 2),
    Rank("B", "Gate Breaker", 80, 3),
    Rank("A", "Elite", 160, 4),
    Rank("S", "Sovereign", 320, 5),
    Rank("N", "National Level", 640, 6),
)
RANK_BY_CODE = {r.code: r for r in RANKS}

# Ranks that the assessment is allowed to clear. S and N are never
# handed out for free: those quests are the point of the journey.
ASSESSABLE = ("E", "D", "C", "B", "A")


@dataclass(frozen=True)
class Kind:
    code: str
    label: str
    multiplier: int
    effort: str


KINDS: tuple[Kind, ...] = (
    Kind("drill", "Drill", 1, "under an hour"),
    Kind("quest", "Quest", 2, "an evening"),
    Kind("dungeon", "Dungeon", 4, "a few days"),
    Kind("raid", "Raid", 8, "weeks"),
    Kind("boss", "Boss", 10, "the rank exam"),
)
KIND_BY_CODE = {k.code: k for k in KINDS}

# Characters that must never appear in authored text.
FORBIDDEN_CHARS = {"\u2013": "en dash", "\u2014": "em dash", "\u2012": "figure dash", "\u2015": "horizontal bar"}


@dataclass
class Track:
    id: str
    name: str
    stat: str
    summary: str
    precheck: str


@dataclass
class RankInfo:
    code: str
    theme: str
    summary: str
    unlocks: str


@dataclass
class Quest:
    id: str
    title: str
    rank: str
    track: str
    kind: str
    brief: str
    skills: list[str] = field(default_factory=list)
    stretch: str = ""
    number: int = 0  # position in the full catalog, 1 based

    @property
    def xp(self) -> int:
        return RANK_BY_CODE[self.rank].base_xp * KIND_BY_CODE[self.kind].multiplier


@dataclass
class Question:
    track: str
    gate: str
    prompt: str
    options: list[str]
    answer: int  # 1 based index into options
    explain: str = ""
    code: str = ""


@dataclass
class Roadmap:
    id: str
    title: str
    subtitle: str
    language: str
    quest_count: int
    folder: Path
    tracks: list[Track]
    ranks: dict[str, RankInfo]
    quests: list[Quest]
    questions: list[Question]
    colors: dict[str, str] = field(default_factory=dict)

    @property
    def track_by_id(self) -> dict[str, Track]:
        return {t.id: t for t in self.tracks}

    @property
    def quest_by_id(self) -> dict[str, Quest]:
        return {q.id: q for q in self.quests}

    @property
    def total_xp(self) -> int:
        return sum(q.xp for q in self.quests)

    def quests_in(self, rank: str) -> list[Quest]:
        return [q for q in self.quests if q.rank == rank]

    @property
    def build_dir(self) -> Path:
        return self.folder / "build"

    @property
    def hunter_dir(self) -> Path:
        return self.folder / "hunter"


class CatalogError(Exception):
    pass


def available() -> list[str]:
    if not ROADMAPS_DIR.is_dir():
        return []
    return sorted(p.name for p in ROADMAPS_DIR.iterdir() if (p / "roadmap.toml").is_file())


def _read(path: Path) -> dict:
    try:
        with path.open("rb") as fh:
            return tomllib.load(fh)
    except tomllib.TOMLDecodeError as exc:
        raise CatalogError(f"{path}: {exc}") from exc


def load(roadmap_id: str) -> Roadmap:
    folder = ROADMAPS_DIR / roadmap_id
    meta_path = folder / "roadmap.toml"
    if not meta_path.is_file():
        known = ", ".join(available()) or "none"
        raise CatalogError(f"unknown roadmap '{roadmap_id}' (available: {known})")
    meta = _read(meta_path)

    tracks = [
        Track(
            id=t["id"],
            name=t["name"],
            stat=t.get("stat", t["id"][:3].upper()),
            summary=t.get("summary", ""),
            precheck=t.get("precheck", ""),
        )
        for t in meta.get("track", [])
    ]
    ranks = {}
    for code, info in meta.get("rank", {}).items():
        ranks[code] = RankInfo(code, info.get("theme", ""), info.get("summary", ""), info.get("unlocks", ""))

    quests: list[Quest] = []
    quest_dir = folder / "quests"
    for rank in RANKS:
        path = quest_dir / f"{rank.code}.toml"
        if not path.is_file():
            continue
        data = _read(path)
        for raw in data.get("quest", []):
            quests.append(
                Quest(
                    id=raw.get("id", ""),
                    title=raw.get("title", ""),
                    rank=rank.code,
                    track=raw.get("track", ""),
                    kind=raw.get("kind", "quest"),
                    brief=" ".join(raw.get("brief", "").split()),
                    skills=list(raw.get("skills", [])),
                    stretch=" ".join(raw.get("stretch", "").split()),
                )
            )
    for i, q in enumerate(quests, 1):
        q.number = i

    questions: list[Question] = []
    qpath = folder / "assessment.toml"
    if qpath.is_file():
        for raw in _read(qpath).get("question", []):
            questions.append(
                Question(
                    track=raw.get("track", ""),
                    gate=raw.get("gate", ""),
                    prompt=" ".join(raw.get("prompt", "").split()),
                    options=list(raw.get("options", [])),
                    answer=int(raw.get("answer", 0)),
                    explain=" ".join(raw.get("explain", "").split()),
                    code=raw.get("code", "").strip("\n"),
                )
            )

    return Roadmap(
        id=meta.get("id", roadmap_id),
        title=meta["title"],
        subtitle=meta.get("subtitle", ""),
        language=meta.get("language", ""),
        quest_count=int(meta.get("quest_count", 500)),
        folder=folder,
        tracks=tracks,
        ranks=ranks,
        quests=quests,
        questions=questions,
        colors={k: str(v).lstrip("#").upper() for k, v in meta.get("colors", {}).items()},
    )


def lint(rm: Roadmap) -> list[str]:
    """Return a list of problems. An empty list means the catalog is clean."""
    problems: list[str] = []
    track_ids = {t.id for t in rm.tracks}

    def check_text(where: str, text: str) -> None:
        if "TODO" in text:
            problems.append(f"{where}: still contains a TODO placeholder")
        for ch, name in FORBIDDEN_CHARS.items():
            if ch in text:
                problems.append(f"{where}: contains an {name}, use a hyphen, comma or colon instead")

    check_text("roadmap.toml", " ".join([rm.title, rm.subtitle]))
    for t in rm.tracks:
        check_text(f"track {t.id}", " ".join([t.name, t.summary, t.precheck]))
        if not t.precheck:
            problems.append(f"track {t.id}: missing precheck question")
    for code, info in rm.ranks.items():
        if code not in RANK_BY_CODE:
            problems.append(f"rank section '{code}' is not a valid rank")
        check_text(f"rank {code}", " ".join([info.theme, info.summary, info.unlocks]))
    for r in RANKS:
        if r.code not in rm.ranks:
            problems.append(f"roadmap.toml: missing [rank.{r.code}] section")
    for key in ("paper", "accent"):
        if key not in rm.colors:
            problems.append(f"roadmap.toml: missing [colors] {key}, a 6 digit hex like \"F2F5FA\"")
    for key, value in rm.colors.items():
        if key not in ("paper", "accent"):
            problems.append(f"roadmap.toml: unknown [colors] key '{key}', only paper and accent")
        elif len(value) != 6 or any(c not in "0123456789ABCDEF" for c in value):
            problems.append(f"roadmap.toml: [colors] {key} = '{value}' is not a 6 digit hex color")

    seen: dict[str, Quest] = {}
    for q in rm.quests:
        where = f"quest {q.rank}/{q.id or '#' + str(q.number)}"
        if not q.id:
            problems.append(f"{where}: missing id")
        elif q.id in seen:
            problems.append(f"{where}: duplicate id, first used in rank {seen[q.id].rank}")
        else:
            seen[q.id] = q
        if q.id and not all(c.islower() or c.isdigit() or c == "-" for c in q.id):
            problems.append(f"{where}: id must be lowercase letters, digits and hyphens")
        if not q.title:
            problems.append(f"{where}: missing title")
        if q.track not in track_ids:
            problems.append(f"{where}: unknown track '{q.track}'")
        if q.kind not in KIND_BY_CODE:
            problems.append(f"{where}: unknown kind '{q.kind}'")
        if len(q.brief) < 20:
            problems.append(f"{where}: brief is missing or too short")
        check_text(where, " ".join([q.title, q.brief, q.stretch, *q.skills]))

    for r in RANKS:
        if rm.quests and not any(q.rank == r.code and q.kind == "boss" for q in rm.quests):
            problems.append(f"rank {r.code}: has no boss quest")

    for i, qu in enumerate(rm.questions, 1):
        where = f"question {i} ({qu.track}/{qu.gate})"
        if qu.track not in track_ids:
            problems.append(f"{where}: unknown track")
        if qu.gate not in ASSESSABLE:
            problems.append(f"{where}: gate must be one of {', '.join(ASSESSABLE)}")
        if len(qu.options) < 2:
            problems.append(f"{where}: needs at least two options")
        if not 1 <= qu.answer <= len(qu.options):
            problems.append(f"{where}: answer index out of range")
        if len(set(qu.options)) != len(qu.options):
            problems.append(f"{where}: duplicate options")
        check_text(where, " ".join([qu.prompt, qu.explain, qu.code, *qu.options]))

    for tex_file in sorted((rm.folder / "latex").glob("*.tex")):
        check_text(f"latex/{tex_file.name}", tex_file.read_text(encoding="utf-8"))

    # every assessable gate that has quests should have at least one question
    if rm.questions:
        asked = {(qu.track, qu.gate) for qu in rm.questions}
        for t in rm.tracks:
            for code in ASSESSABLE:
                has_quests = any(q.track == t.id and q.rank == code for q in rm.quests)
                if has_quests and (t.id, code) not in asked:
                    problems.append(f"assessment: no question for track {t.id} at gate {code}")
    return problems
