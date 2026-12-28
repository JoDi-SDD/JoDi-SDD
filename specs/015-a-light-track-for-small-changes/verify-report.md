# 015 · Verify report: A light track for small changes

**Round:** 2 · **Date:** 2026-12-28 · **Git range:** 764b696..3181156
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-28)
**Planned as:** A2 in plan.md

The full suite: passed on 3181156 (`bash tests/scenarios/run.sh`, 328s). Round 1's gaps are closed: G2 and G3 by T11 and T12, G1 and G4 as Deviations A1/G1 and A1/G4.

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
| AC-9 | pass | tasks.md, Evidence | none; the state outside it is Deviation A1/G1 |
| AC-10 | pass | tasks.md, Evidence | none |
| AC-11 | pass | tasks.md, Evidence | none |
| AC-12 | pass | tasks.md, Evidence | none |
| AC-13 | pass | tasks.md, Evidence | none |
| AC-14 | pass | tasks.md, Evidence | none |
| AC-15 | pass | tasks.md, Evidence | none |
| AC-16 | pass | tasks.md, Evidence | none |
| AC-17 | pass | tasks.md, Evidence | none |
| AC-18 | pass | tasks.md, Evidence | none on a `draft` fix, its only case; see G1 |

The reviewer passed AC-14 on the skill's text and left its live run open. That run then showed what the reviewer asked for: a gap repaired in round 1, absent in round 2, and back in round 3 got no second repair, while a different problem on the same criterion did.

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
| R10 | delivered | `next_rows` | none beyond Deviation A1/G1 |
| R11 | delivered | `skills/implement/SKILL.md` "Limits" | none |
| R12 | delivered | "Becoming a feature" in implement and verify; specify step 2; plan step 3 | none |
| R13 | delivered | `needs_suite`, `pr_ready`, `cmd_pr`; verify step 3 | none |
| R14 | delivered | `skills/verify/SKILL.md` "Reviewer"; `sdd-reviewer.md` "A fix" | none |
| R15 | delivered | verify "Who takes up the gaps"; implement "Gaps from a verification" | none |
| R16 | delivered | `skills/verify/SKILL.md` "Two rounds" | none |
| R17 | delivered | `skills/specify/SKILL.md` step 3b | none |
| R18 | delivered | board, coverage, capabilities, `cmd_pr` | none |
| R19 | delivered | `README.md`, both `specs/README.md` files, `GLOSSARY.md` | none in what R19 lists; two lines still leave out fixes (G2) |
| R20 | partial | `queue_rows`; auto skill step 1 | an invalid fix that is `blocked` or parked gets the wrong reason (G1) |

## Unrequested behavior

None.

## Plan drift

- Design, "The queue": "an invalid fix keeps `invalid_spec` and its reason". One that is also `blocked` or parked does not (G1).
- Amendment A1: T11 and T12 share one commit (3181156), and Deviation A1/G4 covers only the first ten tasks (G3).

## Tickets

The spec lists none.

## Proposed actions

- **G1** In an unattended run's queue, a fix that is `blocked` and has invalid frontmatter is reported as "blocked: a person resumes it (/jsdd:plan <ID>)", though the plan skill refuses a fix. A parked one is reported as parked, without its invalid frontmatter. Both were reproduced. Options: (a) fix the code: report an invalid fix as `invalid_spec` before the blocked and parked reasons, and leave the order for other types as it is · `bin/jsdd`, `tests/scenarios/23-light-track.sh` · check: `bash tests/scenarios/run.sh 23 08 09` **(recommended:** a small change that does what the approved Design says**)**; (b) record a Deviation: the case is rare, and `jsdd next` already names `jsdd validate`. → AC-18 (R20) · Chosen: a (JoDi27)
- **G2** fix the wording: the README's command table says `/jsdd:specify` "Creates or refines a feature spec", and the glossary calls `tasks.md` "A feature spec's ordered tasks"; both are true of a fix too · `README.md`, `GLOSSARY.md`, `tests/scenarios/23-light-track.sh` · check: `bash tests/scenarios/run.sh 23` → AC-17 (R19)
- **G3** record a Deviation in plan.md: T11 and T12 were committed together, for the reason in A1/G4.

For the close, not gaps:

- The capability entry for FR-SPEC-12 must carry the exception in Deviation A1/G1.
- FR-SPEC-24's entry says a helper is given the path of `plan.md`. A fix has none, so the new FR-SPEC-21 entry should say so.
- `specs/constitution.md` says "21 numbered scenarios"; it becomes 23 once spec 014's branch is merged too.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-28 | gaps found | approved (JoDi27, 2026-12-28) |
| 2 | 2026-12-28 | gaps found | approved (JoDi27, 2026-12-28) |
