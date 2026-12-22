---
id: 013
title: "A fresh context for each task"
type: feature
status: done
phase: 1
depends_on: []
refs: ["PLAN.md A fresh context for each task", "BACKLOG.md ND-03", "ROADMAP.md idea 3", "FR-SPEC-17", "FR-SPEC-24", "FR-SPEC-25", "FR-SPEC-38", "FR-SPEC-39", "FR-AUTO-02", "FR-AUTO-11"]
updated: 2026-12-22
---

# 013 · A fresh context for each task

## Problem

The implement skill works through all of a spec's tasks in one session. On a long task list the session fills up with design pages, code, and test output that the next task does not need, and the work drifts. Reviews and research already run in fresh contexts; implementing does not (ROADMAP idea 3). This spec is the PLAN.md Phase 1 item of the same name.

Existing specs show that tasks can be handed over, but not on their own text alone. Each task names its files and one check, while the design, the rules that hold for every task, and what earlier tasks changed live in `spec.md`, `plan.md`, and the top of `tasks.md`. So a task has to say where the rest is: a helper starts from its task, and opens the parts of the documents the task points to, and more only when it needs it.

Handing tasks over costs time and tokens that a short spec does not earn back, so it is a project setting, and **off by default**: a project that sets nothing works as it does today. Once tasks run in contexts of their own, a simple one can also run on a smaller model. That is a second, separate choice, also off by default.

## Scope

**In:**

- An optional `implement:` section in `specs/jsdd.yml`, and an override for one session or run.
- A command that says how a spec's tasks will run and why, for the skill and for other clients.
- The implement skill handing each task to a fresh context when the setting says so, with the session as coordinator.
- References on each task to the parts of the plan it needs, written by the plan skill and checked by the reviewer.
- What a helper is given, what it may not do, and what it reports back.
- A `routine` mark on a task, proposed by the plan skill and checked by the reviewer, and a setting that names the model for marked tasks.
- Checking, before any task starts, that the light model is one the client can start a helper on.
- The same behavior in autopilot and autonomous runs, on a person's machine and in the cloud.
- What a client other than Claude Code needs to do the same, such as one that gets the kit through an MCP server: the decision as JSON, and the helper's instructions among the skill's files.
- The workflow guide and the changelog.

The section, with every key (all optional):

```yaml
implement:
  context: auto         # session (default) | auto | fresh
  fresh_from: 8         # auto only: fresh contexts from this many unfinished tasks (default 8)
  light_model: sonnet   # model for tasks marked "routine: yes"; none by default
```

**Out:**

- Running tasks at the same time. The coordinator hands out one task at a time, `[P]` tasks included; separate sessions can still take `[P]` tasks in parallel, as today. Goes to BACKLOG.md "Next".
- A model per task, or more than one light model. A task says how hard it is; the setting says which model that means, so changing models never edits an approved plan.
- Choosing the model of the reviewer, the product helper, or the other helpers.
- Making the coordinator's duties optional. Claims, `jsdd done`, and commits stay with it (P1).
- Turning fresh contexts on by default, or for autonomous runs only. To be reconsidered once real specs have used them; goes to BACKLOG.md "Next".
- Comparing a finished screen with its design. A check still proves only what it tests, and verification stays as it is. Goes to BACKLOG.md "Next", for the verify skill.
- Changes in the products that use the kit. Each one takes this up when it raises its pinned kit version; until then it works as today.
- Starting a helper from anything but the client the skill runs in: neither `bin/jsdd` nor an MCP server starts one.

## User scenarios

### S1 · Nothing set

A developer runs the implement skill in a project with no `implement:` section. Everything works as before the upgrade, however many tasks the spec has.

### S2 · A long spec

A team sets `context: auto`. A developer runs the implement skill on a spec with 26 unfinished tasks.

1. The session says that each task will run in a fresh context, and why (26 unfinished tasks, from 8).
2. It claims the next task and starts a helper for it.
3. The helper starts from its task, opens the plan sections and acceptance criteria the task points to, does the task, and reports what it changed.
4. The session looks at the changes, runs `jsdd done`, and records any deviation, then hands out the next task.
5. On a spec with 4 unfinished tasks, the same project works in one session.

