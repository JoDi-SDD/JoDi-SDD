#!/usr/bin/env bash
# The spec schema: jsdd validate checks the frontmatter of every spec (required
# keys, allowed values, the ID against the folder, dates, lists, dependencies,
# tickets), the board and status --json mark the specs that fail, and the plan
# and implement skills, jsdd claim, jsdd pr, and jsdd auto run refuse them.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
[ -f specs/jsdd.yml ] || echo "version: 1" >specs/jsdd.yml
tickets_section() { printf 'tickets:\n  system: %s\n' "$1" >>specs/jsdd.yml; }
no_tickets_section() { edit specs/jsdd.yml '/^tickets:/,$d'; }
# mkspec <ID> <slug>: a spec with valid frontmatter, written by hand.
mkspec() {
  mkdir -p "specs/$1-$2"
  printf '%s\n' '---' "id: $1" "title: \"Spec $2\"" 'type: feature' 'status: draft' 'phase:' 'depends_on: []' \
    'refs: []' 'updated: 2026-12-19' '---' '' "# $1 · Spec $2" '' '## Changelog' '' >"specs/$1-$2/spec.md"
}
# jq.exe prints CRLF on Windows; values read with jq -r must compare equal.
case $OSTYPE in msys*|cygwin*) jq() { command jq "$@" | tr -d '\r'; } ;; esac
# run <command...>: its output (stdout and stderr) into $out, its exit code into $rc.
run() { rc=0; out=$("$@" 2>&1) || rc=$?; }
# lines <text> <substring>: how many lines of the text have the substring.
lines() { printf '%s\n' "$1" | grep -cF -- "$2" || true; }
mkspec 001 notes; mkspec 002 tags; mkspec 003 search
s1=specs/001-notes/spec.md; s2=specs/002-tags/spec.md; s3=specs/003-search/spec.md
git add -A && git commit -qm "[meta] Specs"

step "valid specs pass, and a key the kit does not know is accepted"
edit "$s3" 's|^refs:|owner: sam\
refs:|'
run jsdd validate
[ $rc = 0 ] || fail "jsdd validate failed on valid specs ($rc): $out"
[ "$out" = "3 specs valid" ] || fail "expected only '3 specs valid': $out"
run jsdd validate 003
[ $rc = 0 ] && [ "$out" = "1 spec valid" ] || fail "jsdd validate 003 ($rc): $out"

step "a type and a status the kit does not know are reported with their allowed values, exit 1"
frontmatter "$s2" type widget; frontmatter "$s2" status banana
run jsdd validate
[ $rc = 1 ] || fail "expected exit 1, got $rc: $out"
has "$out" "$s2: type 'widget' is not allowed (feature, fix, spike, baseline)" || fail "no line for type: $out"
has "$out" "$s2: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)" || fail "no line for status: $out"
has "$out" "1 of 3 specs invalid" || fail "no summary: $out"
[ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 3 ] || fail "expected two problems and a summary: $out"

step "a missing key and an empty key are reported in every spec, when no ID is given"
edit "$s1" '/^title:/d'; frontmatter "$s3" status ''
run jsdd validate
[ $rc = 1 ] || fail "expected exit 1, got $rc: $out"
has "$out" "$s1: title is missing" || fail "no line for the missing title: $out"
has "$out" "$s3: status is empty" || fail "no line for the empty status: $out"
has "$out" "3 of 3 specs invalid" || fail "no summary: $out"
mkspec 001 notes; mkspec 002 tags; mkspec 003 search

step "an ID that differs from the folder's is reported; with an ID, only that spec is checked"
mkspec 011 x; s11=specs/011-x/spec.md
frontmatter "$s11" id 012; frontmatter "$s2" status banana
run jsdd validate 011
[ $rc = 1 ] || fail "expected exit 1, got $rc: $out"
has "$out" "$s11: id '012' is not allowed (011, the number its folder name starts with)" || fail "no line for the id: $out"
! has "$out" "$s2" || fail "validate 011 reported another spec: $out"
has "$out" "1 of 1 specs invalid" || fail "no summary for one spec: $out"
run jsdd validate 1
[ $rc = 0 ] || fail "validate 1 did not check spec 001: $out"
run jsdd validate 099
[ $rc = 2 ] || fail "an unknown ID exits $rc, not 2: $out"
run jsdd validate 001 002
[ $rc = 2 ] || fail "two IDs exit $rc, not 2: $out"
mkspec 002 tags; frontmatter "$s11" id 011

# problem <text>: jsdd validate 011 fails with exactly one problem, which has the text.
problem() {
  run jsdd validate 011
  [ $rc = 1 ] || fail "expected exit 1 for '$1', got $rc: $out"
  has "$out" "$s11: $1" || fail "no line '$1': $out"
  [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 2 ] || fail "expected one problem and a summary for '$1': $out"
}
valid() { run jsdd validate 011; [ $rc = 0 ] || fail "$1 is refused: $out"; }

step "updated must be a calendar date"
frontmatter "$s11" updated soon; problem "updated 'soon' is not allowed (a date, YYYY-MM-DD)"
frontmatter "$s11" updated 2026-02-30; problem "updated '2026-02-30' is not allowed"
frontmatter "$s11" updated 2026-13-01; problem "updated '2026-13-01' is not allowed"
frontmatter "$s11" updated 2025-02-29; problem "updated '2025-02-29' is not allowed"
frontmatter "$s11" updated 2024-02-29; valid "a leap day"
frontmatter "$s11" updated '"2026-12-19"'; valid "a quoted date"

