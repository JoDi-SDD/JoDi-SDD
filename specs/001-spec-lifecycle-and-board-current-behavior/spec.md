---
id: 001
title: "Spec lifecycle and board: current behavior"
type: baseline
status: done
phase: 0
depends_on: []
refs: ["PLAN.md: Baseline: Spec lifecycle and board", "FR-SPEC-01", "FR-SPEC-02", "FR-SPEC-03", "FR-SPEC-04", "FR-SPEC-05", "FR-SPEC-06", "FR-SPEC-07", "FR-SPEC-08", "FR-SPEC-09", "FR-SPEC-10", "FR-SPEC-11", "FR-SPEC-12", "FR-SPEC-13", "FR-SPEC-14", "FR-SPEC-15", "FR-SPEC-16", "FR-SPEC-17", "FR-SPEC-18"]
updated: 2026-12-03
---

# 001 · Spec lifecycle and board: current behavior

<!--
A baseline records what an area of an existing product already does, so the requirements it covers count as done
without being built again. It is written by /jsdd:baseline from a survey of the code, confirmed by the user, and
closed by /jsdd:verify once every acceptance criterion's check passes. It describes the code as it is today: a bug
found along the way is a finding (a BACKLOG item or a new spec), never a requirement here.
Progress counts the checkboxes in Acceptance criteria. Each is ticked only by `jsdd done 001 AC-n`, which runs its check.
-->

## Area

The spec lifecycle and the progress board: creating specs, their statuses and transitions, ticking tasks and acceptance criteria on a passing check, the board (`jsdd status`, `specs/STATUS.md`), and requirement coverage (`jsdd coverage`).

Code: `skills/{specify,plan,implement,verify,status}/`, `agents/sdd-reviewer.md`, `templates/`, and the lifecycle commands in `bin/jsdd` (`new`, `status`, `done`, `coverage`, `next`, and the status transitions).

Prompted by PLAN.md Phase 0 "Baseline: Spec lifecycle and board", ahead of Phase 1: a light track for small changes (FR-SPEC-20 to 23) and a fresh context for each task (FR-SPEC-24, FR-SPEC-25).

## Current behavior

