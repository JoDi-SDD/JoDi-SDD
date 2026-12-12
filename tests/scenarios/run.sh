#!/usr/bin/env bash
# Run the scenario tests: each tests/scenarios/NN-*.sh is a whole workflow
# (migration, a feature's lifecycle, a baseline and its capability document,
# parallel worktrees) driven through jsdd in a throwaway repository.
# Usage: run.sh [filter...] [--skip filter...]
#   No filter runs them all; with filters, the scenarios that match any of them.
#   --skip leaves out the scenarios that match the filters after it.
#   A filter of two digits is a scenario's number (08); any other is part of its
#   name (lifecycle). e.g. run.sh lifecycle, run.sh 08 11, run.sh --skip 08 09
# CI runs it with /bin/bash on macOS (bash 3.2), Linux, and Git Bash on Windows,
# where it splits the scenarios across parallel jobs (.github/workflows/ci.yml).
set -uo pipefail

only=""; skip=""; to=only
for a do
  case $a in
    --skip) to=skip ;;
    *) if [ $to = only ]; then only="$only $a"; else skip="$skip $a"; fi ;;
  esac
done
# matches <name> <filters>: the scenario matches one of the filters.
matches() {
  local f
  for f in $2; do
    case $f in
      [0-9][0-9]) case $1 in "$f"-*) return 0 ;; esac ;;
      *) case $1 in *"$f"*) return 0 ;; esac ;;
    esac
  done
  return 1
}

dir=$(cd "$(dirname "$0")" && pwd)
failed=""
count=0
for f in "$dir"/[0-9][0-9]-*.sh; do
  name=$(basename "$f" .sh)
  [ -z "$only" ] || matches "$name" "$only" || continue
  [ -z "$skip" ] || ! matches "$name" "$skip" || continue
  count=$((count + 1))
  printf '\n== %s\n' "$name"
  start=$SECONDS
  # A scenario passes only when it exits 0 and ran to its last line: bash 3.2,
  # under set -e with an EXIT trap (lib.sh), exits 0 after a syntax error or an
  # unset variable. The marker is written after the scenario's last line;
  # skip (lib.sh) writes it for a scenario that stops early on purpose.
  end=$(mktemp); rm -f "$end"; rc=0
  SCENARIO_END=$end "$BASH" -c '. "$0"; : > "$SCENARIO_END"' "$f" || rc=$?
  if [ "$rc" = 0 ] && [ -f "$end" ]; then
    echo "   ok ($((SECONDS - start))s)"
  else
    [ "$rc" != 0 ] || echo "   (it exited 0 before its last line: a syntax error, an unset variable, or an exit without skip)" >&2
    failed="$failed $name"
  fi
  rm -f "$end"
done
[ "$count" -gt 0 ] || { echo "no scenario matches '${*:-}'" >&2; exit 1; }
if [ -n "$failed" ]; then printf '\nscenarios failed:%s\n' "$failed" >&2; exit 1; fi
printf '\nscenarios: %d ok\n' "$count"
