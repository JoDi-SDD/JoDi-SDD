---
id: 015
title: "A light track for small changes"
type: feature
status: done
phase: 1
depends_on: []
refs: ["PLAN.md A light track for small changes", "BACKLOG.md ND-01", "BACKLOG.md ND-02", "ROADMAP.md idea 2", "FR-SPEC-01", "FR-SPEC-08", "FR-SPEC-12", "FR-SPEC-15", "FR-SPEC-20", "FR-SPEC-21", "FR-SPEC-22", "FR-SPEC-23", "FR-AUTO-08"]
updated: 2026-12-28
---

# 015 · A light track for small changes

## Problem

A one-line bug fix goes through the same steps as a feature that takes days: specify, plan, implement, verify, with two documents to review and two reviewer passes. For a small change that costs more than the change itself, so people make it outside the kit as a `[meta]` commit. The README even tells them to. Those changes then have no requirement, no check, and no place on the board, and "everyday use" is one of the four things the intent document names as success.

This spec adds a light track: a `fix` spec that is short, is approved once, and still closes only when its checks and the full test suite pass. It delivers the PLAN.md Phase 1 item of the same name (ROADMAP idea 2).

The two tracks side by side:

| | Feature | Fix |
| --- | --- | --- |
| Commands | specify, plan, implement, verify | specify, implement, verify |
| Documents to review | `spec.md`, then `plan.md` and `tasks.md` | a short `spec.md` and `tasks.md`, together |
| Approvals before code | two: the spec, the plan | one: spec and tasks together |
| Checks | one per task, then the full suite | the same |
| Reviewer passes | on the plan and at verification | none, or one at verification (R14) |

## Scope

**In:**

- A `fix` spec type with its own short template and a `tasks.md`, but no `plan.md`.
- The specify skill choosing between a fix and a feature with the person, and writing the fix's tasks with the spec.
- The implement skill taking a fix straight from `draft`.
- A light verification of a fix, and what happens when it finds gaps.
- A fix that turns out to be larger becoming a feature, under the same ID.
- Fix specs on the board, in `jsdd next`, in `jsdd coverage`, in the capability documents, and in pull requests.
- The README, the workflow guide, and the changelog.

**Out:**

- Fix specs in autopilot and autonomous runs. A run skips them with a clear reason. Goes to a follow-up spec (BACKLOG.md "Next"), with the charter's `types`, the auto skill, the dry run, and the run result.
- A second light type, such as `chore`. Work that touches no product behavior (releases, CI, docs-only edits) stays a `[meta]` commit.
- A new skill or command for fixes. The existing skills recognise the type.
- Changing the feature track. Features keep every step and review they have.
- Deciding by machine whether a change is small. The skill proposes, the person decides.

## User scenarios

### S1 · A small bug

A developer finds that `jsdd next` prints a wrong hint.

1. They run the specify skill with a sentence about the bug. It says this looks like a fix, and why.
2. It writes a short spec: what is wrong, what should happen, the requirement row it belongs to, and one or two tasks, each with a check.
3. They read the two short files and run the implement skill, which is their approval.
4. The task is ticked when its check passes.
5. They run the verify skill. The checks and the full suite pass, and the spec closes.

### S2 · A small change in behavior

A developer wants a message to name one more thing. The requirement row changes with it, so the fix spec says so, and verification updates the capability document as it does for a feature.

### S3 · It was not small

Halfway through, the fix needs a decision between two designs. The session stops and says so. The developer agrees to make it a feature: the ID, the text, and the finished tasks stay, and the plan skill takes over.

### S4 · The suite fails

The fix's own checks pass, but the full suite finds a test it broke. The spec does not close. The developer approves the repair, it becomes one more task of the fix, and verification runs again.

## Requirements

**Creating a fix**

- **R1** (FR-SPEC-01, FR-SPEC-20) When `jsdd new fix <title>` runs, the system shall create `specs/NNN-slug/spec.md` from the fix template with status `draft` and print its path, with an ID from the same sequence as every other spec. The types feature, spike, and baseline shall work as before, and any other type shall be refused with a message that names all four.
- **R2** (FR-SPEC-20) The fix template shall ask only for the problem, the expected behavior as requirements with acceptance criteria, and the capability changes, if any. A fix shall need no `plan.md`, and no command or skill shall ask for one.
- **R3** (FR-SPEC-20) The specify skill shall write the fix's tasks in the same step as its spec, in a `tasks.md` in the form a feature's has, each with a check and the acceptance criteria it serves. No plan section is needed to do a task: its own text and the spec shall be enough.
- **R4** (FR-SPEC-20) When the specify skill starts on new work, it shall propose a fix when the work corrects or adjusts one behavior, needs no choice between real alternatives and no new dependency, and fits in at most three tasks; otherwise it shall propose a feature. It shall say why, and the person's choice shall win.

**Approving and building it**

