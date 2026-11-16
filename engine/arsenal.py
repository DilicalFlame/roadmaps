"""The arsenal: one command that builds every roadmap and gathers the results.

    python3 system.py arsenal

1. Every catalog is read and linted, CATALOG.md files are refreshed.
2. Every codex and rank book is planned. Books whose sources did not change
   since their last build are skipped; the rest start compiling at once, in
   parallel, in the background.
3. While they compile, the hunter phase walks the roadmaps one by one and asks
   whether you want to face each assessment (or regenerate an existing log).
   Each finished log queues its personal hunter PDF.
4. A live board follows the remaining builds.
5. Everything is mirrored into arsenal/ at the repository root (ignored by
   git), with an INDEX.md that links every book and log.

The per roadmap folders roadmaps/<id>/build/ and roadmaps/<id>/hunter/ stay
the source of truth. The arsenal copy of a hunter log may be edited too: the
newer copy wins and is synced back by arsenal, status and quests.
"""

from __future__ import annotations

import os
import queue
import shutil
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

from . import assess, latex, markdown, model
from .model import RANKS, CatalogError, Roadmap
from .progression import Profile, hunter_rank, level_for, profile_path, rank_label, select
from .term import ask, c, window

ARSENAL_DIR = model.ROOT / "arsenal"
SPINNER = "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"


# --------------------------------------------------------------------------
# Hunter log sync between roadmaps/<id>/hunter/ and arsenal/hunter/


def default_log(rm: Roadmap) -> Path:
    return rm.hunter_dir / "HUNTER_LOG.md"


def log_copy(rm: Roadmap) -> Path:
    return ARSENAL_DIR / "hunter" / f"{rm.id}.md"


def pull_log(rm: Roadmap, log: Path) -> bool:
    """Take the arsenal copy of a log when it is newer, so checks made there count."""
    src = log_copy(rm)
    if not src.is_file():
        return False
    if log.is_file():
        if src.read_bytes() == log.read_bytes() or src.stat().st_mtime <= log.stat().st_mtime:
            return False
    log.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, log)
    return True


def push_log(rm: Roadmap, log: Path) -> None:
    """Mirror a log into the arsenal, if the arsenal has been built on this machine."""
    if not ARSENAL_DIR.is_dir() or not log.is_file():
        return
    dst = log_copy(rm)
    if dst.is_file() and dst.read_bytes() == log.read_bytes():
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(log, dst)


def _body(text: str) -> str:
    """A log without its generation date, to tell real changes from a new day."""
    return "\n".join(line for line in text.splitlines() if not line.startswith("<sub>Generated "))


def write_log(rm: Roadmap, profile: Profile, log: Path, count: int = 0) -> tuple[bool, object]:
    """Regenerate a log from a profile, keeping every checked box. Writes only on real change."""
    done, _auto = markdown.parse_log(log)
    sel = select(rm, profile, done, count)
    text = markdown.render_log(rm, profile, sel)
    old = log.read_text(encoding="utf-8") if log.is_file() else None
    if old is not None and _body(old) == _body(text):
        return False, sel
    log.parent.mkdir(parents=True, exist_ok=True)
    log.write_text(text, encoding="utf-8")
    return True, sel


@dataclass
class LogSummary:
    level: int
    rank: str
    by_hand: int
    cleared: int
    open: int


def summarize_log(rm: Roadmap, log: Path) -> LogSummary | None:
    if not log.is_file():
        return None
    done, auto = markdown.parse_log(log)
    known = rm.quest_by_id
    cleared = {i for i in done | auto if i in known}
    xp = sum(known[i].xp for i in cleared)
    return LogSummary(level_for(xp, rm.total_xp), hunter_rank(rm, cleared), len(done & cleared), len(cleared), len(rm.quests) - len(cleared))


# --------------------------------------------------------------------------
# Parallel builder


