# 007 · Verify report: Skills any client can run

**Round:** 2 · **Date:** 2026-12-03 · **Git range:** origin/main..HEAD (`claude/kit-requests-51-53`, head e6a2eec; 0a59b6b and 6651cb1 are T9's throwaway CI break and its revert)
**Outcome:** converged
**Decision:** none needed
**Planned as:** A1 in plan.md

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | `check-skills.sh` exits 0: every launch names `references/<helper>.md` with the fresh-context fallback or points to a step that gives it. Scenario 15: a missing prompt fails, and a launch without the fallback fails (T12) | none |
| AC-2 | pass | `sync-agents.sh --check` exits 0. Scenario 15: a drifted agent body fails | none |
| AC-3 | pass | `bash tests/scenarios/run.sh 13` ok. CI lint runs 47160513567 and 47162826270: "Valid skill" for all 9 tarball skills. A1 touched no frontmatter | none |
| AC-4 | pass (manual) | T11, JoDi27, 2026-12-03 | none |
| AC-5 | pass | `check-skills.sh` exits 0. Scenario 15: client-only names, a bare `/jsdd:`, a backticked helper as the actor (also beside a proper alternative), and "agents you launch" each fail | none |
| AC-6 | pass (manual) | T11, JoDi27. Gates identical before and after; A1 reworded text only | none |
| AC-7 | pass | Scenario 15 covers every kind of break, the fallback included. CI run 47161402041 failed on a throwaway break, naming `skills/status/SKILL.md:13` | none |

Full suite: `jsdd suite 007` passed (15 scenarios, commit e6a2eec, `suite-result.txt`).

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `skills/{verify,auto,baseline,spike}/references/*.md`; launches such as `skills/plan/SKILL.md:22`, `skills/auto/SKILL.md:16` | none |
| R2 | delivered | `.github/scripts/sync-agents.sh`, called by `check-skills.sh` | none |
| R3 | delivered | `.github/scripts/skill-frontmatter.awk`, `bundle.sh`, `validate-skills.sh` | none |
| R4 | delivered | `skills/*/SKILL.md` keep their top-level `argument-hint` | none |
| R5 | delivered | Actors say "the reviewer helper" or "the product helper"; agent names only as "in Claude Code, the `x` agent" | none |
| R6 | delivered | `bin/jsdd` `cmd_starter`; `jsdd template` and `jsdd starter` in the skills | none |
| R7 | delivered | Same steps, gates, record strings, and agents; T11 | none |
| R8 | delivered | `.github/scripts/check-skills.sh`, the CI `lint` job | none |

Round 1's gaps G1 to G4 are closed by A1 (T12 to T14). None repeats.

## Unrequested behavior

- `specs/jsdd.yml` turns on `tickets: system: github` (commit 18a0577, `[meta]`). It's on this branch but outside the spec. The pull request description names it.

## Plan drift

- None.

## Tickets

- #51, #52, #53: updated after `tickets_read` only by the cross-reference from PR #60. Their bodies were never edited, and no comments were added.

## Proposed actions

None. Two notes, left as they are because neither is a gap: `skills/spike/SKILL.md:50` starts the spike researcher again without "as in step 2", inside the skill that owns it; `skills/plan/SKILL.md:23` relies on the launch in the bullet before it.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-03 | gaps found | approved (JoDi27, 2026-12-03) |
| 2 | 2026-12-03 | converged | none needed |
