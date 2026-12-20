# 011 · Verify report: Spec frontmatter checked and enforced

**Round:** 3 · **Date:** 2026-12-20 · **Git range:** main..HEAD (`[011] T1` e3115ed to `[011] T14` 4aecba8)
**Outcome:** gaps found
**Decision:** approved (Jose Carpinteiro, in the session, 2026-12-20)
**Planned as:** A3 in plan.md

Full suite: `jsdd suite 011` passed on 4aecba8, a clean checkout (19 scenarios, 494 s); `jsdd suite 011 --check` passes.

Earlier rounds: round 1's G1 to G5 are closed (amendment A1, T9 to T13). Round 2's G1 is closed (amendment A2, T14): with a tab in `status`, `type`, `title`, or `depends_on`, the board has one row per spec, marked and counted, `jsdd next` and `invalid[]` list the spec once, `status --json` exits 0, and the unknown-status warning is kept.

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
| AC-9 | pass | Scenario 19, the steps for `claim`, `pr`, `auto run`, and the queue; scenario 14's `pr` step | G1: the queue skips a spec with no `title` or no `id`, but not as `invalid_spec` |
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
| R1 | delivered | `bin/jsdd:4145` (`cmd_validate`), `:581` (`spec_mds`) | |
| R2 | delivered | `bin/jsdd:626-630`, `:685-689` | |
| R3 | delivered | `bin/jsdd:690-691` | |
| R4 | delivered | `bin/jsdd:692` | |
| R5 | delivered | `bin/jsdd:693-719` | |
| R6 | delivered | `bin/jsdd:669-680` | |
| R7 | delivered | `bin/jsdd:619-630`, `:4169-4172` | |
| R8 | delivered | `bin/jsdd:4159-4168`, `:4818` | |
| R9 | delivered | `skills/plan/SKILL.md:33`, `skills/implement/SKILL.md:32` |  |
| R10 | delivered | `bin/jsdd:1749-1755` (claim), `:4094` (pr), `:3764` (auto run), `:3352` (queue) | G1: the spec is refused and never taken, as the R says, but the queue's skip reason is wrong for a spec with no `title` or no `id` |
| R11 | delivered | `bin/jsdd:1749-1755`, `known_status` `:746` | |
| R12 | delivered | `bin/jsdd:1635`, `:1650`, `:4181`; tabs at `:498` | |
| R13 | delivered | `hooks/post-edit-status.sh:36-50` |  |
| R14 | delivered | `bin/jsdd:4722`, `:4731`; `CHANGELOG.md` Unreleased | |
| R15 | delivered | `bin/jsdd:1665-1735` | |
| R16 | delivered | `starters/specs/README.md:307-324`, `title` in the example | |

Every ID in `refs` is tagged on an R, and the Capability changes table has a line for each. The entries of the `modifies` rows in `docs/product/capabilities/` (FR-SPEC-03, FR-SPEC-12, FR-SPEC-16, FR-AUTO-08, FR-ISSUE-02) still describe the old behavior; the close step merges them.

## Unrequested behavior

- `bin/jsdd:1668`: `next_rows` sorts and keys every spec by its folder, valid ones included. In A1's Design.
- `bin/jsdd:1635`, `:1650`: the board marks and counts an invalid `done` or `dropped` spec, while `jsdd next` leaves it out. Both as R12 and R15 are written.
- `bin/jsdd:261`: the usage text of `next` gained a line about invalid specs.
- Unchanged from round 1 and in the plan: `jsdd pr` refuses an invalid `draft` spec too; the auto skill stops when `jsdd pr` refuses; a `depends_on` entry that is not three digits is a problem.
- `bin/jsdd:498`, `:544`: every frontmatter value `records` reads has its tabs as spaces, valid specs included, and the unknown-status warning goes through `known_status`. In A2's Design.
- `hooks/session-start.sh:27`: the notices header tells the agent to "offer the dry run it names", and the new notice names none. A note, not a gap: reword it when the header is next touched.

## Plan drift

- The plan's Design (Refusals, `queue_rows`) gives an invalid spec the skip `invalid_spec`. For an invalid spec whose `title` or `id` is missing, `queue_rows` reads `records` with a shell `read` (`bin/jsdd:3347`), which drops an empty column, so the folder is read as `-` and the `invalid_spec` branch (`:3352`) never matches. No Deviation records it. (G1)
- T14 is built as amendment A2 describes.

## Tickets

## Proposed actions

- **G1** `jsdd auto queue` and `jsdd auto dry-run` skip an invalid spec that has no `title` or no `id` under a wrong reason. With no `title`: `reason: waiting`, `detail: "waiting on "`. With no `id`: the entry has `id: "feature"`, `type: "planned"`, `reason: type_out_of_scope`. Both put `awk: can't open file …/specs/-/spec.md` on stderr (`warnings[]` with `--json`). The spec is never taken, and `jsdd auto run <ID>`, `jsdd claim`, and `jsdd pr` refuse it correctly; the misreading itself is older than this spec. `queue_rows` is the only reader of `records` that splits it with a shell `read`, and it still keys the specs by their `id` key, as `jsdd next` did before T11. Not a repeated gap: round 2's gap was on R12 and R15, this one is on R10 (AC-9), which no earlier round had a gap on. Options: (a) fix the code: `queue_rows` keeps every column of a row whose `id` or `title` is empty and keys the specs by their folder number, so such a spec is skipped as `invalid_spec` with `jsdd validate <ID>`; a step in scenario 19 with a `planned` spec with no `title` and one with no `id` expects `reason: invalid_spec` for both, the folder number as each `id`, and no `awk` line in `warnings[]` · `bin/jsdd` (`queue_rows`), `tests/scenarios/19-spec-schema.sh` · check: `bash tests/scenarios/run.sh 19 06 08` → AC-9 (R10) (the reviewer's recommendation); (b) move to BACKLOG.md "Next": "The queue misreads a spec with no `id` or `title`", and record a Deviation that the `invalid_spec` skip needs both keys. Chosen: a (Jose Carpinteiro, in the session, 2026-12-20)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-19 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A1 in plan.md |
| 2 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A2 in plan.md |
| 3 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A3 in plan.md |