### S3 · Trying it once

A developer wants fresh contexts for one spec without changing the project. They set `SDD_CONTEXT=fresh` for that session.

### S4 · A helper gets stuck

A helper finds that the plan is wrong, or needs a decision the plan lacks. It stops and reports instead of guessing or asking the person. The session handles it as it handles being stuck today: it asks the person, or in an unattended run follows the gate.

### S5 · A run in the cloud

A project with `context: auto` in its committed `specs/jsdd.yml` is built by an unattended run in a fresh container.

1. The run reads the setting from the clone; nothing on the machine has to be configured.
2. It hands the tasks out one by one, and nobody is asked anything.
3. When the run's time is spent, it hands out no further task and stops as it does today.

### S6 · Another client

A developer uses a client that gets the kit's skills and rules through an MCP server.

1. If the client can start helpers, the skill works as in S2, with the same instructions for the helper.
2. If it cannot, the skill says so and works in one session.

### S7 · Simple tasks on a smaller model

A team sets `light_model`. The plan marks two documentation tasks as routine, the reviewer agrees, and the developer sees the marks when reviewing the plan. Those two run on the light model. When one fails its check, the next attempt runs on the main model.

## Requirements

**Settings**

- **R1** (FR-SPEC-38) While neither the project nor the environment sets a context, the system shall use `session`, whatever the number of tasks and also when the `implement:` section has other keys.
- **R2** (FR-SPEC-38) The system shall take the context from `$SDD_CONTEXT`, else `implement.context` in `specs/jsdd.yml`, else `session`. `session` and `fresh` apply as they are; `auto` means `fresh` when the spec has at least `fresh_from` unfinished tasks, else `session`.
- **R3** (FR-SPEC-38) When `jsdd context <ID>` runs, the system shall print whether the spec's tasks run in `session` or `fresh`, the setting that decided it and where it came from, the number of unfinished tasks, which of them are routine, and the light model with where it came from, or that there is none. With `--json` it shall print the same as a documented `jsdd.context/1` document.
- **R4** (FR-SPEC-38) If `$SDD_CONTEXT` has a value that is not `session`, `auto`, or `fresh`, or `specs/jsdd.yml` is invalid, then the system shall use `session` and say why.
- **R5** (FR-SPEC-38) If a spec has no task list, then `jsdd context` shall say so and exit non-zero.
- **R6** (FR-SPEC-38) While the context setting is `session` and the project sets `fresh_from` or `light_model`, `jsdd context` shall say that those keys have no effect.
- **R32** (FR-SPEC-38) `jsdd auto run` shall pass the context and light-model overrides of its environment on to the session it starts. The `cloud` profile shall set neither, so a cloud run follows the project's setting unless its environment says otherwise.
- **R7** (FR-AUTO-02) When the `implement:` section has an unknown key, a `context` outside the three values, a `fresh_from` that is not a whole number from 1 to 999999999, or a `light_model` that is empty or not a single word, the system shall treat `specs/jsdd.yml` as invalid, as for any other config rule: every gate asks, `jsdd mode --check` lists the problem with its line and exits 2, and the board says that the config is invalid.

**Working through the tasks**

