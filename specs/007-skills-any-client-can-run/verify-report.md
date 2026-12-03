# 007 · Verify report: Skills any client can run

**Round:** 1 · **Date:** 2026-12-03 · **Git range:** origin/main..HEAD (`claude/kit-requests-51-53`, head 6445a6f; 0a59b6b and 6651cb1 are T9's throwaway CI break and its revert)
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-03)
**Planned as:** A1 in plan.md

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | `bash .github/scripts/check-skills.sh` exits 0. Scenario 15, "a helper agent needs its prompt, and the prompt must exist". Every launching step names `references/<helper>.md` with "in a fresh context where available, else …", or points back to a step that does (read by hand). | The checker doesn't enforce the fresh-context fallback (G3) |
| AC-2 | pass | `bash .github/scripts/sync-agents.sh --check` exits 0. Scenario 15, "an agent body that drifted from its prompt fails, naming the agent" | none |
| AC-3 | pass | `bash tests/scenarios/run.sh 13` ok. CI run 47160513567 (lint, head 706e21f) and 47162826270 (head 94ac7da): `skills-ref validate` printed "Valid skill" for all 9 tarball skills | none |
| AC-4 | pass (manual) | T11, checked by JoDi27 on 2026-12-03 | none |
| AC-5 | pass | `check-skills.sh` exits 0 on the repository. Scenario 15 covers `$ARGUMENTS`, AskUserQuestion, WebFetch, `${CLAUDE_`, a hook with no alternative, and a bare `/jsdd:` | A few lines still use a plugin agent's name as the actor, and init keeps "agents you launch". The checker misses both (G1, G2) |
| AC-6 | pass (manual) | T11, checked by JoDi27. Gate mentions per skill are identical before and after (diffed) | none |
| AC-7 | pass | Scenario 15: a client tool name, a missing prompt, and a non-conforming tarball key each exit 1 and name the file. CI run 47161402041 failed on 0a59b6b, naming `skills/status/SKILL.md:13` | Dropping the fresh-context fallback is not caught (G3) |

Full suite: `jsdd suite 007` passed (15 scenarios, 71s, commit 6445a6f, `suite-result.txt`).

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `skills/{verify,auto,baseline,spike}/references/*.md`; launches such as `skills/plan/SKILL.md:56`, `skills/verify/SKILL.md:39` | none |
| R2 | delivered | `.github/scripts/sync-agents.sh`, called by `check-skills.sh` | none |
| R3 | delivered | `.github/scripts/skill-frontmatter.awk`, `bundle.sh`, `check-skills.sh --tarball`, `validate-skills.sh` | none |
| R4 | delivered | `skills/*/SKILL.md` keep their top-level `argument-hint` | none |
| R5 | partial | e.g. `skills/specify/SKILL.md:21`, `skills/auto/SKILL.md:32,42` | Bare agent names as actors: `skills/spike/SKILL.md:22`, `skills/specify/SKILL.md:22`, `skills/plan/SKILL.md:23`, `skills/auto/SKILL.md:16,101,121` (G1); `skills/init/SKILL.md:11` (G2) |
| R6 | delivered | `bin/jsdd` `cmd_starter`; `skills/init/SKILL.md:29`, `skills/plan/SKILL.md:49`, `skills/auto/SKILL.md:91`, `skills/verify/SKILL.md:55` | none |
| R7 | delivered | Same gates and headings, agent frontmatter untouched, T11 | none |
| R8 | partial | `.github/workflows/ci.yml` lint, `check-skills.sh`, `validate-skills.sh` | A launch that drops the fresh-context fallback still passes (G3) |

## Unrequested behavior

- `specs/jsdd.yml` turns on `tickets: system: github` (commit 18a0577, `[meta]`). It's on this branch but outside the spec. The pull request description names it.
- The `CONTRIBUTING.md` Layout table now lists `sdd-product` and `references/`. That settles part of the BACKLOG.md "Next" item "CONTRIBUTING.md 'Layout' is out of date". The missing hooks are still to do.
- `specs/constitution.md` Project specifics still says "13 scenarios"; there are now 15.

## Plan drift

- None. The checker also matches "session-start", which T8 added, and its skill-name match ignores case. Both follow from the plan's rules.

## Tickets

- #51, #52, #53: updated at 17:16Z, after `tickets_read` (16:22Z). The only change is a cross-reference from PR #60. The bodies were never edited (`lastEditedAt` is null), and no comments were added.

## Proposed actions

- **G1** fix the code: write the neutral helper name wherever a step uses a plugin agent's name as the actor ("tell the spike researcher helper", "the product helper's answer"). Keep `sdd-product` and `sdd-reviewer` only inside `auto:` record strings. Extend the checker to flag a backticked helper name outside an `auto:` record and outside "in Claude Code, the `x` agent". · `skills/{spike,specify,plan,auto}/SKILL.md`, `.github/scripts/check-skills.sh`, `tests/scenarios/15-skills.sh` · check: `bash tests/scenarios/run.sh 15` → AC-5 (R5). Approved (JoDi27)
- **G2** fix the code: `skills/init/SKILL.md:11` "give the folder to the agents you launch" → "the helpers you start". · check: `bash .github/scripts/check-skills.sh skills/init` → AC-5 (R5). Approved (JoDi27)
- **G3** The checker doesn't catch a launch step that loses R1's fresh-context fallback. Options:
  - (a) fix the code: fail a line that names `references/<helper>.md` unless it also has "fresh context", "the same way", or "as step"; add a breaking case to scenario 15. · check: `bash tests/scenarios/run.sh 15` → AC-7 (R8, R1) **(recommended:** R8 names R1 in full, and the fix is a few lines**)**
  - (b) record a Deviation: R8 checks only that the prompt is named, and the reviewer reads the fallback wording.
  - Chosen: a (JoDi27)
- **G4** move to BACKLOG.md: update the "CONTRIBUTING.md Layout" item to only the missing hooks, and fix "13 scenarios" in the constitution's Project specifics in a `[meta]` commit. Approved (JoDi27)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-03 | gaps found | approved (JoDi27, 2026-12-03) |
