# 009 · Verify report: Machine output for claims, done, and coverage

**Round:** 1 · **Date:** 2026-12-11 · **Git range:** d094d03..HEAD (the `[009]` commits; local `main` is behind `origin/main`)
**Outcome:** gaps found
**Decision:** approved (JoDi27, 2026-12-12)
**Planned as:** A1 in plan.md

Full suite: `jsdd suite 009` passed, 16 of 16 scenarios (`suite-result.txt`). Lint (`shellcheck -S warning`) is clean, and scenarios 14 and 16 pass under macOS bash 3.2. No AC fails and no R is missing. The gaps are two places where the code differs from the plan with no Deviation recorded, and two follow-ups the reviewer noted.

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 16, "coverage as JSON" steps: schema, an entry per row, summary; an empty scope gives empty arrays and exit 0; no requirements file gives exit 1 with the error | |
| AC-2 | pass | Exact text recorded before T1 for every filter; JSON IDs and counts equal the text for five filters. The reviewer also compared the old and new `bin/jsdd` output on this repository | |
| AC-3 | pass | `claim_steps`, run in local and remote mode: claimed, already_yours, claim next, with owner, since, stale, and mode | |
| AC-4 | pass | Same: held_by_other with exit 6; waits_on with exit 1; also tasks_held_by_others, no_task_free, and no_such_task | |
| AC-5 | pass | "release as JSON": released, held_by_other, and no_claim, with the text command's exit codes (local mode; the AC does not ask for both) | |
| AC-6 | pass | "claims as JSON" steps: done, open, and stale claims, branch, and UTC since; remote name, fetched_at, offline, and never fetched; `--mine` and `--prune` exit 2 | |
| AC-7 | pass | "done as JSON" steps: a 200-line tail, truncated, full size, exit code, one document; a 100 KB line cut to 64 KB or less; escapes kept; a passing check; a baseline AC (not run on Windows here; CI runs it) | |
| AC-8 | pass | Manual without `--manual` runs nothing and reports kind manual; with it, ticked with the note; a task with no check reports kind none | |
| AC-9 | pass | An unclaimed task and a ticked task give data null, the error, and exit 1; the check did not run | |
| AC-10 | pass | "status as JSON": every existing field with its type; claim_detail, task_claims, and coverage; null coverage without a requirements file; scenario 14 pins the key list | |
| AC-11 | pass | "next as JSON": actions for 11 specs across every case; status's `next` equals `next --json`; text unchanged | |
| AC-12 | pass | Each of the five commands prints text under `JSDD_OUTPUT=json` without `--json` | |
| AC-13 | pass | A doc-grep step in scenario 16; the reviewer compared `docs/machine-output.md` with the output by hand | Minor omissions, see G5 |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `coverage_json`, `coverage_summary_json` | |
| R2 | delivered | `coverage_json` filters, which match the text's awk filter | Edge case `--priority -`, see G4 |
| R3 | delivered | `cmd_coverage` (`\|\| exit $?`) | |
| R4 | delivered | `claim_report`, `claim_spec`, `claim_task` | |
| R5 | delivered | The refusal paths of `claim_spec` and `claim_task` | `all_tasks_done` is not tested (no AC asks for it) |
| R6 | delivered | `cmd_release`, `release_report` | |
| R7 | delivered | `cmd_claims`, `claim_obj`, `claims_json`, `claims_remote_json` | |
| R8 | delivered | JSON paths only add output; `claim_take` and `claim_drop` are unchanged | `release --json` is not tested in remote mode |
| R9 | delivered | `cmd_done`, `done_report` | |
| R10 | delivered | `done_report` (`tail -n 200 \| tail -c 65536`) | |
| R11 | delivered | `cmd_done` manual and no-check paths | |
| R12 | delivered | Refusals print nothing on stdout, so data is null | |
| R13 | delivered | `status_json` | |
| R14 | delivered | `status_json` | |
| R15 | delivered | `next_rows` skill column, `next_json` `action` | |
| R16 | delivered | Fields only added; schema names unchanged | |
| R17 | delivered | Text paths go through `say` with the same strings; full suite passes | |
| R18 | delivered | `SCHEMA_FLAG_ONLY` in `json_schema` and the dispatcher | |
| R19 | delivered | `docs/machine-output.md` | Minor omissions, see G5 |

## Unrequested behavior

- In JSON mode, `done` runs the check with stdin from `/dev/null` (`cmd_done`); in text mode, the check still reads the caller's stdin. The plan doesn't say so. See G2.
- The plan's Design records fields that no R asks for: `output.lines` and `.truncated`, `already_ticked`, `coverage.scope` and `.filters`, the claim object's `user` and `host`, and the reasons `already_done` and `no_tasks_md`. Since the plan records them, no action is needed.
- `claims_json` takes an optional ID that nothing passes. It is harmless.

## Plan drift

- T9 and the R19 row of Requirement coverage name the README's jq line, but `README.md` did not change. Its line on jq ("`jsdd` with `--json` or `JSDD_OUTPUT=json`") is still correct. See G1.
- Design `jsdd.done/1`, "Capturing the output", doesn't mention the closed stdin. See G2.

## Tickets

#44, #45, #46, and #47 are open and were last updated on 2026-11-30, before `tickets_read` (2026-12-04T11:25:00Z). None changed.

## Proposed actions

- **G1** T9 planned a README change that wasn't made. Options: (a) record a Deviation on T9: README.md unchanged, because its jq line is still correct (the new commands need jq only with `--json`) **(recommended)**; (b) fix the docs: name the five `--json`-only commands in README.md's jq line · check: `bash tests/scenarios/run.sh 16`. Chosen: a (JoDi27)
- **G2** In JSON mode, `done` runs the check with stdin from `/dev/null`, which the plan doesn't mention. Options: (a) record a Deviation on T5: a client that speaks over stdin (an MCP server on stdio) must never have a check read its pipe, which could hang or eat protocol bytes **(recommended)**; (b) fix the code: drop `</dev/null` · check: `bash tests/scenarios/run.sh 16` → AC-7 (R9). Chosen: a (JoDi27)
- **G3** `status --json` and `claims --json` pass every claim to jq on its command line (`--argjson`). With a few hundred claims, that passes the 32,767-character limit Windows sets, which D8 avoided for the output tail. Options: (a) move to BACKLOG.md "Next": pass the claims to jq from a file, as `json_wrap` now does **(recommended: no AC is affected, and the case needs hundreds of claims at once)**; (b) fix the code now: read the claims with `--slurpfile` · check: `bash tests/scenarios/run.sh 16 14`. Chosen: a (JoDi27)
- **G4** `coverage --priority -` filters NFR rows in the text output, but the JSON compares the priority with null, so it lists none. Options: (a) move to BACKLOG.md "Next": map `-` to null in `coverage_json`, or reject `-` in both outputs **(recommended: `-` isn't a documented value)**; (b) fix the code now: map `-` to null · check: `bash tests/scenarios/run.sh 16`. Chosen: a (JoDi27)
- **G5** `docs/machine-output.md` leaves out two refusals in the `jsdd.done/1` row ("no such task", and `--manual` on a task with a check command) and the exit codes in the `jsdd.release/1` row (0, 0, 1). Options: (a) fix the docs: add them · check: `bash tests/scenarios/run.sh 16` **(recommended)**; (b) drop it. Chosen: a (JoDi27)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-11 | gaps found | approved (JoDi27, 2026-12-12) |
