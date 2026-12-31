# Spec lifecycle and board (FR-SPEC)

> How this area of the product works now. `docs/product/requirements.md` lists its rows in one line each; this document holds the detail. `/jsdd:verify` keeps it current: when a spec or baseline closes, its Capability changes are merged here. Edit it only through a spec.

## FR-SPEC-01 · `jsdd new <type> <title>` with type feature, fix, spike, or baseline creates `specs/NNN-slug/spec.md` from that type's template with status `draft` and prints its path; any other type is refused.

Last changed: 015 (2026-12-28)

- When `jsdd new <type> <title>` runs with type feature, fix, spike, or baseline, the system shall create `specs/NNN-slug/spec.md` from that type's template with status `draft` and print its path; for any other type it shall refuse and name the four types. (`bin/jsdd SPEC_TYPES, cmd_new`)

**Proven by:** AC-1: `bash tests/scenarios/run.sh 02 03`; AC-1 (spec 015): `bash tests/scenarios/run.sh 23 19`

## FR-SPEC-02 · A new spec gets the next free ID, reserved first, so IDs never collide across worktrees, nor across clones when claims are remote.

Last changed: 001 (2026-12-03)

- When a spec is created, the system shall reserve the next free ID first, so two worktrees never get the same ID, nor two clones when claims are remote (in local mode a clone sees another's IDs only once they reach the remote's main). (`bin/jsdd next_id, cmd_new`)

**Proven by:** AC-2: `bash tests/scenarios/run.sh 04 07`

## FR-SPEC-03 · A spec's status is one of draft, approved, planned, in-progress, done, blocked, dropped; the skills set it at the steps that say so, and a spec with an unknown status fails `jsdd validate` (since 011).

Last changed: 011 (2026-12-20)

- A spec's status shall be one of draft, approved, planned, in-progress, done, blocked, and dropped; the skills set it by editing `status:` at the steps that say so (plan, implement, verify), and `bin/jsdd` warns on an unknown status on the board, where the spec is still listed. (`bin/jsdd STATUSES; skills/{plan,implement,verify}/SKILL.md`)
- The kit shall treat a spec as invalid when its `type` is not one of the kit's spec types or its `status` is not one of the kit's statuses.

**Proven by:** AC-3: `bash tests/scenarios/run.sh 02`; AC-19: manual check, recorded in spec 001 Evidence; AC-1 (spec 011): `bash tests/scenarios/run.sh 19`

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

## FR-SPEC-08 · After `jsdd freeze`, `done` refuses a task whose check differs from `checks.lock`; `freeze --accept Tn` needs a Deviation naming the task, in plan.md or, for a fix, in its tasks.md.

Last changed: 015 (2026-12-28)

- While a spec's checks are frozen, the system shall refuse `done` on a task whose check differs from `checks.lock`, and `freeze --accept Tn` shall need a Deviation naming the task, in plan.md or, for a fix, in its tasks.md. (`bin/jsdd deviations_file, cmd_freeze, cmd_done`)

**Proven by:** AC-8: `bash tests/scenarios/run.sh 06 10`; AC-8 (spec 015): `bash tests/scenarios/run.sh 23`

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

## FR-SPEC-12 · `jsdd next` lists ready specs (in-progress, planned, approved, draft) with the command to run; a spec whose `depends_on` are not all done is listed as waiting, a parked spec is listed under "Waiting for you", and a blocked spec as blocked; a spec that fails `jsdd validate` and is not done or dropped is listed once, as invalid, with `jsdd validate <ID>` as the command to run, and in no other list (since 011).

Last changed: 015 (2026-12-28)

- When `jsdd next` runs, the system shall list ready specs in the order in-progress, planned, approved, draft, each with the command to run, list a spec with unfinished `depends_on` as waiting, list a parked spec under "Waiting for you" instead of as ready, and list a blocked spec as blocked. (`bin/jsdd next_rows`)
- While a spec is invalid and its status is not `done` or `dropped`, `jsdd next` shall not list it as ready, waiting, parked, or blocked; it shall list it once, as invalid, with `jsdd validate <ID>` as the command to run, whatever its status, a status the kit does not know included; and `next --json` shall list it the same way, as an added list, with no skill to run.
- For a fix, `jsdd next` shall name the implement skill while it is `draft` with no open markers, is `in-progress` with tasks left, or has repairs approved at a verification; the specify skill while it is `draft` with open markers; and the verify skill once every task is ticked; never the plan skill. Exception: a `draft` fix with a spec change approved at a verification is given the specify skill, then the implement skill, also once that change is made. (`bin/jsdd next_rows`)

**Proven by:** AC-12: `bash tests/scenarios/run.sh 02 04 03`; AC-15 (spec 011): `bash tests/scenarios/run.sh 19 16 02 04 14`; AC-9 (spec 015): `bash tests/scenarios/run.sh 23`

