#!/usr/bin/env bash
# Remote claims (clones sharing a remote): no reader sees a claim without its
# owner, a claim decides from its own snapshot, every change moves the spec's
# generation, and failures and leftovers are reported and cleared.
# shellcheck source=tests/scenarios/claims-lib.sh
. "$(dirname "$0")/claims-lib.sh"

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
