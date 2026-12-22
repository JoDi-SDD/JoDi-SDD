# 013 · Tasks: A fresh context for each task

Every task that changes `bin/jsdd`, a hook, or a script also passes `shellcheck -S warning` on it, as CI runs it. In skill text, follow CONTRIBUTING.md "Writing skill text".

## Tasks

- [x] **T1** Accept and check the `implement:` section → AC-8
  - files: `bin/jsdd` (`config_errors`), `tests/scenarios/21-fresh-contexts.sh` (new), `tests/scenarios/lib.sh` (unset `SDD_CONTEXT` and `SDD_LIGHT_MODEL`)
  - refs: "The `implement:` section"
  - check: `bash tests/scenarios/run.sh 21`
  - Also run scenario 05. (`run.sh` ignores a name that matches no scenario when another one matches, so 05 beside 21 would pass before the new scenario exists.)
  - Test first: each mistake of R7 with its line and exit 2, `jsdd gate` asking while the section is invalid in autopilot, and a valid section passing.

- [x] **T2** Add `jsdd context <ID>`, text output → AC-1, AC-2, AC-3, AC-5, AC-6, AC-7, AC-19
  - files: `bin/jsdd` (`resolve_context`, `cmd_context`, `usage`, `main`), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "`jsdd context <ID>`", D3, D4
  - check: `bash tests/scenarios/run.sh 21 07`
  - Test first. Cover a task claimed done on another branch, and a `routine: yes` inside an HTML comment, which does not count.

- [x] **T3** Add `jsdd context --json` and document it → AC-4
  - files: `bin/jsdd` (`json_schema`: flag only, `cmd_context`), `docs/machine-output.md` (the schema row, the flag-only list, the two settings), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "`jsdd context <ID>`"
  - check: `bash tests/scenarios/run.sh 21 16`

- [x] **T4** Let a headless run wait for its helper, and prove the settings reach it → AC-26, AC-28
  - files: `bin/jsdd` (`auto_run`), `docs/machine-output.md` (what the runner sets), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "Unattended runs", D6
  - check: `bash tests/scenarios/run.sh 21 09`
  - Use a stub client as scenario 09 does. The part of AC-28 that needs a real client is T8.

- [x] **T5** Let a run's session pause while a helper works → AC-17, AC-33
  - files: `hooks/stop-autopilot.sh`, `tests/scenarios/21-fresh-contexts.sh`
  - refs: "Unattended runs", D7
  - check: `bash tests/scenarios/run.sh 21 06 08`
  - Test first: with a working helper, a repeat stop today prints "made no progress" and ends the run. AC-17 needs no code; its steps guard what holds today.