## FR-SPEC-13 · After a verification, `jsdd next` follows the report's Decision, and an amendment's new task takes away "ready to verify".

Last changed: 001 (2026-12-03)

- When a spec has a verify report, `jsdd next` shall follow its Decision, and a task added by an amendment shall take away "ready to verify". (`bin/jsdd records, next_rows`)

**Proven by:** AC-13: `bash tests/scenarios/run.sh 02`

## FR-SPEC-14 · `jsdd coverage` counts a requirement row as covered when a spec's `refs` name it, and as done when every covering spec that is not dropped is done, with totals per priority.

Last changed: 001 (2026-12-03)

- When `jsdd coverage` runs, the system shall count a requirement row as covered when a spec's `refs` name it and as done when every covering spec that is not dropped is done, with totals per priority. (`bin/jsdd spec_refs, coverage_rows, coverage_summary`)

**Proven by:** AC-14: `bash tests/scenarios/run.sh 02 12`

## FR-SPEC-15 · `jsdd suite <ID>` runs the full test command and records the result; a feature or a fix is not ready for review without a clean, committed pass on unchanged code.

Last changed: 015 (2026-12-28)

- When `jsdd suite <ID>` runs, the system shall run the full test command and record the result, and a feature or a fix shall not be ready for review without a clean, committed pass on unchanged code: without one it does not close, and `jsdd pr <ID> --ready` exits non-zero with the reason. (`bin/jsdd cmd_suite, suite_state, needs_suite, pr_ready`)

**Proven by:** AC-15: `bash tests/scenarios/run.sh 11`; AC-12 (spec 015): `bash tests/scenarios/run.sh 23`

## FR-SPEC-16 · `jsdd status --json` and `jsdd next --json` print the board and next as `jsdd.status/1` and `jsdd.next/1` documents, each spec entry with the issues it lists, whether its frontmatter is valid (status, since 011), the invalid specs as a list of their own (next, since 011), its claim and task claims as structured data, and, where next names a skill, an action with the skill and spec; status also carries the coverage summary.

Last changed: 011 (2026-12-20)

- When `jsdd status --json` or `jsdd next --json` runs, the system shall print a `jsdd.status/1` or `jsdd.next/1` document whose spec entries carry the issues each spec lists (an empty list when ticketing is off or it lists none), as documented in `docs/machine-output.md`. (`bin/jsdd status_json, next_rows, next_json`)
- When `jsdd status --json` runs, each spec entry shall also carry its claim as structured data (owner, since when, stale or not; none when unclaimed) and its task claims (task, owner, since when, stale or not, done or not). (`bin/jsdd status_json, claims_json, claim_obj`)
- When `jsdd status --json` runs in a project with a requirements file, the document shall also carry the coverage summary per priority (requirements, with a spec, done), the same counts as `jsdd coverage` with no filters; without a requirements file it shall carry none. (`bin/jsdd status_json, coverage_summary_json`)
- When an entry of `jsdd next --json`, or of the next steps inside `jsdd status --json`, names a skill to run, it shall also carry an action with the skill's name and the spec's ID; an entry that names no skill shall carry no action. (`bin/jsdd next_rows, next_json`)
- The `status --json` and `next --json` documents shall keep every existing field with its name, type, and meaning, and keep the schema numbers `jsdd.status/1` and `jsdd.next/1`. (`bin/jsdd status_json, next_json`)
- While a spec is invalid, `jsdd status` shall mark it as invalid on its row and count invalid specs, and `status --json` shall say whether each spec is valid, as an added field.
- While a spec is invalid and its status is not `done` or `dropped`, `jsdd next` shall not list it as ready, waiting, parked, or blocked; it shall list it once, as invalid, with `jsdd validate <ID>` as the command to run, whatever its status, a status the kit does not know included; and `next --json` shall list it the same way, as an added list, with no skill to run.

**Proven by:** AC-16 (spec 001): `bash tests/scenarios/run.sh 09`; AC-8 (spec 006): `bash tests/scenarios/run.sh 14`; AC-10, AC-11 (spec 009): `bash tests/scenarios/run.sh 16 14`; AC-11, AC-15 (spec 011): `bash tests/scenarios/run.sh 19 16 14`

## FR-SPEC-17 · Unless fresh contexts apply (FR-SPEC-38), `/jsdd:implement` works through the tasks in one session: claim the next task, do it, run `jsdd done`, commit when asked, and take the next.

Last changed: 013 (2026-12-22)

- While the context for tasks is `session` (FR-SPEC-38), the implement skill shall work through the tasks in one session: set the spec in-progress and, task by task, claim the next task, do it, run `jsdd done`, and commit when the user asks. (`skills/implement/SKILL.md`)

