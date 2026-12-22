# 013 · Verify report: A fresh context for each task

**Round:** 3 · **Date:** 2026-12-22 · **Git range:** bf79390..HEAD (18 commits; round 2 looked at 77dad0b..80835ed; round 3 at the record of G5, no code changed)
**Outcome:** converged
**Decision:** none needed
**Planned as:** A2 in plan.md (round 2)

Full suite: pass, 21 of 21 scenarios on 80835ed (`suite-result.txt`). G1 to G4 of round 1 are closed (amendment A1), and G5 of round 2 (amendment A2).

## Acceptance criteria

The evidence is in `tasks.md`.

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | tasks.md, Evidence | none |
| AC-2 | pass | tasks.md, Evidence | none |
| AC-3 | pass | tasks.md, Evidence | none |
| AC-4 | pass | tasks.md, Evidence | none |
| AC-5 | pass | tasks.md, Evidence | none |
| AC-6 | pass | tasks.md, Evidence | none |
| AC-7 | pass | tasks.md, Evidence | none |
| AC-8 | pass | tasks.md, Evidence | none |
| AC-9 | pass | tasks.md, Evidence | none |
| AC-10 | pass | tasks.md, Evidence | none |
| AC-11 | pass | tasks.md, Evidence | none |
| AC-12 | pass | tasks.md, Evidence | none |
| AC-13 | pass | tasks.md, Evidence | none |
| AC-14 | pass | tasks.md, Evidence | none |
| AC-15 | pass | T16: stages3 and stages4 used both attempts, then parked; early1 stopped after one and said why. tasks.md, Evidence | none |
| AC-16 | pass | tasks.md, Evidence | none |
| AC-17 | pass | tasks.md, Evidence | none |
| AC-18 | pass | tasks.md, Evidence | none |
| AC-19 | pass | tasks.md, Evidence | none |
| AC-20 | pass | tasks.md, Evidence | none |
| AC-21 | pass | tasks.md, Evidence | none |
| AC-22 | pass | tasks.md, Evidence | none |
| AC-23 | pass | tasks.md, Evidence | none |
| AC-24 | pass | tasks.md, Evidence | none |
| AC-25 | pass | tasks.md, Evidence | none |
| AC-26 | pass | tasks.md, Evidence | none |
| AC-27 | pass | tasks.md, Evidence | none |
| AC-28 | pass | tasks.md, Evidence | none |
| AC-29 | pass | tasks.md, Evidence | none |
| AC-30 | pass | tasks.md, Evidence | none |
| AC-31 | pass | tasks.md, Evidence | none |
| AC-32 | pass | tasks.md, Evidence | none |
| AC-33 | pass | tasks.md, Evidence | none |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1, R3, R4, R5, R6, R22 | delivered | `bin/jsdd` `resolve_context`, `cmd_context` | none |
| R2 | delivered | `bin/jsdd` `resolve_context`; a number too large is refused by `config_errors` | none |
| R7 | delivered | `bin/jsdd` `config_errors` | none |
| R8 | delivered | `skills/implement/SKILL.md`, step 2 | none |
| R9, R10, R13 | delivered | `skills/implement/SKILL.md`, step 1 | none |
| R11, R12, R14, R18, R28, R29 | delivered | `skills/implement/SKILL.md`, step 2a | none |
| R15, R16, R31 | delivered | `skills/implement/references/sdd-implementer.md` | none |
| R17 | delivered | `skills/implement/SKILL.md`, step 2a item 9 and the stuck rule for runs | none |
| R19 | delivered | `hooks/protect-run-files.sh`, `hooks/pre-ask-park.sh` | none |
| R20 | delivered | `bin/jsdd` `task_routine`, `templates/tasks.md` | none |
| R21, R26, R27 | delivered | `skills/plan/SKILL.md`, `skills/verify/references/sdd-reviewer.md` | none |
| R23, R24, R33, R34 | delivered | `skills/implement/SKILL.md`, steps 1 and 2a | none |
| R25 | delivered | `starters/specs/README.md`, `CHANGELOG.md` | none |
| R30, R32 | delivered | `bin/jsdd` `auto_run`; step 2a item 5 | none |
| R35 | delivered | `hooks/stop-autopilot.sh` | none |

## Unrequested behavior

None.

## Plan drift

None unrecorded. G5 of round 2 is a Deviations row (A2/G5).

## Tickets

## Proposed actions

None.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-22 | gaps found: G1 to G4 | approved (JoDi27, in the session, 2026-12-22) |
| 2 | 2026-12-22 | gaps found: G5 (G1 to G4 closed) | approved: option a (JoDi27, in the session, 2026-12-22) |
| 3 | 2026-12-22 | converged | none needed |
