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
other=$(jsdd new feature "Tags")
git add -A && git commit -qm "[meta] Specs"
tickets_section() { printf 'tickets:\n  system: %s\n' "$1" >>specs/jsdd.yml; }
no_tickets_section() { edit specs/jsdd.yml '/^tickets:/,$d'; }

step "with ticketing off, the board has the 8 columns it always had"
has "$(jsdd status)" "| ID | Type | Status | Phase | Progress | Open Qs | Depends on | Title |" || fail "the board header changed: $(jsdd status)"
has "$(jsdd mode)" "tickets:" && fail "jsdd mode shows tickets while ticketing is off"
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