step "phase must be a whole number, or empty"
frontmatter "$s11" phase one; problem "phase 'one' is not allowed (a whole number, or empty)"
frontmatter "$s11" phase 2; valid "phase: 2"
frontmatter "$s11" phase ''; valid "an empty phase"

step "a block list is reported once, even when an item has a colon; a value that is no list is reported"
edit "$s11" 's|^refs:.*|refs:\
  - "PLAN.md: Baseline: Notes"\
  - status: banana\
  - FR-SPEC-01|'
problem 'refs is a block list; write it on one line: refs: ["a", "b"]'
frontmatter "$s11" refs FR-SPEC-01
edit "$s11" '/^  - /d'
problem "refs 'FR-SPEC-01' is not allowed (a one-line list: refs: [\"a\", \"b\"])"
frontmatter "$s11" refs '["PLAN.md: Baseline: Notes", "FR-SPEC-01"]'; valid "a one-line list"
frontmatter "$s11" refs ''; valid "an empty refs"
frontmatter "$s11" refs '[]'

step "depends_on must be a one-line list of specs that exist"
frontmatter "$s11" depends_on '["099"]'; problem "depends_on '099' is not allowed (the ID of a spec in specs/, as \"001\")"
frontmatter "$s11" depends_on '["001", "notes"]'; problem "depends_on 'notes' is not allowed"
frontmatter "$s11" depends_on 001; problem "depends_on '001' is not allowed (a one-line list: depends_on: [\"a\", \"b\"])"
frontmatter "$s11" depends_on '["001", 002]'; valid "depends_on on two specs"
frontmatter "$s11" depends_on '[]'

step "with ticketing on, a tickets entry must be an issue reference; with it off, tickets are not checked"
edit "$s11" 's|^refs:|tickets: ["issue 4", "#7", "o/r#9"]\
refs:|'
valid "a tickets entry while ticketing is off"
tickets_section github
problem "tickets 'issue 4' is not allowed (#n or owner/repo#n)"
frontmatter "$s11" tickets '#7'; problem "tickets '#7' is not allowed (a one-line list: tickets: [\"a\", \"b\"])"
frontmatter "$s11" tickets '["#7", "o/r#9"]'; valid "two issue references"

step "tickets_read must be a UTC time, quoted or not"
edit "$s11" 's|^refs:|tickets_read: "yesterday"\
refs:|'
problem "tickets_read 'yesterday' is not allowed (a UTC time, YYYY-MM-DDTHH:MM:SSZ)"
frontmatter "$s11" tickets_read '"2026-12-19T25:00:00Z"'; problem "tickets_read '2026-12-19T25:00:00Z' is not allowed"
frontmatter "$s11" tickets_read 2026-12-19T10:00:00Z; valid "an unquoted UTC time"
frontmatter "$s11" tickets_read '"2026-12-19T10:00:00Z"'; valid "a quoted UTC time"
no_tickets_section

step "a spec with CRLF line endings is read the same, and one without frontmatter is reported"
awk '{ printf "%s\r\n", $0 }' "$s11" >"$s11.tmp" && mv "$s11.tmp" "$s11"
valid "a spec with CRLF line endings"
# Git for Windows' awk may drop the carriage return as it reads: match the line without it.
awk '{ sub(/\r$/, ""); if ($0 == "status: draft") $0 = "status: banana"; printf "%s\r\n", $0 }' "$s11" >"$s11.tmp" && mv "$s11.tmp" "$s11"
problem "status 'banana' is not allowed (draft, approved"
printf '# 011 · X\n\nNo frontmatter.\n' >"$s11"; problem "frontmatter is missing (the file must start with a --- line)"
printf '%s\n' '---' 'id: 011' 'title: "X"' >"$s11"; problem "frontmatter is not closed (no second --- line)"
: >"$s11"; problem "frontmatter is missing"
mkspec 011 x

step "every spec of this repository is valid"
mkdir "$TMP/kit" && cp -R "$KIT/specs" "$TMP/kit/specs"
rc=0; out=$(SDD_ROOT="$TMP/kit" jsdd validate 2>&1) || rc=$?
[ $rc = 0 ] || fail "the kit's own specs are invalid: $out"

step "validate --json prints a jsdd.validate/1 document with the same problems and exit code as the text"
frontmatter "$s2" type widget; frontmatter "$s2" status banana; edit "$s1" '/^title:/d'
run jsdd validate; text=$out; text_rc=$rc
rc=0; json=$(jsdd validate --json 2>/dev/null) || rc=$?
[ $rc = "$text_rc" ] && [ $rc = 1 ] || fail "validate --json exits $rc, the text $text_rc"
[ "$(printf '%s' "$json" | jq -r '.schema, .ok, .exit')" = "jsdd.validate/1
false
1" ] || fail "unexpected envelope: $json"
[ "$(printf '%s' "$json" | jq -c '.data | [.valid, .checked, .invalid]')" = '[false,4,2]' ] || fail "unexpected totals: $json"
[ "$(printf '%s' "$json" | jq -c '[.data.specs[] | [.id, .valid]]')" = '[["001",false],["002",false],["003",true],["011",true]]' ] || fail "unexpected specs: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs[1] | keys, (.problems[0] | keys)')" = '["file","id","problems","valid"]
["allowed","key","message","value"]' ] || fail "unexpected keys: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs[1].problems | map([.key, .value])')" = '[["type","widget"],["status","banana"]]' ] || fail "unexpected problems of 002: $json"
[ "$(printf '%s' "$json" | jq -r '.data.specs[1].problems[1].allowed')" = "draft, approved, planned, in-progress, done, blocked, dropped" ] || fail "no allowed values: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs[0].problems | map([.key, .value])')" = '[["title",null]]' ] || fail "a missing key has a value: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs[2] | [.file, .problems]')" = '["specs/003-search/spec.md",[]]' ] || fail "unexpected valid spec: $json"
[ "$(printf '%s' "$json" | jq -r '.data.specs[] | .file as $f | .problems[] | "\($f): \(.message)"')" = "$(printf '%s\n' "$text" | sed '$d')" ] || fail "the JSON problems differ from the text: $json
$text"
has "$(printf '%s' "$json" | jq -r '.errors[0].message')" "2 of 4 specs invalid" || fail "the error does not say how many are invalid: $json"
[ "$(jsdd validate 002 --json 2>/dev/null | jq -c '.data | [.checked, .invalid, .specs[0].id]')" = '[1,1,"002"]' ] || fail "validate 002 --json did not check only 002"
mkspec 001 notes; mkspec 002 tags
rc=0; json=$(jsdd validate --json) || rc=$?
[ $rc = 0 ] && [ "$(printf '%s' "$json" | jq -c '[.ok, .data.valid, .data.checked, .data.invalid]')" = '[true,true,4,0]' ] || fail "valid specs ($rc): $json"