**Proven by:** AC-17 (spec 001): manual check, recorded in spec 001 Evidence; AC-9 (spec 013): `bash tests/scenarios/run.sh 21`, and the live runs recorded in spec 013 Evidence

## FR-SPEC-18 · `/jsdd:verify` on a feature runs the `sdd-reviewer` in a fresh context beside its own checks, fills the Evidence table, runs `jsdd suite`, and writes `verify-report.md` with an outcome and a decision.

Last changed: 001 (2026-12-03)

- When `/jsdd:verify` runs on a feature, it shall run the `sdd-reviewer` in a fresh context beside its own checks, fill the Evidence table, run `jsdd suite`, and write `verify-report.md` with an outcome and a decision. (`skills/verify/SKILL.md, agents/sdd-reviewer.md`)

**Proven by:** AC-18: manual check, recorded in spec 001 Evidence

## FR-SPEC-20 · `jsdd new fix <title>` creates a short spec for a small change, with a `tasks.md` but no `plan.md`, approved once, and turned into a feature under the same ID when it outgrows the track (type name per ND-01).

Last changed: 015 (2026-12-28)

- `jsdd new fix <title>` shall create a `draft` spec of type `fix`, in the same ID sequence as every other type, from a short template: Problem, Requirements, Acceptance criteria, Capability changes, and Changelog. Its tasks and their Deviations and evidence are in `tasks.md`; it has no `plan.md`, and no command or skill asks for one. (`bin/jsdd cmd_new, cmd_context; templates/fix.md, templates/fix-tasks.md`)
- When the specify skill proposes a fix, it shall write the spec and its tasks in one go, each task with exactly one check. (`skills/specify/SKILL.md`)
- The specify skill shall propose a fix when the work corrects or adjusts one behavior, needs no choice between real alternatives and no new dependency, and fits in at most three tasks, and a feature otherwise. It shall say which and why, and the person's choice wins. (`skills/specify/SKILL.md`)
- If a fix under way breaks one of those limits, then the implement skill shall stop, say which, and ask whether to make it a feature, and go on as a fix only when the person says so. Repairs from a verification do not count towards the three tasks. (`skills/implement/SKILL.md`)
- When a fix becomes a feature, it shall keep its ID, its text, and its ticked tasks, go back to `draft` with a changelog line that says why, and continue with the specify and plan skills like any feature. (`skills/{implement,verify,specify,plan}/SKILL.md`)

**Proven by:** AC-1, AC-2, AC-3, AC-10, AC-11 (spec 015): `bash tests/scenarios/run.sh 23`, and the live runs recorded in spec 015 Evidence

## FR-SPEC-21 · Each task of a fix spec carries a check, and `jsdd done` ticks it only when that check passes.

Last changed: 015 (2026-12-28)

- When the person runs the implement skill on a `draft` fix, that shall be their approval of its spec and tasks together: the skill shall record it in the changelog and set the status to `in-progress`. Verifying the fix is a step the person starts. (`skills/implement/SKILL.md`)
- If a fix has an open clarification marker, no task, or a task with no check, then the implement skill shall name what is missing and start nothing. (`skills/implement/SKILL.md`)
- Claiming a fix's tasks and ticking them shall work as for a feature: `jsdd done` ticks a task only when the session holds its claim and its check passes. (`bin/jsdd cmd_claim, cmd_done`)
- When the plan skill is run on a fix, it shall stop, say that a fix has no plan, and name the implement skill. (`skills/plan/SKILL.md`)
- A helper given a fix's task (FR-SPEC-24) shall get no `plan.md`, and the Deviations from `tasks.md`. (`skills/implement/SKILL.md, skills/implement/references/sdd-implementer.md`)

**Proven by:** AC-4, AC-5, AC-6, AC-7 (spec 015): `bash tests/scenarios/run.sh 23`, and the live runs recorded in spec 015 Evidence

## FR-SPEC-22 · `/jsdd:verify` on a fix spec runs its checks and the full suite, with a reviewer only when the fix changes a requirement row's behavior (ND-02).

Last changed: 015 (2026-12-28)

- When the verify skill runs on a fix, it shall check every acceptance criterion and record the evidence, and run the full suite (FR-SPEC-15). (`skills/verify/SKILL.md`)
- While a fix changes no requirement row's behavior (its Capability changes table is empty), the verify skill shall close it without a reviewer. While it does change one, the skill shall start the reviewer in a fresh context, on the acceptance criteria and the changed code only. (`skills/verify/SKILL.md, skills/verify/references/sdd-reviewer.md`)
- If verification of a fix finds a gap, then the skill shall report it and ask the person, as for a feature. An approved repair shall become a new task of the same fix, written and built with the implement skill, with no plan amendment. (`skills/verify/SKILL.md, skills/implement/SKILL.md`)
- If a repair for the same problem was built in any earlier round and the problem comes back, then the skill shall offer to change the spec, make the fix a feature, or drop the gap, and not another repair. A repair built before the spec changed that AC or R does not count. (`skills/verify/SKILL.md`)