- **R1** (FR-SPEC-01) When `jsdd new <type> <title>` runs with type feature, spike, or baseline, the system shall create `specs/NNN-slug/spec.md` from that type's template with status `draft` and print its path; for any other type it shall refuse. (`bin/jsdd cmd_new`)
- **R2** (FR-SPEC-02) When a spec is created, the system shall reserve the next free ID first, so two worktrees never get the same ID, nor two clones when claims are remote (in local mode a clone sees another's IDs only once they reach the remote's main). (`bin/jsdd next_id, cmd_new`)
- **R3** (FR-SPEC-03) A spec's status shall be one of draft, approved, planned, in-progress, done, blocked, and dropped; the skills set it by editing `status:` at the steps that say so (plan, implement, verify), and `bin/jsdd` warns on an unknown status and goes on. (`bin/jsdd STATUSES; skills/{plan,implement,verify}/SKILL.md`)
- **R4** (FR-SPEC-04) When reading tasks.md, the system shall treat each `- [ ] **Tn**` line outside HTML comments as a task, with its indented body and an optional `[P]` after the ID. (`bin/jsdd task_rows, task_body`)
- **R5** (FR-SPEC-05) When `jsdd claim <ID> next` runs, the system shall hand out the first free task whose earlier tasks are all done (a run of consecutive `[P]` tasks may go in parallel), or the task the session already holds. (`bin/jsdd task_gates, pick_task, claim_task`)
- **R6** (FR-SPEC-06) When `jsdd done <ID> <Tn>` runs, the system shall require the session's claim, run the task's one check from the repository root, and tick the task only when the check exits 0; it shall refuse a failing check, a ticked task, or a task with two checks. (`bin/jsdd cmd_done, task_check`)
- **R7** (FR-SPEC-07) When a task's check is `check: manual:`, the system shall tick it only with `--manual "<note>"` and keep the note with the task. (`bin/jsdd cmd_done`)
- **R8** (FR-SPEC-08) While a spec's checks are frozen, the system shall refuse `done` on a task whose check differs from `checks.lock`, and `freeze --accept Tn` shall need a Deviation in plan.md naming the task. (`bin/jsdd cmd_freeze, cmd_done`)
- **R9** (FR-SPEC-09) When `jsdd done <ID> AC-n` runs on a baseline spec, the system shall tick the acceptance criterion in spec.md only when its check passes, with the claim on the spec. (`bin/jsdd cmd_done`)
- **R10** (FR-SPEC-10) When `jsdd status` runs, the system shall show one row per spec (type, status, phase, progress, open questions, depends on, title), a count by status, and "ready to verify" for a planned or in-progress spec whose tasks are all ticked. (`bin/jsdd records, spec_facts, board`)
- **R11** (FR-SPEC-11) When `jsdd status --write` runs, the system shall save the board and coverage summary to `specs/STATUS.md`, without Next up, claims, or the mode. (`bin/jsdd cmd_status`)
- **R12** (FR-SPEC-12) When `jsdd next` runs, the system shall list ready specs in the order in-progress, planned, approved, draft, each with the command to run, list a spec with unfinished `depends_on` as waiting, list a parked spec under "Waiting for you" instead of as ready, and list a blocked spec as blocked. (`bin/jsdd next_rows`)
- **R13** (FR-SPEC-13) When a spec has a verify report, `jsdd next` shall follow its Decision, and a task added by an amendment shall take away "ready to verify". (`bin/jsdd records, next_rows`)
- **R14** (FR-SPEC-14) When `jsdd coverage` runs, the system shall count a requirement row as covered when a spec's `refs` name it and as done when every covering spec that is not dropped is done, with totals per priority. (`bin/jsdd spec_refs, coverage_rows, coverage_summary`)
- **R15** (FR-SPEC-15) When `jsdd suite <ID>` runs, the system shall run the full test command and record the result, and a feature shall not be ready for review without a clean, committed pass on unchanged code. (`bin/jsdd cmd_suite, suite_state, pr_ready`)
- **R16** (FR-SPEC-16) When `jsdd status --json` or `jsdd next --json` runs, the system shall print a `jsdd.status/1` or `jsdd.next/1` document. (`bin/jsdd status_json, next_json`)
- **R17** (FR-SPEC-17) When `/jsdd:implement` runs, the session shall set the spec in-progress and, task by task, claim the next task, do it, run `jsdd done`, and commit when the user asks. (`skills/implement/SKILL.md`)
- **R18** (FR-SPEC-18) When `/jsdd:verify` runs on a feature, it shall run the `sdd-reviewer` in a fresh context beside its own checks, fill the Evidence table, run `jsdd suite`, and write `verify-report.md` with an outcome and a decision. (`skills/verify/SKILL.md, agents/sdd-reviewer.md`)

## Acceptance criteria

