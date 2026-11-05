"""The interactive assessment.

For every track the System first asks a yes or no precheck. If you have
never touched the area, the track is skipped. Otherwise it climbs the
gates E, D, C, B, A. Each gate asks a few questions; miss one and the
climb stops there. Your placement in a track is the highest gate you
passed, and every quest at or below that rank in that track is cleared
for you.
"""

from __future__ import annotations

import random

from .model import ASSESSABLE, RANK_BY_CODE, Question, Roadmap
from .progression import Profile
from .term import ask, c, window, wrap

DONT_KNOW = "I don't know"


def _gates_for(rm: Roadmap, track: str) -> list[str]:
    return [g for g in ASSESSABLE if any(q.track == track and q.rank == g for q in rm.quests)]


def _ask_question(qu: Question, index: int, rng: random.Random) -> bool:
    print()
    print(c(f"  Q{index}. ", "bold") + qu.prompt)
    if qu.code:
        print()
        for line in qu.code.splitlines():
            print(c("      " + line, "gold"))
    print()
    order = list(range(len(qu.options)))
    rng.shuffle(order)
    choices = [qu.options[i] for i in order] + [DONT_KNOW]
    for n, text in enumerate(choices, 1):
        print(f"    {c(str(n), 'blue')}) {text}")
    while True:
        raw = ask(c("  > ", "blue")).strip()
        if raw.isdigit() and 1 <= int(raw) <= len(choices):
            pick = int(raw)
            break
        print(c(f"    Type a number from 1 to {len(choices)}.", "dim"))
    correct = pick <= len(order) and order[pick - 1] == qu.answer - 1
    if correct:
        print(c("    [CORRECT]", "green"))
    else:
        print(c("    [MISSED] ", "red") + "Answer: " + qu.options[qu.answer - 1])
        if qu.explain:
            print(c(wrap(qu.explain, 4), "dim"))
    return correct


def _yes(prompt: str) -> bool:
    while True:
        raw = ask(f"  {prompt} {c('[y/n]', 'blue')} ").strip().lower()
        if raw in ("y", "yes"):
            return True
        if raw in ("n", "no"):
            return False


def run_quiz(rm: Roadmap, per_gate: int = 2, seed: int | None = None) -> Profile:
    rng = random.Random(seed)
    print(
        window(
            "SYSTEM",
            [
                f"A gate has opened: {rm.title}.",
                "The System will now measure your strength, one track at a time.",
                c("Pick \"I don't know\" instead of guessing.", "gold"),
                "A lucky guess only hands you quests you cannot clear.",
            ],
        )
    )
    placement: dict[str, str | None] = {}
    answers: dict[str, int] = {}
    qnum = 0
    for t in rm.tracks:
        print()
        print(c(f"== {t.name.upper()} ", "blue", "bold") + c(f"[{t.stat}]", "dim"))
        print(c(wrap(t.summary, 2), "dim"))
        placement[t.id] = None
        answers[t.id] = 0
        gates = _gates_for(rm, t.id)
        if not gates:
            print(c("  No assessable gates in this track.", "dim"))
            continue
        if not _yes(t.precheck):
            print(c("  [SYSTEM] Track sealed at the start. Every quest stays open.", "dim"))
            continue
        for gate in gates:
            pool = [qu for qu in rm.questions if qu.track == t.id and qu.gate == gate]
            if not pool:
                break
            rng.shuffle(pool)
            print(c(f"\n  -- Gate {gate} --", "purple"))
            passed = True
            for qu in pool[:per_gate]:
                qnum += 1
                if _ask_question(qu, qnum, rng):
                    answers[t.id] += 1
                else:
                    passed = False
                    break
            if not passed:
                break
            placement[t.id] = gate
            print(c(f"  [SYSTEM] Gate {gate} cleared in {t.name}.", "green"))
        verdict = f"{placement[t.id]}-Rank cleared" if placement[t.id] else "starting from E"
        print(c(f"  Placement: {verdict}", "gold"))
    return Profile(rm.id, placement, mode="assessment", answers=answers)


def run_declare(rm: Roadmap) -> Profile:
    print(
        window(
            "SYSTEM",
            [
                "Declaration mode. For every track, name the highest rank whose",
                "quests you could clear without learning anything new.",
                "Valid answers: none, " + ", ".join(ASSESSABLE),
            ],
        )
    )
    placement: dict[str, str | None] = {}
    for t in rm.tracks:
        while True:
            raw = ask(f"  {t.name} {c('[none/' + '/'.join(ASSESSABLE) + ']', 'blue')} ").strip().upper()
            if raw in ("", "NONE", "N0", "0"):
                placement[t.id] = None
                break
            if raw in ASSESSABLE:
                placement[t.id] = raw
                break
    return Profile(rm.id, placement, mode="declared")


def parse_assignments(rm: Roadmap, spec: str) -> Profile:
    """Parse 'core=C,memory=D' into a profile. Unlisted tracks stay unplaced."""
    placement: dict[str, str | None] = {t.id: None for t in rm.tracks}
    for part in filter(None, (p.strip() for p in spec.split(","))):
        if "=" not in part:
            raise SystemExit(f"bad assignment '{part}', expected track=RANK")
        key, val = (s.strip() for s in part.split("=", 1))
        val = val.upper()
        targets = list(placement) if key in ("*", "all") else [key]
        for k in targets:
            if k not in placement:
                raise SystemExit(f"unknown track '{k}'. Tracks: {', '.join(placement)}")
            if val in ("NONE", ""):
                placement[k] = None
            elif val in ASSESSABLE and val in RANK_BY_CODE:
                placement[k] = val
            else:
                raise SystemExit(f"rank for {k} must be none or one of {', '.join(ASSESSABLE)}")
    return Profile(rm.id, placement, mode="declared")