@dataclass
class Lane:
    """Build state of one roadmap."""
    rm: Roadmap
    total: int = 0
    cached: int = 0
    built: int = 0
    failed: int = 0
    running: list[str] = field(default_factory=list)

    @property
    def finished(self) -> int:
        return self.cached + self.built + self.failed


class Builder:
    def __init__(self, jobs: int, rebuild: bool, enabled: bool, compile_pdf: bool):
        self.pool = ThreadPoolExecutor(max_workers=jobs)
        self.rebuild = rebuild
        self.enabled = enabled          # False with --no-pdf: nothing is planned at all
        self.compile_pdf = compile_pdf  # False without XeLaTeX: .tex files are written only
        self.lock = threading.Lock()
        self.lanes: dict[str, Lane] = {}
        self.failures: list[latex.Result] = []
        self.events: queue.Queue = queue.Queue()
        self.futures = []
        self.started = time.monotonic()

    def lane(self, rm: Roadmap) -> Lane:
        with self.lock:
            return self.lanes.setdefault(rm.id, Lane(rm))

    def submit(self, docs: list[latex.Doc]) -> None:
        """Queue documents, biggest first. Fresh ones are counted as cached at once."""
        if not self.enabled:
            return
        for doc in sorted(docs, key=lambda d: -d.weight):
            doc.write()
            if not self.compile_pdf:
                continue
            lane = self.lane(doc.rm)
            with self.lock:
                lane.total += 1
                if not self.rebuild and doc.fresh():
                    lane.cached += 1
                    continue
            self.futures.append(self.pool.submit(self._work, doc))

    def _work(self, doc: latex.Doc) -> None:
        lane = self.lanes[doc.rm.id]
        with self.lock:
            lane.running.append(doc.label)
        result = latex.compile_doc(doc, detach=True)
        with self.lock:
            lane.running.remove(doc.label)
            if result.ok:
                lane.built += 1
            else:
                lane.failed += 1
                self.failures.append(result)
        self.events.put(result)

    def totals(self) -> tuple[int, int, int, int, int]:
        with self.lock:
            lanes = list(self.lanes.values())
            return (
                sum(l.total for l in lanes),
                sum(l.finished for l in lanes),
                sum(l.built for l in lanes),
                sum(l.cached for l in lanes),
                sum(l.failed for l in lanes),
            )

    def busy(self) -> bool:
        return any(not f.done() for f in self.futures)

    def stop(self) -> None:
        self.pool.shutdown(wait=False, cancel_futures=True)
        latex.kill_running()


# --------------------------------------------------------------------------
# Live board


def _n(count: int, word: str) -> str:
    return f"{count} {word}{'' if count == 1 else 's'}"


def _clock(seconds: float) -> str:
    m, s = divmod(int(seconds), 60)
    return f"{m:02d}:{s:02d}"


def _plain_bar(fraction: float, w: int) -> tuple[str, int]:
    filled = round(max(0.0, min(1.0, fraction)) * w)
    return c("█" * filled, "blue") + c("░" * (w - filled), "dim"), w


