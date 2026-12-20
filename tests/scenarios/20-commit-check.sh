#!/usr/bin/env bash
# The commit check: jsdd validate --staged checks the staged version of each
# spec a commit adds or changes, jsdd init --commit-check installs a git hook
# that runs it, and the docs carry a CI example that checks every spec.
# shellcheck source=tests/scenarios/lib.sh
. "$(dirname "$0")/lib.sh"
project
jsdd init >/dev/null
# mkspec <ID> <slug>: a spec with valid frontmatter, written by hand.
mkspec() {
  mkdir -p "specs/$1-$2"
  printf '%s\n' '---' "id: $1" "title: \"Spec $2\"" 'type: feature' 'status: draft' 'phase:' 'depends_on: []' \
    'refs: []' 'updated: 2026-12-20' '---' '' "# $1 · Spec $2" '' '## Changelog' '' >"specs/$1-$2/spec.md"
}
# jq.exe prints CRLF on Windows; values read with jq -r must compare equal.
case $OSTYPE in msys*|cygwin*) jq() { command jq "$@" | tr -d '\r'; } ;; esac
# run <command...>: its output (stdout and stderr) into $out, its exit code into $rc.
run() { rc=0; out=$("$@" 2>&1) || rc=$?; }
# commits: how many commits the branch has.
commits() { git rev-list --count HEAD; }
mkspec 001 notes; mkspec 002 tags
s1=specs/001-notes/spec.md; s2=specs/002-tags/spec.md
git add -A && git commit -qm "[meta] Specs"

step "validate --staged prints nothing and exits 0 when no spec.md is staged, also while another spec is invalid"
run jsdd validate --staged
[ $rc = 0 ] && [ -z "$out" ] || fail "nothing staged ($rc): $out"
frontmatter "$s2" status banana
git add "$s2" && git commit -qm "[meta] A bad spec"
echo code >app.txt; echo notes >specs/001-notes/plan.md; git add app.txt specs/001-notes/plan.md
run jsdd validate --staged
[ $rc = 0 ] && [ -z "$out" ] || fail "a code file and a plan.md staged, an invalid spec committed ($rc): $out"
git commit -qm "[meta] Code"

step "it checks the staged version, not the one on disk"
frontmatter "$s1" status banana; git add "$s1"; frontmatter "$s1" status draft
run jsdd validate --staged
[ $rc = 1 ] || fail "staged bad, disk fixed: expected exit 1, got $rc: $out"
has "$out" "$s1: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)" || fail "no problem line: $out"
has "$out" "1 of 1 specs invalid" || fail "no summary, or another spec was checked: $out"
! has "$out" "$s2" || fail "it checked a spec that is not in the commit: $out"
git add "$s1"; frontmatter "$s1" status banana
run jsdd validate --staged
[ $rc = 0 ] && [ -z "$out" ] || fail "staged as committed, disk bad: expected silence and exit 0, got $rc: $out"
frontmatter "$s1" status draft
edit "$s1" 's|^title:.*|title: "Notes, again"|'; git add "$s1"; frontmatter "$s1" status banana
run jsdd validate --staged
[ $rc = 0 ] && [ "$out" = "1 spec valid" ] || fail "staged valid, disk bad: expected '1 spec valid', got $rc: $out"
git checkout -q -- "$s1"; git commit -qm "[meta] Notes"

step "a depends_on counts the specs being committed, not the ones only on disk"
mkspec 003 search; mkspec 004 share
frontmatter specs/003-search/spec.md depends_on '["004"]'
git add specs/003-search
run jsdd validate --staged
[ $rc = 1 ] && has "$out" "depends_on '004' is not allowed" || fail "a dependency that is only on disk passed ($rc): $out"
git add specs/004-share
run jsdd validate --staged
[ $rc = 0 ] && [ "$out" = "2 specs valid" ] || fail "a dependency staged in the same commit failed ($rc): $out"
git commit -qm "[meta] Search and share"

step "validate --staged --json prints a jsdd.validate/1 document, with no specs when none is staged"
run jsdd validate --staged --json
[ $rc = 0 ] || fail "--json with nothing staged ($rc): $out"
[ "$(printf '%s' "$out" | jq -r '[.schema, .data.checked, (.data.specs | length), .data.valid] | join(" ")')" = "jsdd.validate/1 0 0 true" ] || fail "the empty document is: $out"
frontmatter "$s1" status banana; git add "$s1"
rc=0; out=$(jsdd validate --staged --json 2>/dev/null) || rc=$?
[ $rc = 1 ] || fail "--json with a bad staged spec: expected exit 1, got $rc"
[ "$(printf '%s' "$out" | jq -r '[.data.checked, .data.invalid, .data.specs[0].id, .data.specs[0].problems[0].key, .data.specs[0].problems[0].value] | join(" ")')" = "1 1 001 status banana" ] || fail "the document is: $out"
git reset -q HEAD -- "$s1"; git checkout -q -- "$s1"

