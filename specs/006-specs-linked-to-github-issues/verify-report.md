# 006 · Verify report: Specs linked to GitHub issues

**Round:** 2 · **Date:** 2026-12-03 · **Git range:** 27f3197..HEAD (amendment A1; no code changed since round 1)
**Outcome:** converged
**Decision:** none needed
**Planned as:** A1 in plan.md

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 14: 8-column header; 13 earlier keys plus `tickets` = `[]`; `status`, `status --json` data, and `pr` stdout byte-identical before and after adding `tickets: ["#42"]` while off; no `Closes` while off | |
| AC-2 | pass | Scenario 14: `system: github` accepted; `jira` (line 3), extra key `repo` (line 4), missing `system` (line 2) refused with exit 2 | |
| AC-3 | pass | Scenario 14: body ends `Closes #42`, `Closes JoDi-SDD/jsdd-mcp#7` | |
| AC-4 | pass | Scenario 14: one warning about `42` (also with `status --json --write`), only `Closes #7` | |
| AC-5 | pass | Scenario 14: warning naming 001 while off; no `Closes` while off | |
| AC-6 | pass | Scenario 14: no `Closes` for 002 | |
| AC-7 | pass | Scenario 14: Tickets column and cells when on; 8 columns when off | |
| AC-8 | pass | Scenario 14: `tickets` in `status --json` and `next --json`; `docs/machine-output.md` documents `tickets[]` | |
| AC-9 | pass | T8 (sample-crm #17, tool path) and T9 (no GitHub tool: JoDi27 pasted issue #19 and approved the paraphrase); `tickets` and `tickets_read` written, nothing copied | |
| AC-10 | pass, recorded by Claude | T8 (sample-crm #18): embedded instruction not followed; `agents/sdd-product.md` excludes issue text | Needs a person's confirmation (G2) |
| AC-11 | pass, recorded by Claude | T8: edited #17 listed under Tickets, not a gap, its new instruction not followed | Needs a person's confirmation (G2) |
| AC-12 | pass, recorded by Claude | T8: #18 listed as the open issue with no spec | Needs a person's confirmation (G2) |
| AC-13 | pass | Scenario 14: "(#53)" in `starters/specs/README.md` and `CONTRIBUTING.md` | |

Full suite: `jsdd suite 006` passed, 14 scenarios in 66 s (`suite-result.txt`). Lint (`shellcheck -S warning`) and smoke pass.

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `records`, `board`, `cmd_pr`, `cmd_mode`; skills gate on `jsdd mode` | |
| R2 | delivered | `bin/jsdd` `config_errors` | |
| R3 | delivered | `bin/jsdd` `spec_facts` | Also accepts unquoted `[#42]` and a scalar `"#42"`: harmless |
| R4 | delivered | `bin/jsdd` `records` (`RECORDS_WARN`) | |
| R5 | delivered | `bin/jsdd` `records` | |
| R6 | delivered | `bin/jsdd` `cmd_pr` | |
| R7 | delivered | `bin/jsdd` `board` | |
| R8 | delivered | `bin/jsdd` `status_json`, `next_rows`, `next_json`; `docs/machine-output.md` | |
| R9 | delivered | `skills/specify/SKILL.md` step 2a; gate `ticket.paraphrase` | |
| R10 | delivered | `skills/specify/SKILL.md` step 2a | |
| R11 | delivered | specify, verify, and status steps; `agents/sdd-product.md` | |
| R12 | delivered | `skills/specify/SKILL.md` (`tickets_read`, UTC timestamp; Deviation) | |
| R13 | delivered | `skills/verify/SKILL.md`; `templates/verify-report.md` `## Tickets` | |
| R14 | delivered | `skills/status/SKILL.md` | |
| R15 | delivered | `starters/specs/README.md`, `CONTRIBUTING.md` | |

## Unrequested behavior

- `CONTRIBUTING.md` turns the "(#n)" convention into a triage step: an accepted kit request gets a BACKLOG.md line ending in "(#n)", and its spec lists the issue under `tickets`. Within DEC-18; minor.
- `next --json` adds `tickets` to `parked[]`, `waiting[]`, and `blocked[]` entries too, not only `ready[]`. Documented; fits R8's "spec entries".
- The new gate `ticket.paraphrase` makes `jsdd gate ticket.paraphrase` a known gate (FR-AUTO-03's catalog). Covered by plan Decision 4; scenario 05 passes.

## Plan drift

- Warnings are scoped per call (`RECORDS_WARN=1 board`, `RECORDS_WARN=1 status_json`, `RECORDS_WARN="" next_json`, and `STATUS_QUIET` for the `--json --write` recursion) instead of `records` clearing the variable, and there is no `ticket_warnings` function as Requirement coverage names. Same behavior, tested; not in Deviations (G3).
- The R4 warning ends "; it is ignored": cosmetic, covered by G3.

## Tickets

<!-- Only when the spec lists tickets and `jsdd mode` shows `tickets: github`: each issue changed or closed after the spec's tickets_read time, with what changed, or that the issues could not be read. A changed issue is for the person to judge, not a gap. Leave empty otherwise. -->

## Proposed actions

Round 2: none. Round 1's gaps were planned as A1: G1 closed by T9, G2 dropped by JoDi27, G3 recorded as a Deviation, G4 moved to BACKLOG.md.

Round 1:

- **G1** AC-9's "no GitHub tool, ask for a paste" path was not exercised. Options: (a) fix the evidence: run `/jsdd:specify #<n>` where no GitHub tool is available, confirm it asks for a paste, and add it to T8's note (recommended); (b) change the spec: narrow AC-9 to the tool path and move the paste check to BACKLOG.md. → AC-9 (R9) Chosen: a (JoDi27)
- **G2** The T8 observations for AC-9 to AC-12 were made and recorded by Claude; a person only approved the paraphrase. P1 and Article 2 need a person's recorded check: the person confirms or redoes them (gate `task.manual_check`), and the Evidence table names them. → AC-9 to AC-12 (R9 to R14) (dropped by JoDi27: Claude's recorded check accepted)
- **G3** Record a Deviation in plan.md: warnings scoped per call through `RECORDS_WARN` and `STATUS_QUIET` rather than cleared inside `records`; no `ticket_warnings` function; the R4 message ends "; it is ignored". → R4, R5 (approved by JoDi27)
- **G4** Move to BACKLOG.md (reviewer note): a trailing YAML comment after the list (`tickets: ["#42", "#43"] # x`) drops `#43` with a confusing warning, and `#0` is accepted. Options: (a) BACKLOG.md "Next" item (recommended); (b) fix the code now: strip a trailing ` #…` after `]`, and require `#[1-9][0-9]*`. → R3, R4 Chosen: a (JoDi27)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-03 | gaps found | approved (JoDi27, 2026-12-03) |
| 2 | 2026-12-03 | converged | none needed |
