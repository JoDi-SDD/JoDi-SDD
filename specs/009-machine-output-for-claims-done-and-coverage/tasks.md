# 009 · Tasks: Machine output for claims, done, and coverage

## Tasks

- [x] **T1** Print coverage as JSON, behind a flag-only schema → AC-1, AC-2, AC-12
  - files: `bin/jsdd` (`json_schema` and `SCHEMA_FLAG_ONLY`, the `--json` dispatcher block, `cmd_coverage`, new `coverage_json`), `tests/scenarios/16-json-for-clients.sh` (new: project setup with requirement rows, specs, and a bare remote; step "coverage as JSON")
  - check: `bash tests/scenarios/run.sh 16 02`
  - Before changing `bin/jsdd`, record the exact text of `coverage` with `--phase 1`, `--priority M`, `--missing`, and a group into the scenario as expected output. Then write the JSON step, and watch it fail.

- [ ] **T2** List claims as JSON, with the shared claim object → AC-6, AC-12
  - files: `bin/jsdd` (new `claim_obj`, `claims_json`; `cmd_claims`; `json_schema` for `claims` with no argument, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "claims as JSON")
  - check: `bash tests/scenarios/run.sh 16 07`
  - `claims --mine --json` and `claims --prune --json` keep exiting 2. Stale: set a claim's `since` back in its owner file. Offline: one successful fetch, then `SDD_CLAIMS_REUSE=0` and a remote URL that points nowhere. Never fetched: `fetched_at` null, `offline` false.

- [ ] **T3** Report claim outcomes as JSON, in local and remote mode → AC-3, AC-4, AC-12
  - files: `bin/jsdd` (`claim_spec`, `claim_task`, new `claim_report`; `json_schema` for `claim`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "claim as JSON", run in both modes)
  - check: `bash tests/scenarios/run.sh 16 04 07 10`
  - Text paths keep their stdout lines. JSON mode prints only the data object.

- [ ] **T4** Report release outcomes as JSON → AC-5, AC-12
  - files: `bin/jsdd` (`cmd_release`; `json_schema` for `release`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "release as JSON")
  - check: `bash tests/scenarios/run.sh 16 04 07`

- [ ] **T5** Report a check's run from done as JSON, with the capped tail → AC-7, AC-12
  - files: `bin/jsdd` (`json_wrap` reads data with `--slurpfile`; `cmd_done`'s check run, capture, tail, sizes, and text lines in JSON mode; `json_schema` for `done`, flag-only), `tests/scenarios/16-json-for-clients.sh` (step "done as JSON: checks": 300 lines then failing, one 100 KB line, quotes, backslashes, and ANSI escapes, a passing check, a baseline `AC-n`)
  - check: `bash tests/scenarios/run.sh 16 02 09 10`
  - Capture the check's stdout and stderr to a temporary file only in JSON mode. Read the tail with `jq --rawfile`. Print the data object before `claim_mark_done`.

- [ ] **T6** Report manual checks and refusals from done as JSON → AC-8, AC-9
  - files: `bin/jsdd` (`cmd_done`: manual and no-check paths, refusals before the check), `tests/scenarios/16-json-for-clients.sh` (step "done as JSON: manual and refusals")
  - check: `bash tests/scenarios/run.sh 16 02 10`

- [ ] **T7** Add structured claims and coverage to status JSON → AC-10
  - files: `bin/jsdd` (`status_json`: `claim_detail`, `task_claims`, `coverage`), `tests/scenarios/16-json-for-clients.sh` (step "status as JSON")
  - check: `bash tests/scenarios/run.sh 16 09`
  - Check every field of the current `jsdd.status/1` row of `docs/machine-output.md`, with its type, so nothing existing changes.

- [ ] **T8** Add a client-neutral action to next JSON → AC-11
  - files: `bin/jsdd` (`next_rows` eighth column, `next_json` `action`), `tests/scenarios/16-json-for-clients.sh` (step "next as JSON")
  - check: `bash tests/scenarios/run.sh 16 02 09`
  - Check every field of the current `jsdd.next/1` row, with its type. Check that `jsdd next` text is unchanged.

- [ ] **T9** Document the new schemas and fields → AC-13
  - files: `docs/machine-output.md` (JSON command list, the flag-only rule per DEC-20, schema rows for `jsdd.coverage/1`, `jsdd.claims/1`, `jsdd.claim/1`, `jsdd.release/1`, and `jsdd.done/1`, the new `jsdd.status/1` and `jsdd.next/1` fields), `README.md` (jq line), `CHANGELOG.md` (Unreleased), `specs/constitution.md` (Project specifics: 16 scenarios), `tests/scenarios/16-json-for-clients.sh` (step "every schema is documented")
  - check: `bash tests/scenarios/run.sh 16`
  - Before `/jsdd:verify`, run the lint CI runs: `shellcheck -S warning bin/jsdd hooks/*.sh .github/scripts/*.sh tests/scenarios/*.sh`.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | | |
| AC-2 | | |
| AC-3 | | |
| AC-4 | | |
| AC-5 | | |
| AC-6 | | |
| AC-7 | | |
| AC-8 | | |
| AC-9 | | |
| AC-10 | | |
| AC-11 | | |
| AC-12 | | |
| AC-13 | | |
