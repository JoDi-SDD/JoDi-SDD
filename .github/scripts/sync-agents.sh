#!/usr/bin/env bash
# sync-agents: keep the plugin's agents in step with the helper prompts the
# skills ship. Each helper's prompt lives once, in the skill that owns it
# (skills/<owner>/references/<helper>.md), so any client can run it; the
# plugin's agents/<helper>.md keeps its own frontmatter, and its body is a
# byte-for-byte copy of that prompt.
# Usage: sync-agents.sh [--check] [<kit dir>]   (default: the repository root)
#   Without --check it rewrites each agent's body from its prompt.
#   With --check it changes nothing, and exits 1 naming each agent that differs.
set -euo pipefail

check=""
[ "${1:-}" = --check ] && { check=1; shift; }
kit=${1:-$(cd "$(dirname "$0")/../.." && pwd)}

# helper:owner skill
HELPERS="sdd-reviewer:verify sdd-product:auto sdd-surveyor:baseline spike-researcher:spike sdd-implementer:implement"

# agent_text <agent file> <prompt file>: the agent's frontmatter, a blank line, the prompt.
agent_text() {
  awk 'NR == 1 && $0 == "---" { f = 1; print; next } f { print; if ($0 == "---") exit }' "$1"
  echo
  cat "$2"
}

bad=0
for h in $HELPERS; do
  helper=${h%%:*} owner=${h#*:}
  agent="$kit/agents/$helper.md" prompt="$kit/skills/$owner/references/$helper.md"
  if [ ! -f "$prompt" ]; then echo "skills/$owner/references/$helper.md: missing (the prompt of agents/$helper.md)" >&2; bad=1; continue; fi
  if [ ! -f "$agent" ]; then echo "agents/$helper.md: missing (the agent for skills/$owner/references/$helper.md)" >&2; bad=1; continue; fi
  if [ -n "$check" ]; then
    agent_text "$agent" "$prompt" | cmp -s - "$agent" \
      || { echo "agents/$helper.md: its body differs from skills/$owner/references/$helper.md (run .github/scripts/sync-agents.sh)" >&2; bad=1; }
  else
    tmp=$(mktemp)
    agent_text "$agent" "$prompt" >"$tmp" && cat "$tmp" >"$agent" && rm -f "$tmp"
  fi
done
exit $bad
