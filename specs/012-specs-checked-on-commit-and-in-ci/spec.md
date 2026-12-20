---
id: 012
title: "Specs checked on commit and in CI"
type: feature
status: done
phase: 1
depends_on: []
refs: ["FR-SPEC-33"]
updated: 2026-12-20
---

# 012 · Specs checked on commit and in CI

## Problem

Since spec 011, a spec with invalid frontmatter cannot move forward: the plan and implement skills, `jsdd claim`, `jsdd pr`, and `jsdd auto run` refuse it, and the post-edit hook reports it when an agent writes the file. Every one of those runs inside an agent session or a `jsdd` command. A person who edits `spec.md` in an editor and commits passes none of them, and so does a client that does not run the kit's hooks. The broken spec reaches the repository, and the next person to pick it up is the one who is stopped.

This spec closes that gap in two places that need no agent: an optional git hook that checks the specs in a commit, and a CI example that checks every spec. It is the next slice of PLAN.md Phase 1 "An enforced spec schema", and it adds FR-SPEC-33. The rules stay where spec 011 put them (DEC-23): the hook and the CI job only call the kit's check.

## Scope

**In:**

- An option of `jsdd init` that installs, in this clone, a git hook running the check on each commit. Off unless asked for.
- The check the hook runs: the frontmatter of each spec the commit adds or changes, in the version being committed.
- The same check as a command, so an existing hook or a hook manager can call it.
- Refusing to install over a hook the kit did not write, with the line to add by hand.
- Letting a commit through, with a warning, when `jsdd` cannot be run.
- The init skill asking whether to install the hook.
- A CI example in the kit's documentation: one GitHub Actions job, and the plain steps for any other CI. It checks every spec.
- The workflow guide describing the hook: how to install it, what it checks, and that it is per clone.

**Out:**

- Checking every spec on a commit, or the specs a commit did not change. A spec made invalid by another spec's deletion or renumbering is caught by the CI example, which checks them all (decided by the owner, 2026-12-20).
- Editing a hook file or a hook manager's configuration the kit did not write. The kit prints the line to add (decided by the owner, 2026-12-20).
- Sharing the hook with a team by committing it. Git hooks belong to a clone, so each person installs it; the CI example is what holds for everyone.
- Writing a CI workflow file into the project from `jsdd init`. The documentation carries the example to copy (decided by the owner, 2026-12-20).
- A `jsdd` option that removes the hook. The workflow guide names the file to delete by hand; an option goes to BACKLOG.md "Next" if it is asked for (decided by the owner, 2026-12-20).
- A git hook for the commit-message rule: ROADMAP idea 10. The plan should leave room for it to be installed the same way.
- Checks on a spec's body (FR-SPEC-34 to FR-SPEC-36) and provenance keys (FR-SPEC-37): later specs under the same PLAN.md item. The hook and the CI example pick them up when `jsdd validate` gains them.
- Blocking a commit made with git's own option to skip hooks. That option is the person's way past the hook, as for any git hook.

## User scenarios

### S1 · Turn the commit check on

A developer who edits specs by hand wants a bad spec stopped before it is committed.

1. They run `jsdd init` with the option for the commit check (or say yes when the init skill asks).
2. The kit installs its git hook in this clone and says so.
3. Running it again changes nothing, or brings the hook up to date after a kit upgrade.

### S2 · A hand edit with a mistake

The developer mistypes a status in `spec.md` and commits.

1. The hook checks the spec as it is being committed.
2. The commit is stopped, and the problem is listed as `jsdd validate` lists it: the file, the key, the bad value, and what is allowed.
3. They fix the file, stage it, and commit again; the commit goes through.

### S3 · A commit that touches no spec

The developer commits code only.

1. The hook checks nothing and prints nothing, even while some other spec in the repository is invalid.

### S4 · The clone already has a hook

A project keeps its own commit hook, or a hook manager owns the hooks.

1. The developer runs `jsdd init` with the option.
2. The kit changes nothing and says why, and prints the one command to add to the existing hook or the hook manager.
3. They add it; from then on that hook runs the same check.

### S5 · The kit is out of reach at commit time

A teammate commits from a terminal or an editor where `jsdd` cannot be found.

1. The hook lets the commit through.
2. It warns that the specs were not checked, and says how to make `jsdd` reachable.

### S6 · CI checks every spec

A maintainer wants every pull request checked, whoever wrote it and with whatever tool.

1. They copy the CI example from the kit's documentation into their pipeline.
2. A pull request with an invalid spec fails the job, and the job's output lists the problems.
3. A spec that another spec's deletion made invalid fails it too, since the job checks every spec.

## Requirements

