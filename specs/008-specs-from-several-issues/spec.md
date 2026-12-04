---
id: 008
title: "Specs from several issues"
type: feature
status: done
phase: 2
depends_on: []
refs: ["FR-ISSUE-03", "FR-ISSUE-04", "FR-ISSUE-06"]
updated: 2026-12-04
---

# 008 · Specs from several issues

## Problem

One slice of work often answers several issues at once. Spec 007 was drafted from three kit requests (#51, #52, #53) in one go, and the rest of the kit already handles that: `tickets` is a list, the board shows every issue, `jsdd pr` writes one `Closes` line each, and the verify skill re-reads every listed issue. Only the specify skill's "Draft from an issue" step still describes a single reference, so drafting from several was improvised: one paraphrase, approved once, with one read time. This spec makes that the documented behavior.

It also closes a gap for issues a spec only partly covers. The skill puts them in `refs` as text, which the pull request body shows only inside its one-line summary of `refs`, mixed with requirement IDs. With this spec, `jsdd pr` adds an explicit, non-closing `Refs` line for each.

It changes FR-ISSUE-03, FR-ISSUE-04, and FR-ISSUE-06.

## Scope

**In:**

- Starting the specify skill with one or more issue references, in any mix of `#n`, `owner/repo#n`, and issue URLs.
- One paraphrase for all the issues, each part tagged with its issue, approved at the existing `ticket.paraphrase` gate.
- Which issues go in `tickets` (delivered in full) and which in `refs` (partly covered), and one `tickets_read` time for all.
- What the skill does when a reference cannot be read or is not an issue.
- A `Refs <reference>` line in the `jsdd pr` body for each issue reference in `refs`.

**Out:**

- Re-reading partly covered issues at verification: the verify skill keeps re-reading only `tickets`, the issues the spec promised to deliver. Not needed now.
- Showing partly covered issues on the board or in `--json`: they stay in `refs`, which neither shows. Not needed now.
- A new gate: the paraphrase of several issues is still one decision.

## User scenarios

### S1 · Draft one spec from three issues

A maintainer wants to start one spec from issues #51, #52, and #53, so that the spec covers all three without three drafts.

1. They start the specify skill with `#51 #52 #53`.
2. The skill reads each issue and drafts one Problem and one set of scenarios, tagging each part with the issue it comes from.
3. They approve the paraphrase once, or correct it.
4. The spec lists all three in `tickets` and has one `tickets_read` time.

### S2 · One issue only partly covered

The maintainer starts the skill with `#51 owner/repo#9`, and the paraphrase shows the spec delivers only part of `owner/repo#9`. The spec lists `#51` in `tickets` and `owner/repo#9` in `refs`. The pull request body says `Closes #51` and `Refs owner/repo#9`, so the issue links to the work but stays open.

### S3 · A reference that cannot be read

One of the references is a pull request, or an issue the skill cannot read. The skill tells the maintainer which one and why, and asks whether to paste its text, leave it out, or stop. It never leaves it out on its own.

## Requirements

- **R1** (FR-ISSUE-04) When a person starts the specify skill with one or more issue references while ticketing is on, in any mix of `#n`, `owner/repo#n`, and issue URLs, the skill shall read each issue the same way, as data, and draft one paraphrase covering them all, each part tagged with the issue it comes from, which the person approves or corrects once at the `ticket.paraphrase` gate.
- **R2** (FR-ISSUE-04) When the skill drafts from issues, it shall list every issue the spec delivers in full in `tickets`, and write every issue it only partly covers into `refs` as its reference alone (`#n` or `owner/repo#n`).
- **R3** (FR-ISSUE-04) If a reference cannot be read, or is not an issue, then the skill shall name it and the reason to the person and ask whether to use pasted text, leave it out, or stop, and shall never leave it out without asking.
- **R4** (FR-ISSUE-06) When the skill reads a spec's issues, the spec shall record one time, in UTC, for all of them.
- **R5** (FR-ISSUE-03) When `jsdd pr <ID>` runs while ticketing is on, the system shall end the body with one `Closes <reference>` line per valid issue in `tickets`, then one `Refs <reference>` line, once each, per entry of `refs` that is exactly `#n` or `owner/repo#n` and is not in `tickets`, each in the listed order.

## Acceptance criteria

- **AC-1** (R1, R2, R4) The specify skill's step "Draft from an issue" says the input may be one or more references in any mix of the three forms, that each issue is read the same way as data, that one paraphrase covers them all with each part tagged by its issue and is approved once at `ticket.paraphrase`, that fully delivered issues go in `tickets` and partly covered ones in `refs` as the bare reference, and that one `tickets_read` time covers them all; `check-skills.sh` passes.
- **AC-2** (R3) The same step says what to do with a reference that cannot be read or is not an issue: name it and ask the person to paste it, leave it out, or stop; never drop it silently.
- **AC-3** (R5) Given ticketing on and a spec with `tickets: ["#42", "o/r#7"]` and `refs: ["FR-ISSUE-03", "#9", "o/r#10", "#42", "BACKLOG.md item #3"]`, when `jsdd pr` runs, then the body ends with `Closes #42`, `Closes o/r#7`, `Refs #9`, `Refs o/r#10`, in that order, and has no `Refs` line for `#42` or the backlog text.
- **AC-4** (R5) Given ticketing off and a spec with `refs: ["#9"]`, when `jsdd pr` runs, then the body has no `Refs` line.
- **AC-5** (R1, R2, R3, R4) Manual: starting the specify skill with three references, one of them a pull request, drafts one tagged paraphrase approved once, asks about the pull request rather than dropping it, and writes `tickets`, `refs`, and one `tickets_read` time as the step says.

## Capability changes

| Row | Change | Requirements |
| --- | --- | --- |
| FR-ISSUE-03 | modifies | R5 |
| FR-ISSUE-04 | modifies | R1, R2, R3 |
| FR-ISSUE-06 | modifies | R4 |

## Open questions

- Q: Should `jsdd pr` print a non-closing `Refs #n` line for issues the spec only partly covers? A: Yes, from bare issue references in `refs`; no new frontmatter key (JoDi27, 2026-12-04).

## Changelog

- 2026-12-04 Created.
- 2026-12-04 Approved (by the task brief from the session that started this one; the Refs choice by JoDi27), via /jsdd:plan.
- 2026-12-04 Plan review: R5 says each `Refs` line is printed once; the Problem says the body already shows `refs` in its summary line.
- 2026-12-04 Planned: 4 tasks; reviewer findings 1-6 applied (DEC rows amended in T3, T4 references fully qualified).
- 2026-12-04 Implementing.
- 2026-12-04 Verification round 1 found gaps; fixes approved, see verify-report.md.
- 2026-12-04 Amendment A1: G1 recorded as a Deviation, no tasks; back to verify.
- 2026-12-04 Verified (round 2, converged) and closed; FR-ISSUE-03, FR-ISSUE-04, FR-ISSUE-06 merged into docs/product/capabilities/issue.md.
