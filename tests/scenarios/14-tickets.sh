#!/usr/bin/env bash
# Specs linked to GitHub issues: a project opts in with a tickets: section in
# specs/jsdd.yml, a spec lists the issues it delivers in its tickets key, and
# jsdd shows them on the board and in JSON, warns on bad entries, and writes
# Closes lines into the pull request body. Without the section, nothing changes.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
[ -f specs/jsdd.yml ] || echo "version: 1" >specs/jsdd.yml
git add -A && git commit -qm "[meta] Init"
spec=$(jsdd new feature "Notes")
jsdd new feature "Tags" >/dev/null
git add -A && git commit -qm "[meta] Specs"
tickets_section() { printf 'tickets:\n  system: %s\n' "$1" >>specs/jsdd.yml; }
no_tickets_section() { edit specs/jsdd.yml '/^tickets:/,$d'; }

step "with ticketing off, the board has the 8 columns it always had"
has "$(jsdd status)" "| ID | Type | Status | Phase | Progress | Open Qs | Depends on | Title |" || fail "the board header changed: $(jsdd status)"
! has "$(jsdd mode)" "tickets:" || fail "jsdd mode shows tickets while ticketing is off"
[ "$(jsdd mode --json | jq -r .data.tickets)" = null ] || fail "mode --json has tickets while ticketing is off"

step "a tickets: section with system: github is valid, and jsdd mode shows it"
tickets_section github
jsdd mode --check >/dev/null || fail "mode --check refused system: github: $(jsdd mode --check)"
expect "tickets: github" jsdd mode
[ "$(jsdd mode --json | jq -r .data.tickets)" = github ] || fail "mode --json does not say tickets: github"

step "another system, another key, or no system is refused with its line"
no_tickets_section; tickets_section jira
out=$(jsdd mode --check 2>&1) && fail "mode --check accepted system: jira"
has "$out" "specs/jsdd.yml:3: tickets.system: 'jira' is not supported (only github)" || fail "no line for system: jira: $out"
no_tickets_section; tickets_section github; printf '  repo: a/b\n' >>specs/jsdd.yml
out=$(jsdd mode --check 2>&1) && fail "mode --check accepted an extra key in tickets"
has "$out" "specs/jsdd.yml:4: unknown key 'repo' in tickets" || fail "no line for the extra key: $out"
no_tickets_section; printf 'tickets:\n' >>specs/jsdd.yml
out=$(jsdd mode --check 2>&1) && fail "mode --check accepted tickets: without system"
has "$out" "specs/jsdd.yml:2: tickets needs system: github" || fail "no line for the missing system: $out"
no_tickets_section
jsdd mode --check >/dev/null || fail "specs/jsdd.yml is invalid again without the section"

