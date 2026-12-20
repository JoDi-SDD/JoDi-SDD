# 011 · Verify report: Spec frontmatter checked and enforced

**Round:** 1 · **Date:** 2026-12-19 · **Git range:** main..HEAD (`[011] T1` e3115ed to `[011] T8` 55c62f2)
**Outcome:** gaps found
**Decision:** approved (Jose Carpinteiro, in the session, 2026-12-20)
**Planned as:** A1 in plan.md

Full suite: `jsdd suite 011` passed on 55c62f2 (19 scenarios, 457 s), but it is recorded as `clean=no` and does not count: the checkout holds an untracked file that is not part of this spec, `JODI-SDD-ADOPTION-PLAN.md`. `jsdd suite 011 --check` fails until that file is committed, ignored, or moved and the suite runs again.

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | Scenario 19, "a type and a status the kit does not know are reported with their allowed values, exit 1" | G1: a bad value with a tab in it is cut short |
| AC-2 | pass | Scenario 19, "a missing key and an empty key are reported in every spec, when no ID is given" | |
| AC-3 | pass | Scenario 19, "an ID that differs from the folder's is reported; with an ID, only that spec is checked" | |
| AC-4 | pass | Scenario 19, the steps for `updated`, `phase`, a block list whose item has a colon, `depends_on`, `tickets` (ticketing on), and `tickets_read` | |
| AC-5 | pass | Scenario 19, "valid specs pass, and a key the kit does not know is accepted" | |
| AC-6 | pass | Scenario 19, "every spec of this repository is valid"; `jsdd validate` here: `11 specs valid`, exit 0 | |
| AC-7 | pass | Scenario 19, the two `--json` steps; `docs/machine-output.md` lists `jsdd.validate/1` | G1: the same tab gives `value: null` and a cut message |
| AC-8 | pass | Scenario 19, "the plan and implement skills run jsdd validate at their gate, before they claim anything"; manual run: a fresh-context helper ran the plan skill, then the implement skill, on an invalid spec in a throwaway project. Each stopped at the Gate's `jsdd validate 001` (exit 1), listed both problems, claimed nothing, and left `git status --short` empty | G5: the advice for a spec whose status is unknown |
| AC-9 | pass | Scenario 19, the steps for `claim` (spec, `next`, `T1`, `--json`), `pr` (body, `--title`, `--ready`), `auto run` (text and `--json`), and the queue; scenario 14's `pr` step | |
| AC-10 | pass | Scenario 19, "an invalid spec is still claimed while it is a draft, or its status is unknown, so it can be fixed" and the refusal step after it | |
| AC-11 | pass | Scenario 19, "the board marks an invalid spec on its row and counts it; status --json says which specs are valid" and "a spec whose id is wrong or missing is marked by its folder" | |
| AC-12 | pass | `/bin/bash .github/scripts/smoke.sh`: `smoke: ok`; step "edit hook reports a spec written with invalid frontmatter" | |
| AC-13 | pass | Scenario 19, "the upgrade notice is shown once per clone, and only while a spec is invalid" and "the changelog entry has an Upgrading note, and the workflow guide lists the command" | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd:4127` (`cmd_validate`), `bin/jsdd:579` (`spec_mds`) | G3: a spec folder with no `spec.md` |
| R2 | delivered | `bin/jsdd:623` (`need`) | |
| R3 | delivered | `bin/jsdd:687` | |
| R4 | delivered | `bin/jsdd:689` | |
| R5 | partial | `bin/jsdd:690-716` | G2: an empty `depends_on:`, `refs:`, or `tickets:` passes (`bin/jsdd:698`); R5 has no "set and" |
| R6 | delivered | `bin/jsdd:660-680` | |
| R7 | partial | `bin/jsdd:617-621`, `bin/jsdd:4152-4155` | G1: `bad()` builds the message before `emit()` takes the tabs out of the value, so `status: a<TAB>b` prints `status 'a` |
| R8 | partial | `bin/jsdd:4142-4150`, `bin/jsdd:4800` | G1: the same record has `value: null` in `jsdd.validate/1` |
| R9 | delivered | `skills/plan/SKILL.md:33`, `skills/implement/SKILL.md:32` | G5 |
| R10 | delivered | `bin/jsdd:1730` (claim), `:4076` (pr), `:3746` (auto run), `:3334` (queue; `loop_pick` reads it) | |
| R11 | delivered | `bin/jsdd:1730-1736` | |
| R12 | delivered | `bin/jsdd:1632`, `:1647`, `:4163` | |
| R13 | delivered | `hooks/post-edit-status.sh:36-50` | |
| R14 | delivered | `bin/jsdd:4704`, `:4713`; `CHANGELOG.md` Unreleased | |

Every ID in `refs` is tagged on an R, and the Capability changes table has a line for each. The `modifies` rows' entries in `docs/product/capabilities/` (FR-SPEC-03, FR-SPEC-16, FR-AUTO-08, FR-ISSUE-02) still describe the old behavior; the close step merges them.

## Unrequested behavior

