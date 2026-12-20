# 011 · Verify report: Spec frontmatter checked and enforced

**Round:** 2 · **Date:** 2026-12-20 · **Git range:** main..HEAD (`[011] T1` e3115ed to `[011] T13` c7a524a; HEAD a0d368f)
**Outcome:** gaps found
**Decision:** approved (Jose Carpinteiro, in the session, 2026-12-20)
**Planned as:** A2 in plan.md

Full suite: `jsdd suite 011` passed on a0d368f, a clean checkout (19 scenarios, 495 s); `jsdd suite 011 --check` passes.

Round 1's gaps: G1 to G5 are closed as amendment A1 planned them (T9 to T13, three Deviations, three BACKLOG.md items).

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
| AC-8 | pass | Scenario 19, the skill-text step with the wording for an unknown status; manual run repeated on that wording: a fresh-context helper ran the plan skill, then the implement skill, on an invalid spec with `status: banana`; each stopped at the Gate's `jsdd validate 001`, listed both problems, had no doubt which advice applies, claimed nothing, and left `git status --short` empty |  |
| AC-9 | pass | Scenario 19, the steps for `claim`, `pr`, `auto run`, and the queue; scenario 14's `pr` step |  |
| AC-10 | pass | Scenario 19, "an invalid spec is still claimed while it is a draft, or its status is unknown, so it can be fixed" and the refusal step after it |  |
| AC-11 | pass | Scenario 19, the two board and `status --json` steps | G1: a tab in `status` or `type` |
| AC-12 | pass | `/bin/bash .github/scripts/smoke.sh`: `smoke: ok`; step "edit hook reports a spec written with invalid frontmatter" |  |
| AC-13 | pass | Scenario 19, "the upgrade notice is shown once per clone, and only while a spec is invalid" and the changelog step |  |
| AC-14 | pass | Scenario 19, "an optional key that is empty or missing is never a problem" |  |
| AC-15 | pass | Scenario 19, the three `jsdd next` steps; scenarios 16, 02, 04, and 14 pass with it | G1: a tab in `status`, `type`, or `title` |
| AC-16 | pass | Scenario 19, "the workflow guide says which frontmatter keys are mandatory and which optional, with the form of each value" |  |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd:4144` (`cmd_validate`), `:580` (`spec_mds`) |  |
| R2 | delivered | `bin/jsdd:625-629`, `:684-688` |  |
| R3 | delivered | `bin/jsdd:689-690` |  |
| R4 | delivered | `bin/jsdd:691` |  |
| R5 | delivered | `bin/jsdd:692-718` |  |
| R6 | delivered | `bin/jsdd:668-679` |  |
| R7 | delivered | `bin/jsdd:618-629`, `:4168-4171` |  |
| R8 | delivered | `bin/jsdd:4158-4167`, `:4817` |  |
| R9 | delivered | `skills/plan/SKILL.md:33`, `skills/implement/SKILL.md:32` |  |
| R10 | delivered | `bin/jsdd:1747-1753` (claim), `:4093` (pr), `auto_run` after its argument loop, `:3351` (queue) |  |
| R11 | delivered | `bin/jsdd:1747-1753` |  |
| R12 | partial | `bin/jsdd:1634`, `:1649`, `:4180` | G1: with a tab in `status` or `type`, the board row is garbled and neither marked nor counted, and `status --json` exits 2 |
| R13 | delivered | `hooks/post-edit-status.sh:36-50` |  |
| R14 | delivered | `bin/jsdd:4721`, `:4730`; `CHANGELOG.md` Unreleased |  |
| R15 | partial | `bin/jsdd:1664-1734` | G1: an invalid spec with a tab in `status` or `type` is in no list of `jsdd next`; with a tab in `title` it is listed under a wrong ID and is not in `invalid[]` |
| R16 | delivered | `starters/specs/README.md:309-324`, `title` in the example at `:300` |  |

Every ID in `refs` is tagged on an R, and the Capability changes table has a line for each. The entries of the `modifies` rows in `docs/product/capabilities/` (FR-SPEC-03, FR-SPEC-12, FR-SPEC-16, FR-AUTO-08, FR-ISSUE-02) still describe the old behavior; the close step merges them.

## Unrequested behavior

- `bin/jsdd:1666`: `next_rows` sorts and keys every spec by its folder, valid ones included. In A1's Design.
- `bin/jsdd:1634`, `:1649`: the board marks and counts an invalid `done` or `dropped` spec, while `jsdd next` leaves it out. Both as R12 and R15 are written.
- `bin/jsdd:261`: the usage text of `next` gained a line about invalid specs.
- Unchanged from round 1 and in the plan: `jsdd pr` refuses an invalid `draft` spec too; the auto skill stops when `jsdd pr` refuses; a `depends_on` entry that is not three digits is a problem.
- `hooks/session-start.sh:27`: the notices header tells the agent to "offer the dry run it names", and the new notice names none. A note, not a gap: reword it when the header is next touched.

## Plan drift

- None that the Deviations or amendment A1 do not record. T11's timing of `jsdd status` on the 200-spec fixture was within the noise (6.6 s before, 6.7 s after, run alternately), so by the task's rule no Deviation row was written.

## Tickets

## Proposed actions

- **G1** A tab in `status`, `type`, or `title` shifts the columns of `records`, the tab-separated table the board, `jsdd next`, and `status --json` read, so they misread that spec: `status: a<TAB>b` gives a garbled board row that is neither marked nor counted, no line in `jsdd next`, and `status --json` exits 2; a tab in `title` lists the spec under a wrong ID. `jsdd validate`, `jsdd claim`, `jsdd pr`, and `jsdd auto run` read the spec themselves and still report or refuse it. The board and `status --json` break the same way before this spec (`status --json` exits 2 on the code before T11). The reviewer calls it a repeated gap on R15; by the two-rounds rule it is not one: round 1 had no gap on R12 or R15 (its tab gap, G1, was on R7 and R8, and is closed). Options: (a) fix the code: take the tabs out of the frontmatter values where `records` builds its line, and extend scenario 19's tab step to expect the spec under "Invalid frontmatter:", in `invalid[]`, marked and counted on the board, and `status --json` exiting 0 · `bin/jsdd` (`spec_facts` or `records`), `tests/scenarios/19-spec-schema.sh` · check: `bash tests/scenarios/run.sh 19 16 14` → AC-11, AC-15 (R12, R15) (the reviewer's recommendation); (b) move to BACKLOG.md "Next": "`records` does not take tabs out of frontmatter values". Chosen: a (Jose Carpinteiro, in the session, 2026-12-20)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-19 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A1 in plan.md |
| 2 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20) |
