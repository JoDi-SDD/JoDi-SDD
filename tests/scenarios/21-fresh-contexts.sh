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
for l in "context: session" "context: fresh" "fresh_from: 1" "fresh_from: 999999999" "fresh_from: 000000000008" "light_model: some-model-1.2"; do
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
for v in 0 00 -1 2.5 many 1000000000 9223372036854775808; do mistake "fresh_from: $v" "implement.fresh_from: '$v' is not a whole number from 1 to 999999999"; done
mistake "light_model: two words" "implement.light_model: 'two words' must be one word"
mistake "light_model:" "sections are one level deep: implement.light_model needs a value"
mistake 'light_model: ""' "sections are one level deep: implement.light_model needs a value"
printf 'version: 1\nimplement: fresh\n' >specs/jsdd.yml
expect "specs/jsdd.yml:2: implement is a section" jsdd mode --check
printf 'version: 1\nbuild:\n  context: fresh\n' >specs/jsdd.yml
expect "a section must be tickets, implement, or a mode" jsdd mode --check
config

spec=$(jsdd new feature "Notes"); dir=$(dirname "$spec")
frontmatter "$spec" status in-progress
# tasks <unfinished> [<ticked>]: a tasks.md with that many ticked tasks, then unfinished ones.
tasks() {
  local i n=0
  {
    printf '# 001 · Tasks: Notes\n\n## Tasks\n\n'
    for ((i = 0; i < ${2:-0}; i++)); do n=$((n + 1)); printf -- '- [x] **T%d** Done\n  - check: `true`\n\n' $n; done
    for ((i = 0; i < $1; i++)); do n=$((n + 1)); printf -- '- [ ] **T%d** To do\n  - check: `true`\n\n' $n; done
  } >"$dir/tasks.md"
}
# context <line...>: jsdd context 001 must succeed and print each of these
# whole lines, and say the same with --json (built back into the text here).
context() {
  local out l json
  out=$(jsdd context 001 2>&1) || fail "jsdd context failed: $out"
  for l in "$@"; do printf '%s\n' "$out" | grep -qxF -- "$l" || fail "jsdd context did not print the line '$l'. Got:
$out"; done
  json=$(jsdd context 001 --json | jq -r 'select(.schema == "jsdd.context/1" and .ok) | .data
    | "context: \(.context)", "setting: \(.setting) (\(.source))", "why: \(.reason)", "unfinished: \(.unfinished)",
      "routine: \(if .routine == [] then "none" else .routine | join(", ") end)",
      "light model: \(if .light_model == null then "none" else "\(.light_model) (\(.light_model_source))" end)", (.notes[] | "note: \(.)")' | tr -d '\r')
  [ "$json" = "$out" ] || fail "--json says something else than the text. Text:
$out
JSON:
$json"
}

step "with nothing set, tasks run in the session, however many there are"
tasks 26
context "context: session" "setting: session (built-in default)" "unfinished: 26" "routine: none" "light model: none"
config "fresh_from: 2"
context "context: session" "setting: session (built-in default)"

step "auto: fresh contexts from fresh_from unfinished tasks, 8 unless set; ticked tasks do not count"
config "context: auto"
tasks 7 20; context "context: session" "setting: auto (specs/jsdd.yml)" "why: 7 unfinished tasks, and fresh contexts start at 8"
tasks 8 20; context "context: fresh" "why: 8 unfinished tasks, and fresh contexts start at 8"
config "context: auto" "fresh_from: 3"
tasks 2; context "context: session"
tasks 3; context "context: fresh" "why: 3 unfinished tasks, and fresh contexts start at 3"
tasks 1; context "why: 1 unfinished task, and fresh contexts start at 3"
config "context: auto" "fresh_from: 999999999"; context "context: session" "why: 1 unfinished task, and fresh contexts start at 999999999"
config "context: auto" "fresh_from: 000000000008"; context "context: session" "why: 1 unfinished task, and fresh contexts start at 8"

step "a task done on another branch, not ticked here, does not count"
tasks 3
jsdd claim 001 next >/dev/null && jsdd done 001 T1 >/dev/null
tasks 3
context "context: session" "unfinished: 2"
jsdd release 001 T1 >/dev/null

step "session and fresh apply as they are, and SDD_CONTEXT wins over the project"
config "context: fresh"; tasks 1
context "context: fresh" "setting: fresh (specs/jsdd.yml)"
export SDD_CONTEXT=session; context "context: session" "setting: session (SDD_CONTEXT)"
config "context: session"; tasks 26
SDD_CONTEXT=fresh; context "context: fresh" "setting: fresh (SDD_CONTEXT)"
SDD_CONTEXT=auto; context "context: fresh" "setting: auto (SDD_CONTEXT)"

step "a bad SDD_CONTEXT, or an invalid config, means the session, and says why"
config "context: fresh"
SDD_CONTEXT=banana; context "context: session" "why: SDD_CONTEXT=banana is not one of session, auto, fresh"
SDD_CONTEXT=fresh; config "context: fresh" "fresh_from: none"
context "context: session" "why: specs/jsdd.yml is invalid (jsdd mode --check)"
unset SDD_CONTEXT
context "context: session" "why: specs/jsdd.yml is invalid (jsdd mode --check)"

step "keys that do nothing while the setting is session are named"
config "fresh_from: 3" "light_model: haiku"
context "note: fresh_from has no effect while the context setting is session" "note: light_model has no effect while the context setting is session"
config "context: fresh" "fresh_from: 3" "light_model: haiku"
has "$(jsdd context 001)" "note:" && fail "a note although fresh contexts are on: $(jsdd context 001)"

step "the light model: SDD_LIGHT_MODEL, then git config, then the project"
git config jsdd.lightModel model-git
export SDD_LIGHT_MODEL=model-env; context "light model: model-env (SDD_LIGHT_MODEL)"
unset SDD_LIGHT_MODEL; context "light model: model-git (git config jsdd.lightModel)"
git config --unset jsdd.lightModel; context "light model: haiku (specs/jsdd.yml)"
config "context: fresh"; context "light model: none"

step "routine tasks: the unfinished ones with a routine: yes line of their own"
cat >"$dir/tasks.md" <<'TASKS'
# 001 · Tasks: Notes

## Tasks

- [x] **T1** Done
  - check: `true`
  - routine: yes

- [ ] **T2** Docs
  - check: `true`
  - routine: yes

- [ ] **T3** Hard, not routine: yes
  - check: `true`
  - routine: no
  <!-- - routine: yes -->

- [ ] **T4** More docs
  - routine: yes
  - check: `true`
TASKS
context "unfinished: 3" "routine: T2, T4"

step "a spec with no tasks.md, no such spec, and no ID are refused"
mv "$dir/tasks.md" "$TMP/tasks.md"
refuses jsdd context 001
expect "001 has no tasks.md" jsdd context 001
mv "$TMP/tasks.md" "$dir/tasks.md"
expect "no spec 009" jsdd context 009
refuses jsdd context
expect "usage: jsdd context <ID>" jsdd context

step "JSON only with --json; a refusal is a document too; the contract lists the schema and the settings"
has "$(JSDD_OUTPUT=json jsdd context 001)" "context: fresh" || fail "JSDD_OUTPUT=json changed the text a skill reads"
[ "$(jsdd context 001 --json | jq -c '[.data.spec, .data.fresh_from, .data.routine]')" = '["001",8,["T2","T4"]]' ] || fail "wrong document: $(jsdd context 001 --json)"
[ "$(jsdd context 009 --json | jq -c '[.ok, .exit]' || true)" = '[false,1]' ] || fail "a refusal is not a document: $(jsdd context 009 --json)"
for want in '| `jsdd.context/1` |' '`jsdd context`' 'SDD_CONTEXT' 'SDD_LIGHT_MODEL'; do
  grep -qF -- "$want" "$KIT/docs/machine-output.md" || fail "docs/machine-output.md does not name $want"
done

step "an unattended run in a fresh clone: the project's setting reaches the session, and the runner's environment wins"
printf 'version: 1\nmodes: [manual, autopilot]\nclaims: remote\ntest_command: "true"\nimplement:\n  context: fresh\n' >specs/jsdd.yml
jsdd mode --check >/dev/null || fail "the run's config is invalid: $(jsdd mode --check)"
frontmatter "$spec" status planned
frontmatter "$spec" refs '["FR-NOTE-01"]'
printf '# Plan\n\n## Deviations\n\n## Amendments\n' >"$dir/plan.md"
git add -A && git commit -qm "[001] Plan"
git clone -q --bare . "$TMP/origin.git"
# The stub claude: notes what its session sees, then parks.
cat >"$TMP/bin/claude" <<'STUB'
#!/usr/bin/env bash
set -eu
id=${2#/jsdd:auto }
"$KIT/bin/jsdd" context "$id" >"$SEEN"
echo "wait: ${CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS:-unset}" >>"$SEEN"
"$KIT/bin/jsdd" run start "$id" >/dev/null
git switch -q -c "autopilot/$RUN_BRANCH"
"$KIT/bin/jsdd" park "$id" spec.clarify "a person decides" >/dev/null
git add -A && git commit -qm "[$id] Park"
"$KIT/bin/jsdd" run end "$id" >/dev/null
echo '{"type":"result","is_error":false}'
STUB
printf '#!/usr/bin/env bash\nexit 0\n' >"$TMP/bin/gh"
chmod +x "$TMP/bin/claude" "$TMP/bin/gh"
export KIT SEEN="$TMP/seen"
# cloud <clone> [VAR=value...]: a run on 001 in a new clone under the cloud profile; it parks (exit 4).
cloud() {
  local c="$TMP/$1" b=$1 rc=0; shift
  git clone -q "$TMP/origin.git" "$c"
  git -C "$c" config user.name scenario; git -C "$c" config user.email scenario@example.com
  : >"$SEEN"
  (cd "$c" && env PATH="$TMP/bin:$PATH" RUN_BRANCH="$b" CLAUDE_CODE_OAUTH_TOKEN=test-token SDD_PROFILE=cloud "$@" \
    "$KIT/bin/jsdd" auto run 001 -- --permission-mode bypassPermissions) >"$TMP/run.out" 2>&1 || rc=$?
  [ $rc -eq 4 ] || fail "the run in $c exited $rc, not 4: $(cat "$TMP/run.out")"
}
cloud one
grep -qx "context: fresh" "$SEEN" && grep -qx "setting: fresh (specs/jsdd.yml)" "$SEEN" || fail "the session did not see the project's setting: $(cat "$SEEN")"
cloud two SDD_CONTEXT=session SDD_LIGHT_MODEL=model-env CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=5000
grep -qx "setting: session (SDD_CONTEXT)" "$SEEN" || fail "SDD_CONTEXT did not reach the session: $(cat "$SEEN")"
grep -qx "light model: model-env (SDD_LIGHT_MODEL)" "$SEEN" || fail "SDD_LIGHT_MODEL did not reach the session: $(cat "$SEEN")"
cp "$SEEN" "$TMP/seen-two"

step "the session may wait for a helper as long as the run may last, unless the caller says otherwise"
grep -qx "wait: 5000" "$TMP/seen-two" || fail "the runner replaced a waiting limit the caller set: $(cat "$TMP/seen-two")"
cloud three
grep -qx "wait: 14400000" "$SEEN" || fail "the waiting limit is not the 4 h budget: $(cat "$SEEN")"

hook() { printf '%s' "$2" | SDD_MODE=autopilot bash "$KIT/hooks/$1"; }
# stop <again> [<background_tasks>]: the Stop hook's output for this session.
stop() { hook stop-autopilot.sh '{"session_id":"session-a","cwd":"'"$PWD"'","stop_hook_active":'"$1${2:+,\"background_tasks\":$2}"'}'; }
# helper <status>: a background_tasks list with a helper in that state.
helper() { printf '[{"id":"b1","type":"shell","status":"running"},{"id":"a1","type":"subagent","status":"%s","description":"T1"}]' "$1"; }

step "a run's session may pause while a helper works, and the pause does not count as a stop"
auto run start 001 >/dev/null
[ -z "$(stop false "$(helper running)")" ] || fail "a session waiting for its helper was sent back: $(stop false "$(helper running)")"
[ -z "$(stop true "$(helper running)")" ] || fail "a second pause ended the run: $(stop true "$(helper running)")"
[ "$(auto run active)" = 001 ] || fail "the run is no longer open"
has "$(stop true "$(helper completed)")" '"decision": "block"' || fail "the first real stop after the pauses was let through"
has "$(stop true "$(helper completed)")" "made no progress" || fail "a repeat stop with no progress was not let through"

step "with no helper at work, it is sent back as before"
for s in completed failed killed stopped; do has "$(stop false "$(helper $s)")" '"decision": "block"' || fail "a $s helper held the session"; done
for l in "" "[]" '[{"id":"b1","type":"shell","status":"running"}]' null; do
  has "$(stop false "$l")" '"decision": "block"' || fail "not sent back with background_tasks '$l'"
done

step "a run's protections hold for its helper, whose calls carry the session's ID"
from='"session_id":"session-a","agent_id":"a1","agent_type":"jsdd:sdd-implementer","cwd":"'"$PWD"'"'
for f in specs/constitution.md specs/jsdd.yml docs/intent.md; do
  expect "A run never edits $f" hook protect-run-files.sh "{$from,\"tool_input\":{\"file_path\":\"$PWD/$f\"}}"
done
hook protect-run-files.sh "{$from,\"tool_input\":{\"file_path\":\"$PWD/src.txt\"}}" || fail "a helper could not edit the project's code"
expect "Nobody can answer during this run" hook pre-ask-park.sh "{$from}"
refuses hook pre-ask-park.sh "{$from}"
auto run end 001 >/dev/null

step "the helper's prompt: what it gets, what it reads, what it never does, and what it reports"
cd "$KIT"
prompt=skills/implement/references/sdd-implementer.md
[ -f "$prompt" ] || fail "no $prompt"
# says <file> <text...>: the file has each text.
says() { local f=$1 t; shift; for t in "$@"; do grep -qF -- "$t" "$f" || fail "$f does not say: $t"; done; }
says "$prompt" "**The task**, as written" "**The notes above the task list**" "**The plan's Deviations so far:**" \
  '`specs/constitution.md` and the spec'"'"'s `spec.md`, `plan.md`, and `tasks.md`' "**On a later attempt:** what failed"
says "$prompt" 'What `refs:` names' '`refs: none` means the task'"'"'s own text is enough' 'no `refs:` line is from an older plan: read `plan.md` whole' \
  "Open anything else in those documents only when you need it"
says "$prompt" "Do exactly this task" 'Claim, release, or tick a task (`jsdd claim`, `jsdd release`, `jsdd done`), or commit' "Edit anything in the spec's folder" \
  'Edit `specs/constitution.md`, `docs/intent.md`, or `specs/jsdd.yml` in a run' "Start another helper, or ask the person anything"
says "$prompt" "Result: done | stopped" "Files changed:" "Tests:" "Differences from the plan:" "New work found:" "What stopped it:"

step "the plugin's agent is that prompt, may use any tool but two, and the core ships the prompt"
bash .github/scripts/sync-agents.sh --check "$KIT" || fail "the agents are out of step"
says agents/sdd-implementer.md "model: inherit" 'disallowedTools: ["Agent", "AskUserQuestion"]'
grep -q '^tools:' agents/sdd-implementer.md && fail "a tools list would shut out the client's other tools"
out=$(bash .github/scripts/check-skills.sh skills/implement 2>&1) || fail "check-skills failed: $out"
# The core as it is on disk: a commit made of the work tree, in an index of its own.
idx="$TMP/idx"; cp "$(git rev-parse --git-path index)" "$idx"
tree=$(GIT_INDEX_FILE=$idx sh -c 'git add -A skills bin templates starters LICENSE && git write-tree')
bash .github/scripts/bundle.sh "$(git -c user.name=s -c user.email=s@example.com commit-tree -m core "$tree")" "$TMP/core.tar.gz"
mkdir "$TMP/core" && tar -xzf "$TMP/core.tar.gz" -C "$TMP/core"
cmp "$prompt" "$TMP/core/$prompt" || fail "the core does not ship the helper's prompt"
out=$(bash .github/scripts/check-skills.sh --tarball "$TMP/core" skills/implement 2>&1) || fail "check-skills failed on the core: $out"
cd "$PROJ"

step "the implement skill asks jsdd context once, before it claims, and says which context applies"
skill="$KIT/skills/implement/SKILL.md"
# part <heading start>: that "## " section of the implement skill.
part() { awk -v h="## $1" '/^## / { on = (index($0, h) == 1) } on' "$skill" >"$TMP/part.md"; [ -s "$TMP/part.md" ] || fail "the implement skill has no section '$1'"; }
part "1. Gate"
says "$TMP/part.md" 'Run `jsdd context <ID>` once, before claiming anything' 'tell the user its `context:` and `why:`' "Keep the answer until this skill stops, also when fewer tasks are left" \
  'A task ID was given and `setting:` is not `fresh`' "Your client cannot start a helper in a fresh context: say so"

step "in the session, it works as it did"
part "2. Work the tasks"
says "$TMP/part.md" 'Claim the task: `jsdd claim <ID> <Tn>`' "Do exactly that task, following the plan. Test first where the task calls for it." 'Run `jsdd done <ID> <Tn>`. It runs the task'"'"'s check and, only when it passes, ticks the task' \
  'commit with a message starting `[<ID>] T<n>`' 'Continue from step 1 with `claim <ID> next`'
grep -qi "helper" "$TMP/part.md" && fail "working in the session mentions a helper"

step "in fresh contexts, it coordinates: one helper for each task, one at a time, and only it claims, ticks, and commits"
part "2a. Hand the tasks out"
says "$TMP/part.md" "Never edit the project's code yourself, or change its files in any other way" "one task to one helper, one helper at a time" 'also for tasks marked `[P]`' 'jsdd claim <ID> next' \
  "the task as written" "the notes above the task list" "the plan's Deviations so far" 'the paths of `specs/constitution.md`, `spec.md`, `plan.md`, and `tasks.md`' "Do not replace the documents with an excerpt" \
  'Only when the task has no `refs:` line, tell it to read `plan.md` whole' "Wait for its report, and do nothing else meanwhile" "always start the helper in the background" "the helper stopped because the check still fails" \
  'Run `jsdd done <ID> <Tn>` yourself' 'a new helper' 'jsdd budget attempts_per_task' '(gate `implement.stuck`)' "before you hand out another task" \
  '`check: manual:`' '(gate `task.manual_check`)' '(gate `commit`)'

step "a later attempt gets what the first one got, and an early stop has two reasons only"
says "$TMP/part.md" "On a later attempt, all of the above again" "Stop sooner only when the failure shows that no attempt could pass" \
  "the check contradicts the plan or the spec, or asks for something neither has" "say why no attempt could pass, and follow the rule for what you found"
says "$skill" "when no attempt could pass (step 2a says when), by the rule below that fits"

step "in a run, the budget is checked before each task is handed out"
says "$TMP/part.md" 'While a run is open, run `jsdd run status <ID>` first' "hand out nothing more"
says "$KIT/skills/auto/SKILL.md" "Check it between phases, and before each task handed to a helper"

step "plans: every task refers to what it builds on, and a routine mark has a rule"
says "$KIT/templates/tasks.md" '  - refs: "<plan section>", D1' '"- refs:"' '"refs: none"' '"- routine: yes"'
says "$KIT/skills/plan/SKILL.md" '`- refs: …`' '`- refs: none`' "by its heading or ID" '`- routine: yes`' "leaves no design choice in it and its check would catch a wrong result" \
  'every entry under "Missing or dead" in its References table'
awk '/^## 6\. Amend mode/ { on = 1 } on' "$KIT/skills/plan/SKILL.md" | grep -q 'follow-up tasks.*`refs:`' || fail "the plan skill's amend mode does not ask for refs:"
# The template's example is a comment and a placeholder: jsdd reads neither as a routine task.
config   # local claims again
jsdd template tasks | sed 's/{{ID}}/001/; s/{{TITLE}}/Notes/' >"$dir/tasks.md"
context "unfinished: 1" "routine: none"

step "the reviewer checks both"
says "$KIT/skills/verify/references/sdd-reviewer.md" 'a task that cannot be done from its own text and what its `refs:` name' "a reference that names nothing in the plan" \
  'a `- routine: yes` on a task that leaves a design choice open' 'A plan with no `refs:` at all' \
  "| Task | Depends on (plan sections and decisions) | Its \`refs:\` | Missing or dead |"

step "the light model is checked with the client before a task is claimed, and only when a routine task would use it"
part "1. Gate"
says "$TMP/part.md" "**The light model.** Only when step 2a applies, \`light model:\` is not \`none\`, and \`routine:\` is not \`none\`" "before claiming anything" \
  "your client's own list of models for helpers" 'answers "ready"' "Never judge the name from memory" \
  "name the value, where it was set, and the models your client accepts" "stop and fix the setting, or go on with this session's model" '(gate `implement.stuck`)' \
  "go on with this session's model" "Decisions made without a person"

step "only the first attempt at a routine task asks for it"
part "2a. Hand the tasks out"
says "$TMP/part.md" 'the first attempt at a task `routine:` lists' "Every other task, and every later attempt, runs on this session's model: ask for none" "your client cannot choose a helper's model"

step "the workflow guide and the changelog say how to turn it on, and to upgrade first"
g="$KIT/starters/specs/README.md"
says "$g" "## Fresh contexts for tasks" "**It is off by default.**" "context: auto         # session (default) | auto | fresh" "fresh_from: 8" "light_model: sonnet" \
  "SDD_CONTEXT=fresh" '`jsdd context 003`' '`- routine: yes`' "git config jsdd.lightModel haiku" "SDD_LIGHT_MODEL=haiku" \
  "must be a name your client accepts for a helper" "never your git config" "needs the new version before the section is committed"
says "$KIT/CHANGELOG.md" "**Each task can run in a fresh context.**" "an older kit reports \`specs/jsdd.yml\` as invalid, and then every gate asks"
# The guide's own example is a valid section.
{ echo "version: 1"; awk '/^implement:/ { on = 1 } /^```/ { on = 0 } on' "$g"; } >specs/jsdd.yml
expect "specs/jsdd.yml: ok" jsdd mode --check
context "setting: auto (specs/jsdd.yml)" "light model: sonnet (specs/jsdd.yml)"

step "the first-feature guide shows a task with refs:, and the roadmap no longer calls this open"
awk '/^```markdown/ { on = 1; next } /^```/ { on = 0 } on && /^- \[ \] \*\*T/ { task = 1 } on && task && /^  - refs: / { found = 1 } END { exit !found }' "$KIT/docs/first-feature.md" \
  || fail "the example task in docs/first-feature.md has no refs: line"
awk '/\*\*Built so far:\*\*/ { open = $0; sub(/.*Still open/, "", open); if (open ~ /idea 3|fresh subagent/) bad = 1 } /^- Idea 3, a fresh subagent for each task/ && !/built/ { bad = 1 } END { exit bad }' "$KIT/ROADMAP.md" \
  || fail "ROADMAP.md still lists idea 3 as open"
