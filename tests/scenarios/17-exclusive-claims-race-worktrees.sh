#!/usr/bin/env bash
# Remote mode: a spec claim and a task claim race from two worktrees of one clone,
# which share the claims cache, while a third process re-fetches it; exactly one wins.
# shellcheck source=tests/scenarios/claims-lib.sh
. "$(dirname "$0")/claims-lib.sh"

step "remote: a spec claim and a task claim race, one winner in each of 10 rounds between worktrees"
step "the loser claims again once the winner releases (remote, between worktrees)"
stop=$TMP/stop-race
( while [ ! -f "$stop" ] && [ -d "$TMP" ]; do (cd "$A" && SDD_CLAIMS_REUSE=0 CLAUDE_CODE_SESSION_ID=fetcher "$KIT/bin/jsdd" claims >/dev/null 2>&1) || true; done ) & fetcher=$!
remote_race 10 "$AW" "$A"
touch "$stop"; wait "$fetcher" || true
[ "$(at "$A" alice claims --json | jq '[.data.claims[] | select(.spec | startswith("gen"))] | length')" = 0 ] || fail "gen-001 is listed as a claim"
