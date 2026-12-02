#!/usr/bin/env bash
# bundle: write the kit's core tarball for a release: skills/, bin/jsdd,
# templates/, starters/, and LICENSE at the top level, as they are at <ref>.
# Usage: bundle.sh <ref> <out.tar.gz>   (from the repository root)
# git archive makes it from the commit alone (file times are the commit's), so
# the same ref gives the same bytes. Its layout is part of the contract
# (docs/machine-output.md, "The core tarball").
set -euo pipefail

ref=$1 out=$2
paths="skills bin/jsdd templates starters LICENSE"
# shellcheck disable=SC2086  # paths is a word list
git archive --format=tar "$ref" -- $paths | gzip -n -9 >"$out"