- **R5** (FR-SPEC-21) When the person runs the implement skill on a `draft` fix, that shall be their approval of its spec and tasks together: the skill shall record the approval in the changelog and set the status to `in-progress`. Verifying the fix shall stay a step the person starts.
- **R6** (FR-SPEC-21) If a fix has an open clarification marker, no task, or a task with no check, then the implement skill shall name what is missing and start nothing.
- **R7** (FR-SPEC-21) Claiming a fix's tasks and ticking them shall work as for a feature: `jsdd done` ticks a task only when the session holds its claim and its check passes.
- **R8** (FR-SPEC-21) When the plan skill is run on a fix, it shall stop, say that a fix has no plan, and name the implement skill.
- **R9** (FR-SPEC-08) Where a feature records Deviations in `plan.md`, a fix shall record them in its `tasks.md`, and `jsdd freeze --accept Tn` shall read them there.
- **R10** (FR-SPEC-12) `jsdd next` shall name the implement skill for a fix that is `draft` with no open markers or is `in-progress` with tasks left, the specify skill for a `draft` with open markers, and the verify skill once every task is ticked.

**Growing into a feature**

- **R11** (FR-SPEC-20) If a fix under way breaks one of the limits in R4, then the implement skill shall stop, say which, and ask the person whether to make it a feature. It shall go on as a fix only when they say so.
- **R12** (FR-SPEC-20) When a fix becomes a feature, it shall keep its ID, its text, and its ticked tasks, go back to `draft` with a changelog line that says why, and continue with the specify and plan skills like any feature.

**Verifying it**

- **R13** (FR-SPEC-22, FR-SPEC-15) When the verify skill runs on a fix, it shall check every acceptance criterion and record the evidence, and run the full suite. A fix shall not close, and its pull request shall not count as ready for review, without a clean, committed pass of the full suite on unchanged code, as for a feature.
- **R14** (FR-SPEC-22) While a fix changes no requirement row's behavior (it has no capability changes), the verify skill shall close it without a reviewer. While it does change one, the skill shall start the reviewer in a fresh context, on the acceptance criteria and the changed code only.
- **R15** (FR-SPEC-22) If verification of a fix finds a gap, then the skill shall report it and ask the person, as for a feature. An approved repair shall become a new task of the same fix, built with the implement skill, with no plan amendment.
- **R16** (FR-SPEC-22) If the repair of a gap has been built and the same gap comes back, then the skill shall offer to change the spec, make the fix a feature, or drop the gap, and not another repair.

**Traceability**

- **R17** (FR-SPEC-23) A fix shall cite at least one requirement row and tag its requirements with the rows, by the same rules as a feature. When no row describes the behavior, the specify skill shall add one.
- **R18** (FR-SPEC-23) A fix shall count in `jsdd coverage`, appear on the board with its type, status, and progress, merge its capability changes when it closes, and close the issues it lists through its pull request, all as a feature does.
- **R19** (FR-SPEC-23) The README, the workflow guide, and the glossary shall describe the light track and say when to use a fix, a feature, or a `[meta]` commit. The README shall no longer send small fixes outside the kit.

**Unattended runs**

- **R20** (FR-AUTO-08) While a run is in autopilot or autonomous mode, the queue shall skip a fix with a reason that says unattended runs do not take fixes yet and names the skill a person can run instead.

## Acceptance criteria