- **R1** (FR-SPEC-33) When `jsdd init` is run with the option for the commit check, the kit shall install in this clone a git hook that runs the commit check (R5) on each commit, and report it in init's output.
- **R2** (FR-SPEC-33) When `jsdd init` is run without that option, the kit shall install no git hook and change none.
- **R3** (FR-SPEC-33) When `jsdd init` is run with that option while the kit's own hook is already installed, the kit shall leave it as it is when it is current, and replace it with the current one otherwise, reporting which.
- **R4** (FR-SPEC-33) If `jsdd init` is run with that option while the clone has a hook for the same git event that the kit did not install, or while the clone's git hooks are kept outside git's default hooks folder, then the kit shall change nothing, exit non-zero, say why, and print the command to add to the existing hook or hook manager. If the project is not a git repository, it shall change nothing, exit non-zero, and say why.
- **R5** (FR-SPEC-33) The kit shall offer the commit check as a `jsdd` command: it checks, by the rules of `jsdd validate` (FR-SPEC-28), the frontmatter of each spec whose `spec.md` the commit in progress adds or changes, in the version being committed and not the version on disk.
- **R6** (FR-SPEC-33) If the commit check finds a problem, then it shall list every problem as `jsdd validate` does (the file, the key, the bad value, and the allowed values or form), exit non-zero, and so stop the commit.
- **R7** (FR-SPEC-33) When the commit in progress adds or changes no `spec.md`, the commit check shall print nothing in its text output and exit 0, whatever the state of the other specs and whether or not the project has any spec.
- **R8** (FR-SPEC-33) If `jsdd` cannot be run when the kit's hook fires, then the hook shall let the commit through and print a warning that the specs were not checked, with how to make `jsdd` reachable.
- **R9** (FR-SPEC-33) When `jsdd init` is run with that option and its dry-run option, the kit shall say what it would do about the hook (install, update, keep, or refuse) and change nothing.
- **R10** (FR-SPEC-33) When the init skill sets up a project, it shall ask the person whether to install the commit check, and pass the option to `jsdd init` only when they say yes. While the commit check is already installed and current, it shall not ask, and shall keep the option, which then writes nothing. If `jsdd init` would refuse to install it, then the skill shall show the reason and the command to add in place of asking, and leave the option out.
- **R11** (FR-SPEC-33) The kit's documentation shall carry a CI example that runs `jsdd validate` on every spec and fails the job when one is invalid: one ready GitHub Actions job, and the plain steps for any other CI system.
- **R12** (FR-SPEC-33) The workflow guide shall describe the commit check: how to install it, that it is per clone, which specs it checks, what happens when `jsdd` cannot be run, which file to delete to remove it, and where the CI example is.

## Acceptance criteria

- **AC-1** Given a clone with no hook for the event, when `jsdd init` runs with the option, then the kit's hook is installed and init's output says so; when it runs again, nothing changes and the output says the hook is kept. (R1, R3)
- **AC-2** Given a set-up project, when `jsdd init` runs without the option, then no git hook is added or changed. (R2)
- **AC-3** Given the kit's hook installed with content from an older version, when `jsdd init` runs with the option, then the hook is replaced by the current one and the output says it was updated. (R3)
- **AC-4** Given a clone with its own hook for the event, and another whose git hooks are kept outside the default folder, when `jsdd init` runs with the option in each, then nothing is changed, the exit is non-zero, and the output names the reason and the command to add; and given a project that is not a git repository, when `jsdd init` runs with the option, then nothing is changed, the exit is non-zero, and the output says why. (R4)
- **AC-5** Given the kit's hook installed and a staged `spec.md` with `status: banana`, when `git commit` runs, then no commit is made and the output names the file, the key `status`, the value `banana`, and the allowed statuses. (R1, R5, R6)
- **AC-6** Given a `spec.md` staged with `status: banana` and then fixed on disk without staging the fix, when `git commit` runs, then the commit is stopped; given a valid staged `spec.md` and an unstaged edit that sets `status: banana`, when `git commit` runs, then the commit is made. (R5)
- **AC-7** Given an invalid spec already in the repository, when a commit that adds or changes no `spec.md` is made, then it goes through and the hook prints nothing; when a commit changes only another, valid spec, then it goes through too. (R5, R7)
- **AC-8** Given the command of AC-4 added to a clone's own hook, when a commit stages a `spec.md` with `status: banana`, then that hook stops it with the same problems as AC-5. (R4, R5, R6)
- **AC-9** Given the kit's hook installed, when `git commit` runs where `jsdd` cannot be found, then the commit is made and the output warns that the specs were not checked and says how to make `jsdd` reachable. (R8)
- **AC-10** Given a clone with no hook, one with the kit's hook, and one with its own hook, when `jsdd init` runs with the option and the dry-run option in each, then it reports install, keep, and refuse in turn, and no file changes. (R9)
- **AC-11** Given the init skill, when its text is read, then it asks whether to install the commit check and passes the option to `jsdd init` only on a yes; when the check is already installed and current, it does not ask and keeps the option; and when `jsdd init` would refuse, it shows the reason and the command to add, does not ask, and leaves the option out. (R10)
- **AC-12** Given the kit's documentation, when the CI example is read, then it has a GitHub Actions job and the plain steps for another CI system, each getting the kit's core from a pinned release, checking its digest, and running `jsdd validate`; and when that `jsdd validate` step is run from a copy of the kit's core built locally, in a project with one invalid spec, then it exits non-zero and lists its problems, and exits 0 once it is fixed. (R11)
- **AC-13** Given the workflow guide, when its section on the commit check is read, then it says how to install it, that each clone installs its own, that only the specs in the commit are checked, that a commit goes through with a warning when `jsdd` cannot be run, which file to delete to remove the hook, and where the CI example is. (R12)

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-SPEC-33 | adds | R1, R2, R3, R4, R5, R6, R7, R8, R9, R10, R11, R12 |

