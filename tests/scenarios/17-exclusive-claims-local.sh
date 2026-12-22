#!/usr/bin/env bash
# Spec claims and task claims exclude each other even when they race, in local
# mode (worktrees of one clone), and no reader ever sees a claim without its
# owner. JSDD_TEST_CLAIM_PAUSE widens the race windows so the steps would fail on
# code that has them. Remote mode is in the other 17-exclusive-claims files.
# shellcheck source=tests/scenarios/claims-lib.sh
. "$(dirname "$0")/claims-lib.sh"

step "no claim is ever read without its owner (local)"
stop=$TMP/stop-local; rm -f "$stop" "$stop.bad"
no_ownerless "$PROJ" "$stop" & reader=$!
for _ in $(seq 1 50); do
  JSDD_TEST_CLAIM_PAUSE=0.05 jsdd claim 001 T1 >/dev/null
  jsdd release 001 T1 >/dev/null
done
touch "$stop"; wait "$reader" || fail "$(cat "$stop.bad")"

step "local: a spec claim and a task claim race, one winner in each of 50 rounds"
step "the loser claims again once the winner releases"
for round in $(seq 1 50); do
  go=$TMP/go-$round; pause=""; json=""
  [ "$round" -gt 25 ] || pause=0.2
  [ $((round % 2)) = 1 ] || json=json
  JSDD_TEST_CLAIM_PAUSE=$pause racer "$TMP/ra" "$PROJ" s1 claim 001 ${json:+--json}
  JSDD_TEST_CLAIM_PAUSE=$pause racer "$TMP/rb" "$wt" s2 claim 001 next ${json:+--json}
  touch "$go"; wait
  loser=$(one_winner "$round" "$json")
  n=$(jsdd claims | grep -c claimed || true)
  [ "$n" = 1 ] || fail "round $round: $n claims listed after the race: $(jsdd claims)"
  if [ "$loser" = a ]; then
    if [ "$json" = json ]; then t=$(jq -r .data.task "$TMP/rb"); else t=$(head -1 "$TMP/rb"); fi
    (cd "$wt" && as s2 jsdd release 001 "$t" >/dev/null) || fail "round $round: s2 could not release $t"
    as s1 jsdd claim 001 >/dev/null || fail "round $round: the spec claim failed after the task was released"
    as s1 jsdd release 001 >/dev/null
  else
    as s1 jsdd release 001 >/dev/null
    t=$(cd "$wt" && as s2 jsdd claim 001 next) || fail "round $round: the task claim failed after the spec was released"
    (cd "$wt" && as s2 jsdd release 001 "$(printf '%s\n' "$t" | head -1)" >/dev/null)
  fi
done

step "one session holds its spec claim and its task claims together"
as s1 jsdd claim 001 >/dev/null
as s1 jsdd claim 001 T1 >/dev/null || fail "s1 could not claim a task of the spec it holds"
reset "$PROJ"
as s1 jsdd claim 001 T1 >/dev/null
as s1 jsdd claim 001 >/dev/null || fail "s1 could not claim the spec it holds a task of"
reset "$PROJ"

# interrupt: start a spec claim as s1 that pauses while holding the lock, and
# kill it there (text mode: --json would run it in a subshell the kill misses).
interrupt() {
  local claims=$1 pid
  JSDD_TEST_CLAIM_PAUSE=5 CLAUDE_CODE_SESSION_ID=s1 "$KIT/bin/jsdd" claim 001 >/dev/null 2>&1 & pid=$!
  for _ in $(seq 1 100); do [ ! -d "$claims/lock-001" ] || break; sleep 0.05; done
  kill -9 "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true
  [ -f "$claims/lock-001/owner" ] || fail "the interrupted claim left no lock with an owner"
}