step "with ticketing on, an entry that is not #n or owner/repo#n is warned about once and ignored"
tickets_section github
edit "$spec" 's|^refs:|tickets: ["42", "#7"]\
refs:|'
err=$(jsdd status 2>&1 >/dev/null)
[ "$(printf '%s\n' "$err" | grep -c "warning: 001 tickets: '42' is not #n or owner/repo#n")" = 1 ] || fail "expected one warning about 42: $err"
! has "$err" "'#7'" || fail "a valid entry was warned about: $err"
err=$(jsdd status --json --write 2>&1 >/dev/null)
json=$(jsdd status --json --write 2>/dev/null)
[ "$(printf '%s' "$json" | jq '[.warnings[] | select(test("001 tickets"))] | length')" = 1 ] || fail "status --json --write did not warn exactly once: $json"
! has "$(jsdd status 2>&1)" "warning: 002" || fail "a spec without tickets was warned about"

step "with ticketing off, a spec that lists tickets is warned about and they are ignored"
no_tickets_section
frontmatter "$spec" tickets '["#42"]'
expect "warning: 001 lists tickets, but ticketing is not on" jsdd status

step "auto queue still reads every spec with the new field"
frontmatter "$spec" status approved
has "$(jsdd auto queue 2>&1)" "feature: plan, implement, verify" || fail "auto queue lost spec 001: $(jsdd auto queue 2>&1)"
frontmatter "$spec" status draft

step "jsdd pr ends the body with one Closes line per ticket, in order"
tickets_section github
frontmatter "$spec" tickets '["#42", "JoDi-SDD/jsdd-mcp#7"]'
body=$(jsdd pr 001)
[ "$(printf '%s\n' "$body" | tail -2)" = "Closes #42
Closes JoDi-SDD/jsdd-mcp#7" ] || fail "the body does not end with the Closes lines: $body"

step "an invalid entry makes the spec invalid: jsdd pr refuses it and names the entry"
frontmatter "$spec" tickets '["42", "#7"]'
body=$(jsdd pr 001 2>&1) && fail "jsdd pr wrote a body for a spec with an invalid tickets entry: $body"
has "$body" "001 is invalid: tickets '42' is not allowed (#n or owner/repo#n); fix its frontmatter (jsdd validate 001)" || fail "the refusal does not name the entry: $body"
! has "$body" "Closes" || fail "a refused jsdd pr still printed Closes lines: $body"
frontmatter "$spec" tickets '["#7"]'
body=$(jsdd pr 001)
[ "$(printf '%s\n' "$body" | grep -c '^Closes ')" = 1 ] && has "$body" "Closes #7" || fail "expected only Closes #7: $body"

step "no Closes line for a spec without tickets, or while ticketing is off"
! has "$(jsdd pr 002)" "Closes" || fail "a spec without tickets got a Closes line"
no_tickets_section
! has "$(jsdd pr 001)" "Closes" || fail "a Closes line was written while ticketing is off"

step "jsdd pr adds a Refs line per issue reference in refs, once each, after the Closes lines"
tickets_section github
frontmatter "$spec" tickets '["#42", "o/r#7"]'
frontmatter "$spec" refs '["FR-ISSUE-03", "#9", "o/r#10", "#42", "BACKLOG.md item, #3", "#9"]'
body=$(jsdd pr 001)
[ "$(printf '%s\n' "$body" | tail -5)" = "
Closes #42
Closes o/r#7
Refs #9
Refs o/r#10" ] || fail "the body does not end with the Closes and Refs lines: $body"
[ "$(printf '%s\n' "$body" | grep -c '^Refs ')" = 2 ] || fail "expected two Refs lines: $body"
frontmatter "$spec" tickets '[]'
frontmatter "$spec" refs '["#9"]'
[ "$(jsdd pr 001 | tail -2)" = "
Refs #9" ] || fail "a spec with no tickets does not end with its Refs line: $(jsdd pr 001)"

step "no Refs line while ticketing is off"
no_tickets_section
! has "$(jsdd pr 001)" "Refs #9" || fail "a Refs line was written while ticketing is off"
frontmatter "$spec" refs '[]'

step "with ticketing off, a tickets key changes no output, and JSON shows an empty tickets list"
edit "$spec" '/^tickets:/d'
before_status=$(jsdd status 2>/dev/null); before_json=$(jsdd status --json | jq -c .data); before_pr=$(jsdd pr 001)
frontmatter "$spec" refs '[]'
edit "$spec" 's|^refs:|tickets: ["#42"]\
refs:|'
[ "$(jsdd status 2>/dev/null)" = "$before_status" ] || fail "jsdd status changed while ticketing is off"
[ "$(jsdd status --json | jq -c .data)" = "$before_json" ] || fail "jsdd status --json changed while ticketing is off"
[ "$(jsdd pr 001)" = "$before_pr" ] || fail "jsdd pr changed while ticketing is off"
keys=$(jsdd status --json | jq -c '.data.specs[0] | keys')
[ "$keys" = '["claim","claim_detail","depends_on","dir","done","id","open_questions","parked","phase","status","task_claims","task_note","tickets","title","total","type","valid"]' ] || fail "unexpected spec keys: $keys"
[ "$(jsdd status --json | jq -c '[.data.specs[].tickets]')" = '[[],[]]' ] || fail "tickets are not empty lists while ticketing is off"
[ "$(jsdd next --json | jq -c '[.data.ready[].tickets]')" = '[[],[]]' ] || fail "next --json tickets are not empty lists while ticketing is off"

step "with ticketing on, the board has a Tickets column, and both JSON documents list the tickets"
tickets_section github
frontmatter "$spec" tickets '["#42", "JoDi-SDD/jsdd-mcp#7"]'
out=$(jsdd status)
has "$out" "| ID | Type | Status | Phase | Progress | Open Qs | Depends on | Tickets | Title |" || fail "no Tickets column: $out"
has "$out" "| #42 JoDi-SDD/jsdd-mcp#7 | [Notes]" || fail "the board does not show 001's tickets: $out"
has "$out" "|  | [Tags]" || fail "the board does not show an empty Tickets cell for 002: $out"
[ "$(jsdd status --json | jq -c '.data.specs[] | select(.id == "001") | .tickets')" = '["#42","JoDi-SDD/jsdd-mcp#7"]' ] || fail "status --json does not list 001's tickets"
[ "$(jsdd next --json | jq -c '.data.ready[] | select(.id == "001") | .tickets')" = '["#42","JoDi-SDD/jsdd-mcp#7"]' ] || fail "next --json does not list 001's tickets"
grep -q 'tickets\[\]' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not document tickets[]"
no_tickets_section

step "the workflow guide and CONTRIBUTING.md describe citing an issue as (#n)"
grep -q '"(#53)"' "$KIT/starters/specs/README.md" || fail "starters/specs/README.md does not describe the (#n) convention"
grep -q '"(#53)"' "$KIT/CONTRIBUTING.md" || fail "CONTRIBUTING.md does not describe the (#n) convention"