step "wrong usage and a folder that is no git repository exit 2, never 1"
run jsdd validate --staged 001
[ $rc = 2 ] || fail "--staged with an ID: expected exit 2, got $rc: $out"
mkdir -p "$TMP/plain/specs"
rc=0; out=$(cd "$TMP/plain" && SDD_ROOT=$TMP/plain jsdd validate --staged 2>&1) || rc=$?
[ $rc = 2 ] && has "$out" "needs a git repository" || fail "outside git: expected exit 2, got $rc: $out"

step "in a checkout with no specs/ folder it prints nothing and exits 0"
git checkout -q --orphan pages; git rm -rqf . ; echo page >index.html; git add index.html
[ ! -d specs ] || fail "the pages branch still has specs/"
run jsdd validate --staged
[ $rc = 0 ] && [ -z "$out" ] || fail "no specs/ folder ($rc): $out"
refuses jsdd validate
git commit -qm "[meta] Pages"; git checkout -q main

# --- the hook that init --commit-check installs ------------------------------
# repo <name>: a new git repository in $TMP/<name>, cd'd into, not set up for the kit.
repo() {
  mkdir "$TMP/$1"; cd "$TMP/$1"
  git init -q -b main 2>/dev/null || { git init -q && git checkout -q -b main; }
  git config user.name scenario; git config user.email scenario@example.com
}
# sum <file...>: what the files hold, to tell whether a command changed them.
sum() { cksum "$@" 2>/dev/null || true; }
# no_jsdd <command...>: run the command with no jsdd on the PATH.
no_jsdd() {
  local d clean="" IFS=:
  for d in $PATH; do [ -x "$d/jsdd" ] || clean="$clean${clean:+:}$d"; done
  PATH=$clean "$@"
}
hook=.git/hooks/pre-commit
cd "$PROJ"

step "init without --commit-check installs no hook"
[ ! -e $hook ] || fail "jsdd init installed a hook nobody asked for"
run jsdd init
[ $rc = 0 ] && [ ! -e $hook ] || fail "jsdd init added a hook ($rc): $out"
! has "$out" "Commit check:" || fail "init without the option has a Commit check section: $out"

step "the dry run says it would install the hook, and changes nothing"
run jsdd init --commit-check --dry-run
[ $rc = 0 ] && has "$out" "Commit check:" && has "$out" "install " || fail "dry run ($rc): $out"
[ ! -e $hook ] || fail "the dry run wrote the hook"

step "init --commit-check installs the hook, and keeps it on a second run"
run jsdd init --commit-check
[ $rc = 0 ] && has "$out" "install " && has "$out" "pre-commit" || fail "install ($rc): $out"
[ -x $hook ] || fail "the hook is missing or not executable"
[ "$(sed -n 2p $hook)" = "# jsdd commit check 1" ] || fail "the hook has no marker on its second line"
grep -q 'validate --staged' $hook || fail "the hook does not run jsdd validate --staged"
before=$(sum $hook)
run jsdd init --commit-check
[ $rc = 0 ] && has "$out" "keep " || fail "second run ($rc): $out"
[ "$(sum $hook)" = "$before" ] || fail "the second run changed the hook"
run jsdd init --commit-check --dry-run
[ $rc = 0 ] && has "$out" "keep " || fail "dry run on the kit's hook ($rc): $out"

step "the kit's hook with other text is updated; init without the option leaves it alone"
printf '%s\n' '#!/bin/sh' '# jsdd commit check 0' 'exit 0' >$hook
before=$(sum $hook)
run jsdd init
[ "$(sum $hook)" = "$before" ] || fail "init without the option changed the kit's hook"
run jsdd init --commit-check
[ $rc = 0 ] && has "$out" "update " || fail "update ($rc): $out"
grep -q 'validate --staged' $hook || fail "the hook was not replaced by the current one"

