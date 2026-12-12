#!/usr/bin/env bash
# The scenario runner itself: a scenario passes only when it exits 0 and runs to
# its last line, so a syntax error or an unset variable fails it even on macOS's
# bash 3.2, which exits 0 for those under set -e with an EXIT trap.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
h=$TMP/harness/tests/scenarios
mkdir -p "$h"
cp "$KIT/tests/scenarios/run.sh" "$KIT/tests/scenarios/lib.sh" "$h/"
# scenario <NN-name> <line...>: a scenario in the copy, sourcing its lib.sh.
scenario() {
  local f="$h/$1.sh"; shift
  printf '%s\n' '#!/usr/bin/env bash' '. "$(dirname "$0")/lib.sh"' "$@" >"$f"
}
scenario 01-passes 'step "fine"' 'true'
scenario 02-syntax 'in() { :; }' 'echo after'
scenario 03-unset 'echo "$NOT_SET_ANYWHERE"'
scenario 04-fails 'fail "on purpose"'
scenario 05-skips 'skip "needs nothing"' 'fail "ran past skip"'
scenario 06-exits 'exit 0' 'echo after'

# runs <filter>: run.sh on the copy with one filter; prints ok or failed.
runs() { if "$BASH" "$h/run.sh" "$1" >/dev/null 2>&1; then echo ok; else echo failed; fi; }

step "a scenario that runs to its end passes, and one that fails fails"
[ "$(runs 01)" = ok ] || fail "a passing scenario failed"
[ "$(runs 04)" = failed ] || fail "a failing scenario passed"

step "a syntax error or an unset variable fails the scenario"
[ "$(runs 02)" = failed ] || fail "a scenario with a syntax error passed"
[ "$(runs 03)" = failed ] || fail "a scenario with an unset variable passed"
expect "exited 0 before its last line" "$BASH" "$h/run.sh" 02
out=$("$BASH" "$h/run.sh" 04 2>&1) || true
! has "$out" "before its last line" || fail "a scenario that failed on purpose was reported as stopping early: $out"

step "skip stops a scenario as passed; a bare exit 0 before the end fails it"
[ "$(runs 05)" = ok ] || fail "a skipped scenario failed"
[ "$(runs 06)" = failed ] || fail "a scenario that exits 0 early passed"
