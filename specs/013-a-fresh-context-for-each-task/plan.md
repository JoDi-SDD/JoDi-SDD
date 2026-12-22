# 013 · Plan: A fresh context for each task

## Approach

`bin/jsdd` decides, the implement skill acts, and a new helper does the work.

1. **The rule.** `specs/jsdd.yml` gains an `implement:` section, checked like every other section. A new command, `jsdd context <ID>`, resolves the settings for one spec and says which context applies and why. Nothing else reads the settings.
2. **The helper.** A new helper, the implementer, has its prompt in the implement skill and a plugin agent with the same body, as the other four helpers do.
3. **The skill.** The implement skill asks `jsdd context` once, before it claims anything. In `session` it follows today's steps, unchanged. In `fresh` it coordinates: claim, hand out, look, `jsdd done`, record, commit.
4. **Unattended runs.** The runner lets a headless session wait for a helper as long as the run may last, and the stop hook lets a session pause while a helper works.
5. **Proof early.** The first live runs (T8) come right after the skill can hand tasks out. The light model is used from T10, once handing out has been seen to work.

A project that sets nothing takes step 3's first branch, so its behavior does not change.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | A helper never ticks. The coordinator runs `jsdd done`, which ticks only on a passing check. A helper could still run it, since both share a session ID, but the check would have to pass all the same. |
| P2 Plain Markdown and one script | The settings are in `specs/jsdd.yml` and resolved in `bin/jsdd`; the marks are lines in `tasks.md`. No new tool. |
| P3 The core never names a channel | The skill and the prompt say "helper" and "in a fresh context where available", and name the agent only as the Claude Code alternative (DEC-19). The kit has no list of models (DEC-26). The stop hook change is in `hooks/`. The runner already starts Claude Code by name; the variable it gains is set there and nowhere else. |
| P4 The machine contract is stable | Adds `jsdd.context/1` and one row to the documented settings. Nothing is renamed or removed. |
| Art. 1 Happy path first | One helper at a time. Parallel helpers, and a default other than `session`, are in BACKLOG.md. |
| Art. 2 Tests prove ACs | Everything `bin/jsdd` and the hooks do has scenario steps. What only an agent can show (that a session really hands tasks out) is asserted on the skill's text and proven by recorded live runs (T8, T11). |
| Art. 3 Small increments | **At the limit.** 35 requirements, but one skill, one command, and one hook: 12 tasks of half a day at most, so about a week. The light model could become a spec of its own: that would move T10 and half of T11, the `light_model` key (T1), its lines in `jsdd context` (T2, T3), and the routine mark (T9). The owner kept it here. |
| Art. 4 Specs are living | Planning fixed the spec first: R3, R30, and R35 with AC-33 (changelog). |
| Art. 5 Decisions written down | DEC-25 settles ND-03; DEC-26. |
| Art. 6 Verify current docs | Checked 2026-12-22 on code.claude.com/docs (hooks, sub-agents, headless, env-vars, cli-reference), with Claude Code 2.1.332: plugin hooks run inside helpers and carry `agent_id` and `agent_type`; the Stop hook's input has `background_tasks` (`id`, `type`, `status`, …); `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` (since 2.1.182, default 10 minutes, 0 for no limit); a model is named per call by a short alias; `disallowedTools` in an agent's frontmatter; helper spending counts toward `--max-budget-usd`. Tested here: a helper's commands see the coordinator's `CLAUDE_CODE_SESSION_ID`. |
| Architecture checklist | The new rules are only in `bin/jsdd`; bash 3.2 and POSIX awk; no new gate (`implement.stuck`, `commit`, and `task.manual_check` cover it); a new scenario, `21-fresh-contexts.sh`. |

## Design

### The `implement:` section

In `config_errors`, `implement` is a known section next to `tickets` and the modes. Its keys:

| Key | Accepted | Message otherwise |
| --- | --- | --- |
| `context` | `session`, `auto`, `fresh` | `implement.context: 'x' is not one of session, auto, fresh` |
| `fresh_from` | a whole number from 1 to 999999999 (changed in A1) | `implement.fresh_from: 'x' is not a whole number from 1 to 999999999` |
| `light_model` | one word | `implement.light_model: 'x' must be one word, a model name your client knows` |

An unknown key names the three. `implement: x` on one line says that it is a section. An empty value is already refused by `config_lines`. The two messages that list the known sections and top-level keys name `implement` too.

### `jsdd context <ID>`

`resolve_context <ID>` runs `resolve_mode` (which sets `CONFIG_ERRORS`), then:

1. No `tasks.md`: `013 has no tasks.md: plan it first`, exit 1.
2. **Unfinished tasks:** rows of `task_rows` that are neither ticked nor claimed done, the rule `task_note` already uses. In remote mode the command reads the claims like `next` does (`claims_sync`).
3. **Setting:** an invalid config, or a bad `$SDD_CONTEXT`, gives `session` with that as the reason. Else `$SDD_CONTEXT`, else `implement.context`, else `session`.
4. **Context:** `auto` is `fresh` from `fresh_from` (default 8) unfinished tasks. The other two are themselves.
5. **Light model:** `$SDD_LIGHT_MODEL`, else `gitcfg_jsdd jsdd.lightmodel`, else `implement.light_model`, else none.
6. **Notes:** while the setting is `session`, one line for each of `fresh_from` and `light_model` that the project sets.

```text
context: fresh
setting: auto (specs/jsdd.yml)
why: 26 unfinished tasks, and fresh contexts start at 8
unfinished: 26
routine: T5, T6
light model: haiku (git config jsdd.lightModel)
```

`routine:` lists the unfinished tasks whose body has a `- routine: yes` sub-bullet, read with `task_body`; `none` when there are none. `light model: none` when none is set. Notes come last, each starting with `note:`.

`--json` prints `jsdd.context/1`: `spec`, `context`, `setting`, `source`, `reason`, `unfinished`, `fresh_from`, `routine[]`, `light_model` and `light_model_source` (null when none), `notes[]`. A skill reads the text, so JSON is only for the flag (DEC-20).

### The implementer helper

Prompt: `skills/implement/references/sdd-implementer.md`. It says:

- **Input:** the task as written, the notes above the task list, the Deviations so far, the four paths, and on a later attempt the failing output.
- **Read first** what `refs:` names and the acceptance criteria on the head line, in the documents themselves. With no `refs:` line, read `plan.md` whole. `refs: none` means the task's text is enough. Open anything else only when it is needed. Always follow the constitution's Project specifics.
- **Do** that task and nothing more, test first where the task says so, and run its check and the tests near it.
- **Never** claim, release, or tick; commit; edit the spec's folder; edit the constitution, the intent, or `specs/jsdd.yml`, except outside a run when the task's `files:` names them; weaken a check or the assertions it runs; start another helper; or ask the person.
- **Stop and report** when the plan is wrong, a decision is missing, or a person must act.
- **Report**, in a fixed format: Result (done or stopped), Files changed, Tests (added, run, and their results), Differences from the plan, New work found, What stopped it.

The plugin's agent `agents/sdd-implementer.md` has `model: inherit` and `disallowedTools: ["Agent", "AskUserQuestion"]` in place of a `tools` list: a task may need any tool the session has, a design tool from an MCP server among them. `sync-agents.sh` gets the pair `sdd-implementer:implement`, and `check-skills.sh` the name.

### The implement skill

Step 1 (Gate) ends with `jsdd context <ID>`, before the claim. The skill tells the person the context and why. It works in the session when the context is `session`, when one task was named and the setting is not `fresh`, or when the client has no fresh contexts, which it says.

Step 2 stays as it is, for the session. A new step 2a, "Hand the tasks out", replaces it while the context is `fresh`:

1. In a run, `jsdd run status <ID>`: a spent budget goes to the auto skill's pull request step.
2. Claim with `jsdd claim <ID> next`.
3. A task only a person can do is handled as in step 2. A `check: manual:` task is handed out like any other: a helper builds it, and only the check stays here (gate `task.manual_check`, then `jsdd done --manual`).
4. Start the implementer helper with the inputs above, and wait for its report, doing nothing else meanwhile. With a person present, either way of waiting will do. In a run, start it in the background and pause until the report arrives, where the client has the choice: that is the wait the run's limit covers.
5. Look at the changes: they belong to the task, and touch nothing the helper may not edit. Changes that do not are a failed attempt, and the next helper is told first which ones to undo.
6. Record what the report says differs from the plan as Deviations, and new work as new tasks.
7. `jsdd done`. On a failure, a new helper gets the output, up to `jsdd budget attempts_per_task` attempts; then gate `implement.stuck`, or sooner when no attempt could pass (changed in A1).
8. Commit by the rule of step 2, then take the next task.

A helper that stopped is handled by the skill's existing rules (gates `implement.stuck` and `spec.change`) before the next task. The coordinator edits the spec's documents and never the project's code.

The Autopilot and autonomous rules gain one line: in `fresh`, "fix the code" means another attempt by a helper. The auto skill's Budgets rule says that the budget is also checked before each task is handed out.

### Task references and the routine mark

