#!/usr/bin/env bash
# Sessions named after their spec (spec 014): jsdd session-title, the
# session_names setting, the hook that names a Claude Code session, and what the
# guide says about it. That the clients show the title is a manual check (spec
# 014, T1 and T5).
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
for t in "Dark mode" "Search" "Invite flow" 'Login "fast" \ flow'; do jsdd new feature "$t" >/dev/null; done
spec3=$(ls specs/003-*/spec.md)
frontmatter "$spec3" status in-progress
printf '# 003 · Tasks: Invite flow\n\n## Tasks\n\n- [ ] **T1** One\n  - check: `true`\n\n- [ ] **T2** Two\n  - check: `true`\n' >"$(dirname "$spec3")/tasks.md"

# title <expected> [<command prefix>...]: what jsdd session-title prints, exactly.
title() {
  local want=$1 out; shift
  out=$("$@" 2>&1) || fail "'$*' failed: $out"
  [ "$out" = "$want" ] || fail "'$*' printed '$out', not '$want'"
}

step "session-title prints the ID and title of the spec it is given"
title "003 Invite flow" jsdd session-title 003
title "003 Invite flow" jsdd session-title 3
title '004 Login "fast" \ flow' jsdd session-title 004
title "" jsdd session-title
title "" jsdd session-title 999
rc=0; jsdd session-title 003 004 >/dev/null 2>&1 || rc=$?
[ $rc = 2 ] || fail "two arguments exited $rc, not 2"

step "with no ID, it is the spec the session holds a claim on"
jsdd claim 003 T1 >/dev/null
title "003 Invite flow" jsdd session-title
title "" as session-b jsdd session-title
title "004 Login \"fast\" \\ flow" jsdd session-title 004
title "003 Invite flow" jsdd session-title 999
[ "$(jsdd claims --mine)" = "003-T1" ] || fail "claims --mine changed: $(jsdd claims --mine)"
jsdd done 003 T1 >/dev/null
title "" jsdd session-title
jsdd claim 004 >/dev/null
title '004 Login "fast" \ flow' jsdd session-title
jsdd claim 002 >/dev/null
title "002 Search" jsdd session-title
[ "$(jsdd claims --mine)" = "002 004" ] || fail "claims --mine changed: $(jsdd claims --mine)"
mv specs/002-search "$TMP/away"
title '004 Login "fast" \ flow' jsdd session-title
mv "$TMP/away" specs/002-search
jsdd release 002 >/dev/null; jsdd release 004 >/dev/null
title "" jsdd session-title

step "a setting turns naming off: the variable, then git config, then specs/jsdd.yml"
yml() { printf 'version: 1\nsession_names: %s\n' "$1" >specs/jsdd.yml; }
yml "off   # we name them by hand"
expect "specs/jsdd.yml: ok" jsdd mode --check
title "" jsdd session-title 003
git config jsdd.sessionNames on
title "003 Invite flow" jsdd session-title 003
title "" env SDD_SESSION_NAMES=off "$KIT/bin/jsdd" session-title 003
yml on
git config jsdd.sessionNames off
title "" jsdd session-title 003
title "003 Invite flow" env SDD_SESSION_NAMES=on "$KIT/bin/jsdd" session-title 003
git config jsdd.sessionNames maybe
title "003 Invite flow" jsdd session-title 003
yml off
title "" env SDD_SESSION_NAMES=perhaps "$KIT/bin/jsdd" session-title 003
git config --unset jsdd.sessionNames

step "a wrong value in specs/jsdd.yml is named with its line"
yml sometimes
rc=0; out=$(jsdd mode --check 2>&1) || rc=$?
[ $rc = 2 ] || fail "mode --check exited $rc, not 2: $out"
has "$out" "specs/jsdd.yml:2: session_names: 'sometimes' is not one of on, off" || fail "mode --check did not name the value: $out"
title "003 Invite flow" jsdd session-title 003
printf 'version: 1\nsession_name: off\n' >specs/jsdd.yml
expect "implement, session_names, and one section per mode" jsdd mode --check
rm specs/jsdd.yml

step "hooks.json registers the prompt hook, and every other hook as before"
hooks=$(jq -r '.hooks | to_entries[] | .key as $e | .value[] | (.matcher // "-") as $m | .hooks[] | "\($e) \($m) \(.command | sub(".*/hooks/"; "") | rtrimstr("\""))"' "$KIT/hooks/hooks.json" | tr -d '\r' | sort)
want=$(sort <<'LIST'
SessionStart - session-start.sh
UserPromptSubmit - name-session.sh
PreToolUse Bash pre-commit-message.sh
PreToolUse Edit|Write protect-run-files.sh
PreToolUse AskUserQuestion pre-ask-park.sh
PostToolUse Edit|Write post-edit-status.sh
Stop - stop-autopilot.sh
Stop - stop-claims.sh
LIST
)
[ "$hooks" = "$want" ] || fail "hooks.json registers:
$hooks"

