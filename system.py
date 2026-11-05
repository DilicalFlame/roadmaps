#!/usr/bin/env python3
"""The System. Run `python3 system.py --help`."""

import sys

if sys.version_info < (3, 11):
    sys.exit("The System needs Python 3.11 or newer (it reads TOML with tomllib).")

from engine.cli import main

if __name__ == "__main__":
    sys.exit(main())
