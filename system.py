#!/usr/bin/env python3
"""The System. Run `python3 system.py --help`."""

import sys

if sys.version_info < (3, 11):
    sys.exit("The System needs Python 3.11 or newer (it reads TOML with tomllib).")

from engine.cli import main

if __name__ == "__main__":
    # A redirected stream on Windows defaults to the ANSI code page, which has no box characters.
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    sys.exit(main())