step "over a hook the kit did not write, init --commit-check changes nothing, exits 1, and prints the line to add"
repo own
printf '%s\n' '#!/bin/sh' 'exit 0' >$hook; chmod +x $hook
before=$(sum $hook)
run jsdd init --commit-check
[ $rc = 1 ] || fail "a foreign hook: expected exit 1, got $rc: $out"
has "$out" "is not the kit's hook" && has "$out" "Nothing changed" || fail "no reason: $out"
has "$out" "validate --staged" || fail "no line to add: $out"
[ "$(sum $hook)" = "$before" ] || fail "the foreign hook was changed"
[ ! -e specs ] || fail "a refused init still set the project up"
byhand=$(printf '%s\n' "$out" | awk '/add this line/ { getline; sub(/^ +/, ""); print; exit }')
run jsdd init --commit-check --dry-run
[ $rc = 0 ] && has "$out" "refuse " && has "$out" "validate --staged" || fail "dry run on a foreign hook ($rc): $out"
[ "$(sum $hook)" = "$before" ] && [ ! -e specs ] || fail "the dry run changed something"
run jsdd init
[ $rc = 0 ] && [ "$(sum $hook)" = "$before" ] || fail "init without the option touched the foreign hook ($rc)"

step "the line init printed, in the clone's own hook, stops a bad commit with no jsdd on the PATH"
[ -n "$byhand" ] || fail "no line to add was printed"
printf '%s\n' '#!/bin/sh' "$byhand" >$hook
mkspec 001 notes; git add -A; git commit -qm "[meta] Start" >/dev/null
frontmatter specs/001-notes/spec.md status banana; git add -A
n=$(commits)
run no_jsdd git commit -qm "[001] Bad"
[ $rc != 0 ] && [ "$(commits)" = "$n" ] || fail "the clone's own hook let a bad spec through ($rc): $out"
has "$out" "specs/001-notes/spec.md: status 'banana' is not allowed" || fail "no problem line from the clone's own hook: $out"

step "with core.hooksPath set, or outside a git repository, it changes nothing and exits 1"
repo managed
git config core.hooksPath .husky
run jsdd init --commit-check
[ $rc = 1 ] && has "$out" "core.hooksPath" && has "$out" ".husky" && has "$out" "validate --staged" || fail "core.hooksPath ($rc): $out"
[ ! -e $hook ] && [ ! -e .husky ] && [ ! -e specs ] || fail "it wrote something while core.hooksPath is set"
mkdir "$TMP/nogit"; cd "$TMP/nogit"
run jsdd init --commit-check
[ $rc = 1 ] && has "$out" "not a git repository" || fail "outside git ($rc): $out"
[ -z "$(ls -A)" ] || fail "it wrote something outside a git repository: $(ls -A)"
cd "$PROJ"

# --- commits with the kit's hook installed ------------------------------------
git add -A; git commit -q --no-verify -m "[meta] Set up" --allow-empty

step "with the hook, a commit that stages a bad spec is stopped, with the problem and what is allowed"
frontmatter "$s1" status banana; git add "$s1"
n=$(commits)
run no_jsdd git commit -qm "[001] Bad"
[ $rc != 0 ] && [ "$(commits)" = "$n" ] || fail "the hook let a bad spec through ($rc): $out"
has "$out" "$s1: status 'banana' is not allowed (draft, approved, planned, in-progress, done, blocked, dropped)" || fail "no problem line: $out"
has "$out" "commit stopped" || fail "no hint after the problems: $out"

step "the hook checks what is being committed: a fix left unstaged does not pass, a mistake left unstaged does not block"
frontmatter "$s1" status draft
run git commit -qm "[001] Bad, fixed on disk only"
[ $rc != 0 ] && [ "$(commits)" = "$n" ] || fail "a fix that is only on disk passed the hook ($rc): $out"
edit "$s1" 's|^title:.*|title: "Notes, once more"|'; git add "$s1"; frontmatter "$s1" status banana
run git commit -qm "[001] Title"
[ $rc = 0 ] && [ "$(commits)" = $((n + 1)) ] || fail "a mistake that is only on disk blocked the commit ($rc): $out"
[ -z "$out" ] || fail "the hook printed something on a good commit: $out"
n=$(commits)
run git commit -qam "[001] Bad, with -a"
[ $rc != 0 ] && [ "$(commits)" = "$n" ] && has "$out" "status 'banana'" || fail "git commit -a with a bad spec was not stopped ($rc): $out"
git checkout -q -- "$s1"

step "a commit with no spec.md goes through in silence while another spec is invalid, and so does one of a valid spec"
run jsdd validate 002
[ $rc = 1 ] || fail "spec 002 should still be invalid in the repository"
echo more >>app.txt; git add app.txt
run git commit -qm "[meta] Code only"
[ $rc = 0 ] && [ -z "$out" ] || fail "a code-only commit ($rc): $out"
edit "$s1" 's|^title:.*|title: "Notes"|'; git add "$s1"
run git commit -qm "[001] A valid spec"
[ $rc = 0 ] && [ -z "$out" ] || fail "a commit of a valid spec while another is invalid ($rc): $out"