## Open questions

- Q: How does a project turn the hook on? A: An option of `jsdd init`, off unless asked for; the init skill asks the person (decided by the owner, 2026-12-20).
- Q: What does installing do when the clone already has a hook for the event, or its hooks are managed by another tool? A: It refuses, changes nothing, and prints the command to add by hand (decided by the owner, 2026-12-20).
- Q: Which specs does the hook check, and on which commits? A: Only the specs in the commit; a commit that touches no spec is not checked (decided by the owner, 2026-12-20).
- Q: What happens to a commit when `jsdd` cannot be run? A: It goes through, with a warning (decided by the owner, 2026-12-20).
- Q: Is a spec checked as committed or as on disk? A: As committed: the staged version (decided by the owner, 2026-12-20).
- Q: What does the CI example cover? A: One GitHub Actions job plus the plain steps for any other CI; `jsdd init` writes no workflow file (decided by the owner, 2026-12-20).
- Q: Is removing the kit's hook part of this spec? A: No. The workflow guide names the file to delete by hand (decided by the owner, 2026-12-20).

## Changelog

- 2026-12-20 Created from PLAN.md Phase 1 "An enforced spec schema" (FR-SPEC-33). Clarified with the owner: opt-in by an option of `jsdd init`; refuse over a hook the kit did not write; only the specs in the commit, as committed; a warning when `jsdd` cannot be run; a GitHub Actions example plus plain steps. One marker left, on removal (R13).
- 2026-12-20 Clarified: removing the hook is by hand; R13 dropped, and R12 and AC-13 have the workflow guide name the file to delete.
- 2026-12-20 Approved (by Jose Carpinteiro, by running /jsdd:plan).
- 2026-12-20 Planning: R4 and AC-4 gain the project that is not a git repository (nothing changed, non-zero exit), a case the plan's design met.
- 2026-12-20 Planning (sdd-reviewer plan round 1): R7 says "in its text output" and covers a project with no spec; FR-SPEC-33 reworded in docs/product/requirements.md to the specs in each commit.
- 2026-12-20 Planned: plan.md and tasks.md (6 tasks), after one sdd-reviewer plan round; DEC-24 recorded.
- 2026-12-20 Implementing (plan approved by running /jsdd:implement).
- 2026-12-20 Verification round 1 found gaps; spec changes approved (G2, G3), see verify-report.md.
- 2026-12-20 Verify round 1/G2: AC-12 reworded: the example's `jsdd validate` step is run from a core built locally; its download and digest steps are read, not run, since no release has `jsdd validate` yet (BACKLOG.md "Next" has the one run of the whole job).
- 2026-12-20 Verify round 1/G3: R10 and AC-11 reworded to match the skill: no question while the commit check is installed and current, and the option is kept; on a refusal, the reason and the command in place of the question.
- 2026-12-20 Approved as revised (by Jose Carpinteiro, in the session, by running /jsdd:plan).
- 2026-12-20 Planned: amendment A1 in plan.md for verification round 1 (T7, T8, three Deviations, one BACKLOG.md item), after one sdd-reviewer plan round with no blocking finding.
- 2026-12-20 Implementing amendment A1 (approved by running /jsdd:implement).
- 2026-12-20 Done: verification round 2 converged (13 acceptance criteria pass, the full suite passes on 686673c); capability changes merged into docs/product/capabilities/spec.md.
