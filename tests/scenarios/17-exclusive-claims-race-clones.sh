#!/usr/bin/env bash
# Remote mode: a spec claim and a task claim race from two clones of one remote,
# and exactly one wins.
# shellcheck source=tests/scenarios/claims-lib.sh
. "$(dirname "$0")/claims-lib.sh"

step "remote: a spec claim and a task claim race, one winner in each of 20 rounds across clones"
step "the loser claims again once the winner releases (remote, across clones)"
stop=$TMP/stop-race
remote_race 20 "$A" "$B"
[ "$(at "$A" alice claims --json | jq '[.data.claims[] | select(.spec | startswith("gen"))] | length')" = 0 ] || fail "gen-001 is listed as a claim"