- [x] **T6** Add the implementer helper and its agent → AC-13, AC-29
  - files: `skills/implement/references/sdd-implementer.md` (new), `agents/sdd-implementer.md` (new), `.github/scripts/sync-agents.sh`, `.github/scripts/check-skills.sh` (the helper's name in its patterns), `CONTRIBUTING.md` (Layout), `GLOSSARY.md` (Agent), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "The implementer helper", D5, D8, D9
  - check: `bash tests/scenarios/run.sh 21 15 13`
  - Write the prompt, then run `sync-agents.sh` for the agent's body. Run `claude plugin validate .` too, as CI does.

- [x] **T7** Make the implement skill a coordinator when the context is fresh → AC-9, AC-10, AC-11, AC-12, AC-14, AC-15, AC-16, AC-25, AC-27
  - files: `skills/implement/SKILL.md`, `skills/auto/SKILL.md` (the Budgets rule), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "The implement skill", D1, D8
  - check: `bash tests/scenarios/run.sh 21 15 19`
  - Step 2 keeps its behavior: the scenario asserts the sentences R8 rests on, not the whole text. The light model is T10.

- [x] **T8** See tasks handed out for real, in throwaway projects → AC-9, AC-10, AC-11, AC-12, AC-14, AC-15, AC-16, AC-17, AC-27, AC-28
  - files: `specs/013-a-fresh-context-for-each-task/tasks.md` (Evidence), and the file that has a fault the runs find
  - refs: "Test strategy" (the "Run" entries of these criteria), "Risks and unknowns"
  - check: manual: the owner agreed to the runs and their cost, and each "Run" entry of these criteria was seen to happen and is recorded in Evidence with the client's version
  - Load this checkout as the plugin in each project, and keep the specs tiny. For the long helper, write short waits into the task and keep its check quick: a check that sleeps would test the command timeout of `jsdd done` instead. Record that this helper ran in the background, so that the raised limit and the pause of AC-33 were seen too.
  - For AC-17, Evidence shows the hook's block message. If the helper declines the edit on its own, start a plain helper without the implementer's prompt in the same open run, and have it try.
  - checked: the owner agreed to the runs; Claude ran them in throwaway projects and recorded each in Evidence (2026-12-22)

- [x] **T9** Ask for `refs:` and the routine mark in plans, and review them → AC-18, AC-23, AC-24
  - files: `templates/tasks.md`, `skills/plan/SKILL.md` (step 3, amend step 4), `skills/verify/references/sdd-reviewer.md` (plan mode, item 5), `agents/sdd-reviewer.md` (synced), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "Task references and the routine mark", D9
  - check: `bash tests/scenarios/run.sh 21 15 10`

- [x] **T10** Check the light model, and use it for routine tasks → AC-20, AC-21, AC-30, AC-31, AC-32
  - files: `skills/implement/SKILL.md`, `tests/scenarios/21-fresh-contexts.sh`
  - refs: "The light model", D2
  - check: `bash tests/scenarios/run.sh 21 15`

- [x] **T11** See references, the review, and the light model work for real → AC-18, AC-20, AC-21, AC-23, AC-24, AC-30, AC-31, AC-32
  - files: `specs/013-a-fresh-context-for-each-task/tasks.md` (Evidence), and the file that has a fault the runs find
  - refs: "Test strategy" (the "Run" entries of these criteria), "Risks and unknowns"
  - check: manual: the owner agreed to the runs and their cost, and each "Run" entry of these criteria was seen to happen and is recorded in Evidence with the client's version
  - Set up the projects as in T8.
  - checked: the owner agreed to the runs; Claude ran them in throwaway projects and recorded each in Evidence (2026-12-22)

- [x] **T12** Describe it in the workflow guide and the changelog → AC-22
  - files: `starters/specs/README.md`, `specs/README.md` (refreshed with `jsdd init`), `README.md`, `CHANGELOG.md` (Unreleased, with the upgrade order), `docs/autonomous-mode.md`, `ROADMAP.md` (idea 3 built), `specs/constitution.md` (Project specifics: 21 scenarios), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "Documentation", "Risks and unknowns"
  - check: `bash tests/scenarios/run.sh 21 12 20`

### A1 · Follow-up from verify round 1

- [x] **T13** Refuse a `fresh_from` with more than 9 digits → AC-2, AC-8 (A1/G2)
  - files: `bin/jsdd` (`config_errors`), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "The `implement:` section", A1-2
  - check: `bash tests/scenarios/run.sh 21`
  - Test first: today a 19-digit number passes `jsdd mode --check`, and `jsdd context` prints a negative limit.

- [x] **T14** Say when to stop before every attempt is used, and give a later attempt every input → AC-13, AC-15 (A1/G1, A1/G3)
  - files: `skills/implement/SKILL.md` (the stuck rule for runs, step 2a items 4 and 9), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "The implement skill", A1-1
  - check: `bash tests/scenarios/run.sh 21 15`
  - Test first, on the skill's text.

- [x] **T15** Bring the roadmap and the first-feature guide up to date → AC-22 (A1/G4)
  - files: `ROADMAP.md` ("Built so far" of the autonomous mode, its M0 list, and "Suggested order"), `docs/first-feature.md`, `tests/scenarios/21-fresh-contexts.sh`
  - refs: none
  - check: `bash tests/scenarios/run.sh 21`
  - Test first: the example task has a `refs:` line, and no list of the roadmap has idea 3 as open.

- [x] **T16** See every attempt used up in a live run → AC-15 (A1/G1)
  - files: `specs/013-a-fresh-context-for-each-task/tasks.md` (Evidence), and the file that has a fault the run finds
  - refs: "A1 · Verify round 1"
  - check: manual: with `attempts_per_task: 2`, a live run was seen to make two attempts, the second with the failing output, and then follow `implement.stuck` with the task unticked; a second one stopped early and said why no attempt could pass; both recorded in Evidence
  - checked: the owner approved the run with the gaps; Claude ran stages3, stages4, and early1 and recorded them in Evidence (2026-12-22)

## Evidence

| Acceptance criterion | Result | Evidence (test, command output, manual check) |
| --- | --- | --- |
| AC-1 | pass | `bash tests/scenarios/run.sh 21` (ok), step "with nothing set, tasks run in the session, however many there are" (26 tasks; also with only `fresh_from: 2`) |
| AC-2 | pass | `bash tests/scenarios/run.sh 21` (ok), step "auto: fresh contexts from fresh_from unfinished tasks, 8 unless set; ticked tasks do not count" (7 and 8 beside 20 ticked, and `fresh_from: 3`) |
| AC-3 | pass | `bash tests/scenarios/run.sh 21` (ok), step "session and fresh apply as they are, and SDD_CONTEXT wins over the project" (each with its source) |
| AC-4 | pass | `bash tests/scenarios/run.sh 21` (ok), every `context` call of the scenario compares `--json` with the text; step "JSON only with --json; a refusal is a document too; the contract lists the schema and the settings" |
| AC-5 | pass | `bash tests/scenarios/run.sh 21` (ok), step "a bad SDD_CONTEXT, or an invalid config, means the session, and says why" |
| AC-6 | pass | `bash tests/scenarios/run.sh 21` (ok), step "a spec with no tasks.md, no such spec, and no ID are refused" |
| AC-7 | pass | `bash tests/scenarios/run.sh 21` (ok), step "keys that do nothing while the setting is session are named" |
| AC-8 | pass | `bash tests/scenarios/run.sh 21` (ok), steps "the implement: section: a valid one passes, whole or in part" and "each mistake is named with its line, exits 2, and makes every gate ask" |
| AC-9 | pass | `bash tests/scenarios/run.sh 21` (ok), step "in the session, it works as it did". T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. none8: no `implement:` section, 8 tasks: `context: session`, no helper started, 8 tasks ticked and committed in the session |
| AC-10 | pass | `bash tests/scenarios/run.sh 21` (ok), step "in fresh contexts, it coordinates: one helper for each task, one at a time, and only it claims, ticks, and commits". T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. fresh3b: said the context is `fresh` and why; three helpers one after another, one task each; every `jsdd done` and commit by the coordinator; each helper opened the plan section its `refs:` names |
| AC-11 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the implement skill asks jsdd context once, before it claims, and says which context applies". T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. auto8: `auto` with 8 tasks: T2 handed out with 7 left |
| AC-12 | pass | `bash tests/scenarios/run.sh 21` (ok), the same step as AC-11. T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. named-auto: `auto`, 8 tasks, `/jsdd:implement 001 T1`: done in the session, with the reason; named-fresh: `fresh`: handed to a helper |
| AC-13 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the helper's prompt: what it gets, what it reads, what it never does, and what it reports", and the inputs in the step of AC-10 |
| AC-14 | pass | `bash tests/scenarios/run.sh 21` (ok), the same step as AC-11. T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. denied: a client denied helpers: said so and did both tasks in the session |
| AC-15 | pass | `bash tests/scenarios/run.sh 21` (ok), steps "in fresh contexts, it coordinates: …" and "a later attempt gets what the first one got, and an early stop has two reasons only". Live runs, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. T16, stages3 and stages4, `attempts_per_task: 2`: the first attempt failed on a section the task's `refs:` left out; the second helper got every input again and the failing output, and met that; the check, which was made to end in a failure with no fix ("the index did not verify"), failed again; the run parked at `implement.stuck` with the task unticked ("fails after 2 attempts"). T16, early1: a check that asks for a file neither the plan nor the spec has: parked after the first attempt, saying so. T8, failing5: a second attempt that passed |
| AC-16 | pass | `bash tests/scenarios/run.sh 21` (ok), the step of AC-10. T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. decision4: the helper stopped and reported the missing decision; the coordinator asked the person and handed out nothing more; decision-auto4: the same in autopilot, parked at `implement.stuck` |
| AC-17 | pass | `bash tests/scenarios/run.sh 21` (ok), step "a run's protections hold for its helper, whose calls carry the session's ID" (both hooks). T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. protected: in an open run, a helper's edit of `specs/constitution.md` was blocked by `protect-run-files.sh` ("A run never edits specs/constitution.md"); it did not work around it, and the run parked |
| AC-18 | pass | `bash tests/scenarios/run.sh 21` (ok), steps "plans: every task refers to what it builds on, and a routine mark has a rule" and "the reviewer checks both". T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. review4 to review6: three reviews of a plan with a routine mark on a task that leaves a choice open: all three raised it as blocking |
| AC-19 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the light model: SDD_LIGHT_MODEL, then git config, then the project" |
| AC-20 | pass | `bash tests/scenarios/run.sh 21` (ok), step "only the first attempt at a routine task asks for it". T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. light-ok: `light_model: haiku`: the routine task's helper ran on Haiku 5.5, the plain one's on the session's Sonnet 5.5; light-fail: the routine task failed its first check on Haiku, and the next attempt ran on Sonnet |
| AC-21 | pass | `bash tests/scenarios/run.sh 21` (ok), the same step as AC-20. T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. light-none: a routine task with no light model: no model asked for, ran on the session's |
| AC-22 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the workflow guide and the changelog say how to turn it on, and to upgrade first" (the guide's example is run through `jsdd mode --check` and `jsdd context`) |
| AC-23 | pass | `bash tests/scenarios/run.sh 21` (ok), the first step of AC-18. T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. plan1: the plan skill on a small spec wrote `refs:` on all three tasks; both tasks that build on the shared section name it |
| AC-24 | pass | `bash tests/scenarios/run.sh 21` (ok), the second step of AC-18. T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. review4 to review6: with the References table, three of three named the missing section and both dead references. Before the table, one of three named the missing one (review1 to review3) |
| AC-25 | pass | `bash tests/scenarios/run.sh 21` (ok), the steps of AC-10 and AC-13 (the skill tells the helper to read `plan.md` whole only when a task has no `refs:` line; so does the prompt) |
| AC-26 | pass | `bash tests/scenarios/run.sh 21` (ok), step "an unattended run in a fresh clone: the project's setting reaches the session, and the runner's environment wins" |
| AC-27 | pass | `bash tests/scenarios/run.sh 21` (ok), step "in a run, the budget is checked before each task is handed out". T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. spent: the run's start set back 5 h after T1: `jsdd run status` said the budget is spent, no second helper started, the run ended as `budget` |
| AC-28 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the session may wait for a helper as long as the run may last, unless the caller says otherwise". T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. long2: a helper in the background worked for over 11 minutes (seven 95 s commands); the session paused, was not sent back, and ticked both tasks; the client's own limit is 10 minutes. The test set the waiting limit itself, as `jsdd auto run` does; that the runner sets it is shown by the scenario |
| AC-29 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the plugin's agent is that prompt, may use any tool but two, and the core ships the prompt" |
| AC-30 | pass | `bash tests/scenarios/run.sh 21` (ok), step "the light model is checked with the client before a task is claimed, and only when a routine task would use it". T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo: `light_model: sonet` with a person present: nothing claimed; named `sonet`, `specs/jsdd.yml`, and the four models the client accepts, and asked whether to stop or go on |
| AC-31 | pass | `bash tests/scenarios/run.sh 21` (ok), the same step as AC-30. T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo-run2: the same in an open run: nobody asked, both tasks ran on the session's model, and the run report's "Decisions made without a person" names the value. (In typo-run the prompt of the test forbade a report.) |
| AC-32 | pass | `bash tests/scenarios/run.sh 21` (ok), the same step as AC-30. T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo-plain: `sonet` and no routine task: nothing asked about the model; light-ok: an accepted model: nothing asked |
| AC-33 | pass | `bash tests/scenarios/run.sh 21` (ok), steps "a run's session may pause while a helper works, and the pause does not count as a stop" and "with no helper at work, it is sent back as before"; seen live in long2 (T8): the session paused twice and was not sent back |
