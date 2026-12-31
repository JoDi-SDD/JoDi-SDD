#!/usr/bin/env bash
# The light track (spec 015): a fix spec, short, approved once, and closed only
# by its checks and the full suite. What jsdd does with one, from new to done,
# and the words in the skills that make a session treat it so. That a session
# really does is shown by live runs (spec 015, T10).
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
requirements "FR-NOTE-01|A user can add a note|M" "FR-NOTE-02|A note shows its date|M"
# says <file> <text...>: the file has each of these texts.
says() { local f=$1 t; shift; for t in "$@"; do grep -qF -- "$t" "$f" || fail "$f does not say: $t"; done; }
# never <text> <file...>: none of the files has it.
never() { local t=$1; shift; if grep -qF -- "$t" "$@"; then fail "still says '$t': $(grep -lF -- "$t" "$@")"; fi; }

step "jsdd new fix makes a valid draft from its own short template, in the same ID sequence"
feature=$(jsdd new feature "Notes")
spec=$(jsdd new fix "Wrong hint")
[ "$spec" = specs/002-wrong-hint/spec.md ] || fail "jsdd new fix printed '$spec'"
dir=$(dirname "$spec")
says "$spec" "type: fix" "status: draft" 'title: "Wrong hint"'
[ "$(grep '^## ' "$spec" | paste -sd, -)" = "## Problem,## Requirements,## Acceptance criteria,## Capability changes,## Changelog" ] \
  || fail "the fix template has other sections: $(grep '^## ' "$spec")"
expect "1 spec valid" jsdd validate 002
[ ! -e "$dir/plan.md" ] && [ ! -e "$dir/tasks.md" ] || fail "jsdd new fix made more than spec.md"
expect "| 002 | fix | draft |" jsdd status

step "the older types still work, and any other type is refused with the four there are"
says "$feature" "type: feature"
for t in spike baseline; do says "$(jsdd new $t "A $t")" "type: $t"; done
refuses jsdd new chore "Tidy"
expect "unknown type 'chore' (use feature, fix, spike, or baseline)" jsdd new chore "Tidy"
rm -rf specs/003-* specs/004-*

step "a fix's tasks have a template of their own, with Deviations and no plan"
jsdd template fix-tasks >"$TMP/fix-tasks.md"
[ "$(grep '^## ' "$TMP/fix-tasks.md" | paste -sd, -)" = "## Tasks,## Deviations,## Evidence" ] || fail "fix-tasks has other sections: $(grep '^## ' "$TMP/fix-tasks.md")"
says "$TMP/fix-tasks.md" "- [ ] **T1**" "  - refs: none" "  - check: "
never "plan.md" "$TMP/fix-tasks.md" "$KIT/templates/fix.md"

# next_is <hint> <skill>: jsdd next shows this for 002, and next --json the same with the skill as its action.
next_is() {
  local row
  expect "$1" jsdd next
  row=$(jsdd next --json | jq -c '.data | [.ready[], .blocked[]] | map(select(.id == "002"))[0]' | tr -d '\r')
  has "$(printf '%s' "$row" | jq -r '.next // .reason')" "$1" || fail "next --json does not say '$1': $row"
  [ "$(printf '%s' "$row" | jq -r '"\(.type) \(.action.skill) \(.action.spec)"' | tr -d '\r')" = "fix $2 002" ] || fail "the action is not $2: $row"
}
# fix_tasks <mark...>: the fix's tasks.md, one task per mark ("x" ticked, "-" not).
fix_tasks() {
  local m n=0
  { printf '# 002 · Tasks: Wrong hint\n\n## Tasks\n\n'
    for m in "$@"; do n=$((n + 1)); [ "$m" = x ] || m=" "; printf -- '- [%s] **T%d** Do it → AC-1\n  - files: `hint.txt`\n  - refs: none\n  - check: `grep -q right hint.txt`\n\n' "$m" $n; done
    printf '## Deviations\n\n## Evidence\n\n| Acceptance criterion | Result | Evidence |\n| --- | --- | --- |\n| AC-1 | | |\n'
  } >"$dir/tasks.md"
}
# report <decision>: a verify-report.md with that Decision.
report() { printf '# 002 · Verify report\n\n**Outcome:** gaps found\n**Decision:** %s\n' "$1" >"$dir/verify-report.md"; }

step "jsdd context names the specify skill for a fix with no tasks, not a plan"
expect "002 has no tasks.md: the specify skill writes a fix's tasks (/jsdd:specify 002)" jsdd context 002
expect "001 has no tasks.md: plan it first" jsdd context 001