step "validate prints JSON only with --json, and docs/machine-output.md lists the schema"
[ "$(JSDD_OUTPUT=json jsdd validate)" = "4 specs valid" ] || fail "JSDD_OUTPUT=json changed validate's text"
grep -q 'jsdd.validate/1' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not list jsdd.validate/1"

step "the board marks an invalid spec on its row and counts it; status --json says which specs are valid"
before=$(jsdd status --json | jq -c '.data.specs | map(del(.valid))')
[ "$(jsdd status --json | jq -c '[.data.specs[].valid]')" = '[true,true,true,true]' ] || fail "a valid spec is not valid in status --json"
! has "$(jsdd status 2>&1)" "invalid" || fail "the board says invalid while every spec is valid: $(jsdd status 2>&1)"
frontmatter "$s2" type widget
out=$(jsdd status 2>&1)
has "$out" "| 002 | widget | draft, invalid |" || fail "the row of 002 is not marked: $out"
[ "$(lines "$out" ", invalid |")" = 1 ] || fail "another row is marked invalid: $out"
has "$out" "4 specs: draft 4, 1 invalid" || fail "the board does not count the invalid spec: $out"
json=$(jsdd status --json)
[ "$(printf '%s' "$json" | jq -c '[.data.specs[] | select(.valid | not) | .dir]')" = '["002-tags"]' ] || fail "status --json does not mark only 002: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs | map(del(.valid)) | map(select(.id != "002"))')" = "$(printf '%s' "$before" | jq -c 'map(select(.id != "002"))')" ] || fail "an existing field of status --json changed"
jsdd status --write >/dev/null 2>&1
grep -qF "| 002 | widget | draft, invalid |" specs/STATUS.md || fail "specs/STATUS.md does not mark 002"

step "a spec whose id is wrong or missing is marked by its folder"
mkspec 002 tags; frontmatter "$s11" id 012
out=$(jsdd status 2>&1)
has "$out" "| 012 | feature | draft, invalid |" || fail "the spec in 011-x is not marked: $out"
[ "$(jsdd status --json | jq -c '[.data.specs[] | select(.valid | not) | .dir]')" = '["011-x"]' ] || fail "status --json does not mark 011-x"
edit "$s11" '/^id:/d'
[ "$(jsdd status --json 2>/dev/null | jq -c '[.data.specs[] | select(.valid | not) | .dir]')" = '["011-x"]' ] || fail "status --json does not mark a spec with no id"
has "$(jsdd status 2>&1)" "1 invalid" || fail "the board does not count a spec with no id"
mkspec 011 x

step "an invalid spec is still claimed while it is a draft, or its status is unknown, so it can be fixed"
git add -A && git commit -qm "[meta] Specs to work on"
frontmatter "$s1" type widget
expect "claimed 001" jsdd claim 001
jsdd release 001 >/dev/null
frontmatter "$s2" status banana
out=$(jsdd claim 002 2>/dev/null) || fail "a claim on a spec with an unknown status was refused"
has "$out" "claimed 002" || fail "unexpected output for the claim on 002: $out"
jsdd release 002 >/dev/null 2>&1
[ "$(jsdd claim 001 --json | jq -c '.data | [.outcome, .problems]')" = '["claimed",[]]' ] || fail "claim --json on an invalid draft is not claimed with problems []"
jsdd release 001 >/dev/null
mkspec 002 tags

step "past draft, a claim on an invalid spec is refused with its problems, for the spec and for a task"
printf '%s\n' '# Tasks' '' '## Tasks' '' '- [ ] **T1** Do it → AC-1' '  - check: `true`' >specs/001-notes/tasks.md
frontmatter "$s1" status planned
run jsdd claim 001
[ $rc = 1 ] || fail "claim 001 exits $rc, not 1: $out"
has "$out" "001 is invalid: type 'widget' is not allowed (feature, fix, spike, baseline); fix its frontmatter (jsdd validate 001)" || fail "the refusal does not name the problem: $out"
run jsdd claim 001 next
[ $rc = 1 ] && has "$out" "001 is invalid" && has "$out" "jsdd validate 001" || fail "claim 001 next was not refused ($rc): $out"
run jsdd claim 001 T1
[ $rc = 1 ] && has "$out" "001 is invalid" || fail "claim 001 T1 was not refused ($rc): $out"
[ -z "$(jsdd claims --mine)" ] || fail "a refused claim left a claim: $(jsdd claims --mine)"
rc=0; json=$(jsdd claim 001 --json 2>/dev/null) || rc=$?
[ $rc = 1 ] || fail "claim --json exits $rc, not 1"
[ "$(printf '%s' "$json" | jq -c '.data | [.outcome, .reason, .spec, .claim]')" = '["refused","invalid_spec","001",null]' ] || fail "unexpected refusal: $json"
[ "$(printf '%s' "$json" | jq -c '.data.problems | map([.key, .value, .allowed])')" = '[["type","widget","feature, fix, spike, baseline"]]' ] || fail "the refusal does not carry the problems: $json"
has "$(printf '%s' "$json" | jq -r '.errors[0].message')" "jsdd validate 001" || fail "the error does not point to jsdd validate: $json"
grep -q 'invalid_spec' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not list invalid_spec"