**Proven by:** AC-12, AC-13, AC-14 (spec 015): `bash tests/scenarios/run.sh 23`, and the live runs recorded in spec 015 Evidence

## FR-SPEC-23 · A fix spec cites requirements, and counts in `jsdd coverage` and on the board like any other spec.

Last changed: 015 (2026-12-28)

- A fix shall cite at least one requirement row and tag its requirements with the rows, by the same rules as a feature. When no row describes the behavior, the specify skill shall add one. (`skills/specify/SKILL.md`)
- A fix shall count in `jsdd coverage`, appear on the board with its type, status, and progress, merge its capability changes when it closes, and close the issues it lists through its pull request, all as a feature does. (`bin/jsdd coverage_rows, cmd_pr; skills/verify/SKILL.md`)
- The README, the workflow guide, and the glossary shall describe the light track and say when to use a fix, a feature, or a `[meta]` commit. (`README.md, starters/specs/README.md, GLOSSARY.md`)

**Proven by:** AC-15, AC-16, AC-17 (spec 015): `bash tests/scenarios/run.sh 23`, and the live runs recorded in spec 015 Evidence

## FR-SPEC-24 · When fresh contexts apply (FR-SPEC-38), `/jsdd:implement` hands each task to a fresh context of its own, given the task, which refers to the parts of the plan and spec it needs, so the helper opens those itself (unit per ND-03, wording per DEC-19).

Last changed: 013 (2026-12-22)

- When the implement skill starts on a spec, it shall read the context once with `jsdd context`, tell the person which one applies and why, and keep it until it stops, even when the number of unfinished tasks falls below `fresh_from` on the way. (`skills/implement/SKILL.md`)
- When the skill is started for one named task, it shall do that task in the session unless the setting is `fresh`, since one task does not fill a context. (`skills/implement/SKILL.md`)
- While the context is `fresh`, the skill shall give each task to a new helper in a context of its own, one task per helper and one helper at a time. (`skills/implement/SKILL.md`)
- The skill shall give the helper its task as written, the notes above the task list, the plan's Deviations so far, and the paths of the constitution, `spec.md`, `plan.md`, and `tasks.md`. It shall tell the helper to open what the task refers to before it starts, and anything else in those documents only when it needs it. (`skills/implement/SKILL.md`)
- The plan skill shall give each task, amendment tasks included, a `refs:` line naming the plan sections and decisions it builds on, by their heading or ID, or `none` when its own text is enough. The acceptance criteria stay where they are, on the task's head line. (`skills/plan/SKILL.md`)
- When the reviewer reviews a plan, it shall raise a finding on a task that cannot be done from its own text and what it refers to, and on a reference that names nothing in the plan. (`skills/verify/references/sdd-reviewer.md`)
- If a task has no `refs:` line, then the skill shall tell its helper to read `plan.md` whole, so plans written before this version still work. (`skills/implement/SKILL.md`)
- The helper's instructions shall ship among the implement skill's files and name no client's feature without a neutral alternative, so every client that gets the skill gets them. (`skills/implement/references/sdd-implementer.md`)
- If the client cannot start a fresh context, then the skill shall say so and work through the tasks in the session. (`skills/implement/SKILL.md`)

**Proven by:** AC-10 to AC-14, AC-23 to AC-25, AC-29 (spec 013): `bash tests/scenarios/run.sh 21`, and the live runs recorded in spec 013 Evidence

## FR-SPEC-25 · When fresh contexts apply (FR-SPEC-38), the coordinating session claims tasks, hands them out, runs `jsdd done`, records deviations, and commits; it does not edit code itself, and a helper does only its task and reports back.

Last changed: 013 (2026-12-22)

