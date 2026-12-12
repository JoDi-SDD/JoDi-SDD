#!/usr/bin/env bash
# Spec claims and task claims exclude each other even when they race, in local
# mode (worktrees of one clone) and in remote mode (clones sharing a remote),
# and no reader ever sees a claim without its owner. JSDD_TEST_CLAIM_PAUSE
# widens the race windows so the steps would fail on code that has them.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
command -v jq >/dev/null || skip "needs jq"
project
jsdd init >/dev/null
spec=$(jsdd new feature "Raced work")
frontmatter "$spec" status planned
printf '%s\n' '# 001 · Tasks' '' '## Tasks' '' '- [ ] **T1** [P] One · check: `true` → AC-1' \
  '- [ ] **T2** [P] Two · check: `true` → AC-1' >"$(dirname "$spec")/tasks.md"
git add -A && git commit -qm "[001] Specify raced work"
rm -rf "$(git rev-parse --git-common-dir)/sdd-claims"   # the reservation "new" made, before cloning
wt=$TMP/wt
git worktree add -q "$wt" -b other
git clone -q --bare . "$TMP/origin.git"
for who in alice bob; do
  git clone -q "$TMP/origin.git" "$TMP/$who"
  git -C "$TMP/$who" config user.name "$who"
  git -C "$TMP/$who" config user.email "$who@example.com"
  git -C "$TMP/$who" config jsdd.claims remote
done
git -C "$TMP/alice" worktree add -q "$TMP/alice-wt" -b alice-other
A=$TMP/alice AW=$TMP/alice-wt B=$TMP/bob
# at <dir> <session> <jsdd args...>
at() { local d=$1 s=$2; shift 2; (cd "$d" && CLAUDE_CODE_SESSION_ID=$s "$KIT/bin/jsdd" "$@"); }

# no_ownerless <dir> <stop file> [env...]: read claims as JSON in a loop until
# the stop file exists; fail on any claim without an owner.
no_ownerless() {
  local d=$1 stop=$2 out n=0; shift 2
  while [ ! -f "$stop" ] && [ -d "$TMP" ]; do
    out=$(cd "$d" && env "$@" CLAUDE_CODE_SESSION_ID=reader "$KIT/bin/jsdd" claims --json 2>/dev/null) || continue
    if [ "$(printf '%s' "$out" | jq '[.data.claims[] | select(.owner == null)] | length')" != 0 ]; then
      echo "a claim without its owner: $out" > "$stop.bad"; return 1
    fi
    n=$((n + 1))
  done
  echo "$n" > "$stop.reads"
}

step "no claim is ever read without its owner (local)"
stop=$TMP/stop-local; rm -f "$stop" "$stop.bad"
no_ownerless "$PROJ" "$stop" & reader=$!
for _ in $(seq 1 50); do
  JSDD_TEST_CLAIM_PAUSE=0.05 jsdd claim 001 T1 >/dev/null
  jsdd release 001 T1 >/dev/null
done
touch "$stop"; wait "$reader" || fail "$(cat "$stop.bad")"

step "no claim is ever read without its owner (remote cache, rebuilt while read)"
stop=$TMP/stop-remote; rm -f "$stop" "$stop.bad"
at "$A" alice claims >/dev/null   # a first fetch, so the reader has a cache
( while [ ! -f "$stop" ] && [ -d "$TMP" ]; do (cd "$AW" && SDD_CLAIMS_REUSE=0 CLAUDE_CODE_SESSION_ID=fetcher "$KIT/bin/jsdd" claims >/dev/null 2>&1) || true; done ) & fetcher=$!
no_ownerless "$A" "$stop" SDD_CLAIMS_REUSE=100000 & reader=$!
for _ in $(seq 1 15); do
  at "$B" bob claim 001 T2 >/dev/null
  at "$B" bob release 001 T2 >/dev/null
done
touch "$stop"; wait "$fetcher" || true; wait "$reader" || fail "$(cat "$stop.bad")"