- **R8** (FR-SPEC-17) While the context is `session`, the implement skill shall work through the tasks in one session as it does today: set the spec in-progress and, task by task, claim the next task, do it, run `jsdd done`, and commit when the user asks.
- **R9** (FR-SPEC-24) When the implement skill starts on a spec, it shall read the context once with `jsdd context`, tell the person which one applies and why, and keep it until it stops, even when the number of unfinished tasks falls below `fresh_from` on the way.
- **R10** (FR-SPEC-24) When the skill is started for one named task, it shall do that task in the session unless the setting is `fresh`, since one task does not fill a context.
- **R11** (FR-SPEC-24) While the context is `fresh`, the skill shall give each task to a new helper in a context of its own, one task per helper and one helper at a time.
- **R12** (FR-SPEC-24) The skill shall give the helper its task as written, the notes above the task list, the plan's Deviations so far, and the paths of the constitution, `spec.md`, `plan.md`, and `tasks.md`. It shall tell the helper to open what the task refers to before it starts, and anything else in those documents only when it needs it.
- **R26** (FR-SPEC-24) The plan skill shall give each task, amendment tasks included, a `refs:` line naming the plan sections and decisions it builds on, by their heading or ID, or `none` when its own text is enough. The acceptance criteria stay where they are, on the task's head line.
- **R27** (FR-SPEC-24) When the reviewer reviews a plan, it shall raise a finding on a task that cannot be done from its own text and what it refers to, and on a reference that names nothing in the plan.
- **R28** (FR-SPEC-24) If a task has no `refs:` line, then the skill shall tell its helper to read `plan.md` whole, so plans written before this version still work.
- **R31** (FR-SPEC-24) The helper's instructions shall ship among the implement skill's files and name no client's feature without a neutral alternative, so every client that gets the skill gets them.
- **R13** (FR-SPEC-24) If the client cannot start a fresh context, then the skill shall say so and work through the tasks in the session.
- **R14** (FR-SPEC-25) While the context is `fresh`, the coordinating session shall claim each task, hand it out, look at the changes against the task, run `jsdd done`, record deviations and new tasks, and commit under the same rule as today. It shall not edit the project's code itself.
- **R15** (FR-SPEC-25) A helper shall do only its task, and shall not claim, release, or tick a task, commit, edit the spec's documents, edit in an unattended run the files a run may not edit, start another helper, or ask the person anything.
- **R16** (FR-SPEC-25) When a helper ends, it shall report the files it changed, the tests it added and ran with their results, every way the work differs from the plan, any new work it found, and what stopped it, if anything did.
- **R17** (FR-SPEC-25) If `jsdd done` fails, then the coordinator shall give the failing output to a new helper for another attempt, up to `jsdd budget attempts_per_task` attempts in every mode, and then treat the task as stuck (gate `implement.stuck`). It shall treat the task as stuck sooner only when the failure shows that no attempt could pass, because the check contradicts the plan or the spec, or asks for something neither has, and shall say so.
- **R18** (FR-SPEC-25) If a helper reports that the plan is wrong, a decision is missing, or a person must act, then the coordinator shall handle it by the rule the skill already has for that case, before it hands out another task.
- **R19** (FR-SPEC-25) While an unattended run is open, the protections on the session shall hold for its helpers too: the files a run may not edit, and the block on questions.
- **R29** (FR-SPEC-25) While an unattended run is open, the coordinator shall check the run's budget before it hands out each task, and hand out none once it is spent.
- **R30** (FR-SPEC-25) While an unattended run is open, the coordinator shall wait for its helper's report before it does anything else, for up to the run's wall-time budget for each helper, so the run never ends with a helper still working and no shorter limit of the client on background work stops a helper.
- **R35** (FR-AUTO-11) While this session's run or loop is open, `jsdd run stop-check` (called by the stop hook) shall block the session from stopping with a message for its state, and shall let it stop on a repeat stop when nothing changed since the last block, as today; but while a helper of the session is still working, the stop hook shall let the session pause for it, and the pause shall not count as a stop.

**Routine tasks**

- **R20** (FR-SPEC-39) A task may carry the line `routine: yes`. A task without it is not routine.
- **R21** (FR-SPEC-39) The plan skill shall mark a task routine only when the plan leaves no design choice in it and its check would catch a wrong result, and the reviewer shall raise a finding on a mark that does not meet this.
- **R22** (FR-SPEC-39) The system shall take the light model from `$SDD_LIGHT_MODEL`, else `git config jsdd.lightModel`, else `implement.light_model` in `specs/jsdd.yml`, else none, and print it as written: the kit keeps no list of models, since each client has its own.
- **R23** (FR-SPEC-39) While the context is `fresh` and a light model is set, the skill shall ask for that model for the first attempt at a routine task. Every other task, and every later attempt, shall use the session's own model.
- **R24** (FR-SPEC-39) If no light model is set, or the client cannot choose a helper's model, then routine tasks shall run on the session's own model.
- **R33** (FR-SPEC-39) While the context is `fresh`, a light model is set, and an unfinished task is routine, the skill shall check, before it claims a task, that the client can start a helper on that model: against the client's own list of models for helpers, or, where it has none, by starting a helper on it that does nothing. It shall not judge the name from memory.
- **R34** (FR-SPEC-39) If that check fails, then the skill shall name the value, where it was set, and the models the client accepts when it lists them. With a person present it shall ask whether to stop and fix the setting or go on with the session's own model; in an unattended run it shall go on with the session's own model and say so in the run's report.

