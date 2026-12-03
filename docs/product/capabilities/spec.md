# Spec lifecycle and board (FR-SPEC)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-SPEC-01 · `jsdd new <type> <title>` with type feature, spike, or baseline creates `specs/NNN-slug/spec.md` from that type's template with status `draft` and prints its path; any other type is refused.

Last changed: 001 (2026-12-03)

- When `jsdd new <type> <title>` runs with type feature, spike, or baseline, the system shall create `specs/NNN-slug/spec.md` from that type's template with status `draft` and print its path; for any other type it shall refuse. (`bin/jsdd cmd_new`)

**Proven by:** AC-1: `bash tests/scenarios/run.sh 02 03`

## FR-SPEC-02 · A new spec gets the next free ID, reserved first, so IDs never collide across worktrees, nor across clones when claims are remote.

Last changed: 001 (2026-12-03)

- When a spec is created, the system shall reserve the next free ID first, so two worktrees never get the same ID, nor two clones when claims are remote (in local mode a clone sees another's IDs only once they reach the remote's main). (`bin/jsdd next_id, cmd_new`)

**Proven by:** AC-2: `bash tests/scenarios/run.sh 04 07`

## FR-SPEC-03 · A spec's status is one of draft, approved, planned, in-progress, done, blocked, dropped; the skills set it at the steps that say so, and `jsdd` warns on an unknown status.

Last changed: 001 (2026-12-03)

- A spec's status shall be one of draft, approved, planned, in-progress, done, blocked, and dropped; the skills set it by editing `status:` at the steps that say so (plan, implement, verify), and `bin/jsdd` warns on an unknown status and goes on. (`bin/jsdd STATUSES; skills/{plan,implement,verify}/SKILL.md`)

**Proven by:** AC-3: `bash tests/scenarios/run.sh 02`; AC-19: manual check, recorded in spec 001 Evidence

## FR-SPEC-04 · A task is a `- [ ] **Tn**` line in tasks.md (outside HTML comments), with an optional indented body and an optional `[P]` after its ID.

Last changed: 001 (2026-12-03)

- When reading tasks.md, the system shall treat each `- [ ] **Tn**` line outside HTML comments as a task, with its indented body and an optional `[P]` after the ID. (`bin/jsdd task_rows, task_body`)

**Proven by:** AC-4: `bash tests/scenarios/run.sh 10`

## FR-SPEC-05 · A task can start once every earlier task is done, except within a run of consecutive `[P]` tasks; `jsdd claim <ID> next` hands out the first free task, or the one the session already holds.

Last changed: 001 (2026-12-03)

- When `jsdd claim <ID> next` runs, the system shall hand out the first free task whose earlier tasks are all done (a run of consecutive `[P]` tasks may go in parallel), or the task the session already holds. (`bin/jsdd task_gates, pick_task, claim_task`)

**Proven by:** AC-5: `bash tests/scenarios/run.sh 02`

## FR-SPEC-06 · `jsdd done <ID> <Tn>` needs the session's claim on the task, runs its one check from the repository root, and ticks the task only when the check exits 0; a failing check, a ticked task, or a task with two checks is refused.

Last changed: 001 (2026-12-03)

- When `jsdd done <ID> <Tn>` runs, the system shall require the session's claim, run the task's one check from the repository root, and tick the task only when the check exits 0; it shall refuse a failing check, a ticked task, or a task with two checks. (`bin/jsdd cmd_done, task_check`)

**Proven by:** AC-6: `bash tests/scenarios/run.sh 02 10`

## FR-SPEC-07 · A `check: manual:` task is ticked only with `--manual "<note>"`, and the note is kept with the task.

Last changed: 001 (2026-12-03)

- When a task's check is `check: manual:`, the system shall tick it only with `--manual "<note>"` and keep the note with the task. (`bin/jsdd cmd_done`)

**Proven by:** AC-7: `bash tests/scenarios/run.sh 02 10`