step "an interrupted claim leaves a lock with an owner that release --force clears"
claims=$(git rev-parse --git-common-dir)/sdd-claims
interrupt "$claims"
expect "001      locked   by s1" jsdd claims
[ "$(jsdd claims --json | jq -r '.data.locks[0].spec + " " + .data.locks[0].owner')" = "001 s1" ] \
  || fail "claims --json has no lock for 001 by s1: $(jsdd claims --json)"
[ "$(jsdd claims --json | jq '.data.claims | length')" = 0 ] || fail "the lock is listed as a claim"
rc=0; out=$(JSDD_TEST_LOCK_WAIT=1 as s2 jsdd claim 001 --json 2>/dev/null) || rc=$?
[ "$rc" = 6 ] && [ "$(printf '%s' "$out" | jq -r '.data.outcome + "/" + .data.reason')" = refused/claim_in_progress ] \
  || fail "a spec claim behind the lock was not refused with claim_in_progress, exit 6 (exit $rc): $out"
rc=0; out=$(cd "$wt" && JSDD_TEST_LOCK_WAIT=1 as s2 jsdd claim 001 next 2>&1) || rc=$?
[ "$rc" = 6 ] && has "$out" "jsdd release 001 --force" || fail "a task claim behind the lock was not refused, naming the fix (exit $rc): $out"
out=$(as s2 jsdd release 001 --force --json)
[ "$(printf '%s' "$out" | jq -r '.data.outcome + " " + .data.lock.spec + " " + (.data.claim | tostring)')" = "released 001 null" ] \
  || fail "release --force did not report the cleared lock: $out"
[ ! -d "$claims/lock-001" ] || fail "release --force left the lock"
as s2 jsdd claim 001 >/dev/null || fail "the spec claim failed after the lock was cleared"
as s2 jsdd release 001 >/dev/null
(cd "$wt" && as s2 jsdd claim 001 next >/dev/null) || fail "the task claim failed after the lock was cleared"
reset "$PROJ"
interrupt "$claims"
(cd "$wt" && as s2 jsdd release 001 T1 --force >/dev/null)
[ ! -d "$claims/lock-001" ] || fail "release 001 T1 --force left the lock"

step "prune drops a done spec's lock and hidden leftovers of dead processes"
interrupt "$claims"
mkdir "$claims/.new-001-T1.999999" "$claims/.del-001.999999"
frontmatter "$spec" status done
jsdd claims --prune >/dev/null
frontmatter "$spec" status planned
[ ! -d "$claims/lock-001" ] || fail "prune kept the lock of a done spec"
[ ! -d "$claims/.new-001-T1.999999" ] && [ ! -d "$claims/.del-001.999999" ] || fail "prune kept hidden leftovers: $(ls -a "$claims")"
reset "$PROJ"

step "the new reason, fields, and refs are documented"
for want in claim_in_progress 'locks[]' '`lock`' 'gen-<ID>' 'null when the claim has no readable owner'; do
  grep -qF "$want" "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not mention $want"
done

step "a claim directory without an owner is listed with owner null"
mkdir -p "$claims/001-T2"
[ "$(jsdd claims --json | jq -r '.data.claims[] | select(.task == "T2") | .owner | tostring')" = null ] \
  || fail "a claim directory without an owner is not listed with owner null: $(jsdd claims --json)"
rm -rf "$claims/001-T2"

step "run end removes its marker whole"
printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
SDD_MODE=autopilot jsdd run start 001 >/dev/null || fail "run start 001 failed"
[ -d "$claims/run-001" ] || fail "run start left no marker in $claims"
SDD_MODE=autopilot jsdd run end 001 >/dev/null || fail "run end 001 failed"
[ ! -e "$claims/run-001" ] || fail "run end left the marker"
! ls -d "$claims"/.del-run-* >/dev/null 2>&1 || fail "run end left a hidden copy of the marker: $(ls -a "$claims")"
git checkout -q -- specs 2>/dev/null || true
git clean -qfd specs >/dev/null 2>&1 || true