step "on a branch with no specs/ folder, the hook lets a commit through in silence"
git checkout -q pages
echo more >>index.html; git add index.html
run git commit -qm "[meta] Page"
[ $rc = 0 ] && [ -z "$out" ] || fail "a commit on a branch with no specs/ ($rc): $out"
git checkout -q main

step "when jsdd cannot be run, the commit goes through with a warning"
mkdir "$TMP/kit2"; cp -R "$KIT/bin" "$KIT/starters" "$KIT/templates" "$TMP/kit2/"
repo away
bash "$TMP/kit2/bin/jsdd" init --commit-check >/dev/null
grep -q "$TMP/kit2/bin/jsdd" $hook || fail "the hook does not record the jsdd that installed it"
rm -rf "$TMP/kit2"
mkspec 001 notes; frontmatter specs/001-notes/spec.md status banana; git add -A
run no_jsdd git commit -qm "[001] Not checked"
[ $rc = 0 ] && [ "$(commits)" = 1 ] || fail "the commit was stopped though jsdd cannot run ($rc): $out"
has "$out" "were not checked" && has "$out" "jsdd init --commit-check" || fail "no warning: $out"
cd "$PROJ"

step "the init skill asks whether to install the commit check, and passes the option only on a yes"
f="$KIT/skills/init/SKILL.md"
c=$(grep -n '^\- \*\*Commit check\.\*\*' "$f" | cut -d: -f1)
s1n=$(grep -n '^## 1\. Check' "$f" | cut -d: -f1); s2n=$(grep -n '^## 2\. Run' "$f" | cut -d: -f1); s3n=$(grep -n '^## 3\. Report' "$f" | cut -d: -f1)
[ -n "$c" ] && [ "$c" -gt "$s1n" ] && [ "$c" -lt "$s2n" ] || fail "the init skill's step 1 does not ask about the commit check"
sed -n "${c}p" "$f" | grep -q 'ask as a multiple-choice question' || fail "the init skill does not ask whether to install the commit check"
sed -n "${c}p" "$f" | grep -q 'On `refuse`.*leave the option out' || fail "the init skill does not leave the option out on a refusal"
sed -n "${s1n},${s2n}p" "$f" | grep -q 'jsdd init --dry-run --commit-check' || fail "the init skill's dry run does not ask for the commit check's section"
sed -n "${s2n},${s3n}p" "$f" | grep -q -- '`--commit-check` if the user said yes' || fail "the init skill's step 2 does not pass --commit-check only on a yes"
out=$(bash "$KIT/.github/scripts/check-skills.sh" skills/init 2>&1) || fail "check-skills fails on the init skill: $out"

step "the docs carry a CI example: a GitHub Actions job, and the plain steps for any CI"
d="$KIT/docs/checking-specs.md"
[ -f "$d" ] || fail "docs/checking-specs.md is missing"
grep -q '^## In CI: the plain steps' "$d" || fail "the page has no plain steps"
grep -q '^## In CI: a GitHub Actions job' "$d" || fail "the page has no GitHub Actions job"
grep -q '^/tmp/jsdd-core/bin/jsdd validate$' "$d" || fail "the plain steps do not run bin/jsdd validate"
grep -q 'jsdd-core/bin/jsdd" validate' "$d" || fail "the GitHub Actions job does not run bin/jsdd validate"
grep -q 'sha256sum -c' "$d" || fail "the example does not check the tarball's digest"
grep -q 'docs/checking-specs.md' "$KIT/README.md" || fail "the README does not link the page"

step "the plain steps' command, run from a copy of the kit's core, fails on an invalid spec and passes once it is fixed"
ref=$(git -C "$KIT" stash create 2>/dev/null || true); ref=${ref:-HEAD}
(cd "$KIT" && .github/scripts/bundle.sh "$ref" "$TMP/core.tar.gz")
mkdir "$TMP/core"; (cd "$TMP/core" && tar -xzf "$TMP/core.tar.gz")
rc=0; out=$(no_jsdd bash "$TMP/core/bin/jsdd" validate 2>&1) || rc=$?
[ $rc = 1 ] || fail "the core's jsdd validate: expected exit 1 on an invalid spec, got $rc: $out"
has "$out" "$s2: status 'banana' is not allowed" && has "$out" "1 of 4 specs invalid" || fail "the core's jsdd validate did not list the problem: $out"
frontmatter "$s2" status draft
rc=0; out=$(no_jsdd bash "$TMP/core/bin/jsdd" validate 2>&1) || rc=$?
[ $rc = 0 ] && [ "$out" = "4 specs valid" ] || fail "the core's jsdd validate after the fix ($rc): $out"