## FR-SPEC-08 · After `jsdd freeze`, `done` refuses a task whose check differs from `checks.lock`; `freeze --accept Tn` needs a Deviation in plan.md naming the task.

Last changed: 001 (2026-12-03)

- While a spec's checks are frozen, the system shall refuse `done` on a task whose check differs from `checks.lock`, and `freeze --accept Tn` shall need a Deviation in plan.md naming the task. (`bin/jsdd cmd_freeze, cmd_done`)

**Proven by:** AC-8: `bash tests/scenarios/run.sh 06 10`

## FR-SPEC-09 · `jsdd done <ID> AC-n` ticks a baseline's acceptance criterion in spec.md only when its check passes, with the claim on the spec.

Last changed: 001 (2026-12-03)

- When `jsdd done <ID> AC-n` runs on a baseline spec, the system shall tick the acceptance criterion in spec.md only when its check passes, with the claim on the spec. (`bin/jsdd cmd_done`)

**Proven by:** AC-9: `bash tests/scenarios/run.sh 03`

## FR-SPEC-10 · `jsdd status` shows one row per spec (type, status, phase, progress, open questions, depends on, title, and the issues it lists when issue linking is on), counts specs by status, and shows "ready to verify" when every task of a planned or in-progress spec is ticked.

Last changed: 006 (2026-12-03)

- When `jsdd status` runs, the system shall show one row per spec (type, status, phase, progress, open questions, depends on, title, and, while ticketing is on, the issues it lists), a count by status, and "ready to verify" for a planned or in-progress spec whose tasks are all ticked. (`bin/jsdd records, spec_facts, board`)

**Proven by:** AC-10 (spec 001): `bash tests/scenarios/run.sh 02 01 04`; AC-7 (spec 006): `bash tests/scenarios/run.sh 14`

## FR-SPEC-11 · `jsdd status --write` saves the board and the coverage summary to `specs/STATUS.md`, without Next up, claims, or the mode.

Last changed: 001 (2026-12-03)

- When `jsdd status --write` runs, the system shall save the board and coverage summary to `specs/STATUS.md`, without Next up, claims, or the mode. (`bin/jsdd cmd_status`)

**Proven by:** AC-11: `bash tests/scenarios/run.sh 02 05`

## FR-SPEC-12 · `jsdd next` lists ready specs (in-progress, planned, approved, draft) with the command to run; a spec whose `depends_on` are not all done is listed as waiting, a parked spec is listed under "Waiting for you", and a blocked spec as blocked.

Last changed: 001 (2026-12-03)

- When `jsdd next` runs, the system shall list ready specs in the order in-progress, planned, approved, draft, each with the command to run, list a spec with unfinished `depends_on` as waiting, list a parked spec under "Waiting for you" instead of as ready, and list a blocked spec as blocked. (`bin/jsdd next_rows`)

**Proven by:** AC-12: `bash tests/scenarios/run.sh 02 04 03`

## FR-SPEC-13 · After a verification, `jsdd next` follows the report's Decision, and an amendment's new task takes away "ready to verify".

Last changed: 001 (2026-12-03)

- When a spec has a verify report, `jsdd next` shall follow its Decision, and a task added by an amendment shall take away "ready to verify". (`bin/jsdd records, next_rows`)

**Proven by:** AC-13: `bash tests/scenarios/run.sh 02`

## FR-SPEC-14 · `jsdd coverage` counts a requirement row as covered when a spec's `refs` name it, and as done when every covering spec that is not dropped is done, with totals per priority.

Last changed: 001 (2026-12-03)

- When `jsdd coverage` runs, the system shall count a requirement row as covered when a spec's `refs` name it and as done when every covering spec that is not dropped is done, with totals per priority. (`bin/jsdd spec_refs, coverage_rows, coverage_summary`)

**Proven by:** AC-14: `bash tests/scenarios/run.sh 02 12`

