#!/usr/bin/env bash
# A client (an MCP server, a script) drives the kit through JSON: coverage,
# claims, ticking tasks, and the board, each as one documented document with
# the text command's exit codes. These commands print JSON only with --json:
# skills and hooks read their text, so JSDD_OUTPUT=json leaves it alone.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
requirements "FR-NOTE-01|Add a note|M" "FR-NOTE-02|Delete a note|M" "FR-NOTE-03|Search notes|S" "FR-TAG-01|Tag a note|C"
printf '# Plan\n\n## Phase 1: Notes\n\n- [ ] Notes · FR-NOTE-01, FR-NOTE-02, FR-NOTE-03\n\n## Phase 2: Tags\n\n- [ ] Tags · FR-TAG-01\n' >PLAN.md
spec=$(jsdd new feature "Notes")
frontmatter "$spec" refs '["FR-NOTE-01"]'
frontmatter "$spec" status in-progress
spec2=$(jsdd new feature "Search")
frontmatter "$spec2" refs '["FR-NOTE-03"]'
frontmatter "$spec2" status done
git add -A && git commit -qm "[meta] Specs"

# ok <json> <jq filter> <what>: the filter must hold.
ok() { printf '%s' "$1" | jq -e "$2" >/dev/null 2>&1 || fail "$3. Got:
$1"; }
# rc <want> <command...>: the command's exit code.
rc() { local want=$1 got=0; shift; "$@" >/dev/null 2>&1 || got=$?; [ "$got" = "$want" ] || fail "'$*' exited $got, not $want"; }
# same <want> <command...>: the command's stdout must be exactly the text.
same() { local want=$1 got; shift; got=$("$@" 2>/dev/null) || true; [ "$got" = "$want" ] || fail "'$*' printed:
$got
not:
$want"; }
# jq.exe prints CRLF on Windows; values read with jq -r must compare equal.
case $OSTYPE in msys*|cygwin*) jq() { command jq "$@" | tr -d '\r'; } ;; esac

step "coverage as text: unchanged, for every filter"
same '  Must                  2   with a spec   1   done   0
  Should                1   with a spec   1   done   1

| Requirement | Pri | Specs | Text |
| --- | --- | --- | --- |
| FR-NOTE-01 | M | 001:in-progress | Add a note |
| FR-NOTE-02 | M |  | Delete a note |
| FR-NOTE-03 | S | 002:done | Search notes |' jsdd coverage --phase 1
same '  Must                  2   with a spec   1   done   0
  Should                1   with a spec   1   done   1
  Could                 1   with a spec   0   done   0

| Requirement | Pri | Specs | Text |
| --- | --- | --- | --- |
| FR-NOTE-01 | M | 001:in-progress | Add a note |
| FR-NOTE-02 | M |  | Delete a note |' jsdd coverage --priority M
same '  Must                  2   with a spec   1   done   0
  Should                1   with a spec   1   done   1
  Could                 1   with a spec   0   done   0

| Requirement | Pri | Specs | Text |
| --- | --- | --- | --- |
| FR-NOTE-02 | M |  | Delete a note |
| FR-TAG-01 | C |  | Tag a note |' jsdd coverage --missing
same '  Could                 1   with a spec   0   done   0

| Requirement | Pri | Specs | Text |
| --- | --- | --- | --- |
| FR-TAG-01 | C |  | Tag a note |' jsdd coverage FR-TAG
same 'no requirements in scope' jsdd coverage FR-NONE
same "$(jsdd coverage --missing)" env JSDD_OUTPUT=json "$KIT/bin/jsdd" coverage --missing

step "coverage as JSON: an entry per row and the text's counts, for every filter"
out=$(jsdd coverage --json)
ok "$out" '.schema == "jsdd.coverage/1" and .ok and .exit == 0' "coverage --json is not a jsdd.coverage/1 document"
ok "$out" '.data.requirements | map(.id) == ["FR-NOTE-01", "FR-NOTE-02", "FR-NOTE-03", "FR-TAG-01"]' "coverage --json does not list every row"
ok "$out" '.data.requirements[0] == { id: "FR-NOTE-01", priority: "M", text: "Add a note", specs: [{ id: "001", status: "in-progress" }], covered: true, done: false }' "FR-NOTE-01's entry is wrong"
ok "$out" '.data.requirements[2] | .specs == [{ id: "002", status: "done" }] and .done' "FR-NOTE-03 is not done"
ok "$out" '.data.requirements[1] | .specs == [] and (.covered | not) and (.done | not)' "FR-NOTE-02 is not missing"
ok "$out" '.data.summary == [{ priority: "M", total: 2, with_spec: 1, done: 0 }, { priority: "S", total: 1, with_spec: 1, done: 1 }, { priority: "C", total: 1, with_spec: 0, done: 0 }]' "the summary differs from the text's counts"
# ids <args...>: the requirement IDs coverage lists, from the text table, then from JSON.
ids_text() { jsdd coverage "$@" | awk -F ' *\\| *' '/^\| [NF]+R-/ { print $2 }' | tr '\n' ' '; }
ids_json() { jsdd coverage "$@" --json | jq -r '.data.requirements[].id' | tr '\n' ' '; }
counts_text() { jsdd coverage "$@" | awk '/with a spec/ { print $2, $NF - 0, $(NF-2) }' | tr '\n' ' '; }
counts_json() { jsdd coverage "$@" --json | jq -r '.data.summary[] | "\(.total) \(.done) \(.with_spec)"' | tr '\n' ' '; }
for f in "--phase 1" "--priority M" "--missing" "FR-TAG" "FR-NOTE-02"; do
  # shellcheck disable=SC2086  # the filter and its value
  [ "$(ids_text $f)" = "$(ids_json $f)" ] || fail "coverage $f: JSON lists $(ids_json $f), text $(ids_text $f)"
  # shellcheck disable=SC2086
  [ "$(counts_text $f)" = "$(counts_json $f)" ] || fail "coverage $f: JSON counts $(counts_json $f), text $(counts_text $f)"
done
out=$(jsdd coverage --priority M --missing --json)
ok "$out" '.data.filters == { priority: "M", missing: true } and (.data.requirements | map(.id)) == ["FR-NOTE-02"]' "--priority and --missing were not applied together"
ok "$(jsdd coverage --phase 1 --json)" '.data.scope == ["FR-NOTE-01", "FR-NOTE-02", "FR-NOTE-03"]' "--phase 1 did not resolve its scope"

step "coverage as JSON: nothing in scope is empty; no requirements file is an error"
out=$(jsdd coverage FR-NONE --json)
ok "$out" '.ok and .exit == 0 and .data.requirements == [] and .data.summary == [] and (.warnings | index("no requirements in scope"))' "an empty scope is not an empty document"
mv docs/requirements.md "$TMP/requirements.md"
out=$(jsdd coverage --json) && fail "coverage --json succeeded with no requirements file"
ok "$out" '.ok == false and .exit == 1 and .data == null and (.errors[0].message | test("no requirements file"))' "no requirements file is not reported"
rc 1 jsdd coverage --json
mv "$TMP/requirements.md" docs/requirements.md

# A spec with tasks for the claim steps, and a remote for remote mode.
tags=$(jsdd new feature "Tags")
frontmatter "$tags" status in-progress
printf '# 003 · Tasks: Tags\n\n## Tasks\n\n- [ ] **T1** Store tags · check: `test -f tags1.txt` → AC-1\n- [ ] **T2** Show tags · check: `test -f tags2.txt` → AC-1\n- [ ] **T3** List tags · check: `test -f tags3.txt` → AC-1\n' >"$(dirname "$tags")/tasks.md"
jsdd new feature "Export" >/dev/null
git add -A && git commit -qm "[meta] More specs"
git clone -q --bare . "$TMP/origin.git"
git remote add origin "$TMP/origin.git"
git fetch -q origin
remote() { SDD_CLAIMS=remote "$KIT/bin/jsdd" "$@"; }
COMMON=$(git rev-parse --git-common-dir)

step "claims as JSON: owner, since, stale, done, and branch; --mine and --prune stay text"
jsdd claim 003 T1 >/dev/null
touch tags1.txt
jsdd done 003 T1 >/dev/null
jsdd claim 003 T2 >/dev/null
as session-b jsdd claim 004 >/dev/null
edit "$COMMON/sdd-claims/004/owner" 's/^since=.*/since=1000/'
out=$(jsdd claims --json)
ok "$out" '.schema == "jsdd.claims/1" and .ok and .data.mode == "local" and .data.remote == null' "claims --json is not a local jsdd.claims/1 document"
ok "$out" '.data.claims | map("\(.spec) \(.task)") == ["003 T1", "003 T2", "004 null"]' "claims --json does not list the three claims"
ok "$out" '.data.claims[0] | .owner == "session-a" and .done and .branch == "main" and (.since | test("^[0-9-]+T[0-9:]+Z$")) and (.stale | not)' "the done task claim is wrong"
ok "$out" '.data.claims[1] | (.done | not) and .branch == null and .user == null' "the open task claim is wrong"
ok "$out" '.data.claims[2] | .owner == "session-b" and .stale and .since == "1970-01-01T00:16:40Z"' "the stale spec claim is wrong"
rc 2 jsdd claims --mine --json
rc 2 jsdd claims --prune --json
has "$(JSDD_OUTPUT=json jsdd claims)" '"schema"' && fail "JSDD_OUTPUT=json changed the claims listing"
expect "004      claimed  by session-" env JSDD_OUTPUT=json "$KIT/bin/jsdd" claims

step "claims as JSON in remote mode: the remote, and the cache when it is unreachable"
out=$(remote claims --json)
ok "$out" '.data.mode == "remote" and .data.remote.name == "origin" and (.data.remote.fetched_at | type == "string") and (.data.remote.offline | not) and .data.claims == []' "remote claims --json is wrong"
remote claim 004 >/dev/null
out=$(remote claims --json)
ok "$out" '.data.claims | length == 1 and .[0].spec == "004" and .[0].user == "scenario" and (.[0].host | type == "string")' "a remote claim carries no user or host"
git remote set-url origin "$TMP/gone.git"
out=$(SDD_CLAIMS_REUSE=0 remote claims --json)
ok "$out" '.ok and .data.remote.offline and (.data.claims | length == 1)' "an unreachable remote is not reported as offline"
rm -f "$COMMON/sdd-claims-remote.fetched"
out=$(SDD_CLAIMS_REUSE=0 remote claims --json)
ok "$out" '.data.remote.fetched_at == null and (.data.remote.offline | not)' "never fetched is not reported"
git remote set-url origin "$TMP/origin.git"
remote release 004 >/dev/null

# run <command...>: its stdout in $out and its exit code in $code.
run() { code=0; out=$("$@" 2>/dev/null) || code=$?; }
imp=$(jsdd new feature "Import")
frontmatter "$imp" status in-progress
printf '# 005 · Tasks: Import\n\n## Tasks\n\n- [ ] **T1** Read files · check: `test -f imp1.txt` → AC-1\n- [ ] **T2** Write notes · check: `test -f imp2.txt` → AC-1\n' >"$(dirname "$imp")/tasks.md"
git add -A && git commit -qm "[meta] Import spec"
local_jsdd() { "$KIT/bin/jsdd" "$@"; }
# claim_steps <runner> <mode>: claim outcomes as JSON, with one runner per claim mode.
claim_steps() {
  local r=$1 mode=$2
  run $r claim 005 --json
  [ "$code" = 0 ] || fail "$mode: claim 005 --json exited $code"
  ok "$out" '.schema == "jsdd.claim/1" and .data.outcome == "claimed" and .data.spec == "005" and .data.task == null and .data.mode == "'"$mode"'" and .data.claim.owner == "session-a" and (.data.claim.since | type == "string") and (.data.claim.stale | not)' "$mode: claiming a spec is wrong"
  run $r claim 005 --json
  ok "$out" '.data.outcome == "already_yours" and .exit == 0' "$mode: claiming a held spec again is not already_yours"
  $r release 005 >/dev/null
  run $r claim 005 next --json
  ok "$out" '.data.outcome == "claimed" and .data.task == "T1" and .data.claim.task == "T1"' "$mode: claim next is wrong"
  run $r claim 005 next --json
  ok "$out" '.data.outcome == "already_yours" and .data.task == "T1"' "$mode: claim next again is not already_yours"
  run as session-b $r claim 005 T1 --json
  [ "$code" = 6 ] || fail "$mode: claiming a held task exited $code, not 6"
  ok "$out" '.ok == false and .exit == 6 and .data.outcome == "held_by_other" and .data.claim.owner == "session-a" and (.errors[0].message | test("is claimed by"))' "$mode: a held task is not reported with its holder"
  run as session-b $r claim 005 T2 --json
  [ "$code" = 1 ] || fail "$mode: claiming a waiting task exited $code, not 1"
  ok "$out" '.data.outcome == "refused" and .data.reason == "waits_on" and .data.waits_on == ["T1"]' "$mode: a waiting task is not reported"
  run as session-b $r claim 005 --json
  [ "$code" = 1 ] || fail "$mode: claiming a spec with others' tasks exited $code, not 1"
  ok "$out" '.data.reason == "tasks_held_by_others" and (.data.others | map(.task)) == ["T1"]' "$mode: others' task claims are not reported"
  run as session-b $r claim 005 next --json
  ok "$out" '.data.reason == "no_task_free" and (.data.others | map(.task)) == ["T1"] and .exit == 1' "$mode: no free task is not reported"
  run $r claim 005 T9 --json
  ok "$out" '.data.reason == "no_such_task" and .exit == 1' "$mode: an unknown task is not reported"
  [ "$(JSDD_OUTPUT=json $r claim 005 next 2>/dev/null)" = T1 ] || fail "$mode: JSDD_OUTPUT=json changed claim's text"
  $r release 005 T1 >/dev/null
}

step "claim as JSON in local mode: outcomes, holders, and the text command's exit codes"
claim_steps local_jsdd local

step "claim as JSON in remote mode: the same outcomes"
claim_steps remote remote

step "release as JSON: released, held by another, and no claim, with the text command's exit codes"
jsdd claim 005 >/dev/null
run jsdd release 005 --json
[ "$code" = 0 ] || fail "releasing an own claim exited $code"
ok "$out" '.schema == "jsdd.release/1" and .data.outcome == "released" and .data.spec == "005" and .data.task == null and .data.mode == "local" and .data.claim.owner == "session-a"' "releasing an own claim is wrong"
[ ! -d "$COMMON/sdd-claims/005" ] || fail "release --json kept the claim"
run jsdd release 004 --json
[ "$code" = 1 ] || fail "releasing another's claim exited $code, not 1"
ok "$out" '.ok == false and .data.outcome == "held_by_other" and .data.claim.owner == "session-b" and (.errors[0].message | test("--force"))' "another's claim is not refused with its holder"
[ -d "$COMMON/sdd-claims/004" ] || fail "a refused release dropped the claim"
run jsdd release 005 T2 --json
[ "$code" = 0 ] || fail "releasing no claim exited $code"
ok "$out" '.data.outcome == "no_claim" and .data.task == "T2" and .data.claim == null' "no claim is not reported"
jsdd claim 005 T1 >/dev/null
[ "$(JSDD_OUTPUT=json jsdd release 005 T1)" = "released 005 T1" ] || fail "JSDD_OUTPUT=json changed release's text"

# Checks whose output is long, wide, or full of characters JSON must escape.
chk=$(jsdd new feature "Checks")
frontmatter "$chk" status in-progress
printf '# 006 · Tasks: Checks\n\n## Tasks\n\n- [ ] **T1** [P] Long · check: `bash t1.sh` → AC-1\n- [ ] **T2** [P] Wide · check: `bash t2.sh` → AC-1\n- [ ] **T3** [P] Escapes · check: `bash t3.sh` → AC-1\n- [ ] **T4** [P] Passes · check: `bash t4.sh` → AC-1\n' >"$(dirname "$chk")/tasks.md"
printf '%s\n' "awk 'BEGIN { for (i = 1; i <= 300; i++) print \"line \" i }'" 'exit 3' >t1.sh
printf '%s\n' "awk 'BEGIN { s = \"\"; for (i = 0; i < 102400; i++) s = s \"x\"; print s }'" 'exit 1' >t2.sh
printf '%s\n' "printf 'say \"hi\" \\\\ back \\033[31mred\\033[0m\\ttab\\n'" 'exit 1' >t3.sh
printf '%s\n' 'echo fine' >t4.sh
git add -A && git commit -qm "[meta] Checks spec"
for t in T1 T2 T3 T4; do jsdd claim 006 $t >/dev/null; done

step "done as JSON: a failing check's capped tail, its exit code, and the size of all its output"
run jsdd done 006 T1 --json
[ "$code" = 1 ] || fail "a failing check exited $code, not 1"
[ "$(printf '%s\n' "$out" | jq -s 'length')" = 1 ] || fail "done --json printed more than one document"
ok "$out" '.schema == "jsdd.done/1" and .ok == false and .data.spec == "006" and .data.item == "T1" and (.data.ticked | not) and (.data.already_ticked | not)' "a failing check's report is wrong"
ok "$out" '.data.check == { kind: "command", command: "bash t1.sh", note: null } and .data.exit_code == 3' "the failing check or its exit code is wrong"
full=$( (bash t1.sh || true) | wc -c)
ok "$out" '.data.output | .lines == 300 and .bytes == '"$((full))"' and .truncated and (.tail | split("\n") | map(select(length > 0))) == [range(101; 301) | "line \(.)"]' "the output tail is not the last 200 lines"
grep -q '^- \[ \] \*\*T1\*\*' "$(dirname "$chk")/tasks.md" || fail "a failing check ticked T1"
run jsdd done 006 T2 --json
ok "$out" '.data.output | .bytes == 102401 and .lines == 1 and .truncated and (.tail | utf8bytelength) <= 65536 and (.tail | utf8bytelength) > 60000' "one wide line is not cut to 64 KB"
run jsdd done 006 T3 --json
ok "$out" '.data.output | .tail | contains("say \"hi\" \\ back") and contains("\u001b[31mred") and contains("\ttab")' "quotes, backslashes, and escapes did not survive"
out=$(JSDD_OUTPUT=json "$KIT/bin/jsdd" done 006 T3 2>&1) || true
has "$out" "check: bash t3.sh" && ! has "$out" '"schema"' || fail "JSDD_OUTPUT=json changed done's text: $out"

step "done as JSON: a passing check ticks, and a baseline's criterion reports the same"
run jsdd done 006 T4 --json
[ "$code" = 0 ] || fail "a passing check exited $code"
ok "$out" '.ok and .data.ticked and .data.exit_code == 0 and .data.output == { tail: "fine\n", bytes: 5, lines: 1, truncated: false }' "a passing check's report is wrong"
grep -q '^- \[x\] \*\*T4\*\*' "$(dirname "$chk")/tasks.md" || fail "a passing check did not tick T4"
base=$(jsdd new baseline "Old notes")
edit "$base" 's|^- \[ \] \*\*AC-1\*\* .*|- [ ] **AC-1** Lists notes · check: `echo listed` → R1|'
jsdd claim 007 >/dev/null
run jsdd done 007 AC-1 --json
ok "$out" '.ok and .data.item == "AC-1" and .data.ticked and .data.check.command == "echo listed" and .data.output.tail == "listed\n"' "a baseline criterion's report is wrong"
jsdd release 007 >/dev/null

step "done as JSON: a manual check runs nothing; refusals carry no data"
man=$(jsdd new feature "By hand")
frontmatter "$man" status in-progress
printf '# 008 · Tasks: By hand\n\n## Tasks\n\n- [ ] **T1** [P] Try it · check: manual: a person adds a note → AC-1\n- [ ] **T2** [P] No check yet → AC-1\n- [ ] **T3** [P] Unclaimed · check: `touch ran.txt` → AC-1\n' >"$(dirname "$man")/tasks.md"
mtasks="$(dirname "$man")/tasks.md"
jsdd claim 008 T1 >/dev/null
jsdd claim 008 T2 >/dev/null
run jsdd done 008 T1 --json
[ "$code" = 1 ] || fail "a manual check without --manual exited $code, not 1"
ok "$out" '.data.check == { kind: "manual", command: null, note: null } and (.data.ticked | not) and .data.exit_code == null and .data.output == null' "a manual check is not reported as manual"
grep -q '^- \[ \] \*\*T1\*\*' "$mtasks" || fail "a manual check was ticked without a note"
run jsdd done 008 T1 --manual "scenario added a note" --json
ok "$out" '.ok and .data.ticked and .data.check == { kind: "manual", command: null, note: "scenario added a note" } and .data.output == null' "a manual tick is not reported with its note"
grep -q '^- \[x\] \*\*T1\*\*.*scenario added a note' "$mtasks" || fail "the manual tick or its note is missing"
run jsdd done 008 T2 --json
ok "$out" '.data.check.kind == "none" and (.data.ticked | not) and .exit == 1' "a task with no check is not reported"
run jsdd done 008 T3 --json
[ "$code" = 1 ] || fail "done on an unclaimed task exited $code, not 1"
ok "$out" '.data == null and (.errors[0].message | test("claim 008 T3 first"))' "an unclaimed task is not refused as an error"
[ ! -f ran.txt ] || fail "done ran the check of an unclaimed task"
run jsdd done 006 T4 --json
ok "$out" '.data == null and .exit == 1 and (.errors[0].message | test("already ticked"))' "a ticked task is not refused as an error"
jsdd release 008 T2 >/dev/null

step "status as JSON: every field it had, plus structured claims and the coverage summary"
out=$(jsdd status --json)
ok "$out" '.schema == "jsdd.status/1" and (.data | (.mode | type == "string") and (.mode_source | type == "string") and (.mode_warning | type == "null" or type == "string") and (.profile | type == "string") and (.next | type == "object") and (.assumed_decisions | type == "number") and (.counts | type == "object"))' "a top-level status field changed"
ok "$out" '.data.specs | length == 8 and all(.[]; (.id | type == "string") and (.type | type == "string") and (.status | type == "string") and (.depends_on | type == "array") and (.done | type == "number") and (.total | type == "number") and (.open_questions | type == "number") and (.title | type == "string") and (.dir | type == "string") and (.claim | type == "null" or type == "string") and (.task_note | type == "null" or type == "string") and (.parked | type == "null" or type == "object") and (.tickets | type == "array") and (.valid | type == "boolean") and has("phase"))' "a spec field of status changed"
ok "$out" '.data.specs[] | select(.id == "004") | (.claim | test("by session-")) and .claim_detail.owner == "session-b" and .claim_detail.stale and .task_claims == []' "spec 004's claim is not structured"
ok "$out" '.data.specs[] | select(.id == "003") | .claim_detail == null and (.task_claims | map("\(.task) \(.done)")) == ["T1 true", "T2 false"]' "spec 003's task claims are wrong"
ok "$out" '.data.specs[] | select(.id == "001") | .claim_detail == null and .task_claims == []' "an unclaimed spec has claims"
[ "$(printf '%s' "$out" | jq -c .data.coverage)" = "$(jsdd coverage --json | jq -c .data.summary)" ] || fail "status's coverage differs from coverage --json"
mv docs/requirements.md "$TMP/requirements.md"
ok "$(jsdd status --json)" '.ok and .data.coverage == null' "status without a requirements file has a coverage summary"
mv "$TMP/requirements.md" docs/requirements.md

step "next as JSON: an action with the skill and spec wherever next names a skill"
s=$(jsdd new feature "Approved"); frontmatter "$s" status approved                          # 009
s=$(jsdd new feature "Unclear"); printf '\n[NEEDS CLARIFICATION: which format?]\n' >>"$s"   # 010
s=$(jsdd new feature "Declined"); frontmatter "$s" status blocked                           # 011
printf '# Verify report\n\n**Decision:** declined\n' >"$(dirname "$s")/verify-report.md"
jsdd new feature "Parked" >/dev/null                                                         # 012
SDD_MODE=autopilot jsdd park 012 spec.clarify "which fields" >/dev/null
s=$(jsdd new feature "Waits"); frontmatter "$s" depends_on '["010"]'                        # 013
s=$(jsdd new feature "Finished"); frontmatter "$s" status in-progress                       # 014
printf '# 014 · Tasks\n\n## Tasks\n\n- [x] **T1** Done · check: `true` → AC-1\n' >"$(dirname "$s")/tasks.md"
out=$(jsdd next --json)
ok "$out" '.schema == "jsdd.next/1"' "next --json is not jsdd.next/1"
ok "$out" '.data | all((.ready, .parked, .waiting, .blocked)[]; (.id | type == "string") and (.type | type == "string") and (.status | type == "string") and (.title | type == "string") and (.tickets | type == "array") and has("action"))' "a field of next changed"
ok "$out" '.data.ready | all(.[]; .next | type == "string")' "a ready entry lost its next"
# action <id>: the action next --json gives a spec, as compact JSON.
action() { printf '%s' "$out" | jq -c --arg id "$1" '[(.data.ready, .data.parked, .data.waiting, .data.blocked)[] | select(.id == $id)][0].action'; }
for want in '001 {"skill":"implement","spec":"001"}' '005 {"skill":"implement","spec":"005"}' '009 {"skill":"plan","spec":"009"}' \
  '010 {"skill":"specify","spec":"010"}' '011 {"skill":"plan","spec":"011"}' '014 {"skill":"verify","spec":"014"}' \
  '007 {"skill":"baseline","spec":"007"}' '004 null' '003 null' '012 null' '013 null'; do
  [ "$(action "${want%% *}")" = "${want#* }" ] || fail "next --json gives ${want%% *} the action $(action "${want%% *}"), not ${want#* }"
done
[ "$(jsdd status --json | jq -c .data.next)" = "$(printf '%s' "$out" | jq -c .data)" ] || fail "status's next differs from next --json"
expect "009  approved    Approved" jsdd next
expect "/jsdd:plan 009" jsdd next
expect "014  in-progress Finished" jsdd next
expect "011  blocked: verification declined; resume with /jsdd:plan 011" jsdd next

step "every schema and new field a client reads here is documented"
for word in jsdd.coverage/1 jsdd.claims/1 jsdd.claim/1 jsdd.release/1 jsdd.done/1 claim_detail task_claims \
  '`action`' '`coverage`' already_yours held_by_other tasks_held_by_others no_task_free waits_on no_claim \
  already_ticked truncated with_spec fetched_at offline; do
  grep -qF -- "$word" "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not mention $word"
done
for phrase in 'no such task' 'has a check command' 'exit 0 (`released`, `no_claim`) or 1'; do
  grep -qF -- "$phrase" "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not say: $phrase"
done
