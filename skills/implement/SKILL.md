---
name: implement
description: Implement a spec task by task, ticking each task only when its check passes. For a fix spec, which has no plan, it also approves the spec with its tasks, and turns the gaps a verification found into tasks. Use when a feature spec in specs/ is planned or in progress, or when a fix spec is in draft with nothing left to clarify, approved or blocked after a verification, or in progress.
argument-hint: <spec ID> [task ID, e.g. T3]
---

# Implement

Arguments: the input the skill was started with (spec ID, then an optional task ID)

**Docs folder.** `docs/` in this skill means the project's docs folder: `docs_dir` in `specs/jsdd.yml`, or `docs` when it is not set. `jsdd paths` prints it and the path of every kit document (where your client runs the kit's session-start hook, its context names the folder too when it is not `docs/`). Read and write the kit's documents there, and give the folder to the helpers you start.

**Runtime mode.** Run `jsdd mode` first. The decision points below are marked with their gate, like (gate `plan.approve`). When you reach one, `jsdd gate <gate>` gives its policy. `ask`: a person decides, as the step says; in `manual` mode every gate asks. `auto`: pass it by the gate's rule in "Autopilot and autonomous rules" below, and record the decision as `auto: <gate>` with what passed it, never as a person's; when the rule cannot pass it, park. `park`: ask nobody and guess nothing. Run `jsdd park <ID> <gate> "<what a person must decide>"`, release your claims, run `jsdd status --write`, and stop (inside the auto skill (`/jsdd:auto`), go to its pull request step). In a mode other than `manual`, `autopilot`, and `autonomous`, stop and tell the user that this skill does not support it.

## Autopilot and autonomous rules

In `autopilot` and `autonomous` mode (see the auto skill, `/jsdd:auto`), these rules pass this skill's gates. Nobody is asked anything.

