# 011 · Tasks: Spec frontmatter checked and enforced

## Tasks

- [x] **T1** Add `spec_problems` and `jsdd validate` text output → AC-1, AC-2, AC-3, AC-4, AC-5, AC-6
  - files: `bin/jsdd` (`SPEC_TYPES`, `spec_problems`, `cmd_validate`, `usage`, `main`), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`
  - Test first: write the scenario's steps for AC-1 to AC-6 (one CRLF spec, and a block-list item with a colon, among them), then the code. Specs are keyed by folder number (plan D8).

- [x] **T2** Add `jsdd validate --json` and document `jsdd.validate/1` → AC-7
  - files: `bin/jsdd` (`json_schema`: flag-only, `cmd_validate`), `docs/machine-output.md` (schema row, flag-only list), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`

- [x] **T3** Mark invalid specs on the board and in `status --json` → AC-11
  - files: `bin/jsdd` (`board`, `status_json`), `docs/machine-output.md`, `tests/scenarios/19-spec-schema.sh`, `tests/scenarios/14-tickets.sh` (status key list gains `valid`), `tests/scenarios/16-json-for-clients.sh` if it pins keys
  - check: `bash tests/scenarios/run.sh 19 16 14`
  - Time `jsdd status` before and after on a 200-spec fixture; over 10% slower goes in Deviations.

- [x] **T4** Refuse claims on an invalid spec past draft → AC-9, AC-10
  - files: `bin/jsdd` (`cmd_claim`, `claim_report`), `docs/machine-output.md`, `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 02 17`

- [x] **T5** Refuse `jsdd pr` and `jsdd auto run`, and skip invalid specs in the queue → AC-9
  - files: `bin/jsdd` (`cmd_pr`, `auto_run`, `queue_rows`), `docs/machine-output.md` (skip reason), `tests/scenarios/19-spec-schema.sh`, `tests/scenarios/14-tickets.sh` (its `pr` step on a malformed `tickets` entry expects the refusal)
  - check: `bash tests/scenarios/run.sh 19 06 14`

- [x] **T6** Run `jsdd validate` at the plan and implement skills' gate → AC-8
  - files: `skills/plan/SKILL.md`, `skills/implement/SKILL.md`, `skills/auto/SKILL.md` (pull-request step: stop with the problems when `jsdd pr` refuses), `tests/scenarios/19-spec-schema.sh`
  - The gate's advice points to the specify skill only for a draft spec (plan, Skills).
  - check: `bash tests/scenarios/run.sh 19 15`

- [x] **T7** Report problems from the post-edit hook → AC-12
  - files: `hooks/post-edit-status.sh`, `.github/scripts/smoke.sh`
  - check: `/bin/bash .github/scripts/smoke.sh`

- [x] **T8** Add the upgrade notice, the changelog's Upgrading note, and the constitution amendment → AC-13
  - files: `bin/jsdd` (`NOTICES`, `notice_spec_schema_1`), `CHANGELOG.md`, `specs/constitution.md` (Architecture checklist line, Amendments row, "19 scenarios"), `starters/specs/README.md` (command list, and the old rule if stated), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh`
  - The full suite, since this is the last task.

### A1 · Follow-up from verify round 1

- [x] **T9** Keep a problem's line whole when the bad value has a tab → AC-1, AC-7 (A1/G1)
  - files: `bin/jsdd` (`spec_problems`: `bad`), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`
  - Test first: a step with `status: a<TAB>b` that expects the whole text line and, with `--json`, a `value` that is not null.

- [x] **T10** Prove that empty and missing optional keys pass → AC-14 (A1/G2)
  - files: `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19`
  - A test only: the code already accepts them. One spec with the five optional keys empty, while ticketing is on, and one with none of them.

- [x] **T11** List an invalid spec as invalid in `jsdd next` and `next --json` → AC-15 (A1/G4)
  - files: `bin/jsdd` (`next_rows`, `next_up`, `next_json`, their comments), `docs/machine-output.md` (`jsdd.next/1`: `invalid[]`), `CHANGELOG.md` (the Unreleased entry), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 16 02 04 14`
  - Test first, the three steps of the amendment's test strategy. Every array in `next_rows` is keyed by the folder number (A1-5), so a repeated or missing `id` cannot touch another spec's row; an invalid `done` or `dropped` spec is not listed.
  - Time `jsdd status` before and after on a 200-spec fixture; over 10% slower goes in Deviations.

- [x] **T12** Say which keys are mandatory and which optional in the workflow guide → AC-16 (A1/G2)
  - files: `starters/specs/README.md` (frontmatter section: the table, `title` in the example, `jsdd next` among what an invalid spec changes), `specs/README.md` (this project's copy: `jsdd starter readme`), `CHANGELOG.md` (the Unreleased entry), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 12`

- [x] **T13** Cover an unknown status in the Gate's advice of the plan and implement skills → AC-8 (A1/G5)
  - files: `skills/plan/SKILL.md`, `skills/implement/SKILL.md`, `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 15`

### A2 · Follow-up from verify round 2