unset CLAUDE_CODE_ENTRYPOINT CLAUDE_PROJECT_DIR   # a session that runs the scenario may set them
# prompt <session> <prompt> [<session_title>]: what the hook prints for a prompt; it must exit 0.
prompt() {
  local out rc=0
  out=$(jq -n --arg s "$1" --arg p "$2" --arg t "${3:-}" --arg c "$PROJ" \
    '{ session_id: $s, cwd: $c, hook_event_name: "UserPromptSubmit", prompt: $p } + (if $t == "" then {} else { session_title: $t } end)' \
    | bash "$KIT/hooks/name-session.sh" 2>&1) || rc=$?
  [ $rc = 0 ] || fail "the hook exited $rc on '$2': $out"
  printf '%s' "$out"
}
# names <title> <session> <prompt> [<session_title>]: the hook sets this title, in the shape Claude Code reads.
names() {
  local want=$1 out; shift
  out=$(prompt "$@")
  printf '%s' "$out" | jq -e --arg t "$want" '. == { hookSpecificOutput: { hookEventName: "UserPromptSubmit", sessionTitle: $t } }' >/dev/null \
    || fail "the hook did not set '$want' for '$2'. Got: $out"
}
# quiet <session> <prompt> [<session_title>]: the hook prints nothing.
quiet() { local out; out=$(prompt "$@"); [ -z "$out" ] || fail "the hook was not quiet on '$2': $out"; }
# app <command...>: as in the desktop app. In a subshell, as bash 3.2 keeps a variable set before a function call.
app() { (export CLAUDE_CODE_ENTRYPOINT=claude-desktop; "$@"); }
# in_dir <folder> <command...>: with the session in another folder.
in_dir() { (PROJ=$1; shift; "$@"); }

step "a kit command with a spec ID names the session"
n=0
for c in specify plan implement verify spike baseline auto; do n=$((n + 1)); names "003 Invite flow" "cmd-$n" "/jsdd:$c 003"; done
names "003 Invite flow" args-1 "/jsdd:implement 003 T2"
names "003 Invite flow" args-2 "  /jsdd:implement   003
and then stop"
names '004 Login "fast" \ flow' args-3 "/jsdd:plan 004"
names "003 Invite flow" args-4 "<system-reminder>
You are in a worktree. /jsdd:plan 004
</system-reminder>
<system-reminder>More.</system-reminder>

/jsdd:implement 003"

step "a very large block before the command does not hold the prompt up"
# (On stdin only: Linux and Windows limit the size of an argument.)
start=$SECONDS
out=$(awk -v c="$PROJ" 'BEGIN {
  printf "{\"session_id\":\"large\",\"cwd\":\"%s\",\"prompt\":\"<system-reminder>", c
  for (i = 0; i < 40000; i++) printf "ten chars "
  printf "</system-reminder>\\n/jsdd:implement 003\"}" }' | bash "$KIT/hooks/name-session.sh" 2>&1) || fail "the hook failed on a large prompt: $out"
took=$((SECONDS - start))
[ "$(printf '%s' "$out" | jq -r .hookSpecificOutput.sessionTitle | tr -d '\r')" = "003 Invite flow" ] || fail "a large prompt did not name the session: $out"
[ "$took" -lt 20 ] || fail "the hook took ${took}s on a 400 KB prompt"

step "prose, other commands, and an ID no spec has do not"
for p in "what did 003 change?" "/jsdd:status 003" "please run /jsdd:implement 003" "/jsdd:implement" "/jsdd:implement next" \
  "/jsdd:implement 3" "/jsdd:plan 03" "/jsdd:specify 003b" "/jsdd:specify 0034" "/jsdd:planner 003" "/jsdd:implement 999" "" "<system-reminder>/jsdd:plan 003"; do
  quiet prose "$p"
done

step "a claim names the session on its next prompt, and the ID in a command wins"
as claimer "$KIT/bin/jsdd" claim 003 T2 >/dev/null
names "003 Invite flow" claimer "go on"
as both "$KIT/bin/jsdd" claim 004 >/dev/null
names "003 Invite flow" both "/jsdd:plan 003"
as two "$KIT/bin/jsdd" claim 001 >/dev/null; as two "$KIT/bin/jsdd" claim 002 >/dev/null
names "001 Dark mode" two "go on"

