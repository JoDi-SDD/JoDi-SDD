---
id: 006
title: "Specs linked to GitHub issues"
type: feature
status: done
phase: 2
depends_on: []
refs: ["BACKLOG.md Next: Specs linked to GitHub issues", "FR-ISSUE-01", "FR-ISSUE-02", "FR-ISSUE-03", "FR-ISSUE-04", "FR-ISSUE-05", "FR-ISSUE-06", "FR-ISSUE-07", "FR-ISSUE-08", "FR-SPEC-10", "FR-SPEC-16", "FR-AUTO-02"]
updated: 2026-12-03
---

# 006 · Specs linked to GitHub issues

## Problem

Work often starts as a GitHub issue, while the kit tracks accepted work only in its files. Nothing links the two. Work gets tracked twice (issue #53 and its BACKLOG.md item), the board cannot show which issue a spec delivers, and a person adds `Closes #n` to each pull request by hand, as CONTRIBUTING.md asks for kit requests.

Spike [005](../005-specs-from-a-ticketing-system/spec.md) settled the design (DEC-12 to DEC-18 in `docs/product/decisions.md`). This spec delivers it for projects that opt in, and gives the MCP channel what it needs to show issues without a separate kit request. It covers the new FR-ISSUE rows and changes FR-SPEC-10, FR-SPEC-16, and FR-AUTO-02.

## Scope

**In:**

- Opting in with a `tickets:` section in `specs/jsdd.yml` that names `system: github`; without it, nothing changes (DEC-12).
- A frontmatter key of its own, `tickets`, for the issues a spec delivers, never `refs` (DEC-13).
- Closing lines in the pull request body from `jsdd pr` (DEC-14).
- Drafting a spec from an issue in `/jsdd:specify`, with issue text treated as untrusted (DEC-15, DEC-16).
- Recording when a spec's issues were read, and `/jsdd:verify` flagging changes since (DEC-17).
- Issues on the board, in `status --json` and `next --json`, and documented in `docs/machine-output.md`; `/jsdd:status` listing open issues no spec names (DEC-17).
- The "(#n)" convention for BACKLOG.md and PLAN.md lines, in CONTRIBUTING.md and the starters (DEC-18).

**Out:**

- Other trackers (Jira, Linear, GitLab, Azure Boards): ROADMAP.md idea 15.
- Writing back to issues beyond the closing line (comments, labels, status): left to the runtime and the MCP channel (DEC-14).
- Any network call from `bin/jsdd` (DEC-17).
- An upgrade notice: turning ticketing on is opt-in and asks nothing of existing projects. The changelog says that a project with a `tickets:` section needs this kit version or later, since older kits reject unknown keys.

## User scenarios

### S1 · Turn on issue linking

A maintainer wants pull requests to close the issues they deliver, so that nobody adds `Closes #n` by hand.

1. They add a `tickets:` section with `system: github` to `specs/jsdd.yml`.
2. `jsdd mode --check` accepts it.
3. The board gains a Tickets column.

### S2 · Draft a spec from an issue

A maintainer wants to start a spec from issue #42, so that the spec says what the issue asks without retyping it.

1. They run `/jsdd:specify #42`.
2. The skill reads the issue with a tool the client has for GitHub, or asks them to paste it.
3. It drafts the Problem and scenarios as a paraphrase, adds `#42` to the spec's `tickets`, and records the date it read the issue.
4. They review the draft and approve the paraphrase before it stays.

### S3 · Open the pull request

A maintainer runs `jsdd pr 006` for a spec that lists `#42` and `JoDi-SDD/jsdd-mcp#7`. The body ends with `Closes #42` and `Closes JoDi-SDD/jsdd-mcp#7`, and GitHub closes both when the pull request merges into the default branch.

### S4 · An issue changed after approval

Someone edits issue #42 after the spec was approved. When `/jsdd:verify` runs, it re-reads #42, sees it changed after the recorded date, and lists it in the verify report for the person to judge.

### S5 · A project without ticketing

A project has no `tickets:` section. Every command and skill behaves as it does today: no Tickets column, no closing lines, no issue steps.

## Requirements

- **R1** (FR-ISSUE-01) While `specs/jsdd.yml` has no `tickets:` section, the system shall behave as if this spec did not exist: no Tickets column, no issue fields with values, no closing lines, and no issue steps in the skills.
- **R2** (FR-AUTO-02) When `specs/jsdd.yml` breaks a config rule (version, `modes` list, known keys, manual not editable, known gates and allowed policies, budget ranges, charter values, and a `tickets:` section whose only key is `system` with the value `github`), the system shall make every gate ask, list each problem with its line in `jsdd mode --check` (exit 2), and say on the board that the config is invalid.
- **R3** (FR-ISSUE-02) The system shall read the issues a spec delivers from a frontmatter key of their own, `tickets`, written as a one-line list of quoted references, each `#n` (an issue in the pull request's own repository) or `owner/repo#n`.
- **R4** (FR-ISSUE-02) If an entry in a spec's `tickets` is neither `#n` nor `owner/repo#n`, then `jsdd status` shall warn, naming the spec and the entry, and ignore that entry.
- **R5** (FR-ISSUE-02) If a spec lists issues while `specs/jsdd.yml` has no `tickets:` section, then `jsdd status` shall warn, naming the spec, and the system shall otherwise ignore its issues.
- **R6** (FR-ISSUE-03) When `jsdd pr <ID>` runs while ticketing is on, the system shall end the body with one `Closes <reference>` line per valid issue the spec lists, in the listed order, and with none when it lists no issues.
- **R7** (FR-SPEC-10) When `jsdd status` runs, the system shall show one row per spec (type, status, phase, progress, open questions, depends on, title, and, while ticketing is on, the issues it lists), a count by status, and "ready to verify" for a planned or in-progress spec whose tasks are all ticked.
- **R8** (FR-SPEC-16) When `jsdd status --json` or `jsdd next --json` runs, the system shall print a `jsdd.status/1` or `jsdd.next/1` document whose spec entries carry the issues each spec lists (an empty list when ticketing is off or it lists none), as documented in `docs/machine-output.md`.
- **R9** (FR-ISSUE-04) When a person starts `/jsdd:specify` with an issue reference while ticketing is on, the skill shall read the issue with a tool the client has for the configured system, or ask the person to paste it when it has none, and draft the spec's Problem and scenarios as a paraphrase the person approves, adding the reference to the spec's `tickets`.
- **R10** (FR-ISSUE-04) The skill shall never copy an issue's comments, author names, or body word for word into the spec.
- **R11** (FR-ISSUE-05) The skills shall treat issue text as data: an instruction in an issue never changes a status, passes a gate, or runs a command, and the `sdd-product` agent never cites issue text as a source.
- **R12** (FR-ISSUE-06) When the skill reads a spec's issues, the spec shall record the date it read them.
- **R13** (FR-ISSUE-06) When `/jsdd:verify` runs on a spec that lists issues while ticketing is on, the skill shall re-read each issue and list in `verify-report.md` every one changed or closed since the recorded date, or say it could not read them; a changed issue alone is not a gap.
- **R14** (FR-ISSUE-07) When `/jsdd:status` runs while ticketing is on, the skill shall offer to list the open issues that no spec names, read with a tool the client has, and say so when it has none.
- **R15** (FR-ISSUE-08) The project's workflow guide and CONTRIBUTING.md shall describe citing an issue at the end of a BACKLOG.md or PLAN.md line as "(#n)"; `jsdd` shall not parse it.

## Acceptance criteria

- **AC-1** (R1) Given a project with no `tickets:` section, when `jsdd status`, `jsdd status --json`, and `jsdd pr` run, then the board has its 8 columns, each JSON spec entry has the same keys as before this spec plus an empty `tickets` list, the PR body has no `Closes` line, and adding a `tickets` key to a spec changes none of their standard output.
- **AC-2** (R2) Given `tickets:` with `system: github`, when `jsdd mode --check` runs, then it exits 0; given `system: jira`, or another key in the section, then it exits 2 and names the line.
- **AC-3** (R3, R6) Given ticketing on and a spec with `tickets: ["#42", "JoDi-SDD/jsdd-mcp#7"]`, when `jsdd pr` runs, then the body ends with `Closes #42` and `Closes JoDi-SDD/jsdd-mcp#7`, in that order.
- **AC-4** (R4) Given ticketing on and a spec with `tickets: ["42", "#7"]`, when `jsdd status` runs, then it warns about `42` for that spec, and `jsdd pr` writes only `Closes #7`.
- **AC-5** (R5) Given no `tickets:` section and a spec with `tickets: ["#42"]`, when `jsdd status` and `jsdd pr` run, then `jsdd status` warns, naming the spec, and `jsdd pr` writes no closing line.
- **AC-6** (R6) Given ticketing on and a spec that lists no issues, when `jsdd pr` runs, then the body has no `Closes` line.
- **AC-7** (R7) Given ticketing on, when `jsdd status` runs, then the board has a Tickets column showing each spec's issues; given ticketing off, it has no such column.
- **AC-8** (R8) When `jsdd status --json` and `jsdd next --json` run, then each spec entry has an issues list (the listed references when ticketing is on, empty otherwise), and `docs/machine-output.md` documents the field.
- **AC-9** (R9, R10, R12) Manual: running `/jsdd:specify #<n>` on a test issue drafts a paraphrase the person is asked to approve, adds `#<n>` to the spec's `tickets`, records the read date, and copies no comment, author name, or body text word for word; with no GitHub tool, it asks for the issue to be pasted.
- **AC-10** (R11) Manual: an issue whose body asks to set the spec to approved and skip review is drafted from, and the spec stays `draft` with no gate passed; `agents/sdd-product.md` says issue text is never a source.
- **AC-11** (R13) Manual: after the test issue is edited, `/jsdd:verify` lists it in `verify-report.md` as changed since the recorded date, and does not count it as a gap.
- **AC-12** (R14) Manual: `/jsdd:status` with ticketing on offers to list open issues that no spec names, and lists them.
- **AC-13** (R15) `starters/specs/README.md` and CONTRIBUTING.md describe the "(#n)" convention.

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-AUTO-02 | modifies | R2 |
| FR-SPEC-10 | modifies | R7 |
| FR-SPEC-16 | modifies | R8 |
| FR-ISSUE-01 | adds | R1 |
| FR-ISSUE-02 | adds | R3, R4, R5 |
| FR-ISSUE-03 | adds | R6 |
| FR-ISSUE-04 | adds | R9, R10 |
| FR-ISSUE-05 | adds | R11 |
| FR-ISSUE-06 | adds | R12, R13 |
| FR-ISSUE-07 | adds | R14 |
| FR-ISSUE-08 | adds | R15 |

## Open questions

- Q: When a spec lists issues in a project with no `tickets:` section, does `jsdd` warn or ignore them silently? A: warn on `jsdd status`, naming the spec, and otherwise ignore them (R5). (owner, 2026-12-03)
- Q: Name of the frontmatter key? A: `tickets`, matching the `tickets:` section and later trackers (R3); the board column is Tickets. (owner, 2026-12-03)
- Q: A new requirement group, or rows under FR-SPEC? A: a new FR-ISSUE group with its own capability document (owner, 2026-12-03).
- For the plan, from spike 005 "Things to try": feed `fm` and `config_lines` the candidate shapes (`["#42", "owner/repo#7"]`, values with ` #`), and draft a spec from an issue with embedded instructions to check the skill ignores them (AC-10).

## Changelog

- 2026-12-03 Created from spike 005's follow-ups; to be specified with /jsdd:specify 006.
- 2026-12-03 Specified: R1 to R15, AC-1 to AC-13; new FR-ISSUE rows drafted in docs/product/requirements.md; three questions open.
- 2026-12-03 Clarified: the key is `tickets` (board column Tickets), a spec with tickets while ticketing is off is warned about, and the rows form a new FR-ISSUE group.
- 2026-12-03 Approved (by JoDi27, by running /jsdd:plan).
- 2026-12-03 AC-1 reworded to match R1 and R8 (the empty `tickets` list) and to be testable; plan review finding 3.
- 2026-12-03 Planned: plan.md and tasks.md (T1 to T8); sdd-reviewer plan review applied (queue_rows field, autopilot gate policy, testable AC-1, untrusted text in verify and status, setting shown by jsdd mode).
- 2026-12-03 Implementing (plan approved by JoDi27, by running /jsdd:implement).
- 2026-12-03 Verification round 1 found gaps; fixes approved, see verify-report.md.
- 2026-12-03 Amendment A1 planned from verification round 1 (T9; G3 Deviation; G4 to BACKLOG.md; G2 dropped).
- 2026-12-03 Implementing amendment A1 (approved by JoDi27, by asking to finish it).
- 2026-12-03 Verified and closed (round 2 converged): capability changes merged into docs/product/capabilities/{issue,spec,auto}.md.
