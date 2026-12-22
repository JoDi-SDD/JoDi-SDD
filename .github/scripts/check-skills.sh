#!/usr/bin/env bash
# check-skills: keep skills/ something any client can run (spec 007, P3).
# Usage: check-skills.sh [--kit <dir>] [--tarball <dir>] [<skill dir>...]
#   <skill dir>s are relative to the kit (default: every skills/*/).
#   --kit       the kit to check (default: this repository).
#   --tarball   also check an extracted core tarball: every skills/*/SKILL.md
#               there has only the frontmatter keys the Agent Skills format allows.
# Each problem is printed as <file>:<line>: <what>, and the script exits 1.
#
# In every .md file of a checked skill, a line (a whole paragraph in a skill):
#   - names no client feature that has no neutral form: $ARGUMENTS, ${CLAUDE_...},
#     AskUserQuestion, WebSearch, WebFetch, Grep, Glob, "Bash only", "<Tool> tool";
#   - puts "the <name> skill" before each /jsdd:<name> on it (DEC-19);
#   - names a helper agent only on a line that points to its prompt (references/),
#     a backticked helper name only as "in Claude Code, the `x` agent", and gives
#     each launch the fresh-context fallback (or points to the step that does);
#   - says "helpers", never "agents you launch";
#   - names a hook, session start, settings.local.json, Claude Code, or the plugin
#     only with a neutral alternative: "where available", "where your client",
#     "in Claude Code,", or "where the kit runs as";
#   - points only to references/ files that exist, in its own skill or in the
#     skill it names ("`references/x.md` in the verify skill").
# Each plugin agent's body must equal its helper prompt (sync-agents.sh --check).
# POSIX awk and bash 3.2: CI runs it on Linux, macOS, and Git Bash.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
kit=$(cd "$here/../.." && pwd) tarball="" dirs=""
while [ $# -gt 0 ]; do
  case $1 in
    --kit) kit=$(cd "$2" && pwd); shift 2 ;;
    --tarball) tarball=$(cd "$2" && pwd); shift 2 ;;
    -*) echo "usage: check-skills.sh [--kit <dir>] [--tarball <dir>] [<skill dir>...]" >&2; exit 2 ;;
    *) dirs="$dirs ${1%/}"; shift ;;
  esac
done
cd "$kit" || exit 2
[ -n "$dirs" ] || dirs=$(for d in skills/*/; do printf ' %s' "${d%/}"; done)

bad=0
for d in $dirs; do
  [ -f "$d/SKILL.md" ] || { echo "$d: no SKILL.md" >&2; bad=1; continue; }
  for f in "$d"/SKILL.md "$d"/references/*.md; do
    [ -f "$f" ] || continue
    awk -v skill="$(basename "$d")" -v kit="$kit" '
      function problem(what) { printf "%s:%d: %s\n", FILENAME, FNR, what; bad = 1 }
      function exists(p,   line) { if ((getline line < p) >= 0) { close(p); return 1 } return 0 }
      {
        l = $0
        if (index(l, "$ARGUMENTS")) problem("$ARGUMENTS: say \"the input the skill was started with\"")
        if (index(l, "${CLAUDE_")) problem("a client variable (${CLAUDE_...}): use jsdd template, jsdd starter, or a path in the skill")
        if (index(l, "AskUserQuestion")) problem("AskUserQuestion: ask \"as a multiple-choice question (your client'"'"'s question tool where it has one)\"")
        if (l ~ /WebSearch|WebFetch|(^|[^A-Za-z])(Grep|Glob)([^A-Za-z]|$)|Bash only/) problem("a client tool name: say what it does (search the web, fetch a page, use the shell)")
        if (l ~ /(Read|Write|Edit|Bash|Grep|Glob|Task|Agent) tool/) problem("a client tool name: say what it does")
        # Each /jsdd:<name> follows "the <name> skill" on the same line.
        rest = l; done = ""
        while (match(rest, /\/jsdd:[a-z]+/)) {
          name = substr(rest, RSTART + 6, RLENGTH - 6)
          if (!index(tolower(done substr(rest, 1, RSTART - 1)), "the " name " skill")) problem("/jsdd:" name " without \"the " name " skill\" before it")
          done = done substr(rest, 1, RSTART + RLENGTH - 1); rest = substr(rest, RSTART + RLENGTH)
        }
        if (l ~ /(sdd-reviewer|sdd-product|sdd-surveyor|spike-researcher|sdd-implementer)`? agent/ && !index(l, "references/"))
          problem("a plugin agent named without its prompt (references/<helper>.md)")
        # A backticked helper name only as the plugin alternative (A1/G1).
        rest = l
        while (match(rest, /`(sdd-reviewer|sdd-product|sdd-surveyor|spike-researcher|sdd-implementer)`/)) {
          pre = substr(rest, 1, RSTART - 1); after = substr(rest, RSTART + RLENGTH)
          if (!(pre ~ /in Claude Code, (the|one) $/ && after ~ /^ agent/))
            problem("a plugin agent'"'"'s name as the actor: name the helper (\"the reviewer helper\"), and the agent only as \"in Claude Code, the `x` agent\"")
          rest = after
        }
        low = tolower(l)
        if (index(l, "references/") && !(index(low, "fresh context") || index(low, "the same way") || index(low, "as step")))
          problem("a helper launch with no fresh-context fallback: say \"in a fresh context where available, else follow its prompt in this session\", or point to the step that does")
        if (low ~ /agents you (launch|start)/) problem("\"agents you launch\": say \"the helpers you start\"")
        if ((low ~ /(^|[^a-z])hooks?([^a-z]|$)|session[- ]start|settings\.local\.json|claude code|plugin/) &&
            !(index(low, "where available") || index(low, "where your client") || index(l, "in Claude Code,") || index(low, "where the kit runs as")))
          problem("a client feature (hook, session start, settings, Claude Code, plugin) with no neutral alternative")
        # references/<file> exists, in this skill or in the one the line names.
        rest = l
        while (match(rest, /references\/[A-Za-z0-9_.-]+\.md/)) {
          ref = substr(rest, RSTART, RLENGTH); after = substr(rest, RSTART + RLENGTH)
          owner = skill
          if (match(after, /^`? in the [a-z]+ skill/)) { owner = substr(after, 1, RLENGTH); sub(/^`? in the /, "", owner); sub(/ skill$/, "", owner) }
          if (!exists(kit "/skills/" owner "/" ref)) problem("skills/" owner "/" ref " does not exist")
          rest = after
        }
      }
      END { exit bad }' "$f" || bad=1
  done
done

bash "$here/sync-agents.sh" --check "$kit" || bad=1

if [ -n "$tarball" ]; then
  for f in "$tarball"/skills/*/SKILL.md; do
    awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { exit bad }
      fm && /^[^ \t#][^:]*:/ { k = $0; sub(/:.*/, "", k)
        if (k !~ /^(name|description|license|compatibility|metadata|allowed-tools)$/) {
          printf "%s:%d: frontmatter key %s is not one the Agent Skills format allows\n", FILENAME, NR, k; bad = 1 } }
      END { exit bad }' "$f" || bad=1
  done
fi

exit $bad
