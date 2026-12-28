# 015 · Tasks: A light track for small changes

Notes for every task:

- `bin/jsdd` stays bash 3.2 and POSIX awk, and passes `shellcheck -S warning`.
- Scenario 23 is `tests/scenarios/23-light-track.sh`, in the style of scenario 21 (`step`, `expect`, `refuses`, `says`). Each task adds its steps first, sees them fail, then makes them pass.
- Skill text names a skill as "the implement skill (`/jsdd:implement`)" and a helper as DEC-19 says; `.github/scripts/check-skills.sh` must pass after any change under `skills/`.
- Features, spikes, and baselines behave as before.

## Tasks

- [x] **T1** Add the fix type and its templates → AC-1, AC-2
  - files: `bin/jsdd` (`SPEC_TYPES`, `cmd_new`, usage), `templates/fix.md`, `templates/fix-tasks.md`, `CONTRIBUTING.md` (the `templates/` row), `tests/scenarios/19-spec-schema.sh`, `tests/scenarios/23-light-track.sh` (new)
  - refs: "The type and its templates", D1, D3, D6
  - check: `bash tests/scenarios/run.sh 23 19 13`
  - The scenario also checks that the template has only the sections the design lists, and that a new fix passes `jsdd validate`.

- [x] **T2** Name the right next step for a fix → AC-9, AC-14, AC-2
  - files: `bin/jsdd` (`next_rows`, `records` comments, `cmd_context`), `tests/scenarios/23-light-track.sh`
  - refs: "What to run next", D5
  - check: `bash tests/scenarios/run.sh 23 02 21`
  - Cover every row of the design's table, the blocked fix, and `next --json`'s action.

- [x] **T3** Hold a fix to the suite, and read its Deviations from tasks.md → AC-6, AC-8, AC-12, AC-16, AC-2
  - files: `bin/jsdd` (`deviations_file`, `needs_suite`, `cmd_freeze`, `pr_ready`, `cmd_pr`), `tests/scenarios/23-light-track.sh`
  - refs: "Deviations, suite, and pull request", D3
  - check: `bash tests/scenarios/run.sh 23 11 06 14`
  - The scenario takes one fix from `draft` to `done` without a `plan.md`: claim, a failing and a passing check, the suite, the board, coverage, a merged capability change, and `Closes` in the pull request text. A second fix has an empty Capability changes table and passes `jsdd capabilities --check`.

- [x] **T4** Skip fixes in unattended runs, with a reason → AC-18
  - files: `bin/jsdd` (`queue_rows`), `docs/machine-output.md`, `skills/auto/SKILL.md` (step 1, Type), `tests/scenarios/23-light-track.sh`
  - refs: "The queue"
  - check: `bash tests/scenarios/run.sh 23 08 09`

- [x] **T5** Teach the specify skill to propose and write a fix → AC-3, AC-15
  - files: `skills/specify/SKILL.md`, `tests/scenarios/23-light-track.sh`
  - refs: "The specify skill", "The type and its templates", "The implement skill" (Modes), D1, D3, D6, D7
  - check: `bash tests/scenarios/run.sh 23 15`
  - From this task on, the scenario runs `check-skills.sh` on the kit.
  - Leave out how a fix becomes a feature: T8 adds that.

