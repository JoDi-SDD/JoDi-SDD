#!/usr/bin/env bash
# UserPromptSubmit: name the session after the spec it works on, once.
# jsdd session-title says which spec that is and what the title looks like; this
# hook reads the ID in the prompt and decides whether the session may be named.
. "$(dirname "$0")/_lib.sh"   # reads the hook input
sid=$(json '.session_id // empty')
case $sid in ""|*[!A-Za-z0-9_-]*) exit 0 ;; esac   # it is used as a file name
SDD="$(cd "$(dirname "$0")/.." && pwd)/bin/jsdd"
cwd=$(json '.cwd // empty')
root=$(git -C "${cwd:-.}" rev-parse --show-toplevel 2>/dev/null) || root=$(posix_path "${CLAUDE_PROJECT_DIR:-${cwd:-.}}")
cd "$root" 2>/dev/null || exit 0
[ -f specs/constitution.md ] || exit 0   # not set up with jsdd init

# Named already: a marker per session, shared by every worktree and never committed.
if common=$(git rev-parse --git-common-dir 2>/dev/null); then marks=$common/jsdd-session-names
else marks=specs/.claims/session-names; fi
[ ! -f "$marks/$sid" ] || exit 0

# A title the session already has is the person's, so it stays. Except in the
# desktop app: it stores its automatic name as if the person had set it, and
# itself keeps a name the person did set over the one given here.
[ "${CLAUDE_CODE_ENTRYPOINT:-}" = claude-desktop ] || [ -z "$(json '.session_title // empty')" ] || exit 0

# The spec ID of a kit command that works on one. The app can put
# <system-reminder> blocks before what the person typed. jq removes them: bash 3.2
# takes 47 seconds for a block of 400 KB. (Only functions that jq 1.6 has.)
prompt=$(json 'def typed: sub("\\A\\s+"; "")
    | if startswith("<system-reminder>") and contains("</system-reminder>")
      then split("</system-reminder>")[1:] | join("</system-reminder>") | typed else . end;
  .prompt // empty | typed | .[0:200]')
id=""
re='^/jsdd:(specify|plan|implement|verify|spike|baseline|auto)[[:space:]]+([0-9][0-9][0-9])([^A-Za-z0-9]|$)'
[[ ! $prompt =~ $re ]] || id=${BASH_REMATCH[2]}

title=$(CLAUDE_CODE_SESSION_ID=$sid "$SDD" session-title ${id:+"$id"} 2>/dev/null | tr -d '\r')
[ -n "$title" ] || exit 0
{ mkdir -p "$marks" && : >"$marks/$sid"; } 2>/dev/null || exit 0
jq -n --arg t "$title" '{hookSpecificOutput: {hookEventName: "UserPromptSubmit", sessionTitle: $t}}'
exit 0