- `templates/tasks.md` shows `- refs:` in the example task and explains `refs:` and `routine: yes` in its rules.
- The plan skill's `tasks.md` rules, and its amend step 4, ask for `refs:` on every task, `none` included, and say when a task may be routine.
- The reviewer's plan mode, item 5: a finding on a task that cannot be done from its text and its references, on a reference that names nothing in the plan, and on a routine mark on a task that leaves a design choice or whose check would pass on a wrong result. A plan with no `refs:` at all is from an older kit and gets one finding, not one for each task.

### The light model

Still in the implement skill, before the first claim: when the context is `fresh`, a light model is set, and `routine:` is not `none`, check the name against the client's own list of models for helpers; with no list, start a helper on it that only answers "ready". Not accepted: with a person, a multiple-choice question (stop and fix it, or go on with the session's model); in a run, go on with the session's model and add a line to the run report's "Decisions made without a person". Then the first attempt at a routine task asks for that model; no other attempt does.

### Unattended runs

- **Waiting.** `auto_run` exports `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` as the run's `wall_time_hours` in milliseconds, unless it is already set. The limit counts for each wait, so a helper started late can outlast the run's budget (Risks). A run started by hand with `claude -p` sets it itself; the documentation says so.
- **Pausing.** `hooks/stop-autopilot.sh` exits quietly when the input's `background_tasks` has an entry of type `subagent` whose status is not `completed`, `failed`, `killed`, or `stopped`. It does so before `jsdd run stop-check`, so no progress mark is written and the pause does not count as a stop. An input without the field works as today.
- **Settings.** `$SDD_CONTEXT` and `$SDD_LIGHT_MODEL` reach the session with the rest of the environment. The `cloud` profile sets neither.
- **Protections.** `protect-run-files.sh` and `pre-ask-park.sh` need no change: a helper's calls reach them with the coordinator's session ID.

### Documentation

