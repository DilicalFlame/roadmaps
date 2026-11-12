#!/usr/bin/env bash
# @ID@: replace this skeleton with what the quest asks for.
set -euo pipefail

usage() {
    cat <<USAGE
Usage: ${0##*/} [-h] [-v] [args...]

  -h  show this help
  -v  verbose output on stderr
USAGE
}

verbose=0
log() { if (( verbose )); then printf '%s: %s\n' "${0##*/}" "$*" >&2; fi; }
die() { printf '%s: error: %s\n' "${0##*/}" "$*" >&2; exit 1; }

workdir=
cleanup() { if [[ -n $workdir ]]; then rm -rf -- "$workdir"; fi; }
trap cleanup EXIT

main() {
    local opt
    while getopts ':hv' opt; do
        case $opt in
            h) usage; return 0 ;;
            v) verbose=1 ;;
            :) die "option -$OPTARG needs an argument" ;;
            *) usage >&2; exit 2 ;;
        esac
    done
    shift $((OPTIND - 1))

    workdir=$(mktemp -d)
    log "working in $workdir"
    printf 'Hello from @ID@ with %d argument(s)\n' "$#"
}

main "$@"