- While the context is `fresh`, the coordinating session shall claim each task, hand it out, look at the changes against the task, run `jsdd done`, record deviations and new tasks, and commit when the user asks, or in a run after each task. It shall not edit the project's code itself. (`skills/implement/SKILL.md`)
- A helper shall do only its task, and shall not claim, release, or tick a task, commit, edit the spec's documents, edit in an unattended run the files a run may not edit, start another helper, or ask the person anything. (`skills/implement/references/sdd-implementer.md`)
- When a helper ends, it shall report the files it changed, the tests it added and ran with their results, every way the work differs from the plan, any new work it found, and what stopped it, if anything did. (`skills/implement/references/sdd-implementer.md`)
- If `jsdd done` fails, then the coordinator shall give the failing output to a new helper for another attempt, up to `jsdd budget attempts_per_task` attempts in every mode, and then treat the task as stuck (gate `implement.stuck`). It shall treat the task as stuck sooner only when the failure shows that no attempt could pass, because the check contradicts the plan or the spec, or asks for something neither has, and shall say so. (`skills/implement/SKILL.md`)
- If a helper reports that the plan is wrong, a decision is missing, or a person must act, then the coordinator shall handle it by the rule the skill already has for that case, before it hands out another task. (`skills/implement/SKILL.md`)
- While an unattended run is open, the protections on the session shall hold for its helpers too: the files a run may not edit, and the block on questions. (`hooks/protect-run-files.sh, hooks/pre-ask-park.sh`)
- While an unattended run is open, the coordinator shall check the run's budget before it hands out each task, and hand out none once it is spent. (`skills/implement/SKILL.md`)
- While an unattended run is open, the coordinator shall wait for its helper's report before it does anything else, for up to the run's wall-time budget for each helper, so the run never ends with a helper still working and no shorter limit of the client on background work stops a helper. (`bin/jsdd auto_run`)

**Proven by:** AC-10, AC-13, AC-15 to AC-17, AC-27, AC-28 (spec 013): `bash tests/scenarios/run.sh 21`, and the live runs recorded in spec 013 Evidence

## FR-SPEC-26 · `jsdd coverage --json` prints a `jsdd.coverage/1` document: one entry per requirement in scope (ID, priority, text, covering specs, done) and the per-priority counts, matching the text output for the same filters.

Last changed: 009 (2026-12-12)

- When `jsdd coverage --json` runs, the system shall print one `jsdd.coverage/1` document with one entry per requirement row in scope (its ID, priority, text, the specs that cover it with their status, and whether it is done) and the summary counts per priority, as the text output shows them. (`bin/jsdd cmd_coverage, coverage_json, coverage_summary_json`)
- When `jsdd coverage --json` runs with `--phase`, `--priority`, `--missing`, or requirement IDs or groups, the system shall list the same requirements and the same counts as the text output for the same arguments. (`bin/jsdd coverage_json`)
- If no requirement is in scope, then `jsdd coverage --json` shall print a document with no entries and exit 0; if the project has no requirements file, it shall report that as an error and exit 1. Both match the text command. (`bin/jsdd cmd_coverage`)
- `coverage` shall print JSON only when `--json` is given; `JSDD_OUTPUT=json` shall leave its text unchanged, because skills and hooks read it (DEC-20). (`bin/jsdd json_schema`)

**Proven by:** AC-1, AC-2, AC-12, AC-13 (spec 009): `bash tests/scenarios/run.sh 16`

## FR-SPEC-27 · `jsdd done --json` reports whether it ticked, the check that ran, its exit code, a capped tail of its output, and the output's total size; a manual check is reported as manual and nothing runs.

Last changed: 009 (2026-12-12)

- When `jsdd done <ID> <Tn> --json` or `jsdd done <ID> AC-n --json` runs a check, the system shall report whether it ticked, the check that ran, its exit code, the end of its output, and the output's total size, with the same exit code as the text command, and shall print nothing else on stdout. (`bin/jsdd cmd_done, done_report, json_wrap`)
- The end of a check's output in `done --json` shall be its last 200 lines, cut to their last 64 KB when those lines are longer, and the total size shall count all of the output. (`bin/jsdd done_report`)
- If the task's check is `manual:`, then `done --json` without `--manual` shall report the check as manual, run nothing, and not tick; with `--manual "<note>"` it shall tick as today and report the check as manual with the note. (`bin/jsdd cmd_done`)
- If `done --json` refuses before running a check (no claim, already ticked, more than one check, a frozen check that changed, an unknown task), then the system shall run nothing and report the refusal, with the same exit code as the text command. (`bin/jsdd cmd_done`)
- `done` shall print JSON only when `--json` is given; `JSDD_OUTPUT=json` shall leave its text unchanged (DEC-20). (`bin/jsdd json_schema`)

**Proven by:** AC-7, AC-8, AC-9, AC-12 (spec 009): `bash tests/scenarios/run.sh 16`

## FR-SPEC-28 · `jsdd validate [<ID>]` checks each spec's frontmatter: the mandatory keys (`id`, `title`, `type`, `status`, `updated`) present and not empty, `type` and `status` from the allowed lists, `id` matching the folder, and `updated` a date; and the optional keys (`phase`, `depends_on`, `refs`, `tickets`, `tickets_read`), which may be missing or empty, well formed when they have a value: every `depends_on` ID existing, and `refs` and `tickets` as one-line lists of well-formed entries. The workflow guide says which keys are mandatory and which optional. It lists every problem, each naming the file, the key, the bad value, and the allowed values, and exits non-zero when there is one.

