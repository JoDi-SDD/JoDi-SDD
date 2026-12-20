# 011 · Verify report: Spec frontmatter checked and enforced

**Round:** 4 · **Date:** 2026-12-20 · **Git range:** main..HEAD (`[011] T1` e3115ed to `[011] T15` 6c2ad47)
**Outcome:** converged
**Decision:** none needed
**Planned as:**

Full suite: `jsdd suite 011` passed on 6c2ad47, a clean checkout (19 scenarios, 508 s); `jsdd suite 011 --check` passes.

Earlier rounds: round 1's G1 to G5 are closed (amendment A1, T9 to T13), round 2's G1 is closed (A2, T14), and round 3's G1 is closed (A3, T15): `jsdd auto queue` and `jsdd auto dry-run` skip an invalid spec with no `title`, no `id`, or another spec's `id` as `invalid_spec` under its folder number, with nothing from awk on stderr; a blocked one keeps `blocked`; the valid specs' entries are unchanged.

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 19, "a type and a status the kit does not know are reported with their allowed values, exit 1" and the tab step |  |
| AC-2 | pass | Scenario 19, "a missing key and an empty key are reported in every spec, when no ID is given" |  |
| AC-3 | pass | Scenario 19, "an ID that differs from the folder's is reported; with an ID, only that spec is checked" |  |
| AC-4 | pass | Scenario 19, the steps for `updated`, `phase`, a block list whose item has a colon, `depends_on`, `tickets` (ticketing on), and `tickets_read` |  |
| AC-5 | pass | Scenario 19, "valid specs pass, and a key the kit does not know is accepted" |  |
| AC-6 | pass | Scenario 19, "every spec of this repository is valid"; `jsdd validate` here: `11 specs valid`, exit 0 |  |
| AC-7 | pass | Scenario 19, the two `--json` steps and the tab step; `docs/machine-output.md` lists `jsdd.validate/1` |  |
| AC-8 | pass | Scenario 19, the skill-text step with the wording for an unknown status; the manual run of round 2 on that wording (a fresh-context helper ran the plan skill, then the implement skill, on an invalid spec; each stopped at the Gate's `jsdd validate 001`, claimed nothing, and changed no file); the skill text has not changed since | |
| AC-9 | pass | Scenario 19, the steps for `claim`, `pr`, `auto run`, and the queue, and the three steps of T15 ("the queue skips an invalid spec with no title or no id as invalid_spec, by its folder", the warnings step, "once fixed, the queue takes them again"); scenario 14's `pr` step | |
| AC-10 | pass | Scenario 19, "an invalid spec is still claimed while it is a draft, or its status is unknown, so it can be fixed" and the refusal step after it |  |
| AC-11 | pass | Scenario 19, the two board and `status --json` steps and the step "a tab in a frontmatter value does not shift the board, next, status --json, or the queue" | |
| AC-12 | pass | `/bin/bash .github/scripts/smoke.sh`: `smoke: ok`; step "edit hook reports a spec written with invalid frontmatter" |  |
| AC-13 | pass | Scenario 19, "the upgrade notice is shown once per clone, and only while a spec is invalid" and the changelog step |  |
| AC-14 | pass | Scenario 19, "an optional key that is empty or missing is never a problem" |  |
| AC-15 | pass | Scenario 19, the three `jsdd next` steps and the tab step; scenarios 16, 02, 04, and 14 pass with it | |
| AC-16 | pass | Scenario 19, "the workflow guide says which frontmatter keys are mandatory and which optional, with the form of each value" |  |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd:4151` (`cmd_validate`), `:584` (`spec_mds`) | |
| R2 | delivered | `bin/jsdd:699-703`, `need` at `:629-633` | |
| R3 | delivered | `bin/jsdd:704-705` | |
| R4 | delivered | `bin/jsdd:706` | |
| R5 | delivered | `bin/jsdd:707-733` | |
| R6 | delivered | `bin/jsdd:683-694` | |
| R7 | delivered | `bin/jsdd:622-627`, `:4176-4178` | |
| R8 | delivered | `bin/jsdd:4166-4175`, `:4824` | |
| R9 | delivered | `skills/plan/SKILL.md:33`, `skills/implement/SKILL.md:32` | |
| R10 | delivered | `bin/jsdd:1747-1755` (claim), `:4100` (pr), `:3770` (auto run), `:3341-3358` (queue, by folder) | |
| R11 | delivered | `bin/jsdd:1749-1752`, `known_status` `:749` | |
| R12 | delivered | `bin/jsdd:1636`, `:1651`, `:4185-4187` | |
| R13 | delivered | `hooks/post-edit-status.sh:36-50` | |
| R14 | delivered | `bin/jsdd:4728`, `:4737-4742`; `CHANGELOG.md` Unreleased | |
| R15 | delivered | `bin/jsdd:1666-1736` | |
| R16 | delivered | `starters/specs/README.md:296-324` | |

Every ID in `refs` is tagged on an R, and the Capability changes table has a line for each. The entries of the `modifies` rows in `docs/product/capabilities/` (FR-SPEC-03, FR-SPEC-12, FR-SPEC-16, FR-AUTO-08, FR-ISSUE-02) still describe the old behavior; the close step merges them.

## Unrequested behavior

None that the plan, its Deviations, or amendments A1 to A3 do not account for. In them: the three warnings of `records` name a spec by its folder number (A3); the queue and `jsdd next` sort and key every spec by its folder (A1, A3); every frontmatter value `records` reads has its tabs as spaces (A2); `jsdd pr` refuses an invalid `draft` spec too, and the auto skill stops when it does (plan).

Notes on behavior no R of this spec covers, none of them a gap: `jsdd status` and `jsdd auto queue --json` print each warning of `records` twice, as before this spec; `title: "  "` (quoted spaces only) passes as not empty; the board's ID cell and its sort use the `id` key, so a spec with no `id` has an empty ID cell (its row is marked, and its link has the folder); `hooks/session-start.sh` tells the agent to offer "the dry run" a notice names, and the new notice names none.

## Plan drift

None. T15 is built as amendment A3 describes.

## Tickets

## Proposed actions

None.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-19 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A1 in plan.md |
| 2 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A2 in plan.md |
| 3 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A3 in plan.md |
| 4 | 2026-12-20 | converged | none needed |