step "a session is named once"
quiet claimer "go on" "003 Invite flow"
quiet claimer "/jsdd:plan 004" "003 Invite flow"
as claimer "$KIT/bin/jsdd" release 003 T2 >/dev/null
quiet claimer "go on" "003 Invite flow"
quiet claimer "/jsdd:plan 004"

step "in a terminal, a title the person set stays"
quiet mine "/jsdd:implement 003" "Release prep"
quiet claimer "/jsdd:implement 003" "Release prep"
names "003 Invite flow" mine "/jsdd:implement 003"

step "in the desktop app, its automatic name is replaced, once"
app names "003 Invite flow" desk "/jsdd:implement 003" "Working on invites"
app quiet desk "/jsdd:implement 003" "003 Invite flow"
app quiet desk "/jsdd:plan 004" "My own name"
app quiet desk-2 "hello" "A greeting"

step "every worktree of the clone knows, and nothing is left to commit"
git add -A
git commit -qm "[meta] Specs"
git worktree add -q "$TMP/wt"
in_dir "$TMP/wt" app quiet desk "/jsdd:plan 004" "003 Invite flow"
in_dir "$TMP/wt" names "003 Invite flow" wt "/jsdd:plan 003"
quiet wt "/jsdd:plan 003"
[ -z "$(git status --porcelain)$(git -C "$TMP/wt" status --porcelain)" ] || fail "the hook left files to commit: $(git status --porcelain)"

step "turned off, it names nothing, and works again when turned on"
yml off
quiet off "/jsdd:implement 003"
(export SDD_SESSION_NAMES=on; names "003 Invite flow" off "/jsdd:implement 003")
rm specs/jsdd.yml

step "anything it cannot work with leaves the prompt and the title alone"
quiet "../escape" "/jsdd:implement 003"
quiet "" "/jsdd:implement 003"
out=$(echo 'not json' | bash "$KIT/hooks/name-session.sh" 2>&1) || fail "malformed input did not exit 0"
[ -z "$out" ] || fail "malformed input printed: $out"
mkdir "$TMP/plain" "$TMP/nojq"
in_dir "$TMP/plain" quiet plain "/jsdd:implement 003"
# (A PATH with everything the hook runs but jq.)
for t in bash dirname cat tr git; do
  printf '#!%s\nexec "%s" "$@"\n' "$BASH" "$(command -v "$t")" >"$TMP/nojq/$t"; chmod +x "$TMP/nojq/$t"
done
out=$(printf '{"session_id":"nojq","cwd":"%s","prompt":"/jsdd:implement 003"}' "$PROJ" | PATH=$TMP/nojq "$BASH" "$KIT/hooks/name-session.sh" 2>&1) \
  || fail "without jq the hook did not exit 0: $out"
[ -z "$out" ] || fail "without jq the hook printed: $out"
frontmatter "$spec3" title '""'
quiet untitled "/jsdd:implement 003"
git checkout -q "$spec3"
names "003 Invite flow" untitled "/jsdd:implement 003"
# (A file where the markers' folder should be: it cannot be written on any system.)
mv .git/jsdd-session-names "$TMP/marks"; : >.git/jsdd-session-names
quiet unwritable "/jsdd:implement 003"
rm .git/jsdd-session-names; mv "$TMP/marks" .git/jsdd-session-names

step "outside git, the marker sits beside the local claims"
rm -rf "$TMP/wt" .git
names "003 Invite flow" nogit "/jsdd:implement 003"
quiet nogit "/jsdd:implement 003"
[ -f specs/.claims/session-names/nogit ] || fail "no marker in specs/.claims/session-names/"

step "the workflow guide says how sessions are named"
guide=$KIT/starters/specs/README.md
section=$(awk '/^### Session names$/ { on = 1; next } on && /^##/ { exit } on' "$guide")
for want in "ID and title" "only when you send a prompt" "named once" "A name you give a session stays" \
  "session_names: off" "git config jsdd.sessionNames off" "SDD_SESSION_NAMES=off" "Upgrade first" \
  "Checked with Claude Code 2." "desktop app" "terminal"; do
  has "$section" "$want" || fail "the guide's Session names section does not say '$want'"
done
grep -q '^jsdd session-title ' "$guide" || fail "the guide does not list jsdd session-title"
grep -q 'and eight hooks' "$guide" || fail "the guide's count of hooks is not eight"
grep -q '^| Session names .*SDD_SESSION_NAMES.*jsdd.sessionNames.*session_names' "$KIT/docs/machine-output.md" || fail "docs/machine-output.md has no row for the setting"