step "jsdd next names the skill for each state of a fix, and never the plan skill"
fix_tasks - -
next_is "review spec and tasks, then /jsdd:implement 002" implement
edit "$spec" 's/^## Problem$/&\
\
[NEEDS CLARIFICATION: which hint?]/'
next_is "/jsdd:specify 002   (1 open questions)" specify
edit "$spec" '/NEEDS CLARIFICATION:/d'
frontmatter "$spec" status in-progress
next_is "/jsdd:implement 002   (T1 free)" implement
fix_tasks x x
next_is "/jsdd:verify 002" verify
frontmatter "$spec" status approved; report "approved (sam, 2026-12-28)"
next_is "/jsdd:implement 002   (repairs from verify)" implement
frontmatter "$spec" status draft
next_is "/jsdd:specify 002, then /jsdd:implement 002   (spec change from verify)" specify
frontmatter "$spec" status blocked; report "declined (sam, 2026-12-28)"
next_is "verification declined; resume with /jsdd:implement 002" implement
jsdd next >"$TMP/next.txt"; never "/jsdd:plan 002" "$TMP/next.txt"
says "$TMP/next.txt" "/jsdd:plan 001"
rm "$dir/verify-report.md"; frontmatter "$spec" status draft; fix_tasks -

step "a fix's task is ticked only by the session that claimed it, and only when its check passes"
printf 'version: 1\nmodes: [manual, autopilot, autonomous]\ntest_command: "bash run-tests.sh"\ntickets:\n  system: github\n' >specs/jsdd.yml
echo "wrong hint" >hint.txt; echo "right" >want.txt
printf '#!/usr/bin/env bash\ngrep -q "$(cat want.txt)" hint.txt\n' >run-tests.sh
frontmatter "$spec" refs '["FR-NOTE-01"]'
edit "$spec" 's|^refs:|tickets: ["#7"]\
refs:|'
edit "$spec" 's/^| --- | --- | --- |$/&\
| FR-NOTE-01 | adds | R1 |/'
frontmatter "$spec" status in-progress
git add -A && git commit -qm "[002] Spec"
expect "claim 002 T1 first" jsdd done 002 T1
jsdd claim 002 next >/dev/null
refuses as session-b jsdd done 002 T1
expect "check failed" jsdd done 002 T1
says "$dir/tasks.md" "- [ ] **T1**"
echo "right hint" >hint.txt
expect "ticked 002 T1" jsdd done 002 T1
says "$dir/tasks.md" "- [x] **T1**"
expect "1/1 ready to verify" jsdd status

step "a changed check needs a Deviation, read from the fix's own tasks.md"
jsdd freeze 002 >/dev/null
edit "$dir/tasks.md" 's/check: `grep -q right hint.txt`/check: `grep -q "right hint" hint.txt`/'
refuses jsdd freeze 002
expect "--accept needs a row in tasks.md's Deviations that names T1" jsdd freeze 002 --accept T1
edit "$dir/tasks.md" 's/^## Deviations$/&\
\
- T1: the check names the whole hint/'
expect "froze the checks of 002" jsdd freeze 002 --accept T1
rm "$dir/checks.lock"

step "a fix is ready for review only with a fresh, committed pass of the full suite"
git add -A && git commit -qm "[002] T1 Right hint"
# not_ready <text>: neither the suite's check nor the pull request accepts the fix, and both say why.
not_ready() {
  refuses jsdd suite 002 --check; expect "$1" jsdd suite 002 --check
  frontmatter "$spec" status "done"
  refuses jsdd pr 002 --ready; expect "$1" jsdd pr 002 --ready
  expect "> **Full test suite not passed:** " jsdd pr 002
  frontmatter "$spec" status in-progress
}
not_ready "the full suite has not run"
echo "left" >want.txt; git add -A && git commit -qm "[meta] Break a test"
refuses jsdd suite 002
not_ready "the full suite failed"
echo "right" >want.txt; git add -A && git commit -qm "[meta] Repair it"
jsdd suite 002 >/dev/null 2>&1 || fail "the suite failed"
echo "right hint, again" >hint.txt; git add -A && git commit -qm "[002] Change the code"
not_ready "the code changed since the suite passed"
jsdd suite 002 >/dev/null 2>&1 || fail "the suite failed"

