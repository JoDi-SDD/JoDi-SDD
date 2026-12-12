#!/usr/bin/env bash
# Spec claims and task claims exclude each other even when they race, in local
# mode (worktrees of one clone) and in remote mode (clones sharing a remote),
# and no reader ever sees a claim without its owner. JSDD_TEST_CLAIM_PAUSE
# widens the race windows so the steps would fail on code that has them.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
command -v jq >/dev/null || { echo "  (skipped: needs jq)"; exit 0; }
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
  while [ ! -f "$stop" ]; do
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
( while [ ! -f "$stop" ]; do (cd "$AW" && SDD_CLAIMS_REUSE=0 CLAUDE_CODE_SESSION_ID=fetcher "$KIT/bin/jsdd" claims >/dev/null 2>&1) || true; done ) & fetcher=$!
no_ownerless "$A" "$stop" SDD_CLAIMS_REUSE=100000 & reader=$!
for _ in $(seq 1 15); do
  at "$B" bob claim 001 T2 >/dev/null
  at "$B" bob release 001 T2 >/dev/null
done
touch "$stop"; wait "$fetcher" || true; wait "$reader" || fail "$(cat "$stop.bad")"
