# shellcheck shell=bash
# shellcheck disable=SC2034  # the scenarios that source this use its variables
# Shared by the 17-exclusive-claims scenarios (sourced): one spec with two tasks,
# in a repository with a second worktree ($PROJ, $wt: local claims) and in two
# clones of one remote ($A and its worktree $AW, $B: remote claims), and the
# helpers that race claims. They are separate files so that CI can run them in
# parallel jobs on Windows; `run.sh 17` runs them all.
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
# rreset: no claims left on 001, on the remote.
rreset() {
  local t
  for t in "" T1 T2; do at "$A" cleaner release 001 $t --force >/dev/null 2>&1 || true; done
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

# rlisted <dir>: how many claims a fresh read in <dir> lists.
rlisted() { (cd "$1" && SDD_CLAIMS_REUSE=0 "$KIT/bin/jsdd" claims | grep -c claimed) || true; }

# remote_race <rounds> <dir a> <dir b>: race a spec claim in a against a task
# claim in b, one winner in each round, and the loser claims again once the
# winner releases. On a failure it touches $stop first, to end a fetcher.
remote_race() {
  local rounds=$1 da=$2 db=$3 round go json loser d
  for round in $(seq 1 "$rounds"); do
    go=$TMP/rgo-$round; json=""
    [ $((round % 2)) = 1 ] || json=json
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
      at "$da" s1 release 001 >/dev/null || { touch "$stop"; fail "round $round: s1 could not release 001"; }
    else
      at "$da" s1 release 001 >/dev/null || { touch "$stop"; fail "round $round: s1 could not release 001"; }
      at "$db" s2 claim 001 T1 >/dev/null || { touch "$stop"; fail "round $round: the task claim failed after the spec was released"; }
      at "$db" s2 release 001 T1 >/dev/null || { touch "$stop"; fail "round $round: s2 could not release T1"; }
    fi
  done
}