**Documentation**

- **R25** (FR-SPEC-38, FR-SPEC-39) The workflow guide shall describe the section, its defaults, the overrides, and the routine mark, say that the light model must be a name the client accepts for a helper, and say which settings reach a run in a fresh clone. The changelog shall say that everyone on a project needs the new version before the section is committed, because an older one reports the config as invalid.

## Acceptance criteria

- **AC-1** Given a spec with 26 unfinished tasks and no `implement:` section, or one with only `fresh_from: 2`, when `jsdd context` runs, then it prints `session` (R1).
- **AC-2** Given `context: auto`, when a spec has 7 unfinished tasks, then the context is `session`, and with 8 it is `fresh`; ticked tasks do not count; `fresh_from: 3` moves the limit to 3 (R2).
- **AC-3** Given each value in the project, when `$SDD_CONTEXT` names another, then the environment wins, and the output names it as the source (R2, R3).
- **AC-4** Given any of the cases above, when `jsdd context <ID> --json` runs, then it prints a `jsdd.context/1` document with the same facts as the text, and `docs/machine-output.md` lists it (R3).
- **AC-5** Given `SDD_CONTEXT=banana`, or an invalid `specs/jsdd.yml` that also says `context: fresh`, when `jsdd context` runs, then it prints `session` with the reason (R4).
- **AC-6** Given a spec with no `tasks.md`, when `jsdd context` runs, then it says so and exits non-zero (R5).
- **AC-7** Given `light_model` or `fresh_from` with the context setting `session`, when `jsdd context` runs, then it says that the key has no effect (R6).
- **AC-8** Given each mistake R7 lists, when `jsdd mode --check` runs, then it names the line and the problem and exits 2; a valid section passes (R7).
- **AC-9** Given a project with no section, when the implement skill runs on a spec with 8 or more tasks, then it starts no helper for a task and works as before (R8).
- **AC-10** Given `context: fresh` and a spec with three tasks, when the implement skill runs, then it says which context applies and why, starts three helpers one after another, each for one task, and every task is ticked by `jsdd done` run by the coordinator (R9, R11, R14).
- **AC-11** Given `context: auto` and a spec with 8 unfinished tasks, when the first is done and 7 are left, then the skill still hands the next one over (R9).
- **AC-12** Given `context: auto` and a spec with 8 unfinished tasks, when the skill is started for one named task, then it does it in the session; with `context: fresh`, it hands it over (R10).
- **AC-13** Given the text a helper is started with, when it is read, then it holds the task, the notes above the task list, the Deviations, and the four paths; tells the helper to open what the task refers to first and the rest only when needed; states what R15 forbids; and asks for the report of R16 (R12, R15, R16).
- **AC-14** Given a client with no fresh contexts, when the context is `fresh`, then the skill says so and works in the session (R13).
- **AC-15** Given a task whose check keeps failing on things the plan asks for, when `attempts_per_task` is 2, then the second attempt gets the failing output, and after it the skill follows `implement.stuck` and leaves the task unticked. Given a check that contradicts the plan, or asks for something neither the plan nor the spec has, then the skill may follow `implement.stuck` after the first attempt, and says why no attempt could pass (R17).
- **AC-16** Given a helper that reports a missing decision, when the mode is manual, then the coordinator asks the person before it hands out another task; in an unattended run it follows the gate (R18).
- **AC-17** Given an open unattended run, when a helper tries to edit `specs/constitution.md` or to ask a question, then it is blocked as the session would be (R19).
- **AC-18** Given a plan with a routine mark on a task that leaves a design choice open, when the reviewer reviews the plan, then it raises a finding on the mark; the plan skill and the task template say when a task may be marked (R20, R21).
- **AC-19** Given a light model in the environment, in git config, and in the project, when `jsdd context` runs, then the first of them wins and is named as the source; with none set, it says there is none (R22).
- **AC-20** Given `context: fresh` and a light model, when a routine task and an unmarked one run, then only the routine one asks for the light model, and after a failed check its next attempt does not (R23).
- **AC-21** Given a routine task and no light model, when it runs, then no other model is asked for (R24).
- **AC-30** Given `light_model: sonet` and a spec with an unfinished routine task, when the implement skill runs with a person present, then before any task is claimed it names `sonet`, `specs/jsdd.yml`, and the models the client accepts, and asks whether to stop or go on with the session's own model (R33, R34).
- **AC-31** Given the same in an unattended run, when it runs, then nobody is asked, every task runs on the session's own model, and the run's report names the rejected value (R34).
- **AC-32** Given a light model the client accepts, or a spec with no unfinished routine task, when the skill runs, then it asks nothing about the model (R33).
- **AC-33** Given an open unattended run, when the session pauses while a helper is working, then it is not sent back and the run stays open; when it stops with no helper working, it is sent back as today, also right after such a pause (R35).
- **AC-22** Given the workflow guide and the changelog, when they are read, then they say what R25 lists (R25).
- **AC-23** Given a plan with a design section that two of its tasks build on, when the plan skill writes the tasks, then both name that section under `refs:`, and a task that needs nothing more says `refs: none`; the task template shows the line (R26).
- **AC-24** Given a plan where one task leaves out a section it depends on and another refers to a heading that does not exist, when the reviewer reviews it, then it raises a finding on each (R27).
- **AC-25** Given a task with no `refs:` line, when it is handed over, then the helper is told to read `plan.md` whole (R28).
- **AC-26** Given a fresh clone with `context: fresh` committed and no other setting, when an unattended run starts under the `cloud` profile, then `jsdd context` in its session prints `fresh` from `specs/jsdd.yml`; with `SDD_CONTEXT=session` in the runner's environment, it prints `session` (R32).
- **AC-27** Given an unattended run whose time is spent after the first of three tasks, when the coordinator goes on, then no second helper starts and the run ends as a spent budget does today (R29).
- **AC-28** Given an unattended run on a spec with two tasks and `context: fresh`, when one helper works for longer than 10 minutes, then the run waits for its report, both tasks are ticked, and no helper was still working when the session ended (R30).
- **AC-29** Given the core tarball, when the implement skill is read from it, then the helper's instructions are among its files and the kit's skill check passes on them (R31).

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SPEC-17 | modifies | R8 |
| FR-SPEC-24 | adds | R9, R10, R11, R12, R13, R26, R27, R28, R31 |
| FR-SPEC-25 | adds | R14, R15, R16, R17, R18, R19, R29, R30 |
| FR-SPEC-38 | adds | R1, R2, R3, R4, R5, R6, R25, R32 |
| FR-SPEC-39 | adds | R20, R21, R22, R23, R24, R25, R33, R34 |
| FR-AUTO-02 | modifies | R7 |
| FR-AUTO-11 | modifies | R35 |

