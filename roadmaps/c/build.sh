#!/bin/sh
# Build everything for the C roadmap: CATALOG.md, the PDF codex, one book
# per rank, and your hunter log PDF if you have taken the assessment.
# Extra arguments go to `system.py build`, for example: ./build.sh --rank B
set -eu
here=$(cd "$(dirname "$0")" && pwd)
exec python3 "$here/../../system.py" build c "$@"