# racer <out> <dir> <session> <jsdd args...>: start a claim in the background
# that waits for $go, so two racers start together; its exit code goes to <out>.rc.
racer() {
  local out=$1 d=$2 s=$3; shift 3
  ( cd "$d"; while [ ! -f "$go" ] && [ -d "$TMP" ]; do :; done
    rc=0; CLAUDE_CODE_SESSION_ID=$s "$KIT/bin/jsdd" "$@" >"$out" 2>&1 || rc=$?
    echo "$rc" >"$out.rc" ) &
}
# reset <dir>: no claims left on 001.
reset() {
  local t
  for t in "" T1 T2; do (cd "$1" && "$KIT/bin/jsdd" release 001 $t --force >/dev/null 2>&1) || true; done
}
# one_winner <round> <json?> <a-cmd> <b-cmd>: after a race of a spec claim (a)
# against a task claim (b), exactly one won; the loser refused as it would one
# at a time, with its JSON outcome when json is "json". Prints the loser: a or b.
one_winner() {
  local r=$1 json=$2 ra rb
  ra=$(cat "$TMP/ra.rc") rb=$(cat "$TMP/rb.rc")
  if [ "$ra" = 0 ] && [ "$rb" != 0 ]; then
    [ "$rb" = 6 ] || fail "round $r: the task claim lost with exit $rb, not 6: $(cat "$TMP/rb")"
    [ "$json" != json ] || [ "$(jq -r .data.outcome "$TMP/rb")" = held_by_other ] \
      || fail "round $r: the task claim's JSON is not held_by_other: $(cat "$TMP/rb")"
    echo b
  elif [ "$rb" = 0 ] && [ "$ra" != 0 ]; then
    [ "$ra" = 1 ] || fail "round $r: the spec claim lost with exit $ra, not 1: $(cat "$TMP/ra")"
    [ "$json" != json ] || [ "$(jq -r '.data.outcome + "/" + .data.reason' "$TMP/ra")" = refused/tasks_held_by_others ] \
      || fail "round $r: the spec claim's JSON is not refused/tasks_held_by_others: $(cat "$TMP/ra")"
    echo a
  else
    fail "round $r: spec claim exit $ra ($(cat "$TMP/ra")), task claim exit $rb ($(cat "$TMP/rb")): not exactly one winner"
  fi
}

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
  else
    as s1 jsdd release 001 >/dev/null
    (cd "$wt" && as s2 jsdd claim 001 next >/dev/null) || fail "round $round: the task claim failed after the spec was released"
  fi
  reset "$PROJ"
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

step "remote: a claim decides from its own snapshot while another worktree re-fetches"
stop=$TMP/stop-snap; rm -f "$stop"
( while [ ! -f "$stop" ] && [ -d "$TMP" ]; do (cd "$AW" && SDD_CLAIMS_REUSE=0 CLAUDE_CODE_SESSION_ID=fetcher "$KIT/bin/jsdd" claims >/dev/null 2>&1) || true; done ) & fetcher=$!
for _ in $(seq 1 10); do
  out=$(at "$A" alice claim 001 --json) || { touch "$stop"; fail "alice could not claim 001 while another worktree re-fetched: $out"; }
  [ "$(printf '%s' "$out" | jq -r '.data.claim.owner + " " + (.data.claim.since != null | tostring)')" = "alice true" ] \
    || { touch "$stop"; fail "the JSON claim of a remote win has no owner or since: $out"; }
  at "$A" alice release 001 >/dev/null || { touch "$stop"; fail "alice could not release 001"; }
done
touch "$stop"; wait "$fetcher" || true
[ -z "$(git -C "$A" for-each-ref 'refs/sdd-claims-snap-*')" ] || fail "snapshot refs left behind: $(git -C "$A" for-each-ref 'refs/sdd-claims-snap-*')"
! ls -d "$(git -C "$A" rev-parse --git-common-dir)"/sdd-claims-remote.snap.* >/dev/null 2>&1 || fail "snapshot directories left behind"

# rreset: no claims left on 001, on the remote.
rreset() {
  local t
  for t in "" T1 T2; do at "$A" cleaner release 001 $t --force >/dev/null 2>&1 || true; done
}
# rlisted <dir>: how many claims a fresh read in <dir> lists.
rlisted() { (cd "$1" && SDD_CLAIMS_REUSE=0 "$KIT/bin/jsdd" claims | grep -c claimed) || true; }