step "closed like a feature: ready, covered, merged into the capabilities, and closing its issue"
expect "| FR-NOTE-01 | M | 002:in-progress |" jsdd coverage FR-NOTE-01
expect "002 adds (in-progress)" jsdd capabilities FR-NOTE
frontmatter "$spec" status "done"; git add -A && git commit -qm "[002] Close"
jsdd pr 002 --ready >/dev/null || fail "pr --ready refused a closed fix: $(jsdd pr 002 --ready 2>&1)"
expect "| FR-NOTE-01 | M | 002:done |" jsdd coverage FR-NOTE-01
refuses jsdd capabilities --check
mkdir -p docs/capabilities
printf '# Notes (FR-NOTE)\n\n## FR-NOTE-01 · A user can add a note\n\nLast changed: 002 (2026-12-28)\n\n- The system shall ...\n\n## History\n\n| Date | Spec | Row | Change |\n| --- | --- | --- | --- |\n| 2026-12-28 | 002 | FR-NOTE-01 | adds |\n' >docs/capabilities/note.md
jsdd capabilities --check >/dev/null || fail "capabilities --check refused the merged fix: $(jsdd capabilities)"
jsdd pr 002 >"$TMP/pr.md"
says "$TMP/pr.md" "Closes #7" "Full test suite: " "## Deviations" "- T1: the check names the whole hint"
never "Deviations from the plan" "$TMP/pr.md"
[ ! -e "$dir/plan.md" ] || fail "a fix has a plan.md"

step "a fix that changes no row's behavior has an empty Capability changes table, and nothing to merge"
restore=$(jsdd new fix "Restore the date")
frontmatter "$restore" refs '["FR-NOTE-01"]'; frontmatter "$restore" status "done"
jsdd capabilities --check >/dev/null || fail "capabilities --check wants a merge from a fix with no changes: $(jsdd capabilities)"
rm -rf "$(dirname "$restore")"; git add -A && git commit -qm "[meta] Capabilities"

