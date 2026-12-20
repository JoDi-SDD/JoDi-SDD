# 012 · Verify report: Specs checked on commit and in CI

**Round:** 1 · **Date:** 2026-12-20 · **Git range:** commit add62f3 (the branch was cut from spec 011's branch, so `main..HEAD` also holds its commits)
**Outcome:** gaps found
**Decision:** approved (Jose Carpinteiro, 2026-12-20)
**Planned as:** A1 in plan.md

Full suite: passed on add62f3 (`jsdd suite 012`, 20 scenarios, 503s). Also clean: `shellcheck -S warning`, `.github/scripts/check-skills.sh`, `.github/scripts/smoke.sh`, `jsdd validate` (12 specs valid).

## Acceptance criteria

| AC | Result | Evidence | Gap |
| --- | --- | --- | --- |
| AC-1 | pass | scenario 20; see tasks.md Evidence |  |
| AC-2 | pass | scenario 20; see tasks.md Evidence |  |
| AC-3 | pass | scenario 20; see tasks.md Evidence |  |
| AC-4 | pass | scenario 20; see tasks.md Evidence | G1 (a symlink is not covered) |
| AC-5 | pass | scenario 20; see tasks.md Evidence |  |
| AC-6 | pass | scenario 20; see tasks.md Evidence |  |
| AC-7 | pass | scenario 20; see tasks.md Evidence |  |
| AC-8 | pass | scenario 20; see tasks.md Evidence |  |
| AC-9 | pass | scenario 20; see tasks.md Evidence |  |
| AC-10 | pass | scenario 20; see tasks.md Evidence |  |
| AC-11 | pass | scenario 20; see tasks.md Evidence | G3 |
| AC-12 | unproven in part | scenario 20; see tasks.md Evidence | G2 |
| AC-13 | pass | scenario 20; see tasks.md Evidence |  |

## Requirements

| R | Verdict | Where | Gap |
| --- | --- | --- | --- |
| R1 | delivered | `bin/jsdd` `cmd_init` (the option, the `Commit check:` section), `hook_plan`, `hook_text` | |
| R2 | delivered | `bin/jsdd` `cmd_init`: the preflight and the section run only with the option | |
| R3 | delivered | `bin/jsdd` `hook_plan`: the marker on line 2, then a whole-text compare, gives `keep` or `update` | |
| R4 | partial | `bin/jsdd` `hook_plan`, the refusal in `cmd_init`, `hook_by_hand` | G1: a `pre-commit` that is a dangling symlink passes the "no hook there" test, so init reports `install`, writes the starters, and then fails to write the hook with a raw shell error. Reproduced by the reviewer and by the verifying session |
| R5 | delivered | `bin/jsdd` `cmd_validate` (`--staged`): the staged list, `git checkout-index --prefix`, the IDs from the index, the rules in `spec_problems_in` | |
| R6 | delivered | `bin/jsdd` `cmd_validate` (shared printing, exit 1); the hook's branch for exit 1 | |
| R7 | delivered | `bin/jsdd` `cmd_validate` (silent, exit 0); `main` lets `validate --staged` through its specs-folder check | |
| R8 | delivered | `bin/jsdd` `hook_text`: the recorded path, and the branch for any other exit code | |
| R9 | delivered | `bin/jsdd` `cmd_init`: a refusal is not fatal on a dry run; the section writes nothing | |
| R10 | partial | `skills/init/SKILL.md` steps 1 and 2 | G3: on `keep` the skill does not ask and still passes the option; R10 says it asks, and passes the option only on a yes. No effect on what is written |
| R11 | delivered | `docs/checking-specs.md`: "In CI: the plain steps" and "In CI: a GitHub Actions job" | Text only: see G2 |
| R12 | delivered | `starters/specs/README.md` "Checking specs outside an agent", and the same in `specs/README.md` | |

`refs`: FR-SPEC-33 is tagged on every R; its row in `docs/product/requirements.md` matches them, and it has no entry yet in `docs/product/capabilities/spec.md`, as `adds` needs.

## Unrequested behavior

- `validate --staged --json` prints a `jsdd.validate/1` document (`checked: 0` when nothing is staged). No R asks for it; the plan designs it and `docs/machine-output.md` documents it. Additive. No action proposed.
- `validate --staged` prints `N specs valid` on success (plan D10). The kit's hook hides it; a clone's own hook holding the printed line shows it on each commit of a valid spec. No action proposed.
- A refused `--commit-check` stops the whole `jsdd init` (plan D5), as R4's "change nothing" asks. No action proposed.

## Plan drift

- Design, "`jsdd validate --staged`" step 3 says the temporary folder is "removed on exit by a trap". It is removed explicitly on each path, with no trap (G4).
- Constitution check P3 and Design "The workflow guide" say GitHub Actions is named only in `docs/checking-specs.md`. The workflow guide's section names "a GitHub Actions job" (G5).
- Design "The init skill" step 2 says the option is passed to the skill's second dry run too. Only the first dry run and the real run carry it (G6).

## Tickets

## Proposed actions

- **G1** fix the code: treat a `pre-commit` that is a symlink, dangling or not, as a hook the kit did not write, with a scenario step · `bin/jsdd` (`hook_plan`), `tests/scenarios/20-commit-check.sh` · check: `bash tests/scenarios/run.sh 20` → AC-4 (R4). Kept (Jose Carpinteiro, 2026-12-20)
- **G2** AC-12's download and digest steps, and the GitHub Actions job, are never run. Options: (a) change the spec: AC-12 says the validate step is run from a core built locally, with a BACKLOG.md item to run the whole job once against the first release that has `jsdd validate`; (b) fix the code: a scenario step that runs the page's digest and unpack lines on the locally built tarball. Chosen: a (Jose Carpinteiro, 2026-12-20)
- **G3** R10 and the init skill differ when the commit check is already installed. Options: (a) change the spec: R10 and AC-11 say the skill asks unless the commit check is already installed and current, and then keeps the option; (b) fix the code: the skill drops the option on `keep`. Chosen: a (Jose Carpinteiro, 2026-12-20; first answered b, changed after the options were explained)
- **G4** record a Deviation in plan.md: no trap removes the temporary folder; each path removes it explicitly, since `bin/jsdd` keeps one exit trap for claims. Kept (Jose Carpinteiro, 2026-12-20)
- **G5** the workflow guide names GitHub Actions, against the plan's P3 row. Options: (a) fix the code: the guide says "a CI example, with a ready job and the plain steps for any other CI system" · `starters/specs/README.md`, `specs/README.md` · check: `bash tests/scenarios/run.sh 20 12` → AC-13 (R12); (b) record a Deviation in plan.md and correct the P3 row. Chosen: b (Jose Carpinteiro, 2026-12-20)
- **G6** record a Deviation in plan.md: the init skill's later dry runs do not pass `--commit-check`; only the first dry run and the real run do. Kept (Jose Carpinteiro, 2026-12-20)

Reviewer notes with no action proposed: the AC-8 step lets one `1 spec valid` line into the scenario's output; the hook's warning says "jsdd could not run" also when it ran and failed.

## History

| Round | Date | Outcome | Decision |
| --- | --- | --- | --- |
| 1 | 2026-12-20 | gaps found | approved (Jose Carpinteiro, 2026-12-20) |