class Board:
    """Redraws a block of lines in place on a terminal; prints plain lines otherwise."""

    def __init__(self, builder: Builder):
        self.b = builder
        self.tty = sys.stdout.isatty()
        self.drawn = 0
        self.tick = 0

    def run(self) -> None:
        if self.tty:
            sys.stdout.write("\033[?25l")
        try:
            while True:
                busy = self.b.busy()
                self._drain()
                if self.tty:
                    self._draw()
                if not busy:
                    break
                time.sleep(0.12)
                self.tick += 1
            self._drain()
            if self.tty:
                self._draw()
        finally:
            if self.tty:
                sys.stdout.write("\033[?25h")
                sys.stdout.flush()

    def _drain(self) -> None:
        while True:
            try:
                r = self.b.events.get_nowait()
            except queue.Empty:
                return
            if not self.tty:
                total, finished, *_ = self.b.totals()
                state = c("built", "green") if r.ok else c("FAILED", "red")
                print(f"[{finished:>4}/{total}] {r.doc.rm.id} {r.doc.label}: {state} in {r.seconds:.0f}s", flush=True)

    def _lines(self) -> list[str]:
        cols = shutil.get_terminal_size((100, 40)).columns - 1
        rows = shutil.get_terminal_size((100, 40)).lines
        total, finished, built, cached, failed = self.b.totals()
        elapsed = time.monotonic() - self.b.started
        spin = c(SPINNER[self.tick % len(SPINNER)], "gold") if finished < total else c("✓", "green")
        bar, _ = _plain_bar(finished / total if total else 1, 24)
        head = [
            f"{spin} {c('ARSENAL', 'bold')}  {bar} {finished}/{total} books   {_clock(elapsed)}",
            f"  {c(str(built), 'green')} compiled · {cached} up to date · "
            + c(f"{failed} failed", "red" if failed else "dim"),
        ]
        with self.b.lock:
            lanes = [(l.rm.id, l.total, l.finished, l.failed, list(l.running)) for l in self.b.lanes.values()]
        lanes.sort()
        idw = max((len(i) for i, *_ in lanes), default=4)
        done_lanes = [x for x in lanes if x[2] >= x[1]]
        show = lanes if len(lanes) + 4 <= rows else [x for x in lanes if x[2] < x[1]]
        out = [*head, ""]
        for rid, tot, fin, fail, running in show:
            bar, _ = _plain_bar(fin / tot if tot else 1, 12)
            prefix_len = 2 + idw + 1 + 12 + 1 + 9 + 1
            if fail:
                state = c(f"{fail} failed", "red")
            elif fin >= tot:
                state = c("ready", "green")
            elif running:
                text = ", ".join(running)
                room = max(4, cols - prefix_len)
                state = c(text if len(text) <= room else text[: room - 3] + "...", "gold")
            else:
                state = c("queued", "dim")
            out.append(f"  {rid:<{idw}} {bar} {fin:>4}/{tot:<4} {state}")
        if show is not lanes and done_lanes:
            out.append(c(f"  {len(done_lanes)} roadmaps ready", "dim"))
        return out

    def _draw(self) -> None:
        lines = self._lines()
        buf = []
        if self.drawn:
            buf.append(f"\033[{self.drawn}F")
        for line in lines:
            buf.append("\033[2K" + line + "\n")
        for _ in range(self.drawn - len(lines)):  # clear leftovers when the board shrinks
            buf.append("\033[2K\n")
        extra = max(0, self.drawn - len(lines))
        if extra:
            buf.append(f"\033[{extra}F")
        self.drawn = len(lines)
        sys.stdout.write("".join(buf))
        sys.stdout.flush()


# --------------------------------------------------------------------------
# Hunter phase


@dataclass
class HunterTally:
    new: int = 0
    regenerated: int = 0
    refreshed: int = 0
    restored: int = 0
    kept: int = 0
    skipped: int = 0


def _question_budget(rm: Roadmap, per_gate: int = 2) -> int:
    return sum(len(assess._gates_for(rm, t.id)) * per_gate for t in rm.tracks)


def _choose(prompt: str, keys: str, default: str) -> str:
    while True:
        raw = ask(prompt).strip().lower()[:1] or default
        if raw in keys:
            return raw
        print(c(f"    Type one of: {', '.join(keys)}, or press Enter.", "dim"))


