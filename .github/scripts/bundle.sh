#!/usr/bin/env bash
# bundle: write the kit's core tarball for a release: skills/, bin/jsdd,
# templates/, starters/, and LICENSE at the top level, as they are at <ref>.
# Usage: bundle.sh <ref> <out.tar.gz>   (from the repository root)
# git archive makes it from a commit alone (file times are the commit's), so
# the same ref gives the same bytes. Its layout is part of the contract
# (docs/machine-output.md, "The core tarball").
set -euo pipefail

ref=$1 out=$2
paths="skills bin/jsdd templates starters LICENSE"
here=$(cd "$(dirname "$0")" && pwd)

# Each skills/*/SKILL.md gets frontmatter the Agent Skills format accepts
# (skill-frontmatter.awk). The rewritten files go into a commit of their own,
# built from the ref alone (its tree, its subject, its names and dates, no
# parent, never signed), so the archive stays a function of the ref: the same
# ref gives the same bytes. The commit ID the archive embeds is that commit's.
idx=$(mktemp); trap 'rm -f "$idx"' EXIT
export GIT_INDEX_FILE=$idx
git read-tree "$ref"
for f in $(git ls-tree -r --name-only "$ref" -- skills | grep '^skills/[^/]*/SKILL\.md$'); do
  blob=$(git show "$ref:$f" | awk -f "$here/skill-frontmatter.awk" | git hash-object -w --stdin)
  git update-index --cacheinfo "100644,$blob,$f"
done
tree=$(git write-tree)
unset GIT_INDEX_FILE
fmt() { git log -1 --format="$1" "$ref"; }
commit=$(GIT_AUTHOR_NAME=$(fmt %an) GIT_AUTHOR_EMAIL=$(fmt %ae) GIT_AUTHOR_DATE=$(fmt %aI) \
  GIT_COMMITTER_NAME=$(fmt %cn) GIT_COMMITTER_EMAIL=$(fmt %ce) GIT_COMMITTER_DATE=$(fmt %cI) \
  git commit-tree --no-gpg-sign -m "$(fmt %s)" "$tree")

# shellcheck disable=SC2086  # paths is a word list
git archive --format=tar "$commit" -- $paths | gzip -n -9 >"$out"