step "remote: a spec claim and a task claim race, one winner in each of 20 rounds across clones and 10 between worktrees"
step "the loser claims again once the winner releases (remote)"
stop=$TMP/stop-race; rm -f "$stop" "$TMP/ra.rc" "$TMP/rb.rc"
for round in $(seq 1 30); do
  go=$TMP/rgo-$round; json=""
  [ $((round % 2)) = 1 ] || json=json
  if [ "$round" -le 20 ]; then da=$A db=$B; else da=$AW db=$A; fi
  if [ "$round" = 21 ]; then
    ( while [ ! -f "$stop" ] && [ -d "$TMP" ]; do (cd "$A" && SDD_CLAIMS_REUSE=0 CLAUDE_CODE_SESSION_ID=fetcher "$KIT/bin/jsdd" claims >/dev/null 2>&1) || true; done ) & fetcher=$!
  fi
  JSDD_TEST_CLAIM_PAUSE=0.2 racer "$TMP/ra" "$da" s1 claim 001 ${json:+--json}
  JSDD_TEST_CLAIM_PAUSE=0.2 racer "$TMP/rb" "$db" s2 claim 001 T1 ${json:+--json}
  touch "$go"
  while [ ! -f "$TMP/ra.rc" ] || [ ! -f "$TMP/rb.rc" ]; do sleep 0.05; done
  loser=$(one_winner "$round" "$json") || { touch "$stop"; exit 1; }
  rm -f "$TMP/ra.rc" "$TMP/rb.rc"
  for d in "$A" "$B"; do
    [ "$(rlisted "$d")" = 1 ] || { touch "$stop"; fail "round $round: $(rlisted "$d") claims listed in $d after the race"; }
  done
  if [ "$loser" = a ]; then
    at "$db" s2 release 001 T1 >/dev/null || { touch "$stop"; fail "round $round: s2 could not release T1"; }
    at "$da" s1 claim 001 >/dev/null || { touch "$stop"; fail "round $round: the spec claim failed after the task was released"; }
  else
    at "$da" s1 release 001 >/dev/null || { touch "$stop"; fail "round $round: s1 could not release 001"; }
    at "$db" s2 claim 001 T1 >/dev/null || { touch "$stop"; fail "round $round: the task claim failed after the spec was released"; }
  fi
  rreset
done
touch "$stop"; wait "$fetcher" || true
[ "$(at "$A" alice claims --json | jq '[.data.claims[] | select(.spec | startswith("gen"))] | length')" = 0 ] || fail "gen-001 is listed as a claim"

step "remote: claim, done, claim next, and claim the spec work after a done"
at "$A" alice claim 001 T1 >/dev/null
git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001 | grep -q '^change=take 001-T1 ' \
  || fail "a take did not move gen-001: $(git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001)"
at "$A" alice done 001 T1 >/dev/null || fail "done 001 T1 failed in remote mode"
git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001 | grep -q '^change=done 001-T1 ' \
  || fail "done did not move gen-001: $(git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001)"
[ "$(at "$A" alice claim 001 next)" = T2 ] || fail "claim next after a done did not give T2"
at "$A" alice release 001 T2 >/dev/null || fail "release after a done failed"
git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001 | grep -q '^change=release 001-T2$' \
  || fail "release did not move gen-001: $(git --git-dir="$TMP/origin.git" log -1 --format=%b refs/sdd-claims/gen-001)"
at "$B" bob claim 001 >/dev/null || fail "bob could not claim the spec after alice's task claim was done"
rreset
git -C "$A" checkout -q -- specs   # the tick done made

step "the new reason, fields, and refs are documented"
for want in claim_in_progress 'locks[]' '`lock`' 'gen-<ID>' 'null when the claim has no readable owner'; do
  grep -qF "$want" "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not mention $want"
done

step "a claim directory without an owner is listed with owner null"
claims=$(git rev-parse --git-common-dir)/sdd-claims
mkdir -p "$claims/001-T2"
[ "$(jsdd claims --json | jq -r '.data.claims[] | select(.task == "T2") | .owner | tostring')" = null ] \
  || fail "a claim directory without an owner is not listed with owner null: $(jsdd claims --json)"
rm -rf "$claims/001-T2"

