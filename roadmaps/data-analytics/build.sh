#!/bin/sh
# Build CATALOG.md and every PDF for this roadmap. Extra args go to system.py build.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
exec python3 "$here/../../system.py" build data-analytics "$@"
