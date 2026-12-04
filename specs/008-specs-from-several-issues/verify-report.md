# 008 · Verify report: Specs from several issues

**Round:** 2 · **Date:** 2026-12-04 · **Git range:** origin/main..HEAD (the `[008]` commits, after rebasing onto v0.11.0)
**Outcome:** converged
**Decision:** none needed
**Planned as:** A1 in plan.md

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | `skills/specify/SKILL.md` step 2a (now "Draft from issues"): one or more references in any mix of forms, each read the same way as data, one tagged paraphrase approved once at `ticket.paraphrase`, `tickets` for full and bare reference in `refs` for partial, one `tickets_read` time. `bash .github/scripts/check-skills.sh` passes. | none (the AC still calls the step by its old name "Draft from an issue") |
| AC-2 | pass | Step 2a: names the reference and the reason, asks to paste, leave it out, or stop; "Never leave a reference out without asking". | none |
| AC-3 | pass | Scenario 14 step "jsdd pr adds a Refs line per issue reference in refs, once each, after the Closes lines" (stricter than the AC: a comma inside an entry, a duplicate `#9`). | none |
| AC-4 | pass | Scenario 14 step "no Refs line while ticketing is off". | none |
| AC-5 | pass | tasks.md T4: run on JoDi-SDD/JoDi-SDD#51, the URL of #52, and pull request #60; #60 asked about, not dropped; one tagged paraphrase approved once; both issues in `tickets`, one `tickets_read`. | none: round 1's G1 (no partly covered issue was run) is recorded as Deviation A1/G1, chosen by JoDi27. |

Full suite: `jsdd suite 008` passed (15 scenarios, 67 s, commit fa6304f). Also: shellcheck, `check-skills.sh`, `sync-agents.sh --check`, and `smoke.sh` pass.

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `skills/specify/SKILL.md` step 2a; `bin/jsdd` GATES `ticket.paraphrase` description now plural | none |
| R2 | delivered | `skills/specify/SKILL.md` step 2a, frontmatter bullet; `refs` half per Deviation A1/G1 | none |
| R3 | delivered | `skills/specify/SKILL.md` step 2a, bad-reference bullet | none |
| R4 | delivered | `skills/specify/SKILL.md` step 2a, `tickets_read` bullet | none |
| R5 | delivered | `bin/jsdd` `cmd_pr`: only while ticketing is on, the `spec_facts` regex, skips entries in `tickets`, once each, listed order, one blank line before the block | none |

## Unrequested behavior

- `cmd_pr` falls back to splitting an unquoted `refs` value on commas, so a scalar `refs: "#9"` also gives a `Refs` line. The plan's Design records the fallback. Harmless; no action proposed.

## Plan drift

- T3 also edited `specs/README.md`, the kit's own copy of the workflow guide, identically to `starters/specs/README.md`. Its manual check covers it. Harmless; no action proposed.

## Tickets

The spec lists no tickets.

## Proposed actions

Round 2: none. No code changed since round 1; the only gap was settled by amendment A1.

Round 1:

- **G1** AC-5 never ran a partly covered issue (R2, the `refs` half). Options: (a) re-run T4's manual check: specify on two issues in a throwaway project, one judged only partly covered, and confirm `refs` gets its bare reference and `jsdd pr` prints its `Refs` line → AC-5 (R2); (b) record a Deviation that AC-5 covered full delivery only, relying on AC-1 (the skill text) and AC-3 (the `Refs` rule) for the `refs` half. Chosen: b (JoDi27)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-04 | gaps found | approved (JoDi27, 2026-12-04) |
| 2 | 2026-12-04 | converged | none needed |