## Open questions

Decided with the owner in the session, 2026-12-22:

- Q: What applies when a project has no `implement:` section? A: `session`. Nothing changes until a project opts in.

- Q: What is a helper given? A: Its task, which points to the parts of the documents it needs; the helper opens those itself, and more when needed (asked for by the owner). The Deviations and the notes above the task list are always given, because a task written at planning time cannot point to what a later task changed (proposed, to confirm). FR-SPEC-24 said "plan excerpt" and is reworded.

- Q: Does the kit check that `light_model` names a real model? A: Yes, in this spec (decided by the owner). The skill asks the client, because the kit names no client's models (P3). What follows a failed check is proposed, to confirm: ask when a person is present, else go on with the session's own model and report it.

Proposed in the session or while drafting, for the owner to confirm in this review:

- Q: What is the unit of work for a fresh context (ND-03)? A: One task. The coordinator owns every claim. The plan records it as a decision.
- Q: Is 8 the right default for `fresh_from`? A: It is an estimate, not a measurement: of this project's specs, those with 4 tasks stay in one session and those with 8 to 15 do not. It applies only with `auto`.
- Q: Does a single named task go to a helper under `auto`? A: No, only under `fresh` (R10).
- Q: Do the light model and the routine mark belong in this spec? A: Yes, as its last tasks, so fresh contexts can be built and used first. They can move to a spec of their own if the plan comes out larger than a few days.