- [x] **T14** Read a frontmatter value with a tab as one column on the board, in `jsdd next`, and in `status --json` → AC-11, AC-15 (A2/G1)
  - files: `bin/jsdd` (`spec_facts` and its comment; `records`: the unknown-status warning through `known_status`), `docs/machine-output.md` (`invalid[]`: a tab as a space), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 16 14`
  - Test first: a step with `status: a<TAB>b` in one spec, a tab in the `title` of a valid one, a tab inside the `depends_on` list of another, the queue, and the warning for `draft<TAB>approved`, as the amendment's test strategy says.

### A3 · Follow-up from verify round 3

- [x] **T15** Skip an invalid spec with no `title` or no `id` as `invalid_spec` in the queue → AC-9 (A3/G1)
  - files: `bin/jsdd` (`queue_rows`; `records`: its three warnings name the folder number), `docs/machine-output.md` (`jsdd.queue/1`: the `id` of an entry), `tests/scenarios/19-spec-schema.sh`
  - check: `bash tests/scenarios/run.sh 19 06 08 09 14`
  - Test first: the step of the amendment's test strategy. The awk fills every empty column and keys the specs by their folder number.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 19` (ok), steps "a type and a status the kit does not know are reported with their allowed values, exit 1" and "a tab in a bad value does not cut the problem's line, in text or in JSON" (round 2) |
| AC-2 | pass | `bash tests/scenarios/run.sh 19` (ok), step "a missing key and an empty key are reported in every spec, when no ID is given" |
| AC-3 | pass | `bash tests/scenarios/run.sh 19` (ok), step "an ID that differs from the folder's is reported; with an ID, only that spec is checked" |
| AC-4 | pass | `bash tests/scenarios/run.sh 19` (ok), step s "updated must be a calendar date", "phase must be a whole number, or empty", "a block list is reported once…", "depends_on must be a one-line list of specs that exist", "with ticketing on, a tickets entry must be an issue reference…", "tickets_read must be a UTC time, quoted or not" |
| AC-5 | pass | `bash tests/scenarios/run.sh 19` (ok), step "valid specs pass, and a key the kit does not know is accepted" |
| AC-6 | pass | `bash tests/scenarios/run.sh 19` (ok), step "every spec of this repository is valid"; `jsdd validate` here prints `11 specs valid`, exit 0 |
| AC-7 | pass | `bash tests/scenarios/run.sh 19` (ok), steps "validate --json prints a jsdd.validate/1 document with the same problems and exit code as the text", "validate prints JSON only with --json, and docs/machine-output.md lists the schema", and the tab step (round 2) |
| AC-8 | pass | `bash tests/scenarios/run.sh 19` (ok), step "the plan and implement skills run jsdd validate at their gate, before they claim anything" (with the wording for an unknown status, round 2); manual run at verify, repeated in round 2 (2026-12-20) on the new wording: a fresh-context helper ran the plan skill, then the implement skill, on a spec with `status: banana` and a block list in `refs` in a throwaway project; each stopped at the Gate's `jsdd validate 001` (exit 1), listed both problems, suggested the specify skill or a fix by hand without doubt about which advice applies, claimed nothing, and left `git status --short` empty |
| AC-9 | pass | `bash tests/scenarios/run.sh 19` (ok), step s "past draft, a claim on an invalid spec is refused with its problems, for the spec and for a task", "jsdd pr refuses an invalid spec: the body, --title, and --ready", "jsdd auto run refuses an invalid spec before it starts anything, in text and in JSON", "the queue skips an invalid spec, so a loop never takes it"; scenario 14 step "an invalid entry makes the spec invalid: jsdd pr refuses it and names the entry"; and the three steps of T15: "the queue skips an invalid spec with no title or no id as invalid_spec, by its folder", "the board's warnings name a spec by its folder, never by a missing or repeated id", "once fixed, the queue takes them again" (round 4) |
| AC-10 | pass | `bash tests/scenarios/run.sh 19` (ok), step s "an invalid spec is still claimed while it is a draft, or its status is unknown, so it can be fixed" and "past draft, a claim on an invalid spec is refused…" |
| AC-11 | pass | `bash tests/scenarios/run.sh 19` (ok), step s "the board marks an invalid spec on its row and counts it; status --json says which specs are valid" and "a spec whose id is wrong or missing is marked by its folder"; scenarios 14 and 16 pin the added `valid` key; and the step "a tab in a frontmatter value does not shift the board, next, status --json, or the queue" (round 3) |
| AC-12 | pass | `/bin/bash .github/scripts/smoke.sh` (`smoke: ok`), step "edit hook reports a spec written with invalid frontmatter": exit 2 naming `status 'banana'` |
| AC-13 | pass | `bash tests/scenarios/run.sh 19` (ok), step s "the upgrade notice is shown once per clone, and only while a spec is invalid" and "the changelog entry has an Upgrading note, and the workflow guide lists the command" |
| AC-14 | pass | `bash tests/scenarios/run.sh 19` (ok), step "an optional key that is empty or missing is never a problem" |
| AC-15 | pass | `bash tests/scenarios/run.sh 19` (ok), steps "jsdd next lists an invalid spec once, as invalid, and in no other list; done and dropped ones are left out", "jsdd next reads a spec by its folder: a repeated or missing id touches no other spec's line", and "with only invalid specs unfinished, next does not say there is nothing actionable"; scenarios 16, 02, 04, and 14 pass with it; and the step "a tab in a frontmatter value does not shift the board, next, status --json, or the queue" (round 3) |
| AC-16 | pass | `bash tests/scenarios/run.sh 19` (ok), step "the workflow guide says which frontmatter keys are mandatory and which optional, with the form of each value" |
