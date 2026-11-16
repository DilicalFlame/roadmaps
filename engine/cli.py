"""Command line interface of the System."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from . import arsenal, assess, markdown, model
from .model import KINDS, RANK_BY_CODE, RANKS, CatalogError
from .progression import (
    Profile,
    auto_cleared,
    hunter_rank,
    level_for,
    profile_path,
    rank_label,
    rank_level_span,
    select,
    xp_for_level,
)
from .term import bar, c, window


def _log_path(rm, given: str | None) -> Path:
    """The hunter log to use. The default one is first synced with its arsenal copy,
    so boxes checked in arsenal/hunter/<id>.md count as well."""
    if given:
        return Path(given)
    log = arsenal.default_log(rm)
    if arsenal.pull_log(rm, log):
        print(c(f"[SYSTEM] Picked up the newer log from {arsenal.log_copy(rm).relative_to(model.ROOT)}", "dim"))
    return log


def _load_profile(rm, given: str | None) -> Profile:
    path = Path(given) if given else profile_path(rm)
    if path.is_file():
        return Profile.load(path)
    print(c(f"[SYSTEM] No profile found at {path}. Run 'python3 system.py assess {rm.id}' first.", "gold"))
    print(c("         Issuing quests from the very beginning.", "dim"))
    return Profile.blank(rm)


# --------------------------------------------------------------------------


def cmd_list(args) -> int:
    for rid in model.available():
        rm = model.load(rid)
        print(f"{c(rid, 'blue', 'bold'):<20} {rm.title}  {c(f'({len(rm.quests)} quests)', 'dim')}")
    return 0


def cmd_stats(args) -> int:
    rm = model.load(args.roadmap)
    spans = rank_level_span(rm)
    kinds = [k.code for k in KINDS]
    head = f"{'rank':<6}" + "".join(f"{k:>9}" for k in kinds) + f"{'total':>8}{'xp':>9}  levels"
    print(c(head, "bold"))
    for r in RANKS:
        qs = rm.quests_in(r.code)
        if not qs:
            continue
        row = f"{r.code:<6}" + "".join(f"{sum(1 for q in qs if q.kind == k):>9}" for k in kinds)
        lo, hi = spans[r.code]
        print(row + f"{len(qs):>8}{sum(q.xp for q in qs):>9}  {lo} to {hi}")
    print(c(f"{'all':<6}" + " " * 9 * len(kinds) + f"{len(rm.quests):>8}{rm.total_xp:>9}", "bold"))
    print()
    head = f"{'track':<14}" + "".join(f"{r.code:>6}" for r in RANKS) + f"{'total':>8}{'questions':>11}"
    print(c(head, "bold"))
    for t in rm.tracks:
        row = f"{t.id:<14}" + "".join(f"{sum(1 for q in rm.quests if q.track == t.id and q.rank == r.code):>6}" for r in RANKS)
        nq = sum(1 for qu in rm.questions if qu.track == t.id)
        print(row + f"{sum(1 for q in rm.quests if q.track == t.id):>8}{nq:>11}")
    print()
    print(c("open quests left if placed at the same rank in every track", "bold"))
    parts = []
    for code in model.ASSESSABLE:
        order = RANK_BY_CODE[code].order
        left = sum(1 for q in rm.quests if RANK_BY_CODE[q.rank].order > order)
        mark = "ok" if left >= rm.quest_count else f"below {rm.quest_count}"
        parts.append(f"{code}: {left} ({mark})")
    print("  " + "   ".join(parts))
    return 0


def cmd_new(args) -> int:
    from . import scaffold

    folder = scaffold.create(args.roadmap, args.title)
    print(c(f"[SYSTEM] New gate created: {folder}", "green"))
    print("         Fill every TODO, then run: python3 system.py lint " + args.roadmap)
    return 0


def cmd_lint(args) -> int:
    ids = model.available() if args.roadmap == "all" else [args.roadmap]
    bad = 0
    for rid in ids:
        rm = model.load(rid)
        problems = model.lint(rm)
        if problems:
            bad += len(problems)
            print(c(f"[{rid}] {len(problems)} problem(s)", "red"))
            for p in problems:
                print("  " + p)
        else:
            print(c(f"[{rid}] clean: {len(rm.quests)} quests, {len(rm.questions)} questions", "green"))
    return 1 if bad else 0


def _write_log(rm, profile: Profile, log: Path, count: int = 0) -> None:
    done, _auto = markdown.parse_log(log)
    sel = select(rm, profile, done, count)
    log.parent.mkdir(parents=True, exist_ok=True)
    log.write_text(markdown.render_log(rm, profile, sel), encoding="utf-8")
    if log == arsenal.default_log(rm):
        arsenal.push_log(rm, log)
    print(c(f"[SYSTEM] Hunter log written: {log}", "green"))
    held = f", {sel.sealed} held back by --count" if sel.sealed else ""
    print(
        f"         {len(sel.cleared)} cleared by assessment, {len(sel.done)} completed, "
        f"{len(sel.issued)} open{held}."
    )


def cmd_assess(args) -> int:
    rm = model.load(args.roadmap)
    if args.set is not None:
        profile = assess.parse_assignments(rm, args.set)
    elif args.declare:
        profile = assess.run_declare(rm)
    else:
        profile = assess.run_quiz(rm, per_gate=args.per_gate, seed=args.seed)
    path = Path(args.profile) if args.profile else profile_path(rm)
    profile.save(path)

    cleared = auto_cleared(rm, profile)
    xp = sum(q.xp for q in rm.quests if q.id in cleared)
    lvl = level_for(xp, rm.total_xp)
    lines = []
    for t in rm.tracks:
        placed = profile.placement.get(t.id)
        lines.append(f"{t.name:<32} {c(placed + '-Rank' if placed else 'unranked', 'gold')}")
    lines += ["", f"Quests cleared by assessment: {len(cleared)}", f"Starting XP: {xp}   Starting level: {c(str(lvl), 'gold', 'bold')}"]
    print()
    print(window("ASSESSMENT COMPLETE", lines))
    print(c(f"[SYSTEM] Profile saved: {path}", "green"))
    _write_log(rm, profile, _log_path(rm, args.log), args.count or 0)
    return 0


def cmd_quests(args) -> int:
    rm = model.load(args.roadmap)
    profile = _load_profile(rm, args.profile)
    _write_log(rm, profile, _log_path(rm, args.log), args.count or 0)
    return 0


def cmd_status(args) -> int:
    rm = model.load(args.roadmap)
    log = _log_path(rm, args.log)
    if not log.is_file():
        print(c(f"[SYSTEM] No hunter log at {log}. Run 'python3 system.py assess {rm.id}'.", "red"))
        return 1
    done, auto = markdown.parse_log(log)
    known = rm.quest_by_id
    cleared = {i for i in done | auto if i in known}
    xp = sum(known[i].xp for i in cleared)
    total = rm.total_xp
    lvl = level_for(xp, total)
    nxt = xp_for_level(lvl + 1, total) if lvl < 100 else total
    prev = xp_for_level(lvl, total)
    rank = hunter_rank(rm, cleared)
    frac = (xp - prev) / (nxt - prev) if nxt > prev else 1.0
    lines = [
        f"NAME   {c('Hunter', 'bold')}            ROADMAP  {rm.title}",
        f"LEVEL  {c(str(lvl), 'gold', 'bold'):<24}  RANK     {c(rank_label(rank), 'purple' if rank in ('S', 'N', 'Monarch') else 'blue')}",
        f"XP     {xp} / {total}",
        f"NEXT   {bar(frac)} {nxt - xp} XP to level {min(100, lvl + 1)}",
        f"CLEAR  {len(cleared)} / {len(rm.quests)} quests  ({len(done & cleared)} by hand, {len(auto & cleared)} by assessment)",
        f"OPEN   {len(rm.quests) - len(cleared)} quests ahead",
        "",
        c("STATS", "bold"),
    ]
    for t in rm.tracks:
        ids = [q.id for q in rm.quests if q.track == t.id]
        got = sum(1 for i in ids if i in cleared)
        lines.append(f"{t.stat:<5} {bar(got / len(ids) if ids else 0, 20)} {got:>4}/{len(ids):<4} {t.name}")
    if rank != "Monarch":
        bosses = [q for q in rm.quests_in(rank) if q.kind == "boss" and q.id not in cleared]
        if bosses:
            lines += ["", c("RANK UP", "bold") + f"  defeat #{bosses[0].number:04d} {bosses[0].title}"]
    print(window("STATUS", lines))
    return 0


def cmd_show(args) -> int:
    rm = model.load(args.roadmap)
    key = args.quest.lstrip("#")
    q = rm.quest_by_id.get(key)
    if q is None and key.isdigit():
        n = int(key)
        q = next((x for x in rm.quests if x.number == n), None)
    if q is None:
        print(c(f"No quest '{args.quest}' in {rm.id}.", "red"))
        return 1
    kind = model.KIND_BY_CODE[q.kind]
    lines = [
        c(f"#{q.number:04d} {q.title}", "bold"),
        f"{rank_label(q.rank)} · {kind.label} ({kind.effort}) · {q.xp} XP · {rm.track_by_id[q.track].name}",
        f"id: {q.id}",
        "",
        q.brief,
    ]
    if q.skills:
        lines += ["", "Skills: " + ", ".join(q.skills)]
    if q.stretch:
        lines += ["", "Bonus: " + q.stretch]
    print(window("QUEST", lines, "red" if q.kind == "boss" else "blue"))
    return 0


def cmd_build(args) -> int:
    rm = model.load(args.roadmap)
    problems = model.lint(rm)
    if problems:
        print(c(f"[SYSTEM] Catalog has {len(problems)} problem(s). Run 'python3 system.py lint {rm.id}'.", "red"))
        if not args.force:
            return 1
    catalog = rm.folder / "CATALOG.md"
    catalog.write_text(markdown.render_catalog(rm), encoding="utf-8")
    print(c(f"[SYSTEM] Catalog written: {catalog}", "green"))
    if args.markdown_only:
        return 0
    from . import latex

    profile = None
    log = _log_path(rm, args.log)
    ppath = Path(args.profile) if args.profile else profile_path(rm)
    if ppath.is_file():
        profile = Profile.load(ppath)
    ranks = [args.rank.upper()] if args.rank else None
    return latex.build(rm, ranks=ranks, profile=profile, log=log, compile_pdf=not args.no_pdf,
                       hunter_only=args.hunter_only, rebuild=args.rebuild, jobs=args.jobs)


def cmd_arsenal(args) -> int:
    return arsenal.run(args)


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="system.py", description="The System: assessment, quest logs and codex builds for every roadmap.")
    sub = p.add_subparsers(dest="cmd", required=True)

    s = sub.add_parser("list", help="list available roadmaps")
    s.set_defaults(fn=cmd_list)

    s = sub.add_parser("new", help="scaffold a new roadmap folder full of TODOs")
    s.add_argument("roadmap", help="id, lowercase with hyphens, e.g. rust or linear-algebra")
    s.add_argument("--title", required=True, help='full title, e.g. "The Rust Programming Language"')
    s.set_defaults(fn=cmd_new)

    s = sub.add_parser("stats", help="quest counts per rank, kind and track")
    s.add_argument("roadmap")
    s.set_defaults(fn=cmd_stats)

    s = sub.add_parser("lint", help="validate a roadmap catalog (or 'all')")
    s.add_argument("roadmap")
    s.set_defaults(fn=cmd_lint)

    s = sub.add_parser("assess", help="take the assessment, save your profile and write your hunter log")
    s.add_argument("roadmap")
    s.add_argument("--declare", action="store_true", help="declare your rank per track instead of answering questions")
    s.add_argument("--set", metavar="SPEC", help="non interactive placement, e.g. 'core=C,memory=D' or 'all=E'")
    s.add_argument("--per-gate", type=int, default=2, help="questions asked per gate (default 2)")
    s.add_argument("--seed", type=int, help="random seed for question order")
    s.add_argument("--profile", help="profile path (default roadmaps/<id>/hunter/profile.json)")
    s.add_argument("--log", help="hunter log path (default roadmaps/<id>/hunter/HUNTER_LOG.md)")
    s.add_argument("--count", type=int, help="optional cap on open quests in the log (default: no cap, every open quest)")
    s.set_defaults(fn=cmd_assess)

    s = sub.add_parser("quests", help="write or refill your hunter log from the saved profile")
    s.add_argument("roadmap")
    s.add_argument("--profile")
    s.add_argument("--log")
    s.add_argument("--count", type=int, help="optional cap on open quests in the log (default: no cap)")
    s.set_defaults(fn=cmd_quests)

    s = sub.add_parser("status", help="show your status window from the checked boxes in your log")
    s.add_argument("roadmap")
    s.add_argument("--log")
    s.set_defaults(fn=cmd_status)

    s = sub.add_parser("show", help="print one quest by id or catalog number")
    s.add_argument("roadmap")
    s.add_argument("quest")
    s.set_defaults(fn=cmd_show)

    s = sub.add_parser("build", help="write CATALOG.md and build the PDF codex")
    s.add_argument("roadmap")
    s.add_argument("--rank", help="only build the book of one rank (plus the catalog)")
    s.add_argument("--no-pdf", action="store_true", help="write the .tex files but do not run XeLaTeX")
    s.add_argument("--markdown-only", action="store_true", help="only write CATALOG.md")
    s.add_argument("--hunter-only", action="store_true", help="only build your personal hunter log PDF")
    s.add_argument("--profile")
    s.add_argument("--log")
    s.add_argument("--force", action="store_true", help="build even if lint finds problems")
    s.add_argument("--rebuild", action="store_true", help="recompile every PDF, even the ones that are up to date")
    s.add_argument("--jobs", type=int, help="PDFs compiled in parallel (default: one per CPU)")
    s.set_defaults(fn=cmd_build)

    s = sub.add_parser("arsenal", help="build every roadmap's books and hunter logs, gathered in arsenal/")
    s.add_argument("--only", metavar="IDS", help="comma separated roadmap ids (default: all)")
    s.add_argument("--jobs", type=int, help="PDFs compiled in parallel (default: one per CPU)")
    s.add_argument("--rebuild", action="store_true", help="recompile every PDF, ignoring the cache")
    s.add_argument("--no-pdf", action="store_true", help="skip PDFs: only hunter logs, catalogs and the index")
    s.add_argument("--no-assess", action="store_true", help="never ask questions; existing logs are refreshed and kept")
    s.add_argument("--regenerate", metavar="IDS", help="retake the assessment of these roadmaps (comma separated); "
                   "without it only roadmaps with no hunter log are asked about")
    s.set_defaults(fn=cmd_arsenal)

    args = p.parse_args(argv)
    try:
        return args.fn(args)
    except CatalogError as exc:
        print(c(f"[SYSTEM] {exc}", "red"), file=sys.stderr)
        return 2
    except KeyboardInterrupt:
        print(c("\n[SYSTEM] Interrupted. Nothing was saved.", "red"))
        return 130