def hunter_phase(rms: list[Roadmap], builder: Builder, interactive: bool, tally: HunterTally,
                 regenerate: set[str] = frozenset()) -> None:
    """Settle every hunter log, asking only where a decision is really needed.

    Without --regenerate, only gates with no log and no saved profile are asked
    about. A log that went missing but still has its profile is rebuilt from it
    silently, and existing logs are kept (refreshed if the catalog changed).
    With --regenerate ids, only those gates are asked about, and nothing else.
    """
    states = []
    for rm in rms:
        log = default_log(rm)
        if pull_log(rm, log):
            print(c(f"[SYSTEM] {rm.id}: picked up the newer log from {log_copy(rm).relative_to(model.ROOT)}", "dim"))
        ppath = profile_path(rm)
        profile = Profile.load(ppath) if ppath.is_file() else None
        states.append((rm, log, ppath, profile, summarize_log(rm, log)))

    if regenerate:
        ask_ids = [rm.id for rm, *_ in states if rm.id in regenerate]
    else:
        ask_ids = [rm.id for rm, _log, _p, profile, summary in states if summary is None and profile is None]
    asking = interactive and bool(ask_ids)
    if asking:
        total, _finished, _built, cached, _failed = builder.totals()
        head = (f"Retaking the assessment of {', '.join(ask_ids)}."
                if regenerate else
                f"{len(ask_ids)} of {len(rms)} gates have no hunter log yet. Every other log is kept.")
        busy = [f"Meanwhile {total - cached} books compile in the background ({cached} already up to date)."] if total - cached else []
        print()
        print(window("HUNTER LOGS", [
            head,
            *busy,
            "",
            f"{c('y', 'blue')}      answer the questions     {c('d', 'blue')}  declare your ranks instead",
            f"{c('Enter', 'blue')}  skip this gate           {c('q', 'blue')}  no more questions at all",
            "Checked boxes always survive. Ctrl+C during a deck abandons that deck.",
        ]))
    elif interactive and not regenerate:
        print(c("[SYSTEM] No questions needed: every gate is assessed. To retake one: python3 system.py arsenal --regenerate <id>", "dim"))

    n = 0
    for rm, log, ppath, profile, summary in states:
        mode = ""
        if asking and rm.id in ask_ids:
            n += 1
            print()
            print(c(f" [{n}/{len(ask_ids)}] ", "dim") + c(rm.title, "bold"))
            if summary:
                print(c(f"         hunter log: level {summary.level} · {rank_label(summary.rank)} · "
                        f"{summary.by_hand} cleared by hand · {summary.open} open", "dim"))
                question = "         Retake it? [y/d/Enter keeps/q] "
            else:
                print(c(f"         no hunter log yet · {len(rm.tracks)} tracks · up to {_question_budget(rm)} questions", "dim"))
                question = "         Face this gate? [y/d/Enter skips/q] "
            pick = _choose(c(question, "blue"), "ydnq", "n")
            if pick == "q":
                asking = False
                print(c("         No more questions.", "dim"))
            elif pick in "yd":
                mode = pick
        if mode:
            try:
                profile = assess.run_quiz(rm) if mode == "y" else assess.run_declare(rm)
            except KeyboardInterrupt:
                print(c("\n[SYSTEM] Deck abandoned. Nothing saved for this gate; no more questions.", "red"))
                asking = False
                profile = Profile.load(ppath) if ppath.is_file() else None
                mode = ""
            else:
                profile.save(ppath)
        if profile is not None:
            changed, sel = write_log(rm, profile, log)
            if mode:
                if summary:
                    tally.regenerated += 1
                else:
                    tally.new += 1
                print(c(f"[SYSTEM] {rm.id}: hunter log written, {len(sel.cleared)} cleared by assessment, "
                        f"{len(sel.issued)} open quests, none held back.", "green"))
            elif summary is None:
                tally.restored += 1
                print(c(f"[SYSTEM] {rm.id}: hunter log was missing, rebuilt from the saved profile.", "green"))
            elif changed:
                tally.refreshed += 1
            else:
                tally.kept += 1
            builder.submit(latex.plan(rm, profile=profile, log=log, books=False))
        elif summary:
            tally.kept += 1
        else:
            tally.skipped += 1


# --------------------------------------------------------------------------
# Organizing the arsenal folder


def _mirror(src: Path, dst: Path) -> None:
    if not src.is_file():
        return
    if dst.is_file():
        a, b = src.stat(), dst.stat()
        if a.st_size == b.st_size and int(a.st_mtime) == int(b.st_mtime):
            return
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)


