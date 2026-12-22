#!/usr/bin/env bash
# A fresh context for each task (spec 013): the implement: section of
# specs/jsdd.yml, jsdd context, what an unattended run gives its session, and
# the words in the skills and the helper's prompt that make a session hand its
# tasks out. That a session really does so is shown by live runs (spec 013, T8 and T11).
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
requirements "FR-NOTE-01|A user can add a note|M"
auto() { SDD_MODE=autopilot "$KIT/bin/jsdd" "$@"; }

# config <line...>: specs/jsdd.yml with autopilot allowed and an implement: section of these lines (none: no section).
config() {
  printf 'version: 1\nmodes: [manual, autopilot]\n' >specs/jsdd.yml
  [ $# -eq 0 ] || { echo "implement:"; printf '  %s\n' "$@"; } >>specs/jsdd.yml
}

step "the implement: section: a valid one passes, whole or in part"
config "context: auto         # when to use fresh contexts" "fresh_from: 3" 'light_model: "haiku"'
expect "specs/jsdd.yml: ok" jsdd mode --check
for l in "context: session" "context: fresh" "fresh_from: 1" "light_model: some-model-1.2"; do
  config "$l"
  jsdd mode --check >/dev/null || fail "--check refused '$l': $(jsdd mode --check)"
done
printf 'version: 1\nimplement:\n' >specs/jsdd.yml
jsdd mode --check >/dev/null || fail "--check refused an empty implement section"

step "each mistake is named with its line, exits 2, and makes every gate ask"
# mistake <line> <expected text>: the line is line 4 of specs/jsdd.yml.
mistake() {
  local out rc=0
  config "$1"
  out=$(jsdd mode --check 2>&1) || rc=$?
  [ $rc -eq 2 ] || fail "'$1' exited $rc, not 2: $out"
  has "$out" "specs/jsdd.yml:4: $2" || fail "'$1' did not print '$2'. Got: $out"
  [ "$(auto gate commit)" = ask ] || fail "a gate did not ask with '$1'"
  expect "is invalid" jsdd status
}
mistake "contexts: fresh" "unknown key 'contexts' in implement (its keys: context, fresh_from, light_model)"
mistake "context: always" "implement.context: 'always' is not one of session, auto, fresh"
for v in 0 00 -1 2.5 many; do mistake "fresh_from: $v" "implement.fresh_from: '$v' is not a whole number of 1 or more"; done
mistake "light_model: two words" "implement.light_model: 'two words' must be one word"
mistake "light_model:" "sections are one level deep: implement.light_model needs a value"
mistake 'light_model: ""' "sections are one level deep: implement.light_model needs a value"
printf 'version: 1\nimplement: fresh\n' >specs/jsdd.yml
expect "specs/jsdd.yml:2: implement is a section" jsdd mode --check
printf 'version: 1\nbuild:\n  context: fresh\n' >specs/jsdd.yml
expect "a section must be tickets, implement, or a mode" jsdd mode --check
config
