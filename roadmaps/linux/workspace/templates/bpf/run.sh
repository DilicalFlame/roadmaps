#!/bin/sh
set -eu
exec sudo bpftrace trace.bt "$@"