def organize(rms: list[Roadmap]) -> Path:
    ARSENAL_DIR.mkdir(exist_ok=True)
    keep: set[Path] = set()
    rows = []
    for rm in rms:
        b = rm.build_dir
        pairs = [(b / f"{rm.id}-codex.pdf", ARSENAL_DIR / "codex" / f"{rm.id}.pdf")]
        pairs += [(b / f"{rm.id}-rank-{r.code}.pdf", ARSENAL_DIR / "ranks" / rm.id / f"{r.code}.pdf") for r in RANKS]
        pairs.append((b / f"{rm.id}-hunter.pdf", ARSENAL_DIR / "hunter" / f"{rm.id}.pdf"))
        for src, dst in pairs:
            if src.is_file():
                _mirror(src, dst)
                keep.add(dst)
        log = default_log(rm)
        pull_log(rm, log)
        push_log(rm, log)
        rows.append(_index_row(rm, log))
    for sub in ("codex", "ranks", "hunter"):
        root = ARSENAL_DIR / sub
        if not root.is_dir():
            continue
        for pdf in root.rglob("*.pdf"):
            if pdf not in keep:
                pdf.unlink()
        for d in sorted((p for p in root.rglob("*") if p.is_dir()), reverse=True):
            if not any(d.iterdir()):
                d.rmdir()
    index = ARSENAL_DIR / "INDEX.md"
    index.write_text(_index(rows), encoding="utf-8")
    return index


def _link(label: str, path: Path) -> str:
    return f"[{label}]({path.relative_to(ARSENAL_DIR).as_posix()})" if path.is_file() else ""


def _index_row(rm: Roadmap, log: Path) -> str:
    s = summarize_log(rm, log)
    hunter = f"{rank_label(s.rank)}, level {s.level}" if s else "not assessed"
    open_ = f"{s.open} / {len(rm.quests)}" if s else f"{len(rm.quests)}"
    ranks = " ".join(filter(None, (_link(r.code, ARSENAL_DIR / "ranks" / rm.id / f"{r.code}.pdf") for r in RANKS)))
    logs = " · ".join(filter(None, (_link("md", log_copy(rm)), _link("pdf", ARSENAL_DIR / "hunter" / f"{rm.id}.pdf"))))
    return f"| {rm.title} | {hunter} | {open_} | {_link('codex', ARSENAL_DIR / 'codex' / f'{rm.id}.pdf')} | {ranks} | {logs} |"


def _index(rows: list[str]) -> str:
    return "\n".join([
        "# Arsenal",
        "",
        f"> **[SYSTEM]** Gathered {date.today().isoformat()} by `python3 system.py arsenal`. "
        "Run it again at any time: only books whose sources changed are recompiled.",
        "",
        "Every book and hunter log of this repository in one place. This folder is ignored by git.",
        "You may check boxes in `hunter/<id>.md` here: the newer copy of a log is synced back into "
        "`roadmaps/<id>/hunter/` by `arsenal`, `status` and `quests`.",
        "",
        "| Roadmap | Hunter | Open quests | Codex | Rank books | Hunter log |",
        "|---|---|---|---|---|---|",
        *rows,
        "",
        "Layout: `codex/<id>.pdf` complete codices, `ranks/<id>/<rank>.pdf` one book per rank, "
        "`hunter/<id>.md` and `hunter/<id>.pdf` personal logs.",
        "",
    ])


# --------------------------------------------------------------------------
# The command


