"""Tiny terminal helpers: a few ANSI colors and system windows."""

from __future__ import annotations

import os
import shutil
import sys
import textwrap

_COLOR = sys.stdout.isatty() and os.environ.get("NO_COLOR") is None

CODES = {"blue": "38;5;81", "gold": "38;5;221", "red": "38;5;203", "green": "38;5;114", "dim": "2", "bold": "1", "purple": "38;5;141"}


def c(text: str, *styles: str) -> str:
    if not _COLOR or not styles:
        return text
    seq = ";".join(CODES[s] for s in styles)
    return f"\033[{seq}m{text}\033[0m"


def width() -> int:
    return max(40, min(78, shutil.get_terminal_size((78, 20)).columns - 2))


def wrap(text: str, indent: int = 0) -> str:
    return textwrap.fill(text, width() - indent, initial_indent=" " * indent, subsequent_indent=" " * indent)


def window(title: str, lines: list[str], color: str = "blue") -> str:
    """A boxed system window. Lines may contain ANSI codes; width is from the plain text.

    Plain lines longer than the window are wrapped here, so pass text unwrapped: wrapping it
    first at another width splits it twice and strands single words on their own lines.
    """
    w = width()
    top = "╔═[ " + title + " ]" + "═" * max(0, w - len(title) - 7) + "╗"
    out = [c(top, color)]
    fitted = []
    for line in lines:
        if len(_strip(line)) > w - 4 and _strip(line) == line:
            fitted += textwrap.wrap(line, w - 4) or [""]
        else:
            fitted.append(line)
    for line in fitted:
        plain = _strip(line)
        pad = max(0, w - 4 - len(plain))
        out.append(c("║ ", color) + line + " " * pad + c(" ║", color))
    out.append(c("╚" + "═" * (w - 2) + "╝", color))
    return "\n".join(out)


def _strip(s: str) -> str:
    import re

    return re.sub(r"\033\[[0-9;]*m", "", s)


def bar(fraction: float, w: int = 24) -> str:
    filled = round(max(0.0, min(1.0, fraction)) * w)
    return c("█" * filled, "blue") + c("░" * (w - filled), "dim")


def ask(prompt: str) -> str:
    try:
        return input(prompt)
    except EOFError:
        print()
        raise SystemExit(c("\n[SYSTEM] Connection lost. Nothing was saved.", "red"))