- **Plan approval** (gate `plan.approve`): passes when the spec folder has `checks.lock` and the changelog says the current plan (or its newest amendment) was approved by `auto: plan.approve`. Otherwise, approve it as the plan skill's (`/jsdd:plan`) autopilot rule does (reviewer rounds, then `jsdd freeze <ID>`), or park. The changelog line for `in-progress` is "Implementing (auto: plan.approve)."
- **Stuck** (gate `implement.stuck`):
  - A check fails: fix the code, never the check or the assertions of the tests it runs. Up to `jsdd budget attempts_per_task` attempts (a change, then `jsdd done`). Still failing: release the task, park at `implement.stuck` with the failing output in one line. While tasks are handed out (step 2a), each attempt is a helper's, and you count them; park after the last one. Stop sooner, when no attempt could pass (step 2a says when), by the rule below that fits.
  - The plan is wrong: add a Deviation row starting `auto: implement.stuck:` with what changed and why, and change the design or tasks. A changed or new check needs the reviewer helper in `plan` mode (as the plan skill's step 4 starts it), told which tasks changed and why, to raise no blocking finding; then `jsdd freeze <ID> --accept <Tn>` for a changed check, or `jsdd freeze <ID>` for a new task. Otherwise park.
  - A decision the plan lacks: decide it only when nothing in the spec, the constitution, or `docs/decisions.md` bears on it and a user of the product would not notice the difference (a name, an internal structure); record it as a Deviation starting `auto: implement.stuck:`. Anything else parks.
  - Something only a person can do (credentials, an account, a paid service, a device): park.
- **Manual checks** (gate `task.manual_check`): park.
- **Spec changes** (gate `spec.change`): park, unless the gate is `auto` (autonomous mode, preset `hands-off`). Then release the task and send the question to the product helper, in a fresh context where available, else following its prompt in this session (prompt: `references/sdd-product.md` in the auto skill; in Claude Code, the `sdd-product` agent), as the verify skill's (`/jsdd:verify`) spec-change rule does; when it decides the spec changes, record it in the spec's changelog as `(auto: spec.change, sdd-product, <class>, AS-nn)`, set `status: draft`, and return to the auto skill (`/jsdd:auto`), which runs the specify skill (`/jsdd:specify`) step 3a and the plan skill (`/jsdd:plan`) in amend mode. An answer beyond the product class parks.
- **Commits** (gate `commit`): after each `jsdd done`, commit only that task's files with a message starting `[<ID>] T<n>`.

## Fix specs

A fix (`type: fix`) is a small change with a short spec and a task list, and no plan. This section says what differs for it; the rest of this skill applies as written.

- **Modes.** A fix is always a person's work. While this session has an open run (`jsdd run active` prints something), stop and say that unattended runs do not take fixes yet. Otherwise the user's start of this skill passes the two approvals below, and every later gate asks, as in `manual` mode, whatever `jsdd mode` says: skip "Autopilot and autonomous rules", and never run `jsdd freeze`.
- **Status.** It may be `draft`, `approved`, `planned`, `in-progress`, or `blocked` with a `verify-report.md` whose Decision is `declined`. Stop at any other.
- **Ready to start.** Before you claim or change anything, check that `spec.md` has no `[NEEDS CLARIFICATION` marker, that `tasks.md` exists with at least one task, and that every task has a check. If not, name everything that is missing, change nothing, and stop: suggest the specify skill (`/jsdd:specify <ID>`). Do the same for a `draft` fix with a `verify-report.md` whose Decision is `approved`, when a kept gap is a spec change and the spec's changelog has no line for it ("Verify round <r>/G<n>: …"): the specify skill makes that change first.
- **Approval.** On a `draft` fix, running this skill is the user's approval of its spec and its tasks together (gates `spec.approve` and `plan.approve`). Set `status: in-progress` and `updated`, and add the changelog line "Approved with its tasks (<who>); implementing."
- **Reading.** There is no `plan.md`: read `specs/constitution.md`, `spec.md`, and `tasks.md`. Wherever this skill says the plan's Deviations, they go in the Deviations section of `tasks.md`. In step 2a, give the helper the paths that exist.
- **Gaps from a verification.** When `verify-report.md` has a Decision of `approved` and its **Planned as:** line is not filled in yet, or the fix is `blocked`:
  1. `blocked`: the user declined the fixes before, and running this skill resumes them. Show the report's Proposed actions and ask which to keep (gate `verify.gaps`), and which option for each gap that has several (gate `verify.gap_option`). First record each answer on its gap (`Chosen: b (<who>)` or `(dropped by <who>)`), and set Decision, naming the implement skill, to `approved (<who>, via /jsdd:implement, <date>)`. If the status is `approved` but a gap with options has no `Chosen:` answer, ask for that too. Never record an answer the user did not give.
  2. If a kept gap is a spec change the specify skill has not made yet (no changelog line), set `status: draft`, add the changelog line "Spec changes from verification round <r> go through /jsdd:specify first.", run `jsdd status --write`, suggest the specify skill (`/jsdd:specify <ID>`), and stop.
  3. Turn each kept gap into what its action says, never one the user dropped: a new task under the heading `### Repairs from verify round <n>`, after the last task and numbered on from it, its head line ending `→ AC-n (G1)`; a row in Deviations; or an item in `BACKLOG.md`. A spec change that the specify skill has made becomes a task when the code still has to change, and nothing otherwise.
  4. Fill in **Planned as:** with what came of it ("T3 and T4 in tasks.md"), set `status: in-progress`, and add a changelog line. With no new task, suggest the verify skill (`/jsdd:verify <ID>`) and stop.
- **Limits.** A fix changes one behavior and needs no plan. When the work turns out to need a choice between real alternatives, a new dependency, a second behavior, or a fourth task, stop, say which limit it breaks, and ask the user whether to make it a feature or go on as a fix (gate `implement.stuck`). Go on only when they say so, and record it in the changelog ("Goes on as a fix by <who>'s choice: <the limit>."); do not ask again about a limit the changelog already has. Repairs do not count towards the three tasks.
- **Becoming a feature.** When the user chooses that, or asks for it: set `type: feature` and `status: draft`, and add the changelog line "Became a feature: <why>." Under Problem, add the marker `[NEEDS CLARIFICATION: became a feature because <why>: what is in and out of scope, and what should happen?]`, so nobody plans it before that is settled. Keep the ID, the rest of the text, and `tasks.md` with its ticks. Release this session's claims on it, run `jsdd status --write`, suggest the specify skill (`/jsdd:specify <ID>`), and stop.
- **Finish.** Once every task is ticked, suggest the verify skill (`/jsdd:verify <ID>`). Never start it yourself.

## 1. Gate

- Open the spec folder `specs/<ID>-*/`. If no ID was given, run `jsdd next` and ask which one.
- Run `jsdd validate <ID>`. If it fails, list its problems, change nothing, and stop: for a `draft` spec, or one whose status the kit does not know, suggest the specify skill (`/jsdd:specify <ID>`) or fixing the frontmatter by hand; for any other, fixing it by hand, since a claim on it is refused until it is valid.
- If the spec is a spike (`type: spike`), stop and follow the spike skill (`/jsdd:spike`) instead.
- If the spec is a baseline (`type: baseline`), stop: nothing is built. Suggest the verify skill (`/jsdd:verify <ID>`).
- If the spec is a fix (`type: fix`), follow "Fix specs" above in place of the next three points, then go on at "Where the tasks run".
- The status must be `planned` or `in-progress`. If it is `draft` or `approved`, stop and suggest the plan skill (`/jsdd:plan <ID>`) (or the specify skill (`/jsdd:specify <ID>`) first, for a `draft` spec with a `verify-report.md` whose Decision is `approved`: its spec is being revised). If it is `blocked` with a `verify-report.md` whose Decision is `declined`, stop and suggest the plan skill (`/jsdd:plan <ID>`), which resumes it by planning the gaps.
- Running this command is the user's approval of the plan (gate `plan.approve`). If the status is `planned`, set it to `in-progress` and add a changelog line.
- Read `specs/constitution.md`, `spec.md`, `plan.md`, and `tasks.md`.
- **Where the tasks run.** Run `jsdd context <ID>` once, before claiming anything, and tell the user its `context:` and `why:`, and any `note:`. Keep the answer until this skill stops, also when fewer tasks are left later. `session`: follow step 2. `fresh`: follow step 2a, with two exceptions that follow step 2:
  - A task ID was given and `setting:` is not `fresh`: one task does not fill this session.
  - Your client cannot start a helper in a fresh context: say so.
- **The light model.** Only when step 2a applies, `light model:` is not `none`, and `routine:` is not `none`: check, before claiming anything, that your client can start a helper on that model. Use your client's own list of models for helpers; where it has none, start a helper on it that only answers "ready". Never judge the name from memory. If the client does not accept it, name the value, where it was set, and the models your client accepts when it lists them. Then, by the gate (gate `implement.stuck`):
  - `ask`: ask the user, as a multiple-choice question (your client's question tool where it has one): stop and fix the setting, or go on with this session's model.
  - `auto` or `park`: go on with this session's model, and say so in your final message and, when the run has a run report, under its "Decisions made without a person". A light model only saves cost, so the run does not park for it.

## 2. Work the tasks

Other sessions may be working on the same spec. Never pick a task by reading `tasks.md`; claim it, and work only on a task you hold.

1. Claim the task: `jsdd claim <ID> <Tn>` for a given task (refused while earlier tasks are unfinished; then use `jsdd claim <ID> next`), or else `jsdd claim <ID> next`, which prints the task it claimed (or the one this session already holds). If the claim fails, stop and report its message: who holds which task, or what the free tasks wait on.
2. Do exactly that task, following the plan. Test first where the task calls for it.
3. Run the build and the relevant tests so the tree stays green.
4. Run `jsdd done <ID> <Tn>`. It runs the task's check and, only when it passes, ticks the task and marks the claim done. Never tick a task by editing `tasks.md`. If the check fails, fix the work and run it again. For a `check: manual:` task, do the check (or ask the user to) (gate `task.manual_check`) and run `jsdd done <ID> <Tn> --manual "<who checked what>"`. If a task has no check at all, add one to the task in `tasks.md` (a `- check:` sub-bullet, or on its line for a one-line task) and a row to the plan's Deviations.
5. If the user has asked for commits (gate `commit`), commit with a message starting `[<ID>] T<n>`; otherwise suggest that message.
6. Continue from step 1 with `claim <ID> next`, unless a task ID was given.

Stop and ask the user (gate `implement.stuck`) when: a check fails and the fix is not obvious, the plan turns out wrong, a task needs a decision the plan does not cover, or something requires a human action. If you stop with the task unfinished, keep the claim only if this session will resume it; otherwise release it with `jsdd release <ID> <Tn>`.

When reality disagrees with the documents, update them before the code (Article 4):
- Plan wrong: add a row to the plan's Deviations, and change the design or tasks.
- Spec wrong (behavior, scope, or ACs change): stop, explain, and get the user's agreement before editing the spec and its changelog (gate `spec.change`).
- New work found: add a new task; never do untracked extra work.

## 2a. Hand the tasks out (fresh contexts)

You coordinate: you give one task to one helper, one helper at a time, also for tasks marked `[P]`. You claim, check, record, and commit. Never edit the project's code yourself, or change its files in any other way, however small the thing that is missing (a line, a name, a file's mode): it is the next attempt's work. You do edit the spec's documents. When the user has not asked for commits, suggest once, before the first task, a commit after each one: it keeps each helper's changes apart.

For each task:

1. While a run is open, run `jsdd run status <ID>` first. When it fails, the budget is spent: hand out nothing more, and go to the auto skill's (`/jsdd:auto`) pull request step.
2. Claim it: `jsdd claim <ID> next` (or the task ID that was given). If the claim fails, stop and report its message, as in step 2.
3. A task only a person can do is not handed out: follow step 2 for it. A task with a `check: manual:` is handed out like any other; only its check is not.
4. Start the implementer helper in a fresh context (prompt: `references/sdd-implementer.md`; in Claude Code, the `sdd-implementer` agent) with:
   - the task as written, its whole block;
   - the notes above the task list, and the plan's Deviations so far, as written;
   - the paths of `specs/constitution.md`, `spec.md`, `plan.md`, and `tasks.md`. Do not replace the documents with an excerpt or a summary: the helper opens what `refs:` names. Only when the task has no `refs:` line, tell it to read `plan.md` whole;
   - whether a run is open.
   - On a later attempt, all of the above again, and also the failing output and which changes to undo first. The new helper knows nothing of the attempt before it.

   For the first attempt at a task `routine:` lists, ask for the light model, when one is set and your client accepted it. Every other task, and every later attempt, runs on this session's model: ask for none. When your client cannot choose a helper's model, all of them do.
5. Wait for its report, and do nothing else meanwhile. While a run is open, always start the helper in the background, where your client has the choice (in Claude Code, `run_in_background: true`), and end your turn until the report arrives: the run's limit on waiting covers only that. With a person present, either way will do.
6. Look at what changed (`git status`, `git diff`) against the task and the report. Changes that do not belong to the task, or that touch the spec's folder, count as a failed attempt.
7. Record what the report says, before the check: a row in the plan's Deviations for each difference from the plan, and a new task for new work the spec needs.
8. Run `jsdd done <ID> <Tn>` yourself. For a `check: manual:` task, do the check or ask the user to (gate `task.manual_check`), then run it with `--manual`, as in step 2.
9. If the check fails, step 6 did, or the helper stopped because the check still fails and it does not know why, start a new helper for the same task with what failed, up to `jsdd budget attempts_per_task` attempts in all, in every mode. Still failing: stop as step 2 says (gate `implement.stuck`). Stop sooner only when the failure shows that no attempt could pass: the check contradicts the plan or the spec, or asks for something neither has. Then say why no attempt could pass, and follow the rule for what you found: the plan is wrong, or a decision is missing. A requirement the plan has, but the task's `refs:` left out, is no such case: add it to the task's `refs:`, and go on with the next attempt.
10. Commit by the rule of step 2 (gate `commit`), then go on with the next task, unless a task ID was given.

A helper that stopped for another reason has found that the plan is wrong, that a decision is missing, or that a person must act. Handle it by the rules at the end of step 2 (gates `implement.stuck` and `spec.change`), and update the documents, before you hand out another task. Then give the same task to a new helper.

## 3. Finish

- Make sure this session holds no claim it will not resume (`jsdd claims`). Run `jsdd status --write`.
- Report briefly: tasks done in this session, what is left, deviations recorded, and the next step: the implement skill (`/jsdd:implement <ID>`) again, or the verify skill (`/jsdd:verify <ID>`) once every task is ticked.
