#!/usr/bin/env bats
# Tests for @ID@. Run with: bats main.bats

# BATS_TEST_DIRNAME is set by Bats itself.
# shellcheck disable=SC2154
setup() {
    cd "$BATS_TEST_DIRNAME" || return
}

@test "help exits 0 and prints usage" {
    run ./main.sh -h
    [ "$status" -eq 0 ]
    [[ $output == Usage:* ]]
}

@test "unknown option exits 2" {
    run ./main.sh -x
    [ "$status" -eq 2 ]
}
