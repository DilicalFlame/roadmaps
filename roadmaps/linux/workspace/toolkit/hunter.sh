#!/bin/sh
# Your admin toolkit starts here. Scripts you write twice move into toolkit/.
set -eu

case "${1:-report}" in
report)
    echo "host:    $(uname -n)"
    echo "kernel:  $(uname -r)"
    echo "uptime: $(uptime)"
    df -h -x tmpfs -x devtmpfs
    command -v systemctl >/dev/null && systemctl --failed --no-legend || true
    ;;
*)
    echo "usage: hunter.sh [report]" >&2; exit 2 ;;
esac
