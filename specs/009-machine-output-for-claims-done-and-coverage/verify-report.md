# 009 · Verify report: Machine output for claims, done, and coverage

**Round:** 2 · **Date:** 2026-12-12 · **Git range:** d094d03..HEAD (the `[009]` commits; local `main` is behind `origin/main`)
**Outcome:** converged
**Decision:** none needed
**Planned as:** round 1's gaps: A1 in plan.md

Full suite: `jsdd suite 009` passed, 16 of 16 scenarios (`suite-result.txt`). Lint (`shellcheck -S warning`) is clean. The fresh-context reviewer found every round-1 gap closed as its chosen option says, every AC passing, and every R delivered.

## Round 1 gaps

| Gap | Chosen | Closed by |
| --- | --- | --- |
| G1 | (a) Deviation | plan.md Deviations row A1/G1; README.md unchanged |
| G2 | (a) Deviation | plan.md Deviations row A1/G2; code unchanged |
| G3 | (a) BACKLOG.md | BACKLOG.md "Next": "JSON claims on jq's command line" |
| G4 | (a) BACKLOG.md | BACKLOG.md "Next": "`coverage --priority -` in JSON" |
| G5 | (a) fix the docs | T10 (4d8e9ef): the `jsdd.done/1` and `jsdd.release/1` rows of `docs/machine-output.md`, checked by scenario 16 |

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 16, coverage steps: schema, entries, summary; an empty scope exits 0; no requirements file exits 1 | |
| AC-2 | pass | Scenario 16: coverage text pinned for each filter; JSON IDs and counts equal the text | |
| AC-3 | pass | Scenario 16, claim steps in local and remote mode | |
| AC-4 | pass | Same: held_by_other exits 6, waits_on exits 1, in both modes | |
| AC-5 | pass | Scenario 16, "release as JSON" | |
| AC-6 | pass | Scenario 16, claims steps: local; remote with offline and never fetched | |
| AC-7 | pass | Scenario 16, "done as JSON" steps: capped tail, size, exit code, one document; a passing check; a baseline AC | |
| AC-8 | pass | Scenario 16, the manual-check step | |
| AC-9 | pass | Scenario 16: unclaimed and ticked tasks give data null and exit 1 | |
| AC-10 | pass | Scenario 16, the status step; scenario 14 pins the key list | |
| AC-11 | pass | Scenario 16, "next as JSON" | |
| AC-12 | pass | Scenario 16: the `JSDD_OUTPUT=json` checks for all five commands | |
| AC-13 | pass | Scenario 16, the doc step with T10's three strings; the reviewer compared the `done` and `release` rows with `bin/jsdd` | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `coverage_json`, `coverage_summary_json` | |
| R2 | delivered | `coverage_json` filters (`--priority -` is undocumented; in BACKLOG.md) | |
| R3 | delivered | `cmd_coverage` | |
| R4 | delivered | `claim_report`, `claim_spec`, `claim_task` | |
| R5 | delivered | The refusal paths of `claim_spec` and `claim_task` | |
| R6 | delivered | `cmd_release`, `release_report` | |
| R7 | delivered | `cmd_claims`, `claim_obj`, `claims_json`, `claims_remote_json` | |
| R8 | delivered | JSON paths only add output; `claim_take` and `claim_drop` are unchanged | |
| R9 | delivered | `cmd_done`, `done_report` | |
| R10 | delivered | `done_report` | |
| R11 | delivered | `cmd_done` manual and no-check paths | |
| R12 | delivered | Refusals write only to stderr and exit before the check runs | |
| R13 | delivered | `status_json` (`claim_detail`, `task_claims`) | |
| R14 | delivered | `status_json` (`coverage`) | |
| R15 | delivered | `next_rows`, `next_json` `action` | |
| R16 | delivered | Fields only added; schema names unchanged | |
| R17 | delivered | Text paths keep their strings; full suite passes | |
| R18 | delivered | `SCHEMA_FLAG_ONLY` | |
| R19 | delivered | `docs/machine-output.md`, with the G5 omissions fixed | |

## Unrequested behavior

None new. The reviewer notes that the `jsdd.done/1` row still doesn't name four rarer refusals (no tasks.md, `AC-n` on a non-baseline, a task missing from `checks.lock`, `--manual` with no note). Each has `data: null` and exit 1, which the row's general rule already covers. No R or gap asks for them.

## Plan drift

None unrecorded.

## Tickets

#44, #45, #46, and #47 are open and were last updated on 2026-11-30, before `tickets_read` (2026-12-04T11:25:00Z). None changed.

## Proposed actions

None: converged.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-11 | gaps found | approved (JoDi27, 2026-12-12) |
| 2 | 2026-12-12 | converged | none needed |