- [x] **AC-1** Given a new repository, when a feature and a baseline spec are created, then each spec folder exists and the board lists it · check: `bash tests/scenarios/run.sh 02 03` → R1
- [x] **AC-2** Given two worktrees or clones, when each creates a spec, then the IDs differ · check: `bash tests/scenarios/run.sh 04 07` → R2
- [x] **AC-3** Given a feature spec set to draft, planned, in-progress, approved, blocked, and done in turn, when `jsdd next` runs, then it gives the next step that fits each status · check: `bash tests/scenarios/run.sh 02` → R3
- [x] **AC-4** Given tasks with bodies, `[P]` markers, and commented-out lines, when they are read, then only real tasks count, with checks from their bodies · check: `bash tests/scenarios/run.sh 10` → R4
- [x] **AC-5** Given ordered and `[P]` tasks, when sessions claim next, then tasks go out in order and `[P]` tasks go to different sessions · check: `bash tests/scenarios/run.sh 02` → R5
- [x] **AC-6** Given a claimed task, when its check fails, passes, or there are two checks, then it is ticked only on a single passing check · check: `bash tests/scenarios/run.sh 02 10` → R6
- [x] **AC-7** Given a manual-check task, when `done` runs without and with `--manual`, then it is ticked only with a note, which is kept · check: `bash tests/scenarios/run.sh 02 10` → R7
- [x] **AC-8** Given frozen checks, when a check changes, then `done` refuses it until `freeze --accept` with a Deviation · check: `bash tests/scenarios/run.sh 06 10` → R8
- [x] **AC-9** Given a baseline spec, when `done AC-n` runs, then the criterion is ticked only by its passing check · check: `bash tests/scenarios/run.sh 03` → R9
- [x] **AC-10** Given specs in several states, when `jsdd status` runs, then the board shows each row and "ready to verify" when all tasks are ticked · check: `bash tests/scenarios/run.sh 02 01 04` → R10
- [x] **AC-11** Given a board, when `status --write` runs, then STATUS.md holds the board but not the mode · check: `bash tests/scenarios/run.sh 02 05` → R11
- [x] **AC-12** Given specs with and without finished dependencies, when `jsdd next` runs, then a ready spec is listed with its command and a spec with unfinished dependencies waits · check: `bash tests/scenarios/run.sh 02 04 03` → R12
- [x] **AC-13** Given a verify report with each Decision, when `jsdd next` runs, then it names the right skill, and an amendment's task reopens the spec · check: `bash tests/scenarios/run.sh 02` → R13
- [x] **AC-14** Given specs that cite requirement rows, when they close, then `jsdd coverage` counts the rows as done · check: `bash tests/scenarios/run.sh 02 12` → R14
- [x] **AC-15** Given a feature, when the suite has not passed on its current code, then it is not ready for review · check: `bash tests/scenarios/run.sh 11` → R15
- [x] **AC-16** Given a project, when `status --json` and `next --json` run, then each prints one JSON document with a `schema` field · check: `bash tests/scenarios/run.sh 09` → R16
- [x] **AC-17** Given a planned spec, when `/jsdd:implement` runs, then it claims, does, and ticks each task in turn in the one session · check: manual: read `skills/implement/SKILL.md` steps 1 to 3 and confirm the loop → R17 · checked: Claude read skills/implement/SKILL.md: step 1 (l.34-35) sets planned to in-progress; step 2 (l.42-47) claims with claim next, runs jsdd done, commits [ID] Tn only when asked, then claims the next task, all in one session (2026-12-03)
- [x] **AC-18** Given a feature with ticked tasks, when `/jsdd:verify` runs, then it launches the reviewer, fills Evidence, runs `jsdd suite`, and writes `verify-report.md` · check: manual: read `skills/verify/SKILL.md` §2a and §2d and `agents/sdd-reviewer.md` verify mode → R18 · checked: Claude read skills/verify/SKILL.md 2a (l.39-43: sdd-reviewer in verify mode alongside its own AC checks, Evidence rows, jsdd suite) and 2d (l.54-64: verify-report.md with Outcome and Decision), and agents/sdd-reviewer.md Verify mode (2026-12-03)
- [x] **AC-19** Given the plan, implement, and verify skills, when each reaches a step that changes status, then it sets `status:` itself · check: manual: read the status steps of `skills/{plan,implement,verify}/SKILL.md` → R3 · checked: Claude read the status steps: plan.md l.61 (planned), l.68 and l.79 (amend mode: draft, planned, in-progress); implement l.26 (draft on an autonomous spec change) and l.35 (in-progress); verify l.62-64 (approved, draft, blocked) and l.97 (done). Each skill edits status: itself (2026-12-03)

## Findings

