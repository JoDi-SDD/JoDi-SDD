#!/usr/bin/env bash
# PostToolUse on Edit|Write: regenerate specs/STATUS.md when a spec.md, tasks.md, or the root PLAN.md or the requirements file changed.
# When the file is a spec.md of this checkout, also check its frontmatter (jsdd
# validate) and report its problems: exit 2 shows stderr to the agent, and for
# a PostToolUse hook undoes nothing.
. "$(dirname "$0")/_lib.sh"   # reads the hook input
file=$(posix_path "$(json '.tool_input.file_path // empty')")
rootdoc=""
case "$file" in
  */specs/[0-9][0-9][0-9]-*/spec.md|*/specs/[0-9][0-9][0-9]-*/tasks.md) ;;
  */PLAN.md|*/requirements.md) rootdoc=1 ;;   # STATUS.md has the coverage summary
  *) exit 0 ;;
esac
SDD="$(cd "$(dirname "$0")/.." && pwd)/bin/jsdd"
# The requirements file is <docs folder>/requirements.md (docs_dir in specs/jsdd.yml).
req() { (cd "$1" && "$SDD" paths --docs 2>/dev/null || echo docs) | tr -d '\r' | sed 's|$|/requirements.md|'; }
# The checkout that holds the edited file: in a worktree, $CLAUDE_PROJECT_DIR
# is the main checkout, not the worktree. PLAN.md and the requirements file count
# only at the root of that checkout.
dir=$(dirname "$file")
if root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null); then
  if [ -n "$rootdoc" ]; then
    rel="$(git -C "$dir" rev-parse --show-prefix 2>/dev/null)$(basename "$file")"
    case "$rel" in PLAN.md|"$(req "$root")") ;; *) exit 0 ;; esac
  fi
else
  root=$(posix_path "${CLAUDE_PROJECT_DIR:-}")
  [ -n "$root" ] || exit 0
  if [ -n "$rootdoc" ]; then
    case "$file" in "$root/PLAN.md"|"$root/$(req "$root")") ;; *) exit 0 ;; esac
  fi
fi
cd "$root" || exit 0
[ -f specs/constitution.md ] || exit 0   # not set up with jsdd init
"$SDD" status --write >/dev/null 2>&1 || echo "jsdd status --write failed" >&2
# The spec's folder, from the root of the checkout: specs/NNN-slug.
case "$file" in */spec.md) ;; *) exit 0 ;; esac
folder=$(git -C "$dir" rev-parse --show-prefix 2>/dev/null) || folder="${dir#"$root"/}/"
folder=${folder%/}
case "$folder" in
  specs/[0-9][0-9][0-9]-*/*) exit 0 ;;   # a spec.md deeper in a spec folder is not the spec
  specs/[0-9][0-9][0-9]-*) ;;
  *) exit 0 ;;   # a specs/ folder elsewhere in the tree, such as a test fixture
esac
id=${folder#specs/}; id=${id%"${id#???}"}
rc=0; out=$("$SDD" validate "$id" 2>&1) || rc=$?
if [ "$rc" = 1 ]; then
  printf 'jsdd validate %s: the spec just written has invalid frontmatter. Fix it now; the plan and implement skills, jsdd claim, jsdd pr, and jsdd auto run refuse it until then.\n%s\n' "$id" "$(printf '%s' "$out" | tr -d '\r')" >&2
  exit 2
fi
exit 0
