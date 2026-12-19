# 011 · Tasks: Spec frontmatter checked and enforced

## Tasks

- [x] **T1** Add `spec_problems` and `jsdd validate` text output → AC-1, AC-2, AC-3, AC-4, AC-5, AC-6
  - files: `bin/jsdd` (`SPEC_TYPES`, `spec_problems`, `cmd_validate`, `usage`, `main`), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`
  - Test first: write the scenario's steps for AC-1 to AC-6 (one CRLF spec, and a block-list item with a colon, among them), then the code. Specs are keyed by folder number (plan D8).

- [ ] **T2** Add `jsdd validate --json` and document `jsdd.validate/1` → AC-7
  - files: `bin/jsdd` (`json_schema`: flag-only, `cmd_validate`), `docs/machine-output.md` (schema row, flag-only list), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`

- [ ] **T3** Mark invalid specs on the board and in `status --json` → AC-11
  - files: `bin/jsdd` (`board`, `status_json`), `docs/machine-output.md`, `tests/scenarios/19-spec-schema.sh`, `tests/scenarios/14-tickets.sh` (status key list gains `valid`), `tests/scenarios/16-json-for-clients.sh` if it pins keys
  - check: `bash tests/scenarios/run.sh 19 16 14`
  - Time `jsdd status` before and after on a 200-spec fixture; over 10% slower goes in Deviations.

- [ ] **T4** Refuse claims on an invalid spec past draft → AC-9, AC-10
  - files: `bin/jsdd` (`cmd_claim`, `claim_report`), `docs/machine-output.md`, `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 02 17`

- [ ] **T5** Refuse `jsdd pr` and `jsdd auto run`, and skip invalid specs in the queue → AC-9
  - files: `bin/jsdd` (`cmd_pr`, `auto_run`, `queue_rows`), `docs/machine-output.md` (skip reason), `tests/scenarios/19-spec-schema.sh`, `tests/scenarios/14-tickets.sh` (its `pr` step on a malformed `tickets` entry expects the refusal)
  - check: `bash tests/scenarios/run.sh 19 06 14`

- [ ] **T6** Run `jsdd validate` at the plan and implement skills' gate → AC-8
  - files: `skills/plan/SKILL.md`, `skills/implement/SKILL.md`, `skills/auto/SKILL.md` (pull-request step: stop with the problems when `jsdd pr` refuses), `tests/scenarios/19-spec-schema.sh`
  - The gate's advice points to the specify skill only for a draft spec (plan, Skills).
  - check: `bash tests/scenarios/run.sh 19 15`

- [ ] **T7** Report problems from the post-edit hook → AC-12
  - files: `hooks/post-edit-status.sh`, `.github/scripts/smoke.sh`
  - check: `/bin/bash .github/scripts/smoke.sh`

- [ ] **T8** Add the upgrade notice, the changelog's Upgrading note, and the constitution amendment → AC-13
  - files: `bin/jsdd` (`NOTICES`, `notice_spec_schema_1`), `CHANGELOG.md`, `specs/constitution.md` (Architecture checklist line, Amendments row, "19 scenarios"), `starters/specs/README.md` (command list, and the old rule if stated), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh`
  - The full suite, since this is the last task.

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