- **Status edits contradict the constitution.** The Architecture checklist says skills change status only through `jsdd` subcommands, but none exists: `skills/{plan,implement,verify}/SKILL.md` edit `status:` by hand, and `bin/jsdd` enforces no transitions (it only warns on an unknown status). R3 records the hand edits as they are. Owner: the hand edits are intended. Went to: `specs/constitution.md`, checklist rule reworded to cover checkboxes and claims only (amendment 2026-12-03).
- **Progress counts sub-checkboxes.** `spec_facts` counts every `- [ ]` / `- [x]` line in tasks.md, sub-bullets in a task body included, while "all tasks done" looks only at `**Tn**` lines, so a board can show `1/2 ready to verify`. Owner: a bug; progress should count only `**Tn**` tasks (and `**AC-n**` in a baseline). Went to: BACKLOG.md "Next".
- **`claim` and `done` ignore the spec's status.** On a draft spec a task can be claimed and ticked, and `done` then says "next: /jsdd:verify". Owner: decide it in the plan of the spec for FR-SPEC-25, whose coordinator calls `done`. Went to: BACKLOG.md ND-03.
- **YAML block lists are ignored.** `refs` and `depends_on` are read only as one-line lists (`fm`); a block list is dropped silently, so coverage shows the rows uncovered. Went to: BACKLOG.md "Next" (warn on a block list).
- **Unknown `depends_on`.** A `depends_on` naming a spec that does not exist leaves the spec waiting forever, with no warning. Went to: BACKLOG.md "Next".
- **Untested behavior.** No scenario covers: refusal of an unknown `new` type; the unknown-status warning; `coverage --phase/--priority/--missing`; title escaping in `new`; `done` on a task with no check; `done AC-n` refused on a non-baseline spec; next's spike, baseline, and open-questions hints; a title containing `check:` being read as a check. Went to: BACKLOG.md "Next" (scenario steps).
- **Code that assumes today's spec types** (for the Phase 1 plans, ND-01 and ND-02): only `type = feature` needs a full-suite pass (`pr_ready`, `cmd_pr`, the run result), so a new type would skip it silently; `freeze --accept` looks for Deviations only in plan.md; `done Tn` needs tasks.md while the board reads spec.md when there is none; `done AC-n` works only on baselines; the type list is hard-coded in `cmd_new` and next's hints. Went to: BACKLOG.md ND-01 and ND-02, for the Phase 1 plans.
- **Edge cases no R records** (from the verify review): `done --manual` ticks a task that has no check at all; a `depends_on` naming a dropped spec waits forever; `[P]` anywhere in a task's title counts; "ready to verify" also counts tasks whose claim is done but not ticked, and shows for a spec whose tasks.md has no tasks; an already-ticked task whose claim is not marked done exits 0. Went to: BACKLOG.md "Next" (lifecycle edge cases).
- **Partly proven criteria** (from the verify review): AC-1, AC-3, AC-11, AC-12, and AC-16 were narrowed to what their scenarios check. Not tested: a spike and the `draft` status from `new`; the board's Status column per status; coverage, Next up, and claims in STATUS.md; next's order and parked specs; the exact JSON schema names; `done` without the claim or on a ticked task; coverage with several or dropped specs; `pr --ready` on a spec that is not done or is parked. Went to: BACKLOG.md "Next" (scenario steps).
- **This baseline's own review step.** `/jsdd:baseline` step 3 shows the candidate rows only in the conversation, so the owner reviews something that is not in any file. Went to: BACKLOG.md "Next" (write the candidates into the draft spec first, and ask the owner to review the file).

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `run.sh 02 03`: scenarios: 2 ok |
| AC-2 | pass | `run.sh 04 07`: 2 ok |
| AC-3 | pass | `run.sh 02`: 1 ok |
| AC-4 | pass | `run.sh 10`: 1 ok |
| AC-5 | pass | `run.sh 02`: 1 ok |
| AC-6 | pass | `run.sh 02 10`: 2 ok |
| AC-7 | pass | `run.sh 02 10`: 2 ok |
| AC-8 | pass | `run.sh 06 10`: 2 ok |
| AC-9 | pass | `run.sh 03`: 1 ok |
| AC-10 | pass | `run.sh 02 01 04`: 3 ok |
| AC-11 | pass | `run.sh 02 05`: 2 ok |
| AC-12 | pass | `run.sh 02 04 03`: 3 ok |
| AC-13 | pass | `run.sh 02`: 1 ok |
| AC-14 | pass | `run.sh 02 12`: 2 ok |
| AC-15 | pass | `run.sh 11`: 1 ok |
| AC-16 | pass | `run.sh 09`: 1 ok |
| AC-17 | pass | Manual, Claude: `skills/implement/SKILL.md` step 1 sets in-progress; step 2 claims next, runs `jsdd done`, commits only when asked, loops |
| AC-18 | pass | Manual, Claude: `skills/verify/SKILL.md` 2a launches the reviewer, fills Evidence, runs `jsdd suite`; 2d writes `verify-report.md` with Outcome and Decision |
| AC-19 | pass | Manual, Claude: plan l.61, 68, 79; implement l.26, 35; verify l.62-64, 97 each set `status:` by hand |

## Changelog

- 2026-12-03 Created.
- 2026-12-03 Current behavior confirmed by the owner (18 rows, FR-SPEC-01 to 18); findings settled. Ready for `/jsdd:verify 001`.
- 2026-12-03 Verify review: R2, R3, R12 (and rows FR-SPEC-02, 03, 12) reworded to match the code; AC-1, AC-3, AC-11, AC-12, AC-16 narrowed to what their scenarios check; AC-19 added for the skills' status steps; findings completed. All 19 criteria pass.
- 2026-12-03 Closed: verified, rows FR-SPEC-01 to 18 merged into `docs/product/capabilities/spec.md`.