- **AC-1** Given a project with specs up to 006, when `jsdd new fix "Wrong hint"` runs, then it creates a valid `draft` spec 007 of type `fix` and prints its path; `jsdd new chore "x"` is refused with a message naming feature, fix, spike, and baseline; and the three older types still work (R1).
- **AC-2** Given a new fix, when its spec is read, then it has only the parts R2 lists, its tasks are in `tasks.md`, and the fix goes from `draft` to `done` with no `plan.md` in its folder and no command or skill asking for one (R2).
- **AC-3** Given a sentence describing a wrong message, when the specify skill runs, then it proposes a fix, says why, and writes the spec and its tasks in one go. Given work that needs a choice between two designs, it proposes a feature. Given a person who chooses the other type, it follows them (R3, R4).
- **AC-4** Given a `draft` fix with one checked task, when the person runs the implement skill, then the changelog records the approval, the status is `in-progress`, and the task is worked on, with no plan step between; when the last task is ticked, the skill names the verify skill and does not close the spec (R5).
- **AC-5** Given a `draft` fix with an open marker, one with no task, and one whose task has no check, when the implement skill runs on each, then it names what is missing and the status stays `draft` (R6).
- **AC-6** Given a fix with a task whose check fails, when `jsdd done` runs, then the task stays unticked; when the check passes and the session holds the claim, then it is ticked (R7).
- **AC-7** Given a fix, when the plan skill runs on it, then it changes nothing and names the implement skill (R8).
- **AC-8** Given a fix with frozen checks and a changed check, when `jsdd freeze --accept T1` runs, then it is refused until the fix's own Deviations name T1 (R9).
- **AC-9** Given a fix in each state R10 lists, when `jsdd next` and `jsdd next --json` run, then both name the skill R10 gives for it (R10).
- **AC-10** Given a fix under way that needs a fourth task or a choice between designs, when the implement skill reaches it, then it stops, says which limit was broken, and asks (R11).
- **AC-11** Given a fix with one ticked task, when it becomes a feature, then the ID, the text, and the tick are kept, the status is `draft`, the changelog says why, and the plan skill accepts it once the person has reviewed it (R12).
- **AC-12** Given a fix with every task ticked, when the full suite fails, has not run, or passed on older code, then the spec cannot close and `jsdd pr <ID> --ready` exits non-zero with the reason; after a clean, committed pass, it closes and `--ready` exits 0 (R13).
- **AC-13** Given a fix with no capability changes, when it is verified, then no reviewer starts. Given one that modifies a row, then one reviewer pass runs in a fresh context (R14).
- **AC-14** Given a gap the person approved to repair, when the implement skill runs, then the fix has one new task with a check that names the gap, no `plan.md` was written, and verification can run again; when the same gap comes back, then no second repair is offered (R15, R16).
- **AC-15** Given a fix for a behavior no row describes, when the specify skill has written it, then `docs/requirements.md` has a new row and the fix cites it (R17).
- **AC-16** Given a fix that cites a row and lists an issue, when it is open, then the board shows it as `fix` and `jsdd coverage` counts the row as with a spec; when it closes, then the row counts as done, its capability changes are merged, and its pull request text closes the issue (R18).
- **AC-17** Given the README, the workflow guide, and the glossary, when they are read, then they say what R19 lists (R19).
- **AC-18** Given a `draft` fix, when the queue is listed in autopilot and in autonomous mode, then the fix is skipped with the reason R20 gives, and the reason names no skill that does not exist (R20).

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SPEC-01 | modifies | R1 |
| FR-SPEC-08 | modifies | R9 |
| FR-SPEC-12 | modifies | R10 |
| FR-SPEC-15 | modifies | R13 |
| FR-SPEC-20 | adds | R1, R2, R3, R4, R11, R12 |
| FR-SPEC-21 | adds | R5, R6, R7, R8 |
| FR-SPEC-22 | adds | R13, R14, R15, R16 |
| FR-SPEC-23 | adds | R17, R18, R19 |
| FR-AUTO-08 | modifies | R20 |

## Open questions

- Q: When does a fix get a reviewer (ND-02)? A: Only when it changes a requirement row's behavior, not whenever it touches a Must row: most rows are Must, so most fixes would get one (R14). (owner, 2026-12-28)
- Q: How many times does a fix stop for the person? A: Once before code, by running the implement skill; verification stays a step of its own (R5). (owner, 2026-12-28)
- Q: Where do a fix's tasks live? A: In a `tasks.md`, like a feature's (R3). (owner, 2026-12-28)
- Q: Do unattended runs take fixes? A: Not in this spec; a follow-up spec adds them (Scope, R20). (owner, 2026-12-28)

Proposed while drafting, and confirmed by the owner's approval of the spec (2026-12-28):

- Q: What is the type called (ND-01)? A: `fix` only, as ND-01 suggests and FR-SPEC-20 already says. The plan records it as a decision.
- Q: What is the limit for a fix? A: One behavior, no choice between real alternatives, no new dependency, at most three tasks (R4). Three is an estimate, and the person can overrule it.
- Q: May a fix cite no requirement? A: No (R17). Work that touches no product behavior stays a `[meta]` commit.

## Changelog

- 2026-12-28 Created.
- 2026-12-28 Clarified with the owner: a reviewer only when behavior changes, one approval before code, tasks in `tasks.md`, unattended runs in a follow-up spec.
- 2026-12-28 Approved by the owner.
- 2026-12-28 Planned: plan.md and tasks.md (10 tasks), after two sdd-reviewer plan rounds, the second with no blocking finding; DEC-28 (settles ND-01), DEC-29 (settles ND-02), and DEC-30 recorded.
- 2026-12-28 Plan approved by the owner; implementing.
- 2026-12-28 Verification round 1 found gaps; fixes approved, see verify-report.md.
- 2026-12-28 Amendment A1 planned: G2 and G3 as T11 and T12, G1 and G4 as Deviations, after one sdd-reviewer plan round with no blocking finding.
- 2026-12-28 Amendment A1 approved by the owner; implementing.
- 2026-12-28 Verification round 2 found gaps; fixes approved, see verify-report.md.
- 2026-12-28 Amendment A2 planned: G1 and G2 as T13 and T14, G3 as a Deviation, after one sdd-reviewer plan round with no blocking finding.
- 2026-12-28 Amendment A2 approved by the owner, with the README's implement row added to T14; implementing.
- 2026-12-28 Verified and closed: round 3 converged, 18/18 criteria, full suite passed on 595a7cb.
