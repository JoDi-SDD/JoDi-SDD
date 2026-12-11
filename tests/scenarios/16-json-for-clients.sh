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
