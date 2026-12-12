# 009 · Tasks: Machine output for claims, done, and coverage

## Tasks

- [x] **T1** Print coverage as JSON, behind a flag-only schema → AC-1, AC-2, AC-12
  - files: `bin/jsdd` (`json_schema` and `SCHEMA_FLAG_ONLY`, the `--json` dispatcher block, `cmd_coverage`, new `coverage_json`), `tests/scenarios/16-json-for-clients.sh` (new: project setup with requirement rows, specs, and a bare remote; step "coverage as JSON")
  - check: `bash tests/scenarios/run.sh 16 02`
  - Before changing `bin/jsdd`, record the exact text of `coverage` with `--phase 1`, `--priority M`, `--missing`, and a group into the scenario as expected output. Then write the JSON step, and watch it fail.

- [x] **T2** List claims as JSON, with the shared claim object → AC-6, AC-12
  - files: `bin/jsdd` (new `claim_obj`, `claims_json`; `cmd_claims`; `json_schema` for `claims` with no argument, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "claims as JSON")
  - check: `bash tests/scenarios/run.sh 16 07`
  - `claims --mine --json` and `claims --prune --json` keep exiting 2. Stale: set a claim's `since` back in its owner file. Offline: one successful fetch, then `SDD_CLAIMS_REUSE=0` and a remote URL that points nowhere. Never fetched: `fetched_at` null, `offline` false.

- [x] **T3** Report claim outcomes as JSON, in local and remote mode → AC-3, AC-4, AC-12
  - files: `bin/jsdd` (`claim_spec`, `claim_task`, new `claim_report`; `json_schema` for `claim`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "claim as JSON", run in both modes)
  - check: `bash tests/scenarios/run.sh 16 04 07 10`
  - Text paths keep their stdout lines. JSON mode prints only the data object.

- [x] **T4** Report release outcomes as JSON → AC-5, AC-12
  - files: `bin/jsdd` (`cmd_release`; `json_schema` for `release`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "release as JSON")
  - check: `bash tests/scenarios/run.sh 16 04 07`

