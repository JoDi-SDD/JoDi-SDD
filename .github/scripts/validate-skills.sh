#!/usr/bin/env bash
# validate-skills: check the skills a release would ship, as other channels get
# them: bundle HEAD into the core tarball, extract it, then run check-skills.sh
# on the repository with --tarball, and the Agent Skills reference validator
# (skills-ref) on each skill in the tarball. CI's lint job runs it.
# Usage: validate-skills.sh   (from the repository root, with skills-ref on PATH)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

"$here/bundle.sh" HEAD "$tmp/core.tar.gz"
mkdir "$tmp/core" && tar -xzf "$tmp/core.tar.gz" -C "$tmp/core"

"$here/check-skills.sh" --tarball "$tmp/core"

command -v skills-ref >/dev/null || { echo "skills-ref is not installed (see the lint job in .github/workflows/ci.yml)" >&2; exit 2; }
bad=0
for d in "$tmp"/core/skills/*/; do
  skills-ref validate "$d" || { echo "skills/$(basename "$d"): fails the Agent Skills validator" >&2; bad=1; }
done
exit $bad
