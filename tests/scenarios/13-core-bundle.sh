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

step "the copy's skills carry their argument hint under metadata, and nothing else changes"
# hint <file> <regex for the line>: the hint's value, without its double quotes.
hint() { awk -v re="$2" '$0 ~ re { sub(/^[^:]*: */, ""); sub(/^"/, ""); sub(/"$/, ""); print; exit }' "$1"; }
mkdir "$TMP/plain"
(cd "$KIT" && git archive "$ref" -- skills) | (cd "$TMP/plain" && tar -xf -)
n=0
for f in "$TMP"/plain/skills/*/SKILL.md; do
  name=$(basename "$(dirname "$f")") t="$TMP/core/skills/$name/SKILL.md"
  ! grep -q '^argument-hint:' "$t" || fail "$name: the copy still has a top-level argument-hint"
  wanthint=$(hint "$f" '^argument-hint:')
  [ -n "$wanthint" ] || continue
  n=$((n + 1))
  grep -q '^metadata:$' "$t" || fail "$name: the copy has no metadata block"
  grep -q '^  argument-hint: ".*"$' "$t" || fail "$name: the copy's hint is not double-quoted: $(grep argument-hint "$t")"
  [ "$(hint "$t" '^  argument-hint:')" = "$wanthint" ] || fail "$name: the copy's hint is '$(hint "$t" '^  argument-hint:')', want '$wanthint'"
  [ "$(grep -c '^metadata:' "$t")" = 1 ] || fail "$name: more than one metadata key"
  grep -v '^argument-hint:' "$f" >"$TMP/a"; grep -v -e '^metadata:$' -e '^  argument-hint:' "$t" >"$TMP/b"
  cmp -s "$TMP/a" "$TMP/b" || fail "$name: the copy changed more than the hint: $(diff "$TMP/a" "$TMP/b")"
done
[ "$n" -ge 9 ] || fail "only $n skills have a hint to check"
grep -q '^  argument-hint: "\[<spec ID> | setup' "$TMP/core/skills/auto/SKILL.md" || fail "the auto skill's quoted hint changed: $(grep argument-hint "$TMP/core/skills/auto/SKILL.md")"
rm -rf "$TMP/plain/skills"
(cd "$KIT" && git archive "$ref" -- bin/jsdd templates starters LICENSE) | (cd "$TMP/plain" && tar -xf -)
for d in bin templates starters LICENSE; do
  diff -r "$TMP/plain/$d" "$TMP/core/$d" >/dev/null || fail "$d differs from the ref in the copy"
done

step "a bundle is the same when the machine signs commits"
(cd "$KIT" && GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=commit.gpgSign GIT_CONFIG_VALUE_0=true .github/scripts/bundle.sh "$ref" "$TMP/signed.tar.gz")
cmp -s "$TMP/core.tar.gz" "$TMP/signed.tar.gz" || fail "a bundle with commit.gpgSign=true differs"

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

step "starters print by name, with their paths pointed at the project's docs folder"
has "$(core starter requirements)" "docs/product/" || fail "jsdd starter did not point the starter at docs/product: $(core starter requirements | head -5)"
core starter backlog | cmp -s - "$TMP/core/starters/BACKLOG.md" || has "$(core starter backlog)" "docs/product/" || fail "jsdd starter backlog is not starters/BACKLOG.md"
cd "$TMP"
core starter constitution | cmp -s - "$TMP/core/starters/specs/constitution.md" || fail "outside a project, jsdd starter constitution is not starters/specs/constitution.md"
core starter readme | cmp -s - "$TMP/core/starters/specs/README.md" || fail "jsdd starter readme is not starters/specs/README.md"
expect "starters: backlog, constitution, decisions, intent, plan, readme, requirements" core starter no-such
refuses core starter no-such
refuses core starter ../LICENSE
refuses core starter
