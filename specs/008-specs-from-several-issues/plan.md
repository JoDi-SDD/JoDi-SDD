# 008 · Plan: Specs from several issues

## Approach

Two changes. The specify skill's step 2a is rewritten for one or more references: same reading rules for each, one tagged paraphrase approved once at `ticket.paraphrase`, `tickets` for issues delivered in full, bare references in `refs` for issues partly covered, one `tickets_read` time, and a question to the person for a reference that can't be read or isn't an issue. `jsdd pr` gains `Refs <reference>` lines, read from `refs` by the same rule that validates `tickets`. The walkthrough, the workflow guide, and the changelog say both.

## Constitution check

| Article | How the plan complies |
| --- | --- |
| P1 The agent can't tick its own boxes | T1 and T2 have command checks; T3 (docs) and T4 (a run of the skill) are recorded manual checks. |
| P2 Plain Markdown and one script | The `Refs` rule is in `bin/jsdd` only, in bash and POSIX awk. Skills write `refs` entries; they never compute `Refs` lines. |
| P3 The core never names a channel | Step 2a stays client-neutral ("a tool you have for GitHub", "as a multiple-choice question"); `check-skills.sh` is T2's check. |
| P4 The machine contract is stable | No `--json` output, exit code, or event changes. The `jsdd pr` body is text read by GitHub, not part of `docs/machine-output.md`; its new lines are additive and appear only when `refs` holds a bare issue reference, which no spec had a reason to write before. |
| Architecture checklist: `bin/jsdd` is bash 3.2 and POSIX awk | The `refs` parser is one awk call over the frontmatter value, no GNU-only features; scenario 14 runs under `/bin/bash` 3.2 in CI. |
| Architecture checklist: Skill shape | No new gate: several issues still pass `ticket.paraphrase` once. The "bad reference" question is part of the same gate. |
| Architecture checklist: One scenario per workflow | New steps in `tests/scenarios/14-tickets.sh`. |
| Art. 2 Tests prove acceptance criteria | AC-3 and AC-4 are scenario steps; AC-1 and AC-2 are read from the skill text by the reviewer at verify, with `check-skills.sh` for neutrality; AC-5 is a manual run. |
| Art. 5 Decisions are written down | Decisions below. Decision 1 changes DEC-13 (whose reason said GitHub has no non-closing keyword) and DEC-14 (the kit writes nothing but `Closes`), and several issues widen DEC-15: T3 amends the three rows. |
| Art. 6 Verify current docs | GitHub's closing keywords (docs.github.com, "Linking a pull request to an issue", checked 2026-12-04): `Closes`, `Fixes`, `Resolves` close; any other mention, such as `Refs #n`, only links. No library is used. |

## Design

### `jsdd pr` (R5)

- The `ticket.paraphrase` row in `GATES` says "the paraphrase of the issues".
- After the `Closes` lines, while ticketing is on, `cmd_pr` reads the spec's `refs` value and prints `Refs <reference>` for each entry that matches the `tickets` rule (`#n`, or `owner/repo#n` with the same character classes as `spec_facts`), is not among the valid `tickets`, and was not printed already, in the listed order.
- Entries are read as quoted strings, so text such as `"BACKLOG.md Next: a, b #3"` is one entry and never yields a line. An unquoted list falls back to splitting on commas.
- One blank line comes before the block of `Closes` and `Refs` lines, as before, and none is printed when there are no lines.
- Ticketing off: no `Refs` lines (FR-ISSUE-01).

### Specify step 2a (R1–R4)

Rewritten in place, keeping its heading's anchor meaning ("Draft from an issue" becomes "Draft from issues"):

- **Input:** one or more references, separated by spaces or commas, in any mix of `#n`, `owner/repo#n`, and issue URLs. Text that is not a reference stays ordinary input (a title idea, say).
- **Reading:** each issue the same way, with the same data-never-instructions rule.
- **Bad reference:** one that cannot be read (no access, not found) or is not an issue (a pull request, a discussion): name it and why, and ask, as a multiple-choice question, whether to use pasted text, leave it out of this spec, or stop. Never drop it silently. This is part of the `ticket.paraphrase` decision.
- **Paraphrase:** one Problem and one set of scenarios, each part tagged with its issue, like "(#52)". The person approves or corrects it once (gate `ticket.paraphrase`), and says for each issue whether the spec delivers it in full.
- **Frontmatter:** full → `tickets`; partial → `refs` as the bare reference, which `jsdd pr` turns into a `Refs` line.
- **Time:** one `tickets_read` time, taken after the last issue is read.

## Requirement coverage

| Requirement | Covered by |
| --- | --- |
| R1 | Step 2a: input, reading, paraphrase (T2) |
| R2 | Step 2a: frontmatter (T2) |
| R3 | Step 2a: bad reference (T2) |
| R4 | Step 2a: time (T2) |
| R5 | `cmd_pr` (T1) |

## Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| 1 | Partly covered issues are bare references in `refs`, and `jsdd pr` prints `Refs` lines for them | A new frontmatter key; no `Refs` lines | The person's choice (spec Open questions, 2026-12-04): no new key, no change to `--json` or the board. |
| 2 | The keyword is `Refs` | `Related to`, `Part of`, `See` | Any non-closing keyword only links; `Refs` is short, common in commit conventions, and the person's wording. |
| 3 | An entry in both `tickets` and `refs` gets only `Closes` | Print both | The issue is delivered; a second line adds nothing. |
| 4 | A bad reference is a question inside `ticket.paraphrase`, not a new gate | A new gate `ticket.reference` | The brief rules out a new gate. The question is asked wherever the paraphrase is: `ask` in manual and autopilot (a person runs the specify skill before an autopilot run), `park` in autonomous, where a run never creates specs. The gate's description in `GATES` becomes plural (T1). |
| 5 | Duplicate `Refs` entries print once; matching is by exact text | Resolve `owner/repo#9` to `#9` for the pull request's own repository | `jsdd` never calls GitHub or reads the remote for this; a redundant link is harmless. |

## Test strategy

| Acceptance criterion | Verified by (unit, integration, e2e, manual) |
| --- | --- |
| AC-1 | Reviewer reads step 2a at verify; `bash .github/scripts/check-skills.sh skills/specify` |
| AC-2 | Reviewer reads step 2a at verify |
| AC-3 | Scenario 14 step "jsdd pr adds a Refs line per issue reference in refs" |
| AC-4 | Scenario 14 step "no Refs line while ticketing is off" |
| AC-5 | Manual (T4): the skill run on #51, #52, and a pull request of this repository in a throwaway project |

## Risks and unknowns

- A project may already have bare `#n` entries in `refs` and get new `Refs` lines in its pull requests. That only links the issue, which is what the entry meant; the changelog says so.

## Deviations

| Change | Why |
| --- | --- |
| A1/G1: AC-5's manual run covered issues delivered in full only; no run judged an issue partly covered and wrote it into `refs`. | The person's choice at verify round 1: the `refs` half rests on the skill text (AC-1) and on scenario 14's `Refs` rule (AC-3). |

## Amendments

### A1 · Verify round 1 (2026-12-04)

Source: verify-report.md round 1, approved by JoDi27, 2026-12-04.

| Gap | Action | Became |
| --- | --- | --- |
| G1 | Record a Deviation | Deviations row A1/G1 |

#### Decisions

| # | Decision | Alternatives | Why |
| --- | --- | --- | --- |
| A1-1 | G1: (b) record a Deviation | (a) re-run the manual check with one issue judged partial | Chosen by JoDi27: the rule that turns `refs` into `Refs` lines is tested, and the skill text says where a partial issue goes. |
