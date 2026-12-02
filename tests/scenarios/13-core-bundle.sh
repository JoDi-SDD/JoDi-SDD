#!/usr/bin/env bash
# The core tarball: a release ships skills/, bin/jsdd, templates/, and starters/
# on their own, for dependents that bundle the kit without the plugin. That copy
# reports its version, prints templates, and sets up and runs a project.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"

# The kit as it is now, uncommitted changes to tracked files included
# (git stash create writes a commit and leaves the stash list alone).
ref=$(git -C "$KIT" stash create 2>/dev/null || true); ref=${ref:-HEAD}
want=$(jq -r .version "$KIT/.claude-plugin/plugin.json" | tr -d '\r')

step "bundle.sh writes the core folders, and only them, at the top level"
(cd "$KIT" && .github/scripts/bundle.sh "$ref" "$TMP/core.tar.gz")
tops=$(tar -tzf "$TMP/core.tar.gz" | cut -d/ -f1 | LC_ALL=C sort -u | paste -sd ' ' -)
[ "$tops" = "LICENSE bin skills starters templates" ] || fail "the tarball's top level is: $tops"
[ "$(tar -tzf "$TMP/core.tar.gz" | grep '^bin/.' | paste -sd ' ' -)" = bin/jsdd ] || fail "bin/ holds more than jsdd"
(cd "$KIT" && .github/scripts/bundle.sh "$ref" "$TMP/again.tar.gz")
cmp -s "$TMP/core.tar.gz" "$TMP/again.tar.gz" || fail "two bundles of one commit differ"

mkdir "$TMP/core"
(cd "$TMP/core" && tar -xzf "$TMP/core.tar.gz")
core() { bash "$TMP/core/bin/jsdd" "$@"; }

step "the copy reports the release's version, outside any project"
cd "$TMP"
[ "$(core version)" = "$want" ] || fail "jsdd version printed $(core version), want $want"
out=$(core version --json)
[ "$(printf '%s' "$out" | jq -r '.schema + " " + .data.version + " " + .jsdd' | tr -d '\r')" = "jsdd.version/1 $want $want" ] \
  || fail "jsdd version --json: $out"

step "the copy prints templates by name"
core template spec | cmp -s - "$TMP/core/templates/spec.md" || fail "jsdd template spec is not templates/spec.md"
core template verify-report.md | cmp -s - "$TMP/core/templates/verify-report.md" || fail "a name with .md is not accepted"
expect "templates: baseline, capability" core template no-such
refuses core template no-such
refuses core template ../LICENSE
refuses core template

step "the copy sets up a project and creates a spec"
project
core init >/dev/null
spec=$(core new feature "From the bundle")
[ -f "$spec" ] || fail "jsdd new did not create $spec"
[ "$(core status --json | jq -r '.jsdd + " " + (.data.specs | length | tostring)' | tr -d '\r')" = "$want 1" ] \
  || fail "status --json from the copy: $(core status --json)"

step "templates follow the project's docs folder"
git add -A && git commit -qm "[meta] Set up"
core move-docs docs/product >/dev/null
has "$(core template capability)" "docs/product/requirements.md" || fail "jsdd template did not point the template at docs/product: $(core template capability)"