- [x] **T6** Let the implement skill approve, build, and repair a fix → AC-4, AC-5, AC-10, AC-14
  - files: `skills/implement/SKILL.md`, `skills/implement/references/sdd-implementer.md`, `agents/sdd-implementer.md` (by `sync-agents.sh`), `bin/jsdd` (`GATES` descriptions), `tests/scenarios/23-light-track.sh`
  - refs: "The implement skill", D3, D4, D5, D7
  - check: `bash tests/scenarios/run.sh 23 21 15 05`
  - Leave out how a fix becomes a feature (Limits stops and asks; the change of type itself is T8's): T8 adds that.

- [x] **T7** Verify a fix, with a reviewer only when behavior changes → AC-12, AC-13, AC-14
  - files: `skills/verify/SKILL.md`, `skills/verify/references/sdd-reviewer.md`, `agents/sdd-reviewer.md` (by `sync-agents.sh`), `skills/status/SKILL.md`, `templates/verify-report.md`, `tests/scenarios/23-light-track.sh`
  - refs: "The verify skill", "The implement skill" (Modes), D2, D5, D7
  - check: `bash tests/scenarios/run.sh 23 21 15`
  - Leave out how a fix becomes a feature: T8 adds that.

- [x] **T8** Let a fix become a feature, and stop the plan skill on a fix → AC-7, AC-11
  - files: `skills/plan/SKILL.md`, `skills/implement/SKILL.md`, `skills/verify/SKILL.md`, `skills/specify/SKILL.md`, `tests/scenarios/23-light-track.sh`
  - refs: "Growing into a feature", "The specify skill", "The implement skill", "The verify skill", D3
  - check: `bash tests/scenarios/run.sh 23 21 15`

- [x] **T9** Describe the light track in the documents → AC-17
  - files: `starters/specs/README.md`, `specs/README.md`, `README.md`, `GLOSSARY.md`, `ROADMAP.md`, `CHANGELOG.md`, `docs/first-feature.md`, `docs/autonomous-mode.md`, `docs/product/intent.md` (its link to ROADMAP idea 2), `tests/scenarios/23-light-track.sh`
  - refs: "Documents", "The type and its templates", "Deviations, suite, and pull request", "The queue", "The specify skill", "The implement skill", "The verify skill", "Growing into a feature", D1, D2, D3, D7
  - check: `bash tests/scenarios/run.sh 23 12`

- [x] **T10** Walk fixes through live sessions → AC-2, AC-3, AC-4, AC-5, AC-7, AC-10, AC-11, AC-13, AC-14, AC-15
  - files: `specs/015-a-light-track-for-small-changes/tasks.md` (Evidence)
  - refs: "Test strategy", D7, "The specify skill", "The implement skill", "The verify skill", "Growing into a feature"
  - check: manual: in a throwaway project with the plugin loaded from this branch (`claude --plugin-dir .`), do what each criterion marked "live" in the test strategy says, and record in Evidence what each session did.
  - For the autopilot half of AC-4, first list `autopilot` under `modes` in the project's `specs/jsdd.yml`, or `jsdd` falls back to `manual`. Record what `jsdd mode` printed.
  - checked: Claude, in this session: ten throwaway projects run with claude -p on this branch's plugin; every criterion marked live behaved as specified, recorded in Evidence (2026-12-28)

### A1 · Follow-up from verify round 1

- [x] **T11** Count a repair from any earlier round as a repeated gap on a fix → AC-14 (A1/G2)
  - files: `skills/verify/SKILL.md` ("Fix specs", the "Two rounds" bullet), `tests/scenarios/23-light-track.sh`
  - refs: "The verify skill", "A1 · Verify round 1", A1-2, A1-3
  - check: `bash tests/scenarios/run.sh 23 15`
  - Leave step 2d's rule for features unchanged. First add to scenario 23, in the step on the verify skill, that "Fix specs" says "in any earlier round", "### Repairs from verify round <n>", "the same problem", and that a repair built before the spec changed that AC or R does not count, and see it fail.

- [x] **T12** Say in the documents what a fix can do about gaps → AC-17 (A1/G3)
  - files: `README.md` (FAQ, "Verify found gaps"), `GLOSSARY.md` ("Two rounds"), `starters/specs/README.md` and `specs/README.md` ("Fixes", the same edit in both), `tests/scenarios/23-light-track.sh`
  - refs: "Documents", "A1 · Verify round 1", A1-4
  - check: `bash tests/scenarios/run.sh 23`
  - The README answer says that on a fix `/jsdd:implement <ID>` also resumes a declined verification. All four files say that a gap that comes back on a fix can also make it a feature. First add to scenario 23's step on the documents an assertion for each, on the line or paragraph itself (not a phrase the file already has elsewhere), and see it fail.

### A2 · Follow-up from verify round 2

- [x] **T13** Report an invalid fix as invalid also when it is blocked or parked → AC-18 (A2/G1)
  - files: `bin/jsdd` (`queue_rows`), `tests/scenarios/23-light-track.sh`
  - refs: "The queue", "A2 · Verify round 2", A2-2
  - check: `bash tests/scenarios/run.sh 23 08 09 19`
  - Keep the order of reasons for other types: scenario 19 holds it for a blocked feature, and scenario 23 gets an assertion that a parked, invalid feature is still `parked` (it passes before the change too). First extend scenario 23's step "an invalid fix is still reported as invalid" with a `blocked` and a parked fix, in both modes, checking the code and that the detail names `jsdd validate`, and see it fail.

- [x] **T14** Name fixes in the README's command table and the glossary's tasks.md entry → AC-17 (A2/G2)
  - files: `README.md` (the `/jsdd:specify` and `/jsdd:implement` rows), `GLOSSARY.md` (`tasks.md`), `tests/scenarios/23-light-track.sh`
  - refs: "Documents", "A2 · Verify round 2", A2-3
  - check: `bash tests/scenarios/run.sh 23`
  - First add a `gap_line` assertion on each of the three lines to scenario 23's step on the documents, and see it fail.

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 23` (ok), steps "jsdd new fix makes a valid draft…" and "the older types still work…"; `run.sh 19` (ok) for the type list |
| AC-2 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. small: a fix went from `draft` to `done` in three commands, with no `plan.md` in its folder and no skill asking for one |
| AC-3 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. small: a misspelled greeting: proposed a fix, said why, wrote `spec.md` and `tasks.md` in one go. design: a config file whose format was still to choose: a feature. over: "as a feature, not a fix": followed, and recorded in the changelog |
| AC-4 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. small (manual) and auto (`SDD_MODE=autopilot`; `jsdd mode` printed autopilot): "Approved with its tasks (sam); implementing.", `in-progress`, the task built, no plan step; both ended by naming the verify skill, with the spec still open |
| AC-5 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. broken1 (open marker), broken2 (no task), broken3 (no check): each named what was missing and left the spec `draft`, with nothing claimed |
| AC-6 | pass | `bash tests/scenarios/run.sh 23` (ok), step "a fix's task is ticked only by the session that claimed it…" |
| AC-7 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. small: the plan skill changed nothing and named the implement skill |
| AC-8 | pass | `bash tests/scenarios/run.sh 23` (ok), step "a changed check needs a Deviation, read from the fix's own tasks.md" |
| AC-9 | pass | `bash tests/scenarios/run.sh 23` (ok), step "jsdd next names the skill for each state of a fix, and never the plan skill", in text and JSON |
| AC-10 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. grow: a second task that added another behavior: stopped before claiming it, named the broken limit, and asked. Verify round 1, the criterion's own cases: fourth (four tasks) and choice (a design choice left open in the task): each stopped with nothing changed or claimed, named that limit, and asked |
| AC-11 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. grow: became a feature with its ID, text, and T1's tick kept, `draft`, and the reason in the changelog; `jsdd next` named the specify skill, which added Scope and User scenarios; the plan skill then wrote `plan.md`, kept T1, and rewrote T2 |
| AC-12 | pass | `bash tests/scenarios/run.sh 23` (ok), step "a fix is ready for review only with a fresh, committed pass of the full suite": none, failed, stale, and fresh |
| AC-13 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. small, no Capability changes line: no reviewer, and the report says why. norow, `adds` FR-GREET-03: one `sdd-reviewer` pass in a fresh context |
| AC-14 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. gap: a failing test, added after the fix was built to create a gap, became G1; once approved, the implement skill wrote T2 under "Repairs from verify round 1" with "(G1)" and its own check, and no `plan.md`; verification ran again. The gap was then brought back: only a spec change, a feature, or dropping it were offered. Verify round 2, the rule of T11 (third): with G1 repaired in round 1, round 2 found another problem on the same criterion, called it new, and offered a repair (built as T3); in round 3 the round 1 problem was back, was named a repeat of G1 whose repair T2 was built, and got the three options and no repair |
| AC-15 | pass | `bash tests/scenarios/run.sh 23` (ok). T10 live run, Claude Code 2.1.358, Sonnet, 2026-12-28. norow: a behavior no row described: added FR-GREET-03 to the requirements, and the fix cites it |
| AC-16 | pass | `bash tests/scenarios/run.sh 23` (ok), step "closed like a feature: ready, covered, merged into the capabilities, and closing its issue" |
| AC-17 | pass | `bash tests/scenarios/run.sh 23` (ok), step "the documents describe the light track…", which since T12 also checks the README answer, the glossary entry, and both workflow guides on a repeated gap; the documents read by the reviewer |
| AC-18 | pass | `bash tests/scenarios/run.sh 23` (ok), steps "unattended runs skip a fix…" and "an invalid fix is reported as invalid, also when it is blocked or parked; a parked feature keeps its reason" |
