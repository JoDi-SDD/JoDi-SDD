# 015 · Verify report: A light track for small changes

**Round:** 1 · **Date:** 2026-12-28 · **Git range:** 764b696..0550f67
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-28)
**Planned as:** A1 in plan.md

The full suite: the full suite passed on 0550f67 (`bash tests/scenarios/run.sh`, 355s).

## Acceptance criteria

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
| AC-9 | pass | tasks.md, Evidence | see G1 |
| AC-10 | pass | tasks.md, Evidence | none |
| AC-11 | pass | tasks.md, Evidence | none |
| AC-12 | pass | tasks.md, Evidence | none |
| AC-13 | pass | tasks.md, Evidence | none |
| AC-14 | pass | tasks.md, Evidence | see G2 |
| AC-15 | pass | tasks.md, Evidence | none |
| AC-16 | pass | tasks.md, Evidence | none |
| AC-17 | pass | tasks.md, Evidence | see G3 |
| AC-18 | pass | tasks.md, Evidence | none |

The reviewer had AC-10 as unproven, because its live run had tested another limit. Its own two cases were then run live in this round, and pass.

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `SPEC_TYPES`, `cmd_new` | none |
| R2 | delivered | `templates/fix.md`, `templates/fix-tasks.md`, `cmd_context` | none |
| R3 | delivered | `skills/specify/SKILL.md` step 3b | none |
| R4 | delivered | `skills/specify/SKILL.md` step 2 | none |
| R5 | delivered | `skills/implement/SKILL.md` "Fix specs" | none |
| R6 | delivered | `skills/implement/SKILL.md` "Fix specs" | none |
| R7 | delivered | `cmd_claim`, `cmd_done`, unchanged | none |
| R8 | delivered | `skills/plan/SKILL.md` step 1 | none |
| R9 | delivered | `deviations_file`, `cmd_freeze` | none |
| R10 | partial | `next_rows` | a `draft` fix whose approved spec change is already made still gets the specify skill first (G1) |
| R11 | delivered | `skills/implement/SKILL.md` "Limits" | none |
| R12 | delivered | "Becoming a feature" in implement and verify; specify step 2; plan step 3 | none |
| R13 | delivered | `needs_suite`, `pr_ready`, `cmd_pr`; verify step 3 | none |
| R14 | delivered | `skills/verify/SKILL.md` "Reviewer"; `sdd-reviewer.md` "A fix" | none |
| R15 | delivered | verify "Who takes up the gaps"; implement "Gaps from a verification" | none |
| R16 | partial | `skills/verify/SKILL.md` "Two rounds" | only a gap from the round just before counts as repeated (G2) |
| R17 | delivered | `skills/specify/SKILL.md` step 3b | none |
| R18 | delivered | board, coverage, capabilities, `cmd_pr` | none |
| R19 | delivered | `README.md`, `starters/specs/README.md`, `GLOSSARY.md` | none in the behavior; one README sentence is incomplete (G3) |
| R20 | delivered | `queue_rows`; auto skill step 1 | none |

## Unrequested behavior

None.

## Plan drift

- Constitution check, article 3: "Ten tasks, one commit each". All ten landed in 0550f67 (G4).

## Tickets

The spec lists none.

## Proposed actions

- **G1** After an approved spec change, `jsdd next` says "/jsdd:specify, then /jsdd:implement" even once the specify skill has made the change, while R10 gives a `draft` fix with no open markers the implement skill. Options: (a) record a Deviation **(recommended:** the plan's table lists this state, features behave the same way, and the hint ends at the right skill**)**; (b) change the spec: R10 names the state; (c) fix the code: `records` looks for the "Verify round" changelog line. → AC-9 (R10) · Chosen: a (JoDi27)
- **G2** fix the code: on a fix, a gap whose repair was built in any earlier round counts as repeated, not only one from the round just before. Today a gap repaired in round 1 that returns in round 3 can get another repair · `skills/verify/SKILL.md`, `tests/scenarios/23-light-track.sh` · check: `bash tests/scenarios/run.sh 23 15` → AC-14 (R16)
- **G3** fix the code: the README's "Verify found gaps" answer gives a repeated gap two options and the plan skill for resuming a declined spec; a fix has a third option, becoming a feature, and resumes with the implement skill · `README.md`, `tests/scenarios/23-light-track.sh` · check: `bash tests/scenarios/run.sh 23` → AC-17 (R19)
- **G4** record a Deviation in plan.md: the ten tasks were committed together, because they were built without commits and edit the same files.

Not a gap: `specs/constitution.md` says "21 numbered scenarios". Spec 014's branch already changes that count to 22; with scenario 23 it becomes 23 once both are merged.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-28 | gaps found | approved (JoDi27, 2026-12-28) |