Last changed: 011 (2026-12-20)

- When `jsdd validate` is run with a spec ID, the kit shall check that spec's frontmatter; without an ID, it shall check every spec in `specs/`.
- The mandatory keys are `id`, `title`, `type`, `status`, and `updated`: the kit shall treat a spec as invalid when any of them is missing or empty.
- The kit shall treat a spec as invalid when its `type` is not one of the kit's spec types or its `status` is not one of the kit's statuses.
- The kit shall treat a spec as invalid when its `id` differs from the ID its folder name starts with.
- The optional keys are `phase`, `depends_on`, `refs`, `tickets`, and `tickets_read`: the kit shall accept a spec in which any of them is missing or empty. When one of them has a value, the kit shall treat the spec as invalid when `phase` is not a whole number; when `depends_on`, `refs`, or `tickets` is not a one-line list; when an ID in `depends_on` names no spec; when an entry in `tickets` is not an issue reference of the configured ticketing system; or when `tickets_read` is not a UTC time, quoted or not. The kit shall also treat a spec as invalid when the mandatory `updated` is not a calendar date.
- The kit shall accept frontmatter keys it does not know.
- When `jsdd validate` finds problems, it shall list every one, each naming the file, the key, the bad value, and the allowed values or form, and exit non-zero; when it finds none, it shall exit 0.
- The workflow guide's description of the frontmatter shall say, for each key the kit checks, whether it is mandatory or optional, and the form of its value.

**Proven by:** AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-14, AC-16 (spec 011): `bash tests/scenarios/run.sh 19`

## FR-SPEC-29 · `jsdd validate --json` prints a `jsdd.validate/1` document: one entry per spec checked, with its problems, and an overall result; the schema is listed in `docs/machine-output.md`.

Last changed: 011 (2026-12-20)

- When `jsdd validate` is run with `--json`, the kit shall print a `jsdd.validate/1` document with one entry per spec checked, its problems, and an overall result, with the same exit codes as the text output.

**Proven by:** AC-7 (spec 011): `bash tests/scenarios/run.sh 19`

## FR-SPEC-30 · A spec that fails `jsdd validate` cannot move to the next stage: the plan and implement skills run it first and stop on a failure, and the commands that take a spec forward refuse it (the plan and implement skills, and `jsdd claim`, `jsdd pr`, and `jsdd auto run`, per DEC-22). This holds from the release that ships the check, with no warning-only release (DEC-21).

Last changed: 011 (2026-12-20)

- When the plan or implement skill starts on a spec, it shall run `jsdd validate` on that spec first and, if it fails, stop with its problems and change nothing.
- If a spec is invalid, then, except for the claims the next statement allows, `jsdd claim`, `jsdd pr`, and `jsdd auto run` on it shall refuse with a non-zero exit, name its problems, and point to `jsdd validate`; for those that have JSON output (`jsdd claim`, `jsdd auto run`), the refusal in `--json` shall carry the problems. An unattended loop shall not take an invalid spec.
- While an invalid spec's status is `draft`, or is not one of the kit's statuses, `jsdd claim` on it shall still succeed, so the specify skill can claim and fix it; the refusal of `jsdd claim` applies once the status is past draft.

**Proven by:** AC-9, AC-10 (spec 011): `bash tests/scenarios/run.sh 19 06 08 09 14`; AC-8 (spec 011): `bash tests/scenarios/run.sh 19 15`, and a manual run of the plan and implement skills on an invalid spec, recorded in spec 011 Evidence

## FR-SPEC-31 · The board and `jsdd next` show a spec that fails `jsdd validate` as invalid, and the post-edit hook reports its problems when a spec file is written.

Last changed: 011 (2026-12-20)

- While a spec is invalid, `jsdd status` shall mark it as invalid on its row and count invalid specs, and `status --json` shall say whether each spec is valid, as an added field.
- When a spec file is written in a session, the post-edit hook shall check that spec and report its problems, if any.
- While a spec is invalid and its status is not `done` or `dropped`, `jsdd next` shall not list it as ready, waiting, parked, or blocked; it shall list it once, as invalid, with `jsdd validate <ID>` as the command to run, whatever its status, a status the kit does not know included; and `next --json` shall list it the same way, as an added list, with no skill to run.

**Proven by:** AC-11, AC-15 (spec 011): `bash tests/scenarios/run.sh 19 16 14`; AC-12 (spec 011): `/bin/bash .github/scripts/smoke.sh`

## FR-SPEC-32 · The release that ships FR-SPEC-30 adds an upgrade notice and an `### Upgrading` note telling existing projects to run `jsdd validate`.