step "once the frontmatter is fixed, the claim works"
frontmatter "$s1" type feature
expect "T1" jsdd claim 001 next
jsdd release 001 T1 >/dev/null

step "jsdd pr refuses an invalid spec: the body, --title, and --ready"
jsdd pr 001 >/dev/null || fail "jsdd pr refused a valid spec"
frontmatter "$s1" type widget
for opt in "" --title --ready; do
  # shellcheck disable=SC2086  # no option is no argument
  run jsdd pr 001 $opt
  [ $rc = 1 ] || fail "jsdd pr 001 $opt exits $rc, not 1: $out"
  has "$out" "001 is invalid: type 'widget' is not allowed (feature, fix, spike, baseline); fix its frontmatter (jsdd validate 001)" || fail "jsdd pr 001 $opt does not name the problem: $out"
  ! has "$out" "Spec [001]" || fail "jsdd pr 001 $opt still printed a body: $out"
done

step "jsdd auto run refuses an invalid spec before it starts anything, in text and in JSON"
printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
run env SDD_MODE=autopilot JSDD_CLAUDE=false "$KIT/bin/jsdd" auto run 001
[ $rc = 1 ] || fail "auto run 001 exits $rc, not 1: $out"
has "$out" "001 is invalid: type 'widget' is not allowed" && has "$out" "jsdd validate 001" || fail "auto run does not name the problem: $out"
rc=0; json=$(SDD_MODE=autopilot JSDD_CLAUDE=false jsdd auto run 001 --json 2>/dev/null) || rc=$?
[ $rc = 1 ] || fail "auto run --json exits $rc, not 1: $json"
[ "$(printf '%s' "$json" | jq -r '.schema, .ok, .errors[0].code')" = "jsdd.auto-run/1
false
failed" ] || fail "unexpected envelope: $json"
has "$(printf '%s' "$json" | jq -r '.errors[0].message')" "type 'widget' is not allowed (feature, fix, spike, baseline); fix its frontmatter (jsdd validate 001)" || fail "auto run --json does not carry the problems: $json"
[ ! -d .git/jsdd-runs ] || fail "a refused auto run started a run folder"

step "the queue skips an invalid spec, so a loop never takes it"
frontmatter "$s2" status approved
json=$(SDD_MODE=autopilot jsdd auto queue --json)
[ "$(printf '%s' "$json" | jq -c '.data.skip | map(select(.id == "001")) | map([.reason, .detail])')" = '[["invalid_spec","invalid frontmatter: run jsdd validate 001"]]' ] || fail "the queue does not skip 001 as invalid_spec: $json"
[ "$(printf '%s' "$json" | jq -c '[.data.take[].id] | index("001")')" = null ] || fail "the queue takes an invalid spec: $json"
[ "$(printf '%s' "$json" | jq -c '[.data.take[].id] | index("002") != null')" = true ] || fail "the queue lost a valid spec: $json"
! has "$(SDD_MODE=autopilot jsdd auto queue | cut -f1)" 001 || fail "the text queue lists 001"
grep -q '`invalid_spec` | ' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not list the invalid_spec skip"
frontmatter "$s1" type feature
[ "$(SDD_MODE=autopilot jsdd auto queue --json | jq -c '[.data.take[].id] | index("001") != null')" = true ] || fail "the queue does not take 001 once it is valid"
frontmatter "$s2" status draft
printf 'version: 1\n' >specs/jsdd.yml

step "the plan and implement skills run jsdd validate at their gate, before they claim anything"
for sk in plan implement; do
  f="$KIT/skills/$sk/SKILL.md"
  g=$(grep -n '^## 1\. Gate' "$f" | head -1 | cut -d: -f1)
  v=$(grep -n '^- Run `jsdd validate <ID>`\. If it fails, list its problems, change nothing, and stop' "$f" | head -1 | cut -d: -f1)
  c=$(grep -n 'jsdd claim <ID>' "$f" | head -1 | cut -d: -f1)
  n=$(grep -n '^## 2\. ' "$f" | head -1 | cut -d: -f1)
  [ -n "$g" ] && [ -n "$v" ] && [ -n "$c" ] && [ -n "$n" ] || fail "the $sk skill has no gate that runs jsdd validate"
  [ "$v" -gt "$g" ] && [ "$v" -lt "$n" ] || fail "the $sk skill does not run jsdd validate in its Gate step"
  [ "$v" -lt "$c" ] || fail "the $sk skill claims the spec before it runs jsdd validate"
  # Nothing before it in the gate changes a file: only opening the spec comes first.
  [ "$v" -le $((g + 3)) ] || fail "the $sk skill does not run jsdd validate first in its gate"
  sed -n "${v}p" "$f" | grep -q 'for a `draft` spec, or one whose status the kit does not know, suggest the specify skill' || fail "the $sk skill's gate does not point a draft spec, or one with an unknown status, to the specify skill"
  sed -n "${v}p" "$f" | grep -q 'for any other, fixing it by hand, since a claim on it is refused' || fail "the $sk skill's gate does not say what to do past draft"
done
grep -q 'If `jsdd pr <ID>` refuses the spec because its frontmatter is invalid' "$KIT/skills/auto/SKILL.md" || fail "the auto skill does not stop when jsdd pr refuses an invalid spec"

step "what the gate runs stops on an invalid spec and changes no file"
frontmatter "$s1" type widget
git add -A && git commit -qm "[meta] An invalid spec"
run jsdd validate 001
[ $rc = 1 ] && has "$out" "$s1: type 'widget' is not allowed" || fail "the gate's command did not fail with the problem ($rc): $out"
[ -z "$(git status --porcelain)" ] || fail "jsdd validate changed a file: $(git status --porcelain)"
frontmatter "$s1" type feature

step "the upgrade notice is shown once per clone, and only while a spec is invalid"
! has "$(jsdd notices --all)" "invalid frontmatter" || fail "the notice applies while every spec is valid: $(jsdd notices --all)"
! has "$(jsdd notices)" "invalid frontmatter" || fail "the notice was shown while every spec is valid"
frontmatter "$s1" type widget; frontmatter "$s2" status banana
out=$(jsdd notices 2>/dev/null)
has "$out" "Specs with invalid frontmatter now stop the plan and implement skills, jsdd claim, jsdd pr, and jsdd auto run. 2 specs here fail: run jsdd validate" || fail "the notice was not shown: $out"
! has "$(jsdd notices 2>/dev/null)" "invalid frontmatter" || fail "the notice was shown twice"
has "$(jsdd notices --all 2>/dev/null)" "2 specs here fail" || fail "notices --all does not list the notice while it applies"
mkspec 002 tags
has "$(jsdd notices --all)" "1 spec here fails" || fail "the notice does not count one spec: $(jsdd notices --all)"
out=$(printf '{"cwd":"%s"}' "$PWD" | CLAUDE_CODE_SESSION_ID=session-b bash "$KIT/hooks/session-start.sh" 2>&1)
has "$out" ", invalid |" || fail "the session-start board does not mark the invalid spec: $out"
frontmatter "$s1" type feature
! has "$(jsdd notices --all)" "invalid frontmatter" || fail "the notice still applies once the specs are valid"

step "the changelog entry has an Upgrading note, and the workflow guide lists the command"
awk '/^## / { on = 0 } /^- \*\*Spec frontmatter is checked/ { on = 1 } on && /^### Upgrading/ { found = 1 } END { exit !found }' "$KIT/CHANGELOG.md" \
  || fail "the changelog entry for the spec schema has no ### Upgrading note"
grep -q '^jsdd validate ' "$KIT/starters/specs/README.md" || fail "starters/specs/README.md does not list jsdd validate"
has "$(jsdd --help)" "validate [<ID>]" || fail "jsdd --help does not list validate"

step "a tab in a bad value does not cut the problem's line, in text or in JSON"
printf '%s\n' '---' 'id: 011' 'title: "X"' 'type: feature' "status: a$(printf '\t')b" 'updated: 2026-12-19' '---' >"$s11"
problem "status 'a b' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)"
json=$(jsdd validate 011 --json 2>/dev/null) || true
[ "$(printf '%s' "$json" | jq -c '.data.specs[0].problems | map([.key, .value])')" = '[["status","a b"]]' ] || fail "the JSON value is cut or null: $json"
[ "$(printf '%s' "$json" | jq -r '.data.specs[0].problems[0].message')" = "status 'a b' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)" ] || fail "the JSON message is cut: $json"
frontmatter "$s11" status planned
tab=$(printf '\t')
edit "$s11" "s|^updated:|depends_on: [\"9${tab}9\"]\\
updated:|"
run jsdd claim 011
[ $rc = 1 ] && has "$out" "011 is invalid: depends_on '9 9' is not allowed (the ID of a spec in specs/, as \"001\"); fix its frontmatter (jsdd validate 011)" || fail "the refusal's line is cut ($rc): $out"
mkspec 011 x

step "an optional key that is empty or missing is never a problem"
tickets_section github
printf '%s\n' '---' 'id: 011' 'title: "X"' 'type: feature' 'status: draft' 'phase:' 'depends_on:' 'refs:' 'tickets:' \
  'tickets_read:' 'updated: 2026-12-19' '---' '' '# 011 · X' >"$s11"
valid "a spec whose five optional keys are empty"
printf '%s\n' '---' 'id: 011' 'title: "X"' 'type: feature' 'status: draft' 'updated: 2026-12-19' '---' '' '# 011 · X' >"$s11"
valid "a spec with only the five mandatory keys"
[ "$(jsdd validate 011)" = "1 spec valid" ] || fail "a spec with only the mandatory keys is reported: $(jsdd validate 011)"
no_tickets_section
mkspec 011 x

step "jsdd next lists an invalid spec once, as invalid, and in no other list; done and dropped ones are left out"
for n in 021 022 023 024 025 026 027 028 029; do mkspec $n s$n; done
sp() { echo "specs/$1-s$1/spec.md"; }
frontmatter "$(sp 021)" status planned
edit "$(sp 023)" 's|^refs:|parked: "spec.clarify: which fields"\
refs:|'
frontmatter "$(sp 024)" depends_on '["002"]'
frontmatter "$(sp 025)" status blocked
frontmatter "$(sp 026)" status done
frontmatter "$(sp 027)" status dropped
frontmatter "$(sp 028)" depends_on '["002"]'
edit "$(sp 029)" 's|^refs:|parked: "spec.clarify: which name"\
refs:|'
jsdd validate >/dev/null || fail "the specs are not valid before the step: $(jsdd validate)"
before=$(jsdd next); before_json=$(jsdd next --json | jq -c .data)
! has "$before" "Invalid frontmatter:" || fail "next has an Invalid section while every spec is valid: $before"
[ "$(printf '%s' "$before_json" | jq -c '[keys, .invalid]')" = '[["blocked","invalid","parked","ready","waiting"],[]]' ] || fail "next --json has no empty invalid list: $before_json"
bad="021 022 023 024 025"
for n in 021 023 024 025 026 027; do frontmatter "$(sp $n)" phase one; done
frontmatter "$(sp 022)" status banana
out=$(jsdd next 2>/dev/null)
for n in $bad; do
  [ "$(lines "$out" "  $n ")" = 1 ] || fail "$n is not listed exactly once: $out"
  has "$out" "  $n  jsdd validate $n" || fail "$n is not listed as invalid with the command to run: $out"
done
! has "$out" "026" && ! has "$out" "027" || fail "an invalid done or dropped spec is listed: $out"
[ "$(lines "$out" "waiting on")" = 1 ] || fail "an invalid spec is still listed as waiting: $out"
[ "$(lines "$out" "parked at")" = 1 ] || fail "an invalid spec is still listed as parked: $out"
! has "$out" "025  blocked" || fail "an invalid spec is still listed as blocked: $out"
[ "$(printf '%s\n' "$out" | grep -n '^Invalid frontmatter:$' | cut -d: -f1)" -lt "$(printf '%s\n' "$out" | grep -n '^Waiting for you:$' | cut -d: -f1)" ] || fail "the Invalid section is not before Waiting for you: $out"
# The lines of the valid specs are the ones next printed before.
for n in 001 002 003 011 028 029; do
  [ "$(printf '%s\n' "$out" | grep "^  $n ")" = "$(printf '%s\n' "$before" | grep "^  $n ")" ] || fail "the line of the valid spec $n changed: $out"
done
st=$(jsdd status 2>/dev/null)
has "${st#*Next up:}" "Invalid frontmatter:" && has "${st#*Next up:}" "  021  jsdd validate 021" || fail "Next up under the board does not list the invalid specs: $st"
json=$(jsdd next --json 2>/dev/null | jq -c .data)
[ "$(printf '%s' "$json" | jq -c '[.invalid[].id]')" = '["021","022","023","024","025"]' ] || fail "next --json does not list the invalid specs: $json"
[ "$(printf '%s' "$json" | jq -c '.invalid[0] | [keys, .next, .action, .status, .type, .title]')" = '[["action","id","next","status","tickets","title","type"],"jsdd validate 021",null,"planned","feature","Spec s021"]' ] || fail "unexpected invalid entry: $json"
[ "$(printf '%s' "$json" | jq -r '.invalid[1].status')" = banana ] || fail "the invalid entry does not keep the status as written: $json"
# The other lists are the ones from before, without the invalid specs.
[ "$(printf '%s' "$json" | jq -c 'del(.invalid)')" = "$(printf '%s' "$before_json" | jq -c 'del(.invalid) | map_values(map(select(.id | IN("021", "022", "023", "024", "025") | not)))')" ] || fail "another list of next --json changed: $json"
[ "$(jsdd status --json 2>/dev/null | jq -c .data.next)" = "$json" ] || fail "status --json's next differs from next --json"
grep -q '`invalid\[\]`' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not document invalid[]"
for n in 021 023 024 025 026 027; do frontmatter "$(sp $n)" phase ''; done
frontmatter "$(sp 022)" status draft
[ "$(jsdd next)" = "$before" ] || fail "next is not as before once the specs are fixed: $(jsdd next)"
[ "$(jsdd next --json | jq -c .data)" = "$before_json" ] || fail "next --json is not as before once the specs are fixed"

step "jsdd next reads a spec by its folder: a repeated or missing id touches no other spec's line"
mkspec 031 dup; mkspec 032 bare
frontmatter specs/031-dup/spec.md id 002
edit specs/032-bare/spec.md '/^id:/d; /^type:/d; /^title:/d'
out=$(jsdd next 2>/dev/null)
has "$out" "  031  jsdd validate 031" && [ "$(lines "$out" "jsdd validate 031")" = 1 ] || fail "the spec in folder 031 is not listed once by its folder: $out"
has "$out" "  032  jsdd validate 032" && [ "$(lines "$out" "jsdd validate 032")" = 1 ] || fail "the spec in folder 032 is not listed once by its folder: $out"
[ "$(printf '%s\n' "$out" | grep "^  002 ")" = "$(printf '%s\n' "$before" | grep "^  002 ")" ] || fail "the line of 002 changed when another spec took its id: $out"
[ "$(printf '%s\n' "$out" | grep "waiting on")" = "$(printf '%s\n' "$before" | grep "waiting on")" ] || fail "the waiting lines changed: $out"
json=$(jsdd next --json 2>/dev/null | jq -c .data)
[ "$(printf '%s' "$json" | jq -c '[.[][] | select((.id // "") == "")] | length')" = 0 ] || fail "an entry of next --json has no id: $json"
[ "$(printf '%s' "$json" | jq -c '[.invalid[] | [.id, .type, .status, .title]]')" = '[["031","feature","draft","Spec dup"],["032",null,"draft",""]]' ] || fail "unexpected invalid entries: $json"
[ "$(printf '%s' "$json" | jq -c 'del(.invalid)')" = "$(printf '%s' "$before_json" | jq -c 'del(.invalid)')" ] || fail "another list changed when a spec took 002's id: $json"
rm -rf specs/02[1-9]-* specs/03[12]-*
jsdd validate >/dev/null || fail "the specs are not valid after the step: $(jsdd validate)"

step "with only invalid specs unfinished, next does not say there is nothing actionable"
mkdir -p "$TMP/only/specs/001-a"
printf '%s\n' '---' 'id: 001' 'title: "A"' 'type: feature' 'status: draft' 'phase: one' 'updated: 2026-12-19' '---' >"$TMP/only/specs/001-a/spec.md"
out=$(SDD_ROOT="$TMP/only" jsdd next 2>/dev/null)
has "$out" "  001  jsdd validate 001" || fail "the only spec is not listed as invalid: $out"
! has "$out" "nothing actionable" || fail "next says nothing is actionable beside an invalid spec: $out"
printf '%s\n' '---' 'id: 001' 'title: "A"' 'type: feature' 'status: done' 'updated: 2026-12-19' '---' >"$TMP/only/specs/001-a/spec.md"
has "$(SDD_ROOT="$TMP/only" jsdd next 2>/dev/null)" "nothing actionable" || fail "next no longer says nothing is actionable when every spec is done"

step "the workflow guide says which frontmatter keys are mandatory and which optional, with the form of each value"
guide="$KIT/starters/specs/README.md"
for k in id title type status updated; do
  grep -q "^| \`$k\` | mandatory | ..*|\$" "$guide" || fail "the guide does not name $k as mandatory, with its value"
done
for k in phase depends_on refs tickets tickets_read; do
  grep -q "^| \`$k\` | optional | ..*|\$" "$guide" || fail "the guide does not name $k as optional, with its value"
done
grep -q '^| `updated` | mandatory | a calendar date, `YYYY-MM-DD` |$' "$guide" || fail "the guide does not give the form of updated"
grep -q '^| `depends_on` | optional | a one-line list of the IDs of specs that exist' "$guide" || fail "the guide does not give the form of depends_on"
grep -q 'An optional key may be left out or left empty' "$guide" || fail "the guide does not say an empty optional key passes"
grep -q '^title: ' "$guide" || fail "the guide's frontmatter example has no title"
# The project's copy has the same table.
jsdd init >/dev/null
grep -q '^| `tickets_read` | optional | ' specs/README.md || fail "jsdd init did not bring the table into specs/README.md"

step "a tab in a frontmatter value does not shift the board, next, status --json, or the queue"
tab=$(printf '\t')
mkspec 041 tabst; mkspec 042 tabtitle; mkspec 043 tabdeps; mkspec 044 twost
frontmatter specs/041-tabst/spec.md status "a${tab}b"
frontmatter specs/042-tabtitle/spec.md title "\"Tab${tab}title\""
frontmatter specs/043-tabdeps/spec.md depends_on "[\"001\",${tab}\"003\"]"
frontmatter specs/044-twost/spec.md status "draft${tab}approved"
run jsdd validate
has "$out" "2 of 8 specs invalid" && has "$out" "specs/041-tabst/spec.md: status 'a b' is not allowed" && has "$out" "specs/044-twost/spec.md: status 'draft approved' is not allowed" || fail "validate does not report only the two specs with a tab in their status: $out"
out=$(jsdd status 2>/dev/null)
has "$out" "| 041 | feature | a b, invalid |" || fail "the board row of 041 is not one row marked invalid: $out"
has "$out" "| 044 | feature | draft approved, invalid |" || fail "the board row of 044 is not one row marked invalid: $out"
has "$out" "[Tab title](042-tabtitle/)" && has "$out" "| 042 | feature | draft |" || fail "the board row of the valid spec with a tab in its title is wrong: $out"
has "$out" "| 043 | feature | draft | - | - |  | 001,003 |" || fail "the board row of the spec with a tab in depends_on is wrong: $out"
[ "$(printf '%s\n' "${out%%Next up:*}" | grep -c '^| 0')" = 8 ] || fail "the board does not have one row per spec: $out"
has "$out" "8 specs:" && has "$out" "2 invalid" || fail "the board does not count 8 specs, 2 invalid: $out"
err=$(jsdd status 2>&1 >/dev/null)
has "$err" "warning: 041 has unknown status 'a b'" && has "$err" "warning: 044 has unknown status 'draft approved'" || fail "the unknown-status warning is gone for a status with a tab: $err"
out=$(jsdd next 2>/dev/null)
for n in 041 044; do
  has "$out" "  $n  jsdd validate $n" && [ "$(lines "$out" "  $n ")" = 1 ] || fail "$n is not listed once as invalid: $out"
done
has "$(printf '%s\n' "$out" | grep '^  042 ')" "Tab title" || fail "the valid spec with a tab in its title is not listed under its ID: $out"
has "$out" "  043  waiting on 001 003" || fail "the spec with a tab in depends_on does not wait on both specs: $out"
json=$(jsdd next --json 2>/dev/null | jq -c .data)
[ "$(printf '%s' "$json" | jq -c '[.invalid[] | [.id, .status]]')" = '[["041","a b"],["044","draft approved"]]' ] || fail "next --json does not list the two invalid specs with their status: $json"
[ "$(printf '%s' "$json" | jq -c '[.ready[] | select(.id == "042") | .title]')" = '["Tab title"]' ] || fail "next --json does not have 042 in ready under its ID: $json"
[ "$(printf '%s' "$json" | jq -c '[.waiting[] | select(.id == "043") | .waiting_on]')" = '[["001","003"]]' ] || fail "next --json does not have 043 waiting on both specs: $json"
rc=0; json=$(jsdd status --json 2>/dev/null) || rc=$?
[ $rc = 0 ] || fail "status --json exits $rc with a tab in a frontmatter value"
[ "$(printf '%s' "$json" | jq -c '[.data.specs[] | select(.valid | not) | .dir]')" = '["041-tabst","044-twost"]' ] || fail "status --json does not mark only the two invalid specs: $json"
[ "$(printf '%s' "$json" | jq -c '.data.specs | length')" = 8 ] || fail "status --json does not have one entry per spec"
printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
json=$(SDD_MODE=autopilot jsdd auto queue --json 2>/dev/null)
[ "$(printf '%s' "$json" | jq -c '[.data.take[].id] | index("042") != null')" = true ] || fail "the queue does not take the valid spec with a tab in its title: $json"
! has "$(printf '%s' "$json" | jq -r '.warnings[]')" "awk" || fail "the queue's awk failed on a tab: $json"
printf 'version: 1\n' >specs/jsdd.yml
grep -q 'a tab as a space' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not say a tab is shown as a space"
rm -rf specs/04[1-4]-*
jsdd validate >/dev/null || fail "the specs are not valid after the step: $(jsdd validate)"

step "the queue skips an invalid spec with no title or no id as invalid_spec, by its folder"
printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
queue() { SDD_MODE=autopilot jsdd auto queue "$@"; }
mkspec 051 notitle; mkspec 052 noid; mkspec 053 dupid; mkspec 054 waits; mkspec 055 blockednoid
for n in 051-notitle 052-noid 053-dupid; do frontmatter "specs/$n/spec.md" status planned; done
frontmatter specs/054-waits/spec.md depends_on '["053"]'
frontmatter specs/055-blockednoid/spec.md status blocked
jsdd validate >/dev/null || fail "the specs are not valid before the step: $(jsdd validate)"
before=$(queue --json | jq -c .data)
[ "$(printf '%s' "$before" | jq -c '[.take[].id] | (index("051") != null) and (index("052") != null) and (index("053") != null)')" = true ] || fail "the queue does not take the three planned specs while they are valid: $before"
edit specs/051-notitle/spec.md '/^title:/d'
edit specs/052-noid/spec.md '/^id:/d'
frontmatter specs/053-dupid/spec.md id 002
edit specs/055-blockednoid/spec.md '/^id:/d'
json=$(queue --json 2>/dev/null)
for n in 051 052 053; do
  [ "$(printf '%s' "$json" | jq -c --arg n "$n" '[.data.skip[] | select(.id == $n) | [.type, .status, .reason, .detail]]')" = "[[\"feature\",\"planned\",\"invalid_spec\",\"invalid frontmatter: run jsdd validate $n\"]]" ] || fail "the queue does not skip $n as invalid_spec by its folder: $json"
done
[ "$(printf '%s' "$json" | jq -c '[.data.skip[] | select(.id == "055") | .reason]')" = '["blocked"]' ] || fail "a blocked spec with no id is not skipped as blocked under its folder number: $json"
[ "$(printf '%s' "$json" | jq -c '[(.data.take, .data.skip)[] | select((.id | test("^[0-9][0-9][0-9]$")) | not)] | length')" = 0 ] || fail "an entry of the queue has an ID that is no folder number: $json"
! has "$(printf '%s' "$json" | jq -r '.warnings[]')" "awk" || fail "the queue's awk failed: $json"
# The valid specs' entries are the ones from before.
[ "$(printf '%s' "$json" | jq -c '.data | [.take, .skip] | map(map(select(.id | IN("001", "002", "003", "011", "054"))))')" = "$(printf '%s' "$before" | jq -c '[.take, .skip] | map(map(select(.id | IN("001", "002", "003", "011", "054"))))')" ] || fail "a valid spec's entry in the queue changed: $json"
[ "$(printf '%s' "$json" | jq -c '[.data.skip[] | select(.id == "054") | .detail]')" = '["waiting on 053"]' ] || fail "054 does not wait on 053 alone: $json"
err=$(queue 2>&1 >/dev/null) || true
[ -z "$err" ] || fail "jsdd auto queue prints on stderr: $err"
out=$(SDD_MODE=autopilot jsdd auto dry-run 2>&1)
for n in 051 052 053; do
  has "$out" "  $n  invalid frontmatter: run jsdd validate $n" || fail "auto dry-run does not leave $n out as invalid: $out"
done
grep -q '^| `jsdd.queue/1` | .*the number the spec.s folder starts with' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not say a queue entry's id is the folder number"

step "the board's warnings name a spec by its folder, never by a missing or repeated id"
frontmatter specs/052-noid/spec.md status banana
frontmatter specs/053-dupid/spec.md status wip
err=$(jsdd status 2>&1 >/dev/null)
has "$err" "warning: 052 has unknown status 'banana'" || fail "the warning for a spec with no id does not name its folder: $err"
has "$err" "warning: 053 has unknown status 'wip'" || fail "the warning for a spec with another spec's id does not name its folder: $err"
! has "$err" "warning: 002 " && ! has "$err" "warning:  has" || fail "a warning blames another spec, or none: $err"

step "once fixed, the queue takes them again"
for n in 051-notitle 052-noid 053-dupid; do mkspec "${n%%-*}" "${n#*-}"; frontmatter "specs/$n/spec.md" status planned; done
[ "$(queue --json | jq -c '[.data.take[].id] | (index("051") != null) and (index("052") != null) and (index("053") != null)')" = true ] || fail "the queue does not take the specs once they are valid"
rm -rf specs/05[1-5]-*
printf 'version: 1\n' >specs/jsdd.yml
jsdd validate >/dev/null || fail "the specs are not valid after the step: $(jsdd validate)"