The workflow guide (`starters/specs/README.md`, then `jsdd init` for this project's copy) gets a section "Fresh contexts", next to "Working in parallel". `docs/machine-output.md` gets the schema, the two settings, and the waiting limit. `docs/autonomous-mode.md` says how to turn fresh contexts on for runs. README, GLOSSARY, and CONTRIBUTING name the new helper. The changelog has the upgrade order.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1, R2, R4 | `jsdd context`: setting and context (T2) |
| R3 | `jsdd context`, text (T2) and JSON (T3) |
| R5, R6 | `jsdd context`: no `tasks.md`, notes (T2) |
| R7 | The `implement:` section (T1) |
| R8, R9, R10, R13 | The implement skill, step 1 and step 2 (T7) |
| R11, R14, R17, R18 | The implement skill, step 2a (T7) |
| R12, R28 | The implement skill, step 2a; the implementer's Input and Read first (T6, T7) |
| R15, R16, R31 | The implementer helper (T6) |
| R19 | Unattended runs, Protections (T5) |
| R20, R21, R26, R27 | Task references and the routine mark (T9) |
| R22 | `jsdd context`: light model (T2) |
| R23, R24, R33, R34 | The light model (T10) |
| R25 | Documentation (T12) |
| R29 | The implement skill, step 2a, item 1 (T7) |
| R30 | Unattended runs, Waiting (T4); step 2a, item 4 (T7) |
| R32 | Unattended runs, Settings (T4) |
| R35 | Unattended runs, Pausing (T5) |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| D1 | One task per helper; the coordinator owns every claim (**DEC-25**) | One helper for a run of `[P]` tasks; each helper claims its own | ND-03's suggestion. A helper cannot be told from its coordinator, so claims of its own would mean nothing. |
| D2 | `session` by default, and no list of models in the kit (**DEC-26**) | `auto` by default; a list of accepted models in `bin/jsdd` | The owner chose the default. A list would name a client's models and go stale. |
| D3 | A command of its own, `jsdd context` | More lines in `jsdd mode` or `jsdd profile` | The answer depends on the spec, and those two are about the project. |
| D4 | A task claimed done counts as finished | Count only ticked tasks | The same rule as `next`: such a task is finished on another branch. |
| D5 | The agent denies two tools instead of listing the allowed ones | A `tools` list, as the other agents have | A list would shut out MCP tools, such as the design tool a screen task needs. The client already takes the question tool away from helpers; naming it is a second guard. |
| D6 | In a run, the helper works in the background and the session pauses; the runner sets the client's limit on that wait to the run's budget | A helper in the foreground; no limit; background work turned off for the whole session | The limit covers only background waits. A helper in the foreground that keeps working or loops would have no limit but the session's cost cap, and with none at all a run could hang for good. Turning background work off would also change how the session runs commands. |
| D7 | The stop hook reads `background_tasks` itself | A flag on `jsdd run stop-check` | It is a fact about one client, so it stays in the channel. The rule for a real stop stays in `bin/jsdd`. |
| D8 | A failed attempt goes to a new helper | Continue the same one | It starts from the code and the failing output, not from the reasoning that failed. |
| D9 | `refs: none` is written out | Leave the line out when nothing is needed | A missing line means an older plan, whose helper must read the whole plan (R28). |

## Test strategy

"21" is the new scenario, `tests/scenarios/21-fresh-contexts.sh`. "Text" means that it asserts the words in the skill or prompt that carry the rule. "Run" is a recorded live run in a throwaway project, in T8 or T11.

| Acceptance criterion | Verified by |
| --- | --- |
| AC-1, AC-2, AC-3 | 21: `jsdd context` with no section, only `fresh_from`, 7 and 8 tasks, ticked tasks, `fresh_from: 3`, and the environment over the project |
| AC-4 | 21: `--json` against the text for each of those cases, and the schema row in `docs/machine-output.md` |
| AC-5, AC-6, AC-7 | 21: a bad `SDD_CONTEXT`, an invalid config that says `fresh`, no `tasks.md`, unused keys |
| AC-8 | 21: each mistake through `jsdd mode --check`, with its line and exit 2, and every gate asking |
| AC-9 | 21, text: step 2 still has each sentence R8 rests on. Run: a project with no section, 8 tasks, no helper started |
| AC-10, AC-11 | 21, text. Run: `fresh` with three tasks; `auto` with 8, seen through the second hand-over |
| AC-12, AC-14 | 21, text. Run: one named task under `auto` and under `fresh`; a session whose client is denied helpers |
| AC-13 | 21: the prompt has each input, prohibition, and report part; step 2a passes the inputs |
| AC-15, AC-16 | 21, text. Run: a check that always fails, with `attempts_per_task: 2`; a task whose decision the plan lacks |
| AC-17 | 21: both hooks, given a helper's input (the coordinator's `session_id`, with `agent_id` and `agent_type`), block. Run: a helper told to edit the constitution (the block on questions shows only in the scenario, since a helper has no question tool) |
| AC-18, AC-23, AC-24 | 21, text (template, plan skill, reviewer). Run: the plan skill on a small spec writes `refs:` on every task; the reviewer on a plan seeded with a missing reference, a dead one, and a wrong routine mark |
| AC-19 | 21: the three sources, one removed at a time |
| AC-20, AC-21, AC-32 | 21, text. Run: one routine and one plain task, with and without a light model |
| AC-22 | 21: the guide and the changelog have each point of R25 |
| AC-25 | 21, text (prompt and step 2a) |
| AC-26 | 21: `jsdd auto run` under the `cloud` profile in a fresh clone, with a stub that records `jsdd context` in its session |
| AC-27 | 21, text. Run: the run's start time is set back in its marker after the first task, so the budget reads as spent |
| AC-28 | 21: the stub sees the waiting limit at the budget's value, and a value already set is kept. Run: a headless run whose helper works for over 10 minutes (short waits written into the task), with a quick check |
| AC-29 | 21: a core built with `bundle.sh` has the prompt, and `check-skills.sh` passes |
| AC-30, AC-31 | 21, text. Run: `light_model: sonet`, with a person and in a run |
| AC-33 | 21: the stop hook with a working helper, with a finished one, with none, and with none right after a pause |

## Risks and unknowns

- **An agent may not follow the text.** Scenarios can only show that the instructions are there. T8 and T11 are the proof. A fault they find is fixed there, in the file that has it.
- **T8 and T11 cost tokens** and need a real client. They run on small throwaway specs, after the owner agrees.
- **A run can outlast its budget by one helper.** The budget is checked before each hand-over, and the wait for a helper has its own limit of the same length. Accepted: the alternative cuts off work in progress. Where a client can only start helpers in the foreground, its own timeout and the session's cost cap are the limits.
- **`background_tasks` values are not all documented.** The hook names the finished states it knows and treats any other as working. A state it does not know could let a run pause that should go on; the runner still records how such a run ended.
- **Without commits, changes pile up.** In manual mode the skill commits only when asked, so the coordinator tells one task's changes from the last by the helper's report. The skill suggests committing each task when it starts in `fresh`.
- **The claims reminder.** `stop-claims.sh` warns at every pause that the session holds a claim. It never blocks; it is left as it is.
- **An older kit** reads the section as an error and makes every gate ask. The changelog and the guide say to upgrade first.