- `bin/jsdd:680-681`: a file with no frontmatter, or one that never closes, gets one `frontmatter` problem in place of the per-key ones. In the plan and its Deviations; no R names it.
- `bin/jsdd:704`: a `depends_on` entry that is not three digits (`"1"`) is a problem even where the spec exists. In the plan's rule table; not in R5's wording.
- `bin/jsdd:674`: with a key written twice, the first wins, so `status: draft` then `status: banana` is valid. As `fm` reads it; no R covers it. (G4)
- `bin/jsdd:4076`: `jsdd pr` refuses an invalid `draft` spec too. R10 allows it: R11 excepts only claims.
- `skills/auto/SKILL.md:125`: a run stops when `jsdd pr` refuses. In the plan's Risks and T6; no R names it.
- `jsdd next` lists an invalid spec with its usual hint and no mark, while the board marks it. No R asks for a mark. (G4)
- `docs/product/requirements.md` FR-SPEC-28 says "`refs` and `tickets` as one-line lists of well-formed entries"; `refs` entries are not checked for form, and no R asks for it. (G4)
- `bin/jsdd:1730-1733`: with two folders that share a number, the problems are read from both and the status from the first. The kit does not guard duplicate numbers anywhere. (G4)

## Plan drift

- `jsdd validate <ID>` on a folder with no `spec.md` exits 1 with `NNN has no spec.md` (`bin/jsdd:4137`); `jsdd validate` with no ID leaves the folder out; a `depends_on` that names it passes. Not in the plan or its Deviations. (G3)
- The plan's rule table says indented `- ` lines are a block list; the code also takes unindented ones (`bin/jsdd:668`). (G3)
- With `--json`, the summary (`N of M specs invalid`) goes to stderr and becomes `errors[0].message`; the plan does not say so. Scenario 19 asserts it. (G3)
- The five recorded Deviations match what was built.

## Tickets

## Proposed actions

- **G1** fix the code: take the tabs out of a bad value before the message is built, so a tab cannot split the record · `bin/jsdd` (`bad`, `emit`) · a new step in `tests/scenarios/19-spec-schema.sh` with `status: a<TAB>b` that expects the whole line and a JSON `value` that is not null · check: `bash tests/scenarios/run.sh 19` → AC-1, AC-7 (R7, R8) Kept: he approved planning the fixes and did not change or drop this one (Jose Carpinteiro, in the session, 2026-12-20).
- **G2** an empty `depends_on:`, `refs:`, or `tickets:` passes, and R5 does not say "set". Options: (a) change the spec to match the code: R5 reads "when `depends_on`, `refs`, or `tickets` is set and is not a one-line list" (the reviewer's recommendation: the code, the plan, and the template's empty `phase:` agree); (b) fix the code: an empty list key is a problem, with a step in scenario 19 as its check. Chosen: a (Jose Carpinteiro, in the session, 2026-12-20), with this addition in his words: "optional fields should not throw errors. the schema definition should say if a field is optional or mandatory". So the spec change also states, for each frontmatter key, whether it is mandatory (`id`, `title`, `type`, `status`, `updated`) or optional (`phase`, `depends_on`, `refs`, `tickets`, `tickets_read`), and that an optional key that is missing or empty is never a problem; the same statement goes where the schema is described to users (the workflow guide's frontmatter section). Whether an optional key with a malformed value (a block list, a bad date) stays a problem, as R5 has it, is for the specify skill to confirm with him.
- **G3** record a Deviation in plan.md: a spec folder with no `spec.md` (exit 1 for its ID, left out with no ID, accepted in `depends_on`); unindented `- ` lines count as a block list; the `--json` summary goes to `errors[0].message`. Kept: he approved planning the fixes and did not change or drop this one (Jose Carpinteiro, in the session, 2026-12-20).
- **G4** move to BACKLOG.md "Next": `jsdd next` does not mark an invalid spec; `refs` entries are not checked for form (or reword FR-SPEC-28's row); a frontmatter key written twice is not reported; two spec folders with one number are not reported. Chosen (Jose Carpinteiro, in the session, 2026-12-20): split. (a) change the spec: add a requirement that `jsdd next` does not offer an invalid spec as ready (its text and JSON output, and the Next up section under the board), in his words "add it to 011 as a new requirement"; (b) "rest to BACKLOG": `refs` entries are not checked for form (or reword FR-SPEC-28's row), a frontmatter key written twice is not reported, and two spec folders with one number are not reported go to BACKLOG.md "Next".
- **G5** the Gate's advice in the plan and implement skills splits on "a `draft` spec" and "past draft", so for a spec whose status is not one the kit knows it does not say which applies (found in the AC-8 manual run; R11 lets such a spec be claimed, so the specify skill can fix it). Options: (a) fix the skill text: "for a `draft` spec, or one whose status the kit does not know, suggest the specify skill…", with a line in scenario 19's skill-text step as its check · `skills/plan/SKILL.md`, `skills/implement/SKILL.md` · check: `bash tests/scenarios/run.sh 19 15` → AC-8 (R9); (b) drop the gap. Chosen: a (Jose Carpinteiro, in the session, 2026-12-20)

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-19 | gaps found | approved (Jose Carpinteiro, 2026-12-20) |