Last changed: 011 (2026-12-20)

- The release that ships the block on an invalid spec (FR-SPEC-30) shall add an upgrade notice telling existing projects to run `jsdd validate`, and an `### Upgrading` note naming what now blocks and how to fix the common problems.

**Proven by:** AC-13 (spec 011): `bash tests/scenarios/run.sh 19`

## FR-SPEC-33 · `jsdd init` can install an optional git hook that checks, with the rules of `jsdd validate`, the specs each commit adds or changes, and the docs carry a CI example that checks every spec, so specs edited outside an agent are checked too.

Last changed: 012 (2026-12-20)

- When `jsdd init` is run with the option for the commit check, the kit shall install in this clone a git hook that runs the commit check (R5) on each commit, and report it in init's output.
- When `jsdd init` is run without that option, the kit shall install no git hook and change none.
- When `jsdd init` is run with that option while the kit's own hook is already installed, the kit shall leave it as it is when it is current, and replace it with the current one otherwise, reporting which.
- If `jsdd init` is run with that option while the clone has a hook for the same git event that the kit did not install, or while the clone's git hooks are kept outside git's default hooks folder, then the kit shall change nothing, exit non-zero, say why, and print the command to add to the existing hook or hook manager. If the project is not a git repository, it shall change nothing, exit non-zero, and say why.
- The kit shall offer the commit check as a `jsdd` command: it checks, by the rules of `jsdd validate` (FR-SPEC-28), the frontmatter of each spec whose `spec.md` the commit in progress adds or changes, in the version being committed and not the version on disk.
- If the commit check finds a problem, then it shall list every problem as `jsdd validate` does (the file, the key, the bad value, and the allowed values or form), exit non-zero, and so stop the commit.
- When the commit in progress adds or changes no `spec.md`, the commit check shall print nothing in its text output and exit 0, whatever the state of the other specs and whether or not the project has any spec.
- If `jsdd` cannot be run when the kit's hook fires, then the hook shall let the commit through and print a warning that the specs were not checked, with how to make `jsdd` reachable.
- When `jsdd init` is run with that option and its dry-run option, the kit shall say what it would do about the hook (install, update, keep, or refuse) and change nothing.
- When the init skill sets up a project, it shall ask the person whether to install the commit check, and pass the option to `jsdd init` only when they say yes. While the commit check is already installed and current, it shall not ask, and shall keep the option, which then writes nothing. If `jsdd init` would refuse to install it, then the skill shall show the reason and the command to add in place of asking, and leave the option out.
- The kit's documentation shall carry a CI example that runs `jsdd validate` on every spec and fails the job when one is invalid: one ready GitHub Actions job, and the plain steps for any other CI system.
- The workflow guide shall describe the commit check: how to install it, that it is per clone, which specs it checks, what happens when `jsdd` cannot be run, which file to delete to remove it, and where the CI example is.

**Proven by:** AC-1 to AC-13 (spec 012): `bash tests/scenarios/run.sh 20`

## FR-SPEC-38 · A project chooses how `/jsdd:implement` runs tasks with `implement.context` in `specs/jsdd.yml`: `session` (the default), `fresh`, or `auto`, which means fresh contexts from `implement.fresh_from` unfinished tasks (default 8). `$SDD_CONTEXT` overrides it, and `jsdd context <ID>` says which applies and why, also with `--json`.

Last changed: 013 (2026-12-22)

- While neither the project nor the environment sets a context, the system shall use `session`, whatever the number of tasks and also when the `implement:` section has other keys. (`bin/jsdd resolve_context, cmd_context`)
- The system shall take the context from `$SDD_CONTEXT`, else `implement.context` in `specs/jsdd.yml`, else `session`. `session` and `fresh` apply as they are; `auto` means `fresh` when the spec has at least `fresh_from` unfinished tasks, else `session`. (`bin/jsdd resolve_context, cmd_context`)
- When `jsdd context <ID>` runs, the system shall print whether the spec's tasks run in `session` or `fresh`, the setting that decided it and where it came from, the number of unfinished tasks, which of them are routine, and the light model with where it came from, or that there is none. With `--json` it shall print the same as a documented `jsdd.context/1` document. (`bin/jsdd resolve_context, cmd_context`)
- If `$SDD_CONTEXT` has a value that is not `session`, `auto`, or `fresh`, or `specs/jsdd.yml` is invalid, then the system shall use `session` and say why. (`bin/jsdd resolve_context, cmd_context`)
- If a spec has no task list, then `jsdd context` shall say so and exit non-zero. (`bin/jsdd resolve_context, cmd_context`)
- While the context setting is `session` and the project sets `fresh_from` or `light_model`, `jsdd context` shall say that those keys have no effect. (`bin/jsdd resolve_context, cmd_context`)
- `jsdd auto run` shall pass the context and light-model overrides of its environment on to the session it starts. The `cloud` profile shall set neither, so a cloud run follows the project's setting unless its environment says otherwise. (`bin/jsdd auto_run`)
- The workflow guide shall describe the section, its defaults, the overrides, and the routine mark, say that the light model must be a name the client accepts for a helper, and say which settings reach a run in a fresh clone. The changelog shall say that everyone on a project needs the new version before the section is committed, because an older one reports the config as invalid. (`starters/specs/README.md, CHANGELOG.md`)

