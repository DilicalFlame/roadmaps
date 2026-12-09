# The Python Workspace

How to organize the code you write while walking the Python roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/python/workspace ~/src/python-hunter
```

```bash
cd ~/src/python-hunter && git init && uv sync && ./q new e install-python
```

Without uv: `python3 -m venv .venv`, activate it, then `pip install -e . pytest hypothesis ruff mypy`. On Windows use `./q.ps1` in PowerShell 7, or `py q.py`, wherever this guide says `./q`.

## Why one workspace

If every quest is a loose script in a random folder, you rewrite the same helpers again and again, every project needs its own environment, and nothing you build at E-Rank is there to help you at C-Rank. The roadmap is designed so that concepts stack, so your code should stack too.

One workspace gives you one virtual environment, one place to run every test, and a library that grows with you.

## Layout

```
python-hunter/
├── pyproject.toml        the workspace: Python version, dev tools, pytest, Ruff and mypy settings
├── playground.py         the quest you are on right now (ignored by git)
├── quests/<rank>/<id>.py every cleared drill and quest, one file each
├── src/hunter/           your own library: grows as the roadmap goes on
├── tests/                tests for hunter
├── projects/<id>/        dungeons, raids and bosses: full packages with their own pyproject.toml
├── notebooks/            notebooks for the data and machine learning tracks
├── data/                 input files shared by quests
├── templates/quest.py    the blank playground
└── q, q.ps1, q.py               helper for the playground cycle
```

## The playground cycle

1. `./q new <rank> <id>` puts a fresh `playground.py` in place with a header naming the quest. If `ROADMAPS` points to your clone of this repository, the quest brief is copied into the header too.
2. Work and run with `./q play args...`. Keep `./q test` and your editor's linter close.
3. When the quest is cleared, `./q save` archives the file to `quests/<rank>/<id>.py`, resets the playground and prints the commit command.
4. `./q run <rank>/<id>` runs any old quest at any time without touching your playground. `./q load <rank>/<id>` brings it back into the playground to extend it.

Nothing is ever lost: before `new` or `load` overwrites a playground that was not saved, it is copied into `.stash/`.

## Rules that keep the workspace healthy

- **Rule of two.** The second time you write the same helper, move it into `src/hunter/` with a docstring, type hints and a test. Archived quests then shrink to their logic and a `from hunter import ...` line.
- **hunter is a real library.** No printing unless that is the function's job, no `input()`, errors as exceptions with clear messages. `./q check` (Ruff, mypy in strict mode, pytest) must stay green.
- **Every quest file is importable.** Keep the work in functions and run it under `if __name__ == "__main__":`. Then pytest can import the file and run the `test_` functions inside it, and old quests stay regression tests.
- **Dependencies are shared.** `uv add <package>` (or `pip install` plus a line in `pyproject.toml`) adds a package for every quest at once. Projects declare their own dependencies.
- **Big things get a package.** Drills and quests live in the playground cycle. Dungeons, raids and bosses get `./q project <id>`, a `src` layout package installed into the same environment with `uv pip install -e projects/<id>`. Many of them become libraries later (the template engine, the ORM, the async runtime); promote the reusable parts into `hunter` or publish them.
- **Services and heavy stacks are the exception.** Web services with databases, GPU training and CPython builds need their own environment, containers or toolchains. Keep them in their own repository and link them from `projects/README.md`.
- **One commit per cleared quest.** The message names the quest (`Clear quest python/hash-table-chaining`). Your git log becomes your quest history.
- **Tick the box.** After each commit, check the quest in your hunter log and run `python3 system.py status python`.

## Streaming tips

- Keep `playground.py` and a terminal side by side. The quest header at the top of the file tells viewers what is being built.
- A file watcher such as `watchfiles "python playground.py" playground.py` reruns the playground on every save.
- `./q run` makes it cheap to show an older quest when a viewer asks about it.
- `python3 system.py status python` makes a good end of stream screen.
