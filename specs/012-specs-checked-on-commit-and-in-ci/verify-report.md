# 012 · Verify report: Specs checked on commit and in CI

**Round:** 2 · **Date:** 2026-12-20 · **Git range:** commits add62f3, 1cae965, and the merge of main 686673c (`origin/main..HEAD`)
**Outcome:** converged
**Decision:** none needed
**Planned as:**

Full suite: passed on 686673c (`jsdd suite 012`, 20 scenarios, 540s). Also clean: `shellcheck -S warning`, `.github/scripts/check-skills.sh`, `jsdd validate`. The reviewer's round 2 pass was on 1cae965; the merge after it added only what main had (the 0.13.0 release and Windows fixes to scenario 19), moved this spec's changelog entry back under Unreleased, and gave scenario 20 the same `jq` wrapper for Windows. Scenarios 13, 19, and 20 and the full suite ran on the merge.

Round 1's gaps: G1 closed by T7 (a `pre-commit` that is a symbolic link is refused) and its scenario step; G2 and G3 closed by the spec changes to AC-12, R10, and AC-11, which the skill and the scenario now match (T8); G4, G5, and G6 closed by Deviations rows that say what the code does. No gap is repeated.

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | scenario 20; see tasks.md Evidence | |
| AC-2 | pass | scenario 20; see tasks.md Evidence | |
| AC-3 | pass | scenario 20; see tasks.md Evidence | |
| AC-4 | pass | scenario 20; see tasks.md Evidence | |
| AC-5 | pass | scenario 20; see tasks.md Evidence | |
| AC-6 | pass | scenario 20; see tasks.md Evidence | |
| AC-7 | pass | scenario 20; see tasks.md Evidence | |
| AC-8 | pass | scenario 20; see tasks.md Evidence | |
| AC-9 | pass | scenario 20; see tasks.md Evidence | |
| AC-10 | pass | scenario 20; see tasks.md Evidence | |
| AC-11 | pass | scenario 20; see tasks.md Evidence | |
| AC-12 | pass | scenario 20; see tasks.md Evidence | |
| AC-13 | pass | scenario 20; see tasks.md Evidence | |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `cmd_init` (the option, the `Commit check:` section), `hook_plan`, `hook_text` | |
| R2 | delivered | `bin/jsdd` `cmd_init`: the preflight and the section run only with the option | |
| R3 | delivered | `bin/jsdd` `hook_plan`: the marker on line 2, then a whole-text compare, gives `keep` or `update` | |
| R4 | delivered | `bin/jsdd` `hook_plan` (no git repository, `core.hooksPath`, a symbolic link, a foreign hook), the refusal in `cmd_init` before any write, `hook_by_hand` | |
| R5 | delivered | `bin/jsdd` `cmd_validate` (`--staged`): the staged list, `git checkout-index --prefix`, the IDs from the index, the rules in `spec_problems_in` | |
| R6 | delivered | `bin/jsdd` `cmd_validate` (shared printing, exit 1); the hook's branch for exit 1 | |
| R7 | delivered | `bin/jsdd` `cmd_validate` (silent, exit 0); `main` lets `validate --staged` through its specs-folder check | |
| R8 | delivered | `bin/jsdd` `hook_text`: the `PATH`, then the recorded path, and the branch for any other exit code | |
| R9 | delivered | `bin/jsdd` `cmd_init`: a refusal is not fatal on a dry run; the section writes nothing | |
| R10 | delivered | `skills/init/SKILL.md` step 1 (ask on `install` or `update`; `keep`; `refuse`) and step 2 (the option on a yes or on `keep`) | |
| R11 | delivered | `docs/checking-specs.md`: "In CI: the plain steps" and "In CI: a GitHub Actions job" | |
| R12 | delivered | `starters/specs/README.md` "Checking specs outside an agent", and the same in `specs/README.md` | |

`refs`: FR-SPEC-33 is tagged on every R, and its row in `docs/product/requirements.md` matches them.

## Unrequested behavior

Unchanged from round 1, each accepted there with no action: `validate --staged --json`, the `N specs valid` line on success, and a refusal stopping the whole `jsdd init`. Round 2 found none new.

## Plan drift

None unrecorded: the plan's Deviations (T2, T5, A1/G4, A1/G5, A1/G6) say what was built.

## Tickets

## Proposed actions

None. Reviewer notes with no action: when `.git/hooks` is itself a symbolic link to a folder elsewhere and holds no `pre-commit`, the kit installs its hook there (R4 names an existing hook and `core.hooksPath`, and git treats that path as its default folder, so it is not a gap); the symbolic-link step is skipped on Windows, as A1's Risks record.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20); planned as A1 in plan.md |
| 2 | 2026-12-20 | converged | none needed |