Facts for the plan, about Claude Code (its documentation, and one test in a session, 2026-12-22):

- A command a helper runs sees the coordinator's session ID (tested), and the documentation says that hooks get the same ID as commands do and that plugin hooks run inside helpers. So the protections of R19 should hold as they are; AC-17 proves it. It also means that `bin/jsdd` cannot tell a helper from its coordinator: R15 rests on the helper's instructions, while `jsdd done` still ticks only on a passing check. This answers ND-03, spec 003 P4, and spec 004 P2.
- A helper starts in the background unless told otherwise, and a headless session waits at most 10 minutes for one before it stops it and drops its work. R30 rules that out.
- What helpers spend counts toward the session's cost cap. A helper has the session's permission mode and cannot ask the person a question.
- The model asked for when a helper is started must be a short name such as `sonnet` or `haiku`, not a full model ID.

ND-03 also leaves to the plan whether `claim` and `done` refuse a spec that is not planned or in-progress.

## Changelog

- 2026-12-22 Created from PLAN.md Phase 1 "A fresh context for each task" (FR-SPEC-24, FR-SPEC-25). Default `session` decided by the owner. In docs/product/requirements.md: FR-SPEC-17, FR-SPEC-24, FR-SPEC-25, and FR-AUTO-02 reworded, FR-SPEC-38 and FR-SPEC-39 added.
- 2026-12-22 Owner's review: a helper starts from its task and follows its references instead of reading every document. R12 and AC-13 reworded; R26 to R28 and AC-23 to AC-25 added; FR-SPEC-24 reworded.
- 2026-12-22 Owner's review: cloud runs and MCP clients checked against jsdd-runtime and jsdd-mcp. S5 and S6, R29 to R32, and AC-26 to AC-29 added.
- 2026-12-22 Facts about helpers in Claude Code checked and recorded; R25, R30, and AC-28 tightened (light-model names, the 10-minute limit on background work).
- 2026-12-22 Owner's review: checking the light model moved into scope. R7 and R22 reworded; R33, R34, and AC-30 to AC-32 added; FR-SPEC-39 reworded.
- 2026-12-22 Owner's review: comparing a screen with its design goes to BACKLOG.md for the verify skill.
- 2026-12-22 Approved (by JoDi27, in the session, by running /jsdd:plan).
- 2026-12-22 Planning: R35, AC-33, and FR-AUTO-11 added: the stop hook would have sent a waiting coordinator back to work, or ended the run, while a helper worked. R3 also lists the routine tasks; R30 bounded by the run's wall-time budget, so a helper that hangs cannot hold a run open for good.
- 2026-12-22 Planning (sdd-reviewer plan round 1): R30 bounds the wait for each helper, not the whole run; R15 names the files a run may not edit.
- 2026-12-22 Planned: plan.md and tasks.md (12 tasks), after two sdd-reviewer plan rounds, the second with no blocking finding; DEC-25 (settles ND-03) and DEC-26 recorded.
- 2026-12-22 Implementing (plan approved by running /jsdd:implement).
- 2026-12-22 Verification round 1 found gaps; spec changes approved (G1, G2), see verify-report.md.
- 2026-12-22 Verify round 1/G1: R17 and AC-15 say when the coordinator may stop before every attempt is used.
- 2026-12-22 Verify round 1/G2: R7 gives `fresh_from` an upper limit, so that a very large number cannot turn negative.
- 2026-12-22 Approved as revised (JoDi27, in the session, by approving the fixes).
- 2026-12-22 Planned: amendment A1 in plan.md for verification round 1 (T13 to T16).
- 2026-12-22 Implementing amendment A1 (approved by JoDi27 with the fixes), after one sdd-reviewer plan round with no blocking finding.
- 2026-12-22 Verification round 2 found one gap (G5, a record); a Deviation approved (JoDi27, in the session) and recorded as amendment A2.
- 2026-12-22 Done: verification round 3 converged (33 acceptance criteria pass, the full suite passes on 80835ed); capability changes merged into docs/product/capabilities/spec.md and auto.md.