step "the workflow guide describes the commit check, and points to the CI example"
g="$KIT/starters/specs/README.md"
a=$(grep -n '^### Checking specs outside an agent' "$g" | cut -d: -f1); b=$(grep -n '^## Commands' "$g" | cut -d: -f1)
[ -n "$a" ] && [ "$a" -lt "$b" ] || fail "the workflow guide has no section on checking specs outside an agent"
sec=$(sed -n "${a},${b}p" "$g")
for want in 'jsdd init --commit-check' 'each clone installs its own' 'the specs a commit adds or changes' 'staged version' \
  'goes through with a warning' 'delete `.git/hooks/pre-commit`' 'jsdd validate --staged' 'docs/checking-specs.md'; do
  has "$sec" "$want" || fail "the workflow guide's section does not say: $want"
done
# The kit's own copy of the guide is the starter, as jsdd init writes it there. A
# checkout on Windows may hold either with CRLF line endings: compare without them.
out=$(cd "$KIT" && jsdd starter readme | tr -d '\r')
[ "$out" = "$(tr -d '\r' <"$KIT/specs/README.md")" ] || fail "the kit's specs/README.md is not its starter: run jsdd init in the kit"

step "a pre-commit that is a symbolic link is not the kit's hook, whatever it points at"
repo linked
ln -s "$TMP/nowhere/pre-commit" $hook 2>/dev/null || true
if [ -L $hook ]; then
  run jsdd init --commit-check
  [ $rc = 1 ] && has "$out" "is a symbolic link, not the kit's hook" && has "$out" "validate --staged" || fail "a dangling link ($rc): $out"
  [ -L $hook ] && [ ! -e specs ] || fail "init wrote something over a dangling link"
  run jsdd init --commit-check --dry-run
  [ $rc = 0 ] && has "$out" "refuse " || fail "dry run on a dangling link ($rc): $out"
  # A link to a copy of the kit's own hook: the marker is there, and the kit still leaves it alone.
  rm $hook; cp "$PROJ/$hook" "$TMP/kit-hook"; echo "# edited" >>"$TMP/kit-hook"
  ln -s "$TMP/kit-hook" $hook
  before=$(sum "$TMP/kit-hook")
  run jsdd init --commit-check
  [ $rc = 1 ] && has "$out" "is a symbolic link, not the kit's hook" || fail "a link to the kit's hook ($rc): $out"
  [ -L $hook ] && [ "$(sum "$TMP/kit-hook")" = "$before" ] && [ ! -e specs ] || fail "init wrote through a link"
else
  echo "    (not run: ln -s makes no link here)"
fi
cd "$PROJ"

step "the init skill keeps the option only while the check is installed and current, and each CI example pins its download and checks the digest"
f="$KIT/skills/init/SKILL.md"
c=$(grep -n '^\- \*\*Commit check\.\*\*' "$f" | cut -d: -f1)
sed -n "${c}p" "$f" | grep -q 'On `keep`, it is installed and current: do not ask, and keep the option in step 2' || fail "the init skill does not keep the option, without asking, on keep"
sed -n "${c}p" "$f" | grep -q 'On `refuse`, show the reason and the line to add by hand, do not ask' || fail "the init skill does not show the reason and the line on a refusal"
grep -q -- '`--commit-check` if the user said yes to the commit check, or the dry run said `keep`)' "$f" || fail "the init skill's step 2 passes the option in a case other than a yes or keep"
! grep -q 'or it is already installed' "$f" || fail "the init skill's step 2 still passes the option whenever the check is installed"
out=$(bash "$KIT/.github/scripts/check-skills.sh" skills/init 2>&1) || fail "check-skills fails on the init skill: $out"
d="$KIT/docs/checking-specs.md"
plain=$(sed -n '/^## In CI: the plain steps/,/^## In CI: a GitHub Actions job/p' "$d")
job=$(sed -n '/^## In CI: a GitHub Actions job/,$p' "$d")
has "$plain" 'releases/download/$JSDD_VERSION/jsdd-core-$JSDD_VERSION.tar.gz' || fail "the plain steps do not download the pinned release"
has "$plain" 'sha256sum -c' || fail "the plain steps do not check the digest"
has "$job" 'gh release download "$JSDD_VERSION"' || fail "the job does not download the pinned release"
has "$job" 'sha256sum -c' || fail "the job does not check the digest"