def run(args) -> int:
    started = time.monotonic()
    ids = model.available()
    def parse(spec: str | None) -> list[str] | None:
        wanted = [s.strip() for s in (spec or "").split(",") if s.strip()]
        unknown = [w for w in wanted if w not in ids]
        if unknown:
            print(c(f"[SYSTEM] Unknown roadmap(s): {', '.join(unknown)}. Available: {', '.join(ids)}", "red"))
            return None
        return wanted

    only, regen = parse(args.only), parse(args.regenerate)
    if only is None or regen is None:
        return 2
    if regen and (args.no_assess or not sys.stdin.isatty()):
        print(c("[SYSTEM] --regenerate asks questions, so it needs an interactive terminal and no --no-assess.", "red"))
        return 2
    if only:
        ids = only + [r for r in regen if r not in only]
    regenerate = set(regen)

    tty = sys.stdout.isatty()
    clear = "\r\033[2K" if tty else ""  # wipe the transient "Reading" line before real output
    print(c(f"[SYSTEM] Reading {_n(len(ids), 'catalog')}...", "dim"), end="\r" if tty else "\n", flush=True)
    rms: list[Roadmap] = []
    for rid in ids:
        try:
            rm = model.load(rid)
        except CatalogError as exc:
            print(clear + c(f"[SYSTEM] {rid}: {exc}. Skipped.", "red"))
            continue
        problems = model.lint(rm)
        if problems:
            print(clear + c(f"[SYSTEM] {rid}: {len(problems)} lint problem(s), skipped. Run 'python3 system.py lint {rid}'.", "red"))
            continue
        catalog = rm.folder / "CATALOG.md"
        text = markdown.render_catalog(rm)
        if not catalog.is_file() or catalog.read_text(encoding="utf-8") != text:
            catalog.write_text(text, encoding="utf-8")
            print(clear + c(f"[SYSTEM] {rid}: CATALOG.md refreshed.", "gold"))
        rms.append(rm)

    compile_pdf = not args.no_pdf
    if compile_pdf and not latex.tex_available():
        print(clear + c("[SYSTEM] latexmk or xelatex not found: books are written as .tex but not compiled.", "gold"))
        compile_pdf = False

    builder = Builder(args.jobs or latex.default_jobs(), args.rebuild, not args.no_pdf, compile_pdf)
    builder.submit([d for rm in rms for d in latex.plan(rm)] if builder.enabled else [])
    total, _f, _b, cached, _x = builder.totals()
    if builder.enabled and compile_pdf:
        print(clear + c(f"[SYSTEM] {_n(len(rms), 'roadmap')}, {_n(total, 'book')}: {cached} up to date, "
                        f"{total - cached} to compile on {args.jobs or latex.default_jobs()} workers.", "blue"))
    else:
        print(clear + c(f"[SYSTEM] {_n(len(rms), 'roadmap')}, PDFs skipped.", "blue"))

    tally = HunterTally()
    interactive = sys.stdin.isatty() and not args.no_assess
    try:
        hunter_phase(rms, builder, interactive, tally, regenerate)
        if builder.totals()[0]:
            print()
            Board(builder).run()
    except KeyboardInterrupt:
        builder.stop()
        print(c("\n[SYSTEM] Stopped. Finished books are kept; run arsenal again to resume where it stopped.", "red"))
        return 130
    except BaseException:
        builder.stop()
        raise
    builder.pool.shutdown(wait=True)

    loaded = {rm.id: rm for rm in rms}
    everything = []
    for rid in model.available():  # the arsenal always mirrors every roadmap, not just --only
        try:
            everything.append(loaded.get(rid) or model.load(rid))
        except CatalogError:
            pass
    index = organize(everything)
    total, _f, built, cached, failed = builder.totals()
    lines = [
        f"{total} books: {c(str(built), 'green')} compiled, {cached} already up to date, "
        + c(f"{failed} failed", "red" if failed else "dim"),
        f"Hunter logs: {tally.new} new, {tally.regenerated} regenerated, {tally.restored} restored, {tally.refreshed} refreshed, "
        f"{tally.kept} kept, {tally.skipped} skipped",
        f"Time: {_clock(time.monotonic() - started)}",
        "",
        f"Open {index.relative_to(model.ROOT)}",
    ]
    print()
    print(window("ARSENAL READY", lines, "red" if failed else "blue"))
    for r in builder.failures:
        print(c(f"[SYSTEM] {r.doc.rm.id} {r.doc.label} failed. See {r.doc.tex_path.with_suffix('.log')}", "red"))
        print(r.tail)
    return 1 if failed else 0