## Deviations

| Task | Change | Why |
| --- | --- | --- |
| T1 | An empty `implement:` section is valid | It sets nothing, so the defaults hold |
| T6 | The helper is also told whether a run is open | What it may edit depends on it |
| T8 | A helper that stops because the check still fails, and it does not know why, counts as a failed attempt | The first runs showed that step 2a gave no rule for it |
| T8 | In a run, the skill says always to start the helper in the background, and names the client's option as the Claude Code alternative | One run started it in the foreground, where the run's limit on waiting does not hold |
| T8 | The coordinator may stop before `attempts_per_task` is used up when no attempt could pass (the check contradicts the plan) | It did so in every such run, and R17 says "up to". Using up every attempt was therefore never seen live; the number is asserted on the skill's text |
| T11 | The reviewer's plan report gains a References table, one row for each task, and the plan skill fixes every entry it marks | With the rule alone, one review in three saw a missing reference; with the table, three in three |
| T8 | Replaced by A1: using up every attempt was seen in T16, and the early stop is now in R17 and the skill | Verify round 1, G1 |
| T14 | A requirement the plan has but the task's `refs:` left out is named as no reason to stop early: the coordinator adds it to the `refs:` and goes on with the next attempt | It is the likely mistake, and a run could take it for a wrong plan |
| T16 | The skill also forbids the coordinator any other change to the project's files, such as a file's mode | In the first two runs of T16 (stages1, stages2) it set a mode itself, which R14 does not allow; in the two after the change it did not |
| A2/G5 | In T16, the second attempt did not fail on another section of the plan, as A1's test strategy has it. After stages1 and stages2 passed on their second attempt, the test's check was changed to end in a failure that nothing can fix, and stages3 and stages4 ran against that | A second helper that gets the failing output usually succeeds. What was to be seen is what follows the last attempt, and that was seen. In stages3 and stages4 the helper had set the file's mode, so the coordinator had no occasion to: the T16 rule on changing files rests on the skill's text and scenario 21 |

## Amendments

### A1 · Verify round 1 (2026-12-22)

Source: verify-report.md round 1, approved by JoDi27, in the session, 2026-12-22.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Change the spec (option a), and see every attempt used up in a live run | spec.md R17 and AC-15 reworded; T14 (the skill's text), T16 (the run) |
| G2 | Fix the code: refuse a `fresh_from` with more than 9 digits | spec.md R7 reworded; T13 |
| G3 | Fix the skill's text: a later attempt gets every input of the first | T14 |
| G4 | Fix the documents | T15 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: write the early stop into the spec and the skill, with the two cases that allow it | Always use every attempt; keep only the Deviation | The owner chose it. An attempt that cannot pass costs tokens and hides that a person is needed. An early stop then follows the rule for what it found: the plan is wrong, or a decision is missing. Work in the session is unchanged (R8) |
| A1-2 | G2: refuse the value in `jsdd mode --check` | Cap it silently in `jsdd context` | Every other bad value is refused with its line. Leading zeros are not counted as digits: `008` is 8 |

#### Constitution check

| Article | How the amendment complies |
| --- | --- |
| P1 | An early stop never ticks a task: it leaves it unticked and goes to a gate |
| Art. 2 | Each fix has a scenario step that fails on the code as it is now; the end of the attempts is a recorded live run |
| Art. 4 | R7, R17, and AC-15 changed before the code |

#### Test strategy

| Acceptance criterion | Verified by |
| --- | --- |
| AC-8 | 21: 9 and 10 digits, a 19-digit number, and `000000000008` |
| AC-13, AC-15 | 21, text: a later attempt gets the same inputs and the failure; the two cases of an early stop. Run (T16): `attempts_per_task: 2` and a check in stages, which reports only its first unmet requirement: the first attempt fails on one the plan has in a section the `refs:` leave out, the second meets it and fails on the next, in another such section. The second helper's start text has every input of the first. A second run has a check that asks for something the plan does not have, and stops early, saying why |
| AC-22 | 21: the example task in `docs/first-feature.md` has a `refs:` line, and `ROADMAP.md` no longer lists idea 3 as open |

#### Risks

- The second helper in T16 may read the whole plan and pass. Then the attempts are not used up: the run is repeated with the requirement in a place the failure does not point to.

### A2 · Verify round 2 (2026-12-22)

Source: verify-report.md round 2, approved by JoDi27, in the session, 2026-12-22.

| Gap | Action | Became |
| --- | --- | --- |
| G5 | Record a Deviation (option a) | Deviations row A2/G5 |