- [x] **T5** Report a check's run from done as JSON, with the capped tail → AC-7, AC-12
  - files: `bin/jsdd` (`json_wrap` reads data with `--slurpfile`; `cmd_done`'s check run, capture, tail, sizes, and text lines in JSON mode; `json_schema` for `done`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "done as JSON: checks": 300 lines then failing, one 100 KB line, quotes, backslashes, and ANSI escapes, a passing check, a baseline `AC-n`)
  - check: `bash tests/scenarios/run.sh 16 02 09 10`
  - Capture the check's stdout and stderr to a temporary file only in JSON mode. Read the tail with `jq --rawfile`. Print the data object before `claim_mark_done`.

- [x] **T6** Report manual checks and refusals from done as JSON → AC-8, AC-9
  - files: `bin/jsdd` (`cmd_done`: manual and no-check paths, refusals before the check), `tests/scenarios/16-json-for-clients.sh` (step "done as JSON: manual and refusals")
  - check: `bash tests/scenarios/run.sh 16 02 10`

- [x] **T7** Add structured claims and coverage to status JSON → AC-10
  - files: `bin/jsdd` (`status_json`: `claim_detail`, `task_claims`, `coverage`), `tests/scenarios/16-json-for-clients.sh` (step "status as JSON")
  - check: `bash tests/scenarios/run.sh 16 09`
  - Check every field of the current `jsdd.status/1` row of `docs/machine-output.md`, with its type, so nothing existing changes.

- [x] **T8** Add a client-neutral action to next JSON → AC-11
  - files: `bin/jsdd` (`next_rows` eighth column, `next_json` `action`), `tests/scenarios/16-json-for-clients.sh` (step "next as JSON")
  - check: `bash tests/scenarios/run.sh 16 02 09`
  - Check every field of the current `jsdd.next/1` row, with its type. Check that `jsdd next` text is unchanged.

- [x] **T9** Document the new schemas and fields → AC-13
  - files: `docs/machine-output.md` (JSON command list, the flag-only rule per DEC-20, schema rows for `jsdd.coverage/1`, `jsdd.claims/1`, `jsdd.claim/1`, `jsdd.release/1`, and `jsdd.done/1`, the new `jsdd.status/1` and `jsdd.next/1` fields), `README.md` (jq line), `CHANGELOG.md` (Unreleased), `specs/constitution.md` (Project specifics: 16 scenarios), `tests/scenarios/16-json-for-clients.sh` (step "every schema is documented")
  - check: `bash tests/scenarios/run.sh 16`
  - Before `/jsdd:verify`, run the lint CI runs: `shellcheck -S warning bin/jsdd hooks/*.sh .github/scripts/*.sh tests/scenarios/*.sh`.

### A1 · Follow-up from verify round 1

- [x] **T10** Document done's other refusals and release's exit codes → AC-13 (A1/G5)
  - files: `docs/machine-output.md` (the `jsdd.done/1` and `jsdd.release/1` rows), `tests/scenarios/16-json-for-clients.sh` (step "every schema and new field a client reads here is documented")
  - check: `bash tests/scenarios/run.sh 16`
  - Add these exact strings to the scenario's doc step first, and watch it fail: `no such task`, `has a check command`, and ``exit 0 (`released`, `no_claim`) or 1``. The release row also says a failed remote push exits 1 with the message in `errors`, as the plan's Design does.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 16`, steps "coverage as JSON: an entry per row…" and "…nothing in scope is empty; no requirements file is an error": schema, four entries, per-priority summary; FR-NONE gives empty arrays, exit 0, warning; no requirements file gives ok false, exit 1, error naming the file |
| AC-2 | pass | scenario 16, steps "coverage as text: unchanged, for every filter" (exact text recorded before T1 for `--phase 1`, `--priority M`, `--missing`, a group, an empty scope) and "coverage as JSON…": IDs and counts equal the text for five filters; full suite (`jsdd suite 009`, 16 ok) for the rest of the text |
| AC-3 | pass | scenario 16, steps "claim as JSON in local mode…" and "…in remote mode…" (`claim_steps` run once per mode): claimed, claimed with T1, already_yours, owner, since, stale, mode, exit 0 |
| AC-4 | pass | same steps: another session gets held_by_other with the holder and exit 6; a waiting task gets refused/waits_on ["T1"] and exit 1; plus tasks_held_by_others, no_task_free, no_such_task; in both modes |
| AC-5 | pass | scenario 16, step "release as JSON…": released (exit 0, claim dropped), held_by_other naming session-b (exit 1, claim kept), no_claim (exit 0) |
| AC-6 | pass | scenario 16, steps "claims as JSON: owner, since, stale, done, and branch…" (done claim with branch main, open claim, stale claim with since 1970-01-01T00:16:40Z; `--mine`/`--prune --json` exit 2) and "…in remote mode…" (remote name, fetched_at, user and host; offline after a failed fetch with SDD_CLAIMS_REUSE=0; fetched_at null when never fetched) |
| AC-7 | pass | scenario 16, steps "done as JSON: a failing check's capped tail…" (300 lines: tail is lines 101–300, truncated, full bytes and lines, exit_code 3, one document on stdout, exit 1; one 100 KB line cut to ≤64 KB; quotes, backslash, ANSI escape, and tab intact) and "…a passing check ticks, and a baseline's criterion reports the same" |
| AC-8 | pass | scenario 16, step "done as JSON: a manual check runs nothing; refusals carry no data": kind manual, ticked false, tasks.md untouched; with `--manual` ticked with the note; a task with no check gives kind none |
| AC-9 | pass | same step: an unclaimed task gives data null, "claim 008 T3 first" in errors, exit 1, and its check did not run; a ticked task gives data null, "already ticked", exit 1 |
| AC-10 | pass | scenario 16, step "status as JSON…": every pre-existing top-level and spec field with its type, schema jsdd.status/1; claim_detail (004, stale) and task_claims (003: T1 done, T2 open); coverage equals `coverage --json` summary, null without a requirements file; scenario 14 pins the key list (now with the two new keys) |
| AC-11 | pass | scenario 16, step "next as JSON…": action for implement (001, 005), plan (009, verify-declined 011), specify (010), verify (014), baseline (007); null for claimed-by-another (004), no task free (003), parked (012), waiting (013); every existing field present; status's next equals next --json; text lines unchanged |
| AC-12 | pass | scenario 16: under JSDD_OUTPUT=json without --json, `coverage --missing` prints the same text, `claims` prints the listing, `claim 005 next` prints T1, `release 005 T1` prints "released 005 T1", `done 006 T3` prints "check: bash t3.sh" and no envelope |
| AC-13 | pass | scenario 16, step "every schema and new field a client reads here is documented" (grep of docs/machine-output.md for five schemas, the new fields and outcomes, and since T10 the phrases `no such task`, `has a check command`, and release's exit codes); the reviewer compared the rows with the output in rounds 1 and 2 |