## FR-SPEC-15 · `jsdd suite <ID>` runs the full test command and records the result; a feature is not ready for review without a clean, committed pass on unchanged code.

Last changed: 001 (2026-12-03)

- When `jsdd suite <ID>` runs, the system shall run the full test command and record the result, and a feature shall not be ready for review without a clean, committed pass on unchanged code. (`bin/jsdd cmd_suite, suite_state, pr_ready`)

**Proven by:** AC-15: `bash tests/scenarios/run.sh 11`

## FR-SPEC-16 · `jsdd status --json` and `jsdd next --json` print the board and next as `jsdd.status/1` and `jsdd.next/1` documents, each spec entry with the issues it lists.

Last changed: 006 (2026-12-03)

- When `jsdd status --json` or `jsdd next --json` runs, the system shall print a `jsdd.status/1` or `jsdd.next/1` document whose spec entries carry the issues each spec lists (an empty list when ticketing is off or it lists none), as documented in `docs/machine-output.md`. (`bin/jsdd status_json, next_rows, next_json`)

**Proven by:** AC-16 (spec 001): `bash tests/scenarios/run.sh 09`; AC-8 (spec 006): `bash tests/scenarios/run.sh 14`

## FR-SPEC-17 · `/jsdd:implement` works through the tasks in one session: claim the next task, do it, run `jsdd done`, commit when asked, and take the next.

Last changed: 001 (2026-12-03)

- When `/jsdd:implement` runs, the session shall set the spec in-progress and, task by task, claim the next task, do it, run `jsdd done`, and commit when the user asks. (`skills/implement/SKILL.md`)

**Proven by:** AC-17: manual check, recorded in spec 001 Evidence

## FR-SPEC-18 · `/jsdd:verify` on a feature runs the `sdd-reviewer` in a fresh context beside its own checks, fills the Evidence table, runs `jsdd suite`, and writes `verify-report.md` with an outcome and a decision.

Last changed: 001 (2026-12-03)

- When `/jsdd:verify` runs on a feature, it shall run the `sdd-reviewer` in a fresh context beside its own checks, fill the Evidence table, run `jsdd suite`, and write `verify-report.md` with an outcome and a decision. (`skills/verify/SKILL.md, agents/sdd-reviewer.md`)

**Proven by:** AC-18: manual check, recorded in spec 001 Evidence

## History

| Date | Spec | Row | Change |
| --- | --- | --- | --- |
| 2026-12-03 | 001 | FR-SPEC-01 | adds |
| 2026-12-03 | 001 | FR-SPEC-02 | adds |
| 2026-12-03 | 001 | FR-SPEC-03 | adds |
| 2026-12-03 | 001 | FR-SPEC-04 | adds |
| 2026-12-03 | 001 | FR-SPEC-05 | adds |
| 2026-12-03 | 001 | FR-SPEC-06 | adds |
| 2026-12-03 | 001 | FR-SPEC-07 | adds |
| 2026-12-03 | 001 | FR-SPEC-08 | adds |
| 2026-12-03 | 001 | FR-SPEC-09 | adds |
| 2026-12-03 | 001 | FR-SPEC-10 | adds |
| 2026-12-03 | 001 | FR-SPEC-11 | adds |
| 2026-12-03 | 001 | FR-SPEC-12 | adds |
| 2026-12-03 | 001 | FR-SPEC-13 | adds |
| 2026-12-03 | 001 | FR-SPEC-14 | adds |
| 2026-12-03 | 001 | FR-SPEC-15 | adds |
| 2026-12-03 | 001 | FR-SPEC-16 | adds |
| 2026-12-03 | 001 | FR-SPEC-17 | adds |
| 2026-12-03 | 001 | FR-SPEC-18 | adds |
| 2026-12-03 | 006 | FR-SPEC-10 | modifies |
| 2026-12-03 | 006 | FR-SPEC-16 | modifies |