step "unattended runs skip a fix, naming the skill a person runs, in both modes and whatever its state"
printf 'autonomous:\n  types: [feature]\n' >>specs/jsdd.yml
q=$(jsdd new fix "Queue"); qid=${q#specs/}; qid=${qid%%-*}; qdir=$(dirname "$q")
# skipped <skill>: both queues skip the fix with the reason that names this skill, as type_out_of_scope.
skipped() {
  local m row
  for m in autopilot autonomous; do
    row=$(SDD_MODE=$m "$KIT/bin/jsdd" auto queue --json | jq -r --arg id "$qid" '.data.skip[] | select(.id == $id) | "\(.reason): \(.detail)"' | tr -d '\r')
    [ "$row" = "type_out_of_scope: unattended runs do not take fixes yet: a person runs /jsdd:$1 $qid" ] || fail "$m: the fix's reason is '$row'"
    expect "$qid  unattended runs do not take fixes yet: a person runs /jsdd:$1 $qid" env SDD_MODE=$m "$KIT/bin/jsdd" auto dry-run
  done
}
skipped implement
frontmatter "$q" status blocked; skipped implement
frontmatter "$q" status in-progress
printf '# Tasks\n\n## Tasks\n\n- [x] **T1** Do it · check: `true` → AC-1\n' >"$qdir/tasks.md"; skipped verify
frontmatter "$q" status draft
edit "$q" 's/^## Problem$/&\
\
[NEEDS CLARIFICATION: what?]/'
skipped specify
says "$KIT/skills/auto/SKILL.md" 'a fix (`type: fix`) in either mode' "unattended runs do not take fixes yet"
says "$KIT/docs/machine-output.md" "a fix in every mode"

step "an invalid fix is reported as invalid, also when it is blocked or parked; a parked feature keeps its reason"
frontmatter "$q" updated never
# in_queue <reason: detail>: both queues skip the spec with exactly this.
in_queue() {
  local m row
  for m in autopilot autonomous; do
    row=$(SDD_MODE=$m "$KIT/bin/jsdd" auto queue --json | jq -r --arg id "$qid" '.data.skip[] | select(.id == $id) | "\(.reason): \(.detail)"' | tr -d '\r')
    [ "$row" = "$1" ] || fail "$m: the reason is '$row', not '$1'"
  done
}
invalid="invalid_spec: invalid frontmatter: run jsdd validate $qid"
in_queue "$invalid"
frontmatter "$q" status blocked; in_queue "$invalid"
frontmatter "$q" status in-progress
edit "$q" 's/^updated:.*/&\
parked: "spec.change: x"/'
in_queue "$invalid"
frontmatter "$q" type feature; in_queue "parked: parked at spec.change: x"
rm -rf "$qdir"

# part <skill> <heading start>: that "## " section of the skill, in $TMP/part.md.
part() {
  awk -v h="## $2" '/^## / { on = (index($0, h) == 1) } on' "$KIT/skills/$1/SKILL.md" >"$TMP/part.md"
  [ -s "$TMP/part.md" ] || fail "the $1 skill has no section '$2'"
}

step "the skills are ones any client can run"
bash "$KIT/.github/scripts/check-skills.sh" >"$TMP/check.txt" 2>&1 || fail "check-skills: $(cat "$TMP/check.txt")"

step "the specify skill proposes a fix within its limits, says why, and lets the person choose"
part specify "2. Create or open the spec"
says "$TMP/part.md" "corrects or adjusts one behavior" "needs no choice between real alternatives and no new dependency" "fits in at most three tasks" \
  "Say which type you propose and why, in one line" "The person's choice wins" '`jsdd new fix "<title>"`'

step "it writes a fix's spec and tasks in one go, citing a row, with a Capability changes line only for changed behavior"
part specify "3b. Write a fix"
says "$TMP/part.md" "The spec and its tasks are written in one go" '`jsdd template fix-tasks`' 'exactly one check' '`refs: none`' "At most three tasks, unless the person chose otherwise" \
  "A fix cites at least one row" "add the row first" "Leave the Capability changes table empty when" "never ask for a plan" 'as in `manual` mode'
part specify "5. Finish"
says "$TMP/part.md" "running it approves the spec and its tasks together"

step "the implement skill approves a draft fix and its tasks together, once nothing is missing"
part implement "Fix specs"
says "$TMP/part.md" "running this skill is the user's approval of its spec and its tasks together" '"Approved with its tasks (<who>); implementing."' \
  'no `[NEEDS CLARIFICATION` marker' "at least one task" "every task has a check" "name everything that is missing, change nothing, and stop" \
  "Verify round <r>/G<n>" 'There is no `plan.md`' 'go in the Deviations section of `tasks.md`' "Never start it yourself"
part implement "1. Gate"
says "$TMP/part.md" 'If the spec is a fix (`type: fix`), follow "Fix specs"'

step "a fix follows the manual rules in every mode, and an open run refuses it"
part implement "Fix specs"
says "$TMP/part.md" '`jsdd run active`' 'every later gate asks, as in `manual` mode' "unattended runs do not take fixes yet" 'never run `jsdd freeze`'

step "it stops at a broken limit, and turns the approved gaps of a verification into tasks"
says "$TMP/part.md" "a choice between real alternatives, a new dependency, a second behavior, or a fourth task" "say which limit it breaks" "Repairs do not count" \
  '`### Repairs from verify round <n>`' '`→ AC-n (G1)`' '**Planned as:**' "record each answer on its gap" 'approved (<who>, via /jsdd:implement, <date>)' "never one the user dropped"

step "the helper knows that a fix has no plan"
says "$KIT/skills/implement/references/sdd-implementer.md" 'A fix (`type: fix`) has no `plan.md`' 'Deviations are in its `tasks.md`'

step "the gates name the implement skill where a fix reaches them"
SDD_MODE=manual jsdd mode --explain >"$TMP/gates.txt"
for g in spec.approve verify.gaps verify.gap_option; do
  grep "$g " "$TMP/gates.txt" | grep -q "implement" || fail "$g does not name the implement skill: $(grep "$g " "$TMP/gates.txt")"
done

step "the verify skill holds a fix to its criteria and the full suite, and starts a reviewer only when behavior changes"
part verify "Fix specs"
says "$TMP/part.md" "Start the reviewer helper only when the Capability changes table has a line" "say in the report that no reviewer ran, and why" "is a gap" \
  'as in `manual` mode' "unattended runs do not take fixes yet" 'There is no `plan.md`' "suggest the implement skill" "never the plan skill"
grep -F -- "- **Two rounds.**" "$TMP/part.md" >"$TMP/rounds.md" || fail "Fix specs has no rule on repeated gaps"
says "$TMP/rounds.md" "in any earlier round" "### Repairs from verify round <n>" "the same problem" "a repair built before the spec changed that AC or R does not count"
part verify "2a. Feature or fix"
says "$TMP/part.md" '`jsdd suite <ID>`' "Fill one row of the Evidence table"
part verify "3. Close"
says "$TMP/part.md" '(features and fixes): `jsdd suite <ID> --check` must pass before the spec closes'

step "the reviewer knows what to skip on a fix, and the report and the board name the implement skill"
says "$KIT/skills/verify/references/sdd-reviewer.md" 'A fix (`type: fix`) has no `plan.md`' "Skip items 5 and 6"
says "$KIT/templates/verify-report.md" "/jsdd:implement {{ID}}"
says "$KIT/skills/status/SKILL.md" 'or, for a fix, the implement skill (`/jsdd:implement <ID>`)'

step "a fix that becomes a feature keeps its ID and ticks, and goes through specify, then plan"
grown=$(jsdd new fix "Grows"); gdir=$(dirname "$grown"); gid=${grown#specs/}; gid=${gid%%-*}
printf '# Tasks\n\n## Tasks\n\n- [x] **T1** Done · check: `true` → AC-1\n- [ ] **T2** Left · check: `true` → AC-1\n\n## Deviations\n' >"$gdir/tasks.md"
frontmatter "$grown" type feature
edit "$grown" 's/^## Problem$/&\
\
[NEEDS CLARIFICATION: became a feature because it needs a design: what is in and out of scope?]/'
expect "1 spec valid" jsdd validate "$gid"
expect "| $gid | feature | draft | - | 1/2 | 1 |" jsdd status
expect "/jsdd:specify $gid   (1 open questions)" jsdd next
edit "$grown" '/NEEDS CLARIFICATION:/d'
expect "review spec, then /jsdd:plan $gid" jsdd next
rm -rf "$gdir"
for s in implement verify; do
  part $s "Fix specs"
  says "$TMP/part.md" 'set `type: feature` and `status: draft`' '"Became a feature: <why>."' '[NEEDS CLARIFICATION: became a feature because <why>' 'Keep the ID, the rest of the text, and `tasks.md`'
done
says "$TMP/part.md" "(b) make it a feature"
part specify "2. Create or open the spec"
says "$TMP/part.md" '"Became a feature: …"' "add Scope and User scenarios"

step "the plan skill stops on a fix, and plans a fix that became a feature without losing its ticks"
part plan "1. Gate"
says "$TMP/part.md" 'If the spec is a fix (`type: fix`), stop' "a fix has no plan" "change nothing" 'if the folder has a `plan.md` and a `verify-report.md`'
part plan "3. Write the plan and tasks"
says "$TMP/part.md" "keep the ticked tasks unchanged" "number new tasks after the last ID" 'move its Deviations into `plan.md`'

step "the documents describe the light track, and no longer send small fixes outside the kit"
for f in "$KIT/starters/specs/README.md" "$KIT/specs/README.md"; do
  says "$f" "### Fixes" "| A fix |" "| A feature |" '| A `[meta]` commit |' "draft → in-progress → done" 'new fix "..."' '`feature`, `fix`, `spike`, or `baseline`' \
    "Unattended runs do not take fixes yet"
done
never "not yet a good fit for a one-line fix" "$KIT/README.md"
never "do small fixes outside the kit" "$KIT/README.md"
never "such as a quick fix, is committed as" "$KIT/README.md"
says "$KIT/README.md" "### Small changes"
# gap_line <file> <line start> <text...>: the file's one line that starts so has each text.
gap_line() {
  local f=$1 start=$2; shift 2
  awk -v s="$start" 'index($0, s) == 1' "$f" >"$TMP/line.md"
  [ -s "$TMP/line.md" ] || fail "$f has no line that starts: $start"
  says "$TMP/line.md" "$@"
}
gap_line "$KIT/README.md" "**Verify found gaps. What now?**" 'On a fix, `/jsdd:implement <ID>` also resumes a declined verification' "make it a feature"
gap_line "$KIT/GLOSSARY.md" "| Two rounds |" "make it a feature"
gap_line "$KIT/README.md" '| `/jsdd:specify <' "Creates or refines a feature or fix spec"
gap_line "$KIT/README.md" '| `/jsdd:implement <' "On a fix, it also approves the spec and turns the gaps of a verification into tasks"
gap_line "$KIT/GLOSSARY.md" "| tasks.md |" "A feature or fix spec's ordered tasks"
for f in "$KIT/starters/specs/README.md" "$KIT/specs/README.md"; do
  gap_line "$f" "When verification finds gaps, the repairs" "A gap that comes back after its repair was built" "make it a feature"
done
says "$KIT/GLOSSARY.md" "| Fix |" "feature, fix, spike, or baseline"
says "$KIT/docs/first-feature.md" "A fix skips the plan too"
says "$KIT/docs/autonomous-mode.md" "does not take fixes"
if grep -rn "2-a-lighter-track" "$KIT"/README.md "$KIT"/ROADMAP.md "$KIT"/docs/product/intent.md; then fail "a link to a ROADMAP heading that is gone"; fi
