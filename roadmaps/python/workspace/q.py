"""q: manage the playground and the archive of cleared quests.

  python q.py new <rank> <id>       start a quest in playground.py (stashing the old one)
  python q.py save [-f]             archive the playground to quests/<rank>/<id>.py and reset it
  python q.py load <rank>/<id>      copy an archived quest back into the playground
  python q.py run <rank>/<id> [args...]   run an archived quest without touching the playground
  python q.py play [args...]        run the playground
  python q.py test [pytest args]    run every test: hunter, archived quests and the playground
  python q.py check                 ruff, mypy and the tests, like CI would
  python q.py project <id>          create projects/<id>, a package for a dungeon, raid or boss
  python q.py list                  list archived quests
  python q.py stash                 list stashed playgrounds (nothing is ever thrown away)

On Linux and macOS `./q` is a shortcut for `python q.py`. Commands run with
.venv's interpreter when it exists. If ROADMAPS points to your clone of the
roadmaps repository, `new` copies the quest brief into the playground header.
"""

from __future__ import annotations

import datetime
import filecmp
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PLAY = HERE / "playground.py"
TEMPLATE = HERE / "templates" / "quest.py"
ARCHIVE = HERE / "quests"
STASH = HERE / ".stash"
ROADMAP_ID = os.environ.get("ROADMAP_ID", "python")
HEADER = re.compile(r"^# Quest: *(\S+)", re.MULTILINE)


def die(message: str) -> None:
    sys.exit(f"q: {message}")


def python() -> str:
    """The interpreter of .venv when there is one, else the one running q."""
    for candidate in (HERE / ".venv" / "bin" / "python", HERE / ".venv" / "Scripts" / "python.exe"):
        if candidate.exists():
            return str(candidate)
    return sys.executable


def run(*args: str) -> int:
    return subprocess.call(list(args), cwd=HERE)


def quest_of(path: Path) -> str | None:
    match = HEADER.search(path.read_text(encoding="utf-8")) if path.exists() else None
    return match.group(1) if match and match.group(1) != "none" else None


def archived(quest: str) -> Path:
    rank, _, qid = quest.removesuffix(".py").partition("/")
    if not qid:
        die(f"expected <rank>/<id>, got {quest!r}")
    return ARCHIVE / rank.lower() / f"{qid}.py"


def stash() -> None:
    """Keep a copy of the playground unless it is pristine or already archived."""
    if not PLAY.exists() or filecmp.cmp(PLAY, TEMPLATE, shallow=False):
        return
    quest = quest_of(PLAY)
    if quest and archived(quest).exists() and filecmp.cmp(PLAY, archived(quest), shallow=False):
        return
    STASH.mkdir(exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    dest = STASH / f"{stamp}-{(quest or 'none').replace('/', '-')}.py"
    shutil.copy2(PLAY, dest)
    print(f"q: stashed the previous playground in {dest.relative_to(HERE)}")


def brief(qid: str) -> list[str]:
    roadmaps = os.environ.get("ROADMAPS")
    if not roadmaps or not (Path(roadmaps) / "system.py").exists():
        return []
    out = subprocess.run(
        [sys.executable, str(Path(roadmaps) / "system.py"), "show", ROADMAP_ID, qid],
        capture_output=True,
        text=True,
        env={**os.environ, "NO_COLOR": "1"},
    )
    return (
        ["#"] + [f"# {line}".rstrip() for line in out.stdout.splitlines()]
        if out.returncode == 0
        else []
    )


def main(argv: list[str]) -> int:
    if not PLAY.exists():
        shutil.copy2(TEMPLATE, PLAY)
    cmd, args = (argv[0], argv[1:]) if argv else ("help", [])

    if cmd == "new":
        if len(args) != 2:
            die("usage: python q.py new <rank> <quest-id>   (for example: new e hello-world)")
        quest = f"{args[0].lower()}/{args[1]}"
        if archived(quest).exists():
            die(f"{archived(quest).relative_to(HERE)} exists. Use: python q.py load {quest}")
        stash()
        body = TEMPLATE.read_text(encoding="utf-8").split("\n\n", 1)[1]
        head = [f"# Quest: {quest}", f"# Started: {datetime.date.today()}", *brief(args[1])]
        PLAY.write_text("\n".join(head) + "\n\n" + body, encoding="utf-8")
        print(f"q: playground ready for {quest}")
    elif cmd == "save":
        quest = quest_of(PLAY)
        if not quest:
            die("the playground has no '# Quest: <rank>/<id>' header. Use: python q.py new")
        dest = archived(quest)
        if dest.exists() and "-f" not in args and not filecmp.cmp(PLAY, dest, shallow=False):
            die(f"{dest.relative_to(HERE)} exists and differs. Use: python q.py save -f")
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(PLAY, dest)
        shutil.copy2(TEMPLATE, PLAY)
        rel = dest.relative_to(HERE).as_posix()
        print(f"q: saved {rel} and reset the playground")
        message = f"Clear quest {ROADMAP_ID}/{quest.split('/')[1]}"
        print(f'q: next: git add {rel} && git commit -m "{message}"')
    elif cmd == "load":
        if len(args) != 1 or not archived(args[0]).exists():
            die("usage: python q.py load <rank>/<id> (an archived quest)")
        stash()
        shutil.copy2(archived(args[0]), PLAY)
        print(f"q: loaded {archived(args[0]).relative_to(HERE)} into the playground")
    elif cmd == "run":
        if not args or not archived(args[0]).exists():
            die("usage: python q.py run <rank>/<id> [args...] (an archived quest)")
        return run(python(), str(archived(args[0])), *args[1:])
    elif cmd == "play":
        return run(python(), str(PLAY), *args)
    elif cmd == "test":
        return run(python(), "-m", "pytest", *args)
    elif cmd == "check":
        for step in (
            ["ruff", "check", "."],
            ["ruff", "format", "--check", "."],
            ["mypy"],
            ["pytest", "-q"],
        ):
            if run(python(), "-m", *step):
                return 1
    elif cmd == "project":
        if len(args) != 1:
            die("usage: python q.py project <quest-id>")
        name = args[0].replace("-", "_")
        root = HERE / "projects" / args[0]
        if root.exists():
            die(f"projects/{args[0]} already exists")
        (root / "src" / name).mkdir(parents=True)
        (root / "tests").mkdir()
        (root / "src" / name / "__init__.py").write_text(
            f'"""Quest {args[0]}."""\n', encoding="utf-8"
        )
        (root / "tests" / f"test_{name}.py").write_text(
            f"import {name}\n\n\ndef test_imports() -> None:\n    assert {name}.__doc__\n",
            encoding="utf-8",
        )
        (root / "pyproject.toml").write_text(
            f'[project]\nname = "{args[0]}"\nversion = "0.1.0"\nrequires-python = ">=3.12"\n'
            'dependencies = []\n\n[build-system]\nrequires = ["hatchling"]\n'
            'build-backend = "hatchling.build"\n',
            encoding="utf-8",
        )
        print(f"q: created projects/{args[0]}. Install it: uv pip install -e projects/{args[0]}")
    elif cmd == "list":
        for path in sorted(ARCHIVE.glob("*/*.py")):
            print(f"{path.parent.name}/{path.stem}")
    elif cmd == "stash":
        names = sorted(p.name for p in STASH.glob("*.py")) if STASH.exists() else []
        print("\n".join(names) or "q: stash is empty")
    else:
        print(__doc__.strip())
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
