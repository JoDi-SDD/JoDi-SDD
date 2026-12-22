# 013 · Verify report: A fresh context for each task

**Round:** 1 · **Date:** 2026-12-22 · **Git range:** bf79390..HEAD (13 commits)
**Outcome:** gaps found
**Decision:** approved (JoDi27, in the session, 2026-12-22)
**Planned as:** A1 in plan.md

Full suite: pass, 21 of 21 scenarios on 77dad0b (`suite-result.txt`). Also passed on the same code: `smoke.sh`, `shellcheck`, and `claude plugin validate .`.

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
| AC-15 | unproven | failing5: the second attempt got the failure and passed. failing2 and failing4: parked after the first attempt, with `attempts_per_task: 2` | A second attempt that fails, then `implement.stuck`, was never seen (G1) |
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
| R2 | partial | `bin/jsdd` `resolve_context`, `CTX_FROM` | a very large `fresh_from` turns negative (G2) |
| R7 | delivered | `bin/jsdd` `config_errors` | none for the values it lists; see G2 |
| R8 | delivered | `skills/implement/SKILL.md`, step 2 | none |
| R9, R10, R13 | delivered | `skills/implement/SKILL.md`, step 1 | none |
| R11, R12, R14, R18, R28, R29 | delivered | `skills/implement/SKILL.md`, step 2a | none; a retry once left out some inputs (G3) |
| R15, R16, R31 | delivered | `skills/implement/references/sdd-implementer.md` | none |
| R17 | partial | `skills/implement/SKILL.md`, step 2a item 9 | stopping early is not written down (G1) |
| R19 | delivered | `hooks/protect-run-files.sh`, `hooks/pre-ask-park.sh` | none |
| R20 | delivered | `bin/jsdd` `task_routine`, `templates/tasks.md` | none |
| R21, R26, R27 | delivered | `skills/plan/SKILL.md`, `skills/verify/references/sdd-reviewer.md` | none |
| R23, R24, R33, R34 | delivered | `skills/implement/SKILL.md`, steps 1 and 2a | none |
| R25 | delivered | `starters/specs/README.md`, `CHANGELOG.md` | none |
| R30, R32 | delivered | `bin/jsdd` `auto_run`; step 2a item 5 | none |
| R35 | delivered | `hooks/stop-autopilot.sh` | none |

## Unrequested behavior

None. The reviewer's References table goes beyond R27's words and is recorded as a Deviation (T11).

## Plan drift

None unrecorded in the code. The T8 Deviation on stopping early describes behavior that the spec and the skill do not (G1).

## Tickets

## Proposed actions

- **G1** AC-15 is unproven and R17 partial: the coordinator stops before `attempts_per_task` is used up when no attempt could pass, and using them all up was never seen. Options:
  (a) change the spec to say so: R17, AC-15, and step 2a item 9 allow an early stop when the failure shows that no attempt could pass (the check contradicts the plan, or a decision is missing), and one more live run shows a second attempt failing, then `implement.stuck` **(recommended:** stopping early is sensible and saves tokens, but it should be a written rule**)**;
  (b) fix the skill so that it always uses every attempt, and prove it with a live run;
  (c) keep the T8 Deviation as it stands, and accept AC-15 on the skill's text. Chosen: a (JoDi27, in the session, 2026-12-22)
- **G2** fix the code: refuse a `fresh_from` with more than 9 digits. `9223372036854775808` passes `jsdd mode --check`, then reads as negative, so `auto` always means fresh contexts · `bin/jsdd` (`config_errors`) · check: `bash tests/scenarios/run.sh 21` → AC-2, AC-8 (R2, R7)
- **G3** fix the skill's text: a later attempt gets every input of the first, plus the failure. In failing5 the retry's start text left out two of the paths and whether a run is open · `skills/implement/SKILL.md` (step 2a item 4) · check: `bash tests/scenarios/run.sh 21` → AC-13, AC-15 (R12, R17)
- **G4** fix the documents: `ROADMAP.md` still lists idea 3 as open under the autonomous mode, and the example task in `docs/first-feature.md` has no `refs:` line · check: `bash tests/scenarios/run.sh 21` → AC-22 (R25)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-22 | gaps found: G1 to G4 | approved (JoDi27, in the session, 2026-12-22) |
