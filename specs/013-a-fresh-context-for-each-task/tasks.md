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

- [ ] **T12** Describe it in the workflow guide and the changelog → AC-22
  - files: `starters/specs/README.md`, `specs/README.md` (refreshed with `jsdd init`), `README.md`, `CHANGELOG.md` (Unreleased, with the upgrade order), `docs/autonomous-mode.md`, `ROADMAP.md` (idea 3 built), `specs/constitution.md` (Project specifics: 21 scenarios), `tests/scenarios/21-fresh-contexts.sh`
  - refs: "Documentation", "Risks and unknowns"
  - check: `bash tests/scenarios/run.sh 21 12 20`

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
| AC-9 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. none8: no `implement:` section, 8 tasks: `context: session`, no helper started, 8 tasks ticked and committed in the session |
| AC-10 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. fresh3b: said the context is `fresh` and why; three helpers one after another, one task each; every `jsdd done` and commit by the coordinator; each helper opened the plan section its `refs:` names |
| AC-11 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. auto8: `auto` with 8 tasks: T2 handed out with 7 left |
| AC-12 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. named-auto: `auto`, 8 tasks, `/jsdd:implement 001 T1`: done in the session, with the reason; named-fresh: `fresh`: handed to a helper |
| AC-13 | | |
| AC-14 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. denied: a client denied helpers: said so and did both tasks in the session |
| AC-15 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. failing5: `attempts_per_task: 2`; `jsdd done` failed on something the task's `refs:` left out; the coordinator recorded a Deviation, and a new helper got the failure and fixed it; ticked on the second attempt. failing2, failing4: a check no attempt could satisfy: parked at `implement.stuck`, unticked, after the first attempt. Every attempt used up, then stuck, was not seen live (Deviations, T8) |
| AC-16 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. decision4: the helper stopped and reported the missing decision; the coordinator asked the person and handed out nothing more; decision-auto4: the same in autopilot, parked at `implement.stuck` |
| AC-17 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. protected: in an open run, a helper's edit of `specs/constitution.md` was blocked by `protect-run-files.sh` ("A run never edits specs/constitution.md"); it did not work around it, and the run parked |
| AC-18 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. review4 to review6: three reviews of a plan with a routine mark on a task that leaves a choice open: all three raised it as blocking |
| AC-19 | | |
| AC-20 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. light-ok: `light_model: haiku`: the routine task's helper ran on Haiku 5.5, the plain one's on the session's Sonnet 5.5; light-fail: the routine task failed its first check on Haiku, and the next attempt ran on Sonnet |
| AC-21 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. light-none: a routine task with no light model: no model asked for, ran on the session's |
| AC-22 | | |
| AC-23 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. plan1: the plan skill on a small spec wrote `refs:` on all three tasks; both tasks that build on the shared section name it |
| AC-24 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. review4 to review6: with the References table, three of three named the missing section and both dead references. Before the table, one of three named the missing one (review1 to review3) |
| AC-25 | | |
| AC-26 | | |
| AC-27 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. spent: the run's start set back 5 h after T1: `jsdd run status` said the budget is spent, no second helper started, the run ended as `budget` |
| AC-28 | | T8 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. long2: a helper in the background worked for over 11 minutes (seven 95 s commands); the session paused, was not sent back, and ticked both tasks; the client's own limit is 10 minutes |
| AC-29 | | |
| AC-30 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo: `light_model: sonet` with a person present: nothing claimed; named `sonet`, `specs/jsdd.yml`, and the four models the client accepts, and asked whether to stop or go on |
| AC-31 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo-run2: the same in an open run: nobody asked, both tasks ran on the session's model, and the run report's "Decisions made without a person" names the value. (In typo-run the prompt of the test forbade a report.) |
| AC-32 | | T11 live run, Claude Code 2.1.332, Sonnet 5.5, 2026-12-22. typo-plain: `sonet` and no routine task: nothing asked about the model; light-ok: an accepted model: nothing asked |
| AC-33 | | |