**Proven by:** AC-1 to AC-7, AC-22, AC-26 (spec 013): `bash tests/scenarios/run.sh 21`

## FR-SPEC-39 · A plan can mark a task `routine: yes`, and when fresh contexts apply, the first attempt at such a task runs on the light model, when one is set (`$SDD_LIGHT_MODEL`, `git config jsdd.lightModel`, or `implement.light_model`); every other attempt runs on the session's own model. Before the first task, the skill checks that the client accepts the light model, and says so when it does not.

Last changed: 013 (2026-12-22)

- A task may carry the line `routine: yes`. A task without it is not routine. (`bin/jsdd task_routine`)
- The plan skill shall mark a task routine only when the plan leaves no design choice in it and its check would catch a wrong result, and the reviewer shall raise a finding on a mark that does not meet this. (`skills/plan/SKILL.md, skills/verify/references/sdd-reviewer.md`)
- The system shall take the light model from `$SDD_LIGHT_MODEL`, else `git config jsdd.lightModel`, else `implement.light_model` in `specs/jsdd.yml`, else none, and print it as written: the kit keeps no list of models, since each client has its own. (`bin/jsdd resolve_context, cmd_context`)
- While the context is `fresh` and a light model is set, the skill shall ask for that model for the first attempt at a routine task. Every other task, and every later attempt, shall use the session's own model. (`skills/implement/SKILL.md`)
- If no light model is set, or the client cannot choose a helper's model, then routine tasks shall run on the session's own model. (`skills/implement/SKILL.md`)
- While the context is `fresh`, a light model is set, and an unfinished task is routine, the skill shall check, before it claims a task, that the client can start a helper on that model: against the client's own list of models for helpers, or, where it has none, by starting a helper on it that does nothing. It shall not judge the name from memory. (`skills/implement/SKILL.md`)
- If that check fails, then the skill shall name the value, where it was set, and the models the client accepts when it lists them. With a person present it shall ask whether to stop and fix the setting or go on with the session's own model; in an unattended run it shall go on with the session's own model and say so in the run's report. (`skills/implement/SKILL.md`)

**Proven by:** AC-18 to AC-21, AC-30 to AC-32 (spec 013): `bash tests/scenarios/run.sh 21`, and the live runs recorded in spec 013 Evidence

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
| 2026-12-12 | 009 | FR-SPEC-16 | modifies |
| 2026-12-12 | 009 | FR-SPEC-26 | adds |
| 2026-12-12 | 009 | FR-SPEC-27 | adds |
| 2026-12-20 | 011 | FR-SPEC-03 | modifies |
| 2026-12-20 | 011 | FR-SPEC-12 | modifies |
| 2026-12-20 | 011 | FR-SPEC-16 | modifies |
| 2026-12-20 | 011 | FR-SPEC-28 | adds |
| 2026-12-20 | 011 | FR-SPEC-29 | adds |
| 2026-12-20 | 011 | FR-SPEC-30 | adds |
| 2026-12-20 | 011 | FR-SPEC-31 | adds |
| 2026-12-20 | 011 | FR-SPEC-32 | adds |
| 2026-12-20 | 012 | FR-SPEC-33 | adds |
| 2026-12-22 | 013 | FR-SPEC-17 | modifies |
| 2026-12-22 | 013 | FR-SPEC-24 | adds |
| 2026-12-22 | 013 | FR-SPEC-25 | adds |
| 2026-12-22 | 013 | FR-SPEC-38 | adds |
| 2026-12-22 | 013 | FR-SPEC-39 | adds |
| 2026-12-28 | 015 | FR-SPEC-01 | modifies |
| 2026-12-28 | 015 | FR-SPEC-08 | modifies |
| 2026-12-28 | 015 | FR-SPEC-12 | modifies |
| 2026-12-28 | 015 | FR-SPEC-15 | modifies |
| 2026-12-28 | 015 | FR-SPEC-20 | adds |
| 2026-12-28 | 015 | FR-SPEC-21 | adds |
| 2026-12-28 | 015 | FR-SPEC-22 | adds |
| 2026-12-28 | 015 | FR-SPEC-23 | adds |