step "a claim ref changed behind the generation's back does not wedge the spec"
rreset
at "$A" alice claim 001 T1 >/dev/null
git --git-dir="$TMP/origin.git" update-ref -d refs/sdd-claims/001-T1   # as an older kit or a hand edit would
out=$(at "$A" alice claim 001 T2 2>&1) || fail "a task claim after a ref changed behind the chain failed: $out"
out=$(at "$A" alice done 001 T2 2>&1) || fail "done after a ref changed behind the chain failed: $out"
out=$(at "$B" bob claim 001 2>&1) || fail "a spec claim in the other clone failed: $out"
out=$(at "$B" bob release 001 2>&1) || fail "a release in the other clone failed: $out"
git -C "$A" checkout -q -- specs   # the tick done made
spec_b=$(cd "$B" && ls -d specs/001-*)/spec.md
edit "$B/$spec_b" 's|^status:.*|status: done|'
git -C "$B" commit -qam "[001] Close" && git -C "$B" push -q origin HEAD:main
out=$(at "$B" bob claims --prune 2>&1) || fail "prune failed: $out"
left=$(git --git-dir="$TMP/origin.git" for-each-ref --format='%(refname)' refs/sdd-claims/ | grep -E '/(gen-)?001' || true)
[ -z "$left" ] || fail "prune left claims of the done spec on the remote: $left"

step "a release that keeps failing reports the push's error"
at "$A" alice claim 001 T1 >/dev/null
printf '%s\n' '#!/bin/sh' 'echo "claims are frozen for this test" >&2' 'exit 1' >"$TMP/origin.git/hooks/pre-receive"
chmod +x "$TMP/origin.git/hooks/pre-receive"
out=$(at "$A" alice release 001 T1 2>&1) && fail "a release passed a remote that rejects every push: $out"
has "$out" "claims are frozen for this test" || fail "the failed release did not report the push's error: $out"
out=$(at "$A" alice done 001 T1 2>&1) && fail "done passed a remote that rejects every push: $out"
has "$out" "claims are frozen for this test" || fail "the failed done did not report the push's error: $out"
rm -f "$TMP/origin.git/hooks/pre-receive"
git -C "$A" checkout -q -- specs   # the tick done made before its push failed
at "$A" alice release 001 T1 >/dev/null || fail "the release failed once the remote took pushes again"

step "run end removes its marker whole"
printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
SDD_MODE=autopilot jsdd run start 001 >/dev/null || fail "run start 001 failed"
[ -d "$claims/run-001" ] || fail "run start left no marker in $claims"
SDD_MODE=autopilot jsdd run end 001 >/dev/null || fail "run end 001 failed"
[ ! -e "$claims/run-001" ] || fail "run end left the marker"
! ls -d "$claims"/.del-run-* >/dev/null 2>&1 || fail "run end left a hidden copy of the marker: $(ls -a "$claims")"
git checkout -q -- specs 2>/dev/null || true
git clean -qfd specs >/dev/null 2>&1 || true

step "prune drops the leftovers of killed claims in remote mode"
dead=999999; while kill -0 "$dead" 2>/dev/null; do dead=$((dead - 1)); done
cache=$(cd "$A" && cd "$(git rev-parse --git-common-dir)" && pwd)/sdd-claims-remote
git -C "$A" update-ref "refs/sdd-claims-snap-$dead/001" "$(git -C "$A" rev-parse HEAD)"
mkdir -p "$cache.snap.$dead/001" "$cache/.new-001.$dead" "$cache/.del-001.$dead" "$cache.new-001.$dead"
at "$A" alice claims --prune >/dev/null || fail "prune failed in remote mode"
[ -z "$(git -C "$A" for-each-ref --format='%(refname)' refs/ | grep '^refs/sdd-claims-snap-')" ] \
  || fail "prune left snapshot refs: $(git -C "$A" for-each-ref --format='%(refname)' refs/ | grep '^refs/sdd-claims-snap-')"
for leftover in "$cache.snap.$dead" "$cache/.new-001.$dead" "$cache/.del-001.$dead" "$cache.new-001.$dead"; do
  [ ! -e "$leftover" ] || fail "prune left $leftover"
done
